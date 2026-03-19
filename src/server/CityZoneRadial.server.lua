--[[
	RADIAL CITY ZONE
	Circular city with grid layout:
	- Multiple interconnected streets
	- Dense buildings
	- Frequent junctions
	- Runner can choose any path
	- Lane lines everywhere
]]

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

print("🏙️ Building Radial City Zone...")

-- Clean old city
local world = Workspace:WaitForChild("World")
for _, child in ipairs(world:GetChildren()) do
	if child.Name:find("Building") or child.Name:find("Road") or child.Name:find("Highway") then
		child:Destroy()
	end
end

------------------------------------------------------------
-- CONFIGURATION
------------------------------------------------------------
local CITY = {
	CenterPos = Vector3.new(0, 0, -450), -- City center (start line at Z=0, city ahead)
	Radius = 400, -- City radius

	-- Street grid
	StreetWidth = 28, -- Wider roads for gameplay (was 16)
	GridSpacing = 70, -- More spacing for wider streets (was 60)

	-- Buildings
	BuildingDensity = 0.7, -- Reduced to 70% for more open spaces
	MinBuildingHeight = 20,
	MaxBuildingHeight = 70,
	BuildingGap = 6, -- Larger gap (was 4)

	-- Colors
	RoadColor = Color3.fromRGB(55, 55, 60),
	SidewalkColor = Color3.fromRGB(160, 160, 165),
	BuildingColors = {
		Color3.fromRGB(220, 100, 100), -- Red brick
		Color3.fromRGB(100, 150, 220), -- Blue glass
		Color3.fromRGB(200, 200, 140), -- Beige
		Color3.fromRGB(90, 140, 100),  -- Green
		Color3.fromRGB(140, 140, 150), -- Gray
		Color3.fromRGB(180, 120, 90),  -- Brown
	},

	-- Traffic
	CarsPerStreet = 3,
	CarSpeed = 35,

	-- Progression
	CoinsToProgress = 50,

	-- Gameplay elements
	CoinsPerStreet = 8, -- Coins on each street segment
	ObstaclesPerStreet = 2, -- Obstacles on streets
	PowerupsPerStreet = 1, -- Powerups (boost pads, magnets)
}

------------------------------------------------------------
-- HELPER: Check if position is in city radius
------------------------------------------------------------
local function isInCity(pos)
	local dx = pos.X - CITY.CenterPos.X
	local dz = pos.Z - CITY.CenterPos.Z
	return math.sqrt(dx*dx + dz*dz) <= CITY.Radius
end

------------------------------------------------------------
-- HELPER: Create Building
------------------------------------------------------------
local function createBuilding(position, width, depth, height, colorIndex)
	if not isInCity(position) then return nil end

	local building = Instance.new("Model")
	building.Name = "Building"
	building.Parent = world

	local color = CITY.BuildingColors[colorIndex]

	-- Main structure
	local base = Instance.new("Part")
	base.Name = "BuildingBase"
	base.Size = Vector3.new(width, height, depth)
	base.CFrame = CFrame.new(position + Vector3.new(0, height/2, 0))
	base.Anchored = true
	base.Color = color
	base.Material = Enum.Material.Concrete
	base.Parent = building

	-- Windows (procedural)
	local windowSize = 4
	local windowSpacing = 6

	-- Front windows
	for y = 5, height - 5, windowSpacing do
		for x = -width/2 + 5, width/2 - 5, windowSpacing do
			local window = Instance.new("Part")
			window.Size = Vector3.new(windowSize, windowSize, 0.3)
			window.CFrame = CFrame.new(position.X + x, position.Y + y, position.Z + depth/2 + 0.3)
			window.Anchored = true
			window.Color = Color3.fromRGB(150, 200, 255)
			window.Material = Enum.Material.Glass
			window.Transparency = 0.4
			window.Parent = building
		end
	end

	-- Interior floor
	local interior = Instance.new("Part")
	interior.Size = Vector3.new(width - 2, 0.5, depth - 2)
	interior.CFrame = CFrame.new(position + Vector3.new(0, 1, 0))
	interior.Anchored = true
	interior.Color = Color3.fromRGB(180, 160, 140)
	interior.Material = Enum.Material.WoodPlanks
	interior.Parent = building

	-- Rooftop (climbable)
	local roof = Instance.new("Part")
	roof.Name = "Rooftop"
	roof.Size = Vector3.new(width, 1, depth)
	roof.CFrame = CFrame.new(position + Vector3.new(0, height + 0.5, 0))
	roof.Anchored = true
	roof.Color = Color3.fromRGB(70, 70, 80)
	roof.Material = Enum.Material.Concrete
	roof.Parent = building

	-- Ladder
	for i = 0, math.floor(height / 3) do
		local rung = Instance.new("Part")
		rung.Size = Vector3.new(3, 0.5, 1)
		rung.CFrame = CFrame.new(position.X, position.Y + i * 3, position.Z + depth/2 + 1)
		rung.Anchored = true
		rung.Color = Color3.fromRGB(120, 120, 120)
		rung.Material = Enum.Material.Metal
		rung.Parent = building
	end

	return building, roof
