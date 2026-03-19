--[[
	JUNGLE ZONE
	Dense tropical jungle with ancient ruins, vines, rivers, and wildlife.
	Center: (0, 0, -3000) | Radius: 400 studs
	Uses ZoneBuilder module for shared helpers.
]]

local Workspace = game:GetService("Workspace")
local ZB = require(script.Parent.ZoneBuilder)

print("🌴 Building Jungle Zone...")

local world = Workspace:WaitForChild("World")

local ZONE = {
	Center     = Vector3.new(0, 0, -3000),
	Radius     = 400,
	Ground     = Color3.fromRGB(60, 100, 40),
	FoliageColor = Color3.fromRGB(40, 130, 40),
	DarkFoliage  = Color3.fromRGB(25, 90, 25),
	TrunkColor   = Color3.fromRGB(80, 50, 20),
	StoneColor   = Color3.fromRGB(110, 100, 90),
}

local C = ZONE.Center

------------------------------------------------------------
-- GROUND
------------------------------------------------------------
ZB.createGround(world, C, ZONE.Radius, Enum.Material.LeafyGrass, ZONE.Ground, 6)
ZB.createBoundary(world, C, ZONE.Radius)
print("  ✓ Ground laid")

------------------------------------------------------------
-- JUNGLE FLOOR TEXTURE VARIATION
-- Patches of mud, roots, undergrowth
------------------------------------------------------------
for i = 1, 40 do
	local angle = math.random() * math.pi * 2
	local dist = math.random() * (ZONE.Radius - 30)
	local pos = C + Vector3.new(math.cos(angle)*dist, 0, math.sin(angle)*dist)

	local patchType = math.random(3)
	if patchType == 1 then
		-- Mud patch
		ZB.part(world, "MudPatch",
			Vector3.new(math.random(10,25), 0.3, math.random(10,25)),
			CFrame.new(pos + Vector3.new(0, 0.2, 0)),
			Color3.fromRGB(80,50,20), Enum.Material.Sand, 0)
	elseif patchType == 2 then
		-- Undergrowth (flat green tufts)
		ZB.part(world, "Undergrowth",
			Vector3.new(math.random(8,20), 0.5, math.random(8,20)),
			CFrame.new(pos + Vector3.new(0, 0.3, 0)),
			Color3.fromRGB(35,110,35), Enum.Material.Grass, 0, false)
	else
		-- Root system (raised ridge)
		ZB.part(world, "Root",
			Vector3.new(math.random(12,30), math.random(1,3), math.random(2,4)),
			CFrame.new(pos + Vector3.new(0, 1, 0)) * CFrame.Angles(0, math.random()*math.pi, 0),
			Color3.fromRGB(90,55,25), Enum.Material.Wood, 0)
	end
end

------------------------------------------------------------
-- DENSE TREE CANOPY
------------------------------------------------------------
print("  Planting trees...")

local treeCount = 0
for i = 1, 90 do
	local angle = math.random() * math.pi * 2
	local dist = 20 + math.random() * (ZONE.Radius - 40)
	local pos = C + Vector3.new(math.cos(angle)*dist, 0, math.sin(angle)*dist)
	local h = math.random(14, 28)
	local leafSize = math.random(10, 18)

	-- Vary foliage color slightly
	local lc = math.random(3) == 1 and ZONE.DarkFoliage or ZONE.FoliageColor
	ZB.createTree(world, pos, ZONE.TrunkColor, lc, leafSize, h)

	-- Extra leaf layer for tall trees
	if h > 20 then
		local midLeaves = ZB.part(world, "MidLeaves",
			Vector3.new(leafSize * 0.7, leafSize * 0.7, leafSize * 0.7),
			CFrame.new(pos + Vector3.new(0, h - 4, 0)),
			lc, Enum.Material.Grass)
		midLeaves.Shape = Enum.PartType.Ball
	end

	treeCount += 1
end

-- Add a few massive canopy trees at the edges
for i = 1, 12 do
	local angle = (i/12) * math.pi * 2
	local dist = ZONE.Radius * 0.75
	local pos = C + Vector3.new(math.cos(angle)*dist, 0, math.sin(angle)*dist)
	local h = math.random(30, 45)
	ZB.createTree(world, pos, ZONE.TrunkColor, ZONE.DarkFoliage, 22, h)
	treeCount += 1
