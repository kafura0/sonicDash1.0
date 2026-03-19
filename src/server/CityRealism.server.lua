--[[
	CITY REALISM PASS
	Runs after CityEnhancements to add depth and visual richness:
	- Skyscrapers at city center (120-200 studs)
	- Parked cars along curbs
	- Street props (fire hydrants, trash cans, mailboxes, bus stops)
	- Billboard advertisements on building sides
	- Utility poles with power lines
	- Manhole steam particles
	- Animated flickering neon signs
	- Building window interior glow
	- Rooftop details (AC units, water towers, antennas)
]]

local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

task.wait(8) -- Wait for city + enhancements to finish

print("🏙️ City Realism Pass Starting...")

local world = Workspace:WaitForChild("World")

local CITY_CENTER = Vector3.new(0, 0, -450)
local CITY_RADIUS = 400

local function isInCity(pos)
	local dx = pos.X - CITY_CENTER.X
	local dz = pos.Z - CITY_CENTER.Z
	return math.sqrt(dx*dx + dz*dz) <= CITY_RADIUS
end

local function makePart(parent, name, size, cframe, color, material, transparency, canCollide)
	local p = Instance.new("Part")
	p.Name = name or "Part"
	p.Size = size
	p.CFrame = cframe
	p.Anchored = true
	p.Color = color or Color3.fromRGB(150,150,150)
	p.Material = material or Enum.Material.SmoothPlastic
	p.Transparency = transparency or 0
	p.CanCollide = canCollide ~= false  -- props are solid; runner can bump into them
	p.Parent = parent
	return p
end

------------------------------------------------------------
-- 1. SKYSCRAPERS AT CITY CENTER
------------------------------------------------------------
print("  Building skyscrapers...")

local skyscraperData = {
	{ pos = Vector3.new(-35,  0, -430), w = 26, d = 26, h = 160, color = Color3.fromRGB(80,  120, 180) }, -- Blue glass tower
	{ pos = Vector3.new( 35,  0, -430), w = 22, d = 22, h = 180, color = Color3.fromRGB(60,  60,  70)  }, -- Dark corporate
	{ pos = Vector3.new(  0,  0, -490), w = 30, d = 30, h = 200, color = Color3.fromRGB(100, 160, 210) }, -- Tallest centerpiece
	{ pos = Vector3.new(-70,  0, -470), w = 20, d = 20, h = 130, color = Color3.fromRGB(200, 200, 210) }, -- Light marble
	{ pos = Vector3.new( 70,  0, -470), w = 20, d = 20, h = 140, color = Color3.fromRGB(180, 100, 80)  }, -- Brick tower
}

