-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/ffa/sh_config.lua
FFA = FFA or {}
FFA.Config = FFA.Config or {}

FFA.Config.MaxKillsToWin = 30
FFA.Config.RespawnTime = 3

FFA.Config.XP = {
    Kill = 50,
    Headshot = 25,
    FirstBlood = 100,
    MaxLevel = 100,
}

FFA.Config.XPPerLevel = {}
for i = 1, FFA.Config.XP.MaxLevel do
    FFA.Config.XPPerLevel[i] = math.floor(250 * (i ^ 1.8))
end

FFA.Config.WeaponUnlocks = {

    ["m9k_ak47"]        = { name = "AK-47",         level = 1,  category = "Assault Rifles",  armor = 100 },
    ["m9k_m4a1"]        = { name = "M4A1",           level = 1,  category = "Assault Rifles",  armor = 100 },
    ["m9k_ak74"]        = { name = "AK-74",          level = 3,  category = "Assault Rifles",  armor = 100 },
    ["m9k_fal"]         = { name = "FN FAL",         level = 5,  category = "Assault Rifles",  armor = 100 },
    ["m9k_acr"]         = { name = "ACR",            level = 8,  category = "Assault Rifles",  armor = 100 },
    ["m9k_scar"]        = { name = "SCAR-H",         level = 12, category = "Assault Rifles",  armor = 100 },
    ["m9k_auga3"]       = { name = "AUG A3",         level = 16, category = "Assault Rifles",  armor = 100 },
    ["m9k_famas"]       = { name = "FAMAS",          level = 20, category = "Assault Rifles",  armor = 100 },
    ["m9k_l85"]         = { name = "L85A2",          level = 25, category = "Assault Rifles",  armor = 100 },
    ["m9k_g36"]         = { name = "G36",            level = 30, category = "Assault Rifles",  armor = 100 },
    ["m9k_tar21"]       = { name = "TAR-21",         level = 35, category = "Assault Rifles",  armor = 100 },
    ["m9k_winchester73"] = { name = "Winchester 73", level = 40, category = "Assault Rifles",  armor = 100 },

    ["m9k_mp9"]         = { name = "MP9",            level = 1,  category = "SMGs",            armor = 75 },
    ["m9k_smgp90"]      = { name = "P90",            level = 4,  category = "SMGs",            armor = 75 },
    ["m9k_ump45"]       = { name = "UMP-45",         level = 7,  category = "SMGs",            armor = 75 },
    ["m9k_bizonp19"]    = { name = "Bizon",          level = 10, category = "SMGs",            armor = 75 },
    ["m9k_mp7"]         = { name = "MP7",            level = 14, category = "SMGs",            armor = 75 },
    ["m9k_mp40"]        = { name = "MP40",           level = 18, category = "SMGs",            armor = 75 },
    ["m9k_uzi"]         = { name = "UZI",            level = 22, category = "SMGs",            armor = 75 },
    ["m9k_kac_pdw"]     = { name = "KAC PDW",        level = 28, category = "SMGs",            armor = 75 },
    ["m9k_sten"]        = { name = "STEN",           level = 33, category = "SMGs",            armor = 75 },
    ["m9k_vikhr"]       = { name = "Vikhr",          level = 38, category = "SMGs",            armor = 75 },

    ["m9k_intervention"] = { name = "Intervention",  level = 2,  category = "Snipers",         armor = 100 },
    ["m9k_m24"]         = { name = "M24 Sniper",     level = 6,  category = "Snipers",         armor = 100 },
    ["m9k_psg1"]        = { name = "PSG-1",          level = 11, category = "Snipers",         armor = 100 },
    ["m9k_m98b"]        = { name = "Barrett M98B",   level = 17, category = "Snipers",         armor = 100 },
    ["m9k_m14sp"]       = { name = "M14",            level = 24, category = "Snipers",         armor = 100 },
    ["m9k_svt40"]       = { name = "SVT-40",         level = 32, category = "Snipers",         armor = 100 },
    ["bb_awp"]          = { name = "AWP",            level = 42, category = "Snipers",         armor = 100 },

    ["m9k_mossberg590"]  = { name = "Mossberg 590",  level = 1,  category = "Shotguns",        armor = 75 },
    ["m9k_remington870"] = { name = "Remington 870", level = 5,  category = "Shotguns",        armor = 75 },
    ["m9k_m3"]           = { name = "Benelli M3",    level = 9,  category = "Shotguns",        armor = 75 },
    ["m9k_jackhammer"]   = { name = "Jackhammer",    level = 15, category = "Shotguns",        armor = 75 },
    ["m9k_spas12"]       = { name = "SPAS-12",       level = 21, category = "Shotguns",        armor = 75 },
    ["m9k_striker12"]    = { name = "Striker 12",     level = 27, category = "Shotguns",        armor = 75 },
    ["m9k_1887winchester"] = { name = "Winchester 1887", level = 34, category = "Shotguns",    armor = 75 },

    ["m9k_deagle"]       = { name = "Desert Eagle",  level = 1,  category = "Pistols",         armor = 50 },
    ["m9k_colt1911"]     = { name = "Colt 1911",     level = 3,  category = "Pistols",         armor = 50 },
    ["m9k_m92beretta"]   = { name = "M92 Beretta",   level = 6,  category = "Pistols",         armor = 50 },
    ["m9k_sig_p229r"]    = { name = "SIG P229R",     level = 10, category = "Pistols",         armor = 50 },
    ["m9k_ragingbull"]   = { name = "Raging Bull",   level = 15, category = "Pistols",         armor = 50 },
    ["m9k_luger"]        = { name = "Luger P08",     level = 20, category = "Pistols",         armor = 50 },
    ["m9k_remington1858"] = { name = "Remington 1858", level = 26, category = "Pistols",      armor = 50 },

    ["m9k_m60"]          = { name = "M60",           level = 15, category = "LMGs",            armor = 100 },
    ["m9k_pkm"]          = { name = "PKM",           level = 25, category = "LMGs",            armor = 100 },
    ["m9k_minigun"]      = { name = "Minigun",       level = 45, category = "LMGs",            armor = 100 },
}

