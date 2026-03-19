--[[
	SONIC DASH MOVEMENT v4.0 — COMPLETE

	Phase 1: Momentum (acceleration curves, deceleration, slope physics)
	Phase 2: Jump polish (coyote time, jump buffer, spring pads, variable arc)
	Phase 3: Wall run + wall jump + ledge grab
	Phase 4: Homing attack + bounce chain + aerial tricks + boost meter
	Phase 5: Spin dash (charge from standstill) + zone modifiers hook

	CONTROLS:
	  SPACE           — Jump / Double Jump / Wall Jump
	  CTRL / C        — Slide (moving) or Spin Dash charge (standing still)
	  SHIFT           — Boost (free when boost meter full)
	  E               — Air Dash / Homing Attack (auto-targets)
	  Q               — Aerial Trick (fills boost meter)
	  SPACE (on wall) — Wall Jump
]]

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local TweenService     = game:GetService("TweenService")
local CollectionService= game:GetService("CollectionService")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local Debris           = game:GetService("Debris")

local player    = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid  = character:WaitForChild("Humanoid")
local hrp       = character:WaitForChild("HumanoidRootPart")

------------------------------------------------------------
-- CONFIG
------------------------------------------------------------
local CONFIG = {
	-- Ground movement
	TopSpeed          = 60,
	BoostTopSpeed     = 95,
	Acceleration      = 8,
	Deceleration      = 18,
	TurnSpeed         = 6,

	-- Slopes
	SlopeAccelBonus   = 22,
	SlopeDecelPenalty = 18,
	SlopeThreshold    = 0.18,

	-- Jump
	JumpForce         = 58,
	DoubleJumpForce   = 46,
	HoldJumpGravity   = 0.68,
	FallGravity       = 2.3,
	MaxJumpHoldTime   = 0.35,
	DoubleJumpEnabled = true,

	-- Phase 2: Jump polish
	CoyoteTime        = 0.14,
	JumpBuffer        = 0.14,

	-- Slide
	SlideDuration     = 1.0,
	SlideSpeedBoost   = 1.25,
	SlideHeight       = 0.5,

	-- Boost
	BoostDuration     = 3,
	BoostCooldown     = 5,
	BoostSurge        = 45,

	-- Air Dash / Homing
	AirDashForce      = 85,
	AirDashCooldown   = 2,
	HomingRange       = 35,
	HomingForce       = 100,

	-- Phase 3: Wall Run
	WallRunDuration   = 2.2,
	WallRunGravity    = 0.25,
	WallRunSpeed      = 55,
	WallJumpForce     = 52,
	WallJumpAway      = 35,
	WallDetectDist    = 3.2,

	-- Grind
	GrindSpeed        = 50,

	-- Stun
	StunDuration      = 1.5,
	StunSpeedMult     = 0.3,

	-- Phase 4: Tricks & Boost Meter
	TrickBoostFill    = 0.22,
	MaxTricksPerJump  = 4,
	TrickCooldown     = 0.4,
	SpringForce       = 90,

	-- Phase 4: Homing Bounce
	HomingBounceForce = 48,    -- upward pop after hitting a target
	HomingBounceDelay = 0.08,  -- seconds after launch before checking impact

	-- Phase 5: Ledge Grab
	LedgeDetectFwd    = 2.8,   -- forward raycast distance
	LedgeDetectLow    = 0.6,   -- height offset for low ray (chest)
	LedgeDetectHigh   = 2.8,   -- height offset for high ray (above head)
	LedgePullDelay    = 0.25,  -- pause before auto pull-up
	LedgePullForce    = 38,    -- upward velocity on pull-up
	LedgePullFwd      = 18,    -- forward velocity on pull-up

	-- Phase 5: Spin Dash
	SpinDashMinSpeed  = 45,    -- burst speed with zero charge
	SpinDashMaxSpeed  = 115,   -- burst speed with full charge
	SpinDashChargeTime= 1.6,   -- seconds to reach full charge
}

------------------------------------------------------------
-- STATE
------------------------------------------------------------
local state = {
	currentSpeed      = 0,
	targetSpeed       = 60,
	isSliding         = false,
	isBoosting        = false,
	isGrinding        = false,
	isStunned         = false,
	isWallRunning     = false,
	isOnSpring        = false,
	isJumpHeld        = false,
	jumpHeldTime      = 0,
	canDoubleJump     = false,
	hasDoubleJumped   = false,
	canAirDash        = false,
	wasGrounded       = false,
	coyoteTimeLeft    = 0,
	jumpBufferLeft    = 0,
	wallRunTimeLeft   = 0,
	wallNormal        = Vector3.zero,
	wallRunSide       = 0,
	boostMeter        = 0,
	trickCount        = 0,
	trickCooldownLeft = 0,
	lastTrickTime     = 0,
	boostOnCooldown   = false,
	airDashOnCooldown = false,

	-- Ledge grab
	isLedgeGrabbing   = false,
	ledgeGrabTimer    = 0,

	-- Spin dash
	isChargingSpinDash = false,
	spinDashCharge     = 0,

	-- Zone modifier (set by zone scripts via shared module)
	speedMult         = 1.0,   -- e.g. 0.85 for desert sand drag
	frictionMult      = 1.0,   -- e.g. 0.3 for ice (slow decel)
}