end

print("  ✓ Trees: " .. treeCount)

------------------------------------------------------------
-- ANCIENT RUINS
------------------------------------------------------------
print("  Building ruins...")

local function createRuinPillar(pos, height, broken)
	local m = ZB.model(world, "RuinPillar")
	local actualH = broken and height * 0.6 or height
	-- Stone base
	ZB.part(m, "Base", Vector3.new(5,2,5), CFrame.new(pos + Vector3.new(0,1,0)), ZONE.StoneColor, Enum.Material.Cobblestone)
	-- Column shaft
	local shaft = ZB.part(m, "Shaft", Vector3.new(3.5, actualH, 3.5), CFrame.new(pos + Vector3.new(0, actualH/2+2, 0)), ZONE.StoneColor, Enum.Material.Cobblestone)
	shaft.Shape = Enum.PartType.Cylinder
	if not broken then
		-- Capital
		ZB.part(m, "Capital", Vector3.new(5,2,5), CFrame.new(pos + Vector3.new(0, actualH+3, 0)), ZONE.StoneColor, Enum.Material.Cobblestone)
	else
		-- Broken top fragment lying on ground
		local frag = ZB.part(m, "Fragment", Vector3.new(3.5, 4, 3.5),
			CFrame.new(pos + Vector3.new(6, 2, 3)) * CFrame.Angles(math.rad(75), math.rad(30), 0),
			ZONE.StoneColor, Enum.Material.Cobblestone)
		frag.Shape = Enum.PartType.Cylinder
	end
	return m
end

local function createRuinWall(pos, length, height, rot)
	local m = ZB.model(world, "RuinWall")
	ZB.part(m, "Wall", Vector3.new(length, height, 2.5),
		CFrame.new(pos + Vector3.new(0, height/2, 0)) * CFrame.Angles(0, rot or 0, 0),
		ZONE.StoneColor, Enum.Material.Cobblestone)
	-- Moss patches on wall
	ZB.part(m, "Moss", Vector3.new(length * 0.7, height * 0.3, 0.5),
		CFrame.new(pos + Vector3.new(-length*0.1, height*0.3, 1.5)) * CFrame.Angles(0, rot or 0, 0),
		Color3.fromRGB(50,100,40), Enum.Material.Grass, 0.2, false)
	return m
end

-- Temple entrance
local templePos = C + Vector3.new(0, 0, -50)
-- Pyramid-ish structure
for tier = 0, 3 do
	local w = 30 - tier * 6
	local y = tier * 8
	ZB.part(world, "TempleTier", Vector3.new(w, 8, w),
		CFrame.new(templePos + Vector3.new(0, y + 4, 0)),
		ZONE.StoneColor, Enum.Material.Cobblestone)
end
-- Temple top altar
ZB.part(world, "TempleAltar", Vector3.new(8, 4, 8),
	CFrame.new(templePos + Vector3.new(0, 36, 0)),
	Color3.fromRGB(150,130,100), Enum.Material.Marble)

-- Glowing relic on top
local relic = ZB.part(world, "TempleRelic", Vector3.new(3,3,3),
	CFrame.new(templePos + Vector3.new(0, 40, 0)),
	Color3.fromRGB(0,220,150), Enum.Material.Neon)
relic.Shape = Enum.PartType.Ball
relic.CanCollide = false
ZB.addPointLight(relic, Color3.fromRGB(0,220,150), 5, 60)
ZB.makeRotating(relic, 1.5)

-- Scatter pillar clusters
local ruinPositions = {
	C + Vector3.new(-100, 0, 80),
	C + Vector3.new( 120, 0, 60),
	C + Vector3.new(-80,  0, -120),
	C + Vector3.new( 150, 0, -100),
	C + Vector3.new( 60,  0, 180),
	C + Vector3.new(-160, 0, 150),
}

for _, rp in ipairs(ruinPositions) do
	-- 3-5 pillars per cluster
	for p = 1, math.random(3,5) do
		local offset = Vector3.new(math.random(-30,30), 0, math.random(-30,30))
		createRuinPillar(rp + offset, math.random(12,20), math.random(2)==1)
	end
	-- Wall fragments
	createRuinWall(rp + Vector3.new(20, 0, 0), math.random(20,35), math.random(8,14), math.random()*math.pi)
