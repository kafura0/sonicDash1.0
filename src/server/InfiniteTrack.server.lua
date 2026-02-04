-- THIS SCRIPT IS DISABLED - Using CircularTrack.server.lua instead
-- The circular track system creates a race loop with buildings

print("InfiniteTrack disabled - using CircularTrack system")
return
local TOWN_BUILDINGS = {
	277678404,
	16422242250,
	18408766607
}

-- Theme Definitions with enhanced visuals
-- REORDERED: Town is now first!
local THEMES = {
	{
		Name = "Town",
		RoadColor = Color3.fromRGB(80, 80, 80),
		RoadMaterial = Enum.Material.Concrete,
		SideColor = Color3.fromRGB(120, 120, 120),
		SideMaterial = Enum.Material.Brick,
		Difficulty = 2,
		HasBuildings = true,
	},
	{
		Name = "Open Road",
		RoadColor = Color3.fromRGB(50, 50, 50),
		RoadMaterial = Enum.Material.Asphalt,
		SideColor = Color3.fromRGB(34, 139, 34),
		SideMaterial = Enum.Material.Grass,
		Difficulty = 1,
		HasRoadMarkers = true,
	},
	{
		Name = "Jungle",
		RoadColor = Color3.fromRGB(40, 70, 30),
		RoadMaterial = Enum.Material.LeafyGrass,
		SideColor = Color3.fromRGB(0, 100, 0),
		SideMaterial = Enum.Material.Grass,
		Difficulty = 3,
		HasRain = true,
		HasTrees = true,
		HasVines = true,
	},
	{
		Name = "Desert",
		RoadColor = Color3.fromRGB(210, 180, 140),
		RoadMaterial = Enum.Material.Sand,
		SideColor = Color3.fromRGB(238, 203, 173),
		SideMaterial = Enum.Material.Sand,
		Difficulty = 2,
		HasDunes = true,
		HasCactus = true,
	},
	{
		Name = "Snow",
		RoadColor = Color3.fromRGB(230, 240, 250),
		RoadMaterial = Enum.Material.Ice,
		SideColor = Color3.fromRGB(255, 255, 255),
		SideMaterial = Enum.Material.Snow,
		Difficulty = 4,
		HasSnow = true,
		HasIcicles = true,
		HasSnowbanks = true,
	},
}

local InfiniteTrack = {}
InfiniteTrack.Chunks = {}
InfiniteTrack.CurrentZ = 0
InfiniteTrack.ChunkCounter = 0