FFA.Config.Killstreaks = {
    [3]  = { name = "UAV",       description = "Reveal all enemy positions on the minimap for 30 seconds.", level = 1,  duration = 30 },
    [5]  = { name = "Airstrike", description = "Call in an airstrike at your crosshair position.",          level = 10, duration = 40 },
    [7]  = { name = "Speed",     description = "Gain 50% movement speed boost for 15 seconds.",             level = 15, duration = 15 },
    [10] = { name = "Armor",     description = "Grant yourself 200 armor and 50 bonus HP for 30 seconds.",  level = 25, duration = 30 },
    [15] = { name = "Nuke",      description = "Kill all enemy FFA players. Ends the match.",               level = 40, duration = 0 },
}

FFA.Config.Camos = {

    [1]  = { name = "Desert Sand",       tier = 1, kills = 0,    color = Color(194, 178, 128), material = "ffa/camos/1" },
    [2]  = { name = "Forest Green",      tier = 1, kills = 10,   color = Color(34, 139, 34), material = "ffa/camos/2" },
    [3]  = { name = "Arctic White",      tier = 1, kills = 25,   color = Color(240, 240, 240), material = "ffa/camos/3" },
    [4]  = { name = "Mud Brown",         tier = 1, kills = 40,   color = Color(139, 90, 43), material = "ffa/camos/4" },
    [5]  = { name = "Steel Grey",        tier = 1, kills = 60,   color = Color(113, 121, 126), material = "ffa/camos/5" },
    [6]  = { name = "Navy Blue",         tier = 1, kills = 80,   color = Color(0, 0, 128), material = "ffa/camos/6" },
    [7]  = { name = "Olive Drab",        tier = 1, kills = 100,  color = Color(107, 142, 35), material = "ffa/camos/7" },
    [8]  = { name = "Tan",               tier = 1, kills = 125,  color = Color(210, 180, 140), material = "ffa/camos/8" },
    [9]  = { name = "Charcoal",          tier = 1, kills = 150,  color = Color(54, 69, 79), material = "ffa/camos/9" },

    [10] = { name = "Digital Urban",     tier = 2, kills = 175,  color = Color(128, 128, 128), material = "ffa/camos/10" },
    [11] = { name = "Digital Woodland",  tier = 2, kills = 200,  color = Color(85, 107, 47), material = "ffa/camos/11" },
    [12] = { name = "Tiger Stripe",      tier = 2, kills = 230,  color = Color(255, 140, 0), material = "ffa/camos/12" },
    [13] = { name = "Snow Drift",        tier = 2, kills = 260,  color = Color(200, 220, 240), material = "ffa/camos/13" },
    [14] = { name = "Red Tiger",         tier = 2, kills = 290,  color = Color(200, 30, 30), material = "ffa/camos/14" },
    [15] = { name = "Blue Tiger",        tier = 2, kills = 320,  color = Color(30, 30, 200), material = "ffa/camos/15" },
    [16] = { name = "Autumn",            tier = 2, kills = 350,  color = Color(200, 100, 30), material = "ffa/camos/16" },
    [17] = { name = "Urban Rubble",      tier = 2, kills = 380,  color = Color(160, 160, 150), material = "ffa/camos/17" },
    [18] = { name = "Hex Grid",          tier = 2, kills = 410,  color = Color(80, 80, 80), material = "ffa/camos/18" },

    [19] = { name = "Carbon Fiber",      tier = 3, kills = 450,  color = Color(40, 40, 40), material = "ffa/camos/19" },
    [20] = { name = "Cherry Blossom",    tier = 3, kills = 500,  color = Color(255, 183, 197), material = "ffa/camos/20" },
    [21] = { name = "Neon Green",        tier = 3, kills = 550,  color = Color(0, 255, 0), material = "ffa/camos/21" },
    [22] = { name = "Electric Blue",     tier = 3, kills = 600,  color = Color(0, 150, 255), material = "ffa/camos/22" },
    [23] = { name = "Magma",             tier = 3, kills = 650,  color = Color(255, 80, 0), material = "ffa/camos/23" },
    [24] = { name = "Ice Crystal",       tier = 3, kills = 700,  color = Color(150, 220, 255), material = "ffa/camos/24" },
    [25] = { name = "Toxic",             tier = 3, kills = 750,  color = Color(0, 200, 0), material = "ffa/camos/25" },
    [26] = { name = "Plasma",            tier = 3, kills = 800,  color = Color(180, 0, 255), material = "ffa/camos/26" },
    [27] = { name = "Coral Reef",        tier = 3, kills = 850,  color = Color(255, 127, 80), material = "ffa/camos/27" },

    [28] = { name = "Dragon Scale",      tier = 4, kills = 900,  color = Color(200, 0, 50), material = "ffa/camos/28" },
    [29] = { name = "Galaxy",            tier = 4, kills = 1000, color = Color(75, 0, 130), material = "ffa/camos/29" },
    [30] = { name = "Obsidian",          tier = 4, kills = 1100, color = Color(20, 20, 30), material = "ffa/camos/30" },
    [31] = { name = "Damascus Steel",    tier = 4, kills = 1200, color = Color(170, 170, 185), material = "ffa/camos/31" },
    [32] = { name = "Void",              tier = 4, kills = 1300, color = Color(10, 0, 20), material = "ffa/camos/32" },
    [33] = { name = "Phoenix",           tier = 4, kills = 1400, color = Color(255, 100, 0), material = "ffa/camos/33" },
    [34] = { name = "Spectral",          tier = 4, kills = 1500, color = Color(100, 255, 200), material = "ffa/camos/34" },
    [35] = { name = "Blood Moon",        tier = 4, kills = 1600, color = Color(180, 0, 0), material = "ffa/camos/35" },
    [36] = { name = "Solar Flare",       tier = 4, kills = 1700, color = Color(255, 200, 0), material = "ffa/camos/36" },

    [37] = { name = "Platinum",          tier = 5, kills = 1800, color = Color(210, 210, 220), material = "ffa/camos/37" },
    [38] = { name = "Emerald",           tier = 5, kills = 2000, color = Color(0, 180, 80), material = "ffa/camos/38" },
    [39] = { name = "Ruby",              tier = 5, kills = 2200, color = Color(220, 20, 60), material = "ffa/camos/39" },
    [40] = { name = "Sapphire",          tier = 5, kills = 2400, color = Color(15, 82, 186), material = "ffa/camos/40" },
    [41] = { name = "Amethyst",          tier = 5, kills = 2600, color = Color(153, 102, 204), material = "ffa/camos/41" },
    [42] = { name = "Topaz",             tier = 5, kills = 2800, color = Color(255, 200, 100), material = "ffa/camos/42" },
    [43] = { name = "Onyx",              tier = 5, kills = 3000, color = Color(15, 15, 15), material = "ffa/camos/43" },
    [44] = { name = "Opal",              tier = 5, kills = 3200, color = Color(200, 200, 255), material = "ffa/camos/44" },
    [45] = { name = "Titanium",          tier = 5, kills = 3500, color = Color(190, 195, 199), material = "ffa/camos/45" },

    [46] = { name = "Aether",            tier = 6, kills = 4000, color = Color(200, 255, 255), material = "ffa/camos/46" },
    [47] = { name = "Supernova",         tier = 6, kills = 4500, color = Color(255, 100, 200), material = "ffa/camos/47" },
    [48] = { name = "Quantum",           tier = 6, kills = 5000, color = Color(0, 255, 255), material = "ffa/camos/48" },
    [49] = { name = "Singularity",       tier = 6, kills = 5500, color = Color(30, 0, 50), material = "ffa/camos/49" },
    [50] = { name = "Antimatter",        tier = 6, kills = 6000, color = Color(100, 0, 150), material = "ffa/camos/50" },
    [51] = { name = "Celestial",         tier = 6, kills = 7000, color = Color(255, 255, 200), material = "ffa/camos/51" },
    [52] = { name = "Eternal",           tier = 6, kills = 8000, color = Color(255, 215, 0), material = "ffa/camos/52" },
    [53] = { name = "Transcendent",      tier = 6, kills = 10000, color = Color(255, 255, 255), material = "ffa/camos/53" },
}