end

print("  ✓ Ruins placed")

------------------------------------------------------------
-- HANGING VINES
------------------------------------------------------------
print("  Hanging vines...")

local vineCount = 0
for i = 1, 50 do
	local angle = math.random() * math.pi * 2
	local dist = math.random() * (ZONE.Radius - 30)
	local pos = C + Vector3.new(math.cos(angle)*dist, 0, math.sin(angle)*dist)

	local vineH = math.random(8, 22)
	local startY = math.random(16, 28)
	-- Vine: thin hanging part
	local vine = ZB.part(world, "Vine", Vector3.new(0.4, vineH, 0.4),
		CFrame.new(pos + Vector3.new(0, startY - vineH/2, 0)),
		Color3.fromRGB(50, 110, 30), Enum.Material.Wood, 0, false)
	-- Small leaves cluster at base of vine
	ZB.part(world, "VineLeaves", Vector3.new(3, 2, 3),
		CFrame.new(pos + Vector3.new(0, startY - vineH, 0)),
		ZONE.FoliageColor, Enum.Material.Grass, 0, false)
	vineCount += 1
end

print("  ✓ Vines: " .. vineCount)

------------------------------------------------------------
-- RIVER
------------------------------------------------------------
print("  Carving river...")

local riverWidth = 18
local riverLength = ZONE.Radius * 1.6

-- Main river bed (slightly depressed)
ZB.part(world, "RiverBed",
	Vector3.new(riverWidth + 4, 2, riverLength),
	CFrame.new(C + Vector3.new(-80, -1.5, 0)),
	Color3.fromRGB(50, 40, 30), Enum.Material.Sand)

-- Water surface
local water = ZB.part(world, "RiverWater",
	Vector3.new(riverWidth, 0.5, riverLength),
	CFrame.new(C + Vector3.new(-80, -0.3, 0)),
	Color3.fromRGB(30, 100, 180), Enum.Material.Water, 0.2, false)

-- River banks (raised dirt lips)
ZB.part(world, "RiverBankL",
	Vector3.new(4, 3, riverLength),
	CFrame.new(C + Vector3.new(-80 - riverWidth/2 - 2, 0.5, 0)),
	Color3.fromRGB(80, 55, 25), Enum.Material.Sand)
ZB.part(world, "RiverBankR",
	Vector3.new(4, 3, riverLength),
	CFrame.new(C + Vector3.new(-80 + riverWidth/2 + 2, 0.5, 0)),
	Color3.fromRGB(80, 55, 25), Enum.Material.Sand)

-- Stone stepping-stones across the river
for i = -3, 3 do
	ZB.part(world, "SteppingStone",
		Vector3.new(math.random(3,5), 0.5, math.random(3,5)),
		CFrame.new(C + Vector3.new(-80, 0, i * 30)),
		Color3.fromRGB(130,120,110), Enum.Material.Cobblestone)
end

-- Log bridge
ZB.part(world, "LogBridge",
	Vector3.new(riverWidth + 4, 1.5, 3.5),
	CFrame.new(C + Vector3.new(-80, 0.75, -80)),
	Color3.fromRGB(100, 65, 30), Enum.Material.Wood)

print("  ✓ River carved")

------------------------------------------------------------
-- WATERFALL
------------------------------------------------------------
local wfBase = C + Vector3.new(150, 0, -200)
-- Cliff face
ZB.part(world, "WaterfallCliff",
	Vector3.new(20, 40, 6),
	CFrame.new(wfBase + Vector3.new(0, 20, 0)),
	Color3.fromRGB(80, 70, 60), Enum.Material.Rock)
-- Water sheet
local wfWater = ZB.part(world, "WaterfallSheet",
	Vector3.new(10, 40, 1),
	CFrame.new(wfBase + Vector3.new(0, 20, 3)),
	Color3.fromRGB(100, 180, 255), Enum.Material.Glass, 0.3, false)
-- Spray at base
local spray = ZB.part(world, "WaterfallSpray",
	Vector3.new(14, 1, 14),
	CFrame.new(wfBase + Vector3.new(0, 1, 5)),
	Color3.fromRGB(150, 210, 255), Enum.Material.Water, 0.4, false)
ZB.makeParticles(spray, "snow") -- reuse snow particles for mist effect