function InfiniteTrack.Initialize()
	-- Create spawn platform with START LINE
	local spawnPlatform = Instance.new("Part")
	spawnPlatform.Name = "SpawnLocation"
	spawnPlatform.Size = Vector3.new(40, 5, 50)
	spawnPlatform.CFrame = CFrame.new(0, 0, 25)
	spawnPlatform.Anchored = true
	spawnPlatform.Color = Color3.fromRGB(50, 200, 50)
	spawnPlatform.Material = Enum.Material.Neon
	spawnPlatform.Parent = Workspace
	
	-- START LINE banner
	local startLine = Instance.new("Part")
	startLine.Name = "StartLine"
	startLine.Size = Vector3.new(40, 12, 2)
	startLine.CFrame = CFrame.new(0, 6, 0)
	startLine.Anchored = true
	startLine.Material = Enum.Material.SmoothPlastic
	startLine.Parent = Workspace
	
	local startGui = Instance.new("SurfaceGui")
	startGui.Face = Enum.NormalId.Front
	startGui.Parent = startLine
	
	local startText = Instance.new("TextLabel")
	startText.Size = UDim2.new(1, 0, 1, 0)
	startText.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
	startText.Text = "⚡ START ⚡"
	startText.TextColor3 = Color3.fromRGB(255, 255, 255)
	startText.Font = Enum.Font.FredokaOne
	startText.TextScaled = true
	startText.Parent = startGui
	
	local spawn = Instance.new("SpawnLocation")
	spawn.CFrame = CFrame.new(0, 8, 0)
	spawn.Size = Vector3.new(10, 1, 10)
	spawn.Anchored = true
	spawn.CanCollide = false
	spawn.Transparency = 1
	spawn.Parent = Workspace
	
	-- Create initial chunks
	for i = 1, CHUNKS_AHEAD do
		local themeIndex = ((i - 1) % #THEMES) + 1
		local chunk = InfiniteTrack.CreateChunk(THEMES[themeIndex], InfiniteTrack.CurrentZ)
		table.insert(InfiniteTrack.Chunks, chunk)
		InfiniteTrack.CurrentZ = chunk.EndZ
		
		-- Add FINISH banner every 3rd chunk (after full cycle)
		if i % (CHUNKS_AHEAD) == 0 then
			local finishLine = Instance.new("Part")
			finishLine.Name = "FinishLine"
			finishLine.Size = Vector3.new(40, 12, 2)
			finishLine.CFrame = CFrame.new(0, 6, chunk.EndZ + 10)
			finishLine.Anchored = true
			finishLine.Material = Enum.Material.SmoothPlastic
			finishLine.Parent = Workspace
			
			local finishGui = Instance.new("SurfaceGui")
			finishGui.Face = Enum.NormalId.Front
			finishGui.Parent = finishLine
			
			-- Checkered pattern background
			local finishBg = Instance.new("Frame")
			finishBg.Size = UDim2.new(1, 0, 1, 0)
			finishBg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			finishBg.Parent = finishGui
			
			for x = 0, 4 do
				for y = 0, 4 do
					if (x + y) % 2 == 0 then
						local square = Instance.new("Frame")
						square.Size = UDim2.new(0.2, 0, 0.2, 0)
						square.Position = UDim2.new(x * 0.2, 0, y * 0.2, 0)
						square.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
						square.BorderSizePixel = 0
						square.Parent = finishBg
					end
				end
			end
			
			local finishText = Instance.new("TextLabel")
			finishText.Size = UDim2.new(1, 0, 0.3, 0)
			finishText.Position = UDim2.new(0, 0, 0.35, 0)
			finishText.BackgroundTransparency = 1
			finishText.Text = "🏁 FINISH 🏁"
			finishText.TextColor3 = Color3.fromRGB(255, 215, 0)
			finishText.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
			finishText.TextStrokeTransparency = 0
			finishText.Font = Enum.Font.FredokaOne
			finishText.TextScaled = true
			finishText.Parent = finishBg
		end
	end
	
	print("=== INFINITE TRACK INITIALIZED ===")
	print("Chunks:", #InfiniteTrack.Chunks)
	print("Chunk Length:", CHUNK_LENGTH, "studs")
	print("Starting Z:", 0, "Current Z:", InfiniteTrack.CurrentZ)
end

-- Load shared functions
local function SpawnCoin(position, parent)
	local coin = Instance.new("Part")
	coin.Name = "Coin"
	coin.Size = Vector3.new(2, 2, 0.5)
	coin.Shape = Enum.PartType.Cylinder
	coin.Color = Color3.fromRGB(255, 215, 0)
	coin.Material = Enum.Material.Neon
	coin.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	coin.Anchored = true
	coin.CanCollide = false
	coin.Parent = parent
	
	local sparkle = Instance.new("Sparkles")
	sparkle.SparkleColor = Color3.fromRGB(255, 215, 0)
	sparkle.Parent = coin
	
	-- Collection is handled by existing LevelLoader script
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
			
			local sfx = Instance.new("Sound")
			sfx.SoundId = "rbxassetid://12221967"
			sfx.Volume = 0.6
			sfx.Parent = coin
			sfx:Play()
			
			coin.Transparency = 1
			game.Debris:AddItem(coin, 1)
		end
	end)
end

local function SpawnMagnet(position, parent)
	local magnet = Instance.new("Part")
	magnet.Name = "MagnetPowerup"
	magnet.Size = Vector3.new(3, 3, 3)
	magnet.Shape = Enum.PartType.Ball
	magnet.Color = Color3.fromRGB(200, 0, 255)
	magnet.Material = Enum.Material.Neon
	magnet.CFrame = CFrame.new(position)
	magnet.Anchored = true
	magnet.CanCollide = false
	magnet.Parent = parent
	
	-- Floating animation
	local float = Instance.new("BodyPosition")
	float.Position = position + Vector3.new(0, math.sin(tick()) * 0.5, 0)
	float.MaxForce = Vector3.new(0, math.huge, 0)
	float.Parent = magnet
	
	-- Particles
	local particles = Instance.new("ParticleEmitter")
	particles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particles.Color = ColorSequence.new(Color3.fromRGB(200, 0, 255))
	particles.Size = NumberSequence.new(0.5)
	particles.Lifetime = NumberRange.new(1)
	particles.Rate = 30
	particles.Speed = NumberRange.new(3)
	particles.Parent = magnet
	
	-- Collection
	local debounce = false
	magnet.Touched:Connect(function(hit)
		if debounce then return end
		local char = hit.Parent
		local player = game.Players:GetPlayerFromCharacter(char)
		if player then
			debounce = true
			
			-- Notify client
			local magnetEvent = game.ReplicatedStorage:FindFirstChild("MagnetActivated")
			if magnetEvent then
				magnetEvent:FireClient(player, 10, 8) -- Duration: 8 seconds
			end
			
			-- Sound
			local sfx = Instance.new("Sound")
			sfx.SoundId = "rbxassetid://12222030"
			sfx.Volume = 0.7
			sfx.Parent = magnet
			sfx:Play()
			
			magnet.Transparency = 1
			game.Debris:AddItem(magnet, 1)
		end
	end)
end

function InfiniteTrack.CreateChunk(theme, startZ)
	local chunkFolder = Instance.new("Folder")
	chunkFolder.Name = "Chunk_" .. InfiniteTrack.ChunkCounter
	InfiniteTrack.ChunkCounter += 1
	
	local width = 40
	local length = CHUNK_LENGTH
	
	-- Road
	local road = Instance.new("Part")
	road.Name = theme.Name .. "_Road"
	road.Size = Vector3.new(width, 5, length)
	road.CFrame = CFrame.new(0, 0, startZ - length/2)
	road.Anchored = true
	road.Color = theme.RoadColor
	road.Material = theme.RoadMaterial
	road.Parent = chunkFolder
	
	-- Invisible walls
	local leftWall = Instance.new("Part")
	leftWall.Size = Vector3.new(2, 20, length)
	leftWall.CFrame = CFrame.new(-width/2 - 1, 10, startZ - length/2)
	leftWall.Anchored = true
	leftWall.Transparency = 1
	leftWall.CanCollide = true
	leftWall.Parent = chunkFolder
	
	local rightWall = leftWall:Clone()
	rightWall.CFrame = CFrame.new(width/2 + 1, 10, startZ - length/2)
	rightWall.Parent = chunkFolder
	
	-- Theme-specific decorations
	if theme.HasTrees then
		-- Jungle: Dense trees and vines
		for i = 0, length, 30 do
			-- Left side trees
			local tree = Instance.new("Part")
			tree.Size = Vector3.new(4, 20, 4)
			tree.CFrame = CFrame.new(-width/2 - 8, 10, startZ - i)
			tree.Anchored = true
			tree.Color = Color3.fromRGB(101, 67, 33)
			tree.Material = Enum.Material.Wood
			tree.Parent = chunkFolder
			
			local leaves = Instance.new("Part")
			leaves.Size = Vector3.new(10, 10, 10)
			leaves.Shape = Enum.PartType.Ball
			leaves.CFrame = CFrame.new(-width/2 - 8, 22, startZ - i)
			leaves.Anchored = true
			leaves.Color = Color3.fromRGB(0, 150, 0)
			leaves.Material = Enum.Material.Grass
			leaves.Parent = chunkFolder
			
			-- Right side
			local tree2 = tree:Clone()
			tree2.CFrame = CFrame.new(width/2 + 8, 10, startZ - i)
			tree2.Parent = chunkFolder
			
			local leaves2 = leaves:Clone()
			leaves2.CFrame = CFrame.new(width/2 + 8, 22, startZ - i)
			leaves2.Parent = chunkFolder
		end
		
		-- Additional foliage
		for i = 0, length, 50 do
			local bush = Instance.new("Part")
			bush.Size = Vector3.new(5, 3, 5)
			bush.CFrame = CFrame.new(math.random(-width/2 + 15, -width/2 + 18), 1.5, startZ - i)
			bush.Anchored = true
			bush.Color = Color3.fromRGB(34, 139, 34)
			bush.Material = Enum.Material.Grass
			bush.Parent = chunkFolder
		end
	end
	
	if theme.HasDunes then
		-- Desert: Large sand dunes
		for i = 0, length, 80 do
			local dune = Instance.new("Part")
			dune.Size = Vector3.new(25, 12, 25)
			dune.CFrame = CFrame.new(-width/2 - 20, 0, startZ - i) * CFrame.Angles(0, 0, math.rad(15))
			dune.Anchored = true
			dune.Color = theme.SideColor
			dune.Material = Enum.Material.Sand
			dune.CanCollide = false
			dune.Parent = chunkFolder
			
			local dune2 = dune:Clone()
			dune2.CFrame = CFrame.new(width/2 + 20, 0, startZ - i - 40) * CFrame.Angles(0, 0, math.rad(-15))
			dune2.Parent = chunkFolder
		end
		
		-- Cactus
		if theme.HasCactus then
			for i = 0, length, 100 do
				local cactus = Instance.new("Part")
				cactus.Size = Vector3.new(3, 8, 3)
				cactus.CFrame = CFrame.new(math.random(-width/2 - 15, -width/2 - 10), 4, startZ - i)
				cactus.Anchored = true
				cactus.Color = Color3.fromRGB(0, 128, 0)
				cactus.Material = Enum.Material.SmoothPlastic
				cactus.Parent = chunkFolder
			end
		end
	end
	
	if theme.HasSnowbanks then
		-- Snow: Snowbanks and icicles
		for i = 0, length, 40 do
			local snowbank = Instance.new("Part")
			snowbank.Size = Vector3.new(8, 4, 8)
			snowbank.CFrame = CFrame.new(-width/2 - 6, 2, startZ - i)
			snowbank.Anchored = true
			snowbank.Color = Color3.fromRGB(255, 255, 255)
			snowbank.Material = Enum.Material.Snow
			snowbank.CanCollide = false
			snowbank.Parent = chunkFolder
			
			local snowbank2 = snowbank:Clone()
			snowbank2.CFrame = CFrame.new(width/2 + 6, 2, startZ - i - 20)
			snowbank2.Parent = chunkFolder
		end
	end
	
	if theme.HasIcicles then
		-- Hanging icicles (visual only)
		for i = 0, length, 60 do
			local icicle = Instance.new("Part")
			icicle.Size = Vector3.new(1, 6, 1)
			icicle.Shape = Enum.PartType.Cylinder
			icicle.CFrame = CFrame.new(-width/2 - 2, 12, startZ - i) * CFrame.Angles(0, 0, math.rad(90))
			icicle.Anchored = true
			icicle.Color = Color3.fromRGB(200, 230, 255)
			icicle.Material = Enum.Material.Ice
			icicle.Transparency = 0.3
			icicle.CanCollide = false
			icicle.Parent = chunkFolder
		end
	end
	
	if theme.HasBuildings then
		-- Town: Real Roblox building models
		local buildingsSpawned = 0
		for i = 0, length, 80 do
			-- Random building from asset list
			local assetId = TOWN_BUILDINGS[math.random(1, #TOWN_BUILDINGS)]
			
			-- Left side
			local success, building = pcall(function()
				return InsertService:LoadAsset(assetId)
			end)
			
			if success and building then
				-- Get the model (usually first child)
				local model = building:GetChildren()[1]
				if model then
					model.Parent = chunkFolder
					
					-- Position the building
					local modelSize = model:GetExtents()
					model:PivotTo(CFrame.new(-width/2 - 25, 0, startZ - i))
					
					-- Anchor all parts
					for _, part in pairs(model:GetDescendants()) do
						if part:IsA("BasePart") then
							part.Anchored = true
						end
					end
					
					buildingsSpawned += 1
				end
				building:Destroy()
			end
			
			-- Right side (offset)
			if i % 160 == 0 then -- Less frequent on right
				local success2, building2 = pcall(function()
					return InsertService:LoadAsset(TOWN_BUILDINGS[math.random(1, #TOWN_BUILDINGS)])
				end)
				
				if success2 and building2 then
					local model2 = building2:GetChildren()[1]
					if model2 then
						model2.Parent = chunkFolder
						local modelSize2 = model2:GetExtents()
						model2:PivotTo(CFrame.new(width/2 + 25, 0, startZ - i - 40))
						
						for _, part in pairs(model2:GetDescendants()) do
							if part:IsA("BasePart") then
								part.Anchored = true
							end
						end
						
						buildingsSpawned += 1
					end
					building2:Destroy()
				end
			end
		end
		
		print("Town chunk: Spawned", buildingsSpawned, "buildings")
	end
	
	if theme.HasRoadMarkers then
		-- Open Road: Road markers
		for i = 0, length, 40 do
			local marker = Instance.new("Part")
			marker.Size = Vector3.new(2, 5, 2)
			marker.CFrame = CFrame.new(-width/2 - 3, 2.5, startZ - i)
			marker.Anchored = true
			marker.Color = Color3.fromRGB(255, 255, 0)
			marker.Material = Enum.Material.Neon
			marker.Parent = chunkFolder
			
			local marker2 = marker:Clone()
			marker2.CFrame = CFrame.new(width/2 + 3, 2.5, startZ - i)
			marker2.Parent = chunkFolder
		end
	end
	
	-- Weather
	if theme.HasRain then
		local rain = Instance.new("ParticleEmitter")
		rain.Texture = "rbxasset://textures/particles/smoke_main.dds"
		rain.Rate = 100
		rain.Lifetime = NumberRange.new(2)
		rain.Speed = NumberRange.new(20)
		rain.Color = ColorSequence.new(Color3.fromRGB(150, 150, 255))
		rain.Size = NumberSequence.new(0.3)
		rain.Parent = road
	elseif theme.HasSnow then
		local snow = Instance.new("ParticleEmitter")
		snow.Texture = "rbxasset://textures/particles/smoke_main.dds"
		snow.Rate = 50
		snow.Lifetime = NumberRange.new(5)
		snow.Speed = NumberRange.new(5)
		snow.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
		snow.Size = NumberSequence.new(0.5)
		snow.Parent = road
	end
	
	-- Coins
	local numCoins = math.floor(length / 30)
	for _ = 1, numCoins do
		local xPos = math.random(-width/2 + 5, width/2 - 5)
		local zPos = startZ - math.random(0, length)
		SpawnCoin(Vector3.new(xPos, 3, zPos), chunkFolder)
	end
	
	-- Magnets (rare)
	if math.random() < 0.3 then
		local xPos = math.random(-width/2 + 10, width/2 - 10)
		local zPos = startZ - math.random(0, length)
		SpawnMagnet(Vector3.new(xPos, 5, zPos), chunkFolder)
	end
	
	chunkFolder.Parent = Workspace
	
	return {
		Folder = chunkFolder,
		StartZ = startZ,
		EndZ = startZ - length,
		Theme = theme
	}
end

function InfiniteTrack.Initialize()
	-- Create initial chunks
	for i = 1, CHUNKS_AHEAD do
		local themeIndex = ((i - 1) % #THEMES) + 1
		local chunk = InfiniteTrack.CreateChunk(THEMES[themeIndex], InfiniteTrack.CurrentZ)
		table.insert(InfiniteTrack.Chunks, chunk)
		InfiniteTrack.CurrentZ = chunk.EndZ
	end
	
	print("=== INFINITE TRACK INITIALIZED ===")
	print("Chunks:", #InfiniteTrack.Chunks)
end

function InfiniteTrack.UpdateChunks(playerZ)
	-- Remove old chunks
	for i = #InfiniteTrack.Chunks, 1, -1 do
		local chunk = InfiniteTrack.Chunks[i]
		if playerZ - chunk.StartZ > DESPAWN_DISTANCE then
			chunk.Folder:Destroy()
			table.remove(InfiniteTrack.Chunks, i)
			print("Despawned chunk at", chunk.StartZ)
		end
	end
	
	-- Add new chunks ahead
	local furthestChunk = InfiniteTrack.Chunks[#InfiniteTrack.Chunks]
	if furthestChunk and (playerZ - furthestChunk.EndZ) < (CHUNK_LENGTH * CHUNKS_AHEAD) then
		local themeIndex = ((#InfiniteTrack.Chunks) % #THEMES) + 1
		local newChunk = InfiniteTrack.CreateChunk(THEMES[themeIndex], InfiniteTrack.CurrentZ)
		table.insert(InfiniteTrack.Chunks, newChunk)
		InfiniteTrack.CurrentZ = newChunk.EndZ
		print("Spawned new chunk:", THEMES[themeIndex].Name, "at Z:", newChunk.StartZ)
	end
end

-- Create RemoteEvent for magnet
local magnetEvent = Instance.new("RemoteEvent")
magnetEvent.Name = "MagnetActivated"
magnetEvent.Parent = game.ReplicatedStorage

InfiniteTrack.Initialize()

-- Track player and update chunks
RunService.Heartbeat:Connect(function()
	for _, player in pairs(game.Players:GetPlayers()) do
		local char = player.Character
		if char then
			local root = char:FindFirstChild("HumanoidRootPart")
			if root then
				InfiniteTrack.UpdateChunks(root.Position.Z)
			end
		end
	end
end)

return InfiniteTrack
