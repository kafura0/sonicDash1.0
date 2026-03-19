--[[
	SNOW ZONE
	Frozen mountain landscape with ice caves, frozen ponds, snowdrifts,
	blizzard atmosphere, and avalanche hazards.
	Center: (0, 0, -8000) | Radius: 400 studs
	Uses ZoneBuilder module.
]]

local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local ZB = require(script.Parent.ZoneBuilder)

print("❄️ Building Snow Zone...")

local world = Workspace:WaitForChild("World")

local ZONE = {
	Center    = Vector3.new(0, 0, -8000),
	Radius    = 400,
	SnowColor = Color3.fromRGB(230, 240, 255),
	IceColor  = Color3.fromRGB(160, 210, 240),
	RockColor = Color3.fromRGB(100, 100, 110),
	TreeSnow  = Color3.fromRGB(240, 248, 255),
}

local C = ZONE.Center

------------------------------------------------------------
-- GROUND
------------------------------------------------------------
ZB.createGround(world, C, ZONE.Radius, Enum.Material.Snow, ZONE.SnowColor, 6)
ZB.createBoundary(world, C, ZONE.Radius)
print("  ✓ Ground laid")

------------------------------------------------------------
-- SNOWDRIFTS
------------------------------------------------------------
print("  Sculpting snowdrifts...")

local driftCount = 0
for i = 1, 35 do
	local angle = math.random() * math.pi * 2
	local dist = 20 + math.random() * (ZONE.Radius - 40)
	local pos = C + Vector3.new(math.cos(angle)*dist, 0, math.sin(angle)*dist)

	local w = math.random(20, 80)
	local h = math.random(3, 14)
	local d = math.random(15, 60)

	ZB.part(world, "Snowdrift",
		Vector3.new(w, h, d),
		CFrame.new(pos + Vector3.new(0, -h*0.3, 0)) * CFrame.Angles(0, math.random()*math.pi, math.rad(math.random(-5,5))),
		ZONE.SnowColor, Enum.Material.Snow)

	-- Crust glint
	ZB.part(world, "SnowGlint",
		Vector3.new(w*0.7, 0.5, d*0.5),
		CFrame.new(pos + Vector3.new(0, h*0.5, -d*0.1)) * CFrame.Angles(0, math.random()*math.pi, 0),
		Color3.fromRGB(255,255,255), Enum.Material.Ice, 0.5, false)

	driftCount += 1
end

print("  ✓ Snowdrifts: " .. driftCount)

------------------------------------------------------------
-- MOUNTAIN BACKDROP (ring of cliffs/peaks)
------------------------------------------------------------
print("  Raising mountains...")

for i = 1, 14 do
	local angle = (i/14) * math.pi * 2
	local dist = ZONE.Radius * 0.82
	local pos = C + Vector3.new(math.cos(angle)*dist, 0, math.sin(angle)*dist)
	local peakH = math.random(60, 120)

	-- Mountain body
	ZB.part(world, "Mountain",
		Vector3.new(math.random(50,90), peakH, math.random(50,90)),
		CFrame.new(pos + Vector3.new(0, peakH/2 - 5, 0)) * CFrame.Angles(0, math.random()*math.pi, math.rad(math.random(-8,8))),
		ZONE.RockColor, Enum.Material.Rock)

	-- Snow cap
	ZB.part(world, "MountainCap",
		Vector3.new(math.random(25,45), peakH * 0.35, math.random(25,45)),
		CFrame.new(pos + Vector3.new(0, peakH * 0.7, 0)),
		ZONE.SnowColor, Enum.Material.Snow)
end

print("  ✓ Mountains: 14")

------------------------------------------------------------
-- SNOW-COVERED TREES
------------------------------------------------------------
print("  Planting snow trees...")

local treeCount = 0
for i = 1, 70 do
	local angle = math.random() * math.pi * 2
	local dist = 30 + math.random() * (ZONE.Radius * 0.7)
	local pos = C + Vector3.new(math.cos(angle)*dist, 0, math.sin(angle)*dist)

	local h = math.random(10, 22)
	local m = ZB.model(world, "SnowTree")

	-- Dark trunk
	ZB.part(m, "Trunk", Vector3.new(1.5, h, 1.5),
		CFrame.new(pos + Vector3.new(0, h/2, 0)),
		Color3.fromRGB(50, 40, 40), Enum.Material.Wood)

	-- Conical tiers (pine tree shape)
	local tiers = math.random(3, 5)
	for t = 0, tiers-1 do
		local tierW = (tiers - t) * 5 + 3
		local tierY = h * 0.5 + t * (h * 0.12)
		ZB.part(m, "Branch" .. t,
			Vector3.new(tierW, 3.5, tierW),
			CFrame.new(pos + Vector3.new(0, tierY, 0)),
			Color3.fromRGB(30,70,30), Enum.Material.Grass)
		-- Snow on branch
		ZB.part(m, "BranchSnow" .. t,
			Vector3.new(tierW * 0.8, 1.5, tierW * 0.8),
			CFrame.new(pos + Vector3.new(0, tierY + 2.5, 0)),
			ZONE.TreeSnow, Enum.Material.Snow, 0, false)
	end

	treeCount += 1
