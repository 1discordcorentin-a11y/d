-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/mining/sh_boulder.lua
Mining.Boulder = {
	Class = "mining_boulder",
	Tool = "weapon_jackhammer_sd",
	Health = 2000,
	Ores = 24,
	Luck = 30,
	MinMiners = 2,
	MinerWindow = 1.5,
	HealDelay = 10,
	HealRate = 50,
	Lifetime = 900,
	MinDelay = 1200,
	MaxDelay = 1800,
	QADelay = 15,
	ClearRadius = 80,
	Spots = {
		[Cloud.MapName] = {
			{Vector(4228, 739, -546), "the mine"},
			{Vector(4199, 1714, -556), "the mine"},
			{Vector(3368, 692, -537), "the mine"},
			{Vector(-5955, -6130, -195), "the quarry"},
		},
	},
}

