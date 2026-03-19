--[[
	ZONE COMPLETION TRACKER — Server Script
	Tracks each player's progress (score) in their current zone.
	Awards points for: coins, distance travelled, speed, tricks, obstacles.
	Fires ZoneCompleted RemoteEvent when threshold is reached.
	Also fires ScoreUpdate every second so client HUD stays in sync.
]]

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local ReplicatedStorage= game:GetService("ReplicatedStorage")

local ZoneRegistry = require(ReplicatedStorage.Shared.ZoneRegistry)
local SCORING      = ZoneRegistry.SCORING

------------------------------------------------------------
-- REMOTE EVENTS (created here, shared across all zone scripts)
------------------------------------------------------------
local zoneEvents = Instance.new("Folder")
zoneEvents.Name  = "ZoneEvents"
zoneEvents.Parent= ReplicatedStorage

local function makeEvent(name)
	local e = Instance.new("RemoteEvent")
	e.Name   = name
	e.Parent = zoneEvents
	return e
end

local Remotes = {
	ZoneCompleted    = makeEvent("ZoneCompleted"),    -- server → client: zone threshold met
	GateOpened       = makeEvent("GateOpened"),       -- server → client: gate is now open
	ScoreUpdate      = makeEvent("ScoreUpdate"),      -- server → client: score tick
	ZoneEntered      = makeEvent("ZoneEntered"),      -- server → client: entered new zone/district
	LeaderboardUpdate= makeEvent("LeaderboardUpdate"),-- server → client: global leaderboard
	DistrictEntered  = makeEvent("DistrictEntered"),  -- server → client: entered new district
}

-- Expose remotes folder so other scripts can find it
_G.ZoneRemotes = Remotes

------------------------------------------------------------
-- PLAYER TRACKING DATA
------------------------------------------------------------
local trackerData = {}
-- trackerData[userId] = {
--   zoneId       : string
--   districtId   : string | nil
--   score        : number
--   completed    : bool      (gate already opened)
--   lastZ        : number    (last recorded Z for distance calc)
--   distBuffer   : number    (studs accumulated toward next interval award)
--   speedTimer   : number    (accumulates for speed bonus throttle)
--   lastScoreTime: number
-- }

local function initTracker(player)
	trackerData[player.UserId] = {
		zoneId        = "city",
		districtId    = "newyork",
		score         = 0,
		completed     = false,
		lastZ         = 0,
		distBuffer    = 0,
		speedTimer    = 0,
		lastScoreTime = tick(),
	}
end

local function getTracker(player)
	return trackerData[player.UserId]
end

------------------------------------------------------------
-- SCORE AWARDING
------------------------------------------------------------
local function addScore(player, points, reason)
	local t = getTracker(player)
	if not t or t.completed then return end

	t.score += points

	local zone = ZoneRegistry.getZone(t.zoneId)
	if not zone then return end

	-- Fire score update to client
	Remotes.ScoreUpdate:FireClient(player, {
		score     = t.score,
		threshold = zone.threshold,
		reason    = reason,
	})

	-- Check if threshold met
	if t.score >= zone.threshold and not t.completed then
		t.completed = true
		Remotes.ZoneCompleted:FireClient(player, {
			zoneId = t.zoneId,
			score  = t.score,
		})
		print(string.format("[ZoneTracker] %s completed %s (score: %d)", player.Name, t.zoneId, t.score))
	end
end

------------------------------------------------------------
-- COIN COLLECTION HOOK
-- Patches World.server coin touch handlers aren't re-accessible,
-- so we listen for the leaderstats Coins value change instead.
------------------------------------------------------------
local function hookCoinTracking(player)
	local ls = player:WaitForChild("leaderstats", 10)
	if not ls then return end
	local coins = ls:WaitForChild("Coins", 10)
	if not coins then return end

	local lastValue = coins.Value
	coins.Changed:Connect(function(newValue)
		local diff = newValue - lastValue
		lastValue = newValue
		if diff > 0 then
			addScore(player, diff * SCORING.coinValue, "coin")
		end
	end)
end

------------------------------------------------------------
-- TRICK SCORE HOOK (fired by client via RemoteEvent)
------------------------------------------------------------
local trickEvent = Instance.new("RemoteEvent")
trickEvent.Name  = "TrickScored"
trickEvent.Parent= zoneEvents

trickEvent.OnServerEvent:Connect(function(player)
	addScore(player, SCORING.trickPoints, "trick")
end)