end

print("  ✓ Snow trees: " .. treeCount)

------------------------------------------------------------
-- ICE CAVE
------------------------------------------------------------
print("  Carving ice cave...")

local caveCenter = C + Vector3.new(-80, 0, 100)

-- Cave arch entrance
local archW = 24
local archH = 20

-- Left and right walls
ZB.part(world, "CaveWallL",
	Vector3.new(8, archH, 20),
	CFrame.new(caveCenter + Vector3.new(-archW/2 - 4, archH/2, 0)),
	ZONE.IceColor, Enum.Material.Ice)
ZB.part(world, "CaveWallR",
	Vector3.new(8, archH, 20),
	CFrame.new(caveCenter + Vector3.new( archW/2 + 4, archH/2, 0)),
	ZONE.IceColor, Enum.Material.Ice)

-- Arch ceiling
ZB.part(world, "CaveArch",
	Vector3.new(archW + 16, 6, 20),
	CFrame.new(caveCenter + Vector3.new(0, archH + 3, 0)),
	ZONE.IceColor, Enum.Material.Ice)

-- Cave interior (deep tunnel)
ZB.part(world, "CaveTunnel",
	Vector3.new(archW - 4, archH - 2, 120),
	CFrame.new(caveCenter + Vector3.new(0, archH/2 - 1, -60)),
	Color3.fromRGB(20, 40, 60), Enum.Material.SmoothPlastic)

-- Ice floor in cave (slippery)
ZB.part(world, "CaveFloor",
	Vector3.new(archW - 2, 0.5, 120),
	CFrame.new(caveCenter + Vector3.new(0, 0.25, -60)),
	Color3.fromRGB(140, 200, 240), Enum.Material.Ice, 0.3)