end

------------------------------------------------------------
-- HELPER: Create Street Segment
------------------------------------------------------------
local function createStreet(startPos, endPos, width)
	local direction = (endPos - startPos).Unit
	local distance = (endPos - startPos).Magnitude
	local segments = math.ceil(distance / 10)

	for i = 0, segments do
		local t = i / segments
		local pos = startPos:Lerp(endPos, t)

		if not isInCity(pos) then continue end

		-- Road surface
		local road = Instance.new("Part")
		road.Name = "Road"
		road.Size = Vector3.new(width, 0.5, 10)
		road.CFrame = CFrame.new(pos) * CFrame.new(0, 0, 0) * CFrame.Angles(0, math.atan2(direction.X, direction.Z), 0)
		road.Anchored = true
		road.Color = CITY.RoadColor
		road.Material = Enum.Material.Asphalt
		road.Parent = world

		-- Center line (dashed)
		if i % 2 == 0 then
			local line = Instance.new("Part")
			line.Size = Vector3.new(0.5, 0.1, 6)
			line.CFrame = road.CFrame * CFrame.new(0, 0.3, 0)
			line.Anchored = true
			line.Color = Color3.fromRGB(255, 255, 100)
			line.Material = Enum.Material.Neon
			line.CanCollide = false
			line.Parent = world
		end

		-- Side lines (solid)
		for _, xOff in ipairs({-width/2 + 1, width/2 - 1}) do
			local sideLine = Instance.new("Part")
			sideLine.Size = Vector3.new(0.3, 0.1, 10)
			sideLine.CFrame = road.CFrame * CFrame.new(xOff, 0.3, 0)
			sideLine.Anchored = true
			sideLine.Color = Color3.fromRGB(255, 255, 255)
			sideLine.Material = Enum.Material.Neon
			sideLine.CanCollide = false
			sideLine.Parent = world
		end

		-- Sidewalks
		for _, xOff in ipairs({-width/2 - 3, width/2 + 3}) do
			local sidewalk = Instance.new("Part")
			sidewalk.Size = Vector3.new(4, 0.8, 10)
			sidewalk.CFrame = road.CFrame * CFrame.new(xOff, 0.4, 0)
			sidewalk.Anchored = true
			sidewalk.Color = CITY.SidewalkColor
			sidewalk.Material = Enum.Material.Concrete
			sidewalk.Parent = world
		end
	end
end

------------------------------------------------------------
-- HELPER: Create Junction
------------------------------------------------------------
local function createJunction(position, size)
	if not isInCity(position) then return end

	local junction = Instance.new("Part")
	junction.Name = "Junction"
	junction.Size = Vector3.new(size, 0.5, size)
	junction.CFrame = CFrame.new(position)
	junction.Anchored = true
	junction.Color = CITY.RoadColor
	junction.Material = Enum.Material.Asphalt
	junction.Parent = world

	-- Crosswalk markings
	for i = -size/2 + 3, size/2 - 3, 6 do
		-- Horizontal
		local lineH = Instance.new("Part")
		lineH.Size = Vector3.new(2, 0.1, size - 6)
		lineH.CFrame = CFrame.new(position + Vector3.new(i, 0.3, 0))
		lineH.Anchored = true
		lineH.Color = Color3.fromRGB(255, 255, 255)
		lineH.Material = Enum.Material.Neon
		lineH.CanCollide = false
		lineH.Parent = world

		-- Vertical
		local lineV = Instance.new("Part")
		lineV.Size = Vector3.new(size - 6, 0.1, 2)
		lineV.CFrame = CFrame.new(position + Vector3.new(0, 0.3, i))
		lineV.Anchored = true
		lineV.Color = Color3.fromRGB(255, 255, 255)
		lineV.Material = Enum.Material.Neon
		lineV.CanCollide = false
		lineV.Parent = world
	end
