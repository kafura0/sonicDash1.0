--[[
	MAGNET SYSTEM
	Rare magnet powerup that attracts nearby coins
	Asset ID: 12083372626
	Spawns randomly in zones, not on path
]]

local Workspace = game:GetService("Workspace")
local InsertService = game:GetService("InsertService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

print("🧲 Loading Magnet System...")

local world = Workspace:WaitForChild("World")

------------------------------------------------------------
-- CONFIGURATION
------------------------------------------------------------
local MAGNET_ASSET_ID = 12083372626
local MAGNET_RANGE = 50 -- Range to attract coins
local MAGNET_DURATION = 8 -- Seconds
local RESPAWN_TIME_MIN = 30 -- Minimum seconds before respawn
local RESPAWN_TIME_MAX = 60 -- Maximum seconds before respawn

-- Zone configurations (off-path positions)
local ZONES = {
	{StartZ = 0, Length = 2000, Name = "City"},
	{StartZ = -2500, Length = 2000, Name = "Jungle"},
	{StartZ = -5000, Length = 2000, Name = "Desert"},
	{StartZ = -7500, Length = 2000, Name = "Snow"},
	{StartZ = -10000, Length = 2000, Name = "Cyber"},
}

------------------------------------------------------------
-- REMOTE EVENT
------------------------------------------------------------
if not ReplicatedStorage:FindFirstChild("MagnetActivated") then
	local ev = Instance.new("RemoteEvent")
	ev.Name = "MagnetActivated"
	ev.Parent = ReplicatedStorage
end

local magnetActivated = ReplicatedStorage.MagnetActivated

------------------------------------------------------------
-- ACTIVE MAGNETS TRACKING
------------------------------------------------------------
local activeMagnets = {}

------------------------------------------------------------
-- HELPER: Get Random Off-Path Position in Zone
------------------------------------------------------------
local function getRandomMagnetPosition(zone)
	local zPos = zone.StartZ - math.random(100, zone.Length - 100)

	-- TEMP: Put RIGHT ON THE PATH for testing
	local xPos = 0 -- Center of road

	-- Very visible height
	local yPos = 8

	print("🧲 Magnet position: " .. tostring(Vector3.new(xPos, yPos, zPos)))
	return Vector3.new(xPos, yPos, zPos)
end

------------------------------------------------------------
-- HELPER: Create Magnet
------------------------------------------------------------
local function createMagnet(position, zoneName)
	local magnetRoot

	-- ALWAYS use fallback for now (asset loading can be slow)
	magnetRoot = Instance.new("Part")
	magnetRoot.Size = Vector3.new(6, 6, 6)
	magnetRoot.Shape = Enum.PartType.Ball
	magnetRoot.Color = Color3.fromRGB(200, 0, 255)
	magnetRoot.Material = Enum.Material.Neon

	print("🧲 Created magnet fallback part")

	magnetRoot.Name = "MagnetPowerup"
	magnetRoot.CFrame = CFrame.new(position)
	magnetRoot.Parent = world

	-- Make all parts non-collidable and anchored
	for _, part in pairs(magnetRoot:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.CanCollide = false
			part.Material = Enum.Material.Neon
			part.Color = Color3.fromRGB(200, 0, 255)
		end
	end

	-- Glow effect (BRIGHTER and BIGGER)
	local glow = Instance.new("PointLight")
	glow.Color = Color3.fromRGB(200, 0, 255)
	glow.Brightness = 5
	glow.Range = 60
	if magnetRoot:IsA("Model") then
		glow.Parent = magnetRoot.PrimaryPart or magnetRoot:FindFirstChildWhichIsA("BasePart")
	else
		glow.Parent = magnetRoot
	end

	-- Particle beam shooting up (makes it visible from far away)
	local beamPart = Instance.new("Part")
	beamPart.Size = Vector3.new(1, 50, 1)
	beamPart.CFrame = CFrame.new(position + Vector3.new(0, 25, 0))
	beamPart.Anchored = true
	beamPart.CanCollide = false
	beamPart.Transparency = 0.7
	beamPart.Color = Color3.fromRGB(200, 0, 255)
	beamPart.Material = Enum.Material.Neon
	beamPart.Parent = magnetRoot

	-- Particles
	local particles = Instance.new("ParticleEmitter")
	particles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particles.Color = ColorSequence.new(Color3.fromRGB(200, 0, 255))
	particles.Size = NumberSequence.new(2)
	particles.Lifetime = NumberRange.new(2)
	particles.Rate = 30
	particles.Speed = NumberRange.new(5)
	particles.SpreadAngle = Vector2.new(180, 180)
	if magnetRoot:IsA("Model") then
		particles.Parent = magnetRoot.PrimaryPart or magnetRoot:FindFirstChildWhichIsA("BasePart")
	else
		particles.Parent = magnetRoot
	end

	-- Billboard label
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.new(10, 0, 4, 0)
	billboard.StudsOffset = Vector3.new(0, 8, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = magnetRoot

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = "🧲 MAGNET\n(10 COINS!)"
	label.TextColor3 = Color3.fromRGB(255, 0, 255)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextStrokeTransparency = 0
	label.Parent = billboard

	-- Floating animation
	task.spawn(function()
		local startY = position.Y
		while magnetRoot.Parent do
			local newY = startY + math.sin(tick() * 2) * 2
			magnetRoot:PivotTo(CFrame.new(position.X, newY, position.Z))
			task.wait()
		end
	end)

	-- Trigger zone
	local trigger = Instance.new("Part")
	trigger.Size = Vector3.new(8, 8, 8)
	trigger.CFrame = CFrame.new(position)
	trigger.Anchored = true
	trigger.Transparency = 1
	trigger.CanCollide = false
	trigger.Parent = magnetRoot

	-- Collection handler
	local collected = false
	trigger.Touched:Connect(function(hit)
		if collected then return end

		local character = hit.Parent
		local player = Players:GetPlayerFromCharacter(character)
		if not player then return end

		collected = true

		-- Notify client to activate magnet effect
		magnetActivated:FireClient(player, MAGNET_RANGE, MAGNET_DURATION)

		-- Collect nearby coins (server-side)
		local coinsCollected = 0
		for _, obj in pairs(workspace:GetDescendants()) do
			if obj.Name == "Coin" and obj:IsA("BasePart") and coinsCollected < 10 then
				local distance = (obj.Position - position).Magnitude

				if distance <= MAGNET_RANGE then
					-- Tween coin to player
					local root = character:FindFirstChild("HumanoidRootPart")
					if root then
						local tween = TweenService:Create(
							obj,
							TweenInfo.new(0.3),
							{CFrame = root.CFrame}
						)
						tween:Play()

						-- Give coin value
						task.delay(0.3, function()
							local leaderstats = player:FindFirstChild("leaderstats")
							if leaderstats and leaderstats:FindFirstChild("Coins") then
								local multiplier = player:GetAttribute("CoinMultiplier") or 1
								leaderstats.Coins.Value += math.floor(1 * multiplier)
							end

							-- Hide coin temporarily
							obj.Transparency = 1
							task.wait(5)
							if obj.Parent then
								obj.Transparency = 0
							end
						end)

						coinsCollected += 1
					end
				end
			end
		end

		print("🧲 " .. player.Name .. " collected magnet in " .. zoneName .. " (" .. coinsCollected .. " coins)")

		-- Remove magnet
		activeMagnets[zoneName] = nil
		magnetRoot:Destroy()

		-- Schedule respawn
		local respawnDelay = math.random(RESPAWN_TIME_MIN, RESPAWN_TIME_MAX)
		task.delay(respawnDelay, function()
			spawnMagnetInZone(zoneName)
		end)
	end)

	return magnetRoot
end

------------------------------------------------------------
-- HELPER: Spawn Magnet in Zone
------------------------------------------------------------
function spawnMagnetInZone(zoneName)
	-- Find zone config
	local zoneConfig
	for _, zone in ipairs(ZONES) do
		if zone.Name == zoneName then
			zoneConfig = zone
			break
		end
	end

	if not zoneConfig then return end

	-- Don't spawn if one already exists
	if activeMagnets[zoneName] then return end

	-- Random position
	local position = getRandomMagnetPosition(zoneConfig)

	-- Create magnet
	local magnet = createMagnet(position, zoneName)
	activeMagnets[zoneName] = magnet

	print("🧲 Magnet spawned in " .. zoneName .. " at " .. tostring(position))
end

------------------------------------------------------------
-- INITIAL SPAWN
------------------------------------------------------------
task.wait(3) -- Wait for world to load

print("🧲 Starting magnet spawn...")

-- Spawn initial magnets - GUARANTEED in ALL zones for testing
for i, zone in ipairs(ZONES) do
	print("🧲 Attempting to spawn magnet in " .. zone.Name)
	spawnMagnetInZone(zone.Name)
	task.wait(0.5) -- Delay between spawns
end

print("✅ Magnet System Ready - " .. #activeMagnets .. " magnets spawned")

-- Debug: Print all active magnets
for zoneName, magnet in pairs(activeMagnets) do
	if magnet and magnet.Parent then
		print("  ✓ " .. zoneName .. ": " .. tostring(magnet:GetPivot().Position))
	end
end
