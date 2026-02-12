--[[
	OBSTACLES & HAZARDS SYSTEM
	Difficulty-based obstacles for each zone
]]

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

print("🚧 Loading Obstacles System...")

local world = Workspace:WaitForChild("World")

------------------------------------------------------------
-- CONFIGURATION
------------------------------------------------------------
local OBSTACLE_TYPES = {
	-- Difficulty 1 - City (Easy)
	{
		Name = "Barrier",
		Size = Vector3.new(8, 4, 2),
		Color = Color3.fromRGB(255, 100, 0),
		Material = Enum.Material.Metal,
		Damage = 0, -- Just stuns
		Frequency = 300, -- Every 300 studs
	},

	-- Difficulty 2 - Jungle (Medium)
	{
		Name = "Log",
		Size = Vector3.new(10, 3, 3),
		Color = Color3.fromRGB(101, 67, 33),
		Material = Enum.Material.Wood,
		Damage = 0,
		Frequency = 250,
	},

	-- Difficulty 3 - Desert (Hard)
	{
		Name = "Cactus",
		Size = Vector3.new(6, 8, 6),
		Color = Color3.fromRGB(0, 150, 0),
		Material = Enum.Material.Grass,
		Damage = 10,
		Frequency = 200,
	},

	-- Difficulty 4 - Snow (Very Hard)
	{
		Name = "IceSpike",
		Size = Vector3.new(5, 10, 5),
		Color = Color3.fromRGB(200, 220, 255),
		Material = Enum.Material.Ice,
		Damage = 15,
		Frequency = 150,
	},

	-- Difficulty 5 - Cyber (Extreme)
	{
		Name = "LaserWall",
		Size = Vector3.new(15, 8, 2),
		Color = Color3.fromRGB(255, 0, 0),
		Material = Enum.Material.Neon,
		Damage = 20,
		Frequency = 120,
	},
}

------------------------------------------------------------
-- HELPER: Create Obstacle
------------------------------------------------------------
local function createObstacle(obstacleType, position)
	local obstacle = Instance.new("Part")
	obstacle.Name = "Obstacle"
	obstacle.Size = obstacleType.Size
	obstacle.CFrame = CFrame.new(position)
	obstacle.Anchored = true
	obstacle.Color = obstacleType.Color
	obstacle.Material = obstacleType.Material
	obstacle.Parent = world

	-- Warning sign above obstacle
	local warning = Instance.new("Part")
	warning.Size = Vector3.new(3, 0.2, 3)
	warning.CFrame = CFrame.new(position + Vector3.new(0, obstacleType.Size.Y/2 + 2, 0))
	warning.Anchored = true
	warning.Color = Color3.fromRGB(255, 255, 0)
	warning.Material = Enum.Material.Neon
	warning.CanCollide = false
	warning.Parent = obstacle

	-- Collision detection
	obstacle.Touched:Connect(function(hit)
		local character = hit.Parent
		local player = Players:GetPlayerFromCharacter(character)
		if not player then return end

		local humanoid = character:FindFirstChild("Humanoid")
		if humanoid then
			-- Apply damage if any
			if obstacleType.Damage > 0 then
				humanoid.Health -= obstacleType.Damage
			end

			-- Trigger stun (handled by Movement.client.lua)
			-- We'll fire a remote event for this
			local stunEvent = game:GetService("ReplicatedStorage"):FindFirstChild("StunPlayer")
			if stunEvent then
				stunEvent:FireClient(player)
			end
		end
	end)

	return obstacle
end

------------------------------------------------------------
-- HELPER: Spawn Obstacles for Zone
------------------------------------------------------------
local function spawnObstaclesForZone(startZ, length, difficulty)
	if difficulty < 1 or difficulty > 5 then return end

	local obstacleType = OBSTACLE_TYPES[difficulty]
	local frequency = obstacleType.Frequency

	-- Spawn obstacles along the zone
	for z = 0, length, frequency do
		if math.random() > 0.3 then -- 70% chance to spawn
			local zPos = startZ - z - math.random(-20, 20)
			local xPos = math.random(-15, 15) -- Random lane position

			createObstacle(obstacleType, Vector3.new(xPos, 5, zPos))
		end
	end

	print("  🚧 " .. obstacleType.Name .. " obstacles placed (Difficulty " .. difficulty .. ")")
