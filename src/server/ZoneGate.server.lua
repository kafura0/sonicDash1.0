--[[
	ZONE GATE — Server Script
	Creates physical barriers at each zone boundary.

	Each gate has:
	  - A transparent coloured wall (blocks passage when locked)
	  - A see-through panel so players can see the next zone
	  - A BillboardGui progress arc above it
	  - A natural-looking barrier frame (pillars, arch)
	  - Opens with a light-burst animation when zone is completed

	Waits for ZoneCompletionTracker (_G.ZoneTracker) and
	ZoneEvents (_G.ZoneRemotes) to be ready before operating.
]]

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")
local ReplicatedStorage= game:GetService("ReplicatedStorage")

-- Wait for dependencies
local function waitForGlobal(name, timeout)
	local t = 0
	while not _G[name] and t < timeout do
		task.wait(0.1)
		t += 0.1
	end
	return _G[name]
end

local ZoneTracker = waitForGlobal("ZoneTracker", 15)
local Remotes     = waitForGlobal("ZoneRemotes",  15)

if not ZoneTracker or not Remotes then
	warn("[ZoneGate] Could not find ZoneTracker or ZoneRemotes. Exiting.")
	return
end

local ZoneRegistry = require(ReplicatedStorage.Shared.ZoneRegistry)

------------------------------------------------------------
-- WORLD FOLDER
------------------------------------------------------------
local worldFolder = workspace:WaitForChild("World", 10)
if not worldFolder then
	worldFolder = Instance.new("Folder")
	worldFolder.Name   = "World"
	worldFolder.Parent = workspace
end

local gatesFolder = Instance.new("Folder")
gatesFolder.Name   = "ZoneGates"
gatesFolder.Parent = worldFolder

------------------------------------------------------------
-- GATE STATE (per-zone)
-- gateState[zoneId] = { model, wall, isOpen, perPlayerOpen }
------------------------------------------------------------
local gateState = {}

------------------------------------------------------------
-- GATE BUILDER
------------------------------------------------------------
local GATE_WIDTH   = 50   -- wider than road (road = 40)
local GATE_HEIGHT  = 30
local PILLAR_SIZE  = Vector3.new(4, GATE_HEIGHT + 6, 4)
local WALL_SIZE    = Vector3.new(GATE_WIDTH, GATE_HEIGHT, 1.5)

