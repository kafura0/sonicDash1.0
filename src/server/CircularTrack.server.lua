local Workspace = game:GetService("Workspace")
local InsertService = game:GetService("InsertService")

-- Building Asset IDs for Town theme (more variety)
local TOWN_BUILDINGS = {
	277678404,      -- Original buildings
	16422242250,
	18408766607,
	-- Add more variety with simple buildings if assets fail
}

-- Circular Track Configuration
local TRACK_RADIUS = 500 -- Radius of the circular track
local TRACK_WIDTH = 40
local SEGMENTS = 24 -- Number of segments in the circle (more = smoother)
local BUILDINGS_PER_SEGMENT = 2

-- Clear old tracks entirely to ensure this is the ONLY path
for _, folderName in ipairs({"CircularTrack", "InfiniteTrackChunks", "GameLevel"}) do
	if Workspace:FindFirstChild(folderName) then
		Workspace[folderName]:Destroy()
	end
end

local trackFolder = Instance.new("Folder")
trackFolder.Name = "CircularTrack"
trackFolder.Parent = Workspace

-- Helper: Create a segment of the circular track
local function CreateTrackSegment(angle, segmentWidth)
	local angleRad = math.rad(angle)
	
	-- Calculate positions
	local innerRadius = TRACK_RADIUS - TRACK_WIDTH/2
	local outerRadius = TRACK_RADIUS + TRACK_WIDTH/2
	
	local x = math.cos(angleRad) * TRACK_RADIUS
	local z = math.sin(angleRad) * TRACK_RADIUS
	
	-- Road segment - City Street Style
	local road = Instance.new("Part")
	road.Name = "RoadSegment"
	road.Size = Vector3.new(TRACK_WIDTH, 5, segmentWidth + 1) -- Slight overlap to prevent gaps
	road.CFrame = CFrame.new(x, 0, z) * CFrame.Angles(0, angleRad + math.rad(90), 0)
	road.Anchored = true
	road.Color = Color3.fromRGB(50, 50, 50) -- Dark Asphalt
	road.Material = Enum.Material.Asphalt
	road.Parent = trackFolder
	
	-- Add Lane Lines (Center)
	if angle % 10 < 5 then -- Dashed line effect
		local line = Instance.new("Part")
		line.Name = "CenterLine"
		line.Size = Vector3.new(1, 0.1, segmentWidth/2)
		line.CFrame = road.CFrame * CFrame.new(0, 2.55, 0)
		line.Anchored = true
		line.Color = Color3.fromRGB(255, 255, 255)
		line.Material = Enum.Material.Neon
		line.CanCollide = false
		line.Parent = road
	end
	
	-- Side lines (Solid)
	local leftLine = Instance.new("Part")
	leftLine.Name = "SideLine"
	leftLine.Size = Vector3.new(0.5, 0.1, segmentWidth + 1)
	leftLine.CFrame = road.CFrame * CFrame.new(-TRACK_WIDTH/2 + 2, 2.55, 0)
	leftLine.Anchored = true
	leftLine.Color = Color3.fromRGB(255, 255, 0)
	leftLine.Material = Enum.Material.Neon
	leftLine.CanCollide = false
	leftLine.Parent = road
	
	local rightLine = leftLine:Clone()
	rightLine.CFrame = road.CFrame * CFrame.new(TRACK_WIDTH/2 - 2, 2.55, 0)
	rightLine.Parent = road
	
	-- Inner guardrail
	local innerRail = Instance.new("Part")
	innerRail.Name = "InnerGuardrail"
	innerRail.Size = Vector3.new(0.5, 4, segmentWidth)
	innerRail.CFrame = CFrame.new(
		math.cos(angleRad) * innerRadius,
		2,
		math.sin(angleRad) * innerRadius
	) * CFrame.Angles(0, angleRad + math.rad(90), 0)
	innerRail.Anchored = true
	innerRail.Color = Color3.fromRGB(220, 220, 220)
	innerRail.Material = Enum.Material.Metal
	innerRail.Parent = trackFolder
	
	-- Outer guardrail
	local outerRail = Instance.new("Part")
	outerRail.Name = "OuterGuardrail"
	outerRail.Size = Vector3.new(0.5, 4, segmentWidth)
	outerRail.CFrame = CFrame.new(
		math.cos(angleRad) * outerRadius,
		2,
		math.sin(angleRad) * outerRadius
	) * CFrame.Angles(0, angleRad + math.rad(90), 0)
	outerRail.Anchored = true
	outerRail.Color = Color3.fromRGB(220, 220, 220)
	outerRail.Material = Enum.Material.Metal
	outerRail.Parent = trackFolder
	
	-- Invisible walls for extra safety
	local innerWall = Instance.new("Part")
	innerWall.Size = Vector3.new(2, 15, segmentWidth)
	innerWall.CFrame = CFrame.new(
		math.cos(angleRad) * (innerRadius - 1),
		7.5,
		math.sin(angleRad) * (innerRadius - 1)
	) * CFrame.Angles(0, angleRad + math.rad(90), 0)
	innerWall.Anchored = true
	innerWall.Transparency = 1
	innerWall.CanCollide = true
	innerWall.Parent = trackFolder
	
	local outerWall = Instance.new("Part")
	outerWall.Size = Vector3.new(2, 15, segmentWidth)
	outerWall.CFrame = CFrame.new(
		math.cos(angleRad) * (outerRadius + 1),
		7.5,
		math.sin(angleRad) * (outerRadius + 1)
	) * CFrame.Angles(0, angleRad + math.rad(90), 0)
	outerWall.Anchored = true
	outerWall.Transparency = 1
	outerWall.CanCollide = true
	outerWall.Parent = trackFolder
	
	return x, z, angleRad