local originalHipHeight = humanoid.HipHeight

------------------------------------------------------------
-- UTILITY
------------------------------------------------------------
local function lerp(a, b, t) return a + (b - a) * t end
local function isGrounded() return humanoid.FloorMaterial ~= Enum.Material.Air end

local function getFloorNormal()
	local p = RaycastParams.new()
	p.FilterDescendantsInstances = {character}
	p.FilterType = Enum.RaycastFilterType.Exclude
	local r = workspace:Raycast(hrp.Position, Vector3.new(0, -4, 0), p)
	return r and r.Normal or nil
end

local function castWall(direction)
	local p = RaycastParams.new()
	p.FilterDescendantsInstances = {character}
	p.FilterType = Enum.RaycastFilterType.Exclude
	return workspace:Raycast(hrp.Position, direction * CONFIG.WallDetectDist, p)
end

local function getHVel()
	return Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z)
end

local function spawnEffect(pos, color, size, lifetime)
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(size, size, size)
	p.CFrame = CFrame.new(pos)
	p.Anchored = true
	p.CanCollide = false
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Transparency = 0.4
	p.Parent = workspace
	TweenService:Create(p, TweenInfo.new(lifetime), {
		Transparency = 1, Size = Vector3.new(size * 2, size * 2, size * 2)
	}):Play()
	Debris:AddItem(p, lifetime)
end

------------------------------------------------------------
-- UI
------------------------------------------------------------
local playerGui = player:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("MovementIndicators")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MovementIndicators"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0, 260, 0, 50)
statusLabel.Position = UDim2.new(1, -280, 0, 80)
statusLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
statusLabel.BackgroundTransparency = 0.5
statusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextSize = 24
statusLabel.Text = ""
statusLabel.Visible = false
statusLabel.Parent = gui
Instance.new("UICorner", statusLabel).CornerRadius = UDim.new(0, 10)

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0, 180, 0, 36)
speedLabel.Position = UDim2.new(1, -200, 1, -120)
speedLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
speedLabel.BackgroundTransparency = 0.5
speedLabel.TextColor3 = Color3.fromRGB(0, 255, 180)
speedLabel.Font = Enum.Font.GothamBold
speedLabel.TextSize = 20
speedLabel.Text = "SPD: 0"
speedLabel.Parent = gui
Instance.new("UICorner", speedLabel).CornerRadius = UDim.new(0, 8)

local boostBg = Instance.new("Frame")
boostBg.Size = UDim2.new(0, 180, 0, 18)
boostBg.Position = UDim2.new(1, -200, 1, -75)
boostBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
boostBg.BorderSizePixel = 0
boostBg.Parent = gui
Instance.new("UICorner", boostBg).CornerRadius = UDim.new(0, 6)

local boostFill = Instance.new("Frame")
boostFill.Size = UDim2.new(0, 0, 1, 0)
boostFill.BackgroundColor3 = Color3.fromRGB(255, 180, 0)
boostFill.BorderSizePixel = 0
boostFill.Parent = boostBg
Instance.new("UICorner", boostFill).CornerRadius = UDim.new(0, 6)

local boostLabel = Instance.new("TextLabel")
boostLabel.Size = UDim2.new(1, 0, 1, 0)
boostLabel.BackgroundTransparency = 1
boostLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
boostLabel.Font = Enum.Font.GothamBold
boostLabel.TextSize = 11
boostLabel.Text = "BOOST METER"
boostLabel.Parent = boostBg

local trickLabel = Instance.new("TextLabel")
trickLabel.Size = UDim2.new(0, 260, 0, 44)
trickLabel.Position = UDim2.new(0.5, -130, 0.65, 0)
trickLabel.BackgroundTransparency = 1
trickLabel.TextColor3 = Color3.fromRGB(255, 220, 0)
trickLabel.Font = Enum.Font.GothamBold
trickLabel.TextSize = 28
trickLabel.Text = ""
trickLabel.Visible = false
trickLabel.Parent = gui

local function updateStatus(text, color)
	statusLabel.Text = text
	statusLabel.TextColor3 = color or Color3.fromRGB(255, 255, 255)
	statusLabel.Visible = text ~= ""
end

local function updateBoostMeter()
	local fill = math.clamp(state.boostMeter, 0, 1)
	TweenService:Create(boostFill, TweenInfo.new(0.1), {
		Size = UDim2.new(fill, 0, 1, 0)
	}):Play()
	boostFill.BackgroundColor3 = fill >= 1
		and Color3.fromRGB(255, 80, 0)
		or Color3.fromRGB(255, 180, 0)
end

local function showTrick(name)
	trickLabel.Text = name
	trickLabel.Visible = true
	trickLabel.TextTransparency = 0
	TweenService:Create(trickLabel, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TextTransparency = 1
	}):Play()
	task.delay(0.9, function() trickLabel.Visible = false end)
