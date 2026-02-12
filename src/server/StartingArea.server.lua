--[[
	STARTING AREA
	- Start line
	- Road leading to city
	- Tutorial/warmup section
	- Portal to next level at end
]]

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

print("🏁 Building Starting Area...")

local world = Workspace:WaitForChild("World")

------------------------------------------------------------
-- CONFIGURATION
------------------------------------------------------------
local START = {
	SpawnPos = Vector3.new(0, 5, 0), -- Starting line at Z=0
	RoadWidth = 40,
}

-- City will start just ahead
local CITY_START_Z = -50 -- City begins 50 studs ahead

------------------------------------------------------------
-- 1. STARTING PLATFORM
------------------------------------------------------------
print("  Creating starting platform...")

-- Spawn platform (elevated)
local spawnPlatform = Instance.new("Part")
spawnPlatform.Name = "StartingPlatform"
spawnPlatform.Size = Vector3.new(60, 5, 60)
spawnPlatform.CFrame = CFrame.new(START.SpawnPos)
spawnPlatform.Anchored = true
spawnPlatform.Color = Color3.fromRGB(0, 255, 150)
spawnPlatform.Material = Enum.Material.Neon
spawnPlatform.Parent = world

-- Platform lights
for i = 1, 4 do
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(0, 255, 150)
	light.Brightness = 4
	light.Range = 50
	light.Parent = spawnPlatform
end

-- Update spawn location
local oldSpawn = world:FindFirstChild("SpawnLocation")
if oldSpawn then
	oldSpawn:Destroy()
end

local spawnLocation = Instance.new("SpawnLocation")
spawnLocation.Name = "SpawnLocation"
spawnLocation.Size = Vector3.new(10, 1, 10)
spawnLocation.CFrame = CFrame.new(START.SpawnPos + Vector3.new(0, 3, 0))
spawnLocation.Anchored = true
spawnLocation.CanCollide = false
spawnLocation.Transparency = 0.5
spawnLocation.BrickColor = BrickColor.new("Bright green")
spawnLocation.Duration = 0
spawnLocation.Parent = world

print("  ✓ Starting platform created")

------------------------------------------------------------
-- 2. START LINE (At City Entrance)
------------------------------------------------------------
print("  Creating start line at city entrance...")

-- Start line banner
local startBanner = Instance.new("Part")
startBanner.Name = "StartBanner"
startBanner.Size = Vector3.new(60, 20, 3)
startBanner.CFrame = CFrame.new(START.SpawnPos.X, START.SpawnPos.Y + 15, START.SpawnPos.Z - 30)
startBanner.Anchored = true
startBanner.Color = Color3.fromRGB(255, 215, 0)
startBanner.Material = Enum.Material.Neon
startBanner.Transparency = 0.2
startBanner.CanCollide = false
startBanner.Parent = world

-- Start line text
local billboardGui = Instance.new("BillboardGui")
billboardGui.Size = UDim2.new(1, 0, 1, 0)
billboardGui.Adornee = startBanner
billboardGui.Parent = startBanner

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0.6, 0)
titleLabel.Position = UDim2.new(0, 0, 0.1, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "⚡ SONIC DASH ⚡"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.FredokaOne
titleLabel.TextScaled = true
titleLabel.TextStrokeTransparency = 0
titleLabel.Parent = billboardGui

local subtitleLabel = Instance.new("TextLabel")
subtitleLabel.Size = UDim2.new(1, 0, 0.3, 0)
subtitleLabel.Position = UDim2.new(0, 0, 0.7, 0)
subtitleLabel.BackgroundTransparency = 1
subtitleLabel.Text = "🏙️ CITY ZONE - START 🏙️"
subtitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
subtitleLabel.Font = Enum.Font.GothamBold
subtitleLabel.TextScaled = true
subtitleLabel.Parent = billboardGui

-- Checkered start line on ground (wider for city entrance)
for x = -30, 30, 4 do
	for z = -6, 6, 4 do
		local square = Instance.new("Part")
		square.Size = Vector3.new(4, 0.2, 4)
		square.CFrame = CFrame.new(
			START.SpawnPos.X + x,
			START.SpawnPos.Y - 2,
			START.SpawnPos.Z - 30 + z
		)
		square.Anchored = true

		-- Checkered pattern
		if (math.floor(x / 4) + math.floor(z / 4)) % 2 == 0 then
			square.Color = Color3.fromRGB(255, 255, 255)
		else
			square.Color = Color3.fromRGB(0, 0, 0)
		end

		square.Material = Enum.Material.SmoothPlastic
		square.Parent = world
	end
end

-- Welcome mat
local welcomeMat = Instance.new("Part")
welcomeMat.Name = "WelcomeMat"
welcomeMat.Size = Vector3.new(50, 0.3, 20)
welcomeMat.CFrame = CFrame.new(START.SpawnPos.X, START.SpawnPos.Y - 1.5, START.SpawnPos.Z - 50)
welcomeMat.Anchored = true
welcomeMat.Color = Color3.fromRGB(200, 50, 50)
welcomeMat.Material = Enum.Material.Fabric
welcomeMat.Parent = world

local matGui = Instance.new("SurfaceGui")
matGui.Face = Enum.NormalId.Top
matGui.Parent = welcomeMat

local matText = Instance.new("TextLabel")
matText.Size = UDim2.new(1, 0, 1, 0)
matText.BackgroundTransparency = 1
matText.Text = "WELCOME TO THE CITY"
matText.TextColor3 = Color3.fromRGB(255, 255, 255)
matText.Font = Enum.Font.GothamBold
matText.TextScaled = true
matText.Parent = matGui

print("  ✓ Start line at city entrance created")

------------------------------------------------------------
-- 3. CITY BOUNDARY MARKERS
------------------------------------------------------------
print("  Adding city boundary markers...")

-- Decorative pillars at entrance
for _, xOffset in ipairs({-40, 40}) do
	local pillar = Instance.new("Part")
	pillar.Name = "EntrancePillar"
	pillar.Size = Vector3.new(6, 30, 6)
	pillar.CFrame = CFrame.new(xOffset, 15, START.SpawnPos.Z - 30)
	pillar.Anchored = true
	pillar.Color = Color3.fromRGB(200, 200, 210)
	pillar.Material = Enum.Material.Concrete
	pillar.Parent = world

	-- Pillar light
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 230, 180)
	light.Brightness = 3
	light.Range = 40
	light.Parent = pillar

	-- Decorative top
	local top = Instance.new("Part")
	top.Size = Vector3.new(8, 3, 8)
	top.CFrame = CFrame.new(xOffset, 31.5, START.SpawnPos.Z - 30)
	top.Anchored = true
	top.Color = Color3.fromRGB(180, 180, 190)
	top.Material = Enum.Material.Marble
	top.Parent = world