end

------------------------------------------------------------
-- HAZARDS: Moving/Special Obstacles
------------------------------------------------------------
local function createMovingHazard(startPos, endPos, speed, difficulty)
	local hazard = Instance.new("Part")
	hazard.Name = "MovingHazard"
	hazard.Size = Vector3.new(8, 6, 3)
	hazard.CFrame = CFrame.new(startPos)
	hazard.Anchored = true
	hazard.Color = Color3.fromRGB(255, 50, 50)
	hazard.Material = Enum.Material.Neon
	hazard.Transparency = 0.3
	hazard.Parent = world

	-- Damage on touch
	hazard.Touched:Connect(function(hit)
		local character = hit.Parent
		local player = Players:GetPlayerFromCharacter(character)
		if not player then return end

		local humanoid = character:FindFirstChild("Humanoid")
		if humanoid then
			humanoid.Health -= (difficulty * 5)

			local stunEvent = game:GetService("ReplicatedStorage"):FindFirstChild("StunPlayer")
			if stunEvent then
				stunEvent:FireClient(player)
			end
		end
	end)

	-- Move back and forth
	task.spawn(function()
		local moveToEnd = true
		while hazard.Parent do
			local target = moveToEnd and endPos or startPos
			local distance = (target - hazard.Position).Magnitude
			local duration = distance / speed

			local tween = game:GetService("TweenService"):Create(
				hazard,
				TweenInfo.new(duration, Enum.EasingStyle.Linear),
				{CFrame = CFrame.new(target)}
			)
			tween:Play()
			tween.Completed:Wait()

			moveToEnd = not moveToEnd
			task.wait(0.5)
		end
	end)

	return hazard
end

------------------------------------------------------------
-- SPAWN MOVING HAZARDS FOR HARDER ZONES
------------------------------------------------------------
local function spawnMovingHazards(startZ, length, difficulty)
	if difficulty < 3 then return end -- Only for difficulty 3+

	local count = difficulty - 2 -- 1 for diff 3, 2 for diff 4, 3 for diff 5

	for i = 1, count do
		local zPos = startZ - (length / count) * i
		local startX = -15
		local endX = 15

		createMovingHazard(
			Vector3.new(startX, 5, zPos),
			Vector3.new(endX, 5, zPos),
			10, -- Speed
			difficulty
		)
	end

	print("  ⚡ Moving hazards placed (Difficulty " .. difficulty .. ")")
end

------------------------------------------------------------
-- CREATE STUN EVENT
------------------------------------------------------------
local ReplicatedStorage = game:GetService("ReplicatedStorage")
if not ReplicatedStorage:FindFirstChild("StunPlayer") then
	local stunEvent = Instance.new("RemoteEvent")
	stunEvent.Name = "StunPlayer"
	stunEvent.Parent = ReplicatedStorage
end

------------------------------------------------------------
-- POPULATE OBSTACLES
------------------------------------------------------------
-- Wait for WorldManager to define zones
task.wait(2)

-- World zones configuration (sync with WorldManager)
local ZONES = {
	{StartZ = 0, Length = 2000, Difficulty = 1},
	{StartZ = -2500, Length = 2000, Difficulty = 2},
	{StartZ = -5000, Length = 2000, Difficulty = 3},
	{StartZ = -7500, Length = 2000, Difficulty = 4},
	{StartZ = -10000, Length = 2000, Difficulty = 5},
}

for _, zone in ipairs(ZONES) do
	spawnObstaclesForZone(zone.StartZ, zone.Length, zone.Difficulty)
	spawnMovingHazards(zone.StartZ, zone.Length, zone.Difficulty)
end

print("✅ Obstacles System Ready")
