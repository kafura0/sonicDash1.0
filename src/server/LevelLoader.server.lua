local Workspace = game:GetService("Workspace")

-- Theme Definitions
local THEMES = {
	OpenRoad = {
		Name = "Open Road",
		RoadColor = Color3.fromRGB(60, 60, 60),
		RoadMaterial = Enum.Material.Asphalt,
		SideColor = Color3.fromRGB(34, 139, 34),
		SideMaterial = Enum.Material.Grass,
		Difficulty = 1,
	},
	Town = {
		Name = "Town",
		RoadColor = Color3.fromRGB(80, 80, 80),
		RoadMaterial = Enum.Material.Concrete,
		SideColor = Color3.fromRGB(120, 120, 120),
		SideMaterial = Enum.Material.Brick,
		Difficulty = 2,
		HasBuildings = true,
	},
	Jungle = {
		Name = "Jungle",
		RoadColor = Color3.fromRGB(34, 139, 34),
		RoadMaterial = Enum.Material.LeafyGrass,
		SideColor = Color3.fromRGB(0, 100, 0),
		SideMaterial = Enum.Material.Grass,
		Difficulty = 3,
		HasRain = true,
	},
	Desert = {
		Name = "Desert",
		RoadColor = Color3.fromRGB(238, 203, 173),
		RoadMaterial = Enum.Material.Sand,
		SideColor = Color3.fromRGB(255, 215, 0),
		SideMaterial = Enum.Material.Sand,
		Difficulty = 2,
	},
	Snow = {
		Name = "Snow",
		RoadColor = Color3.fromRGB(240, 248, 255),
		RoadMaterial = Enum.Material.Ice,
		SideColor = Color3.fromRGB(255, 255, 255),
		SideMaterial = Enum.Material.Snow,
		Difficulty = 4,
		HasSnow = true,
	},
}

-- Create map folder
if Workspace:FindFirstChild("GameLevel") then
	Workspace.GameLevel:Destroy()
end

local mapFolder = Instance.new("Folder")
mapFolder.Name = "GameLevel"
mapFolder.Parent = Workspace

-- Helper: Spawn Coin
local function SpawnCoin(position)
	local coin = Instance.new("Part")
	coin.Name = "Coin"
	coin.Size = Vector3.new(2, 2, 0.5)
	coin.Shape = Enum.PartType.Cylinder
	coin.Color = Color3.fromRGB(255, 215, 0)
	coin.Material = Enum.Material.Neon
	coin.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	coin.Anchored = true
	coin.CanCollide = false
	coin.Parent = mapFolder
	
	-- Spinning animation
	local spin = Instance.new("BodyAngularVelocity")
	spin.AngularVelocity = Vector3.new(0, 3, 0)
	spin.MaxTorque = Vector3.new(0, math.huge, 0)
	spin.Parent = coin
	
	-- Glow effect
	local sparkle = Instance.new("Sparkles")
	sparkle.SparkleColor = Color3.fromRGB(255, 215, 0)
	sparkle.Parent = coin
	
	-- Collection logic
	local debounce = false
	coin.Touched:Connect(function(hit)
		if debounce then return end
		local char = hit.Parent
		local player = game.Players:GetPlayerFromCharacter(char)
		if player then
			debounce = true
			local ls = player:FindFirstChild("leaderstats")
			if ls and ls:FindFirstChild("Coins") then
				ls.Coins.Value += 1
			end
			
			-- Particle burst
			local burst = Instance.new("ParticleEmitter")
			burst.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			burst.Color = ColorSequence.new(Color3.fromRGB(255, 215, 0))
			burst.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0)
			})
			burst.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 1)
			})
			burst.Lifetime = NumberRange.new(0.5)
			burst.Speed = NumberRange.new(10)
			burst.Rate = 100
			burst.SpreadAngle = Vector2.new(180, 180)
			burst.Parent = coin
			burst.Enabled = true
			
			-- Sound
			local sfx = Instance.new("Sound")
			sfx.SoundId = "rbxassetid://12221967"
			sfx.Volume = 0.6
			sfx.Parent = coin
			sfx:Play()
			
			-- Visual POP
			local tween = game:GetService("TweenService"):Create(
				coin,
				TweenInfo.new(0.3),
				{Size = Vector3.new(3, 3, 0.5), Transparency = 1}
			)
			tween:Play()
			
			wait(0.1)
			burst.Enabled = false
			game.Debris:AddItem(coin, 1)
		end
	end)
end