end

-- Helper: Spawn a coin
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
	coin.Parent = trackFolder
	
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
			
			local sfx = Instance.new("Sound")
			sfx.SoundId = "rbxassetid://12221967"
			sfx.Volume = 0.6
			sfx.Parent = coin
			sfx:Play()
			
			coin.Transparency = 1
			game.Debris:AddItem(coin, 1)
		end
	end)
	
	return coin -- Return for tracking
end

-- Helper: Reset Character Scaling
local function ResetCharacter(char)
	local humanoid = char:FindFirstChild("Humanoid")
	if humanoid then
		-- Reset scale
		local bds = humanoid:FindFirstChild("BodyDepthScale")
		local bhs = humanoid:FindFirstChild("BodyHeightScale")
		local bws = humanoid:FindFirstChild("BodyWidthScale")
		local hs = humanoid:FindFirstChild("HeadScale")
		
		if bds then bds.Value = 1 end
		if bhs then bhs.Value = 1 end
		if bws then bws.Value = 1 end
		if hs then hs.Value = 1 end
		
		-- Reset Jump Power
		humanoid.UseJumpPower = true
		humanoid.JumpPower = 50
	end
end

-- Helper: Spawn Bullseye (Launch Pad)
local function SpawnBullseye(position)
	local pad = Instance.new("Part")
	pad.Name = "BullseyePad"
	pad.Size = Vector3.new(8, 0.5, 8)
	pad.Shape = Enum.PartType.Cylinder
	pad.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	pad.Anchored = true
	pad.CanCollide = false
	pad.Color = Color3.fromRGB(255, 0, 0)
	pad.Material = Enum.Material.Neon
	pad.Parent = trackFolder
	
	-- Bullseye Visuals
	local whiteRing = Instance.new("Part")
	whiteRing.Size = Vector3.new(0.51, 6, 6)
	whiteRing.Shape = Enum.PartType.Cylinder
	whiteRing.CFrame = pad.CFrame
	whiteRing.Anchored = true
	whiteRing.CanCollide = false
	whiteRing.Color = Color3.fromRGB(255, 255, 255)
	whiteRing.Material = Enum.Material.Neon
	whiteRing.Parent = pad
	
	local center = Instance.new("Part")
	center.Size = Vector3.new(0.52, 3, 3)
	center.Shape = Enum.PartType.Cylinder
	center.CFrame = pad.CFrame
	center.Anchored = true
	center.CanCollide = false
	center.Color = Color3.fromRGB(255, 0, 0)
	center.Material = Enum.Material.Neon
	center.Parent = pad
	
	-- Launch Logic
	local debounce = false
	pad.Touched:Connect(function(hit)
		if debounce then return end
		local char = hit.Parent
		local root = char:FindFirstChild("HumanoidRootPart")
		if root then
			debounce = true
			
			-- Sound
			local sfx = Instance.new("Sound")
			sfx.SoundId = "rbxassetid://12222084" -- Spring sound
			sfx.Volume = 1
			sfx.Parent = pad
			sfx:Play()
			
			-- Launch player HIGH up to reach buildings
			root.AssemblyLinearVelocity = Vector3.new(0, 150, 0)
			
			task.wait(1)
			debounce = false
		end
	end)
