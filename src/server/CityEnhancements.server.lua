--[[
	CITY ENHANCEMENTS
	Adds: Street lights, shops, parks, underground areas, hidden magnets
]]

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local InsertService = game:GetService("InsertService")

print("✨ Adding City Enhancements...")

task.wait(5) -- Wait for radial city to build

local world = Workspace:WaitForChild("World")

------------------------------------------------------------
-- CONFIGURATION
------------------------------------------------------------
local CITY_CENTER = Vector3.new(0, 0, -1000)
local CITY_RADIUS = 400

local ENHANCEMENTS = {
	-- Street lights
	StreetLightSpacing = 40,
	StreetLightHeight = 12,

	-- Shops
	ShopDensity = 0.3, -- 30% of buildings are shops

	-- Parks
	ParkCount = 3,
	ParkSize = 50,

	-- Underground
	SewerDepth = -15,
	SubwayDepth = -25,
	UndergroundEntrances = 5,

	-- Hidden magnets
	HiddenMagnetCount = 5,
}

------------------------------------------------------------
-- HELPER: Check if in city
------------------------------------------------------------
local function isInCity(pos)
	local dx = pos.X - CITY_CENTER.X
	local dz = pos.Z - CITY_CENTER.Z
	return math.sqrt(dx*dx + dz*dz) <= CITY_RADIUS
end

------------------------------------------------------------
-- 1. STREET LIGHTS
------------------------------------------------------------
print("  Adding street lights...")

local function createStreetLight(position)
	local light = Instance.new("Model")
	light.Name = "StreetLight"
	light.Parent = world

	-- Pole
	local pole = Instance.new("Part")
	pole.Name = "Pole"
	pole.Size = Vector3.new(0.8, ENHANCEMENTS.StreetLightHeight, 0.8)
	pole.CFrame = CFrame.new(position + Vector3.new(0, ENHANCEMENTS.StreetLightHeight/2, 0))
	pole.Anchored = true
	pole.Color = Color3.fromRGB(60, 60, 60)
	pole.Material = Enum.Material.Metal
	pole.Parent = light

	-- Light fixture
	local fixture = Instance.new("Part")
	fixture.Name = "Fixture"
	fixture.Size = Vector3.new(2, 1, 2)
	fixture.CFrame = CFrame.new(position + Vector3.new(0, ENHANCEMENTS.StreetLightHeight + 0.5, 0))
	fixture.Anchored = true
	fixture.Color = Color3.fromRGB(40, 40, 40)
	fixture.Material = Enum.Material.Metal
	fixture.Shape = Enum.PartType.Cylinder
	fixture.Parent = light

	-- Light source
	local lightSource = Instance.new("PointLight")
	lightSource.Color = Color3.fromRGB(255, 230, 180)
	lightSource.Brightness = 3
	lightSource.Range = 50
	lightSource.Shadows = true
	lightSource.Parent = fixture

	-- Glow
	local glow = Instance.new("Part")
	glow.Size = Vector3.new(1.5, 0.5, 1.5)
	glow.CFrame = fixture.CFrame
	glow.Anchored = true
	glow.Color = Color3.fromRGB(255, 230, 180)
	glow.Material = Enum.Material.Neon
	glow.CanCollide = false
	glow.Transparency = 0.5
	glow.Parent = light

	return light
end

-- Place street lights at junctions and along streets
local lightCount = 0
for _, child in ipairs(world:GetChildren()) do
	if child.Name == "Junction" then
		-- 4 lights per junction (corners)
		local pos = child.Position
		for _, offset in ipairs({
			Vector3.new(15, 0, 15),
			Vector3.new(-15, 0, 15),
			Vector3.new(15, 0, -15),
			Vector3.new(-15, 0, -15),
		}) do
			if isInCity(pos + offset) then
				createStreetLight(pos + offset)
				lightCount += 1
			end
		end
	end
end

print("  ✓ Street lights: " .. lightCount)

------------------------------------------------------------
-- 2. SHOPS & STOREFRONTS
------------------------------------------------------------
print("  Adding shops and signs...")

