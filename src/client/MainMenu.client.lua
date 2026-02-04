local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Create Main Menu
local menuGui = Instance.new("ScreenGui")
menuGui.Name = "MainMenu"
menuGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
menuGui.Parent = playerGui

-- Background (Dark gradient)
local bg = Instance.new("Frame")
bg.Name = "Background"
bg.Size = UDim2.new(1, 0, 1, 0)
bg.BackgroundColor3 = Color3.fromRGB(10, 10, 30)
bg.BorderSizePixel = 0
bg.Parent = menuGui

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 10, 40)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 50, 100))
})
gradient.Rotation = 45
gradient.Parent = bg

-- Animated particles background
local particles = Instance.new("Frame")
particles.Size = UDim2.new(1, 0, 1, 0)
particles.BackgroundTransparency = 1
particles.Parent = bg

for i = 1, 20 do
	local particle = Instance.new("Frame")
	particle.Size = UDim2.new(0, math.random(2, 6), 0, math.random(2, 6))
	particle.Position = UDim2.new(math.random(), 0, math.random(), 0)
	particle.BackgroundColor3 = Color3.fromRGB(100, 200, 255)
	particle.BorderSizePixel = 0
	particle.BackgroundTransparency = 0.7
	particle.Parent = particles
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = particle
end

-- Game Title
local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(0, 600, 0, 120)
title.Position = UDim2.new(0.5, -300, 0.15, 0)
title.BackgroundTransparency = 1
title.Text = "⚡ SONIC DASH ⚡"
title.TextColor3 = Color3.fromRGB(0, 200, 255)
title.Font = Enum.Font.FredokaOne
title.TextSize = 72
title.TextStrokeTransparency = 0
title.TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
title.Parent = menuGui

-- Subtitle
local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(0, 500, 0, 40)
subtitle.Position = UDim2.new(0.5, -250, 0.28, 0)
subtitle.BackgroundTransparency = 1
subtitle.Text = "High-Speed Platform Runner"
subtitle.TextColor3 = Color3.fromRGB(200, 220, 255)
subtitle.Font = Enum.Font.GothamBold
subtitle.TextSize = 24
subtitle.Parent = menuGui

-- Level Selection Container
local levelFrame = Instance.new("Frame")
levelFrame.Name = "LevelSelection"
levelFrame.Size = UDim2.new(0, 900, 0, 400)
levelFrame.Position = UDim2.new(0.5, -450, 0.45, 0)
levelFrame.BackgroundTransparency = 1
levelFrame.Parent = menuGui

local levelGrid = Instance.new("UIGridLayout")
levelGrid.CellSize = UDim2.new(0, 170, 0, 180)
levelGrid.CellPadding = UDim2.new(0, 10, 0, 10)
levelGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
levelGrid.Parent = levelFrame

-- Level Definitions
local levels = {
	{Name = "Open Road", Icon = "🛣️", Color = Color3.fromRGB(80, 80, 80), Difficulty = 1},
	{Name = "Town", Icon = "🏙️", Color = Color3.fromRGB(100, 100, 120), Difficulty = 2},
	{Name = "Jungle", Icon = "🌴", Color = Color3.fromRGB(0, 150, 50), Difficulty = 3},
	{Name = "Desert", Icon = "🏜️", Color = Color3.fromRGB(238, 203, 173), Difficulty = 2},
	{Name = "Snow", Icon = "❄️", Color = Color3.fromRGB(200, 230, 255), Difficulty = 4},
}

-- Create level cards
for i, level in ipairs(levels) do
	local card = Instance.new("TextButton")
	card.Name = level.Name
	card.BackgroundColor3 = level.Color
	card.BorderSizePixel = 0
	card.AutoButtonColor = false
	card.Text = ""
	card.Parent = levelFrame
	
	local cardCorner = Instance.new("UICorner")
	cardCorner.CornerRadius = UDim.new(0, 16)
	cardCorner.Parent = card
	
	-- Icon
	local icon = Instance.new("TextLabel")
	icon.Size = UDim2.new(1, 0, 0, 60)
	icon.Position = UDim2.new(0, 0, 0, 20)
	icon.BackgroundTransparency = 1
	icon.Text = level.Icon
	icon.TextSize = 48
	icon.Parent = card
	
	-- Name
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, -10, 0, 30)
	nameLabel.Position = UDim2.new(0, 5, 0, 90)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = level.Name
	nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.TextSize = 18
	nameLabel.TextStrokeTransparency = 0.5
	nameLabel.Parent = card
	
	-- Difficulty stars
	local diffText = "⭐"
	for j = 2, level.Difficulty do
		diffText = diffText .. "⭐"
	end
	
	local diff = Instance.new("TextLabel")
	diff.Size = UDim2.new(1, 0, 0, 25)
	diff.Position = UDim2.new(0, 0, 0, 125)
	diff.BackgroundTransparency = 1
	diff.Text = diffText
	diff.TextSize = 16
	diff.Parent = card
	
	-- Glow effect
	local glow = Instance.new("ImageLabel")
	glow.Size = UDim2.new(1, 20, 1, 20)
	glow.Position = UDim2.new(0, -10, 0, -10)
	glow.BackgroundTransparency = 1
	glow.ImageColor3 = level.Color
	glow.ImageTransparency = 0.5
	glow.ScaleType = Enum.ScaleType.Slice
	glow.SliceCenter = Rect.new(10, 10, 10, 10)
	glow.ZIndex = 0
	glow.Parent = card
	
	-- Hover animation
	card.MouseEnter:Connect(function()
		TweenService:Create(card, TweenInfo.new(0.2), {Size = UDim2.new(0, 180, 0, 190)}):Play()
		TweenService:Create(glow, TweenInfo.new(0.2), {ImageTransparency = 0.2}):Play()
	end)
	
	card.MouseLeave:Connect(function()
		TweenService:Create(card, TweenInfo.new(0.2), {Size = UDim2.new(0, 170, 0, 180)}):Play()
		TweenService:Create(glow, TweenInfo.new(0.2), {ImageTransparency = 0.5}):Play()
	end)
	
	-- Start game on click
	card.MouseButton1Click:Connect(function()
		-- Flash effect
		TweenService:Create(card, TweenInfo.new(0.1), {BackgroundTransparency = 0.5}):Play()
		wait(0.1)
		TweenService:Create(card, TweenInfo.new(0.1), {BackgroundTransparency = 0}):Play()
		
		-- Fade out menu
		TweenService:Create(menuGui, TweenInfo.new(0.5), {Enabled = false}):Play()
		
		-- Start game (teleport to spawn)
		local char = player.Character
		if char then
			local spawn = workspace:FindFirstChild("GameLevel") 
				and workspace.GameLevel:FindFirstChild("SpawnLocation")
			if spawn then
				char:MoveTo(spawn.Position + Vector3.new(0, 5, 0))
			end
		end
		
		wait(0.5)
		menuGui:Destroy()
	end)
end

-- Animate title
local function animateTitle()
	while menuGui.Parent do
		TweenService:Create(title, TweenInfo.new(1.5, Enum.EasingStyle.Sine), {
			TextColor3 = Color3.fromRGB(100, 255, 200)
		}):Play()
		wait(1.5)
		TweenService:Create(title, TweenInfo.new(1.5, Enum.EasingStyle.Sine), {
			TextColor3 = Color3.fromRGB(0, 200, 255)
		}):Play()
		wait(1.5)
	end
end

spawn(animateTitle)

print("Main Menu loaded!")