local function buildGate(zone)
	local nextZone = ZoneRegistry.getNextZone(zone.id)
	local gateZ    = zone.gateZ
	local color    = nextZone and nextZone.color or zone.color

	local gateModel = Instance.new("Model")
	gateModel.Name  = "Gate_" .. zone.id
	gateModel.Parent= gatesFolder

	-- Left pillar
	local pillarL = Instance.new("Part")
	pillarL.Name      = "PillarL"
	pillarL.Size      = PILLAR_SIZE
	pillarL.CFrame    = CFrame.new(-GATE_WIDTH/2 - 2, GATE_HEIGHT/2, gateZ)
	pillarL.Anchored  = true
	pillarL.Material  = Enum.Material.SmoothPlastic
	pillarL.Color     = Color3.fromRGB(40, 40, 50)
	pillarL.Parent    = gateModel

	-- Right pillar
	local pillarR  = pillarL:Clone()
	pillarR.Name   = "PillarR"
	pillarR.CFrame = CFrame.new( GATE_WIDTH/2 + 2, GATE_HEIGHT/2, gateZ)
	pillarR.Parent = gateModel

	-- Top arch beam
	local arch = Instance.new("Part")
	arch.Name     = "Arch"
	arch.Size     = Vector3.new(GATE_WIDTH + 8, 3, 3)
	arch.CFrame   = CFrame.new(0, GATE_HEIGHT + 1, gateZ)
	arch.Anchored = true
	arch.Material = Enum.Material.Neon
	arch.Color    = color
	arch.Parent   = gateModel

	-- Pillar top glows
	for _, pil in ipairs({pillarL, pillarR}) do
		local glow = Instance.new("Part")
		glow.Name        = "PillarGlow"
		glow.Size        = Vector3.new(5, 1, 5)
		glow.CFrame      = CFrame.new(pil.Position + Vector3.new(0, GATE_HEIGHT/2 + 1.5, 0))
		glow.Anchored    = true
		glow.CanCollide  = false
		glow.Material    = Enum.Material.Neon
		glow.Color       = color
		glow.Parent      = gateModel
	end

	-- Blocking wall (locked)
	local wall = Instance.new("Part")
	wall.Name        = "GateWall"
	wall.Size        = WALL_SIZE
	wall.CFrame      = CFrame.new(0, GATE_HEIGHT/2, gateZ)
	wall.Anchored    = true
	wall.CanCollide  = true
	wall.Material    = Enum.Material.Glass
	wall.Color       = color
	wall.Transparency= 0.35
	wall.CastShadow  = false
	wall.Parent      = gateModel

	-- Zone name sign (BillboardGui on arch)
	local billboard = Instance.new("BillboardGui")
	billboard.Size        = UDim2.new(0, 280, 0, 110)
	billboard.StudsOffset = Vector3.new(0, 6, 0)
	billboard.AlwaysOnTop = false
	billboard.Parent      = arch

	local bg = Instance.new("Frame")
	bg.Size                  = UDim2.new(1, 0, 1, 0)
	bg.BackgroundColor3      = Color3.fromRGB(0, 0, 0)
	bg.BackgroundTransparency= 0.35
	bg.BorderSizePixel       = 0
	bg.Parent                = billboard
	Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 10)

	-- Zone name
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size              = UDim2.new(1, 0, 0.45, 0)
	nameLabel.Position          = UDim2.new(0, 0, 0.04, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text              = (nextZone and nextZone.icon or "🚀") .. "  " .. (nextZone and nextZone.name or "LOOP")
	nameLabel.TextColor3        = Color3.fromRGB(255, 255, 255)
	nameLabel.Font              = Enum.Font.GothamBold
	nameLabel.TextScaled        = true
	nameLabel.TextStrokeTransparency = 0.4
	nameLabel.Parent            = bg

	-- Progress label
	local progressLabel = Instance.new("TextLabel")
	progressLabel.Name              = "ProgressLabel"
	progressLabel.Size              = UDim2.new(1, -16, 0.28, 0)
	progressLabel.Position          = UDim2.new(0, 8, 0.5, 0)
	progressLabel.BackgroundTransparency = 1
	progressLabel.Text              = "Complete zone to unlock"
	progressLabel.TextColor3        = Color3.fromRGB(200, 200, 200)
	progressLabel.Font              = Enum.Font.Gotham
	progressLabel.TextScaled        = true
	progressLabel.Parent            = bg

	-- Progress bar background
	local barBg = Instance.new("Frame")
	barBg.Name            = "BarBg"
	barBg.Size            = UDim2.new(0.9, 0, 0.14, 0)
	barBg.Position        = UDim2.new(0.05, 0, 0.82, 0)
	barBg.BackgroundColor3= Color3.fromRGB(30, 30, 30)
	barBg.BorderSizePixel = 0
	barBg.Parent          = bg
	Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

	local barFill = Instance.new("Frame")
	barFill.Name            = "BarFill"
	barFill.Size            = UDim2.new(0, 0, 1, 0)
	barFill.BackgroundColor3= color
	barFill.BorderSizePixel = 0
	barFill.Parent          = barBg
	Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

	gateState[zone.id] = {
		model          = gateModel,
		wall           = wall,
		arch           = arch,
		barFill        = barFill,
		progressLabel  = progressLabel,
		isOpen         = false,
		perPlayerOpen  = {},   -- [userId] = true when opened for that player
		color          = color,
	}

	return gateState[zone.id]
end

------------------------------------------------------------
-- OPEN GATE ANIMATION
------------------------------------------------------------
local function openGateForPlayer(player, zone)
	local gs = gateState[zone.id]
	if not gs then return end
	if gs.perPlayerOpen[player.UserId] then return end

	gs.perPlayerOpen[player.UserId] = true
	Remotes.GateOpened:FireClient(player, { zoneId = zone.id })

	-- If nobody has opened it yet, animate the wall sliding up
	if not gs.isOpen then
		gs.isOpen = true

		-- Flash burst
		local flash = Instance.new("Part")
		flash.Shape       = Enum.PartType.Ball
		flash.Size        = Vector3.new(8, 8, 8)
		flash.CFrame      = gs.wall.CFrame
		flash.Anchored    = true
		flash.CanCollide  = false
		flash.Material    = Enum.Material.Neon
		flash.Color       = gs.color
		flash.Transparency= 0.3
		flash.Parent      = workspace
		TweenService:Create(flash, TweenInfo.new(0.6), {
			Transparency = 1, Size = Vector3.new(60, 60, 60)
		}):Play()
		game:GetService("Debris"):AddItem(flash, 0.7)

		-- Slide wall up out of the way
		TweenService:Create(gs.wall, TweenInfo.new(1.2, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
			CFrame = gs.wall.CFrame + Vector3.new(0, GATE_HEIGHT + 10, 0),
			Transparency = 1
		}):Play()

		-- Arch changes colour to green (open)
		TweenService:Create(gs.arch, TweenInfo.new(0.5), {
			Color = Color3.fromRGB(0, 255, 100)
		}):Play()

		task.delay(1.3, function()
			gs.wall.CanCollide = false
		end)
	end
end

------------------------------------------------------------
-- PROGRESS BAR UPDATER
-- Polls ZoneTracker every second to update gate billboard
------------------------------------------------------------
task.spawn(function()
	while true do
		task.wait(1)
		for _, player in ipairs(Players:GetPlayers()) do
			local zoneId = ZoneTracker.getZoneId(player)
			local gs     = gateState[zoneId]
			if not gs then continue end

			local zone      = ZoneRegistry.getZone(zoneId)
			if not zone then continue end

			local score     = ZoneTracker.getScore(player)
			local pct       = math.clamp(score / zone.threshold, 0, 1)

			-- Update progress bar (server-side BillboardGui visible to all)
			TweenService:Create(gs.barFill, TweenInfo.new(0.4), {
				Size = UDim2.new(pct, 0, 1, 0)
			}):Play()

			gs.progressLabel.Text = string.format("%d / %d pts", score, zone.threshold)

			-- Check if completed → open gate
			if ZoneTracker.isCompleted(player) then
				openGateForPlayer(player, zone)
			end
		end
	end
end)

------------------------------------------------------------
-- BUILD ALL GATES
------------------------------------------------------------
task.wait(3)  -- Let World.server finish spawning the world first

for _, zone in ipairs(ZoneRegistry.ZONES) do
	if zone.nextZone or zone.id ~= "cyber" then
		buildGate(zone)
		print(string.format("[ZoneGate] Gate built for %s at Z=%.0f", zone.name, zone.gateZ))
	end
end

print("[ZoneGate] All gates built and monitoring.")