end

-- Spin dash charge ring (bottom-center)
local spinRingBg = Instance.new("Frame")
spinRingBg.Size = UDim2.new(0, 64, 0, 64)
spinRingBg.Position = UDim2.new(0.5, -32, 1, -100)
spinRingBg.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
spinRingBg.BackgroundTransparency = 0.4
spinRingBg.BorderSizePixel = 0
spinRingBg.Visible = false
spinRingBg.Parent = gui
Instance.new("UICorner", spinRingBg).CornerRadius = UDim.new(1, 0)

local spinRingFill = Instance.new("Frame")
spinRingFill.Size = UDim2.new(0, 0, 0, 0)
spinRingFill.Position = UDim2.new(0.5, 0, 0.5, 0)
spinRingFill.AnchorPoint = Vector2.new(0.5, 0.5)
spinRingFill.BackgroundColor3 = Color3.fromRGB(255, 80, 0)
spinRingFill.BorderSizePixel = 0
spinRingFill.Parent = spinRingBg
Instance.new("UICorner", spinRingFill).CornerRadius = UDim.new(1, 0)

local spinRingLabel = Instance.new("TextLabel")
spinRingLabel.Size = UDim2.new(1, 0, 1, 0)
spinRingLabel.BackgroundTransparency = 1
spinRingLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
spinRingLabel.Font = Enum.Font.GothamBold
spinRingLabel.TextSize = 13
spinRingLabel.Text = "SPIN"
spinRingLabel.Parent = spinRingBg

local function updateSpinDashUI(charge)
	local pct = math.clamp(charge, 0, 1)
	spinRingBg.Visible = pct > 0
	local s = pct * 56
	spinRingFill.Size = UDim2.new(0, s, 0, s)
	spinRingFill.BackgroundColor3 = pct >= 1
		and Color3.fromRGB(255, 30, 0)
		or Color3.fromRGB(255, 140 + math.floor(pct * 80), 0)
end

------------------------------------------------------------
-- LEDGE GRAB
------------------------------------------------------------
local function detectLedge()
	if state.isLedgeGrabbing or isGrounded() then return false end
	if state.isWallRunning or state.isGrinding then return false end
	-- Only check when ascending or near peak (not falling fast)
	if hrp.AssemblyLinearVelocity.Y < -8 then return false end

	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {character}
	params.FilterType = Enum.RaycastFilterType.Exclude

	local fwd     = hrp.CFrame.LookVector
	local origin  = hrp.Position
	local lowRay  = workspace:Raycast(origin + Vector3.new(0, CONFIG.LedgeDetectLow,  0), fwd * CONFIG.LedgeDetectFwd, params)
	local highRay = workspace:Raycast(origin + Vector3.new(0, CONFIG.LedgeDetectHigh, 0), fwd * CONFIG.LedgeDetectFwd, params)

	-- Ledge = low ray hits a wall, high ray clears it (open above ledge)
	if lowRay and not highRay then
		-- Make sure the surface we'd land on is roughly flat (a rooftop, not a slope wall)
		if lowRay.Normal.Y > 0.6 then return false end -- too flat = floor, not wall
		return true
	end
	return false
end

local function triggerLedgeGrab()
	if state.isLedgeGrabbing then return end
	state.isLedgeGrabbing = true
	state.canDoubleJump   = false

	-- Freeze in place briefly
	hrp.AssemblyLinearVelocity = Vector3.zero
	humanoid.WalkSpeed = 0
	updateStatus("LEDGE GRAB!", Color3.fromRGB(255, 200, 0))
	spawnEffect(hrp.Position, Color3.fromRGB(255, 200, 0), 3, 0.25)

	-- Pull up after short delay
	task.delay(CONFIG.LedgePullDelay, function()
		if not state.isLedgeGrabbing then return end
		local fwd = hrp.CFrame.LookVector
		hrp.AssemblyLinearVelocity = Vector3.new(
			fwd.X * CONFIG.LedgePullFwd,
			CONFIG.LedgePullForce,
			fwd.Z * CONFIG.LedgePullFwd
		)
		state.isLedgeGrabbing = false
		state.canAirDash      = true
		updateStatus("", nil)
	end)
end

------------------------------------------------------------
-- SPIN DASH
------------------------------------------------------------
local function startSpinDashCharge()
	if state.isStunned or state.isSliding or state.isChargingSpinDash then return end
	if not isGrounded() then return end
	if state.currentSpeed > 5 then return end  -- must be near standstill

	state.isChargingSpinDash = true
	state.spinDashCharge     = 0
	updateStatus("CHARGING...", Color3.fromRGB(255, 140, 0))
end

