local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer

-- Background Music (continuous)
local bgMusic = Instance.new("Sound")
bgMusic.Name = "BackgroundMusic"
bgMusic.SoundId = "rbxassetid://9044545570"
bgMusic.Volume = 0.3
bgMusic.Looped = true
bgMusic.Parent = SoundService
bgMusic:Play()

print("Background music started!")
