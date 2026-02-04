local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Wait for game to start (menu closes)
repeat wait(0.5) until not playerGui:FindFirstChild("MainMenu")

local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- Create In-Game HUD
local hudGui = Instance.new("ScreenGui")
hudGui.Name = "GameHUD"
hudGui.ResetOnSpawn = false
hudGui.Parent = playerGui

-- Top-left stats panel
local statsPanel = Instance.new("Frame")
statsPanel.Size = UDim2.new(0, 220, 0, 120)
statsPanel.Position = UDim2.new(0, 15, 0, 15)
statsPanel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
statsPanel.BackgroundTransparency = 0.4
statsPanel.BorderSizePixel = 0
statsPanel.Parent = hudGui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 12)
panelCorner.Parent = statsPanel

-- Coin display
local coinFrame = Instance.new("Frame")
coinFrame.Size = UDim2.new(1, -10, 0, 35)
coinFrame.Position = UDim2.new(0, 5, 0, 5)
coinFrame.BackgroundTransparency = 1
coinFrame.Parent = statsPanel

local coinIcon = Instance.new("TextLabel")
coinIcon.Size = UDim2.new(0, 30, 0, 30)
coinIcon.BackgroundTransparency = 1
coinIcon.Text = "💰"
coinIcon.TextSize = 24
coinIcon.Parent = coinFrame

local coinLabel = Instance.new("TextLabel")
coinLabel.Size = UDim2.new(1, -35, 1, 0)
coinLabel.Position = UDim2.new(0, 35, 0, 0)
coinLabel.BackgroundTransparency = 1
coinLabel.Text = "0"
coinLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
coinLabel.Font = Enum.Font.GothamBold
coinLabel.TextSize = 24
coinLabel.TextXAlignment = Enum.TextXAlignment.Left
coinLabel.Parent = coinFrame

-- Speed display
local speedFrame = Instance.new("Frame")
speedFrame.Size = UDim2.new(1, -10, 0, 35)
speedFrame.Position = UDim2.new(0, 5, 0, 43)
speedFrame.BackgroundTransparency = 1
speedFrame.Parent = statsPanel

local speedIcon = Instance.new("TextLabel")
speedIcon.Size = UDim2.new(0, 30, 0, 30)
speedIcon.BackgroundTransparency = 1
speedIcon.Text = "⚡"
speedIcon.TextSize = 24
speedIcon.Parent = speedFrame

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, -35, 1, 0)
speedLabel.Position = UDim2.new(0, 35, 0, 0)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "0"
speedLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
speedLabel.Font = Enum.Font.GothamBold
speedLabel.TextSize = 24
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = speedFrame

-- Boost bar
local boostFrame = Instance.new("Frame")
boostFrame.Size = UDim2.new(1, -10, 0, 28)
boostFrame.Position = UDim2.new(0, 5, 0, 85)
boostFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
boostFrame.BorderSizePixel = 0
boostFrame.Parent = statsPanel

local boostCorner = Instance.new("UICorner")
boostCorner.CornerRadius = UDim.new(0, 8)
boostCorner.Parent = boostFrame

local boostFill = Instance.new("Frame")
boostFill.Size = UDim2.new(0, 0, 1, 0)
boostFill.BackgroundColor3 = Color3.fromRGB(255, 150, 0)
boostFill.BorderSizePixel = 0
boostFill.Parent = boostFrame

local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(0, 8)
fillCorner.Parent = boostFill

local boostText = Instance.new("TextLabel")
boostText.Size = UDim2.new(1, 0, 1, 0)
boostText.BackgroundTransparency = 1
boostText.Text = "BOOST"
boostText.TextColor3 = Color3.fromRGB(255, 255, 255)
boostText.Font = Enum.Font.GothamBold
boostText.TextSize = 14
boostText.TextStrokeTransparency = 0.5
boostText.Parent = boostFrame

-- Update loop
local boostValue = 0
RunService.RenderStepped:Connect(function()
	-- Update coins
	local ls = player:FindFirstChild("leaderstats")
	if ls and ls:FindFirstChild("Coins") then
		coinLabel.Text = tostring(ls.Coins.Value)
		boostValue = math.min(100, ls.Coins.Value * 10)
	end
	
	-- Update speed
	local speed = math.floor(rootPart.AssemblyLinearVelocity.Magnitude)
	speedLabel.Text = tostring(speed)
	
	if speed > 100 then
		speedLabel.TextColor3 = Color3.fromRGB(255, 50, 100)
	elseif speed > 60 then
		speedLabel.TextColor3 = Color3.fromRGB(255, 150, 0)
	else
		speedLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
	end
	
	-- Update boost
	boostFill.Size = boostFill.Size:Lerp(UDim2.new(boostValue / 100, 0, 1, 0), 0.1)
	
	if boostValue >= 100 then
		boostFill.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
		boostText.Text = "READY!"
	else
		boostFill.BackgroundColor3 = Color3.fromRGB(255, 150, 0)
		boostText.Text = math.floor(boostValue) .. "%"
	end
end)

print("Game HUD loaded!")
