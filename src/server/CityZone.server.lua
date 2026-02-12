--[[
	OLD LINEAR CITY - DISABLED
	Using CityZoneRadial.server.lua instead
]]

return

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

print("🏙️ Building City Zone...")

local world = Workspace:WaitForChild("World")

------------------------------------------------------------
-- CONFIGURATION
------------------------------------------------------------
local CITY_CONFIG = {
	StartZ = 0,
	Length = 2000,

	-- Colors (vibrant but realistic)
	RoadColor = Color3.fromRGB(60, 60, 65),
	SidewalkColor = Color3.fromRGB(180, 180, 180),
	BuildingColors = {
		Color3.fromRGB(200, 90, 90),   -- Red brick
		Color3.fromRGB(100, 150, 200), -- Blue glass
		Color3.fromRGB(220, 200, 150), -- Beige concrete
		Color3.fromRGB(80, 120, 90),   -- Green modern
		Color3.fromRGB(150, 150, 160), -- Gray steel
	},

	-- Layout
	StreetWidth = 40,
	SidewalkWidth = 6,
	BlockSize = 80,
	BuildingHeights = {15, 25, 35, 45, 60}, -- Varied heights

	-- Goals
	CoinsToProgress = 50, -- Need 50 coins to unlock Jungle
}

------------------------------------------------------------
-- PROGRESSION SYSTEM
------------------------------------------------------------
local function createProgressionGoal()
	-- Create RemoteEvent for progression
	if not ReplicatedStorage:FindFirstChild("CheckProgression") then
		local ev = Instance.new("RemoteEvent")
		ev.Name = "CheckProgression"
		ev.Parent = ReplicatedStorage
	end

	-- Monitor coin collection
	Players.PlayerAdded:Connect(function(player)
		local leaderstats = player:WaitForChild("leaderstats")
		local coins = leaderstats:WaitForChild("Coins")

		coins.Changed:Connect(function()
			if coins.Value >= CITY_CONFIG.CoinsToProgress then
				-- Unlock Jungle portal
				player:SetAttribute("JungleUnlocked", true)

				-- Notify player
				local unlockEvent = ReplicatedStorage:FindFirstChild("WorldUnlocked")
				if unlockEvent then
					unlockEvent:FireClient(player, "jungle", "Jungle Zone")
				end
			end
		end)
	end)
end

------------------------------------------------------------
-- HELPER: Create Building with Interior
------------------------------------------------------------
local function createBuilding(position, width, depth, height, colorIndex)
	local buildingModel = Instance.new("Model")
	buildingModel.Name = "Building"
	buildingModel.Parent = world

	local color = CITY_CONFIG.BuildingColors[colorIndex]

	-- Exterior walls
	local base = Instance.new("Part")
	base.Name = "BuildingBase"
	base.Size = Vector3.new(width, height, depth)
	base.CFrame = CFrame.new(position + Vector3.new(0, height/2, 0))
	base.Anchored = true
	base.Color = color
	base.Material = Enum.Material.Concrete
	base.Parent = buildingModel

	-- Windows (front and back)
	for y = 5, height - 5, 8 do
		for x = -width/2 + 5, width/2 - 5, 8 do
			local window = Instance.new("Part")
			window.Name = "Window"
			window.Size = Vector3.new(6, 6, 0.5)
			window.CFrame = CFrame.new(position.X + x, position.Y + y, position.Z + depth/2)
			window.Anchored = true
			window.Color = Color3.fromRGB(150, 200, 255)
			window.Material = Enum.Material.Glass
			window.Transparency = 0.3
			window.Parent = buildingModel

			-- Back windows
			local windowBack = window:Clone()
			windowBack.CFrame = CFrame.new(position.X + x, position.Y + y, position.Z - depth/2)
			windowBack.Parent = buildingModel
		end
	end

	-- Simple interior floor
	local interior = Instance.new("Part")
	interior.Name = "Interior"
	interior.Size = Vector3.new(width - 2, 1, depth - 2)
	interior.CFrame = CFrame.new(position + Vector3.new(0, 2, 0))
	interior.Anchored = true
	interior.Color = Color3.fromRGB(200, 180, 160)
	interior.Material = Enum.Material.WoodPlanks
	interior.Parent = buildingModel

	-- Door
	local door = Instance.new("Part")
	door.Name = "Door"
	door.Size = Vector3.new(6, 10, 1)
	door.CFrame = CFrame.new(position.X, position.Y + 5, position.Z + depth/2)
	door.Anchored = true
	door.Color = Color3.fromRGB(100, 60, 40)
	door.Material = Enum.Material.Wood
	door.CanCollide = false -- Can walk through
	door.Parent = buildingModel

	-- Rooftop (climbable)
	local roof = Instance.new("Part")
	roof.Name = "Rooftop"
	roof.Size = Vector3.new(width, 2, depth)
	roof.CFrame = CFrame.new(position + Vector3.new(0, height, 0))
	roof.Anchored = true
	roof.Color = Color3.fromRGB(80, 80, 90)
	roof.Material = Enum.Material.Concrete
	roof.Parent = buildingModel

	-- Ladder to climb
	local ladderCount = math.floor(height / 3)
	for i = 0, ladderCount do
		local rung = Instance.new("Part")
		rung.Size = Vector3.new(4, 0.5, 2)
		rung.CFrame = CFrame.new(position.X, position.Y + i * 3, position.Z + depth/2 + 1)
		rung.Anchored = true
		rung.Color = Color3.fromRGB(150, 150, 150)
		rung.Material = Enum.Material.Metal
		rung.Parent = buildingModel
	end

	return buildingModel, roof