end

-- Helper: Create Neon Arrow Model
local function CreateArrowModel(isUp, color)
	local model = Instance.new("Model")
	
	-- Stem
	local stem = Instance.new("Part")
	stem.Name = "Stem"
	stem.Size = Vector3.new(1, 2, 1)
	stem.Anchored = true
	stem.CanCollide = false
	stem.Color = color
	stem.Material = Enum.Material.Neon
	stem.Parent = model
	
	-- Head (made of 2 wedges to form a pyramid-ish shape)
	local wedge1 = Instance.new("Part")
	wedge1.Name = "Wedge1"
	wedge1.Shape = Enum.PartType.Wedge
	wedge1.Size = Vector3.new(1, 2, 2)
	wedge1.Anchored = true
	wedge1.CanCollide = false
	wedge1.Color = color
	wedge1.Material = Enum.Material.Neon
	wedge1.Parent = model
	
	local wedge2 = wedge1:Clone()
	wedge2.Parent = model
	
	-- Positioning
	if isUp then
		-- Arrow UP
		stem.Position = Vector3.new(0, 0, 0)
		wedge1.CFrame = CFrame.new(0, 2, 0) * CFrame.Angles(0, math.rad(90), 0)
		wedge2.CFrame = CFrame.new(0, 2, 0) * CFrame.Angles(0, math.rad(-90), 0)
	else
		-- Arrow DOWN
		stem.Position = Vector3.new(0, 0, 0)
		wedge1.CFrame = CFrame.new(0, -2, 0) * CFrame.Angles(math.rad(180), math.rad(90), 0)
		wedge2.CFrame = CFrame.new(0, -2, 0) * CFrame.Angles(math.rad(180), math.rad(-90), 0)
	end
	
	-- Group for pivot
	model.PrimaryPart = stem
	
	-- Add Light
	local light = Instance.new("PointLight")
	light.Color = color
	light.Brightness = 2
	light.Range = 10
	light.Parent = stem
	
	return model
end

-- Helper: Spawn Mini-Mode Powerup (Arrow DOWN)
local function SpawnMiniPowerup(position)
	-- Cyan Neon Arrow Down
	local arrowModel = CreateArrowModel(false, Color3.fromRGB(0, 255, 255)) 
	arrowModel.Name = "MiniPowerup"
	arrowModel.Parent = trackFolder
	arrowModel:PivotTo(CFrame.new(position) * CFrame.new(0, 2, 0))
	
	-- Rotate animation
	task.spawn(function()
		while arrowModel.Parent do
			arrowModel:PivotTo(arrowModel:GetPivot() * CFrame.Angles(0, math.rad(2), 0))
			task.wait()
		end
	end)
	
	local debounce = false
	arrowModel.PrimaryPart.Touched:Connect(function(hit)
		if debounce then return end
		local char = hit.Parent
		local humanoid = char:FindFirstChild("Humanoid")
		if humanoid then
			debounce = true
			
			local sfx = Instance.new("Sound")
			sfx.SoundId = "rbxassetid://12222030"
			sfx.Volume = 1
			sfx.Parent = char.Head
			sfx:Play()
			
			arrowModel:Destroy()
			
			-- Shrink Player
			local bds = humanoid:WaitForChild("BodyDepthScale", 1)
			local bhs = humanoid:WaitForChild("BodyHeightScale", 1)
			local bws = humanoid:WaitForChild("BodyWidthScale", 1)
			local hs = humanoid:WaitForChild("HeadScale", 1)
			
			if bds then bds.Value = 0.5 end
			if bhs then bhs.Value = 0.5 end
			if bws then bws.Value = 0.5 end
			if hs then hs.Value = 0.5 end
			
			humanoid.UseJumpPower = true
			humanoid.JumpPower = 20 -- Low jump
			
			print("🔻 MINI MODE: Size 0.5x")
			
			task.delay(10, function() ResetCharacter(char) end)
		end
	end)
