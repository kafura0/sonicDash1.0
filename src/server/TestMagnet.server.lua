-- Quick test: Spawn a magnet right at spawn
task.wait(5)

print("🧲 TEST: Spawning test magnet at spawn...")

local world = workspace:WaitForChild("World")

local testMagnet = Instance.new("Part")
testMagnet.Name = "TestMagnet"
testMagnet.Size = Vector3.new(8, 8, 8)
testMagnet.Shape = Enum.PartType.Ball
testMagnet.Position = Vector3.new(0, 10, -100) -- Just ahead of spawn
testMagnet.Anchored = true
testMagnet.Color = Color3.fromRGB(255, 0, 255)
testMagnet.Material = Enum.Material.Neon
testMagnet.Parent = world

-- Glow
local glow = Instance.new("PointLight")
glow.Color = Color3.fromRGB(255, 0, 255)
glow.Brightness = 10
glow.Range = 100
glow.Parent = testMagnet

-- Label
local billboard = Instance.new("BillboardGui")
billboard.Size = UDim2.new(10, 0, 5, 0)
billboard.StudsOffset = Vector3.new(0, 10, 0)
billboard.AlwaysOnTop = true
billboard.Parent = testMagnet

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, 0, 1, 0)
label.BackgroundTransparency = 1
label.Text = "🧲 TEST MAGNET\nHERE!"
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.Font = Enum.Font.FredokaOne
label.TextScaled = true
label.TextStrokeTransparency = 0
label.Parent = billboard

print("🧲 TEST MAGNET at: " .. tostring(testMagnet.Position))
print("   Run forward to Z=-100 to see it!")