for _, s in ipairs(skyscraperData) do
	local sky = Instance.new("Model")
	sky.Name = "Skyscraper"
	sky.Parent = world

	-- Core
	local core = makePart(sky, "Core", Vector3.new(s.w, s.h, s.d),
		CFrame.new(s.pos + Vector3.new(0, s.h/2, 0)), s.color, Enum.Material.Glass)
	core.Reflectance = 0.1

	-- Setback upper floors (stepped effect)
	local step1 = makePart(sky, "Step1", Vector3.new(s.w - 6, s.h * 0.3, s.d - 6),
		CFrame.new(s.pos + Vector3.new(0, s.h * 0.85, 0)), s.color, Enum.Material.SmoothPlastic)

	-- Spire
	local spire = makePart(sky, "Spire", Vector3.new(2, 20, 2),
		CFrame.new(s.pos + Vector3.new(0, s.h + 10, 0)), Color3.fromRGB(180,180,190), Enum.Material.Metal)

	-- Red warning light on spire
	local warnGlow = makePart(sky, "WarnLight", Vector3.new(2.5,2.5,2.5),
		CFrame.new(s.pos + Vector3.new(0, s.h + 21, 0)), Color3.fromRGB(255,50,50), Enum.Material.Neon)
	warnGlow.Shape = Enum.PartType.Ball
	warnGlow.CanCollide = false
	local warnPL = Instance.new("PointLight")
	warnPL.Color = Color3.fromRGB(255,50,50)
	warnPL.Brightness = 4
	warnPL.Range = 40
	warnPL.Parent = warnGlow

	-- Blink the warning light
	task.spawn(function()
		while warnGlow.Parent do
			warnGlow.Transparency = 0
			task.wait(0.8)
			warnGlow.Transparency = 1
			task.wait(0.8)
		end
	end)

	-- Windows (vertical strips)
	for row = 1, math.floor(s.h / 10) do
		for col = 1, math.floor(s.w / 8) do
			local wx = s.pos.X - s.w/2 + col * 8 - 4
			local wy = s.pos.Y + row * 10 - 5
			local win = makePart(sky, "Win", Vector3.new(5, 6, 0.2),
				CFrame.new(wx, wy, s.pos.Z + s.d/2 + 0.2),
				math.random() > 0.2 and Color3.fromRGB(255,240,180) or Color3.fromRGB(100,140,200),
				Enum.Material.Neon, 0.5, false)
			win.CanCollide = false
		end
	end

	-- Rooftop details
	-- AC unit
	makePart(sky, "AC", Vector3.new(8,4,6),
		CFrame.new(s.pos + Vector3.new(-5, s.h + 2, 3)), Color3.fromRGB(160,160,160), Enum.Material.Metal)
	-- Water tower
	local wt = makePart(sky, "WaterTower", Vector3.new(6,8,6),
		CFrame.new(s.pos + Vector3.new(7, s.h + 6, -4)), Color3.fromRGB(120,80,50), Enum.Material.Wood)
	wt.Shape = Enum.PartType.Cylinder
	-- Antenna
	makePart(sky, "Antenna", Vector3.new(0.5,12,0.5),
		CFrame.new(s.pos + Vector3.new(-8, s.h + 6, -6)), Color3.fromRGB(80,80,80), Enum.Material.Metal)
end

