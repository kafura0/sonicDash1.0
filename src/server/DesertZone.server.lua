--[[
	DESERT ZONE
	Vast sandy desert with dunes, an oasis, ancient pyramid, rock formations,
	and rolling tumbleweeds. Hot, harsh, beautiful.
	Center: (0, 0, -5500) | Radius: 400 studs
	Uses ZoneBuilder module.
]]

local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local ZB = require(script.Parent.ZoneBuilder)

print("🏜️ Building Desert Zone...")

local world = Workspace:WaitForChild("World")

local ZONE = {
	Center     = Vector3.new(0, 0, -5500),
	Radius     = 400,
	SandColor  = Color3.fromRGB(238, 203, 140),
	RockColor  = Color3.fromRGB(180, 140, 100),
	DarkRock   = Color3.fromRGB(130, 100, 70),
	StoneColor = Color3.fromRGB(200, 170, 120),
}

local C = ZONE.Center

------------------------------------------------------------
-- GROUND
------------------------------------------------------------
ZB.createGround(world, C, ZONE.Radius, Enum.Material.Sand, ZONE.SandColor, 8)
ZB.createBoundary(world, C, ZONE.Radius)
print("  ✓ Ground laid")

------------------------------------------------------------
-- SAND DUNES
------------------------------------------------------------
print("  Shaping dunes...")

local duneCount = 0
local duneAngles = {}
for i = 1, 30 do
	local angle = math.random() * math.pi * 2
	local dist = 30 + math.random() * (ZONE.Radius - 60)
	local pos = C + Vector3.new(math.cos(angle)*dist, 0, math.sin(angle)*dist)

	local dW = math.random(50, 120)
	local dH = math.random(6, 22)
	local dD = math.random(40, 100)
	local dRot = math.random() * math.pi

	-- Main dune (rounded wedge shape using a ball-ish part)
	local dune = ZB.part(world, "Dune",
		Vector3.new(dW, dH, dD),
		CFrame.new(pos + Vector3.new(0, -dH * 0.3, 0)) * CFrame.Angles(0, dRot, 0),
		ZONE.SandColor, Enum.Material.Sand)
	dune.Shape = Enum.PartType.Block
	duneCount += 1

	-- Windswept crest (slightly different shade on top)
	ZB.part(world, "DuneCrest",
		Vector3.new(dW * 0.6, dH * 0.2, dD * 0.15),
		CFrame.new(pos + Vector3.new(0, dH * 0.5, -dD*0.3)) * CFrame.Angles(0, dRot, 0),
		Color3.fromRGB(250, 220, 160), Enum.Material.Sand)
end

print("  ✓ Dunes: " .. duneCount)

------------------------------------------------------------
-- ANCIENT PYRAMID
------------------------------------------------------------
print("  Raising pyramid...")

local pyrCenter = C + Vector3.new(60, 0, -40)
local pyrTiers = 6
local pyrBase = 80

for tier = 0, pyrTiers - 1 do
	local w = pyrBase - tier * (pyrBase / pyrTiers)
	local y = tier * 10
	ZB.part(world, "PyramidTier",
		Vector3.new(w, 10, w),
		CFrame.new(pyrCenter + Vector3.new(0, y + 5, 0)),
		ZONE.StoneColor, Enum.Material.Sandstone)
end

-- Pyramid peak
ZB.part(world, "PyramidPeak",
	Vector3.new(6, 8, 6),
	CFrame.new(pyrCenter + Vector3.new(0, pyrTiers * 10 + 4, 0)),
	Color3.fromRGB(255, 200, 50), Enum.Material.Neon)

-- Pyramid entrance
ZB.part(world, "PyramidDoor",
	Vector3.new(10, 14, 3),
	CFrame.new(pyrCenter + Vector3.new(0, 7, -pyrBase/2 + 1)),
	Color3.fromRGB(40,30,20), Enum.Material.SmoothPlastic)

