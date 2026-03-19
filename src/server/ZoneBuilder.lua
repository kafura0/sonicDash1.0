--[[
	ZONE BUILDER - Shared Module
	Reusable helpers used by all zone scripts.
	Require with: local ZB = require(script.Parent.ZoneBuilder)

	DESIGN RULE:
	  ZB.part()   → CanCollide = FALSE  (decorations, visuals, walls — runner passes through)
	  ZB.solid()  → CanCollide = TRUE   (ground, platforms, walkable surfaces)
	  ZB.createObstacle() → CanCollide = TRUE + damage on touch (gameplay obstacles only)
	  No invisible boundary walls — zones are fully open for exploration.
]]

local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ZoneBuilder = {}

------------------------------------------------------------
-- DECORATION PART — passes through, runner can explore freely
------------------------------------------------------------
function ZoneBuilder.part(parent, name, size, cframe, color, material, transparency)
	local p = Instance.new("Part")
	p.Name = name or "Part"
	p.Size = size
	p.CFrame = cframe
	p.Anchored = true
	p.Color = color or Color3.fromRGB(150, 150, 150)
	p.Material = material or Enum.Material.SmoothPlastic
	p.Transparency = transparency or 0
	p.CanCollide = true    -- props are solid; runner can bump into them
	p.Parent = parent
	return p
end

------------------------------------------------------------
-- SOLID PART — runner lands/stands on this (ground, platforms, floors)
------------------------------------------------------------
function ZoneBuilder.solid(parent, name, size, cframe, color, material, transparency)
	local p = Instance.new("Part")
	p.Name = name or "Solid"
	p.Size = size
	p.CFrame = cframe
	p.Anchored = true
	p.Color = color or Color3.fromRGB(150, 150, 150)
	p.Material = material or Enum.Material.SmoothPlastic
	p.Transparency = transparency or 0
	p.CanCollide = true    -- runner walks on this
	p.Parent = parent
	return p
end

------------------------------------------------------------
-- MODEL helper
------------------------------------------------------------
function ZoneBuilder.model(world, name)
	local m = Instance.new("Model")
	m.Name = name or "Model"
	m.Parent = world
	return m
end

------------------------------------------------------------
-- GROUND PLANE — solid, runner stands on it
------------------------------------------------------------
function ZoneBuilder.createGround(world, center, radius, material, color, thickness)
	thickness = thickness or 4
	return ZoneBuilder.solid(world, "ZoneGround",
		Vector3.new(radius * 2 + 40, thickness, radius * 2 + 40),
		CFrame.new(center + Vector3.new(0, -thickness/2, 0)),
		color, material)
end

-- No createBoundary — zones are open, no invisible walls

------------------------------------------------------------
-- COIN
------------------------------------------------------------
function ZoneBuilder.createCoin(world, position)
	local coin = Instance.new("Part")
	coin.Name = "Coin"
	coin.Size = Vector3.new(2.5, 2.5, 0.4)
	coin.Shape = Enum.PartType.Cylinder
	coin.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	coin.Anchored = true
	coin.Color = Color3.fromRGB(255, 215, 0)
	coin.Material = Enum.Material.Neon
	coin.CanCollide = false
	coin.Parent = world

	task.spawn(function()
		while coin.Parent do
			coin.CFrame = coin.CFrame * CFrame.Angles(0, math.rad(3), 0)
			task.wait()
		end
	end)

	local collected = false
	coin.Touched:Connect(function(hit)
		if collected then return end
		local char = hit.Parent
		local player = Players:GetPlayerFromCharacter(char)
		if player then
			collected = true
			local ls = player:FindFirstChild("leaderstats")
			if ls and ls:FindFirstChild("Coins") then
				local mult = player:GetAttribute("CoinMultiplier") or 1
				ls.Coins.Value += math.ceil(1 * mult)
			end
			coin:Destroy()
		end
	end)

	return coin
end

------------------------------------------------------------
-- COIN ROW
------------------------------------------------------------
function ZoneBuilder.coinRow(world, startPos, endPos, count)
	count = count or 8
	for i = 0, count - 1 do
		local t = i / math.max(count - 1, 1)
		ZoneBuilder.createCoin(world, startPos:Lerp(endPos, t) + Vector3.new(0, 3, 0))
	end
end

