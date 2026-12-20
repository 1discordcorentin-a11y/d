-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/shared/config/ch_purge_config.lua
--[[
	GENERAL
--]]
CH_Purge.Config.Language = "en" -- en, fr, de, da, tr

CH_Purge.Config.NotificationTime = 10 -- How long do darkrp notifications last for?

CH_Purge.Config.DistanceTo3D2D = 1000000 -- Distance between players and 3d2d to display.

CH_Purge.Config.EnableMenuChatCommand = true -- Do we want to enable a chat command to open the purge menu?
CH_Purge.Config.MenuChatCommand = "!purge" -- What is the chat command to open the purge menu (if enabled)

CH_Purge.Config.EnableInfoMenu = true -- Should we enable the purge information menu?
CH_Purge.Config.InfoMenuChatCommand = "!purgeinfo" -- What is the chat command to open it?

CH_Purge.Config.KillsRequiredToCountAliveTime = 1 -- How many kills do we require a player to get during the purge in order to count their alive time at the end of the purge? (To avoid AFKers)

-- Permanent purge entities spawned on every map load.
CH_Purge.Config.MapEntities = {
	{class = "ch_purge_leaderboard", pos = Vector(-317.96875, -1903.050049, -129.455139), ang = Angle(0, -90, 0)},
	{class = "ch_purge_npc", pos = Vector(1710, -1440, -195), ang = Angle(0, 90, 0)},
}

CH_Purge.Config.EnablePurgeSpecificSpawns = true -- If this is enabled players will spawn in a random pre-defined location from the list below DURING THE PURGE ONLY.
CH_Purge.Config.MovePlayerPositionDelay = 0.05 -- There has to be a small delay when teleporting them to their new spawn. You might need to increase this if you have other systems that overwrites spawn positions in DarkRP!
// 2501.113037 920.038391 -57.093506
// 2664.347412 3225.155518 -23.077393
// 2354.988281 6661.367676 -12.684525
// 198.345642 6882.862793 -49.923973
// 189.544846 3766.315918 3.271400
//  189.930084 1172.903931 -23.820801
// -3568.405518 1379.573853 -26.606819
// -2688.246826 -5849.364746 -70.257217
// -843.957520 -7009.539551 -73.239014
// 3796.606445 -3713.433105 -152.259109
// 874.394043 -550.759338 -107.593750
// 7.593083 -1913.477661 -79.091202
CH_Purge.Config.PurgeOverwrittenSpawns = { -- A list of random spawn points choosen if enabled above.
	Vector(2501.113037, 920.038391, -57.093506),
	Vector(2664.347412, 3225.155518, -23.077393),
	Vector(2354.988281, 6661.367676, -12.684525),
	Vector(198.345642, 6882.862793, -49.923973),
	Vector(189.544846, 3766.315918, 3.271400),
	Vector(189.930084, 1172.903931, -23.820801),
	Vector(-3568.405518, 1379.573853, -26.606819),
	Vector(-2688.246826, -5849.364746, -70.257217),
	Vector(-843.957520, -7009.539551, -73.239014),
	Vector(3796.606445, -3713.433105, -152.259109),
	Vector(874.394043, -550.759338, -107.593750),
	Vector(7.593083, -1913.477661, -79.091202)
}
--[[
	ADMIN
--]]
CH_Purge.Config.AdminUsergroups = { -- Usergroups that you categorise as admins. Supports admin mods that supports ply:GetUserGroup() - most admins most does this apart from ServerGuard!
	["owner"] = true,
	["superadmin"] = true,
	["admin"] = true,
}

--[[
	PURGE PHASES
--]]
CH_Purge.Config.PurgeMode = "Interval" -- CHOOSE BETWEEN 3 OPTIONS. "Interval" or "OS" or "Manual" - ch_purge_startpurge in console

CH_Purge.Config.RequiredPlayers = 5 -- How many players are required for a purge to start when countdown hits 0?

CH_Purge.Config.PurgeInterval = 3200 -- Start a new purge every x seconds
CH_Purge.Config.CountdownTime = 120 -- How many seconds is the countdown running? This allows players to return to their homes. (SHOULD BE AT LEAST 60 SECONDS TO ALLOW PLAYING THE ANNOUNCEMENT SOUND)
CH_Purge.Config.PurgeDuration = 300 -- How long does a purge last?

CH_Purge.Config.OSTimeToStartPurgeAt = "20:00" -- If purge mode is set to OS then when this time hits then it will start the purge on your server (This is using the 24-hour clock.)
CH_Purge.Config.OSTimeTimezone = "UTC" -- If you are using OS time, then define at what timezone the start time above is in (the zone of your server probably)

CH_Purge.Config.UnarrestAllOnStart = false -- Should we unarrest all players when the purge starts?

CH_Purge.Config.AdjustedHealthDuringPurge = 0-- The players HP will be set to this during purge (also on respawn/job change). SET TO 0 TO DISABLE
CH_Purge.Config.AdjustedArmorDuringPurge = 0 -- The players armor will be set to this during purge (also on respawn/job change). SET TO 0 TO DISABLE

CH_Purge.Config.EnablePurgeSounds = true -- Should purge sounds (announcement, sirens) play when the phases switch?

CH_Purge.Config.PhaseSounds = { -- Sounds for the different phases of the purge. Announcement plays when the countdown starts, start is when the purge starts and end is when it finishes.
	["Announcement"] = "craphead_scripts/ch_purge/announcement.mp3",
	["Start"] = "craphead_scripts/ch_purge/siren_start.mp3",
	["End"] = "craphead_scripts/ch_purge/siren_end.mp3",
}