print("  ✓ Skyscrapers: " .. #skyscraperData)

------------------------------------------------------------
-- 2. PARKED CARS ALONG CURBS
------------------------------------------------------------
print("  Adding parked cars...")

local parkedCarColors = {
	Color3.fromRGB(30, 30, 30),    -- Black
	Color3.fromRGB(220, 220, 220), -- Silver
	Color3.fromRGB(180, 30, 30),   -- Dark red
	Color3.fromRGB(30, 60, 180),   -- Navy
	Color3.fromRGB(200, 140, 30),  -- Gold/tan
	Color3.fromRGB(50, 120, 50),   -- Green
}

local function createParkedCar(position, yRot, color)
	local car = Instance.new("Model")
	car.Name = "ParkedCar"
	car.Parent = world

	local cf = CFrame.new(position) * CFrame.Angles(0, yRot, 0)

	-- Body
	local body = makePart(car, "Body", Vector3.new(5, 2.5, 10), cf * CFrame.new(0, 1.25, 0), color, Enum.Material.SmoothPlastic)
	body.Reflectance = 0.15

	-- Roof (slightly narrower, raised)
	makePart(car, "Roof", Vector3.new(4.5, 1.5, 5.5), cf * CFrame.new(0, 3.25, 0.5), color, Enum.Material.SmoothPlastic)

	-- Windshield
	makePart(car, "Windshield", Vector3.new(4.2, 1.4, 0.2),
		cf * CFrame.new(0, 3.2, -2.2), Color3.fromRGB(180,220,255), Enum.Material.Glass, 0.3, false)

	-- Wheels (4)
	for _, wOffset in ipairs({
		Vector3.new(-2.6, 0.6, 3.2),
		Vector3.new( 2.6, 0.6, 3.2),
		Vector3.new(-2.6, 0.6,-3.2),
		Vector3.new( 2.6, 0.6,-3.2),
	}) do
		local whl = makePart(car, "Wheel", Vector3.new(1.5, 1.5, 1.5),
			cf * CFrame.new(wOffset), Color3.fromRGB(30,30,30), Enum.Material.SmoothPlastic)
		whl.Shape = Enum.PartType.Cylinder
	end

	-- Taillights
	makePart(car, "TailL", Vector3.new(1.5, 0.8, 0.2),
		cf * CFrame.new(-1.8, 1.5, 5.1), Color3.fromRGB(255,50,50), Enum.Material.Neon, 0, false)
	makePart(car, "TailR", Vector3.new(1.5, 0.8, 0.2),
		cf * CFrame.new( 1.8, 1.5, 5.1), Color3.fromRGB(255,50,50), Enum.Material.Neon, 0, false)

	return car
end

local parkedCount = 0
local GridSpacing = 70
local gridSize = math.ceil(CITY_RADIUS * 2 / GridSpacing)

for x = -gridSize/2, gridSize/2 do
	for z = -gridSize/2, gridSize/2 do
		if math.random() < 0.35 then -- 35% chance per grid spot
			-- Place along the curb of a horizontal street
			local streetX = CITY_CENTER.X + x * GridSpacing
			local streetZ = CITY_CENTER.Z + z * GridSpacing
			local curbPos = Vector3.new(streetX + math.random(-15, 15), 1, streetZ + 16) -- right side of road

			if isInCity(curbPos) then
				local color = parkedCarColors[math.random(1, #parkedCarColors)]
				createParkedCar(curbPos, math.random(2) == 1 and 0 or math.rad(180), color)
				parkedCount += 1
			end
		end
	end
end

print("  ✓ Parked cars: " .. parkedCount)

------------------------------------------------------------
-- 3. STREET PROPS
------------------------------------------------------------
print("  Scattering street props...")

local propCount = 0

local function createFireHydrant(pos)
	local m = Instance.new("Model"); m.Name = "FireHydrant"; m.Parent = world
	-- Base
	local base = makePart(m, "Base", Vector3.new(1.5,1,1.5), CFrame.new(pos + Vector3.new(0,0.5,0)), Color3.fromRGB(220,40,40), Enum.Material.SmoothPlastic)
	-- Body
	makePart(m, "Body", Vector3.new(1.2,1.5,1.2), CFrame.new(pos + Vector3.new(0,1.75,0)), Color3.fromRGB(220,40,40), Enum.Material.SmoothPlastic)
	-- Top cap
	makePart(m, "Cap", Vector3.new(1.4,0.5,1.4), CFrame.new(pos + Vector3.new(0,2.75,0)), Color3.fromRGB(180,30,30), Enum.Material.SmoothPlastic)
	-- Side nozzles
	makePart(m, "NozzL", Vector3.new(0.6,0.6,0.6), CFrame.new(pos + Vector3.new(-1,1.75,0)), Color3.fromRGB(180,30,30), Enum.Material.SmoothPlastic)
	makePart(m, "NozzR", Vector3.new(0.6,0.6,0.6), CFrame.new(pos + Vector3.new( 1,1.75,0)), Color3.fromRGB(180,30,30), Enum.Material.SmoothPlastic)
end

local function createTrashCan(pos)
	local m = Instance.new("Model"); m.Name = "TrashCan"; m.Parent = world
	local body = makePart(m, "Body", Vector3.new(2.5,3.5,2.5), CFrame.new(pos + Vector3.new(0,1.75,0)), Color3.fromRGB(60,80,60), Enum.Material.Metal)
	body.Shape = Enum.PartType.Cylinder
	makePart(m, "Lid", Vector3.new(2.8,0.4,2.8), CFrame.new(pos + Vector3.new(0,3.7,0)), Color3.fromRGB(40,60,40), Enum.Material.Metal)
	-- Overflow trash label
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.Parent = body
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1,0,1,0)
	lbl.BackgroundTransparency = 1; lbl.Text = "🗑️"; lbl.TextScaled = true; lbl.Parent = sg
end

local function createMailbox(pos)
	local m = Instance.new("Model"); m.Name = "Mailbox"; m.Parent = world
	-- Post
	makePart(m, "Post", Vector3.new(0.5,5,0.5), CFrame.new(pos + Vector3.new(0,2.5,0)), Color3.fromRGB(80,80,80), Enum.Material.Metal)
	-- Box
	local box = makePart(m, "Box", Vector3.new(3,2,2), CFrame.new(pos + Vector3.new(0,5.5,0)), Color3.fromRGB(30,60,180), Enum.Material.SmoothPlastic)
	-- Flag
	makePart(m, "Flag", Vector3.new(0.2,1.5,0.5), CFrame.new(pos + Vector3.new(1.6,6,0)), Color3.fromRGB(220,50,50), Enum.Material.SmoothPlastic)
end

local function createBusStop(pos)
	local m = Instance.new("Model"); m.Name = "BusStop"; m.Parent = world
	-- Roof
	makePart(m, "Roof", Vector3.new(10,0.5,4), CFrame.new(pos + Vector3.new(0,8,0)), Color3.fromRGB(50,100,200), Enum.Material.SmoothPlastic)
	-- Back wall
	makePart(m, "BackWall", Vector3.new(10,8,0.3), CFrame.new(pos + Vector3.new(0,4,-1.8)), Color3.fromRGB(180,220,255), Enum.Material.Glass, 0.3, false)
	-- Side wall
	makePart(m, "SideWall", Vector3.new(0.3,8,4), CFrame.new(pos + Vector3.new(-5,4,0)), Color3.fromRGB(180,220,255), Enum.Material.Glass, 0.3, false)
	-- Bench
	makePart(m, "Bench", Vector3.new(8,1,2), CFrame.new(pos + Vector3.new(0,2,-0.5)), Color3.fromRGB(139,90,43), Enum.Material.Wood)
	makePart(m, "LegL", Vector3.new(1,2,2), CFrame.new(pos + Vector3.new(-3.5,1,-0.5)), Color3.fromRGB(80,80,80), Enum.Material.Metal)
	makePart(m, "LegR", Vector3.new(1,2,2), CFrame.new(pos + Vector3.new( 3.5,1,-0.5)), Color3.fromRGB(80,80,80), Enum.Material.Metal)
	-- Sign post
	makePart(m, "SignPost", Vector3.new(0.5,10,0.5), CFrame.new(pos + Vector3.new(5,5,0)), Color3.fromRGB(60,60,60), Enum.Material.Metal)
	-- Sign board
	local sign = makePart(m, "SignBoard", Vector3.new(3,2,0.3), CFrame.new(pos + Vector3.new(5,9.5,0)), Color3.fromRGB(255,220,50), Enum.Material.SmoothPlastic)
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.Parent = sign
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1,0,1,0)
	lbl.BackgroundTransparency = 1; lbl.Text = "🚌 BUS"; lbl.TextScaled = true
	lbl.Font = Enum.Font.GothamBold; lbl.TextColor3 = Color3.fromRGB(0,0,0); lbl.Parent = sg
end

-- Scatter props on sidewalks
for x = -gridSize/2, gridSize/2 do
	for z = -gridSize/2, gridSize/2 do
		local bx = CITY_CENTER.X + x * GridSpacing
		local bz = CITY_CENTER.Z + z * GridSpacing

		-- Fire hydrant (corner of each block)
		local hPos = Vector3.new(bx + 18, 0, bz + 18)
		if math.random() < 0.6 and isInCity(hPos) then
			createFireHydrant(hPos)
			propCount += 1
		end

		-- Trash can (along sidewalk)
		local tPos = Vector3.new(bx - 18, 0, bz + 5)
		if math.random() < 0.5 and isInCity(tPos) then
			createTrashCan(tPos)
			propCount += 1
		end

		-- Mailbox
		local mPos = Vector3.new(bx + 5, 0, bz - 18)
		if math.random() < 0.4 and isInCity(mPos) then
			createMailbox(mPos)
			propCount += 1
		end

		-- Bus stop (less frequent)
		local bsPos = Vector3.new(bx, 0, bz + 20)
		if math.random() < 0.12 and isInCity(bsPos) then
			createBusStop(bsPos)
			propCount += 1
		end
	end
end

print("  ✓ Street props: " .. propCount)

------------------------------------------------------------
-- 4. BILLBOARD ADVERTISEMENTS
------------------------------------------------------------
print("  Adding billboards...")

local adTexts = {
	{ "🚀 SPEED BOOST\nSHOP NOW!", Color3.fromRGB(255,50,50) },
	{ "💎 SONIC DASH\nBEST GAME", Color3.fromRGB(50,150,255) },
	{ "🍔 BIG BURGER\nOPEN 24/7", Color3.fromRGB(255,150,50) },
	{ "🎮 ARCADE ZONE\nFLOOR 3 →", Color3.fromRGB(150,50,255) },
	{ "💰 DOUBLE COINS\nLIMITED TIME!", Color3.fromRGB(255,220,0) },
	{ "🏆 LEADERBOARD\nAREYOU #1?", Color3.fromRGB(50,255,100) },
	{ "☕ CAFE EXPRESS\n↑ UPSTAIRS", Color3.fromRGB(180,100,50) },
	{ "🔋 POWER UP!\nGRAB ONE NOW", Color3.fromRGB(50,255,200) },
}

local billboardCount = 0
for _, child in ipairs(world:GetChildren()) do
	if (child.Name == "Building" or child.Name == "Skyscraper") and math.random() < 0.25 then
		local base = child:FindFirstChild("BuildingBase") or child:FindFirstChild("Core")
		if base then
			local pos = base.Position
			local sz = base.Size
			local ad = adTexts[math.random(1, #adTexts)]

			local board = makePart(world, "Billboard", Vector3.new(sz.X * 0.8, 12, 0.5),
				CFrame.new(pos.X, pos.Y + sz.Y * 0.6 + 6, pos.Z + sz.Z/2 + 0.5),
				ad[2], Enum.Material.Neon, 0.1, false)

			local sg = Instance.new("SurfaceGui")
			sg.Face = Enum.NormalId.Front
			sg.Parent = board

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1,0,1,0)
			lbl.BackgroundTransparency = 1
			lbl.Text = ad[1]
			lbl.TextColor3 = Color3.fromRGB(255,255,255)
			lbl.Font = Enum.Font.GothamBold
			lbl.TextScaled = true
			lbl.TextStrokeTransparency = 0.5
			lbl.Parent = sg

			billboardCount += 1
		end
	end
end

print("  ✓ Billboards: " .. billboardCount)

------------------------------------------------------------
-- 5. UTILITY POLES WITH WIRES
------------------------------------------------------------
print("  Adding utility poles...")

local function createUtilityPole(pos)
	local m = Instance.new("Model"); m.Name = "UtilityPole"; m.Parent = world
	-- Main pole
	makePart(m, "Pole", Vector3.new(0.8,18,0.8),
		CFrame.new(pos + Vector3.new(0,9,0)), Color3.fromRGB(100,70,40), Enum.Material.Wood)
	-- Cross arm
	makePart(m, "Arm", Vector3.new(10,0.8,0.8),
		CFrame.new(pos + Vector3.new(0,17,0)), Color3.fromRGB(90,60,35), Enum.Material.Wood)
	-- Insulators
	for _, xOff in ipairs({-4, 0, 4}) do
		makePart(m, "Ins", Vector3.new(0.6,1.2,0.6),
			CFrame.new(pos + Vector3.new(xOff, 16.5, 0)), Color3.fromRGB(200,180,140), Enum.Material.SmoothPlastic)
	end
end

local function createWire(fromPos, toPos)
	local mid = (fromPos + toPos) / 2
	local len = (toPos - fromPos).Magnitude
	local dir = (toPos - fromPos).Unit
	local wire = makePart(world, "Wire", Vector3.new(0.15, 0.15, len),
		CFrame.new(mid, mid + dir) * CFrame.new(0, -1, 0),
		Color3.fromRGB(30,30,30), Enum.Material.Metal, 0, false)
	wire.CanCollide = false
end

local poleCount = 0
local polePositions = {}

for x = -gridSize/2, gridSize/2, 2 do
	for z = -gridSize/2, gridSize/2, 2 do
		local pos = Vector3.new(
			CITY_CENTER.X + x * GridSpacing + 20,
			0,
			CITY_CENTER.Z + z * GridSpacing
		)
		if isInCity(pos) and math.random() < 0.5 then
			createUtilityPole(pos)
			table.insert(polePositions, pos)
			poleCount += 1
		end
	end
end

-- Connect nearby poles with wires
for i, p1 in ipairs(polePositions) do
	for j = i+1, #polePositions do
		local p2 = polePositions[j]
		local dist = (p2 - p1).Magnitude
		if dist < GridSpacing * 2.2 and dist > 10 then
			createWire(p1 + Vector3.new(0,17,0), p2 + Vector3.new(0,17,0))
		end
	end
end

print("  ✓ Utility poles: " .. poleCount)

------------------------------------------------------------
-- 6. MANHOLE STEAM PARTICLES
------------------------------------------------------------
print("  Adding manhole steam...")

local steamCount = 0
for _, child in ipairs(world:GetChildren()) do
	if child.Name == "ManholeEntrance" then
		local steam = Instance.new("ParticleEmitter")
		steam.Texture = "rbxasset://textures/particles/smoke_main.dds"
		steam.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(200,200,200)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255,255,255)),
		})
		steam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.3),
			NumberSequenceKeypoint.new(1, 1),
		})
		steam.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(1, 3),
		})
		steam.Lifetime = NumberRange.new(2, 4)
		steam.Rate = 8
		steam.Speed = NumberRange.new(4, 8)
		steam.SpreadAngle = Vector2.new(20, 20)
		steam.RotSpeed = NumberRange.new(-30, 30)
		steam.LightEmission = 0.2
		steam.Parent = child
		steamCount += 1
	end
