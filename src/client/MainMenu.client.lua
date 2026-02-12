-- Simple main menu with PLAY button

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Create menu
local menu = Instance.new("ScreenGui")
menu.Name = "MainMenu"
menu.Parent = playerGui

-- Background
local bg = Instance.new("Frame")
bg.Size = UDim2.new(1, 0, 1, 0)
bg.BackgroundColor3 = Color3.fromRGB(10, 10, 30)
bg.Parent = menu

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 600, 0, 100)
title.Position = UDim2.new(0.5, -300, 0.25, 0)
title.BackgroundTransparency = 1
title.Text = "⚡ SONIC DASH ⚡"
title.TextColor3 = Color3.fromRGB(0, 255, 255)
title.Font = Enum.Font.FredokaOne
title.TextSize = 72
title.TextStrokeTransparency = 0
title.Parent = menu

-- Play button
local playBtn = Instance.new("TextButton")
playBtn.Size = UDim2.new(0, 300, 0, 80)
playBtn.Position = UDim2.new(0.5, -150, 0.55, 0)
playBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
playBtn.Text = "▶ PLAY"
playBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
playBtn.Font = Enum.Font.GothamBold
playBtn.TextSize = 48
playBtn.Parent = menu

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 20)
corner.Parent = playBtn

-- Start game
playBtn.MouseButton1Click:Connect(function()
	menu:Destroy()

	-- Teleport to spawn
	local char = player.Character
	if char then
		local root = char:FindFirstChild("HumanoidRootPart")
		if root then
			root.CFrame = CFrame.new(0, 10, 0)
		end
	end

	print("🎮 Game started!")
end)

print("📋 Main Menu loaded")