-- Glowing crystals inside cave
local crystalColors = {
	Color3.fromRGB(100,200,255),
	Color3.fromRGB(150,100,255),
	Color3.fromRGB(200,240,255),
}
for i = 1, 12 do
	local cx = math.random(-archW/2+2, archW/2-2)
	local cz = math.random(-110, -5)
	local cy = math.random(1, archH - 4)
	-- Only place on walls/ceiling
	if math.random(2) == 1 then cy = math.random(archH - 6, archH - 1) end

	local crystal = ZB.part(world, "IceCrystal",
		Vector3.new(math.random(2,5), math.random(4,10), math.random(2,5)),
		CFrame.new(caveCenter + Vector3.new(cx, cy, cz)) * CFrame.Angles(math.random()*0.5, math.random()*math.pi, math.random()*0.5),
		crystalColors[math.random(#crystalColors)], Enum.Material.Neon, 0.4, false)
	ZB.addPointLight(crystal, crystalColors[math.random(#crystalColors)], 2, 20)
end

-- Icicles hanging from cave ceiling
for i = 1, 20 do
	local ix = math.random(-archW/2+2, archW/2-2)
	local iz = math.random(-110, -5)
	local len = math.random(3, 10)
	ZB.part(world, "Icicle",
		Vector3.new(1.5, len, 1.5),
		CFrame.new(caveCenter + Vector3.new(ix, archH - len/2, iz)),
		Color3.fromRGB(180, 225, 255), Enum.Material.Ice, 0.2, false)
end

print("  ✓ Ice cave carved")

------------------------------------------------------------
-- FROZEN POND
------------------------------------------------------------
print("  Freezing pond...")

local pondCenter = C + Vector3.new(130, 0, 80)
local pondRadius = 55

-- Ice surface (semi-transparent)
local ice = ZB.part(world, "FrozenPond",
	Vector3.new(pondRadius*2, 0.5, pondRadius*2),
	CFrame.new(pondCenter + Vector3.new(0, 0.25, 0)),
	Color3.fromRGB(180, 220, 255), Enum.Material.Ice, 0.25)
ice.Shape = Enum.PartType.Cylinder

-- Dark water visible below ice
ZB.part(world, "PondWater",
	Vector3.new(pondRadius*2 - 4, 0.5, pondRadius*2 - 4),
	CFrame.new(pondCenter + Vector3.new(0, -1, 0)),
	Color3.fromRGB(20, 50, 100), Enum.Material.Water, 0.4, false)

-- Frozen reeds around edge
for i = 1, 16 do
	local angle = (i/16) * math.pi * 2
	local pos = pondCenter + Vector3.new(math.cos(angle)*(pondRadius+3), 0, math.sin(angle)*(pondRadius+3))
	local reedH = math.random(4,9)
	ZB.part(world, "Reed", Vector3.new(0.8, reedH, 0.8),
		CFrame.new(pos + Vector3.new(0, reedH/2, 0)),
		Color3.fromRGB(180,200,220), Enum.Material.Ice)
end

-- Cracked ice patches on top (visual)
for i = 1, 6 do
	local angle = math.random() * math.pi * 2
	local dist = math.random() * pondRadius * 0.8
	ZB.part(world, "IceCrack",
		Vector3.new(math.random(5,15), 0.1, math.random(2,8)),
		CFrame.new(pondCenter + Vector3.new(math.cos(angle)*dist, 0.3, math.sin(angle)*dist)) * CFrame.Angles(0, math.random()*math.pi, 0),
		Color3.fromRGB(100,150,200), Enum.Material.Ice, 0.5, false)
end

print("  ✓ Frozen pond")

------------------------------------------------------------
-- ICICLES ON TERRAIN
------------------------------------------------------------
for i = 1, 40 do
	local angle = math.random() * math.pi * 2
	local dist = 30 + math.random() * (ZONE.Radius * 0.65)
	local pos = C + Vector3.new(math.cos(angle)*dist, 0, math.sin(angle)*dist)
	local iciLen = math.random(4, 14)
	ZB.part(world, "TerrainIcicle",
		Vector3.new(math.random(1,3), iciLen, math.random(1,3)),
		CFrame.new(pos + Vector3.new(0, iciLen/2, 0)),
		Color3.fromRGB(190, 230, 255), Enum.Material.Ice, 0.1)
end

------------------------------------------------------------
-- BLIZZARD PARTICLES + SNOWFALL
------------------------------------------------------------
print("  Starting blizzard...")

-- Wide area snow emitters
for i = 1, 12 do
	local angle = (i/12) * math.pi * 2
	local dist = math.random(40, ZONE.Radius - 40)
	local pos = C + Vector3.new(math.cos(angle)*dist, 15, math.sin(angle)*dist)

	local emitter = ZB.part(world, "SnowEmitter", Vector3.new(1,1,1), CFrame.new(pos),
		ZONE.SnowColor, Enum.Material.SmoothPlastic, 1, false)
	ZB.makeParticles(emitter, "snow")
end

print("  ✓ Blizzard particles")

------------------------------------------------------------
-- OBSTACLES: Ice spikes, avalanche boulders
------------------------------------------------------------
print("  Adding snow obstacles...")

local obsCount = 0

-- Ice spike clusters
for i = 1, 15 do
	local angle = math.random() * math.pi * 2
	local dist = 50 + math.random() * (ZONE.Radius - 80)
	local pos = C + Vector3.new(math.cos(angle)*dist, 0, math.sin(angle)*dist)

	-- Cluster of 3-5 spikes
	for s = 1, math.random(3,5) do
		local offset = Vector3.new(math.random(-6,6), 0, math.random(-6,6))
		local spikeH = math.random(5, 12)
		ZB.createObstacle(world, pos + offset,
			Vector3.new(2, spikeH, 2),
			Color3.fromRGB(160, 210, 240), Enum.Material.Ice, 15, "IceSpike")
	end
	obsCount += 1
end

-- Avalanche: rolling boulders
for i = 1, 5 do
	local angle = math.random() * math.pi * 2
	local dist = 80 + math.random() * (ZONE.Radius - 120)
	local posA = C + Vector3.new(math.cos(angle)*dist, 8, math.sin(angle)*dist)
	local posB = posA + Vector3.new(0, 8, math.random(80, 160) * (math.random(2)==1 and 1 or -1))

	ZB.createMovingHazard(world, posA, posB, Vector3.new(10,10,10), ZONE.SnowColor, Enum.Material.Snow, 20, 22)
	obsCount += 1
end

print("  ✓ Obstacles: " .. obsCount)

------------------------------------------------------------
-- COINS
------------------------------------------------------------
print("  Scattering coins...")

local coinCount = ZB.scatterCoins(world, C, ZONE.Radius - 30, 80)
-- Coin trail through ice cave
ZB.coinRow(world, caveCenter + Vector3.new(-8, 3, -10), caveCenter + Vector3.new(8, 3, -100), 12)
-- Coin ring on frozen pond (risky to collect)
ZB.coinRing(world, pondCenter + Vector3.new(0, 3, 0), 40, 14)
-- Mountaintop coins (parkour reward)
ZB.coinRow(world, C + Vector3.new(-180, 30, 0), C + Vector3.new(180, 30, 0), 10)

print("  ✓ Coins placed: " .. (coinCount + 12 + 14 + 10))

-- Powerups scattered across the whole zone (find them on snowdrifts, inside cave, mountaintops)
ZB.spawnPowerups(world, C, ZONE.Radius - 20, 14)

print("✅ Snow Zone Complete!")
print("   ❄️ " .. driftCount .. " snowdrifts, 14 mountain peaks")
print("   🌲 " .. treeCount .. " snow-covered pine trees")
print("   🧊 Ice cave with glowing crystals")
print("   🏔️ Frozen pond with cracked ice")
print("   🌨️ Blizzard particle atmosphere")
print("   ⚠️ " .. obsCount .. " obstacles (ice spikes & avalanche boulders)")