end

print("  ✓ Steam vents: " .. steamCount)

------------------------------------------------------------
-- 7. FLICKERING NEON SIGNS ON SHOPS
------------------------------------------------------------
print("  Animating shop signs...")

local flickerCount = 0
for _, child in ipairs(world:GetChildren()) do
	if child.Name == "Building" then
		local signBoard = child:FindFirstChild("Storefront") and child:FindFirstChild("Storefront", true)
		-- Find neon signboards
		for _, part in ipairs(child:GetDescendants()) do
			if part:IsA("Part") and part.Material == Enum.Material.Neon and part.Size.Y >= 2 and math.random() < 0.3 then
				-- Animate this sign
				task.spawn(function()
					local baseColor = part.Color
					local dimColor = Color3.new(baseColor.R * 0.3, baseColor.G * 0.3, baseColor.B * 0.3)
					while part.Parent do
						task.wait(math.random() * 4 + 2) -- Random delay
						-- Quick flicker
						for _ = 1, math.random(1,3) do
							part.Color = dimColor
							task.wait(0.05)
							part.Color = baseColor
							task.wait(0.05)
						end
					end
				end)
				flickerCount += 1
				break
			end
		end
	end
end

print("  ✓ Flickering signs: " .. flickerCount)

------------------------------------------------------------
-- 8. BUILDING WINDOW INTERIOR GLOW
------------------------------------------------------------
print("  Adding window interior glow...")

