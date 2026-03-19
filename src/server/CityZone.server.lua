--[[
	CITY ZONE — Server Builder
	Builds all four City Zone districts on top of the base road
	created by World.server.lua.

	Road facts (from World.server.lua):
	  • Road width   = 40 studs  (X: -20 to +20)
	  • Road Y center = 0, so road TOP surface = Y +2.5
	  • City runs     Z: 0  →  -2000  (player travels in -Z direction)

	Districts:
	  NewYork    Z:  0   →  -500
	  Chinatown  Z: -500 →  -1000
	  Nairobi    Z: -1000→  -1500  (park sub-zone -1150 → -1350)
	  Tokyo      Z: -1500→  -2000

	Conventions used here:
	  GROUND   = 2.5  (top of road surface)
	  SIDEWALK = 3.2
	  Buildings are placed OUTSIDE the road  (|X| >= 28)
	  Obstacles sit ON the road  (|X| <= 16, Y base = GROUND)
	  All geometry parented inside:  workspace.World.CityZone.<District>
]]

local CollectionService = game:GetService("CollectionService")
local Players           = game:GetService("Players")

-- ── Wait for World folder ──────────────────────────────────────────────────
local worldFolder = workspace:WaitForChild("World", 20)

-- Root folder for everything this script creates
local cityFolder = Instance.new("Folder")
cityFolder.Name   = "CityZone"
cityFolder.Parent = worldFolder

------------------------------------------------------------
-- CONSTANTS
------------------------------------------------------------
local ROAD_W    = 40
local HALF_W    = ROAD_W / 2       -- 20
local GROUND    = 2.5               -- top of road surface
local SIDEWALK_Y = 3.2
local BLDG_START = 28              -- X offset where buildings begin

------------------------------------------------------------
-- UTILITY HELPERS
------------------------------------------------------------

local function newFolder(name, parent)
	local f = Instance.new("Folder")
	f.Name   = name
	f.Parent = parent or cityFolder
	return f
end

local function makePart(props, parent)
	local p = Instance.new("Part")
	p.Anchored    = true
	p.CanCollide  = props.canCollide ~= false
	p.CastShadow  = props.shadow ~= false
	p.Name        = props.name   or "Part"
	p.Size        = props.size   or Vector3.new(4, 4, 4)
	p.CFrame      = props.cf     or CFrame.new(0, 0, 0)
	p.Color       = props.color  or Color3.fromRGB(120, 120, 120)
	p.Material    = props.mat    or Enum.Material.SmoothPlastic
	p.Transparency= props.trans  or 0
	if props.tag then CollectionService:AddTag(p, props.tag) end
	p.Parent      = parent or cityFolder
	return p
end

local function makeWedge(props, parent)
	local w = Instance.new("WedgePart")
	w.Anchored    = true
	w.CanCollide  = props.canCollide ~= false
	w.CastShadow  = true
	w.Name        = props.name  or "Wedge"
	w.Size        = props.size  or Vector3.new(4, 4, 4)
	w.CFrame      = props.cf    or CFrame.new(0, 0, 0)
	w.Color       = props.color or Color3.fromRGB(120, 120, 120)
	w.Material    = props.mat   or Enum.Material.SmoothPlastic
	w.Transparency= props.trans or 0
	w.Parent      = parent or cityFolder
	return w
end

local function addGlow(part, color, brightness, range)
	local l = Instance.new("PointLight")
	l.Color      = color or Color3.new(1, 1, 1)
	l.Brightness = brightness or 2
	l.Range      = range      or 60
	l.Parent     = part
end

-- Place one collectible coin
local function coin(x, y, z, parent)
	local c = Instance.new("Part")
	c.Name        = "Coin"
	c.Shape       = Enum.PartType.Cylinder
	c.Size        = Vector3.new(0.5, 2.2, 2.2)
	c.CFrame      = CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.rad(90))
	c.Anchored    = true
	c.CanCollide  = false
	c.Color       = Color3.fromRGB(255, 215, 0)
	c.Material    = Enum.Material.Neon
	c.Parent      = parent
	local db = false
	c.Touched:Connect(function(hit)
		if db then return end
		local pl = Players:GetPlayerFromCharacter(hit.Parent)
		if pl then
			db = true
			local ls = pl:FindFirstChild("leaderstats")
			if ls and ls:FindFirstChild("Coins") then
				local mult = pl:GetAttribute("CoinMultiplier") or 1
				ls.Coins.Value += math.floor(1 * mult)
			end
			c.Transparency = 1
			task.wait(5)
			c.Transparency = 0
			db = false
		end
	end)
	return c
end

-- Horizontal arc of coins across road width at a given Z
local function coinArch(z, width, height, count, parent)
	for i = 0, count - 1 do
		local t = math.pi * i / (count - 1)
		local x = math.cos(t) * (width / 2)
		local y = GROUND + 2 + math.sin(t) * height
		coin(x, y, z, parent)
	end
end

-- Straight coin line along Z
local function coinLine(x, yVal, startZ, endZ, spacing, parent)
	local z = startZ
	while z >= endZ do
		coin(x, yVal, z, parent)
		z = z - spacing
	end
end

