--[[
	LIVE LEADERBOARD — Server Script
	Broadcasts the top runners globally every 5 seconds.

	Solo mode: players compete by score against everyone playing right now.
	Data includes: player name, current zone, current score, coins collected.

	Also saves all-time top scores to DataStore so the board
	shows real historical competition even on empty servers.
]]

local Players          = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage= game:GetService("ReplicatedStorage")

local BROADCAST_INTERVAL = 5    -- seconds between updates
local TOP_N              = 10   -- entries to broadcast
local MAX_ENTRIES        = 50   -- entries stored in DataStore

------------------------------------------------------------
-- WAIT FOR DEPENDENCIES
------------------------------------------------------------
local function waitForGlobal(name, timeout)
	local t = 0
	while not _G[name] and t < timeout do
		task.wait(0.1); t += 0.1
	end
	return _G[name]
end

local ZoneTracker = waitForGlobal("ZoneTracker", 15)
local Remotes     = waitForGlobal("ZoneRemotes",  15)

if not ZoneTracker or not Remotes then
	warn("[LiveLeaderboard] Missing dependencies. Exiting.")
	return
end

------------------------------------------------------------
-- DATASTORE
------------------------------------------------------------
local allTimeStore = nil
local ok, err = pcall(function()
	allTimeStore = DataStoreService:GetDataStore("SonicDash_AllTimeScores_v1")
end)
if not ok then
	warn("[LiveLeaderboard] DataStore unavailable (studio?): " .. tostring(err))
end

local allTimeScores = {}   -- { {name, score, zone, ts} }

-- Load existing all-time scores
local function loadAllTimeScores()
	if not allTimeStore then return end
	local success, data = pcall(function()
		return allTimeStore:GetAsync("top_scores")
	end)
	if success and data then
		allTimeScores = data
	end
end

-- Save all-time scores
local function saveAllTimeScores()
	if not allTimeStore then return end
	pcall(function()
		allTimeStore:SetAsync("top_scores", allTimeScores)
	end)
end

-- Insert a score into all-time table, keep sorted, max MAX_ENTRIES
local function insertAllTime(name, score, zoneId)
	-- Remove existing entry for this player
	for i = #allTimeScores, 1, -1 do
		if allTimeScores[i].name == name then
			table.remove(allTimeScores, i)
		end
	end
	table.insert(allTimeScores, {
		name  = name,
		score = score,
		zone  = zoneId,
		ts    = os.time(),
	})
	table.sort(allTimeScores, function(a, b) return a.score > b.score end)
	while #allTimeScores > MAX_ENTRIES do
		table.remove(allTimeScores)
	end
end

------------------------------------------------------------
-- LIVE SCORE COLLECTION
------------------------------------------------------------
local function collectLiveScores()
	local live = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local ls    = player:FindFirstChild("leaderstats")
		local coins = ls and ls:FindFirstChild("Coins")
		table.insert(live, {
			name   = player.Name,
			score  = ZoneTracker.getScore(player),
			zone   = ZoneTracker.getZoneId(player),
			coins  = coins and coins.Value or 0,
			userId = player.UserId,
			live   = true,
		})
	end
	table.sort(live, function(a, b) return a.score > b.score end)
	return live
end

-- Merge live + all-time, deduplicate by name, take top N
local function buildBroadcastList()
	local live     = collectLiveScores()
	local liveNames= {}
	for _, e in ipairs(live) do liveNames[e.name] = true end

	local combined = {}
	for _, e in ipairs(live) do
		table.insert(combined, e)
	end
	-- Fill remaining slots from all-time (skip names already live)
	for _, e in ipairs(allTimeScores) do
		if #combined >= TOP_N then break end
		if not liveNames[e.name] then
			table.insert(combined, {
				name  = e.name,
				score = e.score,
				zone  = e.zone,
				coins = 0,
				live  = false,
			})
		end
	end

	-- Sort combined
	table.sort(combined, function(a, b) return a.score > b.score end)
	return combined
end

------------------------------------------------------------
-- BROADCAST LOOP
------------------------------------------------------------
local saveCounter = 0

task.spawn(function()
	loadAllTimeScores()
	while true do
		task.wait(BROADCAST_INTERVAL)

		-- Update all-time with current live scores
		for _, player in ipairs(Players:GetPlayers()) do
			local score = ZoneTracker.getScore(player)
			local zone  = ZoneTracker.getZoneId(player)
			if score > 0 then
				insertAllTime(player.Name, score, zone)
			end
		end

		-- Persist every 60 seconds (12 × 5s intervals)
		saveCounter += 1
		if saveCounter >= 12 then
			saveCounter = 0
			task.spawn(saveAllTimeScores)
		end

		-- Broadcast to all clients
		local board = buildBroadcastList()
		Remotes.LeaderboardUpdate:FireAllClients(board)
	end
end)

-- Save on server close
game:BindToClose(function()
	saveAllTimeScores()
end)

print("[LiveLeaderboard] Running — broadcasting every " .. BROADCAST_INTERVAL .. "s")
