-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/mayor/sh_cfg.lua
Mayor = Mayor or {}

if DarkRP and DarkRP.AddNotifyType then
	DarkRP.AddNotifyType("Mayor", Color(110, 190, 255))
end

-- CP payroll (existing jobtimer) interval is 300s in sv_money.lua — vault bonus uses same tick via Mayor.RunCPPayroll.

-- Mayor vault: flat grant + interest on this interval (seconds).
Mayor.VAULT_TICK = 300
Mayor.VAULT_GRANT = 5000
-- Multiplier applied every VAULT_TICK (1.05 = +5%).
Mayor.VAULT_INTEREST_MULT = 1.05
Mayor.VAULT_MAX = 10000000

-- ATM tax + savings interest cycle (seconds) — 20 minutes.
Mayor.BANK_CYCLE = 20 * 60

-- Tax slider: 0 .. MAX_TAX_PERCENT (interpreted as hundredths of a percent, e.g. 0.005 => 0.005%).
Mayor.MAX_TAX_PERCENT = 0.005

-- Interest slider: 0 .. MAX_INTEREST_PERCENT (whole percent per cycle, e.g. 10 => 10%).
Mayor.MAX_INTEREST_PERCENT = 10

Mayor.NET_COOLDOWN = 0.75
-- Seconds between applying ATM tax or interest changes (each has its own timer).
Mayor.ECON_RATE_CHANGE_COOLDOWN = 30

-- Client receiver for Mayor.PublicRates lives in `base/player/sh_entityvars.lua` (always loaded).

-- Optional static vault spawns (like ATM.SPAWNS). Leave empty to spawn manually.
Mayor.VAULT_SPAWNS = Mayor.VAULT_SPAWNS or {
	{
		pos = Vector(-3866.062500, 173.375000, 60.187500),
		ang = Angle(0, 0, 0),
	},
}

-- `mayor_city_board` map spawns (InitPostEntity + PostCleanupMap).
Mayor.BOARD_SPAWNS = Mayor.BOARD_SPAWNS or {
	{ pos = Vector(-185, -1464, -29), ang = Angle(0, 0, 0) },
	{ pos = Vector(-1058, -167, -39), ang = Angle(0, 180, 0) },
}

-- Physical vault prop (`cloud_mayor_vault`): bodygroup 1 fill level by city vault balance.
-- Same logic as ascending tiers: <= [1] is emptyest, > [7] is fullest (bodygroup index 7).
Mayor.VAULT_BODYGROUP_LEVELS = Mayor.VAULT_BODYGROUP_LEVELS or {
	50000,
	150000,
	300000,
	500000,
	1000000,
	2500000,
	5000000,
}

-- 3D2D UI on the safe: hide text beyond this distance (world units).
Mayor.VAULT_3D2D_MAX_DIST = Mayor.VAULT_3D2D_MAX_DIST or 400

-- Vault raid: using the safe starts a hold.
Mayor.VAULT_RAID_DURATION = Mayor.VAULT_RAID_DURATION or (2 * 60)
Mayor.VAULT_RAID_DISTANCE = Mayor.VAULT_RAID_DISTANCE or 170
Mayor.VAULT_RAID_COOLDOWN = Mayor.VAULT_RAID_COOLDOWN or (10 * 60)

if Cloud and Cloud.Questions and Cloud.Questions.Register then
	Cloud.Questions.Register("join_cp_mission", "Mission", "Join %s mission?", 1, true, 45)
end

