--[[
	ZONE VISIBILITY — Server Script
	Spawns low-detail silhouette geometry so players can SEE adjacent
	and distant zones from wherever they currently are.

	What it builds (all in workspace.World.ZoneSilhouettes):

	  City Zone horizon:
	    • Distant Snow Zone jagged mountain ridge (grey-white peaks)
	    • Faint Jungle Zone canopy silhouette (dark green mass)

	  Jungle Zone horizon:
	    • City Zone skyline silhouette behind you (dark city blocks)
	    • Desert Zone dune ridge ahead (sandy gradient ridge)

	  Desert Zone horizon:
	    • Jungle Zone trees behind (dark canopy)
	    • Snow Zone mountains far ahead (icy peaks)

	  Snow Zone horizon:
	    • Desert dunes behind
	    • Cyber Zone glow on the horizon (neon grid lines in the sky)

	  Cyber Zone horizon:
	    • Snow Zone mountain silhouette behind (dark peaks, no snow detail)

	All silhouette parts:
	  • Anchored, CanCollide = false, CastShadow = false
	  • Semi-transparent (0.45 – 0.65)
	  • No physics cost — pure visual dressing
	  • Tagged "ZoneSilhouette" via CollectionService for easy cleanup

	No gameplay impact whatsoever.
]]

local CollectionService  = game:GetService("CollectionService")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")

local ZoneRegistry = require(ReplicatedStorage.Shared.ZoneRegistry)

------------------------------------------------------------
-- FOLDER SETUP
------------------------------------------------------------
local worldFolder = workspace:WaitForChild("World", 15)
if not worldFolder then
	worldFolder = Instance.new("Folder")
	worldFolder.Name   = "World"
	worldFolder.Parent = workspace
end

local siloFolder = Instance.new("Folder")
siloFolder.Name   = "ZoneSilhouettes"
siloFolder.Parent = worldFolder

------------------------------------------------------------
-- HELPERS
------------------------------------------------------------
local function tag(part)
	CollectionService:AddTag(part, "ZoneSilhouette")
end

-- Create a simple anchored box silhouette
local function makeBox(name, size, cframe, color, transparency, parent)
	local p = Instance.new("Part")
	p.Name         = name
	p.Size         = size
	p.CFrame       = cframe
	p.Anchored     = true
	p.CanCollide   = false
	p.CastShadow   = false
	p.Material     = Enum.Material.SmoothPlastic
	p.Color        = color
	p.Transparency = transparency
	p.Parent       = parent or siloFolder
	tag(p)
	return p
end

-- Create a wedge silhouette (mountain peak shape)
local function makeWedge(name, size, cframe, color, transparency, parent)
	local w = Instance.new("WedgePart")
	w.Name         = name
	w.Size         = size
	w.CFrame       = cframe
	w.Anchored     = true
	w.CanCollide   = false
	w.CastShadow   = false
	w.Material     = Enum.Material.SmoothPlastic
	w.Color        = color
	w.Transparency = transparency
	w.Parent       = parent or siloFolder
	tag(w)
	return w
end

-- Attach a PointLight for glow effects (Cyber zone etc)
local function addGlow(part, color, brightness, range)
	local light = Instance.new("PointLight")
	light.Color      = color
	light.Brightness = brightness or 2
	light.Range      = range or 80
	light.Parent     = part
end

------------------------------------------------------------
-- SILHOUETTE BUILDERS
------------------------------------------------------------

