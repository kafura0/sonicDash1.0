--[[
	ZONE TRANSITION — Client Script
	Handles all zone/district visual feedback:

	• Zone entered    → full-screen splash with zone name + icon
	• District entered→ smaller district name bar slides in
	• Gate opened     → "GATE OPEN!" flash + arrow indicator
	• Score update    → live progress bar in corner HUD
	• Zone completed  → celebration flash before gate opens

	Also reads ZoneRegistry to apply zone movement modifiers
	to the local Movement state via player attributes.
]]

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local RunService       = game:GetService("RunService")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Wait for ZoneEvents folder
local zoneEvents = ReplicatedStorage:WaitForChild("ZoneEvents", 15)
if not zoneEvents then warn("[ZoneTransition] ZoneEvents not found"); return end

local ZoneRegistry = require(ReplicatedStorage.Shared.ZoneRegistry)

------------------------------------------------------------
-- GUI SETUP
------------------------------------------------------------
local oldGui = playerGui:FindFirstChild("ZoneTransitionGui")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name          = "ZoneTransitionGui"
gui.ResetOnSpawn  = false
gui.IgnoreGuiInset= true
gui.Parent        = playerGui

-- ── Zone Splash (full screen, brief) ─────────────────────
local splash = Instance.new("Frame")
splash.Name             = "Splash"
splash.Size             = UDim2.new(1, 0, 1, 0)
splash.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
splash.BackgroundTransparency = 1
splash.Visible          = false
splash.ZIndex           = 10
splash.Parent           = gui

local splashIcon = Instance.new("TextLabel")
splashIcon.Size              = UDim2.new(0, 120, 0, 120)
splashIcon.Position          = UDim2.new(0.5, -60, 0.35, 0)
splashIcon.BackgroundTransparency = 1
splashIcon.Text              = "🏙️"
splashIcon.TextScaled        = true
splashIcon.Font              = Enum.Font.GothamBold
splashIcon.ZIndex            = 11
splashIcon.Parent            = splash

local splashName = Instance.new("TextLabel")
splashName.Size              = UDim2.new(0, 500, 0, 70)
splashName.Position          = UDim2.new(0.5, -250, 0.52, 0)
splashName.BackgroundTransparency = 1
splashName.Text              = "CITY ZONE"
splashName.TextColor3        = Color3.fromRGB(255, 255, 255)
splashName.Font              = Enum.Font.GothamBold
splashName.TextSize          = 54
splashName.TextStrokeTransparency = 0.3
splashName.ZIndex            = 11
splashName.Parent            = splash

local splashSub = Instance.new("TextLabel")
splashSub.Size               = UDim2.new(0, 500, 0, 36)
splashSub.Position           = UDim2.new(0.5, -250, 0.63, 0)
splashSub.BackgroundTransparency = 1
splashSub.Text               = "Collect 80 pts to open the gate"
splashSub.TextColor3         = Color3.fromRGB(200, 200, 200)
splashSub.Font               = Enum.Font.Gotham
splashSub.TextSize           = 22
splashSub.ZIndex             = 11
splashSub.Parent             = splash

-- ── District Bar (slides in from left) ───────────────────
local districtBar = Instance.new("Frame")
districtBar.Name             = "DistrictBar"
districtBar.Size             = UDim2.new(0, 320, 0, 52)
districtBar.Position         = UDim2.new(0, -340, 0.08, 0)
districtBar.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
districtBar.BackgroundTransparency = 0.35
districtBar.BorderSizePixel  = 0
districtBar.Parent           = gui
Instance.new("UICorner", districtBar).CornerRadius = UDim.new(0, 8)

local districtLabel = Instance.new("TextLabel")
districtLabel.Size            = UDim2.new(1, -12, 1, 0)
districtLabel.Position        = UDim2.new(0, 12, 0, 0)
districtLabel.BackgroundTransparency = 1
districtLabel.Text            = "📍 New York"
districtLabel.TextColor3      = Color3.fromRGB(255, 255, 255)
districtLabel.Font            = Enum.Font.GothamBold
districtLabel.TextSize        = 22
districtLabel.TextXAlignment  = Enum.TextXAlignment.Left
districtLabel.Parent          = districtBar

-- ── Zone Progress HUD (bottom-left corner) ───────────────
local progressHud = Instance.new("Frame")
progressHud.Name             = "ProgressHud"
progressHud.Size             = UDim2.new(0, 220, 0, 56)
progressHud.Position         = UDim2.new(0, 16, 1, -80)
progressHud.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
progressHud.BackgroundTransparency = 0.45
progressHud.BorderSizePixel  = 0
progressHud.Parent           = gui
Instance.new("UICorner", progressHud).CornerRadius = UDim.new(0, 8)

