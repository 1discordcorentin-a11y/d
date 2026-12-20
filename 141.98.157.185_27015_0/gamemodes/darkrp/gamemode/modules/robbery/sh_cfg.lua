-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/robbery/sh_cfg.lua
Cloud.Robbery = Cloud.Robbery or {}

Cloud.Robbery.GoldPrice = 5000
Cloud.Robbery.MaxGold = 10

Cloud.Robbery.Sayings = {
    [1] = "You cannot start a robbery. There must be 10 players online and 1 CPs.",
    [2] = "The bank is being robbed!",
    [4] = "You lost all your gold.",
    [5] = "Civil protection successfuly defended a robbery, your money is safe!",
    [6] = "You cannot carry anymore gold!",
    [7] = "The bank vault is being drilled!",
    [8] = "You cannot start a robbery. There must be 10 players online."
}

Cloud.Robbery.BankPositions = {
    {pos = Vector(-3690.937500, 646.656250, 80.312500), ang = Angle(0, -90, 0)},
	{pos = Vector(-3112.156250, -1529.968750, -459.531250), ang = Angle(0, -178.874, 0)}
}

Cloud.Robbery.Terms = {
    ["cannot_start"] = 1,
    ["start_robbery"] = 2,
    ["lost_gold"] = 4,
    ["cp_success"] = 5,
    ["max_gold"] = 6,
    ["vault_drill"] = 7,
    ["cannot_start_gold"] = 8
}

Cloud.Robbery.Vault = {
    Positions = {
        {pos = Vector(-3046.1875, -1906.9375, -441.125), ang = Angle(0.0054931640625, 179.97253417969, -0.0054931640625)},
        {pos = Vector(-3044.96875, -1790.0625, -440.96875), ang = Angle(0, 179.98901367188, 0)}
    },
    PrintersPerDoor = 2,
    IncomePerPrint = 5000,
    PrintIntervalSeconds = 600,
    StoredCapPerPrinter = 100000,
    DrillSeconds = Cloud.TestMode && 5 || 45,
    OpenSeconds = 60,
    CooldownSeconds = (Cloud.QAMode || Cloud.DevMode) && 300 || 3600,
    EjectDespawnSeconds = 2400,
    ShelfRespawnSeconds = Cloud.TestMode && 20 || 300
}

Cloud.IncludeSV("sv_robbery.lua")
Cloud.IncludeCL("cl_robbery.lua")

Prices.Register("gold", 800, 8000, 30, 800)
