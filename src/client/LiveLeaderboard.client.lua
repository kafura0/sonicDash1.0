--[[
	LIVE LEADERBOARD — Client Script
	Displays the top runners panel on the right side of the screen.

	Shows up to 5 entries:
	  • Green dot  = playing right now (live)
	  • Grey dot   = all-time record holder
	  • Gold name  = current player (you)

	Panel slides in on first update and refreshes smoothly.
]]

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local ReplicatedStorage= game:GetService("ReplicatedStorage")

local player     = Players.LocalPlayer
local playerGui  = player:WaitForChild("PlayerGui")

local zoneEvents = ReplicatedStorage:WaitForChild("ZoneEvents", 15)
if not zoneEvents then return end

local ZoneRegistry = require(ReplicatedStorage.Shared.ZoneRegistry)

local DISPLAY_COUNT = 5

------------------------------------------------------------
-- GUI SETUP
------------------------------------------------------------
local oldGui = playerGui:FindFirstChild("LiveLeaderboardGui")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name         = "LiveLeaderboardGui"
gui.ResetOnSpawn = false
gui.Parent       = playerGui

-- Panel container — slides in from right
local panel = Instance.new("Frame")
panel.Name             = "Panel"
panel.Size             = UDim2.new(0, 220, 0, 200)
panel.Position         = UDim2.new(1, 10, 0.5, -100)   -- off-screen initially
panel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
panel.BackgroundTransparency = 0.42
panel.BorderSizePixel  = 0
panel.Parent           = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)

-- Header
local header = Instance.new("TextLabel")
header.Size             = UDim2.new(1, 0, 0, 28)
header.BackgroundColor3 = Color3.fromRGB(255, 180, 0)
header.BackgroundTransparency = 0.15
header.BorderSizePixel  = 0
header.Text             = "🌍  LIVE RUNNERS"
header.TextColor3       = Color3.fromRGB(255, 255, 255)
header.Font             = Enum.Font.GothamBold
header.TextSize         = 14
header.Parent           = panel
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)

-- Entry rows (pre-create)
local rows = {}
for i = 1, DISPLAY_COUNT do
	local row = Instance.new("Frame")
	row.Size             = UDim2.new(1, -12, 0, 28)
	row.Position         = UDim2.new(0, 6, 0, 28 + (i - 1) * 30 + 4)
	row.BackgroundTransparency = 1
	row.BorderSizePixel  = 0
	row.Parent           = panel

	-- Rank
	local rank = Instance.new("TextLabel")
	rank.Name              = "Rank"
	rank.Size              = UDim2.new(0, 22, 1, 0)
	rank.BackgroundTransparency = 1
	rank.Text              = "#" .. i
	rank.TextColor3        = Color3.fromRGB(160, 160, 160)
	rank.Font              = Enum.Font.GothamBold
	rank.TextSize          = 12
	rank.Parent            = row

	-- Live dot
	local dot = Instance.new("Frame")
	dot.Name             = "Dot"
	dot.Size             = UDim2.new(0, 8, 0, 8)
	dot.Position         = UDim2.new(0, 22, 0.5, -4)
	dot.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
	dot.BorderSizePixel  = 0
	dot.Parent           = row
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	-- Name
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name              = "Name"
	nameLabel.Size              = UDim2.new(0, 110, 1, 0)
	nameLabel.Position          = UDim2.new(0, 34, 0, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text              = "---"
	nameLabel.TextColor3        = Color3.fromRGB(220, 220, 220)
	nameLabel.Font              = Enum.Font.Gotham
	nameLabel.TextSize          = 13
	nameLabel.TextXAlignment    = Enum.TextXAlignment.Left
	nameLabel.TextTruncate      = Enum.TextTruncate.AtEnd
	nameLabel.Parent            = row

	-- Zone icon
	local zoneLabel = Instance.new("TextLabel")
	zoneLabel.Name              = "Zone"
	zoneLabel.Size              = UDim2.new(0, 22, 1, 0)
	zoneLabel.Position          = UDim2.new(0, 144, 0, 0)
	zoneLabel.BackgroundTransparency = 1
	zoneLabel.Text              = ""
	zoneLabel.TextSize          = 14
	zoneLabel.Parent            = row

	-- Score
	local scoreLabel = Instance.new("TextLabel")
	scoreLabel.Name              = "Score"
	scoreLabel.Size              = UDim2.new(0, 42, 1, 0)
	scoreLabel.Position          = UDim2.new(0, 162, 0, 0)
	scoreLabel.BackgroundTransparency = 1
	scoreLabel.Text              = "0"
	scoreLabel.TextColor3        = Color3.fromRGB(255, 200, 0)
	scoreLabel.Font              = Enum.Font.GothamBold
	scoreLabel.TextSize          = 13
	scoreLabel.TextXAlignment    = Enum.TextXAlignment.Right
	scoreLabel.Parent            = row

	rows[i] = {
		frame  = row,
		rank   = rank,
		dot    = dot,
		name   = nameLabel,
		zone   = zoneLabel,
		score  = scoreLabel,
	}
end

-- Resize panel to fit entries
panel.Size = UDim2.new(0, 220, 0, 28 + DISPLAY_COUNT * 30 + 10)

local panelVisible = false

local function slideIn()
	if panelVisible then return end
	panelVisible = true
	TweenService:Create(panel, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(1, -230, 0.5, -(28 + DISPLAY_COUNT * 30 + 10) / 2)
	}):Play()
end

------------------------------------------------------------
-- UPDATE ROWS
------------------------------------------------------------
local RANK_COLORS = {
	Color3.fromRGB(255, 215, 0),   -- #1 gold
	Color3.fromRGB(192, 192, 192), -- #2 silver
	Color3.fromRGB(205, 127, 50),  -- #3 bronze
}

local function updateBoard(entries)
	slideIn()

	for i = 1, DISPLAY_COUNT do
		local row   = rows[i]
		local entry = entries[i]

		if entry then
			local zone = ZoneRegistry.getZone(entry.zone)

			row.rank.Text       = "#" .. i
			row.rank.TextColor3 = RANK_COLORS[i] or Color3.fromRGB(140, 140, 140)

			row.dot.BackgroundColor3 = entry.live
				and Color3.fromRGB(0, 220, 80)
				or  Color3.fromRGB(80, 80, 80)

			local isMe = entry.name == player.Name
			row.name.Text       = entry.name
			row.name.TextColor3 = isMe
				and Color3.fromRGB(255, 220, 60)
				or  Color3.fromRGB(220, 220, 220)
			if isMe then row.name.Font = Enum.Font.GothamBold end

			row.zone.Text  = zone and zone.icon or "❓"
			row.score.Text = tostring(entry.score)

			row.frame.Visible = true
		else
			row.frame.Visible = false
		end
	end
end

------------------------------------------------------------
-- REMOTE EVENT
------------------------------------------------------------
zoneEvents:WaitForChild("LeaderboardUpdate").OnClientEvent:Connect(function(entries)
	updateBoard(entries)
end)

print("[LiveLeaderboard Client] Ready.")
