--[[
	WORLD UI
	Displays current world info and multipliers
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Wait for events
local worldChanged = ReplicatedStorage:WaitForChild("WorldChanged")
local worldUnlocked = ReplicatedStorage:WaitForChild("WorldUnlocked")

------------------------------------------------------------
-- CREATE UI
------------------------------------------------------------
local worldUI = Instance.new("ScreenGui")
worldUI.Name = "WorldUI"
worldUI.Parent = playerGui

-- World info panel
local worldPanel = Instance.new("Frame")
worldPanel.Name = "WorldPanel"
worldPanel.Size = UDim2.new(0, 300, 0, 120)
worldPanel.Position = UDim2.new(0, 20, 0, 150)
worldPanel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
worldPanel.BackgroundTransparency = 0.5
worldPanel.Parent = worldUI

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = worldPanel

-- World name
local worldName = Instance.new("TextLabel")
worldName.Size = UDim2.new(1, -20, 0, 30)
worldName.Position = UDim2.new(0, 10, 0, 5)
worldName.BackgroundTransparency = 1
worldName.Text = "🏙️ City Zone"
worldName.TextColor3 = Color3.fromRGB(255, 255, 255)
worldName.Font = Enum.Font.GothamBold
worldName.TextSize = 20
worldName.TextXAlignment = Enum.TextXAlignment.Left
worldName.Parent = worldPanel

-- Multipliers container
local multipliersFrame = Instance.new("Frame")
multipliersFrame.Size = UDim2.new(1, -20, 0, 70)
multipliersFrame.Position = UDim2.new(0, 10, 0, 40)
multipliersFrame.BackgroundTransparency = 1
multipliersFrame.Parent = worldPanel

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 5)
listLayout.Parent = multipliersFrame

-- Helper: Create multiplier label
local function createMultiplierLabel(text, color)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 20)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color
	label.Font = Enum.Font.Gotham
	label.TextSize = 16
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = multipliersFrame
	return label
end

local speedLabel = createMultiplierLabel("⚡ Speed: x1.0", Color3.fromRGB(0, 255, 255))
local coinLabel = createMultiplierLabel("💰 Coins: x1.0", Color3.fromRGB(255, 215, 0))
local difficultyLabel = createMultiplierLabel("🎯 Difficulty: ⭐", Color3.fromRGB(255, 100, 100))

------------------------------------------------------------
-- UPDATE UI
------------------------------------------------------------
local function updateWorldUI(worldData)
	worldName.Text = worldData.icon .. " " .. worldData.name
	speedLabel.Text = "⚡ Speed: x" .. worldData.speedMultiplier
	coinLabel.Text = "💰 Coins: x" .. worldData.coinMultiplier

	local stars = string.rep("⭐", worldData.difficulty)
	difficultyLabel.Text = "🎯 Difficulty: " .. stars

	-- Flash animation
	worldPanel.BackgroundTransparency = 0.2
	task.wait(0.1)
	worldPanel.BackgroundTransparency = 0.5
end

------------------------------------------------------------
-- NOTIFICATION SYSTEM
------------------------------------------------------------
local function showNotification(text, color, duration)
	local notification = Instance.new("Frame")
	notification.Size = UDim2.new(0, 350, 0, 60)
	notification.Position = UDim2.new(0.5, -175, 0, -70)
	notification.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	notification.BackgroundTransparency = 0.3
	notification.Parent = worldUI

	local notifCorner = Instance.new("UICorner")
	notifCorner.CornerRadius = UDim.new(0, 12)
	notifCorner.Parent = notification

	local notifText = Instance.new("TextLabel")
	notifText.Size = UDim2.new(1, -20, 1, -20)
	notifText.Position = UDim2.new(0, 10, 0, 10)
	notifText.BackgroundTransparency = 1
	notifText.Text = text
	notifText.TextColor3 = color or Color3.fromRGB(255, 255, 255)
	notifText.Font = Enum.Font.GothamBold
	notifText.TextSize = 20
	notifText.TextWrapped = true
	notifText.Parent = notification

	-- Slide in
	notification:TweenPosition(
		UDim2.new(0.5, -175, 0, 20),
		Enum.EasingDirection.Out,
		Enum.EasingStyle.Bounce,
		0.5,
		true
	)

	-- Slide out
	task.delay(duration or 3, function()
		notification:TweenPosition(
			UDim2.new(0.5, -175, 0, -70),
			Enum.EasingDirection.In,
			Enum.EasingStyle.Quad,
			0.3,
			true,
			function()
				notification:Destroy()
			end
		)
	end)
end

------------------------------------------------------------
-- EVENT HANDLERS
------------------------------------------------------------
worldChanged.OnClientEvent:Connect(function(worldData)
	updateWorldUI(worldData)
	showNotification(
		"🌍 Entered " .. worldData.name .. "!",
		Color3.fromRGB(0, 255, 200),
		2
	)
end)

worldUnlocked.OnClientEvent:Connect(function(worldId, worldName)
	showNotification(
		"🔓 " .. worldName .. " Unlocked!",
		Color3.fromRGB(255, 215, 0),
		3
	)
end)

print("🎨 World UI Loaded")