------------------------------------------------------------
-- COIN RING
------------------------------------------------------------
function ZoneBuilder.coinRing(world, center, radius, count)
	count = count or 12
	for i = 0, count - 1 do
		local angle = (i / count) * math.pi * 2
		ZoneBuilder.createCoin(world, center + Vector3.new(math.cos(angle)*radius, 3, math.sin(angle)*radius))
	end
end

------------------------------------------------------------
-- SCATTER COINS
------------------------------------------------------------
function ZoneBuilder.scatterCoins(world, center, radius, count)
	count = count or 60
	for i = 1, count do
		local angle = math.random() * math.pi * 2
		local dist = math.random() * (radius - 20)
		ZoneBuilder.createCoin(world, center + Vector3.new(math.cos(angle)*dist, 3, math.sin(angle)*dist))
	end
	return count
end

------------------------------------------------------------
-- OBSTACLE — solid + damages player on touch (only true gameplay blockers)
------------------------------------------------------------
function ZoneBuilder.createObstacle(world, position, size, color, material, damage, name)
	local obs = Instance.new("Part")
	obs.Name = name or "Obstacle"
	obs.Size = size
	obs.CFrame = CFrame.new(position)
	obs.Anchored = true
	obs.Color = color or Color3.fromRGB(200, 50, 50)
	obs.Material = material or Enum.Material.SmoothPlastic
	obs.CanCollide = true   -- this IS supposed to block/hit the runner
	obs.Parent = world

	local stunEvent = ReplicatedStorage:FindFirstChild("StunPlayer")
	local cooldowns = {}

	obs.Touched:Connect(function(hit)
		local char = hit.Parent
		local player = Players:GetPlayerFromCharacter(char)
		if not player or cooldowns[player.UserId] then return end
		cooldowns[player.UserId] = true
		local hum = char:FindFirstChild("Humanoid")
		if hum then
			hum.Health -= (damage or 10)
			if stunEvent then stunEvent:FireClient(player) end
		end
		task.delay(1.5, function() cooldowns[player.UserId] = nil end)
	end)

	return obs
end

------------------------------------------------------------
-- MOVING HAZARD
------------------------------------------------------------
function ZoneBuilder.createMovingHazard(world, posA, posB, size, color, material, damage, speed)
	local haz = ZoneBuilder.createObstacle(world, posA, size, color, material, damage, "MovingHazard")
	local dist = (posB - posA).Magnitude
	local duration = dist / (speed or 20)

	task.spawn(function()
		while haz.Parent do
			local tw1 = TweenService:Create(haz, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = CFrame.new(posB) })
			tw1:Play(); tw1.Completed:Wait()
			local tw2 = TweenService:Create(haz, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = CFrame.new(posA) })
			tw2:Play(); tw2.Completed:Wait()
		end
	end)

	return haz
end

------------------------------------------------------------
-- TREE (decoration — runner passes through)
------------------------------------------------------------
function ZoneBuilder.createTree(world, position, trunkColor, leavesColor, leavesSize, trunkHeight)
	trunkHeight = trunkHeight or 12
	leavesSize = leavesSize or 10
	local m = ZoneBuilder.model(world, "Tree")
	ZoneBuilder.part(m, "Trunk", Vector3.new(2, trunkHeight, 2),
		CFrame.new(position + Vector3.new(0, trunkHeight/2, 0)),
		trunkColor or Color3.fromRGB(101,67,33), Enum.Material.Wood)
	local leaves = ZoneBuilder.part(m, "Leaves",
		Vector3.new(leavesSize, leavesSize, leavesSize),
		CFrame.new(position + Vector3.new(0, trunkHeight + leavesSize*0.4, 0)),
		leavesColor or Color3.fromRGB(50,150,50), Enum.Material.Grass)
	leaves.Shape = Enum.PartType.Ball
	return m
end