-- Guardian statues flanking the door
for _, side in ipairs({-18, 18}) do
	local statuePos = pyrCenter + Vector3.new(side, 0, -pyrBase/2 - 2)
	local m = ZB.model(world, "GuardianStatue")
	ZB.part(m, "Base", Vector3.new(6,3,6), CFrame.new(statuePos + Vector3.new(0,1.5,0)), ZONE.StoneColor, Enum.Material.Sandstone)
	ZB.part(m, "Body", Vector3.new(4,12,4), CFrame.new(statuePos + Vector3.new(0,10,0)), ZONE.StoneColor, Enum.Material.Sandstone)
	ZB.part(m, "Head", Vector3.new(5,5,5), CFrame.new(statuePos + Vector3.new(0,18,0)), ZONE.StoneColor, Enum.Material.Sandstone)
	-- Eyes glow
	local eye = ZB.part(m, "Eye", Vector3.new(1.5,1.5,0.5),
		CFrame.new(statuePos + Vector3.new(1.2, 18.5, -2.5)),
		Color3.fromRGB(255,160,0), Enum.Material.Neon, 0, false)
	ZB.addPointLight(eye, Color3.fromRGB(255,160,0), 3, 25)
	ZB.part(m, "Eye2", Vector3.new(1.5,1.5,0.5),
		CFrame.new(statuePos + Vector3.new(-1.2, 18.5, -2.5)),
		Color3.fromRGB(255,160,0), Enum.Material.Neon, 0, false)
end

print("  ✓ Pyramid built")

------------------------------------------------------------
-- ROCK FORMATIONS
------------------------------------------------------------
print("  Sculpting rock formations...")

local function createRockFormation(center)
	local m = ZB.model(world, "RockFormation")
	local numRocks = math.random(3, 7)
	for i = 1, numRocks do
		local offset = Vector3.new(math.random(-20,20), 0, math.random(-20,20))
		local rockH = math.random(8, 30)
		local rockW = math.random(6, 18)
		local rock = ZB.part(m, "Rock",
			Vector3.new(rockW, rockH, rockW * 0.8),
			CFrame.new(center + offset + Vector3.new(0, rockH/2 - 2, 0)) * CFrame.Angles(0, math.random()*math.pi, math.rad(math.random(-10,10))),
			math.random(2) == 1 and ZONE.RockColor or ZONE.DarkRock,
			Enum.Material.Rock)
		rock.Shape = Enum.PartType.Block
	end
	return m
end

local rockPositions = {
	C + Vector3.new(-150, 0, 80),
	C + Vector3.new( 200, 0, 100),
	C + Vector3.new(-100, 0, -200),
	C + Vector3.new( 180, 0, -180),
	C + Vector3.new(-220, 0, -50),
	C + Vector3.new( 50,  0, 250),
}

for _, rp in ipairs(rockPositions) do
	createRockFormation(rp)
end