-- Helper: Generate Level Segment
local function GenerateSegment(theme, startZ, length)
	local width = 40
	
	-- Road
	local road = Instance.new("Part")
	road.Name = theme.Name .. "_Road"
	road.Size = Vector3.new(width, 5, length)
	road.CFrame = CFrame.new(0, 0, startZ - length/2)
	road.Anchored = true
	road.Color = theme.RoadColor
	road.Material = theme.RoadMaterial
	road.Parent = mapFolder
	
	-- INVISIBLE WALLS - Strong barriers
	local leftWall = Instance.new("Part")
	leftWall.Name = "LeftWall"
	leftWall.Size = Vector3.new(2, 20, length)
	leftWall.CFrame = CFrame.new(-width/2 - 1, 10, startZ - length/2)
	leftWall.Anchored = true
	leftWall.Transparency = 1
	leftWall.CanCollide = true
	leftWall.Parent = mapFolder
	
	local rightWall = Instance.new("Part")
	rightWall.Name = "RightWall"
	rightWall.Size = Vector3.new(2, 20, length)
	rightWall.CFrame = CFrame.new(width/2 + 1, 10, startZ - length/2)
	rightWall.Anchored = true
	rightWall.Transparency = 1
	rightWall.CanCollide = true
	rightWall.Parent = mapFolder
	
	-- Side barriers/decorations
	if theme.HasBuildings then
		-- Town: Buildings
		for i = 0, length, 50 do
			local building = Instance.new("Part")
			building.Size = Vector3.new(15, 30, 15)
			building.CFrame = CFrame.new(-width/2 - 10, 15, startZ - i)
			building.Anchored = true
			building.Color = theme.SideColor
			building.Material = theme.SideMaterial
			building.Parent = mapFolder
			
			local building2 = building:Clone()
			building2.CFrame = CFrame.new(width/2 + 10, 15, startZ - i)
			building2.Parent = mapFolder
		end
	else
		-- Visual side decorations (non-collision)
		local leftDecor = Instance.new("Part")
		leftDecor.Size = Vector3.new(2, 8, length)
		leftDecor.CFrame = CFrame.new(-width/2 - 1, 4, startZ - length/2)
		leftDecor.Anchored = true
		leftDecor.Transparency = 0.3
		leftDecor.CanCollide = false
		leftDecor.Color = theme.SideColor
		leftDecor.Material = theme.SideMaterial
		leftDecor.Parent = mapFolder
		
		local rightDecor = leftDecor:Clone()
		rightDecor.CFrame = CFrame.new(width/2 + 1, 4, startZ - length/2)
		rightDecor.Parent = mapFolder
	end
	
	-- Weather effects
	if theme.HasRain then
		local rainEmitter = Instance.new("ParticleEmitter")
		rainEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
		rainEmitter.Rate = 100
		rainEmitter.Lifetime = NumberRange.new(2)
		rainEmitter.Speed = NumberRange.new(20)
		rainEmitter.SpreadAngle = Vector2.new(5, 5)
		rainEmitter.Color = ColorSequence.new(Color3.fromRGB(150, 150, 255))
		rainEmitter.Size = NumberSequence.new(0.3)
		rainEmitter.Parent = road
	elseif theme.HasSnow then
		local snowEmitter = Instance.new("ParticleEmitter")
		snowEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
		snowEmitter.Rate = 50
		snowEmitter.Lifetime = NumberRange.new(5)
		snowEmitter.Speed = NumberRange.new(5)
		snowEmitter.SpreadAngle = Vector2.new(10, 10)
		snowEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
		snowEmitter.Size = NumberSequence.new(0.5)
		snowEmitter.Parent = road
	end
	
	-- Spawn collectibles
	local numCoins = math.floor(length / 30)
	for _ = 1, numCoins do
		local xPos = math.random(-width/2 + 5, width/2 - 5)
		local zPos = startZ - math.random(0, length)
		SpawnCoin(Vector3.new(xPos, 3, zPos))
	end
	
	-- Spawn boost pads (less frequent than coins)
	local numBoosts = math.floor(length / 100)
	for _ = 1, numBoosts do
		local xPos = math.random(-width/2 + 10, width/2 - 10)
		local zPos = startZ - math.random(0, length)
		SpawnBoostPad(Vector3.new(xPos, 2, zPos))
	end
	
	return road, startZ - length
end