end

-- Helper: Spawn Giant-Mode Powerup (Arrow UP)
local function SpawnGiantPowerup(position)
	-- Green Neon Arrow Up
	local arrowModel = CreateArrowModel(true, Color3.fromRGB(50, 255, 50))
	arrowModel.Name = "GiantPowerup"
	arrowModel.Parent = trackFolder
	arrowModel:PivotTo(CFrame.new(position) * CFrame.new(0, 1, 0))
	
	-- Rotate anm
	task.spawn(function()
		while arrowModel.Parent do
			arrowModel:PivotTo(arrowModel:GetPivot() * CFrame.Angles(0, math.rad(2), 0))
			task.wait()
		end
	end)
	
	local debounce = false
	arrowModel.PrimaryPart.Touched:Connect(function(hit)
		if debounce then return end
		local char = hit.Parent
		local humanoid = char:FindFirstChild("Humanoid")
		if humanoid then
			debounce = true
			
			local sfx = Instance.new("Sound")
			sfx.SoundId = "rbxassetid://12222152" -- Powerup sound
			sfx.Volume = 1
			sfx.Parent = char.Head
			sfx:Play()
			
			arrowModel:Destroy()
			
			-- Grow Player
			local bds = humanoid:WaitForChild("BodyDepthScale", 1)
			local bhs = humanoid:WaitForChild("BodyHeightScale", 1)
			local bws = humanoid:WaitForChild("BodyWidthScale", 1)
			local hs = humanoid:WaitForChild("HeadScale", 1)
			
			if bds then bds.Value = 1.5 end
			if bhs then bhs.Value = 1.5 end
			if bws then bws.Value = 1.5 end
			if hs then hs.Value = 1.5 end
			
			humanoid.UseJumpPower = true
			humanoid.JumpPower = 80 -- Super jump!
			
			print("🔼 GIANT MODE: Size 1.5x")
			
			task.delay(10, function() ResetCharacter(char) end)
		end
	end)
end

-- Global table to track active coins for magnet collection
local activeCoins = {}

