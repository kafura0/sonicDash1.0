--[[
	SPRING PADS — Server Script

	Places spring pads in each zone. Any part named "SpringPad" or tagged
	"SpringPad" via CollectionService will launch the player upward on contact.

	The client Movement script handles the actual launch force.
	This script: creates the physical pads & tags them.

	HOW TO ADD A SPRING PAD:
	  Option A — automatic via this script's SPAWN_CONFIG table below
	  Option B — manually place a Part in workspace, name it "SpringPad"
	             (the client detects by name automatically)

	Spring Pad visual: yellow neon disc with arrow decal.
	Future: swap visuals per zone (golden for City, icy for Snow, etc.)
]]

local CollectionService = game:GetService("CollectionService")

-- Tag name the client looks for
local SPRING_TAG = "SpringPad"

------------------------------------------------------------
-- VISUAL BUILDER
------------------------------------------------------------
local function makeSpringPad(position, zoneColor)
	zoneColor = zoneColor or Color3.fromRGB(255, 220, 0)

	local pad = Instance.new("Part")
	pad.Name         = "SpringPad"
	pad.Size         = Vector3.new(6, 0.6, 6)
	pad.Shape        = Enum.PartType.Cylinder
	pad.CFrame       = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	pad.Anchored     = true
	pad.CanCollide   = true
	pad.Material     = Enum.Material.Neon
	pad.Color        = zoneColor
	pad.Parent       = workspace

	-- Glow ring
	local ring = Instance.new("SelectionBox")
	ring.Adornee    = pad
	ring.Color3     = zoneColor
	ring.LineThickness = 0.08
	ring.Parent     = pad

	-- Bounce arrow decal (top face)
	local decal = Instance.new("SpecialMesh")
	decal.MeshType = Enum.MeshType.Cylinder
	decal.Parent   = pad

	-- Tag it for client detection
	CollectionService:AddTag(pad, SPRING_TAG)

	-- Idle bob animation
	local baseY = position.Y
	local t     = 0
	game:GetService("RunService").Heartbeat:Connect(function(dt)
		if not pad.Parent then return end
		t += dt
		pad.CFrame = CFrame.new(position.X, baseY + math.sin(t * 3) * 0.15, position.Z)
			* CFrame.Angles(0, 0, math.rad(90))
	end)

	return pad
end

------------------------------------------------------------
-- SPAWN CONFIG
-- Add spring pad positions per zone here.
-- Format: { position = Vector3, color = Color3 (optional) }
------------------------------------------------------------
local SPAWN_CONFIG = {

	-- Starting Area — a couple of low springs to introduce the mechanic
	{ pos = Vector3.new(0, 3, 30),   color = Color3.fromRGB(255, 220, 0) },
	{ pos = Vector3.new(10, 3, 60),  color = Color3.fromRGB(255, 220, 0) },

	-- City Zone springs (will be properly placed once buildings exist)
	-- { pos = Vector3.new(100, 5, 50), color = Color3.fromRGB(0, 200, 255) },

	-- Snow Zone — icy blue springs
	-- { pos = Vector3.new(300, 5, 0),  color = Color3.fromRGB(150, 220, 255) },

	-- Jungle Zone — green springs (mushroom pads)
	-- { pos = Vector3.new(500, 5, 0),  color = Color3.fromRGB(100, 220, 80) },
}

------------------------------------------------------------
-- SPAWN
------------------------------------------------------------
-- Wait for world to load
task.wait(3)

local spawnedCount = 0

for _, entry in ipairs(SPAWN_CONFIG) do
	local ok, err = pcall(function()
		makeSpringPad(entry.pos, entry.color)
	end)
	if ok then
		spawnedCount += 1
	else
		warn("SpringPads: Failed to spawn pad at " .. tostring(entry.pos) .. " — " .. tostring(err))
	end
end

-- Also tag any pre-existing parts named SpringPad in the workspace
for _, obj in ipairs(workspace:GetDescendants()) do
	if obj.Name == "SpringPad" and obj:IsA("BasePart") then
		if not CollectionService:HasTag(obj, SPRING_TAG) then
			CollectionService:AddTag(obj, SPRING_TAG)
		end
	end
end

print(string.format("SpringPads: %d pads spawned and ready", spawnedCount))