-- Wide coin row across the road at one Z
local function coinRow(z, count, yVal, xRange, parent)
	xRange = xRange or 16
	for i = 1, count do
		local x = -xRange + (i - 1) * (xRange * 2 / (count - 1))
		coin(x, yVal, z, parent)
	end
end

-- Obstacle part — tagged, with an invisible "cleared" trigger zone just behind it
local function obstacle(props, parent)
	local p = makePart(props, parent)
	CollectionService:AddTag(p, "Obstacle")
	-- Trigger zone AFTER the obstacle (slightly more -Z)
	local tZ = props.cf.Position.Z - (props.size.Z / 2) - 3
	local trig = Instance.new("Part")
	trig.Name        = "ClearTrigger"
	trig.Size        = Vector3.new(ROAD_W, 20, 2)
	trig.CFrame      = CFrame.new(0, GROUND + 8, tZ)
	trig.Anchored    = true
	trig.CanCollide  = false
	trig.Transparency = 1
	trig.Parent      = parent
	trig.Touched:Connect(function(hit)
		local pl = Players:GetPlayerFromCharacter(hit.Parent)
		if pl and _G.ZoneRemotes and _G.ZoneRemotes.ObstacleCleared then
			pcall(function()
				_G.ZoneRemotes.ObstacleCleared:FireClient(pl)
			end)
		end
	end)
	return p
end

-- Sidewalk strips on both sides of road over a Z range
local function sidewalks(startZ, endZ, color, folder)
	local length = math.abs(endZ - startZ)
	local midZ   = (startZ + endZ) / 2
	for _, side in ipairs({-1, 1}) do
		makePart({
			name  = "Sidewalk",
			size  = Vector3.new(8, 1, length),
			cf    = CFrame.new(side * (HALF_W + 4), SIDEWALK_Y - 0.5, midZ),
			color = color or Color3.fromRGB(180, 180, 180),
			mat   = Enum.Material.Concrete,
		}, folder)
	end
end

-- Lamp post pair at Z
local function lampPost(z, lightColor, folder)
	for _, side in ipairs({-1, 1}) do
		local x = side * (HALF_W + 1.5)
		makePart({
			name  = "LampPole",
			size  = Vector3.new(0.5, 14, 0.5),
			cf    = CFrame.new(x, 7, z),
			color = Color3.fromRGB(60, 60, 60),
			mat   = Enum.Material.Metal,
		}, folder)
		local head = makePart({
			name  = "LampHead",
			size  = Vector3.new(2, 1, 2),
			cf    = CFrame.new(x + side * 0.8, 14.2, z),
			color = Color3.fromRGB(240, 240, 200),
			mat   = Enum.Material.Neon,
			trans = 0.1,
			canCollide = false,
		}, folder)
		addGlow(head, lightColor or Color3.fromRGB(255, 240, 180), 1.5, 40)
	end
end

-- Basic skyscraper with window facade
local function skyscraper(x, h, w, d, z, color, neonStrip, folder)
	-- Body
	makePart({
		name  = "Building",
		size  = Vector3.new(w, h, d),
		cf    = CFrame.new(x, h / 2, z),
		color = color,
		mat   = Enum.Material.SmoothPlastic,
	}, folder)
	-- Glass window facade (facing the road)
	local faceZ = z + (x < 0 and d / 2 or -(d / 2))
	makePart({
		name  = "Windows",
		size  = Vector3.new(w - 2, h * 0.75, 0.5),
		cf    = CFrame.new(x, h * 0.5, faceZ),
		color = Color3.fromRGB(160, 210, 255),
		mat   = Enum.Material.Glass,
		trans = 0.35,
		canCollide = false,
		shadow = false,
	}, folder)
	-- Optional neon accent strip
	if neonStrip then
		local strip = makePart({
			name  = "NeonAccent",
			size  = Vector3.new(w, 2.5, 0.5),
			cf    = CFrame.new(x, h * 0.6, faceZ),
			color = neonStrip,
			mat   = Enum.Material.Neon,
			trans = 0.1,
			canCollide = false,
		}, folder)
		addGlow(strip, neonStrip, 1.5, 35)
	end
end