------------------------------------------------------------
-- ZONE / DISTRICT DETECTION
------------------------------------------------------------
local function checkZoneAndDistrict(player, z)
	local t = getTracker(player)
	if not t then return end

	local zone = ZoneRegistry.getZoneAtZ(z)
	if not zone then return end

	-- Zone changed?
	if zone.id ~= t.zoneId then
		t.zoneId    = zone.id
		t.score     = 0
		t.completed = false
		t.lastZ     = z
		t.distBuffer= 0
		Remotes.ZoneEntered:FireClient(player, {
			zoneId   = zone.id,
			zoneName = zone.name,
			icon     = zone.icon,
		})

		-- Apply zone movement modifiers via attribute
		player:SetAttribute("SpeedMult",   zone.speedMult   or 1.0)
		player:SetAttribute("FrictionMult",zone.frictionMult or 1.0)
		print(string.format("[ZoneTracker] %s entered %s", player.Name, zone.name))
	end

	-- District changed? (City Zone only)
	if zone.id == "city" then
		local district = ZoneRegistry.getDistrictAtZ(z)
		if district and district.id ~= t.districtId then
			t.districtId = district.id
			Remotes.DistrictEntered:FireClient(player, {
				districtId  = district.id,
				districtName= district.name,
			})
		end
	end
end

------------------------------------------------------------
-- DISTANCE & SPEED TRACKING (per heartbeat)
------------------------------------------------------------
local UPDATE_INTERVAL = 1 / 20  -- 20hz is enough for server tracking
local accumulator     = 0

RunService.Heartbeat:Connect(function(dt)
	accumulator += dt
	if accumulator < UPDATE_INTERVAL then return end
	accumulator = 0

	for _, player in ipairs(Players:GetPlayers()) do
		local t = getTracker(player)
		if not t or t.completed then continue end

		local char = player.Character
		if not char then continue end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hrp then continue end

		local pos = hrp.Position
		local z   = pos.Z

		-- Zone/district detection
		checkZoneAndDistrict(player, z)

		-- Distance score
		local dz = math.abs(z - t.lastZ)
		t.lastZ   = z
		t.distBuffer += dz

		while t.distBuffer >= SCORING.distanceInterval do
			t.distBuffer -= SCORING.distanceInterval
			addScore(player, SCORING.distancePoints, "distance")
		end

		-- Speed bonus (throttled: 1 point per second at high speed)
		local hvel = Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z)
		if hvel.Magnitude >= SCORING.speedBonusThreshold then
			t.speedTimer += UPDATE_INTERVAL
			if t.speedTimer >= 1.0 then
				t.speedTimer = 0
				addScore(player, SCORING.speedBonusPoints, "speed")
			end
		else
			t.speedTimer = 0
		end
	end
end)

------------------------------------------------------------
-- OBSTACLE CLEARED HOOK
-- Obstacles tag themselves "ClearedObstacle" when the player passes them.
------------------------------------------------------------
local obstacleEvent = Instance.new("RemoteEvent")
obstacleEvent.Name  = "ObstacleCleared"
obstacleEvent.Parent= zoneEvents

obstacleEvent.OnServerEvent:Connect(function(player)
	addScore(player, SCORING.obstaclePoints, "obstacle")
end)

------------------------------------------------------------
-- PLAYER LIFECYCLE
------------------------------------------------------------
Players.PlayerAdded:Connect(function(player)
	initTracker(player)
	player.CharacterAdded:Connect(function()
		task.wait(1)
		initTracker(player)
		hookCoinTracking(player)
	end)
	hookCoinTracking(player)
end)

Players.PlayerRemoving:Connect(function(player)
	trackerData[player.UserId] = nil
end)

-- Init existing players
for _, p in ipairs(Players:GetPlayers()) do
	initTracker(p)
	task.spawn(hookCoinTracking, p)
end

------------------------------------------------------------
-- PUBLIC API (used by ZoneGate)
------------------------------------------------------------
local ZoneTracker = {}

function ZoneTracker.getScore(player)
	local t = getTracker(player)
	return t and t.score or 0
end

function ZoneTracker.isCompleted(player)
	local t = getTracker(player)
	return t and t.completed or false
end

function ZoneTracker.getZoneId(player)
	local t = getTracker(player)
	return t and t.zoneId or "city"
end

function ZoneTracker.resetZone(player)
	local t = getTracker(player)
	if t then
		t.score     = 0
		t.completed = false
		t.distBuffer= 0
	end
end

_G.ZoneTracker = ZoneTracker

print("[ZoneCompletionTracker] Ready — tracking " .. #ZoneRegistry.ZONES .. " zones")