local glowCount = 0
for _, child in ipairs(world:GetChildren()) do
	if child.Name == "Building" then
		local base = child:FindFirstChild("BuildingBase")
		if base and math.random() < 0.6 then
			-- Add warm interior light from window faces
			local interiorLight = Instance.new("SurfaceLight")
			interiorLight.Color = Color3.fromRGB(255, 240, 200)
			interiorLight.Brightness = 2
			interiorLight.Range = 20
			interiorLight.Angle = 90
			interiorLight.Face = Enum.NormalId.Front
			interiorLight.Parent = base
			glowCount += 1
		end
	end
end

print("  ✓ Window glow applied to: " .. glowCount .. " buildings")

------------------------------------------------------------
-- 9. ROOFTOP AC UNITS ON REGULAR BUILDINGS
------------------------------------------------------------
print("  Adding rooftop details...")

local rooftopCount = 0
for _, child in ipairs(world:GetChildren()) do
	if child.Name == "Building" then
		local roof = child:FindFirstChild("Rooftop")
		if roof then
			local rpos = roof.Position
			local rsz = roof.Size

			if math.random() < 0.7 then
				-- AC unit
				makePart(child, "AC", Vector3.new(3,2,2),
					CFrame.new(rpos + Vector3.new(math.random(-rsz.X/2+2, rsz.X/2-2), 1.5, math.random(-rsz.Z/2+2, rsz.Z/2-2))),
					Color3.fromRGB(170,170,170), Enum.Material.Metal)
				rooftopCount += 1
			end

			if math.random() < 0.3 then
				-- Small antenna
				makePart(child, "Antenna", Vector3.new(0.4,5,0.4),
					CFrame.new(rpos + Vector3.new(rsz.X/2 - 2, 3, rsz.Z/2 - 2)),
					Color3.fromRGB(80,80,80), Enum.Material.Metal)
			end

			if math.random() < 0.2 then
				-- Water tower
				local wt = makePart(child, "WaterTower", Vector3.new(4,6,4),
					CFrame.new(rpos + Vector3.new(-rsz.X/4, 4, 0)),
					Color3.fromRGB(120,80,50), Enum.Material.Wood)
				wt.Shape = Enum.PartType.Cylinder
			end
		end
	end