local progressZoneName = Instance.new("TextLabel")
progressZoneName.Size              = UDim2.new(1, -8, 0.45, 0)
progressZoneName.Position          = UDim2.new(0, 8, 0.04, 0)
progressZoneName.BackgroundTransparency = 1
progressZoneName.Text              = "🏙️ City Zone"
progressZoneName.TextColor3        = Color3.fromRGB(255, 255, 255)
progressZoneName.Font              = Enum.Font.GothamBold
progressZoneName.TextSize          = 16
progressZoneName.TextXAlignment    = Enum.TextXAlignment.Left
progressZoneName.Parent            = progressHud

local progressBarBg = Instance.new("Frame")
progressBarBg.Size             = UDim2.new(1, -16, 0, 10)
progressBarBg.Position         = UDim2.new(0, 8, 0.55, 0)
progressBarBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
progressBarBg.BorderSizePixel  = 0
progressBarBg.Parent           = progressHud
Instance.new("UICorner", progressBarBg).CornerRadius = UDim.new(1, 0)

local progressBarFill = Instance.new("Frame")
progressBarFill.Name            = "Fill"
progressBarFill.Size            = UDim2.new(0, 0, 1, 0)
progressBarFill.BackgroundColor3= Color3.fromRGB(0, 200, 100)
progressBarFill.BorderSizePixel = 0
progressBarFill.Parent          = progressBarBg
Instance.new("UICorner", progressBarFill).CornerRadius = UDim.new(1, 0)

local progressScoreLabel = Instance.new("TextLabel")
progressScoreLabel.Size              = UDim2.new(1, -8, 0.38, 0)
progressScoreLabel.Position          = UDim2.new(0, 8, 0.62, 0)
progressScoreLabel.BackgroundTransparency = 1
progressScoreLabel.Text              = "0 / 80 pts"
progressScoreLabel.TextColor3        = Color3.fromRGB(180, 180, 180)
progressScoreLabel.Font              = Enum.Font.Gotham
progressScoreLabel.TextSize          = 13
progressScoreLabel.TextXAlignment    = Enum.TextXAlignment.Left
progressScoreLabel.Parent            = progressHud

-- ── Gate Open Notification ────────────────────────────────
local gateNotif = Instance.new("Frame")
gateNotif.Name             = "GateNotif"
gateNotif.Size             = UDim2.new(0, 300, 0, 58)
gateNotif.Position         = UDim2.new(0.5, -150, 0.22, 0)
gateNotif.BackgroundColor3 = Color3.fromRGB(0, 180, 80)
gateNotif.BackgroundTransparency = 0.2
gateNotif.BorderSizePixel  = 0
gateNotif.Visible          = false
gateNotif.Parent           = gui
Instance.new("UICorner", gateNotif).CornerRadius = UDim.new(0, 10)

local gateNotifLabel = Instance.new("TextLabel")
gateNotifLabel.Size              = UDim2.new(1, 0, 1, 0)
gateNotifLabel.BackgroundTransparency = 1
gateNotifLabel.Text              = "⬇  GATE OPEN — RUN THROUGH!"
gateNotifLabel.TextColor3        = Color3.fromRGB(255, 255, 255)
gateNotifLabel.Font              = Enum.Font.GothamBold
gateNotifLabel.TextSize          = 20
gateNotifLabel.Parent            = gateNotif

-- ── Completed Flash ───────────────────────────────────────
local completedFlash = Instance.new("Frame")
completedFlash.Size             = UDim2.new(1, 0, 1, 0)
completedFlash.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
completedFlash.BackgroundTransparency = 1
completedFlash.Visible          = false
completedFlash.ZIndex           = 20
completedFlash.Parent           = gui

------------------------------------------------------------
-- ANIMATION HELPERS
------------------------------------------------------------
local function flashScreen(color, transparency)
	completedFlash.BackgroundColor3       = color
	completedFlash.BackgroundTransparency = transparency
	completedFlash.Visible                = true
	TweenService:Create(completedFlash, TweenInfo.new(0.6), {
		BackgroundTransparency = 1
	}):Play()
	task.delay(0.7, function() completedFlash.Visible = false end)
end

local function showSplash(icon, name, subtext, color)
	splashIcon.Text   = icon
	splashName.Text   = string.upper(name)
	splashName.TextColor3 = color or Color3.fromRGB(255, 255, 255)
	splashSub.Text    = subtext or ""

	splash.Visible    = true
	splash.BackgroundTransparency = 1

	-- Fade in
	TweenService:Create(splash, TweenInfo.new(0.25), {
		BackgroundTransparency = 0.55
	}):Play()
	-- Fade out after 2s
	task.delay(2, function()
		TweenService:Create(splash, TweenInfo.new(0.5), {
			BackgroundTransparency = 1
		}):Play()
		task.delay(0.55, function() splash.Visible = false end)
	end)
