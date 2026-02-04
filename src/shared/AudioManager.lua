local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local AudioManager = {}
AudioManager.CurrentMusic = nil

-- Theme music IDs (using royalty-free Roblox audio)
local THEME_MUSIC = {
	OpenRoad = "rbxassetid://1846458016", -- Upbeat electronic
	Town = "rbxassetid://1837849285", -- Urban beats
	Jungle = "rbxassetid://1837461800", -- Tropical rhythm
	Desert = "rbxassetid://1841647093", -- Middle eastern vibe
	Snow = "rbxassetid://1842652394", -- Calm winter theme
}

-- Sound effect IDs
local SOUND_FX = {
	CoinCollect = "rbxassetid://12221967",
	RingCollect = "rbxassetid://12222030",
	Roll = "rbxassetid://9125402735",
	Jump = "rbxassetid://12222084",
	Boost = "rbxassetid://12222095",
}

function AudioManager.PlayThemeMusic(themeName)
	-- Stop current music
	if AudioManager.CurrentMusic then
		AudioManager.CurrentMusic:Stop()
		AudioManager.CurrentMusic:Destroy()
	end
	
	-- Play new theme
	local musicId = THEME_MUSIC[themeName]
	if musicId then
		local music = Instance.new("Sound")
		music.Name = "ThemeMusic"
		music.SoundId = musicId
		music.Volume = 0.4
		music.Looped = true
		music.Parent = SoundService
		music:Play()
		
		AudioManager.CurrentMusic = music
		print("Playing theme:", themeName)
	end
end

function AudioManager.PlaySound(soundName, parent, properties)
	local soundId = SOUND_FX[soundName]
	if soundId then
		local sound = Instance.new("Sound")
		sound.SoundId = soundId
		sound.Volume = properties and properties.Volume or 0.5
		sound.Parent = parent or SoundService
		sound:Play()
		
		game.Debris:AddItem(sound, 2)
		return sound
	end
end

return AudioManager