end

------------------------------------------------------------
-- HELPER: Create Curved Street Segment
------------------------------------------------------------
local function createCurvedStreet(startPos, endPos, width)
	local distance = (endPos - startPos).Magnitude
	local segmentCount = math.floor(distance / 10)

	for i = 0, segmentCount do
		local t = i / segmentCount
		local pos = startPos:Lerp(endPos, t)

		-- Road
		local road = Instance.new("Part")
		road.Name = "Road"
		road.Size = Vector3.new(width, 0.5, 12)
		road.CFrame = CFrame.new(pos)
		road.Anchored = true
		road.Color = CITY_CONFIG.RoadColor
		road.Material = Enum.Material.Asphalt
		road.Parent = world

		-- Lane markings
		if i % 2 == 0 then
			local line = Instance.new("Part")
			line.Size = Vector3.new(1, 0.1, 8)
			line.CFrame = CFrame.new(pos + Vector3.new(0, 0.3, 0))
			line.Anchored = true
			line.Color = Color3.fromRGB(255, 255, 0)
			line.Material = Enum.Material.Neon
			line.CanCollide = false
			line.Parent = world
		end

		-- Sidewalks
		for _, xOffset in ipairs({-width/2 - CITY_CONFIG.SidewalkWidth/2, width/2 + CITY_CONFIG.SidewalkWidth/2}) do
			local sidewalk = Instance.new("Part")
			sidewalk.Size = Vector3.new(CITY_CONFIG.SidewalkWidth, 1, 12)
			sidewalk.CFrame = CFrame.new(pos + Vector3.new(xOffset, 0.5, 0))
			sidewalk.Anchored = true
			sidewalk.Color = CITY_CONFIG.SidewalkColor
			sidewalk.Material = Enum.Material.Concrete
			sidewalk.Parent = world
		end
	end
end

------------------------------------------------------------
-- HELPER: Create Junction
------------------------------------------------------------
local function createJunction(position, size)
	local junction = Instance.new("Part")
	junction.Name = "Junction"
	junction.Size = Vector3.new(size, 0.5, size)
	junction.CFrame = CFrame.new(position)
	junction.Anchored = true
	junction.Color = CITY_CONFIG.RoadColor
	junction.Material = Enum.Material.Asphalt
	junction.Parent = world

	-- Crosswalk lines
	for i = -size/2 + 5, size/2 - 5, 10 do
		local line = Instance.new("Part")
		line.Size = Vector3.new(3, 0.1, size - 10)
		line.CFrame = CFrame.new(position + Vector3.new(i, 0.3, 0))
		line.Anchored = true
		line.Color = Color3.fromRGB(255, 255, 255)
		line.Material = Enum.Material.Neon
		line.CanCollide = false
		line.Parent = world
	end

	return junction
end

------------------------------------------------------------
-- HELPER: Create Moving Car (DANGER)
------------------------------------------------------------
local function createMovingCar(startZ, endZ, lane, speed, carColor)
	local car = Instance.new("Model")
	car.Name = "Car"
	car.Parent = world

	-- Car body
	local body = Instance.new("Part")
	body.Name = "CarBody"
	body.Size = Vector3.new(6, 4, 12)
	body.CFrame = CFrame.new(lane, 3, startZ)
	body.Anchored = true
	body.Color = carColor
	body.Material = Enum.Material.SmoothPlastic
	body.Parent = car

	-- Make it dangerous
	body.Touched:Connect(function(hit)
		local character = hit.Parent
		local player = Players:GetPlayerFromCharacter(character)
		if player then
			local humanoid = character:FindFirstChild("Humanoid")
			if humanoid then
				humanoid.Health -= 30

				-- Stun
				local stunEvent = ReplicatedStorage:FindFirstChild("StunPlayer")
				if stunEvent then
					stunEvent:FireClient(player)
				end
			end
		end
	end)

	-- Move car
	task.spawn(function()
		while body.Parent do
			body.CFrame = CFrame.new(lane, 3, startZ)
			local tween = TweenService:Create(
				body,
				TweenInfo.new((endZ - startZ) / -speed, Enum.EasingStyle.Linear),
				{CFrame = CFrame.new(lane, 3, endZ)}
			)
			tween:Play()
			tween.Completed:Wait()
			task.wait(math.random(2, 5)) -- Random gap between cars
		end
	end)

	return car