-- ── Mountain range (Snow / background peaks) ─────────────
-- A row of wedge peaks placed at a given Z offset.
-- spreadX = total horizontal spread, peakCount = number of peaks,
-- baseY = base Y of peaks (ground level), heightVariance table
local function buildMountainRange(label, centerZ, color, transparency, heights)
	local folder = Instance.new("Folder")
	folder.Name   = label
	folder.Parent = siloFolder

	-- Base ridge block
	makeBox(
		"Ridge",
		Vector3.new(500, 60, 30),
		CFrame.new(0, 30, centerZ),
		color,
		transparency + 0.1,
		folder
	)

	-- Individual peaks
	for i, h in ipairs(heights) do
		local xOff = (i - (#heights / 2 + 0.5)) * (500 / #heights)
		makeWedge(
			"Peak" .. i,
			Vector3.new(500 / #heights - 4, h, 28),
			CFrame.new(xOff, 60 + h / 2, centerZ),
			color,
			transparency,
			folder
		)
	end
end

-- ── City Skyline (box skyscrapers) ───────────────────────
local function buildCitySkyline(label, centerZ, color, transparency)
	local folder = Instance.new("Folder")
	folder.Name   = label
	folder.Parent = siloFolder

	-- Building heights (studs)
	local buildings = {
		{x=-180, w=40, h=120},
		{x=-130, w=30, h=80},
		{x=-90,  w=50, h=160},
		{x=-30,  w=35, h=100},
		{x=10,   w=55, h=200},
		{x=75,   w=30, h=90},
		{x=115,  w=45, h=140},
		{x=165,  w=30, h=70},
		{x=200,  w=40, h=110},
	}
	for i, b in ipairs(buildings) do
		local p = makeBox(
			"Building" .. i,
			Vector3.new(b.w, b.h, 20),
			CFrame.new(b.x, b.h / 2, centerZ),
			color,
			transparency,
			folder
		)
		-- Tiny rooftop light on tallest buildings
		if b.h >= 140 then
			local light = Instance.new("PointLight")
			light.Color      = Color3.fromRGB(255, 80, 80)
			light.Brightness = 0.8
			light.Range      = 40
			light.Parent     = p
		end
	end

	-- Ground base block
	makeBox(
		"Base",
		Vector3.new(500, 20, 20),
		CFrame.new(0, 10, centerZ),
		color,
		transparency + 0.05,
		folder
	)
end

-- ── Jungle Canopy (rounded bumpy mass) ───────────────────
local function buildJungleCanopy(label, centerZ, color, transparency)
	local folder = Instance.new("Folder")
	folder.Name   = label
	folder.Parent = siloFolder

	-- A wide low mass plus round bumps on top
	makeBox(
		"CanopyBase",
		Vector3.new(600, 80, 25),
		CFrame.new(0, 40, centerZ),
		color,
		transparency,
		folder
	)
	-- Canopy bumps
	local bumps = {-200, -120, -40, 50, 140, 220}
	for i, xOff in ipairs(bumps) do
		makeBox(
			"Bump" .. i,
			Vector3.new(90, 60, 22),
			CFrame.new(xOff, 100, centerZ),
			color,
			transparency + 0.05,
			folder
		)
	end
end

-- ── Desert Dune Ridge ────────────────────────────────────
local function buildDesertDunes(label, centerZ, color, transparency)
	local folder = Instance.new("Folder")
	folder.Name   = label
	folder.Parent = siloFolder

	-- Gently curved wide wedges simulating dune crests
	local dunes = {
		{x=-180, w=160, h=50},
		{x=-10,  w=200, h=70},
		{x=200,  w=150, h=45},
	}
	for i, d in ipairs(dunes) do
		makeWedge(
			"Dune" .. i,
			Vector3.new(d.w, d.h, 22),
			CFrame.new(d.x, d.h / 2, centerZ),
			color,
			transparency,
			folder
		)
	end
	-- Base fill
	makeBox(
		"DuneBase",
		Vector3.new(600, 30, 20),
		CFrame.new(0, 15, centerZ),
		color,
		transparency + 0.1,
		folder
	)
end

-- ── Cyber Grid Horizon (neon lines on the sky) ───────────
local function buildCyberHorizon(label, centerZ, color, transparency)
	local folder = Instance.new("Folder")
	folder.Name   = label
	folder.Parent = siloFolder

	-- Horizontal neon bars at increasing heights
	local barHeights = {40, 80, 130, 190, 260}
	for i, y in ipairs(barHeights) do
		local bar = makeBox(
			"Bar" .. i,
			Vector3.new(600, 3, 6),
			CFrame.new(0, y, centerZ),
			color,
			transparency - 0.05 * i,   -- closer bars slightly brighter
			folder
		)
		addGlow(bar, color, 1.5, 60)
	end

	-- Vertical neon pillars
	local pillarXs = {-240, -120, 0, 120, 240}
	for i, x in ipairs(pillarXs) do
		local pil = makeBox(
			"Pillar" .. i,
			Vector3.new(3, 300, 6),
			CFrame.new(x, 150, centerZ),
			color,
			transparency,
			folder
		)
		addGlow(pil, color, 1, 50)
	end
end

------------------------------------------------------------
-- PLACE ALL SILHOUETTES
------------------------------------------------------------
-- Convention: silhouettes sit ~200–400 studs BEYOND the zone boundary
-- so they appear on the horizon but never block the path.
-- City runs Z: 0 → -2000
-- Jungle:  Z: -2500 → -4500
-- Desert:  Z: -5000 → -7000
-- Snow:    Z: -7500 → -9500
-- Cyber:   Z: -10000 → -12000

task.wait(4)  -- wait for World.server and ZoneGate to finish first

-- ════════ CITY ZONE — looking ahead (south) ═══════════════
-- Jungle canopy visible on the far horizon (-2800)
buildJungleCanopy(
	"CityZone_JungleHorizon",
	-2800,
	Color3.fromRGB(20, 55, 20),
	0.55
)
-- Snow mountains far, far in the distance (-3400) — just barely visible
buildMountainRange(
	"CityZone_SnowHorizon",
	-3400,
	Color3.fromRGB(200, 210, 220),
	0.72,
	{80, 120, 100, 150, 90, 130, 110}
)

-- ════════ JUNGLE ZONE — looking back (north) ══════════════
-- City skyline behind (-1600 — just before city gate)
buildCitySkyline(
	"JungleZone_CityBehind",
	-1800,
	Color3.fromRGB(35, 35, 50),
	0.55
)
-- Desert dunes ahead (-4800)
buildDesertDunes(
	"JungleZone_DesertAhead",
	-4800,
	Color3.fromRGB(200, 170, 100),
	0.60
)

-- ════════ DESERT ZONE — looking back and ahead ════════════
-- Jungle canopy behind (-4300)
buildJungleCanopy(
	"DesertZone_JungleBehind",
	-4400,
	Color3.fromRGB(15, 45, 15),
	0.60
)
-- Snow mountains ahead (-7200)
buildMountainRange(
	"DesertZone_SnowAhead",
	-7200,
	Color3.fromRGB(210, 220, 230),
	0.60,
	{100, 140, 180, 120, 160, 90, 130, 110}
)

-- ════════ SNOW ZONE — looking back and ahead ══════════════
-- Desert dunes behind (-4800) — still faintly visible
buildDesertDunes(
	"SnowZone_DesertBehind",
	-7300,
	Color3.fromRGB(180, 155, 90),
	0.68
)
-- Cyber neon glow ahead (-9700)
buildCyberHorizon(
	"SnowZone_CyberAhead",
	-9700,
	Color3.fromRGB(0, 200, 255),
	0.45
)

-- ════════ CYBER ZONE — looking back ═══════════════════════
-- Snow mountain silhouette (dark, no snow colour — just mass)
buildMountainRange(
	"CyberZone_SnowBehind",
	-9400,
	Color3.fromRGB(30, 35, 50),
	0.55,
	{90, 120, 160, 100, 140, 80, 110}
)
-- Extra: faint city lights very far in the background (-1200)
buildCitySkyline(
	"CyberZone_CityFarBehind",
	-1400,
	Color3.fromRGB(20, 20, 30),
	0.78
)

------------------------------------------------------------
print("[ZoneVisibility] " .. #siloFolder:GetChildren() .. " silhouette groups built.")