CH_Purge.Config.GodModeTeams = { -- These teams will have godmode during the purge and are immune. You can also put MRS ranks here by their name.
	["Mayor"] = true,
	-- ["Police Chief"] = true,
}

CH_Purge.Config.DemoteOnStart = { -- Demote players with these teams when the purge starts (ALSO BLACKLISTS THESE TEAMS DURING PURGE)
	["Fire Fighter"] = true,
	["Fire Fighter Chief"] = true,
}

CH_Purge.Config.GiveWeaponsDuringPurge = false -- Should we give weapons to players when the purge starts?
CH_Purge.Config.WeaponsOnSpawn = { -- Give the following weapons and ammo on player spawn during the purge.
	[1] = {
		Class = "weapon_pistol",
		AmmoType = "pistol",
		AmmoAmount = 100,
	},
	[2] = {
		Class = "weapon_pistol",
		AmmoType = "pistol",
		AmmoAmount = 100,
	},
	[3] = {
		Class = "weapon_pistol",
		AmmoType = "pistol",
		AmmoAmount = 100,
	},
}
CH_Purge.Config.StripPurgeWeaponsOnEnd = true -- Should we strip all weapons given for purge when the purge ends?
CH_Purge.Config.DisableDropPurgeWeapons = true -- Aside from the WeaponDrop disable config below, this will be specifically for those weapons given in table above.

--[[
	ROUND STATS
--]]
CH_Purge.Config.ChatBroadcastRoundWinners = true -- Should we mention most kills, most deaths and most time alive in the chat when a round ends?
CH_Purge.Config.ShowRoundWinnerMenu = true -- Should we open a menu showing who got the most kills, most deaths and most time alive when a round ends?

--[[
	PURGE SHOP / POINTS
--]]
CH_Purge.Config.EnablePurgeShop = false -- Should the purge shop be enabled/disabled?

CH_Purge.Config.DefaultPoints = 100 -- How many purge points does players start with?

CH_Purge.Config.RankPointsMultiplier = { -- How much points is multiplied when receiving it based on their rank. Any other rank just returns 1 (normal amounts)
	["owner"] = 3
}

--[[
	PURGE DISABLE ACTIONS
--]]
CH_Purge.Config.DisableActions = { -- You can disable certain actions in DarkRP when the purge is active with the below configs.
	["PropSpawn"] = false,
	["Toolgun"] = false,
	["Wanted"] = true,
	["Warrant"] = true,
	["Arrest"] = true,
	["WeaponSwitch"] = false,
	["WeaponDrop"] = false,
}

CH_Purge.Config.DisabledPurgeWeapons = { -- These weapons are not allowed during the purge (if WeaponSwitch is set to true above)
	["weapon_bazoka"] = true,
	["weapon_ak472"] = true,
}

--[[
	PURGE REWARDS
	You can set a reward to 0 to disable it.
--]]
CH_Purge.Config.Rewards = {
	["Points"] = { -- Define point rewards for the purge
		Kills = 150, -- Given per kill during the purge
		Lockpicking = 250, -- Given per succesful lockpicking during the purge
		TimeAlivePerMin = 20, -- How many points to get for the streak you stayed alive?
		MostKills = 5000, -- Give a bonus at the end of the purge to the most kills
		MostTimeAlive = 5000, -- Give a bonus at the end of the purge to the longest time alive.
	},
	["Money"] = { -- Define darkrp money rewards for the purge
		Kills = 150,
		Lockpicking = 250,
		TimeAlivePerMin = 20,
		MostKills = 5000,
		MostTimeAlive = 5000,
	},
	["XP"] = { -- Define XP rewards for the purge
		Kills = 150,
		Lockpicking = 250,
		TimeAlivePerMin = 20,
		MostKills = 5000,
		MostTimeAlive = 5000,
	},
}

--[[
	PURGE NPC
--]]
CH_Purge.Config.NPCModel = {
	"models/Eli.mdl",
	"models/Kleiner.mdl",
	"models/odessa.mdl",
	"models/Eli.mdl",
}

CH_Purge.Config.DrawDetailed3D2D = true -- Draw the detailed 3d2d hud above the purge NPC?
CH_Purge.Config.DrawSimplistc3D2D = false -- Or draw a simplistic 3d2d above the purge npc?

--[[
	PURGE HUD
--]]
CH_Purge.Config.ShowNextPurgeCountdownHUD = false-- Should the HUD display the "next purge in" timer on the HUD when purge is inactive? Normally it only draws countdown and active timer.

CH_Purge.Config.HUDPositionX = 0.4 -- Sets the X position of the purge HUD
CH_Purge.Config.HUDPositionY = 0.025 -- Sets the Y position

--[[
	STORMFOX2 SUPPORT
--]]
CH_Purge.Config.UseSF2Support = true -- Use SF2 support if installed?

CH_Purge.Config.WeatherOnStart = "Rain" -- What weather should we change to when the purge starts? Clear, Cloudy, Rain, Fog, Sandstorm, Radioactive, Lava
CH_Purge.Config.WeatherIntense = 1 -- How intense should the weather be? It can be decimals as well. Normally anything between 0.1 and 2 should be fine.

CH_Purge.Config.EnableThunderOnStart = true -- Should we enable thunder when the purge starts?
CH_Purge.Config.ThunderIntense = 6 -- How intense should the thunders be? A number between 1 and 6

CH_Purge.Config.ChangeTimeOnStart = true -- Should we change the stormfox time when purge starts?
CH_Purge.Config.TimeOnStart = "22:00" -- What time of the day should we change to when the purge starts?

CH_Purge.Config.ChangeTimeOnEnd = false -- Should we change the stormfox time when the purge ends?
CH_Purge.Config.TimeOnEnd = "10:00" -- What time of the day should we change to when the purge ends?