end

print("  ✓ Rooftop details: " .. rooftopCount .. " buildings")

------------------------------------------------------------
-- 10. AMBIENT GROUND HAZE LAYER
------------------------------------------------------------
-- Thin semi-transparent fog layer at street level to add depth
local hazeCount = 0
for x = -3, 3 do
	for z = -3, 3 do
		local hpos = Vector3.new(CITY_CENTER.X + x*120, 2, CITY_CENTER.Z + z*120)
		if isInCity(hpos) then
			local haze = makePart(world, "GroundHaze", Vector3.new(100, 1, 100),
				CFrame.new(hpos), Color3.fromRGB(180, 190, 220), Enum.Material.SmoothPlastic, 0.92, false)
			haze.CanCollide = false
			hazeCount += 1
		end
	end
end

print("  ✓ Ground haze tiles: " .. hazeCount)

------------------------------------------------------------
-- 11. SOLID CITY GROUND PLANE (makes ALL roads runnable)
-- Fills the gaps between road tiles so players never fall through
------------------------------------------------------------
print("  Laying solid city ground...")

-- Single large flat ground slab under the whole city
-- Sits at Y = 0 (road tiles are at Y=0.25, so this is just below them
-- but still provides collision in the gaps)
local cityGround = Instance.new("Part")
cityGround.Name = "CityGround"
cityGround.Size = Vector3.new(CITY_RADIUS * 2 + 40, 1, CITY_RADIUS * 2 + 40)
cityGround.CFrame = CFrame.new(CITY_CENTER + Vector3.new(0, -0.5, 0))
cityGround.Anchored = true
cityGround.Color = Color3.fromRGB(55, 55, 60)       -- matches road asphalt color
cityGround.Material = Enum.Material.Asphalt
cityGround.CanCollide = true
cityGround.Parent = world

