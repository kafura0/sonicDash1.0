--[[
	DEV TELEPORT
	Chat commands for quickly jumping between zones during development.

	Commands (type in Roblox chat):
	  /zone city     → teleport to City Zone
	  /zone jungle   → teleport to Jungle Zone
	  /zone desert   → teleport to Desert Zone
	  /zone snow     → teleport to Snow Zone
	  /zone cyber    → teleport to Cyber Zone
	  /zone list     → print all zone names in output

	Remove or disable this script before publishing.
]]

local Players = game:GetService("Players")

-- Zone teleport destinations (match zone center positions)
local ZONES = {
	city   = { pos = Vector3.new(0, 5,     0),     name = "🏙️ City Zone"   },
	jungle = { pos = Vector3.new(0, 5, -3000),     name = "🌴 Jungle Zone"  },
	desert = { pos = Vector3.new(0, 5, -5500),     name = "🏜️ Desert Zone"  },
	snow   = { pos = Vector3.new(0, 5, -8000),     name = "❄️ Snow Zone"    },
	cyber  = { pos = Vector3.new(0, 5, -10500),    name = "🤖 Cyber Zone"   },
}

local function teleportToZone(player, zoneName)
	zoneName = zoneName:lower()

	if zoneName == "list" then
		print("📍 Available zones:")
		for id, z in pairs(ZONES) do
			print("   /zone " .. id .. "  →  " .. z.name)
		end
		return
	end

	local zone = ZONES[zoneName]
	if not zone then
		warn("❌ Unknown zone: '" .. zoneName .. "'. Type /zone list for options.")
		return
	end

	local character = player.Character
	if not character then return end
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	root.CFrame = CFrame.new(zone.pos)

	-- Also apply the world rules so multipliers + speed update
	local worldChanged = game:GetService("ReplicatedStorage"):FindFirstChild("WorldChanged")
	if worldChanged then
		-- Mirror what WorldManager does
		local hum = character:FindFirstChild("Humanoid")
		local speedMults = { city=1.0, jungle=1.2, desert=1.4, snow=1.6, cyber=2.0 }
		local coinMults  = { city=1.0, jungle=1.5, desert=2.0, snow=2.5, cyber=3.0 }
		local icons      = { city="🏙️", jungle="🌴", desert="🏜️", snow="❄️", cyber="🤖" }
		local difficulties = { city=1, jungle=2, desert=3, snow=4, cyber=5 }

		if hum then
			hum.WalkSpeed = 30 * (speedMults[zoneName] or 1)
		end

		player:SetAttribute("CurrentWorld",    zoneName)
		player:SetAttribute("SpeedMultiplier", speedMults[zoneName] or 1)
		player:SetAttribute("CoinMultiplier",  coinMults[zoneName]  or 1)
		player:SetAttribute("Difficulty",      difficulties[zoneName] or 1)

		worldChanged:FireClient(player, {
			id             = zoneName,
			name           = zone.name,
			icon           = icons[zoneName] or "🌍",
			speedMultiplier = speedMults[zoneName] or 1,
			coinMultiplier  = coinMults[zoneName]  or 1,
			difficulty      = difficulties[zoneName] or 1,
		})
	end

	print("✈️ " .. player.Name .. " teleported to " .. zone.name)
end

-- Listen for chat commands
Players.PlayerAdded:Connect(function(player)
	player.Chatted:Connect(function(message)
		local cmd, arg = message:match("^/zone%s+(%S+)$"), nil
		if not cmd then
			cmd = message:match("^/zone%s+(%S+)")
		end
		-- simpler parse
		local parts = message:lower():split(" ")
		if parts[1] == "/zone" and parts[2] then
			teleportToZone(player, parts[2])
		end
	end)
end)

-- Also handle players already in the game when script loads
for _, player in ipairs(Players:GetPlayers()) do
	player.Chatted:Connect(function(message)
		local parts = message:lower():split(" ")
		if parts[1] == "/zone" and parts[2] then
			teleportToZone(player, parts[2])
		end
	end)
end

print("🗺️ DevTeleport ready — type /zone <name> in chat to jump to any zone")
print("   Zones: city | jungle | desert | snow | cyber | list")