local function createShop(building)
	if not building or not building:FindFirstChild("BuildingBase") then return end

	local base = building.BuildingBase
	local pos = base.Position
	local size = base.Size

	-- Storefront (ground level)
	local storefront = Instance.new("Part")
	storefront.Name = "Storefront"
	storefront.Size = Vector3.new(size.X - 2, 8, 0.5)
	storefront.CFrame = CFrame.new(pos.X, 4, pos.Z + size.Z/2 + 0.3)
	storefront.Anchored = true
	storefront.Color = Color3.fromRGB(180, 220, 255)
	storefront.Material = Enum.Material.Glass
	storefront.Transparency = 0.2
	storefront.Parent = building

	-- Shop sign
	local signs = {"🍕 PIZZA", "☕ CAFE", "📚 BOOKS", "👕 FASHION", "🎮 GAMES", "🍔 BURGERS", "💊 PHARMACY", "🛒 MART"}
	local signText = signs[math.random(1, #signs)]

	local signBoard = Instance.new("Part")
	signBoard.Size = Vector3.new(size.X - 4, 3, 0.5)
	signBoard.CFrame = CFrame.new(pos.X, 10, pos.Z + size.Z/2 + 1)
	signBoard.Anchored = true
	signBoard.Color = Color3.fromRGB(255, 200, 50)
	signBoard.Material = Enum.Material.Neon
	signBoard.Parent = building

	local billboard = Instance.new("SurfaceGui")
	billboard.Face = Enum.NormalId.Front
	billboard.Parent = signBoard

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = signText
	label.TextColor3 = Color3.fromRGB(0, 0, 0)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Parent = billboard

	-- Door (glowing, can enter)
	local door = Instance.new("Part")
	door.Name = "ShopDoor"
	door.Size = Vector3.new(5, 7, 0.5)
	door.CFrame = CFrame.new(pos.X, 3.5, pos.Z + size.Z/2 + 0.5)
	door.Anchored = true
	door.Color = Color3.fromRGB(100, 50, 20)
	door.Material = Enum.Material.Wood
	door.CanCollide = false -- Can walk through
	door.Parent = building

	return true
end

local shopCount = 0
for _, child in ipairs(world:GetChildren()) do
	if child.Name == "Building" and math.random() < ENHANCEMENTS.ShopDensity then
		if createShop(child) then
			shopCount += 1
		end
	end
end

print("  ✓ Shops: " .. shopCount)

------------------------------------------------------------
-- 3. PARKS (Green Spaces)
------------------------------------------------------------
print("  Creating parks...")

local function createPark(centerPos, size)
	local park = Instance.new("Model")
	park.Name = "Park"
	park.Parent = world

	-- Grass ground
	local grass = Instance.new("Part")
	grass.Name = "ParkGrass"
	grass.Size = Vector3.new(size, 0.5, size)
	grass.CFrame = CFrame.new(centerPos)
	grass.Anchored = true
	grass.Color = Color3.fromRGB(80, 180, 80)
	grass.Material = Enum.Material.Grass
	grass.Parent = park

	-- Trees
	for i = 1, 8 do
		local treePos = centerPos + Vector3.new(
			math.random(-size/2 + 5, size/2 - 5),
			0,
			math.random(-size/2 + 5, size/2 - 5)
		)

		-- Trunk
		local trunk = Instance.new("Part")
		trunk.Size = Vector3.new(2, 12, 2)
		trunk.CFrame = CFrame.new(treePos + Vector3.new(0, 6, 0))
		trunk.Anchored = true
		trunk.Color = Color3.fromRGB(101, 67, 33)
		trunk.Material = Enum.Material.Wood
		trunk.Parent = park

		-- Leaves
		local leaves = Instance.new("Part")
		leaves.Size = Vector3.new(8, 8, 8)
		leaves.Shape = Enum.PartType.Ball
		leaves.CFrame = CFrame.new(treePos + Vector3.new(0, 15, 0))
		leaves.Anchored = true
		leaves.Color = Color3.fromRGB(50, 150, 50)
		leaves.Material = Enum.Material.Grass
		leaves.Parent = park
	end

	-- Benches
	for i = 1, 4 do
		local benchPos = centerPos + Vector3.new(
			math.random(-size/2 + 10, size/2 - 10),
			0,
			math.random(-size/2 + 10, size/2 - 10)
		)

		local bench = Instance.new("Part")
		bench.Size = Vector3.new(6, 2, 2)
		bench.CFrame = CFrame.new(benchPos + Vector3.new(0, 1, 0))
		bench.Anchored = true
		bench.Color = Color3.fromRGB(139, 90, 43)
		bench.Material = Enum.Material.Wood
		bench.Parent = park
	end

	-- Fountain (center)
	local fountain = Instance.new("Part")
	fountain.Size = Vector3.new(10, 4, 10)
	fountain.Shape = Enum.PartType.Cylinder
	fountain.CFrame = CFrame.new(centerPos + Vector3.new(0, 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
	fountain.Anchored = true
	fountain.Color = Color3.fromRGB(150, 150, 200)
	fountain.Material = Enum.Material.Marble
	fountain.Parent = park

	-- Water particles
	local water = Instance.new("ParticleEmitter")
	water.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	water.Color = ColorSequence.new(Color3.fromRGB(100, 150, 255))
	water.Size = NumberSequence.new(0.5)
	water.Lifetime = NumberRange.new(2)
	water.Rate = 50
	water.Speed = NumberRange.new(10, 15)
	water.SpreadAngle = Vector2.new(30, 30)
	water.Parent = fountain

	return park
end

-- Create parks in random locations
for i = 1, ENHANCEMENTS.ParkCount do
	local angle = (i / ENHANCEMENTS.ParkCount) * math.pi * 2
	local distance = CITY_RADIUS * 0.6
	local parkPos = Vector3.new(
		CITY_CENTER.X + math.cos(angle) * distance,
		0.25,
		CITY_CENTER.Z + math.sin(angle) * distance
	)

	createPark(parkPos, ENHANCEMENTS.ParkSize)
end

print("  ✓ Parks: " .. ENHANCEMENTS.ParkCount)

------------------------------------------------------------
-- 4. UNDERGROUND AREAS
------------------------------------------------------------
print("  Creating underground network...")

local function createSewerEntrance(position)
	-- Manhole cover
	local manhole = Instance.new("Part")
	manhole.Name = "ManholeEntrance"
	manhole.Size = Vector3.new(4, 0.5, 4)
	manhole.CFrame = CFrame.new(position)
	manhole.Anchored = true
	manhole.Color = Color3.fromRGB(80, 80, 80)
	manhole.Material = Enum.Material.Metal
	manhole.Parent = world

	local label = Instance.new("SurfaceGui")
	label.Face = Enum.NormalId.Top
	label.Parent = manhole

	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1, 0, 1, 0)
	text.BackgroundTransparency = 1
	text.Text = "⬇️ SEWER"
	text.TextColor3 = Color3.fromRGB(255, 255, 0)
	text.Font = Enum.Font.GothamBold
	text.TextScaled = true
	text.Parent = label

	-- Teleport to underground
	manhole.Touched:Connect(function(hit)
		local character = hit.Parent
		local player = Players:GetPlayerFromCharacter(character)
		if player then
			local root = character:FindFirstChild("HumanoidRootPart")
			if root then
				-- Teleport to sewer
				root.CFrame = CFrame.new(position + Vector3.new(0, ENHANCEMENTS.SewerDepth, 0))
			end
		end
	end)

	return manhole
end

local function createSewerNetwork()
	-- Main sewer corridor
	local sewerLength = 200
	local sewer = Instance.new("Part")
	sewer.Name = "SewerTunnel"
	sewer.Size = Vector3.new(20, 10, sewerLength)
	sewer.CFrame = CFrame.new(CITY_CENTER + Vector3.new(0, ENHANCEMENTS.SewerDepth, 0))
	sewer.Anchored = true
	sewer.Color = Color3.fromRGB(60, 60, 60)
	sewer.Material = Enum.Material.Concrete
	sewer.Parent = world

	-- Sewer water
	local water = Instance.new("Part")
	water.Name = "SewerWater"
	water.Size = Vector3.new(15, 1, sewerLength)
	water.CFrame = CFrame.new(CITY_CENTER + Vector3.new(0, ENHANCEMENTS.SewerDepth - 4, 0))
	water.Anchored = true
	water.Color = Color3.fromRGB(50, 80, 50)
	water.Material = Enum.Material.Water
	water.Transparency = 0.5
	water.CanCollide = false
	water.Parent = world

	-- Dim lighting
	local sewerLight = Instance.new("PointLight")
	sewerLight.Color = Color3.fromRGB(150, 150, 100)
	sewerLight.Brightness = 1
	sewerLight.Range = 60
	sewerLight.Parent = sewer

	-- Exit ladder
	local ladder = Instance.new("Part")
	ladder.Name = "SewerExit"
	ladder.Size = Vector3.new(3, 20, 1)
	ladder.CFrame = CFrame.new(CITY_CENTER + Vector3.new(0, ENHANCEMENTS.SewerDepth + 10, sewerLength/2 - 10))
	ladder.Anchored = true
	ladder.Color = Color3.fromRGB(120, 120, 120)
	ladder.Material = Enum.Material.Metal
	ladder.Parent = world

	ladder.Touched:Connect(function(hit)
		local character = hit.Parent
		local player = Players:GetPlayerFromCharacter(character)
		if player then
			local root = character:FindFirstChild("HumanoidRootPart")
			if root then
				-- Teleport back to surface
				root.CFrame = CFrame.new(CITY_CENTER + Vector3.new(0, 5, 0))
			end
		end
	end)

	return sewer
end

-- Create underground network
createSewerNetwork()

-- Create entrances
local entranceCount = 0
for i = 1, ENHANCEMENTS.UndergroundEntrances do
	local angle = (i / ENHANCEMENTS.UndergroundEntrances) * math.pi * 2
	local distance = CITY_RADIUS * 0.4
	local entrancePos = Vector3.new(
		CITY_CENTER.X + math.cos(angle) * distance,
		0.25,
		CITY_CENTER.Z + math.sin(angle) * distance
	)

	if isInCity(entrancePos) then
		createSewerEntrance(entrancePos)
		entranceCount += 1
	end
end

print("  ✓ Sewer network with " .. entranceCount .. " entrances")

------------------------------------------------------------
-- 5. HIDDEN MAGNETS IN BUILDINGS
------------------------------------------------------------
print("  Hiding magnets in buildings...")

local function hidemagnetInBuilding(building)
	if not building or not building:FindFirstChild("BuildingBase") then return false end

	local base = building.BuildingBase
	local pos = base.Position
	local height = base.Size.Y

	-- Hidden magnet inside building (floating)
	local hiddenMagnet = Instance.new("Part")
	hiddenMagnet.Name = "HiddenMagnet"
	hiddenMagnet.Size = Vector3.new(4, 4, 4)
	hiddenMagnet.Shape = Enum.PartType.Ball
	hiddenMagnet.CFrame = CFrame.new(pos + Vector3.new(0, height * 0.3, 0))
	hiddenMagnet.Anchored = true
	hiddenMagnet.Color = Color3.fromRGB(255, 215, 0) -- Gold for special
	hiddenMagnet.Material = Enum.Material.Neon
	hiddenMagnet.Parent = building

	-- Bright glow
	local glow = Instance.new("PointLight")
	glow.Color = Color3.fromRGB(255, 215, 0)
	glow.Brightness = 5
	glow.Range = 50
	glow.Parent = hiddenMagnet

	-- Rotating animation
	task.spawn(function()
		while hiddenMagnet.Parent do
			hiddenMagnet.CFrame = hiddenMagnet.CFrame * CFrame.Angles(0, math.rad(2), 0)
			task.wait()
		end
	end)

	-- Sparkles
	local sparkles = Instance.new("ParticleEmitter")
	sparkles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparkles.Color = ColorSequence.new(Color3.fromRGB(255, 215, 0))
	sparkles.Size = NumberSequence.new(1)
	sparkles.Lifetime = NumberRange.new(1)
	sparkles.Rate = 30
	sparkles.Speed = NumberRange.new(3)
	sparkles.SpreadAngle = Vector2.new(180, 180)
	sparkles.Parent = hiddenMagnet

	-- Collection (big reward!)
	local collected = false
	hiddenMagnet.Touched:Connect(function(hit)
		if collected then return end

		local character = hit.Parent
		local player = Players:GetPlayerFromCharacter(character)
		if player then
			collected = true

			-- Big coin bonus
			local leaderstats = player:FindFirstChild("leaderstats")
			if leaderstats and leaderstats:FindFirstChild("Coins") then
				leaderstats.Coins.Value += 25 -- 25 coin bonus!
			end

			-- Notify
			print("💰 " .. player.Name .. " found hidden magnet! +25 coins")

			hiddenMagnet:Destroy()
		end
	end)

	return true
end

-- Hide magnets in random buildings
local hiddenMagnetCount = 0
local buildings = {}
for _, child in ipairs(world:GetChildren()) do
	if child.Name == "Building" then
		table.insert(buildings, child)
	end
end

-- Shuffle and pick random buildings
for i = 1, math.min(ENHANCEMENTS.HiddenMagnetCount, #buildings) do
	local randomIndex = math.random(1, #buildings)
	if hidemagnetInBuilding(buildings[randomIndex]) then
		hiddenMagnetCount += 1
	end
	table.remove(buildings, randomIndex)
end

print("  ✓ Hidden magnets: " .. hiddenMagnetCount .. " (25 coins each!)")

print("✅ City Enhancements Complete!")
print("   🌃 Street lights illuminate the city")
print("   🏪 Shops add life to streets")
print("   🌳 Parks provide green spaces")
print("   🕳️ Underground sewer network")
print("   💎 Hidden magnets worth 25 coins!")
