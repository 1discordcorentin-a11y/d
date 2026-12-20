-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/pings/sh_cfg.lua
Pings = Pings or {}

Pings.SECONDS = 30
Pings.COOLDOWN = 1

Pings.Types = {
	go = {label = "Go here", color = Color(120, 200, 255)},
	enemy = {label = "Enemy here", color = Color(230, 80, 80)},
	help = {label = "Need help", color = Color(240, 200, 60)},
	death = {label = "Died here", color = Color(200, 200, 200), automatic = true},
}