local function releaseSpinDash()
	if not state.isChargingSpinDash then return end
	state.isChargingSpinDash = false

	local charge  = state.spinDashCharge
	local speed   = CONFIG.SpinDashMinSpeed + (CONFIG.SpinDashMaxSpeed - CONFIG.SpinDashMinSpeed) * charge
	local look    = hrp.CFrame.LookVector

	state.currentSpeed = speed
	state.targetSpeed  = CONFIG.TopSpeed  -- bleed down to normal after burst

	hrp.AssemblyLinearVelocity = Vector3.new(
		look.X * speed,
		hrp.AssemblyLinearVelocity.Y,
		look.Z * speed
	)

	state.spinDashCharge = 0
	updateSpinDashUI(0)

	local label = charge >= 0.95 and "MAX SPIN DASH!" or "SPIN DASH!"
	local color = charge >= 0.95 and Color3.fromRGB(255, 30, 0) or Color3.fromRGB(255, 120, 0)
	updateStatus(label, color)
	spawnEffect(hrp.Position, color, 5 + charge * 4, 0.4)
	task.delay(0.6, function() updateStatus("", nil) end)
end

------------------------------------------------------------
-- SPRING PAD
------------------------------------------------------------
local function handleSpringPad(hit)
	if not (hit:HasTag("SpringPad") or hit.Name == "SpringPad") then return end
	if state.isOnSpring then return end
	state.isOnSpring = true
	hrp.AssemblyLinearVelocity = Vector3.new(
		hrp.AssemblyLinearVelocity.X,
		CONFIG.SpringForce,
		hrp.AssemblyLinearVelocity.Z
	)
	state.canDoubleJump = true
	state.canAirDash    = true
	spawnEffect(hrp.Position, Color3.fromRGB(255, 255, 0), 4, 0.4)
	updateStatus("SPRING!", Color3.fromRGB(255, 255, 0))
	task.delay(0.5, function()
		state.isOnSpring = false
		updateStatus("", nil)
	end)
end

------------------------------------------------------------
-- WALL RUN
------------------------------------------------------------
local function stopWallRun()
	if not state.isWallRunning then return end
	state.isWallRunning = false
	state.wallNormal    = Vector3.zero
	updateStatus("", nil)
end

local function startWallRun(normal, side)
	if state.isWallRunning or isGrounded() then return end
	if getHVel().Magnitude < 15 then return end
	state.isWallRunning   = true
	state.wallNormal      = normal
	state.wallRunSide     = side
	state.wallRunTimeLeft = CONFIG.WallRunDuration
	state.canDoubleJump   = true

	updateStatus(side == -1 and "WALL RUN" or "WALL RUN", Color3.fromRGB(0, 220, 255))

	local att0 = Instance.new("Attachment", hrp)
	local att1 = Instance.new("Attachment", hrp)
	att1.Position = Vector3.new(0, -1, 0)
	local trail = Instance.new("Trail")
	trail.Attachment0 = att0
	trail.Attachment1 = att1
	trail.Color = ColorSequence.new(Color3.fromRGB(0, 200, 255))
	trail.Lifetime = 0.3
	trail.Parent = hrp
	task.delay(CONFIG.WallRunDuration + 0.2, function()
		if att0 and att0.Parent then att0:Destroy() end
		if att1 and att1.Parent then att1:Destroy() end
		if trail and trail.Parent then trail:Destroy() end
	end)
end

local function wallJump()
	if not state.isWallRunning then return end
	local away = state.wallNormal
	hrp.AssemblyLinearVelocity = Vector3.new(
		away.X * CONFIG.WallJumpAway,
		CONFIG.WallJumpForce,
		away.Z * CONFIG.WallJumpAway
	)
	stopWallRun()
	state.canDoubleJump = false
	state.canAirDash    = true
	updateStatus("WALL JUMP!", Color3.fromRGB(0, 255, 200))
	task.delay(0.6, function() updateStatus("", nil) end)
end

------------------------------------------------------------
-- HOMING ATTACK / AIR DASH
------------------------------------------------------------
local function findHomingTarget()
	local best, bestDist = nil, CONFIG.HomingRange
	for _, obj in ipairs(CollectionService:GetTagged("HomingTarget")) do
		local part = obj:IsA("BasePart") and obj or obj:FindFirstChild("HumanoidRootPart")
		if part then
			local d = (part.Position - hrp.Position).Magnitude
			if d < bestDist then bestDist = d; best = part end
		end
	end
	return best
end

