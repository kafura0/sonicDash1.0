--[[
	INFINITE RUNNER WORLD
	Simple continuous road with zones
]]

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

print("🌍 Building World...")

-- Clean workspace
for _, item in ipairs(Workspace:GetChildren()) do
	if item:IsA("Model") or (item:IsA("Folder") and item.Name ~= "Camera") then
		item:Destroy()
	end
end

local world = Instance.new("Folder")
world.Name = "World"
world.Parent = Workspace

------------------------------------------------------------
-- CONFIG
------------------------------------------------------------
local ROAD_WIDTH = 40
local ZONE_LENGTH = 2000
local TOTAL_ZONES = 5

------------------------------------------------------------
-- MASSIVE SAFETY FLOOR
------------------------------------------------------------
local floor = Instance.new("Part")
floor.Name = "SafetyFloor"
floor.Size = Vector3.new(5000, 10, 12000)
floor.CFrame = CFrame.new(0, -50, -5000)
floor.Anchored = true
floor.Color = Color3.fromRGB(30, 30, 30)
floor.Material = Enum.Material.SmoothPlastic
floor.Parent = world

------------------------------------------------------------
-- BUILD CONTINUOUS ROAD
------------------------------------------------------------
for i = 0, TOTAL_ZONES - 1 do
	local startZ = i * -ZONE_LENGTH

	-- Road
	local road = Instance.new("Part")
	road.Name = "Road_" .. i
	road.Size = Vector3.new(ROAD_WIDTH, 5, ZONE_LENGTH)
	road.CFrame = CFrame.new(0, 0, startZ - ZONE_LENGTH/2)
	road.Anchored = true
	road.Color = Color3.fromHSV(i * 0.2, 0.5, 0.7)
	road.Material = Enum.Material.Asphalt
	road.Parent = world

	-- Invisible side walls
	for _, xOffset in ipairs({-ROAD_WIDTH/2 - 1, ROAD_WIDTH/2 + 1}) do
		local wall = Instance.new("Part")
		wall.Size = Vector3.new(2, 30, ZONE_LENGTH)
		wall.CFrame = CFrame.new(xOffset, 15, startZ - ZONE_LENGTH/2)
		wall.Anchored = true
		wall.Transparency = 1
		wall.CanCollide = true
		wall.Parent = world
	end

	-- Coins
	for z = 0, ZONE_LENGTH, 100 do
		for x = -10, 10, 10 do
			local coin = Instance.new("Part")
			coin.Name = "Coin"
			coin.Size = Vector3.new(2, 2, 0.5)
			coin.Shape = Enum.PartType.Cylinder
			coin.CFrame = CFrame.new(x, 5, startZ - z) * CFrame.Angles(0, 0, math.rad(90))
			coin.Anchored = true
			coin.CanCollide = false
			coin.Color = Color3.fromRGB(255, 215, 0)
			coin.Material = Enum.Material.Neon
			coin.Parent = world

			-- Collect coin
			local debounce = false
			coin.Touched:Connect(function(hit)
				if debounce then return end
				local char = hit.Parent
				local player = Players:GetPlayerFromCharacter(char)
				if player then
					debounce = true
					local ls = player:FindFirstChild("leaderstats")
					if ls and ls:FindFirstChild("Coins") then
						-- Apply coin multiplier
						local multiplier = player:GetAttribute("CoinMultiplier") or 1
						ls.Coins.Value += math.floor(1 * multiplier)
					end
					coin.Transparency = 1
					task.wait(5)
					coin.Transparency = 0
					debounce = false
				end
			end)
		end
	end
end

------------------------------------------------------------
-- SPAWN PLATFORM (Disabled - handled by StartingArea.server.lua)
------------------------------------------------------------
-- Spawn is now created by StartingArea.server.lua at city entrance

------------------------------------------------------------
-- INFINITE LOOP
------------------------------------------------------------
local loopTrigger = Instance.new("Part")
loopTrigger.Size = Vector3.new(ROAD_WIDTH, 50, 50)
loopTrigger.CFrame = CFrame.new(0, 10, -TOTAL_ZONES * ZONE_LENGTH)
loopTrigger.Anchored = true
loopTrigger.Transparency = 1
loopTrigger.CanCollide = false
loopTrigger.Parent = world

loopTrigger.Touched:Connect(function(hit)
	local char = hit.Parent
	local player = Players:GetPlayerFromCharacter(char)
	if player then
		local root = char:FindFirstChild("HumanoidRootPart")
		if root then
			root.CFrame = CFrame.new(SPAWN_POS)
			print("🔄 " .. player.Name .. " looped!")
		end
	end
end)

------------------------------------------------------------
-- AUTO-RESPAWN IF FALL
------------------------------------------------------------
local SPAWN_POS = Vector3.new(0, 10, 0) -- Starting line at Z=0

task.spawn(function()
	while true do
		task.wait(0.5)
		for _, player in ipairs(Players:GetPlayers()) do
			local char = player.Character
			if char then
				local root = char:FindFirstChild("HumanoidRootPart")
				if root and root.Position.Y < -40 then
					root.CFrame = CFrame.new(SPAWN_POS)
				end
			end
		end
	end
end)

print("✅ World Complete - " .. TOTAL_ZONES * ZONE_LENGTH .. " studs, infinite loop")