------------------------------------------------------------
-- PARTICLES
------------------------------------------------------------
function ZoneBuilder.makeParticles(parent, preset)
	local pe = Instance.new("ParticleEmitter")
	if preset == "leaves" then
		pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		pe.Color = ColorSequence.new(Color3.fromRGB(50,180,50))
		pe.Size = NumberSequence.new(0.3)
		pe.Lifetime = NumberRange.new(3,6)
		pe.Rate = 15
		pe.Speed = NumberRange.new(2,6)
		pe.SpreadAngle = Vector2.new(60,60)
		pe.RotSpeed = NumberRange.new(-45,45)
	elseif preset == "snow" then
		pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		pe.Color = ColorSequence.new(Color3.fromRGB(220,235,255))
		pe.Size = NumberSequence.new(0.25)
		pe.Lifetime = NumberRange.new(5,10)
		pe.Rate = 30
		pe.Speed = NumberRange.new(1,4)
		pe.SpreadAngle = Vector2.new(80,80)
		pe.Rotation = NumberRange.new(0,360)
	elseif preset == "sand" then
		pe.Texture = "rbxasset://textures/particles/smoke_main.dds"
		pe.Color = ColorSequence.new(Color3.fromRGB(238,200,130))
		pe.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0,0.5), NumberSequenceKeypoint.new(1,1),
		})
		pe.Size = NumberSequence.new(0.8)
		pe.Lifetime = NumberRange.new(2,4)
		pe.Rate = 20
		pe.Speed = NumberRange.new(5,15)
		pe.SpreadAngle = Vector2.new(40,40)
	elseif preset == "sparks" then
		pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		pe.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0,220,255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(180,0,255)),
		})
		pe.LightEmission = 1
		pe.Size = NumberSequence.new(0.4)
		pe.Lifetime = NumberRange.new(1,2)
		pe.Rate = 40
		pe.Speed = NumberRange.new(8,20)
		pe.SpreadAngle = Vector2.new(180,180)
	elseif preset == "fire" then
		pe.Texture = "rbxasset://textures/particles/smoke_main.dds"
		pe.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255,80,0)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255,200,50)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(80,80,80)),
		})
		pe.LightEmission = 0.8
		pe.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1.5),
		})
		pe.Lifetime = NumberRange.new(1,2)
		pe.Rate = 30
		pe.Speed = NumberRange.new(5,10)
		pe.SpreadAngle = Vector2.new(20,20)
	end
	pe.Parent = parent
	return pe
end

------------------------------------------------------------
-- ROTATING PART
------------------------------------------------------------
function ZoneBuilder.makeRotating(part, degPerTick)
	degPerTick = degPerTick or 2
	task.spawn(function()
		while part.Parent do
			part.CFrame = part.CFrame * CFrame.Angles(0, math.rad(degPerTick), 0)
			task.wait()
		end
	end)
end

------------------------------------------------------------
-- SIGN on a surface
------------------------------------------------------------
function ZoneBuilder.addSign(part, text, textColor, bgTransparency)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.Parent = part
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1,0,1,0)
	lbl.BackgroundTransparency = bgTransparency or 1
	lbl.Text = text
	lbl.TextColor3 = textColor or Color3.fromRGB(255,255,255)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextScaled = true
	lbl.TextStrokeTransparency = 0.3
	lbl.Parent = sg
	return sg
end

------------------------------------------------------------
-- POINT LIGHT
------------------------------------------------------------
function ZoneBuilder.addPointLight(parent, color, brightness, range)
	local pl = Instance.new("PointLight")
	pl.Color = color or Color3.fromRGB(255,255,255)
	pl.Brightness = brightness or 2
	pl.Range = range or 30
	pl.Parent = parent
	return pl
end