-- Helper: Spawn a magnet powerup on a random building
local function SpawnMagnetOnBuilding()
	-- Find a random building
	local buildings = {}
	for _, child in pairs(trackFolder:GetChildren()) do
		if child.Name == "CityBuilding" or child:IsA("Model") then
			table.insert(buildings, child)
		end
	end
	
	if #buildings == 0 then return end
	
	local targetBuilding = buildings[math.random(1, #buildings)]
	local position
	
	if targetBuilding:IsA("Model") then
		local cf, size = targetBuilding:GetBoundingBox()
		position = cf.Position + Vector3.new(0, size.Y/2 + 5, 0)
	else
		position = targetBuilding.Position + Vector3.new(0, targetBuilding.Size.Y/2 + 5, 0)
	end

	-- Magnet Health/Timer (Random 10-20 seconds)
	local magnetDuration = math.random(10, 20)
	local startTime = tick()

	-- Load the magnet asset model (NEW ID: 8087521085)
	local success, magnetAsset = pcall(function()
		return InsertService:LoadAsset(8087521085)
	end)
	
	local magnetRoot
	if success and magnetAsset then
		magnetRoot = magnetAsset:GetChildren()[1]
	else
		magnetRoot = Instance.new("Part")
		magnetRoot.Size = Vector3.new(4, 4, 4)
		magnetRoot.Color = Color3.fromRGB(255, 0, 0)
		magnetRoot.Material = Enum.Material.Neon
	end
	
	if magnetRoot then
		magnetRoot.Parent = trackFolder
		magnetRoot:PivotTo(CFrame.new(position))
		
		-- Anchoring & Glow
		for _, part in pairs(magnetRoot:GetDescendants()) do
			if part:IsA("BasePart") then
				part.Anchored = true
				part.CanCollide = false
				part.Material = Enum.Material.Neon
				part.Color = Color3.fromRGB(200, 0, 255)
			end
		end
		
		-- Add Health Display (Countdown)
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.new(6, 0, 2, 0)
		bb.StudsOffset = Vector3.new(0, 5, 0)
		bb.AlwaysOnTop = true
		bb.Parent = magnetRoot
		
		local timerLabel = Instance.new("TextLabel")
		timerLabel.Size = UDim2.new(1, 0, 1, 0)
		timerLabel.BackgroundTransparency = 1
		timerLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
		timerLabel.TextStrokeTransparency = 0
		timerLabel.TextScaled = true
		timerLabel.Font = Enum.Font.FredokaOne
		timerLabel.Text = tostring(magnetDuration)
		timerLabel.Parent = bb
		
		-- Countdown Task
		local timerTask = task.spawn(function()
			while magnetDuration > 0 and magnetRoot.Parent do
				magnetDuration = magnetDuration - 1
				timerLabel.Text = "⏳ " .. tostring(magnetDuration) .. "s"
				
				-- Notify player if close to despawn
				if magnetDuration == 5 then
					timerLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
				end
				
				task.wait(1)
			end
			
			-- Despawn if time runs out
			if magnetDuration <= 0 and magnetRoot.Parent then
				print("❌ Magnet expired! Moving to new location...")
				magnetRoot:Destroy()
				if magnetAsset then magnetAsset:Destroy() end
				SpawnMagnetOnBuilding() -- Respawn elsewhere
			end
		end)
		
		-- Collection Logic (Same as before)
		local trigger = Instance.new("Part")
		trigger.Size = Vector3.new(6, 6, 6)
		trigger.Transparency = 1
		trigger.CanCollide = false
		trigger.Anchored = true
		trigger.CFrame = CFrame.new(position)
		trigger.Parent = magnetRoot
		
		local debounce = false
		trigger.Touched:Connect(function(hit)
			if debounce then return end
			local char = hit.Parent
			local player = game.Players:GetPlayerFromCharacter(char)
			
			if player then
				debounce = true
				
				-- Cancel countdown
				task.cancel(timerTask)
				
				-- Notify client
				local magnetEvent = game.ReplicatedStorage:FindFirstChild("MagnetActivated")
				if magnetEvent then
					magnetEvent:FireClient(player, 5000, 5)
				end
				
				-- Collect all coins
				print("🧲 MAGNET COLLECTED! Pulling all coins...")
				for coin, _ in pairs(activeCoins) do
					if coin and coin.Parent then
						local tweenService = game:GetService("TweenService")
						local coinTween = tweenService:Create(coin, TweenInfo.new(0.5), {
							CFrame = char.HumanoidRootPart.CFrame,
							Transparency = 1
						})
						coinTween:Play()
						
						local ls = player:FindFirstChild("leaderstats")
						if ls and ls:FindFirstChild("Coins") then
							ls.Coins.Value += 1
						end
						
						task.delay(0.5, function()
							if coin then coin:Destroy() end
							activeCoins[coin] = nil
						end)
					end
				end
				
				local sfx = Instance.new("Sound")
				sfx.SoundId = "rbxassetid://12222030"
				sfx.Volume = 1
				sfx.Parent = char.Head
				sfx:Play()
				
				magnetRoot:Destroy()
				if magnetAsset then magnetAsset:Destroy() end
				
				-- Respawn effectively immediately (or short delay)
				task.delay(5, function()
					SpawnMagnetOnBuilding()
				end)
			end
		end)
	end
end

print("=== BUILDING CIRCULAR TOWN TRACK ===")

-- Calculate segment width
local circumference = 2 * math.pi * TRACK_RADIUS
local segmentWidth = circumference / SEGMENTS

-- Build the circular track
for i = 0, SEGMENTS - 1 do
	local angle = (360 / SEGMENTS) * i
	local x, z, angleRad = CreateTrackSegment(angle, segmentWidth)
	
	-- Place organized city blocks SURROUNDING the track (Inner and Outer)
	-- Create rows of buildings at different offsets from the track center
	local buildingRows = {
		-- Outer rings (positive offset)
		{offset = 40, count = 1, minHeight = 40, maxHeight = 80},   -- Close outer skyscrapers
		{offset = 90, count = 2, minHeight = 25, maxHeight = 60},   -- Mid outer
		
		-- Inner rings (negative offset)
		{offset = -40, count = 1, minHeight = 40, maxHeight = 80},  -- Close inner skyscrapers
		{offset = -80, count = 1, minHeight = 25, maxHeight = 50},  -- Mid inner
	}
	
	for _, row in ipairs(buildingRows) do
		for b = 1, row.count do
			-- Calculate radius for this row
			local rowRadius = TRACK_RADIUS + row.offset + math.random(-5, 5)
			
			local buildingAngleOffset = (b - 1) * (360 / SEGMENTS / row.count) + math.random(-3, 3)
			local buildingAngle = math.rad(angle + buildingAngleOffset)
			
			local buildingX = math.cos(buildingAngle) * rowRadius
			local buildingZ = math.sin(buildingAngle) * rowRadius
			
			-- Try to load a real building model first
			if math.random() < 0.4 then -- 40% chance to use asset
				local assetId = TOWN_BUILDINGS[math.random(1, #TOWN_BUILDINGS)]
				local success, buildingModel = pcall(function()
					return InsertService:LoadAsset(assetId)
				end)
				
				if success and buildingModel then
					local model = buildingModel:GetChildren()[1]
					if model then
						model.Parent = trackFolder
						-- Face towards the track
						local lookAtPos = Vector3.new(
							math.cos(buildingAngle) * TRACK_RADIUS,
							0,
							math.sin(buildingAngle) * TRACK_RADIUS
						)
						model:PivotTo(CFrame.new(buildingX, 0, buildingZ), lookAtPos)
						
						for _, part in pairs(model:GetDescendants()) do
							if part:IsA("BasePart") then
								part.Anchored = true
							end
						end
					end
					buildingModel:Destroy()
				end
			else
				-- Create procedural city building
				local buildingHeight = math.random(row.minHeight, row.maxHeight)
				local buildingWidth = math.random(15, 25)
				local buildingDepth = math.random(15, 25)
				
				local building = Instance.new("Part")
				building.Name = "CityBuilding"
				building.Size = Vector3.new(buildingWidth, buildingHeight, buildingDepth)
				
				-- Oriented to face track center
				local cframe = CFrame.new(buildingX, buildingHeight/2, buildingZ)
				local lookAt = Vector3.new(0, buildingHeight/2, 0) -- Look at center of map
				building.CFrame = CFrame.lookAt(cframe.Position, Vector3.new(math.cos(buildingAngle)*TRACK_RADIUS, buildingHeight/2, math.sin(buildingAngle)*TRACK_RADIUS))
				
				building.Anchored = true
				
				-- Varied building colors (gray/brown cityscape)
				local colorType = math.random(1, 3)
				if colorType == 1 then
					building.Color = Color3.fromRGB(math.random(80, 100), math.random(80, 100), math.random(80, 100)) -- Gray
				elseif colorType == 2 then
					building.Color = Color3.fromRGB(math.random(100, 120), math.random(90, 100), math.random(70, 80)) -- Brown
				else
					building.Color = Color3.fromRGB(math.random(60, 80), math.random(70, 90), math.random(90, 110)) -- Blue-gray
				end
				
				building.Material = Enum.Material.Concrete
				building.Parent = trackFolder
				
				-- Add windows (as textures)
				for face = 1, 4 do
					local surfaceGui = Instance.new("SurfaceGui")
					if face == 1 then surfaceGui.Face = Enum.NormalId.Front
					elseif face == 2 then surfaceGui.Face = Enum.NormalId.Back
					elseif face == 3 then surfaceGui.Face = Enum.NormalId.Left
					else surfaceGui.Face = Enum.NormalId.Right end
					surfaceGui.Parent = building
					
					-- Window grid
					local windowsX = math.floor(buildingWidth / 4)
					local windowsY = math.floor(buildingHeight / 5)
					
					for wx = 0, windowsX - 1 do
						for wy = 0, windowsY - 1 do
							local window = Instance.new("Frame")
							window.Size = UDim2.new(1/windowsX * 0.7, 0, 1/windowsY * 0.7, 0)
							window.Position = UDim2.new(wx/windowsX + 0.15/windowsX, 0, wy/windowsY + 0.15/windowsY, 0)
							-- Blue/White office lights
							window.BackgroundColor3 = math.random() > 0.3 and Color3.fromRGB(200, 225, 255) or Color3.fromRGB(40, 40, 50)
							window.BorderSizePixel = 0
							window.Parent = surfaceGui
						end
					end
				end
			end
		end
	end
	
	-- Add streetlights along the track
	if i % 2 == 0 then
		-- Outer streetlight
		local lightDistance = TRACK_RADIUS + TRACK_WIDTH/2 + 5
		local lightAngle = angleRad
		local lightX = math.cos(lightAngle) * lightDistance
		local lightZ = math.sin(lightAngle) * lightDistance
		
		local pole = Instance.new("Part")
		pole.Size = Vector3.new(0.5, 10, 0.5)
		pole.CFrame = CFrame.new(lightX, 5, lightZ)
		pole.Anchored = true
		pole.Color = Color3.fromRGB(60, 60, 60)
		pole.Material = Enum.Material.Metal
		pole.Parent = trackFolder
		
		local light = Instance.new("Part")
		light.Size = Vector3.new(1.5, 0.5, 1.5)
		light.Shape = Enum.PartType.Cylinder
		light.CFrame = CFrame.new(lightX, 10, lightZ) * CFrame.Angles(0, 0, math.rad(90))
		light.Anchored = true
		light.Color = Color3.fromRGB(255, 240, 150)
		light.Material = Enum.Material.Neon
		light.Parent = trackFolder
		
		local pointLight = Instance.new("PointLight")
		pointLight.Brightness = 2
		pointLight.Range = 30
		pointLight.Color = Color3.fromRGB(255, 240, 150)
		pointLight.Parent = light
	end
	
	-- Spawn coins on RANDOM POSITIONS
	for c = 1, math.random(3, 5) do 
		local coinAngle = angleRad + math.rad(math.random(0, 15))
		local randomTrackOffset = math.random(-15, 15)
		local coinRadius = TRACK_RADIUS + randomTrackOffset
		
		local coin = SpawnCoin(Vector3.new(
			math.cos(coinAngle) * coinRadius,
			3,
			math.sin(coinAngle) * coinRadius
		))
		
		if coin then
			activeCoins[coin] = true
			coin.Destroying:Connect(function() activeCoins[coin] = nil end)
		end
	end
	
	-- Spawn Bullseye (Launch Pad) on road - 15% chance
	if math.random() < 0.15 then
		local padAngle = angleRad + math.rad(math.random(0, 15))
		local padOffset = math.random(-15, 15)
		local padRadius = TRACK_RADIUS + padOffset
		
		SpawnBullseye(Vector3.new(
			math.cos(padAngle) * padRadius,
			0.5, -- On ground
			math.sin(padAngle) * padRadius
		))
	end
	
	-- Spawn Mini-Powerup (Arrow DOWN) - 10% chance
	if math.random() < 0.10 then
		local potAngle = angleRad + math.rad(math.random(0, 15))
		local potOffset = math.random(-15, 15)
		local potRadius = TRACK_RADIUS + potOffset
		
		SpawnMiniPowerup(Vector3.new(
			math.cos(potAngle) * potRadius,
			3,
			math.sin(potAngle) * potRadius
		))
	end
	
	-- Spawn Giant-Powerup (Arrow UP) - 10% chance
	if math.random() < 0.10 then
		local growAngle = angleRad + math.rad(math.random(0, 15))
		local growOffset = math.random(-15, 15)
		local growRadius = TRACK_RADIUS + growOffset
		
		SpawnGiantPowerup(Vector3.new(
			math.cos(growAngle) * growRadius,
			3,
			math.sin(growAngle) * growRadius
		))
	end
	
	-- Note: Magnets are now spawned via SpawnMagnetOnBuilding() separately
end

-- Initial magnet spawn after track build
task.delay(2, function()
	print("🧲 Spawning initial magnets on buildings...")
	for i = 1, 6 do 
		SpawnMagnetOnBuilding()
	end
end)

-- ENDLESS COIN RESPAWN SYSTEM
-- Check periodically if coins are low and respawn them throughout the track
task.spawn(function()
	while true do
		task.wait(5) -- Check every 5 seconds
		
		-- Count active coins
		local currentCoins = 0
		for _, coin in pairs(activeCoins) do
			if coin then currentCoins = currentCoins + 1 end
		end
		
		-- If coins are low (less than 50% of initial capacity), replenish them
		if currentCoins < (SEGMENTS * 3) then
			print("♻️ Replenishing coins on track...")
			
			-- Attempt to spawn 10-20 new coins in random segments
			for n = 1, 20 do
				local randomAngle = math.random(0, 360)
				local angleRad = math.rad(randomAngle)
				
				-- Random position on track width
				local randomOffset = math.random(-15, 15)
				local radius = TRACK_RADIUS + randomOffset
				
				local pos = Vector3.new(
					math.cos(angleRad) * radius,
					3,
					math.sin(angleRad) * radius
				)
				
				local coin = SpawnCoin(pos)
				if coin then
					activeCoins[coin] = true
					coin.Destroying:Connect(function() activeCoins[coin] = nil end)
				end
			end
		end
	end
end)

-- INFINITE ENVIRONMENT SETUP
-- Create a massive ground plane to hide the void
local ground = Instance.new("Part")
ground.Name = "InfiniteCityGround"
ground.Size = Vector3.new(10000, 1, 10000) -- Massive size
ground.CFrame = CFrame.new(0, -10, 0)
ground.Anchored = true
ground.Color = Color3.fromRGB(30, 30, 35) -- Dark city ground
ground.Material = Enum.Material.Concrete
ground.Parent = trackFolder

-- Atmosphere / Lighting for "Infinite" look
local lighting = game:GetService("Lighting")
lighting.FogColor = Color3.fromRGB(50, 50, 60)
lighting.FogEnd = 800 -- Fade out distant buildings
lighting.FogStart = 200
lighting.TimeOfDay = "00:00:00" -- Night time for city lights

print("=== CIRCULAR TRACK COMPLETE ===")
print("Radius:", TRACK_RADIUS, "studs")
print("Segments:", SEGMENTS)
print("Infinite Environment & Coin Respawning Active")

-- Create start/finish line
local startLine = Instance.new("Part")
startLine.Name = "StartFinishLine"
startLine.Size = Vector3.new(TRACK_WIDTH, 0.5, 10)
startLine.CFrame = CFrame.new(TRACK_RADIUS, 0.3, 0)
startLine.Anchored = true
startLine.Material = Enum.Material.Neon
startLine.Parent = trackFolder

-- Checkered pattern
local gui = Instance.new("SurfaceGui")
gui.Face = Enum.NormalId.Top
gui.Parent = startLine

local frame = Instance.new("Frame")
frame.Size = UDim2.new(1, 0, 1, 0)
frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
frame.Parent = gui

for x = 0, 7 do
	for z = 0, 1 do
		if (x + z) % 2 == 0 then
			local square = Instance.new("Frame")
			square.Size = UDim2.new(0.125, 0, 0.5, 0)
			square.Position = UDim2.new(x * 0.125, 0, z * 0.5, 0)
			square.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			square.BorderSizePixel = 0
			square.Parent = frame
		end
	end
end

-- Spawn point
local spawn = Instance.new("SpawnLocation")
spawn.CFrame = CFrame.new(TRACK_RADIUS, 5, 0) * CFrame.Angles(0, math.rad(-90), 0)
spawn.Size = Vector3.new(10, 1, 10)
spawn.Anchored = true
spawn.CanCollide = false
spawn.Transparency = 0.5
spawn.BrickColor = BrickColor.new("Bright green")
spawn.Parent = trackFolder

print("=== CIRCULAR TRACK COMPLETE ===")
print("Radius:", TRACK_RADIUS, "studs")
print("Segments:", SEGMENTS)
print("Buildings placed around perimeter")
