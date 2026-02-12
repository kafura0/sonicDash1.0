--[[
	SONIC DASH MOVEMENT CONTROLLER
	Mechanics: Jump, Slide, Boost, Grind, Air Dash, Stun
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

------------------------------------------------------------
-- CONFIGURATION
------------------------------------------------------------
local CONFIG = {
	-- Base movement
	BaseSpeed = 30,
	BaseJumpPower = 50,

	-- Jumping
	JumpHeight = 50,
	DoubleJumpEnabled = true,

	-- Sliding
	SlideSpeed = 35,
	SlideDuration = 1,
	SlideHeight = 3, -- Character height when sliding

	-- Boosting
	BoostSpeed = 60,
	BoostDuration = 3,
	BoostCooldown = 5,

	-- Air Dashing
	AirDashForce = 100,
	AirDashCooldown = 2,

	-- Grinding
	GrindSpeed = 40,
	GrindBalance = true,

	-- Stunned
	StunDuration = 1.5,
	StunSlowdown = 0.3, -- 30% of normal speed
}

------------------------------------------------------------
-- STATE VARIABLES
------------------------------------------------------------
local state = {
	isSliding = false,
	isBoosting = false,
	isGrinding = false,
	isStunned = false,
	canDoubleJump = false,
	canAirDash = false,
	boostOnCooldown = false,
	airDashOnCooldown = false,
}

local originalHeight = humanoid.HipHeight

------------------------------------------------------------
-- UI INDICATORS
------------------------------------------------------------
local playerGui = player:WaitForChild("PlayerGui")

local indicators = Instance.new("ScreenGui")
indicators.Name = "MovementIndicators"
indicators.Parent = playerGui

-- Create status label
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0, 250, 0, 50)
statusLabel.Position = UDim2.new(1, -270, 0, 80)
statusLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
statusLabel.BackgroundTransparency = 0.5
statusLabel.Text = ""
statusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextSize = 24
statusLabel.Parent = indicators

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = statusLabel

-- Helper: Update status display
local function updateStatus(text, color)
	statusLabel.Text = text
	statusLabel.TextColor3 = color or Color3.fromRGB(255, 255, 255)
	statusLabel.Visible = text ~= ""
end

------------------------------------------------------------
-- MECHANIC: JUMPING & DOUBLE JUMP
------------------------------------------------------------
local function performJump()
	if state.isStunned or state.isSliding then return end

	if humanoid.FloorMaterial ~= Enum.Material.Air then
		-- Normal jump
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		rootPart.AssemblyLinearVelocity = Vector3.new(
			rootPart.AssemblyLinearVelocity.X,
			CONFIG.JumpHeight,
			rootPart.AssemblyLinearVelocity.Z
		)
		state.canDoubleJump = CONFIG.DoubleJumpEnabled
		state.canAirDash = true
		updateStatus("JUMP", Color3.fromRGB(0, 255, 255))
	elseif state.canDoubleJump then
		-- Double jump
		rootPart.AssemblyLinearVelocity = Vector3.new(
			rootPart.AssemblyLinearVelocity.X,
			CONFIG.JumpHeight * 0.8,
			rootPart.AssemblyLinearVelocity.Z
		)
		state.canDoubleJump = false
		updateStatus("DOUBLE JUMP!", Color3.fromRGB(255, 255, 0))
	end
end

------------------------------------------------------------
-- MECHANIC: SLIDING
------------------------------------------------------------
local function startSlide()
	if state.isStunned or state.isSliding or humanoid.FloorMaterial == Enum.Material.Air then return end

	state.isSliding = true
	humanoid.WalkSpeed = CONFIG.SlideSpeed

	-- Make character lower
	humanoid.HipHeight = CONFIG.SlideHeight

	updateStatus("🏃 SLIDING", Color3.fromRGB(0, 200, 255))

	-- Auto-stop after duration
	task.delay(CONFIG.SlideDuration, function()
		if state.isSliding then
			stopSlide()
		end
	end)
end

local function stopSlide()
	if not state.isSliding then return end

	state.isSliding = false
	humanoid.HipHeight = originalHeight
	humanoid.WalkSpeed = state.isBoosting and CONFIG.BoostSpeed or CONFIG.BaseSpeed
	updateStatus("", nil)
end

------------------------------------------------------------
-- MECHANIC: BOOSTING
------------------------------------------------------------
local function startBoost()
	if state.isStunned or state.isBoosting or state.boostOnCooldown then return end

	state.isBoosting = true
	state.boostOnCooldown = true
	humanoid.WalkSpeed = CONFIG.BoostSpeed

	-- Visual effect
	local trail = Instance.new("Trail")
	local att0 = Instance.new("Attachment", rootPart)
	local att1 = Instance.new("Attachment", rootPart)
	att1.Position = Vector3.new(0, 0, 2)
	trail.Attachment0 = att0
	trail.Attachment1 = att1
	trail.Color = ColorSequence.new(Color3.fromRGB(255, 150, 0))
	trail.Lifetime = 0.5
	trail.Parent = rootPart

	updateStatus("⚡ BOOST!", Color3.fromRGB(255, 150, 0))

	-- Duration
	task.delay(CONFIG.BoostDuration, function()
		state.isBoosting = false
		humanoid.WalkSpeed = CONFIG.BaseSpeed
		trail:Destroy()
		att0:Destroy()
		att1:Destroy()
		updateStatus("", nil)
	end)

	-- Cooldown
	task.delay(CONFIG.BoostCooldown, function()
		state.boostOnCooldown = false
	end)
end

------------------------------------------------------------
-- MECHANIC: AIR DASH
------------------------------------------------------------
local function performAirDash()
	if state.isStunned or not state.canAirDash or state.airDashOnCooldown then return end
	if humanoid.FloorMaterial ~= Enum.Material.Air then return end

	state.canAirDash = false
	state.airDashOnCooldown = true

	-- Forward dash
	local lookVector = rootPart.CFrame.LookVector
	rootPart.AssemblyLinearVelocity = Vector3.new(
		lookVector.X * CONFIG.AirDashForce,
		rootPart.AssemblyLinearVelocity.Y * 0.5,
		lookVector.Z * CONFIG.AirDashForce
	)

	-- Flash effect
	local flash = Instance.new("Part")
	flash.Shape = Enum.PartType.Ball
	flash.Size = Vector3.new(5, 5, 5)
	flash.CFrame = rootPart.CFrame
	flash.Anchored = true
	flash.CanCollide = false
	flash.Material = Enum.Material.Neon
	flash.Color = Color3.fromRGB(0, 255, 255)
	flash.Transparency = 0.5
	flash.Parent = workspace

	TweenService:Create(flash, TweenInfo.new(0.3), {
		Transparency = 1,
		Size = Vector3.new(10, 10, 10)
	}):Play()

	game:GetService("Debris"):AddItem(flash, 0.3)

	updateStatus("💨 AIR DASH!", Color3.fromRGB(0, 255, 255))

	task.delay(0.5, function()
		updateStatus("", nil)
	end)

	-- Cooldown
	task.delay(CONFIG.AirDashCooldown, function()
		state.airDashOnCooldown = false
	end)
end

------------------------------------------------------------
-- MECHANIC: GRINDING
------------------------------------------------------------
local function startGrinding(rail)
	if state.isStunned or state.isGrinding then return end

	state.isGrinding = true
	humanoid.WalkSpeed = CONFIG.GrindSpeed

	updateStatus("🛹 GRINDING", Color3.fromRGB(255, 0, 255))

	-- Sparks effect
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 200, 0))
	sparks.Rate = 50
	sparks.Lifetime = NumberRange.new(0.5)
	sparks.Speed = NumberRange.new(5)
	sparks.Parent = rootPart

	-- Auto-stop when leaving rail
	local connection
	connection = RunService.Heartbeat:Connect(function()
		if not state.isGrinding then
			connection:Disconnect()
			sparks:Destroy()
			return
		end

		-- Check if still on rail
		local ray = Ray.new(rootPart.Position, Vector3.new(0, -5, 0))
		local hit = workspace:FindPartOnRay(ray, character)

		if not hit or hit.Name ~= "GrindRail" then
			state.isGrinding = false
			humanoid.WalkSpeed = CONFIG.BaseSpeed
			updateStatus("", nil)
		end
	end)