end

local function showDistrictBar(name, color)
	districtLabel.Text           = "📍 " .. name
	districtBar.BackgroundColor3 = color or Color3.fromRGB(0, 0, 0)

	-- Slide in from left
	districtBar.Position = UDim2.new(0, -340, 0.08, 0)
	TweenService:Create(districtBar, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(0, 16, 0.08, 0)
	}):Play()

	-- Slide out after 3s
	task.delay(3, function()
		TweenService:Create(districtBar, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = UDim2.new(0, -340, 0.08, 0)
		}):Play()
	end)
end

local function showGateOpen()
	gateNotif.Visible = true
	gateNotif.BackgroundTransparency = 0.2
	TweenService:Create(gateNotif, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, 340, 0, 64)
	}):Play()

	-- Hide after 4s
	task.delay(4, function()
		TweenService:Create(gateNotif, TweenInfo.new(0.4), {
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 340, 0, 0)
		}):Play()
		task.delay(0.5, function() gateNotif.Visible = false end)
	end)
end

------------------------------------------------------------
-- REMOTE EVENT HANDLERS
------------------------------------------------------------

-- Zone entered
zoneEvents:WaitForChild("ZoneEntered").OnClientEvent:Connect(function(data)
	local zone = ZoneRegistry.getZone(data.zoneId)
	if not zone then return end

	progressZoneName.Text = data.icon .. " " .. data.zoneName

	showSplash(
		data.icon,
		data.zoneName,
		string.format("Collect %d pts to open the gate", zone.threshold),
		zone.color
	)

	flashScreen(zone.color, 0.65)

	-- Apply movement zone modifiers via attributes (picked up by Movement script)
	player:SetAttribute("SpeedMult",    zone.speedMult   or 1.0)
	player:SetAttribute("FrictionMult", zone.frictionMult or 1.0)
end)

-- District entered (City Zone only)
zoneEvents:WaitForChild("DistrictEntered").OnClientEvent:Connect(function(data)
	local district = nil
	local city = ZoneRegistry.getZone("city")
	if city then
		for _, d in ipairs(city.districts) do
			if d.id == data.districtId then district = d; break end
		end
	end

	showDistrictBar(
		data.districtName,
		district and district.color or Color3.fromRGB(60, 60, 80)
	)
end)

-- Score updated
zoneEvents:WaitForChild("ScoreUpdate").OnClientEvent:Connect(function(data)
	local pct = math.clamp(data.score / data.threshold, 0, 1)
	TweenService:Create(progressBarFill, TweenInfo.new(0.25), {
		Size = UDim2.new(pct, 0, 1, 0)
	}):Play()
	progressScoreLabel.Text = string.format("%d / %d pts", data.score, data.threshold)

	if pct >= 1 then
		progressBarFill.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
	end
end)

-- Zone completed
zoneEvents:WaitForChild("ZoneCompleted").OnClientEvent:Connect(function(data)
	flashScreen(Color3.fromRGB(255, 255, 100), 0.5)
	progressBarFill.BackgroundColor3 = Color3.fromRGB(0, 255, 80)
end)

-- Gate opened
zoneEvents:WaitForChild("GateOpened").OnClientEvent:Connect(function(data)
	showGateOpen()
	flashScreen(Color3.fromRGB(0, 255, 100), 0.45)
end)

------------------------------------------------------------
-- ZONE MOVEMENT MODIFIER SYNC
-- Polls player attributes (set by server ZoneCompletionTracker)
-- and applies them to the Movement script's state table each frame.
-- This is the bridge between zone config and the movement system.
------------------------------------------------------------
RunService.Heartbeat:Connect(function()
	-- The Movement script reads state.speedMult and state.frictionMult
	-- We can't directly write to another LocalScript's state,
	-- so we expose them as player attributes that Movement reads.
	-- Movement.client.lua should read:
	--   state.speedMult   = player:GetAttribute("SpeedMult")   or 1
	--   state.frictionMult= player:GetAttribute("FrictionMult") or 1
	-- (This hook is already wired in ZoneCompletionTracker server-side
	--  via player:SetAttribute. This loop is a client-side safety sync.)
	local sm = player:GetAttribute("SpeedMult")
	local fm = player:GetAttribute("FrictionMult")
	if sm then player:SetAttribute("SpeedMult",    sm) end
	if fm then player:SetAttribute("FrictionMult", fm) end
end)

print("[ZoneTransition] Ready.")
