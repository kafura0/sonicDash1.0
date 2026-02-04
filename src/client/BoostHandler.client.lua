local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

-- Wait for boost event
local boostEvent = ReplicatedStorage:WaitForChild("BoostActivated", 10)
if not boostEvent then
	warn("BoostActivated event not found!")
	return
end

-- Create boost UI indicator
local playerGui = player:WaitForChild("PlayerGui")
local boostGui = Instance.new("ScreenGui")
boostGui.Name = "BoostIndicator"
boostGui.Parent = playerGui

local boostLabel = Instance.new("TextLabel")
boostLabel.Name = "BoostLabel"
boostLabel.Size = UDim2.new(0, 300, 0, 80)
boostLabel.Position = UDim2.new(0.5, -150, 0.3, 0)
boostLabel.BackgroundTransparency = 1
boostLabel.Text = ""
boostLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
boostLabel.Font = Enum.Font.FredokaOne
boostLabel.TextSize = 60
boostLabel.TextStrokeTransparency = 0
boostLabel.TextTransparency = 1
boostLabel.Parent = boostGui

boostEvent.OnClientEvent:Connect(function(boostPower, duration)
	-- Show BOOST message
	boostLabel.Text = "⚡ SPEED BOOST! ⚡"
	
	-- Fade in
	TweenService:Create(boostLabel, TweenInfo.new(0.2), {TextTransparency = 0}):Play()
	
	-- Pulse effect
	for i = 1, 3 do
		TweenService:Create(boostLabel, TweenInfo.new(0.3), {TextSize = 70}):Play()
		task.wait(0.3)
		TweenService:Create(boostLabel, TweenInfo.new(0.3), {TextSize = 60}):Play()
		task.wait(0.3)
	end
	
	-- Fade out
	TweenService:Create(boostLabel, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
	
	-- Notify server to apply boost
	boostEvent:FireServer(boostPower, duration)
	
	print("Boost activated! Power:", boostPower, "Duration:", duration)
end)
