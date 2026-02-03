local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local PhysicsUtil = require(ReplicatedStorage.Shared.PhysicsUtil)

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- Configuration
local CONFIG = {
	MaxSpeed = 80,
	Acceleration = 40,
	Deceleration = 60,
	RollSpeedMultiplier = 1.5,
	JumpPower = 60,
	Friction = 0.5,
	SlopeAssist = 1.2, -- Gravity multiplier on slopes
}

-- State
local State = {
	IsRolling = false,
	Speed = 0,
	Velocity = Vector3.new() -- Custom velocity tracking
}

local function UpdateMovement(dt)
	-- Get Move Direction
	local moveDir = humanoid.MoveDirection
	
	-- Calculate Target Speed
	local targetSpeed = 0
	if moveDir.Magnitude > 0.1 then
		targetSpeed = CONFIG.MaxSpeed
		if State.IsRolling then
			targetSpeed *= CONFIG.RollSpeedMultiplier
		end
	end
	
	-- Acceleration / Deceleration
	if targetSpeed > State.Speed then
		State.Speed = math.min(targetSpeed, State.Speed + CONFIG.Acceleration * dt)
	else
		State.Speed = math.max(targetSpeed, State.Speed - CONFIG.Deceleration * dt)
	end
	
	-- Raycast for Ground Normal (Slope Physics)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {character}
	params.FilterType = Enum.RaycastFilterType.Exclude
	
	local groundRay = workspace:Raycast(rootPart.Position, Vector3.new(0, -5, 0), params)
	local groundNormal = Vector3.yAxis
	
	if groundRay then
		groundNormal = groundRay.Normal
		
		-- Slope acceleration logic
		local slopeAccel = PhysicsUtil.GetSlopeAcceleration(groundNormal, 20)
		-- Add slope acceleration to momentum if we are strictly rolling or running fast
		if State.IsRolling then
			State.Speed += slopeAccel.Magnitude * dt * 5 -- Gain speed down slopes
		end
	end
	
	-- Apply Movement
	-- We disable default humanoid movement logic by zeroing WalkSpeed when custom moving, 
	-- but for now let's try to just set WalkSpeed dynamically or use AssemblyLinearVelocity
	
	-- Hybrid approach: Set Humanoid WalkSpeed for animation support, but rely on Force for momentum?
	-- For Sonic physics, VectorForce is best.
	
	humanoid.WalkSpeed = State.Speed 
	-- Note: Real sonic physics need LinearVelocity/VectorForce to avoid instant stops.
	-- Let's stick to modifying WalkSpeed for the 'Prototype' phase as it's more stable for Roblox Avatars,
	-- but we modulate it to fake momentum.
	
end

-- Input Handling
local function OnRoll(actionName, inputState, inputObject)
	if inputState == Enum.UserInputState.Begin then
		State.IsRolling = true
		humanoid.JumpPower = 0 -- Cannot jump while rolling (maybe?)
		-- Visuals: Curl ball (TODO)
	elseif inputState == Enum.UserInputState.End then
		State.IsRolling = false
		humanoid.JumpPower = CONFIG.JumpPower
	end
end

ContextActionService:BindAction("Roll", OnRoll, true, Enum.KeyCode.LeftShift)

-- Loop
RunService.Heartbeat:Connect(UpdateMovement)

-- Cleanup on respawn
player.CharacterAdded:Connect(function(newChar)
	character = newChar
	humanoid = newChar:WaitForChild("Humanoid")
	rootPart = newChar:WaitForChild("HumanoidRootPart")
end)
