--[[
	WORLD MANAGER
	Handles world zones, portals, unlocks, and multipliers
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

print("🌍 World Manager Loading...")

------------------------------------------------------------
-- DEV MODE — set to false before publishing
-- When true: all zones are unlocked for free so you can test portals
------------------------------------------------------------
local DEV_MODE = true

------------------------------------------------------------
-- WORLD DEFINITIONS
------------------------------------------------------------
local WORLDS = {
	{
		Id = "city",
		Name = "City Zone",
		Color = Color3.fromRGB(80, 80, 80),
		Material = Enum.Material.Concrete,
		StartZ = 0,

		-- Multipliers
		SpeedMultiplier = 1.0,
		CoinMultiplier = 1.0,
		Difficulty = 1,

		-- Unlock
		UnlockCost = 0, -- Free/default world
		Icon = "🏙️"
	},
	{
		Id = "jungle",
		Name = "Jungle Zone",
		Color = Color3.fromRGB(60, 100, 40),
		Material = Enum.Material.LeafyGrass,
		StartZ = -2500,

		SpeedMultiplier = 1.2,
		CoinMultiplier = 1.5,
		Difficulty = 2,

		UnlockCost = 100,
		Icon = "🌴"
	},
	{
		Id = "desert",
		Name = "Desert Zone",
		Color = Color3.fromRGB(238, 203, 173),
		Material = Enum.Material.Sand,
		StartZ = -5000,

		SpeedMultiplier = 1.4,
		CoinMultiplier = 2.0,
		Difficulty = 3,

		UnlockCost = 300,
		Icon = "🏜️"
	},
	{
		Id = "snow",
		Name = "Snow Zone",
		Color = Color3.fromRGB(240, 248, 255),
		Material = Enum.Material.Ice,
		StartZ = -7500,

		SpeedMultiplier = 1.6,
		CoinMultiplier = 2.5,
		Difficulty = 4,

		UnlockCost = 600,
		Icon = "❄️"
	},
	{
		Id = "cyber",
		Name = "Cyber Zone",
		Color = Color3.fromRGB(20, 20, 40),
		Material = Enum.Material.Neon,
		StartZ = -10000,

		SpeedMultiplier = 2.0,
		CoinMultiplier = 3.0,
		Difficulty = 5,

		UnlockCost = 1000,
		Icon = "🤖"
	}
}

------------------------------------------------------------
-- REMOTE EVENTS
------------------------------------------------------------
local worldChanged = Instance.new("RemoteEvent")
worldChanged.Name = "WorldChanged"
worldChanged.Parent = ReplicatedStorage

local worldUnlocked = Instance.new("RemoteEvent")
worldUnlocked.Name = "WorldUnlocked"
worldUnlocked.Parent = ReplicatedStorage

------------------------------------------------------------
-- PLAYER DATA (Unlocked Worlds)
------------------------------------------------------------
local playerData = {}

local function initPlayerData(player)
	if not playerData[player.UserId] then
		playerData[player.UserId] = {
			unlockedWorlds = {"city"}, -- Start with city unlocked
			currentWorld = "city"
		}
	end
	return playerData[player.UserId]
end

Players.PlayerAdded:Connect(function(player)
	initPlayerData(player)
end)

Players.PlayerRemoving:Connect(function(player)
	playerData[player.UserId] = nil
end)

------------------------------------------------------------
-- HELPER: Get World by ID
------------------------------------------------------------
local function getWorld(worldId)
	for _, world in ipairs(WORLDS) do
		if world.Id == worldId then
			return world
		end
	end
	return nil
end

------------------------------------------------------------
-- HELPER: Check if World is Unlocked
------------------------------------------------------------
local function isWorldUnlocked(player, worldId)
	if DEV_MODE then return true end  -- all zones free in dev mode
	local data = initPlayerData(player)
	return table.find(data.unlockedWorlds, worldId) ~= nil
end

------------------------------------------------------------
-- HELPER: Unlock World
------------------------------------------------------------
local function unlockWorld(player, worldId)
	local world = getWorld(worldId)
	if not world then return false end

	-- Check if already unlocked
	if isWorldUnlocked(player, worldId) then
		return true
	end

	-- Check coins
	local leaderstats = player:FindFirstChild("leaderstats")
	local coins = leaderstats and leaderstats:FindFirstChild("Coins")

	if not coins or coins.Value < world.UnlockCost then
		return false, "Not enough coins! Need " .. world.UnlockCost
	end

	-- Unlock
	local data = initPlayerData(player)
	table.insert(data.unlockedWorlds, worldId)

	-- Deduct coins
	coins.Value -= world.UnlockCost

	-- Notify client
	worldUnlocked:FireClient(player, worldId, world.Name)

	print("✅ " .. player.Name .. " unlocked " .. world.Name)
	return true
end

------------------------------------------------------------
-- HELPER: Apply World Rules
------------------------------------------------------------
local function applyWorldRules(player, world)
	local character = player.Character
	if not character then return end

	local humanoid = character:FindFirstChild("Humanoid")
	if not humanoid then return end

	-- Apply speed multiplier
	local baseSpeed = 30
	humanoid.WalkSpeed = baseSpeed * world.SpeedMultiplier

	-- Store current world in player
	player:SetAttribute("CurrentWorld", world.Id)
	player:SetAttribute("SpeedMultiplier", world.SpeedMultiplier)
	player:SetAttribute("CoinMultiplier", world.CoinMultiplier)
	player:SetAttribute("Difficulty", world.Difficulty)

	-- Notify client
	worldChanged:FireClient(player, {
		id = world.Id,
		name = world.Name,
		icon = world.Icon,
		speedMultiplier = world.SpeedMultiplier,
		coinMultiplier = world.CoinMultiplier,
		difficulty = world.Difficulty
	})

	print("🌍 " .. player.Name .. " entered " .. world.Name)
end

------------------------------------------------------------
-- HELPER: Teleport to World
------------------------------------------------------------
local function teleportToWorld(player, worldId)
	local world = getWorld(worldId)
	if not world then return false end

	-- Check unlock status
	if not isWorldUnlocked(player, worldId) then
		return false, "World is locked!"
	end

	-- Get character
	local character = player.Character
	if not character then return false end

	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return false end

	-- Teleport
	root.CFrame = CFrame.new(0, 10, world.StartZ)

	-- Apply world rules
	applyWorldRules(player, world)

	-- Update player data
	local data = initPlayerData(player)
	data.currentWorld = worldId

	return true
end

------------------------------------------------------------
-- PORTAL TOUCHED HANDLER
------------------------------------------------------------
local function onPortalTouched(portal, hit)
	local character = hit.Parent
	local player = Players:GetPlayerFromCharacter(character)
	if not player then return end

	local worldId = portal:GetAttribute("WorldId")
	if not worldId then return end

	local world = getWorld(worldId)
	if not world then return end

	-- Check if unlocked
	if not isWorldUnlocked(player, worldId) then
		-- Show unlock prompt
		local success, result = unlockWorld(player, worldId)
		if not success then
			-- Show error (could send to client UI)
			print("❌ " .. player.Name .. " - " .. (result or "Cannot unlock world"))
			return
		end
	end

	-- Teleport
	local success, err = teleportToWorld(player, worldId)
	if not success then
		print("❌ Teleport failed: " .. (err or "Unknown error"))
	end
end

------------------------------------------------------------
-- CREATE PORTALS
------------------------------------------------------------
local world = workspace:WaitForChild("World")

for i, worldData in ipairs(WORLDS) do
	if i > 1 then -- Skip first world (already there)
		-- Create portal at end of previous zone
		local prevWorld = WORLDS[i - 1]
		local portalZ = prevWorld.StartZ - 2000 + 100 -- Near end of previous zone

		local portal = Instance.new("Part")
		portal.Name = worldData.Id .. "_Portal"
		portal.Size = Vector3.new(30, 15, 5)
		portal.CFrame = CFrame.new(0, 7, portalZ)
		portal.Anchored = true
		portal.CanCollide = false
		portal.Color = worldData.Color
		portal.Material = Enum.Material.Neon
		portal.Transparency = 0.3
		portal:SetAttribute("WorldId", worldData.Id)
		portal.Parent = world

		-- Portal sign
		local billboardGui = Instance.new("BillboardGui")
		billboardGui.Size = UDim2.new(8, 0, 4, 0)
		billboardGui.StudsOffset = Vector3.new(0, 10, 0)
		billboardGui.Parent = portal

		local textLabel = Instance.new("TextLabel")
		textLabel.Size = UDim2.new(1, 0, 1, 0)
		textLabel.BackgroundTransparency = 1
		textLabel.Text = worldData.Icon .. " " .. worldData.Name .. "\n" .. (DEV_MODE and "🔓 FREE (DEV)" or ("💰 " .. worldData.UnlockCost .. " Coins"))
		textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		textLabel.Font = Enum.Font.FredokaOne
		textLabel.TextScaled = true
		textLabel.TextStrokeTransparency = 0
		textLabel.Parent = billboardGui

		-- Touch handler
		portal.Touched:Connect(function(hit)
			onPortalTouched(portal, hit)
		end)

		print("📍 Portal created: " .. worldData.Name .. " at Z=" .. portalZ)
	end
end

------------------------------------------------------------
-- INITIALIZATION
------------------------------------------------------------
-- Apply city world rules to all players on spawn
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		task.wait(1) -- Wait for character to load
		local data = initPlayerData(player)
		local currentWorld = getWorld(data.currentWorld)
		if currentWorld then
			applyWorldRules(player, currentWorld)
		end
	end)
end)

print("✅ World Manager Ready - " .. #WORLDS .. " worlds configured")
