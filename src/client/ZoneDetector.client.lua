--[[
	ZONE DETECTOR
	Automatically detects which zone the player is in
	Updates UI without needing portals
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local rootPart = character:WaitForChild("HumanoidRootPart")

------------------------------------------------------------
-- ZONE DEFINITIONS (matches server)
------------------------------------------------------------
local ZONES = {
	{
		Id = "city",
		Name = "City Zone",
		Icon = "🏙️",
		StartZ = 100, -- Start a bit before 0
		EndZ = -2000,
		SpeedMultiplier = 1.0,
		CoinMultiplier = 1.0,
		Difficulty = 1,
		Color = Color3.fromRGB(80, 80, 80)
	},
	{
		Id = "jungle",
		Name = "Jungle Zone",
		Icon = "🌴",
		StartZ = -2000,
		EndZ = -4500,
		SpeedMultiplier = 1.2,
		CoinMultiplier = 1.5,
		Difficulty = 2,
		Color = Color3.fromRGB(60, 100, 40)
	},
	{
		Id = "desert",
		Name = "Desert Zone",
		Icon = "🏜️",
		StartZ = -4500,
		EndZ = -7000,
		SpeedMultiplier = 1.4,
		CoinMultiplier = 2.0,
		Difficulty = 3,
		Color = Color3.fromRGB(238, 203, 173)
	},
	{
		Id = "snow",
		Name = "Snow Zone",
		Icon = "❄️",
		StartZ = -7000,
		EndZ = -9500,
		SpeedMultiplier = 1.6,
		CoinMultiplier = 2.5,
		Difficulty = 4,
		Color = Color3.fromRGB(240, 248, 255)
	},
	{
		Id = "cyber",
		Name = "Cyber Zone",
		Icon = "🤖",
		StartZ = -9500,
		EndZ = -12000,
		SpeedMultiplier = 2.0,
		CoinMultiplier = 3.0,
		Difficulty = 5,
		Color = Color3.fromRGB(20, 20, 40)
	}
}

------------------------------------------------------------
-- STATE
------------------------------------------------------------
local currentZone = nil

------------------------------------------------------------
-- HELPER: Get Zone by Position
------------------------------------------------------------
local function getZoneByPosition(zPos)
	for _, zone in ipairs(ZONES) do
		if zPos <= zone.StartZ and zPos >= zone.EndZ then
			return zone
		end
	end
	return ZONES[1] -- Default to city
end

------------------------------------------------------------
-- HELPER: Update Zone
------------------------------------------------------------
local function updateZone(newZone)
	if currentZone and currentZone.Id == newZone.Id then return end

	currentZone = newZone

	-- Update player attributes
	player:SetAttribute("CurrentWorld", newZone.Id)
	player:SetAttribute("SpeedMultiplier", newZone.SpeedMultiplier)
	player:SetAttribute("CoinMultiplier", newZone.CoinMultiplier)
	player:SetAttribute("Difficulty", newZone.Difficulty)

	-- Fire to UI
	local worldChanged = ReplicatedStorage:FindFirstChild("WorldChanged")
	if worldChanged then
		-- Manually update UI since we're on client
		local worldUI = player.PlayerGui:FindFirstChild("WorldUI")
		if worldUI then
			local worldPanel = worldUI:FindFirstChild("WorldPanel")
			if worldPanel then
				local worldName = worldPanel:FindFirstChild("TextLabel")
				if worldName then
					worldName.Text = newZone.Icon .. " " .. newZone.Name
				end

				-- Update multipliers
				local multipliersFrame = worldPanel:FindFirstChild("Frame")
				if multipliersFrame then
					for _, child in ipairs(multipliersFrame:GetChildren()) do
						if child:IsA("TextLabel") then
							if child.Name == "SpeedLabel" or string.find(child.Text, "Speed") then
								child.Text = "⚡ Speed: x" .. newZone.SpeedMultiplier
							elseif child.Name == "CoinLabel" or string.find(child.Text, "Coins") then
								child.Text = "💰 Coins: x" .. newZone.CoinMultiplier
							elseif child.Name == "DifficultyLabel" or string.find(child.Text, "Difficulty") then
								local stars = string.rep("⭐", newZone.Difficulty)
								child.Text = "🎯 Difficulty: " .. stars
							end
						end
					end
				end
			end
		end
	end

	print("🌍 Entered: " .. newZone.Name)
end

------------------------------------------------------------
-- DETECTION LOOP
------------------------------------------------------------
RunService.Heartbeat:Connect(function()
	if not rootPart.Parent then return end

	local zPos = rootPart.Position.Z
	local zone = getZoneByPosition(zPos)

	updateZone(zone)
end)

-- Initial zone
local initialZone = getZoneByPosition(rootPart.Position.Z)
updateZone(initialZone)

print("🎯 Zone Detector Active")