end

------------------------------------------------------------
-- HELPER: Create Moving Car
------------------------------------------------------------
local function createCar(startPos, endPos, speed, color)
	local car = Instance.new("Part")
	car.Name = "Car"
	car.Size = Vector3.new(5, 3, 10)
	car.CFrame = CFrame.new(startPos) * CFrame.Angles(0, math.atan2((endPos - startPos).X, (endPos - startPos).Z), 0)
	car.Anchored = true
	car.Color = color
	car.Material = Enum.Material.SmoothPlastic
	car.Parent = world

	-- Headlights
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 255, 200)
	light.Brightness = 2
	light.Range = 20
	light.Parent = car

	-- Car hit → respawn runner at a random street intersection within the city
	local carCooldowns = {}
	car.Touched:Connect(function(hit)
		local character = hit.Parent
		local player = Players:GetPlayerFromCharacter(character)
		if not player then return end
		if carCooldowns[player.UserId] then return end
		carCooldowns[player.UserId] = true

		local root = character:FindFirstChild("HumanoidRootPart")
		if root then
			-- Pick a random grid intersection inside the city to respawn at
			local gridSize2 = math.ceil(CITY.Radius * 2 / CITY.GridSpacing)
			local rx = math.random(-gridSize2/2, gridSize2/2)
			local rz = math.random(-gridSize2/2, gridSize2/2)
			local respawnPos = Vector3.new(
				CITY.CenterPos.X + rx * CITY.GridSpacing,
				5,
				CITY.CenterPos.Z + rz * CITY.GridSpacing
			)
			-- Nudge until inside city
			local attempts = 0
			while not isInCity(respawnPos) and attempts < 10 do
				rx = math.random(-gridSize2/2, gridSize2/2)
				rz = math.random(-gridSize2/2, gridSize2/2)
				respawnPos = Vector3.new(
					CITY.CenterPos.X + rx * CITY.GridSpacing, 5,
					CITY.CenterPos.Z + rz * CITY.GridSpacing
				)
				attempts += 1
			end
			root.CFrame = CFrame.new(respawnPos)
		end

		local stunEvent = ReplicatedStorage:FindFirstChild("StunPlayer")
		if stunEvent then stunEvent:FireClient(player) end

		task.delay(2, function() carCooldowns[player.UserId] = nil end)
	end)

	-- Movement loop
	task.spawn(function()
		while car.Parent do
			car.CFrame = CFrame.new(startPos) * CFrame.Angles(0, math.atan2((endPos - startPos).X, (endPos - startPos).Z), 0)
			local distance = (endPos - startPos).Magnitude
			local tween = TweenService:Create(
				car,
				TweenInfo.new(distance / speed, Enum.EasingStyle.Linear),
				{CFrame = CFrame.new(endPos) * CFrame.Angles(0, math.atan2((endPos - startPos).X, (endPos - startPos).Z), 0)}
			)
			tween:Play()
			tween.Completed:Wait()
			task.wait(math.random(1, 3))
		end
	end)

	return car
end

------------------------------------------------------------
-- BUILD STREET GRID
------------------------------------------------------------
print("  Creating street grid...")

local gridSize = math.ceil(CITY.Radius * 2 / CITY.GridSpacing)
local junctionCount = 0
local streetCount = 0

-- Horizontal streets
for z = -gridSize/2, gridSize/2 do
	local zPos = CITY.CenterPos.Z + z * CITY.GridSpacing

	for x = -gridSize/2, gridSize/2 - 1 do
		local xStart = CITY.CenterPos.X + x * CITY.GridSpacing
		local xEnd = CITY.CenterPos.X + (x + 1) * CITY.GridSpacing

		local startPos = Vector3.new(xStart, 0.25, zPos)
		local endPos = Vector3.new(xEnd, 0.25, zPos)

		if isInCity(startPos) or isInCity(endPos) then
			createStreet(startPos, endPos, CITY.StreetWidth)
			streetCount += 1
		end
	end