end

------------------------------------------------------------
-- MECHANIC: STUNNED
------------------------------------------------------------
local function applyStun()
	if state.isStunned then return end

	state.isStunned = true
	local prevSpeed = humanoid.WalkSpeed
	humanoid.WalkSpeed = CONFIG.BaseSpeed * CONFIG.StunSlowdown

	-- Visual effect
	local starsAttachment = Instance.new("Attachment")
	starsAttachment.Parent = character:FindFirstChild("Head") or rootPart

	local stars = Instance.new("ParticleEmitter")
	stars.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	stars.Color = ColorSequence.new(Color3.fromRGB(255, 255, 0))
	stars.Rate = 20
	stars.Lifetime = NumberRange.new(1)
	stars.Speed = NumberRange.new(2)
	stars.SpreadAngle = Vector2.new(180, 180)
	stars.Parent = starsAttachment

	updateStatus("😵 STUNNED!", Color3.fromRGB(255, 0, 0))

	-- Duration
	task.delay(CONFIG.StunDuration, function()
		state.isStunned = false
		humanoid.WalkSpeed = prevSpeed
		stars:Destroy()
		starsAttachment:Destroy()
		updateStatus("", nil)
	end)
end

------------------------------------------------------------
-- INPUT HANDLING
------------------------------------------------------------
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end

	if input.KeyCode == Enum.KeyCode.Space then
		performJump()
	elseif input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.C then
		startSlide()
	elseif input.KeyCode == Enum.KeyCode.LeftShift then
		startBoost()
	elseif input.KeyCode == Enum.KeyCode.E then
		performAirDash()
	end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
	if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.C then
		stopSlide()
	end
end)

------------------------------------------------------------
-- COLLISION DETECTION
------------------------------------------------------------
-- Grind rails and obstacles
rootPart.Touched:Connect(function(hit)
	if hit.Name == "GrindRail" then
		startGrinding(hit)
	elseif hit.Name == "Obstacle" or hit.Name == "MovingHazard" then
		applyStun()
	end
end)

-- Listen for server stun events
local stunEvent = ReplicatedStorage:WaitForChild("StunPlayer", 5)
if stunEvent then
	stunEvent.OnClientEvent:Connect(function()
		applyStun()
	end)
end

-- Reset double jump when landing
humanoid.StateChanged:Connect(function(oldState, newState)
	if newState == Enum.HumanoidStateType.Landed then
		state.canDoubleJump = false
		state.canAirDash = false
	end
end)

------------------------------------------------------------
-- INITIALIZATION
------------------------------------------------------------
humanoid.WalkSpeed = CONFIG.BaseSpeed
humanoid.JumpPower = CONFIG.BaseJumpPower

print("🎮 Movement Controller Loaded")
print("CONTROLS:")
print("  SPACE - Jump (double jump in air)")
print("  CTRL/C - Slide")
print("  SHIFT - Boost")
print("  E - Air Dash")