end

------------------------------------------------------------
-- BUILD CITY LAYOUT
------------------------------------------------------------
print("  Building city blocks...")

-- Main street (curved)
local mainStreetPoints = {
	Vector3.new(0, 0.25, 0),
	Vector3.new(-20, 0.25, -500),
	Vector3.new(0, 0.25, -1000),
	Vector3.new(20, 0.25, -1500),
	Vector3.new(0, 0.25, -2000),
}

for i = 1, #mainStreetPoints - 1 do
	createCurvedStreet(mainStreetPoints[i], mainStreetPoints[i + 1], CITY_CONFIG.StreetWidth)
end

-- Junctions
createJunction(Vector3.new(0, 0.25, -500), 60)
createJunction(Vector3.new(0, 0.25, -1500), 60)

-- Buildings along the street
local buildingPositions = {
	-- Left side
	{pos = Vector3.new(-40, 0, -200), w = 30, d = 30, h = 45},
	{pos = Vector3.new(-40, 0, -400), w = 25, d = 25, h = 35},
	{pos = Vector3.new(-40, 0, -700), w = 35, d = 35, h = 60},
	{pos = Vector3.new(-40, 0, -1100), w = 30, d = 30, h = 50},
	{pos = Vector3.new(-40, 0, -1700), w = 25, d = 25, h = 40},

	-- Right side
	{pos = Vector3.new(40, 0, -300), w = 28, d = 28, h = 40},
	{pos = Vector3.new(40, 0, -600), w = 32, d = 32, h = 55},
	{pos = Vector3.new(40, 0, -900), w = 30, d = 30, h = 45},
	{pos = Vector3.new(40, 0, -1300), w = 35, d = 35, h = 65},
	{pos = Vector3.new(40, 0, -1800), w = 30, d = 30, h = 50},
}

local rooftops = {}
for i, bldg in ipairs(buildingPositions) do
	local colorIndex = ((i - 1) % #CITY_CONFIG.BuildingColors) + 1
	local building, roof = createBuilding(
		bldg.pos,
		bldg.w,
		bldg.d,
		bldg.h,
		colorIndex
	)
	table.insert(rooftops, roof)
end

print("  ✓ " .. #buildingPositions .. " buildings created")

-- Highway with cars
print("  Creating highway with traffic...")
local highway = Instance.new("Part")
highway.Name = "Highway"
highway.Size = Vector3.new(60, 0.5, CITY_CONFIG.Length)
highway.CFrame = CFrame.new(0, 8, -CITY_CONFIG.Length/2)
highway.Anchored = true
highway.Color = Color3.fromRGB(50, 50, 55)
highway.Material = Enum.Material.Asphalt
highway.Parent = world

-- Spawn cars on highway
local carColors = {
	Color3.fromRGB(255, 50, 50),   -- Red
	Color3.fromRGB(50, 50, 255),   -- Blue
	Color3.fromRGB(255, 255, 50),  -- Yellow
	Color3.fromRGB(50, 255, 50),   -- Green
	Color3.fromRGB(200, 200, 200), -- Silver
}

for i = 1, 5 do
	local lane = -20 + (i - 1) * 10
	local color = carColors[i]
	createMovingCar(0, -CITY_CONFIG.Length, lane, 40, color)
end

print("  ✓ Highway traffic active")

------------------------------------------------------------
-- PLACE COINS AT SURFACE
------------------------------------------------------------
print("  Placing surface coins...")
-- (Coins already placed by World.server.lua, but we can add more)

------------------------------------------------------------
-- PLACE MAGNETS ON ROOFTOPS
------------------------------------------------------------
print("  Placing rooftop magnets...")
-- We'll update MagnetSystem to spawn on rooftops

------------------------------------------------------------
-- PROGRESSION GOAL
------------------------------------------------------------
createProgressionGoal()

print("✅ City Zone Complete!")
print("   Goal: Collect " .. CITY_CONFIG.CoinsToProgress .. " coins to unlock Jungle")