print("  ✓ Rock formations: " .. #rockPositions)

------------------------------------------------------------
-- OASIS
------------------------------------------------------------
print("  Growing oasis...")

local oasisCenter = C + Vector3.new(-120, 0, 120)
local oasisRadius = 40

-- Grass base
ZB.part(world, "OasisGrass",
	Vector3.new(oasisRadius*2, 0.6, oasisRadius*2),
	CFrame.new(oasisCenter + Vector3.new(0, 0.3, 0)),
	Color3.fromRGB(60,140,60), Enum.Material.Grass)

-- Water pool
local pool = ZB.part(world, "OasisPool",
	Vector3.new(oasisRadius, 0.5, oasisRadius),
	CFrame.new(oasisCenter + Vector3.new(0, 0.5, 0)),
	Color3.fromRGB(30, 120, 200), Enum.Material.Water, 0.2, false)
pool.Shape = Enum.PartType.Cylinder

-- Pool shimmer
local shimmer = Instance.new("ParticleEmitter")
shimmer.Texture = "rbxasset://textures/particles/sparkles_main.dds"
shimmer.Color = ColorSequence.new(Color3.fromRGB(100,200,255))
shimmer.Size = NumberSequence.new(0.3)
shimmer.Lifetime = NumberRange.new(1,2)
shimmer.Rate = 20
shimmer.Speed = NumberRange.new(1,3)
shimmer.SpreadAngle = Vector2.new(80,80)
shimmer.Parent = pool

-- Palm trees around oasis
for i = 1, 8 do
	local angle = (i/8) * math.pi * 2
	local dist = oasisRadius * 0.8
	local palmPos = oasisCenter + Vector3.new(math.cos(angle)*dist, 0, math.sin(angle)*dist)
	local palmH = math.random(16, 24)

	local m = ZB.model(world, "PalmTree")
	-- Trunk (slight lean)
	local leanAngle = math.rad(math.random(-15, 15))
	ZB.part(m, "Trunk", Vector3.new(1.8, palmH, 1.8),
		CFrame.new(palmPos + Vector3.new(0, palmH/2, 0)) * CFrame.Angles(leanAngle, 0, 0),
		Color3.fromRGB(120,90,50), Enum.Material.Wood)
	-- Fronds (fan of flat leaves)
	for f = 1, 6 do
		local fAngle = (f/6) * math.pi * 2
		ZB.part(m, "Frond", Vector3.new(14, 0.5, 3),
			CFrame.new(palmPos + Vector3.new(math.cos(fAngle)*4, palmH - 1, math.sin(fAngle)*4)) * CFrame.Angles(math.rad(-30), fAngle, 0),
			Color3.fromRGB(50, 160, 50), Enum.Material.Grass)
	end
end

-- Coconuts
for i = 1, 5 do
	local cPos = oasisCenter + Vector3.new(math.random(-oasisRadius,oasisRadius)*0.6, 1, math.random(-oasisRadius,oasisRadius)*0.6)
	ZB.part(world, "Coconut", Vector3.new(2,2,2), CFrame.new(cPos + Vector3.new(0,1,0)),
		Color3.fromRGB(80,50,20), Enum.Material.Wood)
end

print("  ✓ Oasis planted")

------------------------------------------------------------
-- CACTI
------------------------------------------------------------
print("  Planting cacti...")

local function createCactus(pos)
	local m = ZB.model(world, "Cactus")
	local h = math.random(8, 18)
	local col = Color3.fromRGB(60, 130, 60)
	-- Main stem
	ZB.part(m, "Stem", Vector3.new(3, h, 3), CFrame.new(pos + Vector3.new(0, h/2, 0)), col, Enum.Material.SmoothPlastic)
	-- Arms (not always)
	if math.random(2) == 1 then
		local armH = h * 0.5
		ZB.part(m, "ArmL", Vector3.new(2.5, 5, 2.5), CFrame.new(pos + Vector3.new(-4, armH, 0)), col, Enum.Material.SmoothPlastic)
		ZB.part(m, "ArmLUp", Vector3.new(2.5, 5, 2.5), CFrame.new(pos + Vector3.new(-4, armH + 5, 0)), col, Enum.Material.SmoothPlastic)
	end
	if math.random(2) == 1 then
		local armH = h * 0.6
		ZB.part(m, "ArmR", Vector3.new(2.5, 5, 2.5), CFrame.new(pos + Vector3.new(4, armH, 0)), col, Enum.Material.SmoothPlastic)
		ZB.part(m, "ArmRUp", Vector3.new(2.5, 5, 2.5), CFrame.new(pos + Vector3.new(4, armH + 5, 0)), col, Enum.Material.SmoothPlastic)
	end

	-- Cactus spine tips (hurt on touch)
	ZB.createObstacle(m, pos + Vector3.new(0, h/2, 1.6), Vector3.new(3, h, 1), col, Enum.Material.SmoothPlastic, 10, "CactusSpine")
	return m
end

local cactusCount = 0
for i = 1, 35 do
	local angle = math.random() * math.pi * 2
	local dist = 50 + math.random() * (ZONE.Radius - 80)
	local pos = C + Vector3.new(math.cos(angle)*dist, 0, math.sin(angle)*dist)
	-- Don't spawn in oasis
	local toOasis = (pos - oasisCenter).Magnitude
	if toOasis > oasisRadius + 20 then
		createCactus(pos)
		cactusCount += 1
	end
end

print("  ✓ Cacti: " .. cactusCount)

------------------------------------------------------------
-- TUMBLEWEEDS (rolling spheres)
------------------------------------------------------------
print("  Rolling tumbleweeds...")

local twColors = {Color3.fromRGB(160,120,70), Color3.fromRGB(140,100,50), Color3.fromRGB(180,140,80)}

for i = 1, 8 do
	local startAngle = math.random() * math.pi * 2
	local startDist = math.random(30, ZONE.Radius - 60)
	local startPos = C + Vector3.new(math.cos(startAngle)*startDist, 2, math.sin(startAngle)*startDist)

	local tw = ZB.part(world, "Tumbleweed", Vector3.new(5,5,5),
		CFrame.new(startPos),
		twColors[math.random(#twColors)], Enum.Material.Wood)
	tw.Shape = Enum.PartType.Ball

	-- Animate rolling across the desert
	task.spawn(function()
		while tw.Parent do
			local dir = Vector3.new(math.random()-0.5, 0, math.random()-0.5).Unit
			local dist2 = math.random(80, 200)
			local endPos = tw.Position + dir * dist2
			local dur = dist2 / 25

			local tween = TweenService:Create(tw,
				TweenInfo.new(dur, Enum.EasingStyle.Linear),
				{ CFrame = CFrame.new(endPos) * CFrame.Angles(math.rad(dur*180), math.rad(dur*90), 0) })
			tween:Play()
			tween.Completed:Wait()
			task.wait(math.random(2,5))
		end
	end)
end

print("  ✓ Tumbleweeds rolling")

------------------------------------------------------------
-- SANDSTORM PARTICLES (ambient)
------------------------------------------------------------
for i = 1, 8 do
	local angle = math.random() * math.pi * 2
	local dist = math.random(50, ZONE.Radius - 40)
	local pos = C + Vector3.new(math.cos(angle)*dist, 4, math.sin(angle)*dist)
	local emitterPart = ZB.part(world, "SandEmitter", Vector3.new(1,1,1), CFrame.new(pos),
		ZONE.SandColor, Enum.Material.SmoothPlastic, 1, false)
	ZB.makeParticles(emitterPart, "sand")
end

------------------------------------------------------------
-- OBSTACLES: Quicksand traps, rolling boulders
------------------------------------------------------------
print("  Adding desert obstacles...")

local obsCount = 0
-- Quicksand patches (slow + damage)
for i = 1, 10 do
	local angle = math.random() * math.pi * 2
	local dist = 60 + math.random() * (ZONE.Radius - 100)
	local pos = C + Vector3.new(math.cos(angle)*dist, 0.2, math.sin(angle)*dist)

	local qs = ZB.createObstacle(world, pos,
		Vector3.new(12, 0.5, 12),
		Color3.fromRGB(150,110,60), Enum.Material.Sand, 12, "Quicksand")
	qs.Transparency = 0.15
	obsCount += 1
end

-- Moving boulder hazards
for i = 1, 6 do
	local angle = math.random() * math.pi * 2
	local dist = 60 + math.random() * (ZONE.Radius - 100)
	local posA = C + Vector3.new(math.cos(angle)*dist, 5, math.sin(angle)*dist)
	local posB = posA + Vector3.new(0, 0, math.random(60, 120) * (math.random(2)==1 and 1 or -1))
	ZB.createMovingHazard(world, posA, posB, Vector3.new(8,8,8), ZONE.DarkRock, Enum.Material.Rock, 20, 18)
	obsCount += 1
end

print("  ✓ Obstacles: " .. obsCount)

------------------------------------------------------------
-- COINS
------------------------------------------------------------
print("  Scattering coins...")

local coinCount = ZB.scatterCoins(world, C, ZONE.Radius - 30, 80)
-- Trail around pyramid
ZB.coinRing(world, pyrCenter + Vector3.new(0, 3, 0), 55, 20)
-- Oasis coins (high reward for finding it)
ZB.coinRing(world, oasisCenter + Vector3.new(0, 3, 0), 20, 12)
-- Path across dunes
ZB.coinRow(world, C + Vector3.new(-200, 5, 0), C + Vector3.new(200, 5, 0), 16)

print("  ✓ Coins placed: " .. (coinCount + 20 + 12 + 16))

-- Powerups scattered across the whole zone (find them on dunes, near oasis, pyramid top)
ZB.spawnPowerups(world, C, ZONE.Radius - 20, 14)

print("✅ Desert Zone Complete!")
print("   🏜️ " .. duneCount .. " sand dunes")
print("   🔺 Ancient pyramid with guardian statues")
print("   🌴 Oasis with palm trees and water pool")
print("   🌵 " .. cactusCount .. " cacti")
print("   🌪️ Sandstorm particles and rolling tumbleweeds")
print("   ⚠️ " .. obsCount .. " obstacles (quicksand & boulders)")
