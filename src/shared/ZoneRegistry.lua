--[[
	ZONE REGISTRY — Shared Module
	Single source of truth for every zone and district.
	Read by server (gates, tracking, visibility) and client (UI, transitions).

	World runs in the -Z direction. Player starts at Z=0, runs toward -Z.
	Zone bounds: startZ = entry edge (higher Z), endZ = exit edge (lower Z).
]]

local ZoneRegistry = {}

------------------------------------------------------------
-- COMPLETION SCORING
-- Points are awarded for: coins, distance, speed bonuses, obstacles cleared.
-- Gate opens when player's zone score >= threshold.
------------------------------------------------------------

ZoneRegistry.ZONES = {

	-- ── CITY ZONE ─────────────────────────────────────────────────────────
	{
		id            = "city",
		name          = "City Zone",
		icon          = "🏙️",
		startZ        = 0,
		endZ          = -2000,
		gateZ         = -1950,         -- physical gate position
		nextZone      = "jungle",
		threshold     = 80,            -- points to open gate
		color         = Color3.fromRGB(80, 120, 160),
		skyColor      = Color3.fromRGB(135, 180, 230),
		fogColor      = Color3.fromRGB(180, 200, 220),
		fogEnd        = 800,
		unlockCost    = 0,

		-- City-specific: timed power-up district drops
		timedDrops    = true,
		dropInterval  = 90,            -- seconds between rare drops
		dropDuration  = 30,            -- seconds the drop stays

		-- Districts (sub-sections of City Zone)
		districts = {
			{
				id        = "newyork",
				name      = "New York",
				startZ    = 0,
				endZ      = -500,
				color     = Color3.fromRGB(100, 100, 120),
				landmark  = "Empire State Building",
				obstacles = {"taxi", "construction_barrier", "steam_vent"},
				powerups  = {"turbo_magnet", "speed_ring"},
			},
			{
				id        = "chinatown",
				name      = "Chinatown",
				startZ    = -500,
				endZ      = -1000,
				color     = Color3.fromRGB(180, 60, 60),
				landmark  = "Dragon Gate",
				obstacles = {"market_stall", "firework_burst", "dragon_tail"},
				powerups  = {"ghost_mode", "coin_shower"},
			},
			{
				id        = "nairobi",
				name      = "Nairobi",
				startZ    = -1000,
				endZ      = -1500,
				color     = Color3.fromRGB(200, 140, 60),
				landmark  = "Nairobi National Park",
				obstacles = {"matatu", "giraffe_neck", "acacia_branch"},
				powerups  = {"district_king", "heli_pack"},
				-- Special: national park section mid-district
				park = {
					startZ  = -1150,
					endZ    = -1350,
					animals = {"giraffe", "zebra"},
				},
			},
			{
				id        = "tokyo",
				name      = "Tokyo",
				startZ    = -1500,
				endZ      = -2000,
				color     = Color3.fromRGB(80, 80, 200),
				landmark  = "Tokyo Tower",
				obstacles = {"vending_machine", "bullet_train", "neon_barrier"},
				powerups  = {"turbo_magnet", "ghost_mode"},
			},
		},
	},

	-- ── JUNGLE ZONE ───────────────────────────────────────────────────────
	{
		id            = "jungle",
		name          = "Jungle Zone",
		icon          = "🌴",
		startZ        = -2500,
		endZ          = -4500,
		gateZ         = -4450,
		nextZone      = "desert",
		threshold     = 100,
		color         = Color3.fromRGB(40, 120, 40),
		skyColor      = Color3.fromRGB(60, 140, 60),
		fogColor      = Color3.fromRGB(80, 160, 80),
		fogEnd        = 500,
		unlockCost    = 100,
		timedDrops    = false,
		districts     = {},
		-- Zone movement modifier (applied via state.speedMult in Movement)
		speedMult     = 1.0,
		frictionMult  = 1.0,
	},

	-- ── DESERT ZONE ───────────────────────────────────────────────────────
	{
		id            = "desert",
		name          = "Desert Zone",
		icon          = "🏜️",
		startZ        = -5000,
		endZ          = -7000,
		gateZ         = -6950,
		nextZone      = "snow",
		threshold     = 120,
		color         = Color3.fromRGB(238, 200, 140),
		skyColor      = Color3.fromRGB(255, 200, 100),
		fogColor      = Color3.fromRGB(255, 220, 150),
		fogEnd        = 600,
		unlockCost    = 300,
		timedDrops    = false,
		districts     = {},
		speedMult     = 0.88,          -- sand drag slows you slightly
		frictionMult  = 1.2,
	},

	-- ── SNOW ZONE ─────────────────────────────────────────────────────────
	{
		id            = "snow",
		name          = "Snow Zone",
		icon          = "❄️",
		startZ        = -7500,
		endZ          = -9500,
		gateZ         = -9450,
		nextZone      = "cyber",
		threshold     = 140,
		color         = Color3.fromRGB(200, 230, 255),
		skyColor      = Color3.fromRGB(180, 210, 240),
		fogColor      = Color3.fromRGB(220, 235, 255),
		fogEnd        = 400,
		unlockCost    = 600,
		timedDrops    = false,
		districts     = {},
		speedMult     = 1.0,
		frictionMult  = 0.28,          -- ice: momentum barely stops (low friction)
	},

	-- ── CYBER ZONE ────────────────────────────────────────────────────────
	{
		id            = "cyber",
		name          = "Cyber Zone",
		icon          = "🤖",
		startZ        = -10000,
		endZ          = -12000,
		gateZ         = -11950,
		nextZone      = nil,           -- final zone, loops back
		threshold     = 160,
		color         = Color3.fromRGB(20, 20, 80),
		skyColor      = Color3.fromRGB(10, 10, 40),
		fogColor      = Color3.fromRGB(30, 0, 80),
		fogEnd        = 700,
		unlockCost    = 1000,
		timedDrops    = false,
		districts     = {},
		speedMult     = 1.15,
		frictionMult  = 1.0,
	},
}