-- Helper: Spawn Boost Pad
local function SpawnBoostPad(position)
	local pad = Instance.new("Part")
	pad.Name = "BoostPad"
	pad.Size = Vector3.new(8, 1, 8)
	pad.CFrame = CFrame.new(position)
	pad.Anchored = true
	pad.CanCollide = false
	pad.Color = Color3.fromRGB(255, 100, 0)
	pad.Material = Enum.Material.Neon
	pad.Parent = mapFolder
	
	local corner = Instance.new("CornerWedgePart")
	corner.Parent = pad
	
	-- Arrow decal pointing forward
	local arrow = Instance.new("SurfaceGui")
	arrow.Face = Enum.NormalId.Top
	arrow.Parent = pad
	
	local arrowText = Instance.new("TextLabel")
	arrowText.Size = UDim2.new(1, 0, 1, 0)
	arrowText.BackgroundTransparency = 1
	arrowText.Text = "⚡ BOOST ⚡"
	arrowText.TextColor3 = Color3.fromRGB(255, 255, 255)
	arrowText.Font = Enum.Font.GothamBold
	arrowText.TextSize = 48
	arrowText.TextStrokeTransparency = 0
	arrowText.Parent = arrow
	
	-- Pulsing glow
	local particles = Instance.new("ParticleEmitter")
	particles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particles.Color = ColorSequence.new(Color3.fromRGB(255, 150, 0))
	particles.Size = NumberSequence.new(0.5)
	particles.Lifetime = NumberRange.new(1)
	particles.Rate = 20
	particles.Speed = NumberRange.new(2)
	particles.SpreadAngle = Vector2.new(180, 0)
	particles.Parent = pad
	
	-- Touch to activate
	local cooldowns = {}
	pad.Touched:Connect(function(hit)
		local char = hit.Parent
		local player = game.Players:GetPlayerFromCharacter(char)
		if player then
			-- Cooldown check
			if cooldowns[player] then return end
			cooldowns[player] = true
			
			-- Visual flash
			pad.Transparency = 0.5
			
			-- Particle burst
			local burst = Instance.new("ParticleEmitter")
			burst.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			burst.Color = ColorSequence.new(Color3.fromRGB(255, 200, 0))
			burst.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 2),
				NumberSequenceKeypoint.new(1, 0)
			})
			burst.Lifetime = NumberRange.new(0.5)
			burst.Speed = NumberRange.new(20)
			burst.Rate = 200
			burst.SpreadAngle = Vector2.new(180, 180)
			burst.Parent = pad
			burst.Enabled = true
			
			-- Sound
			local sfx = Instance.new("Sound")
			sfx.SoundId = "rbxassetid://12222095" -- Boost sound
			sfx.Volume = 0.8
			sfx.Parent = pad
			sfx:Play()
			
			-- Notify client to apply boost
			local boostEvent = game.ReplicatedStorage:FindFirstChild("BoostActivated")
			if boostEvent then
				boostEvent:FireClient(player, 2, 3) -- 2x speed for 3 seconds
			end
			
			-- Reset after cooldown
			task.delay(0.5, function()
				burst.Enabled = false
				pad.Transparency = 0
				cooldowns[player] = nil
			end)
		end
	end)
end

-- Build the track
print("=== SONIC DASH: Building Track ===")

local currentZ = 50

-- Start Platform
local startPlatform = Instance.new("Part")
startPlatform.Name = "StartPlatform"
startPlatform.Size = Vector3.new(60, 5, 60)
startPlatform.CFrame = CFrame.new(0, 0, currentZ)
startPlatform.Anchored = true
startPlatform.Color = Color3.fromRGB(50, 200, 50)
startPlatform.Material = Enum.Material.Neon
startPlatform.Parent = mapFolder

-- Spawn location
local spawn = Instance.new("SpawnLocation")
spawn.Size = Vector3.new(10, 1, 10)
spawn.CFrame = CFrame.new(0, 50, currentZ) -- High in the sky for dramatic landing
spawn.Anchored = true
spawn.CanCollide = false
spawn.Transparency = 1
spawn.Duration = 0
spawn.Parent = mapFolder

currentZ -= 60

-- Generate themed segments
local _, newZ1 = GenerateSegment(THEMES.OpenRoad, currentZ, 200)
local _, newZ2 = GenerateSegment(THEMES.Town, newZ1, 250)
local _, newZ3 = GenerateSegment(THEMES.Jungle, newZ2, 300)
local _, newZ4 = GenerateSegment(THEMES.Desert, newZ3, 250)
local finishZ = GenerateSegment(THEMES.Snow, newZ4, 200)

-- Finish Line
local finish = Instance.new("Part")
finish.Name = "FinishLine"
finish.Size = Vector3.new(40, 10, 5)
finish.CFrame = CFrame.new(0, 5, finishZ - 100)
finish.Anchored = true
finish.Material = Enum.Material.SmoothPlastic

-- Checkered pattern using decal or texture
local surfaceGui = Instance.new("SurfaceGui")
surfaceGui.Face = Enum.NormalId.Front
surfaceGui.Parent = finish

local frame = Instance.new("Frame")
frame.Size = UDim2.new(1, 0, 1, 0)
frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
frame.Parent = surfaceGui

-- Create checkered pattern
for i = 0, 4 do
	for j = 0, 4 do
		if (i + j) % 2 == 0 then
			local square = Instance.new("Frame")
			square.Size = UDim2.new(0.2, 0, 0.2, 0)
			square.Position = UDim2.new(i * 0.2, 0, j * 0.2, 0)
			square.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			square.BorderSizePixel = 0
			square.Parent = frame
		end
	end
end

finish.Parent = mapFolder

-- Finish line trigger
finish.Touched:Connect(function(hit)
	local char = hit.Parent
	local player = game.Players:GetPlayerFromCharacter(char)
	if player then
		print(player.Name .. " finished the race!")
		-- You can add timer logic, teleport to lobby, etc.
	end
end)

print("=== SONIC DASH: Track Complete! ===")
print("Total segments: 5 themed zones")
print("Start: Dramatic sky spawn at Z=" .. currentZ)
print("Finish: Z=" .. (finishZ - 100))