local function performHomingOrAirDash()
	if state.isStunned or not state.canAirDash or state.airDashOnCooldown then return end
	if isGrounded() then return end

	state.canAirDash      = false
	state.airDashOnCooldown = true

	local target = findHomingTarget()
	if target then
		local dir = (target.Position - hrp.Position).Unit
		hrp.AssemblyLinearVelocity = dir * CONFIG.HomingForce
		spawnEffect(hrp.Position, Color3.fromRGB(255, 50, 50), 5, 0.3)
		updateStatus("HOMING!", Color3.fromRGB(255, 50, 50))

		-- Bounce chain: monitor distance to target, pop upward on impact
		local targetRef = target
		task.delay(CONFIG.HomingBounceDelay, function()
			local monitorConn
			monitorConn = RunService.Heartbeat:Connect(function()
				if not targetRef or not targetRef.Parent then
					monitorConn:Disconnect()
					return
				end
				local dist = (hrp.Position - targetRef.Position).Magnitude
				if dist < 6 then
					monitorConn:Disconnect()
					-- Bounce upward — allows chaining to next target
					hrp.AssemblyLinearVelocity = Vector3.new(
						hrp.AssemblyLinearVelocity.X,
						CONFIG.HomingBounceForce,
						hrp.AssemblyLinearVelocity.Z
					)
					state.canAirDash    = true  -- refresh so player can chain again
					state.canDoubleJump = true
					spawnEffect(hrp.Position, Color3.fromRGB(255, 100, 0), 4, 0.3)
					updateStatus("BOUNCE!", Color3.fromRGB(255, 100, 0))
					task.delay(0.4, function() updateStatus("", nil) end)
				end
			end)
			-- Safety: disconnect after 2s if never hit
			task.delay(2, function()
				if monitorConn then monitorConn:Disconnect() end
			end)
		end)
	else
		local look = hrp.CFrame.LookVector
		hrp.AssemblyLinearVelocity = Vector3.new(
			look.X * CONFIG.AirDashForce,
			hrp.AssemblyLinearVelocity.Y * 0.4,
			look.Z * CONFIG.AirDashForce
		)
		spawnEffect(hrp.Position, Color3.fromRGB(0, 255, 255), 5, 0.3)
		updateStatus("AIR DASH!", Color3.fromRGB(0, 255, 255))
	end

	task.delay(0.5, function() updateStatus("", nil) end)
	task.delay(CONFIG.AirDashCooldown, function() state.airDashOnCooldown = false end)
end

------------------------------------------------------------
-- TRICKS
------------------------------------------------------------
local TRICKS = {"SPIN DASH!", "FLIP KICK!", "SONIC BOOM!", "TWIRL!", "360 SPIN!"}

local function performTrick()
	if isGrounded() then return end
	if state.trickCount >= CONFIG.MaxTricksPerJump then return end
	if (tick() - state.lastTrickTime) < CONFIG.TrickCooldown then return end

	state.trickCount    = state.trickCount + 1
	state.lastTrickTime = tick()
	state.boostMeter    = math.min(state.boostMeter + CONFIG.TrickBoostFill, 1)
	updateBoostMeter()

	showTrick(TRICKS[math.random(1, #TRICKS)])
	spawnEffect(hrp.Position, Color3.fromRGB(255, 220, 0), 3, 0.35)
	hrp.AssemblyLinearVelocity = Vector3.new(
		hrp.AssemblyLinearVelocity.X,
		hrp.AssemblyLinearVelocity.Y + 4,
		hrp.AssemblyLinearVelocity.Z
	)
end

------------------------------------------------------------
-- JUMP
------------------------------------------------------------
local function performJump()
	if state.isStunned or state.isSliding then return end

	if state.isWallRunning then
		wallJump()
		return
	end

	local canJump = isGrounded() or state.coyoteTimeLeft > 0

	if canJump then
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		hrp.AssemblyLinearVelocity = Vector3.new(
			hrp.AssemblyLinearVelocity.X,
			CONFIG.JumpForce,
			hrp.AssemblyLinearVelocity.Z
		)
		state.coyoteTimeLeft  = 0
		state.canDoubleJump   = CONFIG.DoubleJumpEnabled
		state.hasDoubleJumped = false
		state.canAirDash      = true
		state.isJumpHeld      = true
		state.jumpHeldTime    = 0
		state.trickCount      = 0
		updateStatus("JUMP", Color3.fromRGB(0, 255, 255))

	elseif state.canDoubleJump and not state.hasDoubleJumped then
		hrp.AssemblyLinearVelocity = Vector3.new(
			hrp.AssemblyLinearVelocity.X,
			CONFIG.DoubleJumpForce,
			hrp.AssemblyLinearVelocity.Z
		)
		state.canDoubleJump   = false
		state.hasDoubleJumped = true
		spawnEffect(hrp.Position, Color3.fromRGB(100, 200, 255), 4, 0.35)
		updateStatus("DOUBLE JUMP!", Color3.fromRGB(255, 255, 0))

	else
		state.jumpBufferLeft = CONFIG.JumpBuffer
	end
end

------------------------------------------------------------
-- SLIDE
------------------------------------------------------------
local function stopSlide()
	if not state.isSliding then return end
	state.isSliding    = false
	humanoid.HipHeight = originalHipHeight
	updateStatus("", nil)
end

local function startSlide()
	if state.isStunned or state.isSliding or not isGrounded() then return end
	state.isSliding    = true
	state.currentSpeed = math.min(state.currentSpeed * CONFIG.SlideSpeedBoost, CONFIG.TopSpeed * 1.3)
	humanoid.HipHeight = CONFIG.SlideHeight
	updateStatus("SLIDING", Color3.fromRGB(0, 200, 255))
	task.delay(CONFIG.SlideDuration, function() stopSlide() end)
end

------------------------------------------------------------
-- BOOST
------------------------------------------------------------
local boostTrail, boostAtt0, boostAtt1

local function startBoost()
	if state.isStunned or state.isBoosting then return end

	if state.boostMeter >= 1 then
		state.boostMeter = 0
		updateBoostMeter()
	elseif state.boostOnCooldown then
		return
	end

	state.isBoosting     = true
	state.boostOnCooldown= true
	state.targetSpeed    = CONFIG.BoostTopSpeed

	local look = hrp.CFrame.LookVector
	hrp.AssemblyLinearVelocity = Vector3.new(
		look.X * (state.currentSpeed + CONFIG.BoostSurge),
		hrp.AssemblyLinearVelocity.Y,
		look.Z * (state.currentSpeed + CONFIG.BoostSurge)
	)

	boostAtt0 = Instance.new("Attachment", hrp)
	boostAtt1 = Instance.new("Attachment", hrp)
	boostAtt1.Position = Vector3.new(0, 0, 2)
	boostTrail = Instance.new("Trail")
	boostTrail.Attachment0 = boostAtt0
	boostTrail.Attachment1 = boostAtt1
	boostTrail.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 220, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 80,  0))
	})
	boostTrail.Lifetime = 0.4
	boostTrail.Parent   = hrp
	updateStatus("BOOST!", Color3.fromRGB(255, 150, 0))

	task.delay(CONFIG.BoostDuration, function()
		state.isBoosting  = false
		state.targetSpeed = CONFIG.TopSpeed
		if boostTrail and boostTrail.Parent then boostTrail:Destroy() end
		if boostAtt0  and boostAtt0.Parent  then boostAtt0:Destroy()  end
		if boostAtt1  and boostAtt1.Parent  then boostAtt1:Destroy()  end
		updateStatus("", nil)
	end)
	task.delay(CONFIG.BoostCooldown, function() state.boostOnCooldown = false end)
