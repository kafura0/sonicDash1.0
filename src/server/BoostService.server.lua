local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- RemoteEvent for boost communication
local boostEvent = Instance.new("RemoteEvent")
boostEvent.Name = "BoostActivated"
boostEvent.Parent = ReplicatedStorage

-- Track active boosts per player
local activeBoosts = {}

boostEvent.OnServerEvent:Connect(function(player, boostPower, duration)
	-- Validate input
	if typeof(boostPower) ~= "number" or typeof(duration) ~= "number" then
		return
	end
	
	-- Apply boost
	local character = player.Character
	if not character then return end
	
	local humanoid = character:FindFirstChild("Humanoid")
	if not humanoid then return end
	
	-- Clear existing boost timer
	if activeBoosts[player] then
		activeBoosts[player]:Disconnect()
	end
	
	-- Multiply walkspeed
	local originalSpeed = humanoid.WalkSpeed
	humanoid.WalkSpeed = originalSpeed * boostPower
	
	print(player.Name .. " activated boost! Speed:", humanoid.WalkSpeed)
	
	-- Reset after duration
	activeBoosts[player] = task.delay(duration, function()
		if humanoid and humanoid.Parent then
			humanoid.WalkSpeed = originalSpeed
			print(player.Name .. " boost ended")
		end
		activeBoosts[player] = nil
	end)
end)