------------------------------------------------------------
-- POWER-UP DEFINITIONS
-- Shared between server (spawn logic) and client (UI labels/effects)
------------------------------------------------------------
ZoneRegistry.POWERUPS = {
	turbo_magnet = {
		name      = "TURBO MAGNET",
		color     = Color3.fromRGB(255, 80, 200),
		duration  = 25,
		rarity    = "rare",
		desc      = "Pulls ALL coins on screen to you",
	},
	ghost_mode = {
		name      = "GHOST MODE",
		color     = Color3.fromRGB(180, 180, 255),
		duration  = 20,
		rarity    = "rare",
		desc      = "Phase through all obstacles",
	},
	district_king = {
		name      = "DISTRICT KING",
		color     = Color3.fromRGB(255, 215, 0),
		duration  = 30,
		rarity    = "legendary",
		desc      = "Double score. All players see your position.",
	},
	heli_pack = {
		name      = "HELI-PACK",
		color     = Color3.fromRGB(0, 200, 255),
		duration  = 15,
		rarity    = "legendary",
		desc      = "Free flight above the district. Collect rooftop coins.",
	},
	speed_ring = {
		name      = "SPEED RING",
		color     = Color3.fromRGB(255, 150, 0),
		duration  = 10,
		rarity    = "common",
		desc      = "Instant speed boost",
	},
	coin_shower = {
		name      = "COIN SHOWER",
		color     = Color3.fromRGB(255, 220, 0),
		duration  = 15,
		rarity    = "common",
		desc      = "+3 coins per second for duration",
	},
}

------------------------------------------------------------
-- SCORING RULES
------------------------------------------------------------
ZoneRegistry.SCORING = {
	coinValue        = 2,    -- points per coin collected
	distanceInterval = 100,  -- studs
	distancePoints   = 3,    -- points per interval
	obstaclePoints   = 5,    -- points per obstacle cleared
	speedBonusThreshold = 45, -- speed needed for bonus
	speedBonusPoints    = 1, -- bonus per heartbeat at high speed (throttled)
	trickPoints         = 4, -- points per aerial trick
}

------------------------------------------------------------
-- LOOKUP HELPERS
------------------------------------------------------------

-- Get zone by id
function ZoneRegistry.getZone(id)
	for _, zone in ipairs(ZoneRegistry.ZONES) do
		if zone.id == id then return zone end
	end
	return nil
end

-- Get zone by Z position (which zone is the player in?)
function ZoneRegistry.getZoneAtZ(z)
	for _, zone in ipairs(ZoneRegistry.ZONES) do
		if z <= zone.startZ and z >= zone.endZ then
			return zone
		end
	end
	return nil
end

-- Get district by Z position within City Zone
function ZoneRegistry.getDistrictAtZ(z)
	local city = ZoneRegistry.getZone("city")
	if not city then return nil end
	for _, district in ipairs(city.districts) do
		if z <= district.startZ and z >= district.endZ then
			return district
		end
	end
	return nil
end

-- Get next zone
function ZoneRegistry.getNextZone(currentId)
	local current = ZoneRegistry.getZone(currentId)
	if not current or not current.nextZone then return nil end
	return ZoneRegistry.getZone(current.nextZone)
end

return ZoneRegistry