end

-- Vertical streets
for x = -gridSize/2, gridSize/2 do
	local xPos = CITY.CenterPos.X + x * CITY.GridSpacing

	for z = -gridSize/2, gridSize/2 - 1 do
		local zStart = CITY.CenterPos.Z + z * CITY.GridSpacing
		local zEnd = CITY.CenterPos.Z + (z + 1) * CITY.GridSpacing

		local startPos = Vector3.new(xPos, 0.25, zStart)
		local endPos = Vector3.new(xPos, 0.25, zEnd)

		if isInCity(startPos) or isInCity(endPos) then
			createStreet(startPos, endPos, CITY.StreetWidth)
			streetCount += 1
		end
	end
end

-- Junctions at intersections
for x = -gridSize/2, gridSize/2 do
	for z = -gridSize/2, gridSize/2 do
		local pos = Vector3.new(
			CITY.CenterPos.X + x * CITY.GridSpacing,
			0.25,
			CITY.CenterPos.Z + z * CITY.GridSpacing
		)

		if isInCity(pos) then
			createJunction(pos, CITY.StreetWidth + 4)
			junctionCount += 1
		end
	end
end

print("  ✓ Streets: " .. streetCount)
print("  ✓ Junctions: " .. junctionCount)

------------------------------------------------------------
-- FILL BLOCKS WITH BUILDINGS
------------------------------------------------------------
print("  Filling city blocks...")

local buildingCount = 0
local rooftops = {}

for x = -gridSize/2, gridSize/2 - 1 do
	for z = -gridSize/2, gridSize/2 - 1 do
		if math.random() < CITY.BuildingDensity then
			local blockCenterX = CITY.CenterPos.X + (x + 0.5) * CITY.GridSpacing
			local blockCenterZ = CITY.CenterPos.Z + (z + 0.5) * CITY.GridSpacing
			local blockCenter = Vector3.new(blockCenterX, 0, blockCenterZ)

			if isInCity(blockCenter) then
				local buildingWidth = CITY.GridSpacing - CITY.StreetWidth - CITY.BuildingGap
				local buildingDepth = CITY.GridSpacing - CITY.StreetWidth - CITY.BuildingGap
				local buildingHeight = math.random(CITY.MinBuildingHeight, CITY.MaxBuildingHeight)
				local colorIndex = math.random(1, #CITY.BuildingColors)

				local building, roof = createBuilding(
					blockCenter,
					buildingWidth,
					buildingDepth,
					buildingHeight,
					colorIndex
				)

				if building then
					buildingCount += 1
					if roof then
						table.insert(rooftops, roof)
					end
				end
			end
		end
	end
end

print("  ✓ Buildings: " .. buildingCount)

------------------------------------------------------------
-- ADD TRAFFIC TO RANDOM STREETS
------------------------------------------------------------
print("  Adding traffic...")

local carColors = {
	Color3.fromRGB(220, 60, 60),
	Color3.fromRGB(60, 60, 220),
	Color3.fromRGB(220, 220, 60),
	Color3.fromRGB(60, 220, 60),
	Color3.fromRGB(180, 180, 180),
}

local carCount = 0
for i = 1, 20 do -- 20 cars total
	local x = math.random(-gridSize/2, gridSize/2)
	local z = math.random(-gridSize/2, gridSize/2)

	local startPos = Vector3.new(
		CITY.CenterPos.X + x * CITY.GridSpacing,
		2,
		CITY.CenterPos.Z + z * CITY.GridSpacing
	)

	local endPos = Vector3.new(
		CITY.CenterPos.X + x * CITY.GridSpacing,
		2,
		CITY.CenterPos.Z + (z + math.random(2, 4)) * CITY.GridSpacing
	)

	if isInCity(startPos) and isInCity(endPos) then
		local color = carColors[math.random(1, #carColors)]
		createCar(startPos, endPos, CITY.CarSpeed, color)
		carCount += 1
	end
end

print("  ✓ Cars: " .. carCount)

-- No boundary wall — city is fully open for exploration

print("✅ Radial City Complete!")
print("   Area: " .. CITY.Radius .. " stud radius")
print("   Exploration: Free roam on street grid")
print("   Goal: Collect " .. CITY.CoinsToProgress .. " coins")
