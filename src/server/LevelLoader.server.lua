local Workspace = game:GetService("Workspace")

local LevelLoader = {}

-- Create a folder for the map
if Workspace:FindFirstChild("CurrentLevel") then
	Workspace.CurrentLevel:Destroy()
end

local mapFolder = Instance.new("Folder")
mapFolder.Name = "CurrentLevel"
mapFolder.Parent = Workspace

print("SonicDash: Level Loader Initialized")


function LevelLoader.CreateTrack()
	-- 1. Starting Platform
	local startPlatform = Instance.new("Part")
	startPlatform.Name = "StartPlatform"
	startPlatform.Size = Vector3.new(50, 5, 100)
	startPlatform.Position = Vector3.new(0, 0, 0)
	startPlatform.Anchored = true
	startPlatform.Color = Color3.fromRGB(0, 150, 0) -- Grass Green
	startPlatform.Material = Enum.Material.Grass
	startPlatform.Parent = mapFolder
	
	-- Spawn Point
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "SpawnLocation"
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.Position = startPlatform.Position + Vector3.new(0, 3, 0)
	spawn.Anchored = true
	spawn.CanCollide = false
	spawn.Transparency = 1
	spawn.Parent = mapFolder

	print("SonicDash: Track Generated at 0,0,0")
	
	-- 2. Long Straight Road
	local road = Instance.new("Part")
	road.Name = "StraightRoad"
	road.Size = Vector3.new(40, 5, 500)
	road.Position = Vector3.new(0, 0, -300) -- Connects to start
	road.Anchored = true
	road.Color = Color3.fromRGB(80, 80, 80) -- Asphalt
	road.Material = Enum.Material.Concrete
	road.Parent = mapFolder
	
	-- 5. Helper for Fences/Walls
	local function CreateBarrier(cf, size, isVisible)
		local part = Instance.new("Part")
		part.Name = isVisible and "Fence" or "InvisibleWall"
		part.Size = size
		part.CFrame = cf
		part.Anchored = true
		if isVisible then
			part.Color = Color3.fromRGB(200, 200, 200)
			part.Material = Enum.Material.Metal
		else
			part.Transparency = 1
			part.CanCollide = true
		end
		part.Parent = mapFolder
	end

	-- Road Barriers (Left/Right)
	local roadLength = 500
	local roadWidth = 40
	local wallHeight = 10
	local wallThick = 2
	
	-- Left Wall (Invisible)
	CreateBarrier(CFrame.new(-roadWidth/2 - wallThick/2, wallHeight/2, -roadLength/2 - 50) * CFrame.Angles(0,0,0), Vector3.new(wallThick, wallHeight, roadLength), false)
	-- Right Wall (Invisible)
	CreateBarrier(CFrame.new(roadWidth/2 + wallThick/2, wallHeight/2, -roadLength/2 - 50), Vector3.new(wallThick, wallHeight, roadLength), false)
	
	-- Visual Fences (Small pillars/rails)
	for i = 0, roadLength, 20 do
		local zPos = -i - 50
		-- Left Fence Post
		CreateBarrier(CFrame.new(-roadWidth/2, 2, zPos), Vector3.new(1, 4, 1), true)
		-- Right Fence Post
		CreateBarrier(CFrame.new(roadWidth/2, 2, zPos), Vector3.new(1, 4, 1), true)
	end
	
	-- 3. Ramp (Slope)
	local ramp = Instance.new("Part")
	ramp.Name = "Slope"
	ramp.Size = Vector3.new(40, 5, 120)
	ramp.CFrame = CFrame.new(0, 15, -600) * CFrame.Angles(math.rad(15), 0, 0) -- 15 degree slope
	ramp.Anchored = true
	ramp.Color = Color3.fromRGB(200, 100, 50)
	ramp.Parent = mapFolder
	
	-- 4. Upper Platform
	local upper = Instance.new("Part")
	upper.Name = "UpperPlatform"
	upper.Size = Vector3.new(50, 5, 200)
	upper.CFrame = CFrame.new(0, 30, -750) 
	upper.Anchored = true
	upper.Color = Color3.fromRGB(100, 200, 255) -- Ice/Sky
	upper.Parent = mapFolder
end

LevelLoader.CreateTrack()

return LevelLoader