------------------------------------------------------------
-- SPAWN POWERUPS — scattered randomly across the whole zone
-- Types: magnet, speed, shield, grow, shrink
-- Each glows, spins, and fires a RemoteEvent on pickup
------------------------------------------------------------
function ZoneBuilder.spawnPowerups(world, center, radius, count)
	count = count or 12

	local POWERUPS = {
		{ name = "Magnet",  color = Color3.fromRGB(255, 215,   0), icon = "🧲" },
		{ name = "Speed",   color = Color3.fromRGB(  0, 220, 255), icon = "⚡" },
		{ name = "Shield",  color = Color3.fromRGB( 80, 200, 255), icon = "🛡️" },
		{ name = "Grow",    color = Color3.fromRGB(180,  80, 255), icon = "⬆️" },
		{ name = "Shrink",  color = Color3.fromRGB(255, 120,   0), icon = "⬇️" },
	}

	-- RemoteEvent so client can show pickup effect
	local powerupEvent = ReplicatedStorage:FindFirstChild("PowerupCollected")
	if not powerupEvent then
		powerupEvent = Instance.new("RemoteEvent")
		powerupEvent.Name = "PowerupCollected"
		powerupEvent.Parent = ReplicatedStorage
	end

	for i = 1, count do
		local angle = math.random() * math.pi * 2
		local dist = 15 + math.random() * (radius - 30)
		local pos = center + Vector3.new(math.cos(angle)*dist, 4, math.sin(angle)*dist)

		local pw = POWERUPS[math.random(#POWERUPS)]

		-- Pickup body (star/orb shape)
		local orb = Instance.new("Part")
		orb.Name = "Powerup_" .. pw.name
		orb.Size = Vector3.new(4, 4, 4)
		orb.Shape = Enum.PartType.Ball
		orb.CFrame = CFrame.new(pos)
		orb.Anchored = true
		orb.Color = pw.color
		orb.Material = Enum.Material.Neon
		orb.CanCollide = false
		orb.Parent = world

		-- Glow ring
		local ring = Instance.new("Part")
		ring.Name = "PowerupRing"
		ring.Size = Vector3.new(6, 0.4, 6)
		ring.CFrame = CFrame.new(pos)
		ring.Anchored = true
		ring.Color = pw.color
		ring.Material = Enum.Material.Neon
		ring.Transparency = 0.4
		ring.CanCollide = false
		ring.Parent = world

		-- Point light
		local pl = Instance.new("PointLight")
		pl.Color = pw.color
		pl.Brightness = 5
		pl.Range = 35
		pl.Parent = orb

		-- Billboard label
		local bg = Instance.new("BillboardGui")
		bg.Size = UDim2.new(3,0,3,0)
		bg.StudsOffset = Vector3.new(0, 3, 0)
		bg.Parent = orb
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1,0,1,0)
		lbl.BackgroundTransparency = 1
		lbl.Text = pw.icon
		lbl.TextScaled = true
		lbl.Parent = bg

		-- Spin + float
		task.spawn(function()
			local t0 = tick()
			while orb.Parent do
				local elapsed = tick() - t0
				orb.CFrame = CFrame.new(pos + Vector3.new(0, math.sin(elapsed*1.5)*1.5, 0))
					* CFrame.Angles(0, math.rad(elapsed*80), 0)
				ring.CFrame = CFrame.new(pos + Vector3.new(0, math.sin(elapsed*1.5)*1.5, 0))
					* CFrame.Angles(math.rad(elapsed*40), math.rad(elapsed*120), 0)
				task.wait(0.03)
			end
		end)

		-- Collection
		local collected = false
		orb.Touched:Connect(function(hit)
			if collected then return end
			local char = hit.Parent
			local player = Players:GetPlayerFromCharacter(char)
			if not player then return end
			collected = true

			-- Fire event so client/server can apply powerup effect
			powerupEvent:FireClient(player, pw.name)

			-- Apply server-side effects
			local hum = char:FindFirstChild("Humanoid")
			if hum then
				if pw.name == "Speed" then
					local base = hum.WalkSpeed
					hum.WalkSpeed = base * 2
					task.delay(8, function()
						if hum and hum.Parent then hum.WalkSpeed = base end
					end)
				elseif pw.name == "Shield" then
					hum.Health = math.min(hum.MaxHealth, hum.Health + 50)
				elseif pw.name == "Grow" then
					char:ScaleTo(2)
					task.delay(8, function()
						if char and char.Parent then char:ScaleTo(1) end
					end)
				elseif pw.name == "Shrink" then
					char:ScaleTo(0.5)
					task.delay(8, function()
						if char and char.Parent then char:ScaleTo(1) end
					end)
				end
			end

			-- Magnet: handled by MagnetSystem via event
			print("⚡ " .. player.Name .. " picked up " .. pw.name .. " powerup!")

			orb:Destroy()
			ring:Destroy()

			-- Respawn powerup elsewhere in zone after delay
			task.delay(math.random(15, 30), function()
				if world.Parent then
					local newAngle = math.random() * math.pi * 2
					local newDist = 15 + math.random() * (radius - 30)
					local newPos = center + Vector3.new(math.cos(newAngle)*newDist, 4, math.sin(newAngle)*newDist)
					ZoneBuilder.spawnPowerups(world, newPos, 1, 1)
				end
			end)
		end)
	end

	print("  ✓ Powerups scattered: " .. count)
end

return ZoneBuilder
