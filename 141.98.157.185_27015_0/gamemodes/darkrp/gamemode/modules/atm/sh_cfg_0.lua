-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/atm/sh_cfg.lua
ATM = ATM or {}

if DarkRP and DarkRP.AddNotifyType then
	DarkRP.AddNotifyType("ATM", Color(235, 200, 90))
end

-- Basic limits / interaction
ATM.USE_DISTANCE_SQR = 95 * 95
ATM.SCREEN_DISTANCE_SQR = 170 * 170

-- Net spam / hacked clients: separate cooldowns for read vs money mutations.
ATM.NET_COOLDOWN_READ = 0.75
-- Between deposit / withdraw / send (seconds). Withdraw/send skip this when Cloud.DevMode or Cloud.QAMode.
ATM.NET_COOLDOWN_MUTATE = 30

-- Bank-to-bank send: recipient receives the entered amount; sender pays amount + round(amount * rate).
ATM.SEND_TRANSFER_FEE_RATE = 0.03

-- Withdraw / send (per operation).
ATM.MIN_AMOUNT = 1
ATM.MAX_AMOUNT = 1000000000

-- Deposit only (wallet -> bank).
ATM.MIN_DEPOSIT = 1000
ATM.MAX_DEPOSIT = 1000000000

-- Quick amount buttons on the ATM screen (client UI).
ATM.PRESET_AMOUNTS = ATM.PRESET_AMOUNTS or {50000, 100000, 500000, 1000000}

-- 3D2D screen tuning (per-ATM entity)
ATM.SCREEN_SCALE = 0.06
ATM.SCREEN_W = 510
ATM.SCREEN_H = 405

-- Client PlayerButtonDown can repeat while a key is held; throttle typed input (seconds).
ATM.INPUT_COOLDOWN = 0.15

-- Optional static spawns (see sv_atm.lua InitPostEntity). Each: { pos = Vector(...), ang = Angle(...) }.
ATM.SPAWNS = ATM.SPAWNS or {
	{ pos = Vector(-2969.187500, -1542.937500, -137.593750), ang = Angle(0, 0, 0) },
	{ pos = Vector(-4899.281250, 649.781250, -123.375000), ang = Angle(0, 90, 0) },
	{ pos = Vector(-1402.656250, -7553.187500, -112.218750), ang = Angle(0, 88.989, 0) },
	{ pos = Vector(438.281250, -1135.687500, -121.218750), ang = Angle(0, 90, 0) },
	{ pos = Vector(334.187500, -1795.781250, -128.750000), ang = Angle(0, 180, 0) },
	{ pos = Vector(-1598.187500, 138.656250, -115.062500), ang = Angle(0, 0, 0) },
	{ pos = Vector(1.781250, 2737.343750, -126.093750), ang = Angle(0, -1.522, 0) },
	{ pos = Vector(2959.343750, 2521.781250, -115.968750), ang = Angle(0, 88.770, 0) },
	{ pos = Vector(33.781250, 6078.156250, -130.593750), ang = Angle(0, 0, 0) },
	{ pos = Vector(-3968.375000, -9412.781250, -119.593750), ang = Angle(0, -90, 0) },
	{ pos = Vector(-193.468750, 3790.187500, -622.500000), ang = Angle(0, -90, 0) },
}