------------------------------------------------------------
-- ═══════════════════════════════════════════════════════
-- DISTRICT 1 — NEW YORK  (Z: 0 → -500)
-- ═══════════════════════════════════════════════════════
------------------------------------------------------------
local function buildNewYork()
	local f = newFolder("NewYork")

	-- Sidewalks
	sidewalks(0, -500, Color3.fromRGB(160, 160, 155), f)

	-- Yellow center dashes
	for z = -20, -490, -40 do
		makePart({
			name  = "CenterLine",
			size  = Vector3.new(1, 0.1, 16),
			cf    = CFrame.new(0, GROUND + 0.05, z),
			color = Color3.fromRGB(255, 210, 0),
			mat   = Enum.Material.Neon,
			canCollide = false,
			shadow = false,
		}, f)
	end

	-- ── Buildings ─────────────────────────────────────────
	local nyGrey = {
		Color3.fromRGB(140, 140, 150),
		Color3.fromRGB(120, 125, 138),
		Color3.fromRGB(150, 148, 155),
		Color3.fromRGB(130, 130, 145),
	}
	local nyBldgs = {
		{z=-80,  h=90,  w=38, d=28},
		{z=-80,  h=120, w=30, d=22, side=-1},
		{z=-185, h=60,  w=32, d=30},
		{z=-185, h=80,  w=26, d=25, side=1},
		{z=-300, h=100, w=36, d=28},
		{z=-400, h=70,  w=34, d=26},
		{z=-470, h=55,  w=30, d=24},
	}
	for i, b in ipairs(nyBldgs) do
		local c = nyGrey[((i-1) % #nyGrey) + 1]
		local sides = b.side and {b.side} or {-1, 1}
		for _, s in ipairs(sides) do
			local xC = s * (BLDG_START + b.w / 2)
			skyscraper(xC, b.h, b.w, b.d, b.z, c, nil, f)
		end
	end

	-- Lamp posts every 80 studs
	for z = -40, -460, -80 do
		lampPost(z, Color3.fromRGB(255, 235, 160), f)
	end

	-- ── EMPIRE STATE BUILDING (Z ≈ -260, left side) ───────
	local esX = -1 * (BLDG_START + 70)
	makePart({name="ESBase",   size=Vector3.new(30,80,30),  cf=CFrame.new(esX, 40,  -260), color=Color3.fromRGB(200,195,180), mat=Enum.Material.SmoothPlastic}, f)
	makePart({name="ESMid",    size=Vector3.new(20,60,20),  cf=CFrame.new(esX, 110, -260), color=Color3.fromRGB(195,188,175), mat=Enum.Material.SmoothPlastic}, f)
	makePart({name="ESUpper",  size=Vector3.new(10,35,10),  cf=CFrame.new(esX, 157, -260), color=Color3.fromRGB(192,186,172), mat=Enum.Material.SmoothPlastic}, f)
	makePart({name="ESSpire",  size=Vector3.new(4, 55, 4),  cf=CFrame.new(esX, 190, -260), color=Color3.fromRGB(210,205,195), mat=Enum.Material.Metal}, f)
	local esTip = makePart({name="ESTip", size=Vector3.new(1,8,1), cf=CFrame.new(esX,217,-260), color=Color3.fromRGB(255,60,60), mat=Enum.Material.Neon}, f)
	addGlow(esTip, Color3.fromRGB(255, 60, 60), 2, 50)
	-- Windows (front face)
	makePart({
		name="ESWindows", size=Vector3.new(29,78,0.5),
		cf=CFrame.new(esX, 40, -260 + 15.3),
		color=Color3.fromRGB(170,210,250), mat=Enum.Material.Glass, trans=0.4, canCollide=false
	}, f)
	-- Billboard label
	local esBB = Instance.new("BillboardGui")
	esBB.Size = UDim2.new(0, 180, 0, 44)
	esBB.Parent = makePart({size=Vector3.new(0.1,0.1,0.1), cf=CFrame.new(esX+16,55,-260), trans=1, canCollide=false, shadow=false}, f)
	local esLbl = Instance.new("TextLabel")
	esLbl.Size = UDim2.new(1,0,1,0); esLbl.BackgroundTransparency=1
	esLbl.Text="🗽 Empire State"; esLbl.TextColor3=Color3.fromRGB(255,220,100)
	esLbl.TextScaled=true; esLbl.Font=Enum.Font.GothamBold; esLbl.Parent=esBB

	-- ── OBSTACLES ─────────────────────────────────────────
	-- Yellow Taxis (alternating lanes)
	local tY = Color3.fromRGB(255, 200, 0)
	for i, zPos in ipairs({-120, -220, -350, -430}) do
		local sx = (i % 2 == 0) and 8 or -8
		obstacle({name="Taxi",    size=Vector3.new(8,5,14),  cf=CFrame.new(sx, GROUND+2.5,  zPos), color=tY, mat=Enum.Material.SmoothPlastic}, f)
		makePart({name="TaxiTop", size=Vector3.new(7,3,8),   cf=CFrame.new(sx, GROUND+7,    zPos), color=tY, mat=Enum.Material.SmoothPlastic}, f)
		makePart({name="TaxiWin", size=Vector3.new(6,2,0.3), cf=CFrame.new(sx, GROUND+7.5,  zPos + 4.2), color=Color3.fromRGB(180,220,255), mat=Enum.Material.Glass, trans=0.3, canCollide=false}, f)
	end

	-- Steam vents (center road, jump over)
	for _, zPos in ipairs({-165, -390}) do
		makePart({name="VentBase",   size=Vector3.new(4,2,4),   cf=CFrame.new(0, GROUND+1,   zPos), color=Color3.fromRGB(80,80,80),     mat=Enum.Material.Metal}, f)
		obstacle({name="SteamCol",   size=Vector3.new(4,10,4),  cf=CFrame.new(0, GROUND+5,   zPos), color=Color3.fromRGB(220,220,220),  mat=Enum.Material.Neon, trans=0.5}, f)
	end

	-- Construction barriers (dodge to sides)
	for _, zPos in ipairs({-60, -470}) do
		for _, xOff in ipairs({-6, -2, 2, 6}) do
			makePart({name="ConBarrier", size=Vector3.new(4,5,1), cf=CFrame.new(xOff, GROUND+2.5, zPos), color=Color3.fromRGB(255,120,20), mat=Enum.Material.SmoothPlastic}, f)
		end
		makePart({name="ConStripes", size=Vector3.new(16,1.5,1.1), cf=CFrame.new(0, GROUND+5.5, zPos), color=Color3.fromRGB(255,210,0), mat=Enum.Material.SmoothPlastic, canCollide=false}, f)
	end

	-- ── COINS ──────────────────────────────────────────────
	coinArch(-60,  28, 10, 9, f)   -- over construction barriers
	coinArch(-470, 28, 10, 9, f)
	coinLine(-16, GROUND+4, -80,  -200, 15, f)
	coinLine( 16, GROUND+4, -250, -400, 15, f)
	coinRow(-140, 7, GROUND+4, 16, f)
	coinRow(-240, 7, GROUND+4, 16, f)
	coinRow(-370, 7, GROUND+4, 16, f)
	-- Empire State rooftop reward coins
	for i = 1, 5 do
		coin(esX + 14 + i*3, GROUND + 8 + i*2, -250, f)
	end

	print("[CityZone] ✅ New York built")
end

------------------------------------------------------------
-- ═══════════════════════════════════════════════════════
-- DISTRICT 2 — CHINATOWN  (Z: -500 → -1000)
-- ═══════════════════════════════════════════════════════
------------------------------------------------------------
local function buildChinatown()
	local f = newFolder("Chinatown")

	sidewalks(-500, -1000, Color3.fromRGB(190, 150, 100), f)

	-- Red road tint overlay
	makePart({
		name="CTRoad", size=Vector3.new(ROAD_W,0.3,500), cf=CFrame.new(0, GROUND+0.15,-750),
		color=Color3.fromRGB(160,50,50), mat=Enum.Material.SmoothPlastic, canCollide=false, shadow=false
	}, f)

	-- ── DRAGON GATE at Z: -505 ─────────────────────────────
	makePart({name="DGLeft",  size=Vector3.new(5,28,5), cf=CFrame.new(-22,14,-505), color=Color3.fromRGB(180,30,30)}, f)
	makePart({name="DGRight", size=Vector3.new(5,28,5), cf=CFrame.new( 22,14,-505), color=Color3.fromRGB(180,30,30)}, f)
	local dgBeam = makePart({name="DGBeam", size=Vector3.new(55,5,5), cf=CFrame.new(0,30,-505), color=Color3.fromRGB(200,160,20)}, f)
	makeWedge({name="DGRoofL", size=Vector3.new(28,6,5), cf=CFrame.new(-14,35,-505)*CFrame.Angles(0,0,math.rad(15)),  color=Color3.fromRGB(200,50,50)}, f)
	makeWedge({name="DGRoofR", size=Vector3.new(28,6,5), cf=CFrame.new( 14,35,-505)*CFrame.Angles(0,math.rad(180),math.rad(-15)), color=Color3.fromRGB(200,50,50)}, f)
	local gateSign = makePart({name="DGSign",size=Vector3.new(28,6,0.5),cf=CFrame.new(0,24,-504.8),color=Color3.fromRGB(220,180,30),mat=Enum.Material.Neon,trans=0.1,canCollide=false}, f)
	addGlow(gateSign, Color3.fromRGB(255,200,50), 1, 40)
	local dgBB = Instance.new("BillboardGui"); dgBB.Size=UDim2.new(0,180,0,50); dgBB.Parent=dgBeam
	local dgLbl = Instance.new("TextLabel")
	dgLbl.Size=UDim2.new(1,0,1,0); dgLbl.BackgroundTransparency=1
	dgLbl.Text="🐉 CHINATOWN"; dgLbl.TextColor3=Color3.fromRGB(255,60,60)
	dgLbl.TextScaled=true; dgLbl.Font=Enum.Font.GothamBold; dgLbl.Parent=dgBB

	-- ── Pagoda Buildings ──────────────────────────────────
	local ctPalette = {
		Color3.fromRGB(180,40,40),
		Color3.fromRGB(160,50,30),
		Color3.fromRGB(200,60,20),
		Color3.fromRGB(140,80,30),
	}
	local ctBldgs = {
		{z=-570,  h=55, w=36, d=26},
		{z=-660,  h=70, w=32, d=28},
		{z=-760,  h=50, w=38, d=24},
		{z=-860,  h=65, w=30, d=26},
		{z=-950,  h=48, w=34, d=24},
	}
	for i, b in ipairs(ctBldgs) do
		local c = ctPalette[((i-1)%#ctPalette)+1]
		for _, s in ipairs({-1, 1}) do
			local xC = s * (BLDG_START + b.w/2)
			makePart({name="CTBldg",  size=Vector3.new(b.w,b.h,b.d),   cf=CFrame.new(xC,b.h/2,b.z),  color=c}, f)
			makeWedge({name="CTRoof", size=Vector3.new(b.w+6,6,b.d+6), cf=CFrame.new(xC,b.h+3,b.z),  color=Color3.fromRGB(200,160,20)}, f)
			makePart({name="CTTrim",  size=Vector3.new(b.w+2,2,b.d+2), cf=CFrame.new(xC,b.h-3,b.z),  color=Color3.fromRGB(220,180,30)}, f)
		end
	end

	-- ── Red Lanterns ──────────────────────────────────────
	for _, zPos in ipairs({-540,-610,-700,-790,-870,-960}) do
		makePart({name="Wire", size=Vector3.new(44,0.3,0.3), cf=CFrame.new(0,20,zPos), color=Color3.fromRGB(80,30,30), mat=Enum.Material.Metal, canCollide=false}, f)
		for _, xp in ipairs({-16,-8,0,8,16}) do
			local lan = makePart({name="Lantern", size=Vector3.new(3,4,3), cf=CFrame.new(xp,17,zPos), color=Color3.fromRGB(255,30,30), mat=Enum.Material.Neon, trans=0.15, canCollide=false, shadow=false}, f)
			addGlow(lan, Color3.fromRGB(255,80,30), 1.2, 25)
		end
	end

	-- ── Lamp posts ────────────────────────────────────────
	for z = -540, -960, -80 do
		for _, s in ipairs({-1, 1}) do
			local x = s*(HALF_W+1.5)
			makePart({name="CTLampPole", size=Vector3.new(0.8,14,0.8), cf=CFrame.new(x,7,z), color=Color3.fromRGB(160,30,30), mat=Enum.Material.Metal}, f)
			local h = makePart({name="CTLampHead", size=Vector3.new(2.5,1.5,2.5), cf=CFrame.new(x+s*0.8,14.5,z), color=Color3.fromRGB(255,50,50), mat=Enum.Material.Neon, trans=0.1, canCollide=false}, f)
			addGlow(h, Color3.fromRGB(255,100,30), 1.8, 35)
		end
	end

	-- ── OBSTACLES ─────────────────────────────────────────
	-- Market stalls
	for i, zPos in ipairs({-580,-680,-800,-900}) do
		local sx = (i%2==0) and 6 or -6
		obstacle({name="MarketStall", size=Vector3.new(12,4,6), cf=CFrame.new(sx, GROUND+2, zPos), color=Color3.fromRGB(140,80,30), mat=Enum.Material.WoodPlanks}, f)
		makeWedge({name="StallCanopy", size=Vector3.new(14,4,7), cf=CFrame.new(sx, GROUND+7, zPos), color=Color3.fromRGB(200,50,50)}, f)
	end
	-- Firework bursts (center, dodge to sides)
	for _, zPos in ipairs({-640,-850}) do
		makePart({name="FWBase",  size=Vector3.new(2,3,2), cf=CFrame.new(0,GROUND+1.5,zPos), color=Color3.fromRGB(60,60,60), mat=Enum.Material.Metal}, f)
		local fw = obstacle({name="FWBurst", size=Vector3.new(5,18,5), cf=CFrame.new(0,GROUND+9,zPos), color=Color3.fromRGB(255,80,20), mat=Enum.Material.Neon, trans=0.3}, f)
		addGlow(fw, Color3.fromRGB(255,100,20), 4, 50)
	end
	-- Dragon tail sweep
	obstacle({name="DragonTail", size=Vector3.new(30,7,6), cf=CFrame.new(0,GROUND+3.5,-740)*CFrame.Angles(0,math.rad(15),0), color=Color3.fromRGB(180,50,180)}, f)

	-- ── COINS ──────────────────────────────────────────────
	coinArch(-504, 36, 14, 9, f)
	coinLine(-14, GROUND+4, -520, -650, 14, f)
	coinLine( 14, GROUND+4, -670, -800, 14, f)
	coinLine(-10, GROUND+4, -820, -980, 14, f)
	coinRow(-600,  7, GROUND+4, 15, f)
	coinRow(-750,  7, GROUND+4, 15, f)
	coinRow(-920,  7, GROUND+4, 15, f)
	-- High coins above lantern wires
	for _, zPos in ipairs({-700,-790}) do
		for _, xo in ipairs({-12,-4,4,12}) do coin(xo, 22, zPos, f) end
	end

	print("[CityZone] ✅ Chinatown built")
end

------------------------------------------------------------
-- ═══════════════════════════════════════════════════════
-- DISTRICT 3 — NAIROBI  (Z: -1000 → -1500)
-- Park: Z -1150 → -1350
-- ═══════════════════════════════════════════════════════
------------------------------------------------------------
local function buildNairobi()
	local f = newFolder("Nairobi")

	sidewalks(-1000, -1150, Color3.fromRGB(195,160,110), f)
	sidewalks(-1350, -1500, Color3.fromRGB(195,160,110), f)

	-- Savanna path through park
	makePart({name="SavannaPath", size=Vector3.new(ROAD_W,0.4,200), cf=CFrame.new(0,GROUND+0.2,-1250), color=Color3.fromRGB(200,160,90), mat=Enum.Material.Ground, canCollide=false}, f)
	for _, s in ipairs({-1,1}) do
		makePart({name="SavannaGrass", size=Vector3.new(20,0.5,200), cf=CFrame.new(s*(HALF_W+10), SIDEWALK_Y-0.3,-1250), color=Color3.fromRGB(140,180,80), mat=Enum.Material.Grass, canCollide=false}, f)
	end

	-- ── Pre-park buildings (Z: -1000 → -1150) ─────────────
	for i, b in ipairs({{z=-1050,h=45,w=34,d=24},{z=-1110,h=60,w=30,d=22}}) do
		local c = Color3.fromRGB(200-i*10, 150-i*8, 70)
		for _, s in ipairs({-1,1}) do
			skyscraper(s*(BLDG_START+b.w/2), b.h, b.w, b.d, b.z, c, nil, f)
		end
	end
	for z = -1020, -1130, -60 do lampPost(z, Color3.fromRGB(255,200,80), f) end

	-- ── MATATU (Z: -1080, dodge left) ────────────────────
	obstacle({name="Matatu", size=Vector3.new(10,7,16), cf=CFrame.new(6,GROUND+3.5,-1080), color=Color3.fromRGB(255,120,20)}, f)
	makePart({name="MatatuTop",    size=Vector3.new(8,3,10),   cf=CFrame.new(6,GROUND+8.5,-1080), color=Color3.fromRGB(200,100,10)}, f)
	makePart({name="MatatuStripe", size=Vector3.new(10,1.5,16.2), cf=CFrame.new(6,GROUND+5,-1080),  color=Color3.fromRGB(20,180,80), mat=Enum.Material.Neon, canCollide=false}, f)

	-- ── NATIONAL PARK GATE (Z: -1152) ─────────────────────
	makePart({name="PGLeft",  size=Vector3.new(4,22,4), cf=CFrame.new(-22,11,-1152), color=Color3.fromRGB(140,110,60)}, f)
	makePart({name="PGRight", size=Vector3.new(4,22,4), cf=CFrame.new( 22,11,-1152), color=Color3.fromRGB(140,110,60)}, f)
	local pgBeam = makePart({name="PGBeam", size=Vector3.new(52,5,4), cf=CFrame.new(0,24,-1152), color=Color3.fromRGB(40,120,40)}, f)
	local pgBB = Instance.new("BillboardGui"); pgBB.Size=UDim2.new(0,250,0,52); pgBB.Parent=pgBeam
	local pgLbl = Instance.new("TextLabel")
	pgLbl.Size=UDim2.new(1,0,1,0); pgLbl.BackgroundTransparency=1
	pgLbl.Text="🦒 NAIROBI NATIONAL PARK"; pgLbl.TextColor3=Color3.fromRGB(255,220,60)
	pgLbl.TextScaled=true; pgLbl.Font=Enum.Font.GothamBold; pgLbl.Parent=pgBB

	-- ── Acacia Trees ──────────────────────────────────────
	local function acaciaTree(x, z)
		makePart({name="Trunk", size=Vector3.new(2,18,2), cf=CFrame.new(x,9,z), color=Color3.fromRGB(120,80,40), mat=Enum.Material.WoodPlanks}, f)
		makePart({name="Canopy", size=Vector3.new(22,5,22), cf=CFrame.new(x,20,z), color=Color3.fromRGB(80,150,40), mat=Enum.Material.Grass, canCollide=false}, f)
		makePart({name="Canopy2", size=Vector3.new(16,3,16), cf=CFrame.new(x,24,z), color=Color3.fromRGB(60,130,30), mat=Enum.Material.Grass, canCollide=false}, f)
	end
	acaciaTree(-38,-1185); acaciaTree(42,-1185)
	acaciaTree(-46,-1255); acaciaTree(38,-1255)
	acaciaTree(-36,-1320); acaciaTree(44,-1320)

	-- ── Giraffe Props ─────────────────────────────────────
	local function giraffe(x, z)
		local gc = Color3.fromRGB(220,170,80)
		makePart({name="GBody",  size=Vector3.new(6,10,10), cf=CFrame.new(x,  GROUND+8,  z),   color=gc}, f)
		makePart({name="GNeck",  size=Vector3.new(3,18,3),  cf=CFrame.new(x+1,GROUND+21,z-2)*CFrame.Angles(math.rad(15),0,0), color=gc}, f)
		makePart({name="GHead",  size=Vector3.new(3,5,6),   cf=CFrame.new(x+1.5,GROUND+32,z-6), color=Color3.fromRGB(200,150,60)}, f)
		for _, xo in ipairs({-1,1}) do
			makePart({name="GHorn", size=Vector3.new(0.8,3,0.8), cf=CFrame.new(x+1.5+xo,GROUND+35.5,z-6), color=Color3.fromRGB(160,110,40)}, f)
		end
		for _, sp in ipairs({{0,0},{2,3},{-2,-2},{1,-3}}) do
			makePart({name="GSpot", size=Vector3.new(2.5,3,2.5), cf=CFrame.new(x+sp[1],GROUND+8+sp[2]*0.6,z), color=Color3.fromRGB(150,90,20), canCollide=false}, f)
		end
	end
	giraffe(-32,-1210); giraffe(36,-1290)

	-- ── Zebra Props ───────────────────────────────────────
	local function zebra(x, z)
		makePart({name="ZBody", size=Vector3.new(5,6,10), cf=CFrame.new(x,GROUND+5,z), color=Color3.fromRGB(240,240,240)}, f)
		for i = 0, 3 do
			makePart({name="ZStripe", size=Vector3.new(5.1,1.5,1.5), cf=CFrame.new(x,GROUND+3.5+i*1.5,z-4+i*2), color=Color3.fromRGB(20,20,20), canCollide=false}, f)
		end
		makePart({name="ZHead", size=Vector3.new(3,5,5),  cf=CFrame.new(x,GROUND+8.5,z-6), color=Color3.fromRGB(240,240,240)}, f)
		makePart({name="ZMane", size=Vector3.new(1.5,6,8),cf=CFrame.new(x,GROUND+9,z-2),   color=Color3.fromRGB(20,20,20), canCollide=false}, f)
	end
	zebra(-28,-1230); zebra(32,-1270)

	-- ── Park Obstacles ────────────────────────────────────
	-- Giraffe neck crossing the road
	obstacle({name="GiraffeNeckObs", size=Vector3.new(3,14,3),
		cf=CFrame.new(-6,GROUND+15,-1200)*CFrame.Angles(math.rad(25),0,math.rad(-20)),
		color=Color3.fromRGB(220,170,80)}, f)
	-- Acacia branch low-hanging
	obstacle({name="AcaciaBranch", size=Vector3.new(20,3,3),
		cf=CFrame.new(4,GROUND+10,-1260)*CFrame.Angles(0,math.rad(10),math.rad(-8)),
		color=Color3.fromRGB(100,65,30), mat=Enum.Material.WoodPlanks}, f)

	-- ── Post-park buildings (Z: -1350 → -1500) ────────────
	for i, b in ipairs({{z=-1400,h=52,w=32,d=24},{z=-1460,h=70,w=28,d=22}}) do
		local c = Color3.fromRGB(185+i*5, 140+i*5, 65+i*5)
		for _, s in ipairs({-1,1}) do
			skyscraper(s*(BLDG_START+b.w/2), b.h, b.w, b.d, b.z, c, nil, f)
		end
	end
	for z = -1360, -1490, -65 do lampPost(z, Color3.fromRGB(255,200,80), f) end

	-- ── COINS ──────────────────────────────────────────────
	coinArch(-1152, 36, 14, 9, f)
	coinRow(-1050, 7, GROUND+4, 16, f)
	coinLine(0, GROUND+4, -1160, -1340, 16, f)
	-- Treetop coins
	for _, zPos in ipairs({-1185,-1255}) do
		for xo = -20, 20, 10 do coin(xo, 23, zPos, f) end
	end
	coinRow(-1420, 7, GROUND+4, 16, f)

	print("[CityZone] ✅ Nairobi built")
end

------------------------------------------------------------
-- ═══════════════════════════════════════════════════════
-- DISTRICT 4 — TOKYO  (Z: -1500 → -2000)
-- ═══════════════════════════════════════════════════════
------------------------------------------------------------
local function buildTokyo()
	local f = newFolder("Tokyo")

	sidewalks(-1500, -2000, Color3.fromRGB(120,120,140), f)

	-- Dark road tint
	makePart({name="TkyRoad", size=Vector3.new(ROAD_W,0.2,500), cf=CFrame.new(0,GROUND+0.1,-1750), color=Color3.fromRGB(40,40,60), mat=Enum.Material.SmoothPlastic, canCollide=false}, f)

	-- ── Neon Buildings ────────────────────────────────────
	local tkyBldgs = {
		{z=-1560, h=80,  w=32, d=24, base=Color3.fromRGB(20,20,80),  neon=Color3.fromRGB(0,150,255)},
		{z=-1640, h=100, w=28, d=26, base=Color3.fromRGB(40,10,60),  neon=Color3.fromRGB(200,0,255)},
		{z=-1730, h=70,  w=36, d=22, base=Color3.fromRGB(10,40,70),  neon=Color3.fromRGB(0,220,255)},
		{z=-1830, h=90,  w=30, d=24, base=Color3.fromRGB(30,10,50),  neon=Color3.fromRGB(255,0,180)},
		{z=-1920, h=75,  w=34, d=22, base=Color3.fromRGB(20,20,60),  neon=Color3.fromRGB(0,255,200)},
	}
	for _, b in ipairs(tkyBldgs) do
		for _, s in ipairs({-1,1}) do
			skyscraper(s*(BLDG_START+b.w/2), b.h, b.w, b.d, b.z, b.base, b.neon, f)
		end
	end

	-- Neon lamp posts
	for z = -1520, -1980, -60 do
		for _, s in ipairs({-1,1}) do
			local x = s*(HALF_W+1.5)
			makePart({name="TkyPole", size=Vector3.new(0.6,14,0.6), cf=CFrame.new(x,7,z), color=Color3.fromRGB(30,30,60), mat=Enum.Material.Metal}, f)
			local h = makePart({name="TkyHead", size=Vector3.new(2,1,2), cf=CFrame.new(x+s*0.8,14.2,z), color=Color3.fromRGB(0,200,255), mat=Enum.Material.Neon, trans=0.1, canCollide=false}, f)
			addGlow(h, Color3.fromRGB(0,200,255), 2, 35)
		end
	end

	-- ── TOKYO TOWER (Z: -1750, left side) ─────────────────
	local txX = -1*(BLDG_START + 45)
	-- Splaying legs
	for _, lx in ipairs({-8,8}) do
		for _, lz in ipairs({-1755,-1745}) do
			makeWedge({name="TowerLeg", size=Vector3.new(5,50,5),
				cf=CFrame.new(txX+lx*0.6,25,lz)*CFrame.Angles(0,0,math.rad(lx>0 and 12 or -12)),
				color=Color3.fromRGB(255,60,20), mat=Enum.Material.Metal}, f)
		end
	end
	makePart({name="TowerShaft", size=Vector3.new(6,120,6), cf=CFrame.new(txX,60,-1750), color=Color3.fromRGB(255,50,20), mat=Enum.Material.Metal}, f)
	makePart({name="TowerUpper", size=Vector3.new(3,60,3),  cf=CFrame.new(txX,148,-1750),color=Color3.fromRGB(255,50,20), mat=Enum.Material.Metal}, f)
	makePart({name="TowerDeck",  size=Vector3.new(16,5,16), cf=CFrame.new(txX,124,-1750),color=Color3.fromRGB(240,240,240)}, f)
	local ant = makePart({name="TowerAntenna", size=Vector3.new(1,30,1), cf=CFrame.new(txX,194,-1750), color=Color3.fromRGB(255,255,255), mat=Enum.Material.Neon}, f)
	addGlow(ant, Color3.fromRGB(255,60,20), 3, 60)
	-- Label
	local txBB = Instance.new("BillboardGui"); txBB.Size=UDim2.new(0,160,0,40)
	txBB.Parent = makePart({size=Vector3.new(0.1,0.1,0.1),cf=CFrame.new(txX+10,80,-1750),trans=1,canCollide=false,shadow=false}, f)
	local txLbl = Instance.new("TextLabel")
	txLbl.Size=UDim2.new(1,0,1,0); txLbl.BackgroundTransparency=1
	txLbl.Text="🗼 Tokyo Tower"; txLbl.TextColor3=Color3.fromRGB(255,120,30)
	txLbl.TextScaled=true; txLbl.Font=Enum.Font.GothamBold; txLbl.Parent=txBB

	-- ── OBSTACLES ─────────────────────────────────────────
	-- Vending machines
	for i, zPos in ipairs({-1540,-1620,-1850,-1950}) do
		local sx = (i%2==0) and 9 or -9
		obstacle({name="VendMachine", size=Vector3.new(4,10,4), cf=CFrame.new(sx,GROUND+5,zPos), color=Color3.fromRGB(30,140,255)}, f)
		local scr = makePart({name="VMScreen", size=Vector3.new(3,5,0.4), cf=CFrame.new(sx,GROUND+6,zPos+2.2), color=Color3.fromRGB(0,220,255), mat=Enum.Material.Neon, trans=0.1, canCollide=false}, f)
		addGlow(scr, Color3.fromRGB(0,180,255), 2.5, 30)
	end

	-- Bullet Train (full road width, jump over)
	obstacle({name="BulletTrain", size=Vector3.new(34,6,28), cf=CFrame.new(0,GROUND+3,-1690), color=Color3.fromRGB(240,240,255)}, f)
	makeWedge({name="TrainNose",  size=Vector3.new(34,6,10), cf=CFrame.new(0,GROUND+3,-1676)*CFrame.Angles(0,math.rad(180),0), color=Color3.fromRGB(220,220,255)}, f)
	for _, xo in ipairs({-12,-4,4,12}) do
		makePart({name="TrainStripe", size=Vector3.new(1,0.8,30), cf=CFrame.new(xo,GROUND+3.6,-1690), color=Color3.fromRGB(0,100,255), mat=Enum.Material.Neon, canCollide=false}, f)
	end

	-- Neon barriers (alternating open side)
	for i, zPos in ipairs({-1570,-1790,-1900}) do
		local openRight = (i%2==0)
		local bx = openRight and -8 or 8
		local bc = openRight and Color3.fromRGB(0,200,255) or Color3.fromRGB(255,0,200)
		local bar = obstacle({name="NeonBarrier", size=Vector3.new(22,12,2), cf=CFrame.new(bx,GROUND+6,zPos), color=bc, mat=Enum.Material.Neon, trans=0.2}, f)
		addGlow(bar, bc, 3, 50)
	end

	-- ── COINS ──────────────────────────────────────────────
	coinArch(-1570, 22, 12, 7, f)
	coinArch(-1790, 22, 12, 7, f)
	coinLine(-14, GROUND+4, -1520, -1660, 14, f)
	coinLine( 14, GROUND+4, -1720, -1850, 14, f)
	coinLine(  0, GROUND+4, -1870, -1980, 14, f)
	-- Big jump reward over bullet train
	for xo = -16, 16, 5 do coin(xo, GROUND+14, -1690, f) end
	-- Tokyo Tower reward coins
	for i = 1, 6 do coin(txX+6+i*2, GROUND+8+i*1.5, -1745, f) end
	coinRow(-1960, 9, GROUND+4, 16, f)

	print("[CityZone] ✅ Tokyo built")
end

------------------------------------------------------------
-- BUILD ALL 4 DISTRICTS
------------------------------------------------------------
task.wait(3)  -- let World.server.lua run first

buildNewYork()
buildChinatown()
buildNairobi()
buildTokyo()

print("🏙️ [CityZone] All 4 districts complete!")
