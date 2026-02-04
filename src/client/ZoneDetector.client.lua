local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local rootPart = character:WaitForChild("HumanoidRootPart")

-- Attempt to load AudioManager
local AudioManager = ReplicatedStorage:FindFirstChild("Shared") 
	and ReplicatedStorage.Shared:FindFirstChild("AudioManager")

if AudioManager then
	AudioManager = require(AudioManager)
end

-- Detect current zone and play appropriate music
local currentZone = nil

local function detectZone()
	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = {character}
	
	local result = workspace:Raycast(rootPart.Position, Vector3.new(0, -20, 0), rayParams)
	
	if result and result.Instance then
		local partName = result.Instance.Name
		
		-- Check if we're on a themed road
		local newZone = nil
		if partName:match("Open Road") then
			newZone = "OpenRoad"
		elseif partName:match("Town") then
			newZone = "Town"
		elseif partName:match("Jungle") then
			newZone = "Jungle"
		elseif partName:match("Desert") then
			newZone = "Desert"
		elseif partName:match("Snow") then
			newZone = "Snow"
		end
		
		-- Change music when entering new zone
		if newZone and newZone ~= currentZone then
			currentZone = newZone
			if AudioManager then
				AudioManager.PlayThemeMusic(newZone)
			end
			print("Entered zone:", newZone)
		end
	end
end

-- Check zone every 2 seconds
while true do
	detectZone()
	wait(2)
end
