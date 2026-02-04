local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Wait for magnet event
local magnetEvent = ReplicatedStorage:WaitForChild("MagnetActivated", 10)
if not magnetEvent then
	warn("MagnetActivated event not found!")
	return
end

-- State
local magnetActive = false
local magnetRange = 50 -- Range to attract coins
local magnetDuration = 0

-- Create magnet UI indicator
local magnetGui = Instance.new("ScreenGui")
magnetGui.Name = "MagnetIndicator"
magnetGui.Parent = playerGui

local magnetLabel = Instance.new("TextLabel")
magnetLabel.Size = UDim2.new(0, 300, 0, 60)
magnetLabel.Position = UDim2.new(0.5, -150, 0.85, 0)
magnetLabel.BackgroundColor3 = Color3.fromRGB(100, 0, 150)
magnetLabel.BackgroundTransparency = 0.3
magnetLabel.Text = ""
magnetLabel.TextColor3 = Color3.fromRGB(255, 200, 255)
magnetLabel.Font = Enum.Font.GothamBold
magnetLabel.TextSize = 24
magnetLabel.TextStrokeTransparency = 0.5
magnetLabel.Visible = false
magnetLabel.Parent = magnetGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = magnetLabel

-- Activation
magnetEvent.OnClientEvent:Connect(function(range, duration)
	magnetActive = true
	magnetRange = range or 50
	magnetDuration = duration or 8
	
	-- Show UI
	magnetLabel.Text = "🧲 MAGNET ACTIVE! 🧲"
	magnetLabel.Visible = true
	TweenService:Create(magnetLabel, TweenInfo.new(0.3), {BackgroundTransparency = 0.1}):Play()
	
	-- Countdown
	spawn(function()
		for i = duration, 0, -1 do
			if not magnetActive then break end
			magnetLabel.Text = "🧲 MAGNET: " .. i .. "s"
			wait(1)
		end
		
		-- Deactivate
		magnetActive = false
		TweenService:Create(magnetLabel, TweenInfo.new(0.5), {BackgroundTransparency = 1, TextTransparency = 1}):Play()
		wait(0.5)
		magnetLabel.Visible = false
		magnetLabel.BackgroundTransparency = 0.3
		magnetLabel.TextTransparency = 0
	end)
	
	print("Magnet activated! Range:", range, "Duration:", duration)
end)

-- Coin attraction loop
RunService.Heartbeat:Connect(function()
	if not magnetActive then return end
	
	local character = player.Character
	if not character then return end
	
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	
	-- Find nearby coins
	for _, obj in pairs(workspace:GetDescendants()) do
		if obj.Name == "Coin" and obj:IsA("BasePart") then
			local distance = (obj.Position - root.Position).Magnitude
			
			if distance <= magnetRange and distance > 5 then
				-- Attract coin
				local direction = (root.Position - obj.Position).Unit
				local speed = math.clamp(distance * 0.5, 5, 30)
				
				-- Move coin towards player
				obj.CFrame = obj.CFrame + (direction * speed * 0.016) -- Framerate independent
			end
		end
	end
end)

print("Magnet Handler loaded!")
