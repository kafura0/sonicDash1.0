local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

-- Wait for character to fully load
local character = player.Character
if not character then
	character = player.CharacterAdded:Wait()
end

local humanoid = character:WaitForChild("Humanoid", 10)
local rootPart = character:WaitForChild("HumanoidRootPart", 10)

if not humanoid or not rootPart then
	warn("Failed to load character components!")
	return
end

print("Character loaded successfully for VisualEffects")

-- Create rolling glow effect
local highlight = Instance.new("Highlight")
highlight.FillColor = Color3.fromRGB(0, 150, 255)
highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
highlight.FillTransparency = 0.5
highlight.OutlineTransparency = 0
highlight.Enabled = false
highlight.Parent = character

-- Create trail
local trail = Instance.new("Trail")
trail.Attachment0 = Instance.new("Attachment", rootPart)
trail.Attachment1 = Instance.new("Attachment", rootPart)
trail.Attachment1.Position = Vector3.new(0, 0, -2)
trail.Color = ColorSequence.new(Color3.fromRGB(0, 150, 255))
trail.Lifetime = 0.5
trail.MinLength = 0.1
trail.Enabled = false
trail.Parent = rootPart

-- Running dust particles
local runDust = Instance.new("ParticleEmitter")
runDust.Texture = "rbxasset://textures/particles/smoke_main.dds"
runDust.Rate = 0
runDust.Lifetime = NumberRange.new(0.5)
runDust.Speed = NumberRange.new(5, 10)
runDust.SpreadAngle = Vector2.new(30, 0)
runDust.Color = ColorSequence.new(Color3.fromRGB(180, 150, 120))
runDust.Size = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.5),
	NumberSequenceKeypoint.new(1, 1)
})
runDust.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.5),
	NumberSequenceKeypoint.new(1, 1)
})
runDust.Acceleration = Vector3.new(0, 5, 0)
runDust.Parent = rootPart

-- Rolling dust particles (more intense)
local rollDust = Instance.new("ParticleEmitter")
rollDust.Texture = "rbxasset://textures/particles/smoke_main.dds"
rollDust.Rate = 0
rollDust.Lifetime = NumberRange.new(0.3)
rollDust.Speed = NumberRange.new(15, 25)
rollDust.SpreadAngle = Vector2.new(60, 60)
rollDust.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 200, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
})
rollDust.Size = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(1, 0)
})
rollDust.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.3),
	NumberSequenceKeypoint.new(1, 1)
})
rollDust.Parent = rootPart

-- State tracking
local isRolling = false
local rollSound = nil
local runSound = nil
local UserInputService = game:GetService("UserInputService")

-- Create running sound (looped)
runSound = Instance.new("Sound")
runSound.Name = "RunSound"
runSound.SoundId = "rbxassetid://142665235"
runSound.Volume = 0.4
runSound.Looped = true
runSound.Parent = rootPart

UserInputService.InputBegan:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift then
		isRolling = true
		highlight.Enabled = true
		trail.Enabled = true
		rollDust.Rate = 80
		runDust.Rate = 0
		
		-- Stop running sound
		if runSound then
			runSound:Stop()
		end
		
		-- Rolling sound (NEW SOUND ID)
		rollSound = Instance.new("Sound")
		rollSound.SoundId = "rbxassetid://9125647528"
		rollSound.Volume = 0.5
		rollSound.Looped = true
		rollSound.Parent = rootPart
		rollSound:Play()
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift then
		isRolling = false
		highlight.Enabled = false
		trail.Enabled = false
		rollDust.Rate = 0
		
		if rollSound then
			rollSound:Stop()
			rollSound:Destroy()
			rollSound = nil
		end
	end
end)

-- Dynamic dust and running sound based on speed
RunService.RenderStepped:Connect(function()
	local speed = rootPart.AssemblyLinearVelocity.Magnitude
	
	-- Running dust when moving (not rolling)
	if not isRolling and speed > 10 and humanoid.FloorMaterial ~= Enum.Material.Air then
		runDust.Rate = math.clamp(speed * 2, 10, 50)
		
		-- Play running sound
		if not runSound.IsPlaying then
			runSound:Play()
		end
		
		-- Adjust pitch based on speed
		runSound.PlaybackSpeed = math.clamp(speed / 30, 0.8, 1.5)
	elseif not isRolling then
		runDust.Rate = 0
		
		-- Stop running sound when not moving
		if runSound and runSound.IsPlaying then
			runSound:Stop()
		end
	end
end)

print("Visual Effects loaded!")
print("- Rolling Glow/Trail: Hold LeftShift")
print("- Dust Effects: Running/Rolling particles")
print("- Running Sound: Plays when moving")
print("- Rolling Sound: Plays when holding LeftShift")