print("  ✓ Waterfall added")

------------------------------------------------------------
-- FIREFLY PARTICLES + JUNGLE ATMOSPHERE
------------------------------------------------------------
-- Floating glow particles scattered at mid-height
for i = 1, 15 do
	local angle = math.random() * math.pi * 2
	local dist = math.random(30, ZONE.Radius - 50)
	local pos = C + Vector3.new(math.cos(angle)*dist, math.random(5,15), math.sin(angle)*dist)

	local glow = ZB.part(world, "FireflyGlow", Vector3.new(1,1,1),
		CFrame.new(pos), Color3.fromRGB(180,255,100), Enum.Material.Neon, 0.1, false)
	glow.Shape = Enum.PartType.Ball
	local pl = ZB.addPointLight(glow, Color3.fromRGB(180,255,100), 2, 15)

	-- Float up and down
	task.spawn(function()
		local baseY = pos.Y
		local speed = 0.4 + math.random() * 0.6
		local offset = math.random() * math.pi * 2
		while glow.Parent do
			local t = tick()
			local y = baseY + math.sin(t * speed + offset) * 4
			glow.CFrame = CFrame.new(pos.X, y, pos.Z)
			task.wait(0.05)
		end
	end)
end

-- Leaf fall emitters near big trees
for _, child in ipairs(world:GetChildren()) do
	if child.Name == "Tree" then
		local leaves = child:FindFirstChild("Leaves")
		if leaves and math.random() < 0.4 then
			ZB.makeParticles(leaves, "leaves")
		end
	end
end

------------------------------------------------------------
-- OBSTACLES: Fallen logs, spike pits
------------------------------------------------------------
print("  Adding jungle obstacles...")

local obsCount = 0
for i = 1, 20 do
	local angle = math.random() * math.pi * 2
	local dist = 40 + math.random() * (ZONE.Radius - 80)
	local pos = C + Vector3.new(math.cos(angle)*dist, 2, math.sin(angle)*dist)

	if math.random(2) == 1 then
		-- Fallen log (roll over = stun)
		local log = ZB.createObstacle(world, pos,
			Vector3.new(math.random(14,22), 3, 3),
			Color3.fromRGB(90,55,20), Enum.Material.Wood, 0, "FallenLog")
		log.CFrame = CFrame.new(pos) * CFrame.Angles(0, math.random()*math.pi, 0)
	else
		-- Spike pit floor (damage)
		ZB.createObstacle(world, pos,
			Vector3.new(6, 1, 6),
			Color3.fromRGB(60,40,20), Enum.Material.Cobblestone, 15, "SpikePit")
		-- Spikes (visual)
		for s = 1, 5 do
			ZB.part(world, "Spike", Vector3.new(0.5, math.random(3,5), 0.5),
				CFrame.new(pos + Vector3.new(math.random(-2,2), 3, math.random(-2,2))),
				Color3.fromRGB(80,80,80), Enum.Material.Metal)
		end
	end
	obsCount += 1
end

print("  ✓ Obstacles: " .. obsCount)

------------------------------------------------------------
-- COINS
------------------------------------------------------------
print("  Scattering coins...")

-- Scattered coins
local coinCount = ZB.scatterCoins(world, C, ZONE.Radius - 30, 80)
-- Coin trail along the river
ZB.coinRow(world, C + Vector3.new(-80, 1, -150), C + Vector3.new(-80, 1, 150), 15)
-- Coin ring around temple
ZB.coinRing(world, templePos + Vector3.new(0, 3, 0), 40, 16)
-- Coins on temple tiers
ZB.coinRow(world, templePos + Vector3.new(-10, 32, 0), templePos + Vector3.new(10, 32, 0), 5)

print("  ✓ Coins placed: " .. (coinCount + 15 + 16 + 5))

-- Powerups scattered across the whole zone (including on ruins/treetops)
ZB.spawnPowerups(world, C, ZONE.Radius - 20, 14)

print("✅ Jungle Zone Complete!")
print("   🌴 Dense canopy, " .. treeCount .. " trees")
print("   🏛️ Ancient ruins and temple pyramid")
print("   🌊 River with stepping stones and log bridge")
print("   🌿 Hanging vines and fireflies")
print("   ⚠️ " .. obsCount .. " obstacles (logs & spike pits)")