FFA.Config.MasteryCamos = {
    { name = "Silver",   kills = 500,  color = Color(192, 192, 192), material = "ffa/camos/54" },
    { name = "Gold",     kills = 1000, color = Color(255, 215, 0), material = "ffa/camos/55" },
    { name = "Ultimate", kills = 2500, color = Color(255, 50, 50), material = "ffa/camos/56" },
}

FFA.Config.AllWeaponsCamo = {
    name = "Dark Matter",
    killsPerWeapon = 250,
    color = Color(100, 0, 200),
    material = "ffa/camos/57",
}

FFA.Config.Ranks = {
    ["User"]       = { multiplier = 1.0,  color = Color(200, 200, 200) },
    ["VIP"]        = { multiplier = 1.25, color = Color(50, 200, 50) },
    ["UltimateVIP"] = { multiplier = 1.5, color = Color(255, 215, 0) },
}

FFA.Config.Duel = {
    MaxArenas = 5,
    MaxKills = 10,
}

FFA.Config.Stats = {
    Health = 100,
    Armor = 100,
    WalkSpeed = 200,
    RunSpeed = 300,
    JumpPower = 200,
}

FFA.Config.CategoryOrder = { "Assault Rifles", "SMGs", "Snipers", "Shotguns", "Pistols", "LMGs" }

