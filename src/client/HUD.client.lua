-- Simple HUD showing coins

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

task.wait(1) -- Wait for menu to load

-- Create HUD
local hud = Instance.new("ScreenGui")
hud.Name = "HUD"
hud.Parent = playerGui

-- Coin counter
local coinLabel = Instance.new("TextLabel")
coinLabel.Size = UDim2.new(0, 200, 0, 60)
coinLabel.Position = UDim2.new(0, 20, 0, 20)
coinLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
coinLabel.BackgroundTransparency = 0.5
coinLabel.Text = "🪙 0"
coinLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
coinLabel.Font = Enum.Font.GothamBold
coinLabel.TextSize = 32
coinLabel.Parent = hud

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = coinLabel

-- Update coins
local leaderstats = player:WaitForChild("leaderstats")
local coins = leaderstats:WaitForChild("Coins")

coins.Changed:Connect(function()
	coinLabel.Text = "🪙 " .. coins.Value
end)

print("📊 HUD loaded")