end

print("  ✓ City entrance pillars created")

------------------------------------------------------------
-- 4. EXIT PORTAL (After collecting 50 coins)
------------------------------------------------------------
print("  Creating exit portal...")

local function createExitPortal()
	-- Portal location (far side of city)
	-- City center at Z=-450, radius 400, so far edge at Z=-850
	local portalPos = Vector3.new(
		0,
		5,
		-850 -- Far edge of city
	)

	-- Portal frame
	local portal = Instance.new("Part")
	portal.Name = "ExitPortal"
	portal.Size = Vector3.new(30, 40, 5)
	portal.CFrame = CFrame.new(portalPos)
	portal.Anchored = true
	portal.Color = Color3.fromRGB(100, 255, 100)
	portal.Material = Enum.Material.Neon
	portal.Transparency = 0.5
	portal.CanCollide = false
	portal.Parent = world

	-- Portal effect
	local portalEffect = Instance.new("ParticleEmitter")
	portalEffect.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	portalEffect.Color = ColorSequence.new(Color3.fromRGB(100, 255, 100))
	portalEffect.Size = NumberSequence.new(2)
	portalEffect.Lifetime = NumberRange.new(2)
	portalEffect.Rate = 50
	portalEffect.Speed = NumberRange.new(5)
	portalEffect.SpreadAngle = Vector2.new(180, 180)
	portalEffect.Parent = portal

	-- Portal sign
	local portalSign = Instance.new("BillboardGui")
	portalSign.Size = UDim2.new(1, 0, 0.5, 0)
	portalSign.StudsOffset = Vector3.new(0, 25, 0)
	portalSign.AlwaysOnTop = true
	portalSign.Parent = portal

	local portalText = Instance.new("TextLabel")
	portalText.Size = UDim2.new(1, 0, 1, 0)
	portalText.BackgroundTransparency = 1
	portalText.Text = "🌴 JUNGLE ZONE 🌴\n[Collect 50 coins to unlock]"
	portalText.TextColor3 = Color3.fromRGB(255, 255, 255)
	portalText.Font = Enum.Font.FredokaOne
	portalText.TextScaled = true
	portalText.TextStrokeTransparency = 0
	portalText.Parent = portalSign

	-- Portal teleport logic
	portal.Touched:Connect(function(hit)
		local character = hit.Parent
		local player = Players:GetPlayerFromCharacter(character)
		if not player then return end

		local leaderstats = player:FindFirstChild("leaderstats")
		local coins = leaderstats and leaderstats:FindFirstChild("Coins")

		if not coins or coins.Value < 50 then
			-- Not enough coins
			portalText.Text = "🌴 JUNGLE ZONE 🌴\n[Need " .. (50 - (coins and coins.Value or 0)) .. " more coins!]"
			portalText.TextColor3 = Color3.fromRGB(255, 100, 100)
			task.wait(2)
			portalText.TextColor3 = Color3.fromRGB(255, 255, 255)
			portalText.Text = "🌴 JUNGLE ZONE 🌴\n[Collect 50 coins to unlock]"
			return
		end

		-- Unlock and teleport
		local root = character:FindFirstChild("HumanoidRootPart")
		if root then
			-- Flash effect
			portalText.Text = "✅ UNLOCKED! ✅"
			portalText.TextColor3 = Color3.fromRGB(0, 255, 0)

			-- Teleport to jungle (future zone)
			task.wait(1)
			root.CFrame = CFrame.new(0, 10, -2000) -- Jungle starting position

			print("🌴 " .. player.Name .. " entered Jungle Zone!")
		end
	end)

	return portal
end

createExitPortal()

print("  ✓ Exit portal created")

print("✅ Starting Area Complete!")
print("   🏁 Start line at city entrance: Z=" .. START.SpawnPos.Z)
print("   🏙️ City starts immediately")
print("   🌴 Exit portal at far end (50 coins to unlock)")