end

------------------------------------------------------------
-- GRIND
------------------------------------------------------------
local function startGrinding(rail)
	if state.isStunned or state.isGrinding then return end
	state.isGrinding   = true
	state.currentSpeed = CONFIG.GrindSpeed
	updateStatus("GRINDING", Color3.fromRGB(255, 0, 255))

	local sparks = Instance.new("ParticleEmitter", hrp)
	sparks.Texture  = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color    = ColorSequence.new(Color3.fromRGB(255, 200, 0))
	sparks.Rate     = 50
	sparks.Lifetime = NumberRange.new(0.4)
	sparks.Speed    = NumberRange.new(5)

	local conn
	conn = RunService.Heartbeat:Connect(function()
		if not state.isGrinding then conn:Disconnect(); sparks:Destroy(); return end
		local p = RaycastParams.new()
		p.FilterDescendantsInstances = {character}
		p.FilterType = Enum.RaycastFilterType.Exclude
		local r = workspace:Raycast(hrp.Position, Vector3.new(0, -5, 0), p)
		if not r or r.Instance.Name ~= "GrindRail" then
			state.isGrinding = false
			updateStatus("", nil)
		end
	end)
end

------------------------------------------------------------
-- STUN
------------------------------------------------------------
local function applyStun()
	if state.isStunned then return end
	state.isStunned    = true
	stopWallRun()
	local prevSpeed    = state.currentSpeed
	state.currentSpeed = state.currentSpeed * CONFIG.StunSpeedMult

	local head = character:FindFirstChild("Head") or hrp
	local att  = Instance.new("Attachment", head)
	local stars= Instance.new("ParticleEmitter", att)
	stars.Texture     = "rbxasset://textures/particles/sparkles_main.dds"
	stars.Color       = ColorSequence.new(Color3.fromRGB(255, 255, 0))
	stars.Rate        = 20
	stars.Lifetime    = NumberRange.new(1)
	stars.Speed       = NumberRange.new(3)
	stars.SpreadAngle = Vector2.new(180, 180)
	updateStatus("STUNNED!", Color3.fromRGB(255, 0, 0))

	task.delay(CONFIG.StunDuration, function()
		state.isStunned    = false
		state.currentSpeed = prevSpeed
		stars:Destroy()
		att:Destroy()
		updateStatus("", nil)
	end)
end