print("  ✓ City ground plane laid — all roads are runnable")

------------------------------------------------------------
-- 12. ROOFTOP POWERUPS
-- Powerups spawn on building rooftops — reward players who climb
------------------------------------------------------------
print("  Placing rooftop powerups...")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local POWERUP_TYPES = {
	{ name = "Magnet", color = Color3.fromRGB(255,215,0),   icon = "🧲" },
	{ name = "Speed",  color = Color3.fromRGB(0,220,255),   icon = "⚡" },
	{ name = "Shield", color = Color3.fromRGB(80,200,255),  icon = "🛡️" },
	{ name = "Grow",   color = Color3.fromRGB(180,80,255),  icon = "⬆️" },
	{ name = "Shrink", color = Color3.fromRGB(255,120,0),   icon = "⬇️" },
}

local powerupEvent = ReplicatedStorage:FindFirstChild("PowerupCollected")
if not powerupEvent then
	powerupEvent = Instance.new("RemoteEvent")
	powerupEvent.Name = "PowerupCollected"
	powerupEvent.Parent = ReplicatedStorage
end

local function spawnRooftopPowerup(rooftopPart)
	local rpos = rooftopPart.Position
	local rsz  = rooftopPart.Size
	local pos  = rpos + Vector3.new(
		math.random(-rsz.X/2 + 2, rsz.X/2 - 2),
		5,
		math.random(-rsz.Z/2 + 2, rsz.Z/2 - 2)
	)

	local pw = POWERUP_TYPES[math.random(#POWERUP_TYPES)]

	local orb = Instance.new("Part")
	orb.Name = "Powerup_" .. pw.name
	orb.Size = Vector3.new(4,4,4)
	orb.Shape = Enum.PartType.Ball
	orb.CFrame = CFrame.new(pos)
	orb.Anchored = true
	orb.Color = pw.color
	orb.Material = Enum.Material.Neon
	orb.CanCollide = false
	orb.Parent = world

	-- Glow ring
	local ring = Instance.new("Part")
	ring.Name = "PowerupRing"
	ring.Size = Vector3.new(6,0.4,6)
	ring.CFrame = CFrame.new(pos)
	ring.Anchored = true
	ring.Color = pw.color
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.4
	ring.CanCollide = false
	ring.Parent = world

	local pl = Instance.new("PointLight")
	pl.Color = pw.color
	pl.Brightness = 5
	pl.Range = 35
	pl.Parent = orb

	local bg = Instance.new("BillboardGui")
	bg.Size = UDim2.new(3,0,3,0)
	bg.StudsOffset = Vector3.new(0,3,0)
	bg.Parent = orb
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1,0,1,0)
	lbl.BackgroundTransparency = 1
	lbl.Text = pw.icon
	lbl.TextScaled = true
	lbl.Parent = bg

	-- Float + spin
	task.spawn(function()
		local t0 = tick()
		while orb.Parent do
			local e = tick() - t0
			orb.CFrame  = CFrame.new(pos + Vector3.new(0, math.sin(e*1.5)*1.5, 0)) * CFrame.Angles(0, math.rad(e*80), 0)
			ring.CFrame = CFrame.new(pos + Vector3.new(0, math.sin(e*1.5)*1.5, 0)) * CFrame.Angles(math.rad(e*40), math.rad(e*120), 0)
			task.wait(0.03)
		end
	end)

	-- Collect
	local collected = false
	orb.Touched:Connect(function(hit)
		if collected then return end
		local char = hit.Parent
		local player = Players:GetPlayerFromCharacter(char)
		if not player then return end
		collected = true

		powerupEvent:FireClient(player, pw.name)

		local hum = char:FindFirstChild("Humanoid")
		if hum then
			if pw.name == "Speed" then
				local base = hum.WalkSpeed
				hum.WalkSpeed = base * 2
				task.delay(8, function() if hum and hum.Parent then hum.WalkSpeed = base end end)
			elseif pw.name == "Shield" then
				hum.Health = math.min(hum.MaxHealth, hum.Health + 50)
			elseif pw.name == "Grow" then
				char:ScaleTo(2)
				task.delay(8, function() if char and char.Parent then char:ScaleTo(1) end end)
			elseif pw.name == "Shrink" then
				char:ScaleTo(0.5)
				task.delay(8, function() if char and char.Parent then char:ScaleTo(1) end end)
			end
		end
		print("⚡ " .. player.Name .. " grabbed rooftop " .. pw.name)
		orb:Destroy(); ring:Destroy()

		-- Respawn this rooftop powerup after a delay
		task.delay(math.random(20,40), function()
			if rooftopPart.Parent then spawnRooftopPowerup(rooftopPart) end
		end)
	end)
end

-- Place on ~40% of all rooftops (buildings + skyscrapers)
local rooftopPowerupCount = 0
for _, child in ipairs(world:GetChildren()) do
	if child.Name == "Building" or child.Name == "Skyscraper" then
		local roof = child:FindFirstChild("Rooftop") or child:FindFirstChild("Core")
		if roof and math.random() < 0.4 then
			spawnRooftopPowerup(roof)
			rooftopPowerupCount += 1
		end
	end
end

print("  ✓ Rooftop powerups: " .. rooftopPowerupCount)

print("✅ City Realism Pass Complete!")
print("   🏙️ Skyscrapers pierce the skyline")
print("   🚗 Parked cars line the streets")
print("   🔥 Fire hydrants, trash cans, mailboxes, bus stops")
print("   📢 Billboards cover the buildings")
print("   ⚡ Utility poles with wires")
print("   💨 Steam vents from manholes")
print("   💡 Neon signs flicker at night")
print("   🪟 Warm window glow from interiors")
