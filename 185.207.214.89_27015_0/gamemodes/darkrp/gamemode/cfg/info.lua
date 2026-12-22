-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cfg/info.lua
local info = {

	rp_bangclaw_winter_v2 = {
		MaxSlots = 128,
		ServerIP = '46.174.50.112:27015',
		AltServerIP = '46.174.50.112:27015',
		ChatPrefix = 'SlowDRP',

	}

}



_G.info = info[game.GetMap()]

-- _G.info.TeamSpeakIP = 'ts.superiorservers.co'