------------------------------------------------------------
-- CORE LOOP
------------------------------------------------------------
RunService.Heartbeat:Connect(function(dt)
	if not character or not humanoid or humanoid.Health <= 0 then return end

	local grounded = isGrounded()
	local hvel     = getHVel()
	speedLabel.Text = string.format("SPD: %d", math.floor(hvel.Magnitude))

	-- Coyote time
	if state.wasGrounded and not grounded then
		state.coyoteTimeLeft = CONFIG.CoyoteTime
	end
	state.coyoteTimeLeft = math.max(state.coyoteTimeLeft - dt, 0)
	state.wasGrounded    = grounded

	-- Jump buffer
	if state.jumpBufferLeft > 0 then
		state.jumpBufferLeft = state.jumpBufferLeft - dt
		if grounded and state.jumpBufferLeft > 0 then
			state.jumpBufferLeft = 0
			performJump()
		end
	end

	-- Reset trick count on landing
	if grounded then state.trickCount = 0 end

	-- Spin dash charging
	if state.isChargingSpinDash then
		if not isGrounded() then
			-- Fell off edge while charging — cancel
			state.isChargingSpinDash = false
			state.spinDashCharge     = 0
			updateSpinDashUI(0)
			updateStatus("", nil)
		else
			state.spinDashCharge = math.min(
				state.spinDashCharge + dt / CONFIG.SpinDashChargeTime, 1)
			updateSpinDashUI(state.spinDashCharge)
			-- Rumble effect: small position bounce
			if math.floor(state.spinDashCharge * 8) % 2 == 0 then
				humanoid.HipHeight = originalHipHeight - 0.15
			else
				humanoid.HipHeight = originalHipHeight
			end
		end
		humanoid.WalkSpeed = 0
		return
	end

	-- Ledge grab detection
	if not state.isLedgeGrabbing and detectLedge() then
		triggerLedgeGrab()
	end
	if state.isLedgeGrabbing then
		humanoid.WalkSpeed = 0
		hrp.AssemblyLinearVelocity = Vector3.zero
		return
	end

	-- Grind override
	if state.isGrinding then
		local look = hrp.CFrame.LookVector
		hrp.AssemblyLinearVelocity = Vector3.new(
			look.X * CONFIG.GrindSpeed, hrp.AssemblyLinearVelocity.Y, look.Z * CONFIG.GrindSpeed)
		humanoid.WalkSpeed = 0
		return
	end

	-- Wall run detection
	if not grounded and not state.isWallRunning and hvel.Magnitude > 15 then
		local rVec     = hrp.CFrame.RightVector
		local leftHit  = castWall(-rVec)
		local rightHit = castWall(rVec)
		if leftHit and leftHit.Normal.Y < 0.3 then
			startWallRun(leftHit.Normal, -1)
		elseif rightHit and rightHit.Normal.Y < 0.3 then
			startWallRun(rightHit.Normal, 1)
		end
	end

	-- Wall run physics
	if state.isWallRunning then
		state.wallRunTimeLeft -= dt
		if grounded or state.wallRunTimeLeft <= 0 then
			stopWallRun()
		else
			local side      = state.wallRunSide == -1 and -hrp.CFrame.RightVector or hrp.CFrame.RightVector
			local stillOnWall = castWall(side)
			if not stillOnWall then
				stopWallRun()
			else
				local fwd    = hrp.CFrame.LookVector
				local runDir = Vector3.new(fwd.X, 0, fwd.Z).Unit
				local gComp  = workspace.Gravity * (1 - CONFIG.WallRunGravity) * hrp.AssemblyMass * dt
				hrp.AssemblyLinearVelocity = Vector3.new(
					runDir.X * CONFIG.WallRunSpeed,
					hrp.AssemblyLinearVelocity.Y + gComp,
					runDir.Z * CONFIG.WallRunSpeed
				)
				humanoid.WalkSpeed = 0
				return
			end
		end
	end

	-- Input
	local mv = Vector2.new(0, 0)
	if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up)    then mv += Vector2.new(0,  1) end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down)  then mv += Vector2.new(0, -1) end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left)  then mv += Vector2.new(-1, 0) end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then mv += Vector2.new( 1, 0) end

	local hasInput = mv.Magnitude > 0
	if hasInput then mv = mv.Unit end

	-- Slope physics
	if grounded then
		local normal = getFloorNormal()
		if normal and normal.Y < (1 - CONFIG.SlopeThreshold) then
			local look   = hrp.CFrame.LookVector
			local goDown = normal:Dot(Vector3.new(0,1,0)) * look:Dot(Vector3.new(0,-1,0))
			if goDown > 0 then
				state.currentSpeed = math.min(state.currentSpeed + CONFIG.SlopeAccelBonus * dt, CONFIG.TopSpeed * 1.4)
			else
				state.currentSpeed = math.max(state.currentSpeed - CONFIG.SlopeDecelPenalty * dt, 0)
			end
		end
	end

	-- Acceleration / deceleration
	if state.isStunned then
		state.currentSpeed = math.max(state.currentSpeed - CONFIG.Deceleration * 2 * dt, 0)
	elseif hasInput then
		local accel = state.currentSpeed > state.targetSpeed and CONFIG.Deceleration or CONFIG.Acceleration
		state.currentSpeed = lerp(state.currentSpeed, state.targetSpeed, math.min(accel * dt, 1))
	else
		state.currentSpeed = math.max(state.currentSpeed - CONFIG.Deceleration * dt, 0)
	end

	-- Apply velocity
	if hasInput and not state.isStunned then
		local cam     = workspace.CurrentCamera.CFrame
		local forward = Vector3.new(cam.LookVector.X, 0, cam.LookVector.Z).Unit
		local right   = Vector3.new(cam.RightVector.X, 0, cam.RightVector.Z).Unit
		local moveDir = (forward * mv.Y + right * mv.X).Unit

		local targetLook = CFrame.lookAt(hrp.Position, hrp.Position + moveDir)
		local newRight   = lerp(hrp.CFrame.RightVector, targetLook.RightVector, math.min(CONFIG.TurnSpeed * dt, 1))
		hrp.CFrame = CFrame.fromMatrix(hrp.Position, newRight, hrp.CFrame.UpVector)

		hrp.AssemblyLinearVelocity = Vector3.new(
			moveDir.X * state.currentSpeed,
			hrp.AssemblyLinearVelocity.Y,
			moveDir.Z * state.currentSpeed
		)
	elseif state.currentSpeed < 0.5 then
		hrp.AssemblyLinearVelocity = Vector3.new(0, hrp.AssemblyLinearVelocity.Y, 0)
	else
		if hvel.Magnitude > 0.1 then
			local dir = hvel.Unit
			hrp.AssemblyLinearVelocity = Vector3.new(
				dir.X * state.currentSpeed, hrp.AssemblyLinearVelocity.Y, dir.Z * state.currentSpeed)
		end
	end

	-- Variable jump gravity
	if not grounded then
		state.isJumpHeld = UserInputService:IsKeyDown(Enum.KeyCode.Space)
		if hrp.AssemblyLinearVelocity.Y > 0 and state.isJumpHeld and state.jumpHeldTime < CONFIG.MaxJumpHoldTime then
			state.jumpHeldTime += dt
			local g = workspace.Gravity * (1 - CONFIG.HoldJumpGravity) * hrp.AssemblyMass * dt
			hrp.AssemblyLinearVelocity = Vector3.new(
				hrp.AssemblyLinearVelocity.X, hrp.AssemblyLinearVelocity.Y + g, hrp.AssemblyLinearVelocity.Z)
		elseif hrp.AssemblyLinearVelocity.Y < 0 then
			local g = workspace.Gravity * (CONFIG.FallGravity - 1) * hrp.AssemblyMass * dt
			hrp.AssemblyLinearVelocity = Vector3.new(
				hrp.AssemblyLinearVelocity.X, hrp.AssemblyLinearVelocity.Y - g, hrp.AssemblyLinearVelocity.Z)
		end
	else
		state.jumpHeldTime = 0
	end

	if not state.isSliding and humanoid.HipHeight ~= originalHipHeight then
		humanoid.HipHeight = originalHipHeight
	end

	humanoid.WalkSpeed = 0
