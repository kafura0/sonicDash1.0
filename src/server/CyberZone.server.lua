--[[
	CYBER ZONE
	Futuristic neon city: dark metal grid floors, glowing circuit patterns,
	holographic displays, floating platforms, laser grids, and data streams.
	Center: (0, 0, -10500) | Radius: 400 studs
	Uses ZoneBuilder module.
]]

local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local ZB = require(script.Parent.ZoneBuilder)

print("🤖 Building Cyber Zone...")

local world = Workspace:WaitForChild("World")

local ZONE = {
	Center      = Vector3.new(0, 0, -10500),
	Radius      = 400,
	FloorColor  = Color3.fromRGB(15, 15, 25),
	NeonBlue    = Color3.fromRGB(0, 200, 255),
	NeonPurple  = Color3.fromRGB(180, 0, 255),
	NeonGreen   = Color3.fromRGB(0, 255, 120),
	NeonRed     = Color3.fromRGB(255, 30, 60),
	NeonOrange  = Color3.fromRGB(255, 140, 0),
	MetalColor  = Color3.fromRGB(25, 25, 35),
	GridLine    = Color3.fromRGB(0, 80, 180),
}

local C = ZONE.Center

local function randomNeon()
	local neons = {"NeonBlue","NeonPurple","NeonGreen","NeonRed","NeonOrange"}
	return ZONE[neons[math.random(#neons)]]
end

------------------------------------------------------------
-- GROUND (dark metal with grid lines)
------------------------------------------------------------
ZB.createGround(world, C, ZONE.Radius, Enum.Material.Metal, ZONE.FloorColor, 4)
ZB.createBoundary(world, C, ZONE.Radius)

-- Glowing grid lines on floor (2 directions)
local gridSpacing = 40
local gridRange = math.ceil(ZONE.Radius / gridSpacing)

for i = -gridRange, gridRange do
	-- X lines
	ZB.part(world, "GridLineX",
		Vector3.new(ZONE.Radius * 2, 0.15, 0.6),
		CFrame.new(C + Vector3.new(0, 0.1, i * gridSpacing)),
		ZONE.GridLine, Enum.Material.Neon, 0, false)
	-- Z lines
	ZB.part(world, "GridLineZ",
		Vector3.new(0.6, 0.15, ZONE.Radius * 2),
		CFrame.new(C + Vector3.new(i * gridSpacing, 0.1, 0)),
		ZONE.GridLine, Enum.Material.Neon, 0, false)
end

print("  ✓ Grid floor laid")

------------------------------------------------------------
-- CIRCUIT TRACES (thick glowing paths on ground)
------------------------------------------------------------
local function createCircuitTrace(startPos, endPos, color)
	local mid = (startPos + endPos) / 2
	local len = (endPos - startPos).Magnitude
	local dir = (endPos - startPos).Unit
	local trace = ZB.part(world, "CircuitTrace",
		Vector3.new(1.2, 0.2, len),
		CFrame.new(mid, mid + dir),
		color, Enum.Material.Neon, 0, false)
	trace.CanCollide = false
	-- Dot at junction
	local dot = ZB.part(world, "CircuitDot",
		Vector3.new(3,0.2,3),
		CFrame.new(startPos + Vector3.new(0, 0.15, 0)),
		color, Enum.Material.Neon, 0, false)
	dot.CanCollide = false
end

-- Branching circuit pattern radiating from center
local traceSeeds = {
	{ C + Vector3.new(0, 0.2, 0),     C + Vector3.new(120, 0.2, 0),    ZONE.NeonBlue   },
	{ C + Vector3.new(0, 0.2, 0),     C + Vector3.new(-120, 0.2, 80),   ZONE.NeonPurple },
	{ C + Vector3.new(0, 0.2, 0),     C + Vector3.new(80, 0.2, -150),   ZONE.NeonGreen  },
	{ C + Vector3.new(0, 0.2, 0),     C + Vector3.new(-80, 0.2, -100),  ZONE.NeonBlue   },
	{ C + Vector3.new(120, 0.2, 0),   C + Vector3.new(200, 0.2, -80),   ZONE.NeonBlue   },
	{ C + Vector3.new(-120, 0.2, 80), C + Vector3.new(-200, 0.2, 160),  ZONE.NeonPurple },
	{ C + Vector3.new(80, 0.2, -150), C + Vector3.new(80, 0.2, -280),   ZONE.NeonGreen  },
	{ C + Vector3.new(200, 0.2,-80),  C + Vector3.new(300, 0.2, -80),   ZONE.NeonOrange },
	{ C + Vector3.new(-200, 0.2,160), C + Vector3.new(-300, 0.2, 100),  ZONE.NeonRed    },
}

for _, t in ipairs(traceSeeds) do
	createCircuitTrace(t[1], t[2], t[3])
end

print("  ✓ Circuit traces laid")

------------------------------------------------------------
-- NEON TOWERS / SKYSCRAPERS
------------------------------------------------------------
print("  Raising cyber towers...")

local towerData = {
	{ pos = C + Vector3.new(-60, 0, -30),  h = 120, color = ZONE.NeonBlue    },
	{ pos = C + Vector3.new( 60, 0, -30),  h = 100, color = ZONE.NeonPurple  },
	{ pos = C + Vector3.new(  0, 0, -80),  h = 150, color = ZONE.NeonGreen   },
	{ pos = C + Vector3.new(-130, 0, 60),  h = 90,  color = ZONE.NeonBlue    },
	{ pos = C + Vector3.new( 130, 0, 60),  h = 110, color = ZONE.NeonOrange  },
	{ pos = C + Vector3.new(-60,  0, 150), h = 80,  color = ZONE.NeonPurple  },
	{ pos = C + Vector3.new( 80,  0, 160), h = 95,  color = ZONE.NeonGreen   },
	{ pos = C + Vector3.new(-180, 0, -80), h = 70,  color = ZONE.NeonRed     },
	{ pos = C + Vector3.new( 180, 0, -90), h = 85,  color = ZONE.NeonBlue    },
}

for _, td in ipairs(towerData) do
	local m = ZB.model(world, "CyberTower")
	-- Core
	local core = ZB.part(m, "Core", Vector3.new(16, td.h, 16),
		CFrame.new(td.pos + Vector3.new(0, td.h/2, 0)),
		ZONE.MetalColor, Enum.Material.Metal)
	core.Reflectance = 0.25

	-- Neon edge strips
	for _, edge in ipairs({
		Vector3.new(-8, 0, 0), Vector3.new(8, 0, 0),
		Vector3.new(0, 0, -8), Vector3.new(0, 0, 8),
	}) do
		local strip = ZB.part(m, "NeonStrip", Vector3.new(0.8, td.h, 0.8),
			CFrame.new(td.pos + edge + Vector3.new(0, td.h/2, 0)),
			td.color, Enum.Material.Neon, 0, false)
		strip.CanCollide = false
	end

	-- Top emitter beacon
	local beacon = ZB.part(m, "Beacon", Vector3.new(5,5,5),
		CFrame.new(td.pos + Vector3.new(0, td.h + 3, 0)),
		td.color, Enum.Material.Neon)
	beacon.Shape = Enum.PartType.Ball
	ZB.addPointLight(beacon, td.color, 6, 80)
	ZB.makeRotating(beacon, 2)

	-- Horizontal ring midway
	ZB.part(m, "Ring", Vector3.new(24, 2, 24),
		CFrame.new(td.pos + Vector3.new(0, td.h * 0.5, 0)),
		td.color, Enum.Material.Neon, 0.3, false)

	-- Window rows
	for row = 1, math.floor(td.h/12) do
		for col = 0, 3 do
			local angle = (col/4) * math.pi * 2
			local wx = td.pos.X + math.cos(angle) * 9
			local wz = td.pos.Z + math.sin(angle) * 9
			ZB.part(m, "Win", Vector3.new(3, 5, 0.3),
				CFrame.new(wx, td.pos.Y + row*12, wz),
				math.random() > 0.3 and td.color or Color3.fromRGB(255,255,255),
				Enum.Material.Neon, 0.6, false)
		end
	end
end

print("  ✓ Cyber towers: " .. #towerData)

------------------------------------------------------------
-- HOLOGRAPHIC DISPLAYS
------------------------------------------------------------
print("  Projecting holograms...")

local holoTexts = {
	{ "⚡ ZONE 5\nCYBER RUSH",  ZONE.NeonBlue   },
	{ "🤖 SYSTEM\nONLINE",      ZONE.NeonGreen  },
	{ "💀 WARNING\nDANGER ZONE",ZONE.NeonRed    },
	{ "💎 MAX COINS\n3.0X MULT",ZONE.NeonOrange },
	{ "🔐 DATA\nSTREAM ACTIVE", ZONE.NeonPurple },
	{ "🚀 SPEED\nBOOST ZONE",   ZONE.NeonBlue   },
}

for i, holo in ipairs(holoTexts) do
	local angle = (i / #holoTexts) * math.pi * 2
	local dist = ZONE.Radius * 0.45
	local pos = C + Vector3.new(math.cos(angle)*dist, 20, math.sin(angle)*dist)

	local screen = ZB.part(world, "Hologram", Vector3.new(18, 12, 0.5),
		CFrame.new(pos), holo[2], Enum.Material.Neon, 0.2, false)
	ZB.addSign(screen, holo[1], Color3.fromRGB(255,255,255))
	ZB.addPointLight(screen, holo[2], 3, 40)

	-- Screen flicker
	task.spawn(function()
		while screen.Parent do
			task.wait(math.random(5, 15))
			local orig = screen.Transparency
			for _ = 1, math.random(1,3) do
				screen.Transparency = 0.9
				task.wait(0.04)
				screen.Transparency = orig
				task.wait(0.04)
			end
		end
	end)

	-- Support arm
	ZB.part(world, "HoloArm", Vector3.new(1, 20, 1),
		CFrame.new(pos + Vector3.new(0, -10, 0)), ZONE.MetalColor, Enum.Material.Metal)
end

print("  ✓ Holograms: " .. #holoTexts)

------------------------------------------------------------
-- FLOATING PLATFORMS
------------------------------------------------------------
print("  Levitating platforms...")

local platCount = 0
local platformPositions = {}

for i = 1, 18 do
	local angle = math.random() * math.pi * 2
	local dist = 40 + math.random() * (ZONE.Radius * 0.65)
	local height = math.random(12, 50)
	local pos = C + Vector3.new(math.cos(angle)*dist, height, math.sin(angle)*dist)

	local color = randomNeon()
	local w = math.random(10, 25)
	local d = math.random(10, 25)

	local plat = ZB.part(world, "FloatingPlatform", Vector3.new(w, 1.5, d),
		CFrame.new(pos), ZONE.MetalColor, Enum.Material.Metal)

	-- Neon edge on platform
	ZB.part(world, "PlatEdge", Vector3.new(w + 1, 0.5, d + 1),
		CFrame.new(pos + Vector3.new(0, -0.5, 0)), color, Enum.Material.Neon, 0.3, false)

	-- Underside glow
	ZB.addPointLight(plat, color, 3, 30)

	-- Bob up and down
	local baseY = height
	task.spawn(function()
		local t0 = tick() + math.random() * math.pi * 2
		local amp = math.random(3, 8)
		local spd = 0.3 + math.random() * 0.4
		while plat.Parent do
			local y = baseY + math.sin((tick() - t0) * spd) * amp
			plat.CFrame = CFrame.new(pos.X, y, pos.Z)
			task.wait(0.05)
		end
	end)

	table.insert(platformPositions, pos)
	platCount += 1
end

-- Energy beams connecting some platforms
for i = 1, math.min(8, #platformPositions - 1) do
	local p1 = platformPositions[i]
	local p2 = platformPositions[i+1]
	local mid = (p1 + p2) / 2
	local len = (p2 - p1).Magnitude
	local beam = ZB.part(world, "EnergyBeam",
		Vector3.new(0.4, 0.4, len),
		CFrame.new(mid, mid + (p2-p1).Unit),
		ZONE.NeonBlue, Enum.Material.Neon, 0.3, false)
	ZB.addPointLight(beam, ZONE.NeonBlue, 1, 20)
end

print("  ✓ Floating platforms: " .. platCount)

------------------------------------------------------------
-- SPEED BOOST TUNNELS
------------------------------------------------------------
print("  Building speed tunnels...")

local function createBoostTunnel(startPos, endPos, color)
	local len = (endPos - startPos).Magnitude
	local mid = (startPos + endPos) / 2
	local dir = (endPos - startPos).Unit
	local cf = CFrame.new(mid, mid + dir)

	local m = ZB.model(world, "BoostTunnel")

	-- Tunnel shell (top + bottom + sides)
	local tw = 16
	-- Top
	ZB.part(m, "Top", Vector3.new(tw, 1.5, len), cf * CFrame.new(0, 10, 0), ZONE.MetalColor, Enum.Material.Metal)
	-- Bottom
	ZB.part(m, "Bottom", Vector3.new(tw, 1.5, len), cf * CFrame.new(0, -10, 0), ZONE.MetalColor, Enum.Material.Metal)
	-- Sides
	ZB.part(m, "SideL", Vector3.new(1.5, 20, len), cf * CFrame.new(-tw/2, 0, 0), ZONE.MetalColor, Enum.Material.Metal)
	ZB.part(m, "SideR", Vector3.new(1.5, 20, len), cf * CFrame.new( tw/2, 0, 0), ZONE.MetalColor, Enum.Material.Metal)

	-- Neon ring segments inside
	local rings = math.ceil(len / 20)
	for r = 0, rings do
		local t = r / rings
		local ringPos = startPos:Lerp(endPos, t)
		local ring = ZB.part(m, "Ring", Vector3.new(tw+2, 20, 1),
			CFrame.new(ringPos, ringPos + dir),
			color, Enum.Material.Neon, 0.6, false)
		ZB.addPointLight(ring, color, 2, 30)
	end

	-- Speed boost pads on floor
	local boostPad = ZB.part(m, "BoostPad", Vector3.new(tw-4, 0.5, len),
		cf * CFrame.new(0, -9.5, 0), color, Enum.Material.Neon, 0.3)

	-- Speed boost on touch
	local Players = game:GetService("Players")
	local debounce = {}
	boostPad.Touched:Connect(function(hit)
		local char = hit.Parent
		local player = Players:GetPlayerFromCharacter(char)
		if not player or debounce[player.UserId] then return end
		debounce[player.UserId] = true
		local hum = char:FindFirstChild("Humanoid")
		if hum then
			local baseSpeed = hum.WalkSpeed
			hum.WalkSpeed = baseSpeed * 2.5
			task.delay(3, function()
				if hum and hum.Parent then hum.WalkSpeed = baseSpeed end
				debounce[player.UserId] = nil
			end)
		end
	end)

	return m
end

-- Two boost tunnels
createBoostTunnel(
	C + Vector3.new(-60, 1, -80),
	C + Vector3.new(-60, 1, -280),
	ZONE.NeonBlue)
createBoostTunnel(
	C + Vector3.new(80, 1, 60),
	C + Vector3.new(260, 1, 60),
	ZONE.NeonPurple)

print("  ✓ Speed boost tunnels built")

------------------------------------------------------------
-- LASER WALL OBSTACLES (rotating scanners)
------------------------------------------------------------
print("  Arming laser walls...")

local obsCount = 0

local function createLaserWall(pos, color)
	local m = ZB.model(world, "LaserWall")

	-- Emitter posts
	ZB.part(m, "PostL", Vector3.new(2, 14, 2), CFrame.new(pos + Vector3.new(-12, 7, 0)), ZONE.MetalColor, Enum.Material.Metal)
	ZB.part(m, "PostR", Vector3.new(2, 14, 2), CFrame.new(pos + Vector3.new( 12, 7, 0)), ZONE.MetalColor, Enum.Material.Metal)

	-- Laser beam (the danger)
	local laser = ZB.part(m, "Laser", Vector3.new(24, 1, 0.5),
		CFrame.new(pos + Vector3.new(0, 7, 0)), color, Enum.Material.Neon, 0, false)
	ZB.addPointLight(laser, color, 4, 25)

	-- Top connectors
	ZB.part(m, "TopBar", Vector3.new(26, 1, 2), CFrame.new(pos + Vector3.new(0, 14.5, 0)), ZONE.MetalColor, Enum.Material.Metal)

	-- Damage on touch
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local stunEvent = ReplicatedStorage:FindFirstChild("StunPlayer")
	local cooldowns = {}

	laser.Touched:Connect(function(hit)
		local char = hit.Parent
		local player = Players:GetPlayerFromCharacter(char)
		if not player or cooldowns[player.UserId] then return end
		cooldowns[player.UserId] = true
		local hum = char:FindFirstChild("Humanoid")
		if hum then
			hum.Health -= 20
			if stunEvent then stunEvent:FireClient(player) end
		end
		task.delay(1.5, function() cooldowns[player.UserId] = nil end)
	end)

	-- Scan: laser moves up and down
	task.spawn(function()
		while laser.Parent do
			local tUp = TweenService:Create(laser,
				TweenInfo.new(1.5, Enum.EasingStyle.Sine),
				{ CFrame = CFrame.new(pos + Vector3.new(0, 12, 0)) })
			tUp:Play(); tUp.Completed:Wait()
			local tDown = TweenService:Create(laser,
				TweenInfo.new(1.5, Enum.EasingStyle.Sine),
				{ CFrame = CFrame.new(pos + Vector3.new(0, 2, 0)) })
			tDown:Play(); tDown.Completed:Wait()
		end
	end)

	obsCount += 1
	return m
end

-- Scatter laser walls
for i = 1, 14 do
	local angle = math.random() * math.pi * 2
	local dist = 60 + math.random() * (ZONE.Radius - 100)
	local pos = C + Vector3.new(math.cos(angle)*dist, 0, math.sin(angle)*dist)
	createLaserWall(pos, randomNeon())
end

print("  ✓ Laser walls: " .. obsCount)

------------------------------------------------------------
-- DATA STREAM PARTICLES
------------------------------------------------------------
for i = 1, 10 do
	local angle = math.random() * math.pi * 2
	local dist = math.random(30, ZONE.Radius - 40)
	local pos = C + Vector3.new(math.cos(angle)*dist, 6, math.sin(angle)*dist)

	local emitter = ZB.part(world, "DataStream", Vector3.new(1,1,1), CFrame.new(pos),
		ZONE.NeonBlue, Enum.Material.Neon, 1, false)
	ZB.makeParticles(emitter, "sparks")
end

------------------------------------------------------------
-- CENTRAL CORE (big spinning CPU tower)
------------------------------------------------------------
print("  Building central core...")

local corePos = C + Vector3.new(0, 0, 0)
local coreM = ZB.model(world, "CentralCore")

-- Outer ring base
ZB.part(coreM, "RingBase", Vector3.new(60, 4, 60),
	CFrame.new(corePos + Vector3.new(0, 2, 0)),
	ZONE.MetalColor, Enum.Material.Metal)
-- Core column
ZB.part(coreM, "Column", Vector3.new(12, 60, 12),
	CFrame.new(corePos + Vector3.new(0, 30, 0)),
	Color3.fromRGB(10,10,20), Enum.Material.Metal)

-- Rotating rings at different heights
for tier = 1, 4 do
	local ringColor = tier % 2 == 0 and ZONE.NeonBlue or ZONE.NeonPurple
	local ring = ZB.part(coreM, "CoreRing" .. tier,
		Vector3.new(40, 2, 40),
		CFrame.new(corePos + Vector3.new(0, tier * 14, 0)),
		ringColor, Enum.Material.Neon, 0.2)
	ZB.addPointLight(ring, ringColor, 4, 60)
	local axis = tier % 2 == 0 and 0 or 1
	task.spawn(function()
		local t0 = tick()
		while ring.Parent do
			local elapsed = tick() - t0
			local y = corePos.Y + tier * 14
			local angle2 = elapsed * (1 + tier * 0.2)
			ring.CFrame = CFrame.new(corePos + Vector3.new(0, y, 0)) * CFrame.Angles(axis == 0 and angle2 or 0, angle2 * 0.5, axis == 1 and angle2 or 0)
			task.wait(0.03)
		end
	end)
end

-- Massive top beacon
local topBeacon = ZB.part(coreM, "TopBeacon", Vector3.new(8,8,8),
	CFrame.new(corePos + Vector3.new(0, 63, 0)),
	ZONE.NeonGreen, Enum.Material.Neon)
topBeacon.Shape = Enum.PartType.Ball
ZB.addPointLight(topBeacon, ZONE.NeonGreen, 10, 120)
ZB.makeRotating(topBeacon, 3)

print("  ✓ Central core built")

------------------------------------------------------------
-- COINS
------------------------------------------------------------
print("  Scattering coins...")

local coinCount = ZB.scatterCoins(world, C, ZONE.Radius - 30, 80)
-- Coins on floating platforms
for _, ppos in ipairs(platformPositions) do
	ZB.createCoin(world, ppos + Vector3.new(0, 5, 0))
end
-- Coin ring around central core
ZB.coinRing(world, corePos + Vector3.new(0, 5, 0), 40, 16)
-- Coins inside boost tunnels
ZB.coinRow(world, C + Vector3.new(-60, 4, -90), C + Vector3.new(-60, 4, -270), 10)
ZB.coinRow(world, C + Vector3.new(90, 4, 60), C + Vector3.new(250, 4, 60), 10)

print("  ✓ Coins placed: " .. (coinCount + platCount + 16 + 10 + 10))

-- Powerups scattered across the whole zone (grab them off floating platforms, inside tunnels)
ZB.spawnPowerups(world, C, ZONE.Radius - 20, 14)

print("✅ Cyber Zone Complete!")
print("   🔲 Dark grid floor with neon circuit traces")
print("   🏙️ " .. #towerData .. " neon cyber towers")
print("   🖥️ " .. #holoTexts .. " holographic displays")
print("   🌀 " .. platCount .. " floating platforms")
print("   ⚡ 2 speed boost tunnels")
print("   🔴 " .. obsCount .. " scanning laser wall obstacles")
print("   🌐 Central spinning CPU core")