FFA.Config.SpawnModels = {
    "models/player/Group03/male_01.mdl",
    "models/player/Group03/male_02.mdl",
    "models/player/Group03/male_03.mdl",
    "models/player/Group03/male_04.mdl",
    "models/player/Group03/male_05.mdl",
    "models/player/Group03/male_06.mdl",
    "models/player/Group03/male_07.mdl",
    "models/player/Group03/male_08.mdl",
    "models/player/Group03/male_09.mdl",
    "models/player/Group03/female_01.mdl",
    "models/player/Group03/female_02.mdl",
    "models/player/Group03/female_03.mdl",
    "models/player/Group03/female_04.mdl",
    "models/player/Group03/female_06.mdl",
}

FFA.Config.FixedSpawnPoints = {
    { pos = Vector(-404, -5032, 10225), ang = Angle(0, -103, 0) },
    { pos = Vector(13, -8364, 10453), ang = Angle(0, 118, 0) },
    { pos = Vector(-1471, -9006, 9701), ang = Angle(0, 42, 0) },
    { pos = Vector(-4282, -6746, 9632), ang = Angle(0, 4, 0) },
    { pos = Vector(-3579, -4047, 9089), ang = Angle(0, -48, 0) },
    { pos = Vector(-1398, -5309, 9895), ang = Angle(0, -40, 0) },
    { pos = Vector(1456, -4927, 9602), ang = Angle(0, -46, 0) },
    { pos = Vector(4262, -6769, 9632), ang = Angle(0, -178, 0) },
    { pos = Vector(4279, -7117, 9457), ang = Angle(0, 167, 0) },
    { pos = Vector(4003, -9563, 9103), ang = Angle(0, 112, 0) },
    { pos = Vector(-2366, -7732, 9117), ang = Angle(0, 50, 0) },
    { pos = Vector(3911, -7199, 9136), ang = Angle(0, -130, 0) },
    { pos = Vector(-3851, -6218, 9136), ang = Angle(0, 52, 0) },
}

FFA.Config.LaunchPad = {

    UpImpulse = 720,
    ForwardImpulse = 980,
    PadRadius = 150,
    MaxUseDistance = 280,
    Cooldown = 2.5,
    Sound = "ambient/machines/teleport4.wav",
}

FFA.Config.LaunchPadAutoSpawns = {
    { pos = Vector(-3843.6875, -6979.6250, 9459.1875), ang = Angle(0, 0, 0) },
    { pos = Vector(-3836.4063, -6563.5313, 9458.9063), ang = Angle(-0.1538, 1.1755, -0.0989) },
    { pos = Vector(3790.6563, -7008.9063, 9458.8750), ang = Angle(0.0275, 178.7531, -0.0110) },
    { pos = Vector(3794.0625, -6514.9063, 9460.9688), ang = Angle(0, 180, 0) },
}

FFA.Config.ArenaVisitPos = Vector(-44, -6793, 10320)

FFA.Config.DefaultWeapon = "m9k_ak47"

FFA.Config.DBCommandCooldown = 15
FFA.Config.NetCooldown = 0.5
FFA.Config.JoinLeaveCooldown = 3