end)

------------------------------------------------------------
-- INPUT
------------------------------------------------------------
UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	local k = input.KeyCode
	if k == Enum.KeyCode.Space then
		performJump()
	elseif k == Enum.KeyCode.LeftControl or k == Enum.KeyCode.C then
		-- Standing still = spin dash charge; moving = slide
		if isGrounded() and state.currentSpeed <= 5 then
			startSpinDashCharge()
		else
			startSlide()
		end
	elseif k == Enum.KeyCode.LeftShift then
		startBoost()
	elseif k == Enum.KeyCode.E then
		performHomingOrAirDash()
	elseif k == Enum.KeyCode.Q then
		performTrick()
	end
end)

UserInputService.InputEnded:Connect(function(input)
	local k = input.KeyCode
	if k == Enum.KeyCode.LeftControl or k == Enum.KeyCode.C then
		if state.isChargingSpinDash then
			releaseSpinDash()
		else
			stopSlide()
		end
	end
	if k == Enum.KeyCode.Space then state.isJumpHeld = false end
end)

------------------------------------------------------------
-- COLLISIONS
------------------------------------------------------------
hrp.Touched:Connect(function(hit)
	if hit.Name == "GrindRail"                              then startGrinding(hit) end
	if hit.Name == "Obstacle" or hit.Name == "MovingHazard" then applyStun()        end
	handleSpringPad(hit)
end)

local stunEvent = ReplicatedStorage:WaitForChild("StunPlayer", 5)
if stunEvent then stunEvent.OnClientEvent:Connect(applyStun) end

humanoid.StateChanged:Connect(function(_, newState)
	if newState == Enum.HumanoidStateType.Landed then
		state.canDoubleJump   = false
		state.canAirDash      = false
		state.hasDoubleJumped = false
		state.coyoteTimeLeft  = 0
		if not state.isBoosting then updateStatus("", nil) end
	end
end)

------------------------------------------------------------
-- INIT
------------------------------------------------------------
humanoid.WalkSpeed = 0
humanoid.JumpPower = 0

print("Sonic Dash v4.0 - MOVEMENT COMPLETE")
print("  SPACE         = Jump / Double Jump / Wall Jump")
print("  CTRL/C (move) = Slide")
print("  CTRL/C (still)= Spin Dash charge → release to burst")
print("  SHIFT         = Boost (free when meter full)")
print("  E             = Air Dash / Homing Attack (+ bounce chain)")
print("  Q             = Aerial Trick (fills boost meter)")
print("  [auto]        = Ledge Grab on building edges")
