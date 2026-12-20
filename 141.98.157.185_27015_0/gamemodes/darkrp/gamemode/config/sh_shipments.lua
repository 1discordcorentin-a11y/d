-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/config/sh_shipments.lua
local allowedTeams = {TEAM_GUN}

DarkRP.createShipment("Colt 1911", {
    model = "models/weapons/s_dmgf_co1911.mdl",
    entity = "m9k_colt1911",
    price = 10200,
    amount = 10,
    separate = true,
    pricesep = 1200,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})

DarkRP.createShipment("Luger", {
    model = "models/weapons/w_luger_p08.mdl",
    entity = "m9k_luger",
    price = 12750,
    amount = 10,
    separate = true,
    pricesep = 1500,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})

DarkRP.createShipment("PSG", {
    model = "models/weapons/w_hk_psg1.mdl",
    entity = "m9k_psg1",
    price = 85000,
    amount = 10,
    separate = true,
    pricesep = 10000,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})

DarkRP.createShipment("JDJ", {
    model = "models/weapons/w_snip_awp.mdl",
    entity = "blast_jdj",
    price = 85000,
    amount = 10,
    separate = true,
    pricesep = 10000,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})

DarkRP.createShipment("Grappling Hook", {
    model = "models/cg/grapple/w_grapple.mdl",
    entity = "grappling_hook",
    price = 85000,
    amount = 10,
    separate = true,
    pricesep = 10000,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})

DarkRP.createShipment("Intervention", {
    model = "models/weapons/w_snip_int.mdl",
    entity = "m9k_intervention",
    price = 74800,
    amount = 10,
    separate = true,
    pricesep = 8800,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})

DarkRP.createShipment("AK47", {
    model = "models/weapons/w_ak47_m9k.mdl",
    entity = "m9k_ak47",
    price = 43350,
    amount = 10,
    separate = true,
	hot = true,
    pricesep = 5100,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})

DarkRP.createShipment("M4A1", {
    model = "models/weapons/w_m4a1_iron.mdl",
    entity = "m9k_m4a1",
    price = 43350,
    amount = 10,
    separate = true,
    pricesep = 5100,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})

DarkRP.createShipment("M249", {
    model = "models/weapons/w_mach_m249para.mdl",
    entity = "bb_m249",
    price = 68000,
    amount = 10,
    separate = true,
    pricesep = 8000,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})

DarkRP.createShipment("M60", {
    model = "models/weapons/w_m60_machine_gun.mdl",
    entity = "m9k_m60",
    price = 68000,
    amount = 10,
    separate = true,
    pricesep = 8000,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})

DarkRP.createShipment("Remington 870", {
    model = "models/weapons/w_remington_870_tact.mdl",
    entity = "m9k_remington870",
    price = 45900,
    amount = 10,
    separate = true,
    pricesep = 5400,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})

DarkRP.createShipment("Jackhammer", {
    model = "models/weapons/w_pancor_jackhammer.mdl",
    entity = "m9k_jackhammer",
    price = 51000,
    amount = 10,
    separate = true,
    pricesep = 6100,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})

DarkRP.createShipment("SMR", {
    model = "models/weapons/w_bo2_smr.mdl",
    entity = "mac_bo2_smr",
    price = 64000,
	hot = true,
    amount = 10,
    separate = true,
    pricesep = 7400,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})

DarkRP.createShipment("MP9", {
    model = "models/weapons/w_brugger_thomet_mp9.mdl",
    entity = "m9k_mp9",
    price = 27625,
    amount = 10,
    separate = true,
    pricesep = 3250,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})

DarkRP.createShipment("P90", {
    model = "models/weapons/w_fn_p90.mdl",
    entity = "m9k_smgp90",
    price = 34000,
    amount = 10,
	hot = true,
    separate = true,
    pricesep = 4000,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})

DarkRP.createShipment("Raging Bull", {
    model = "models/weapons/w_taurus_raging_bull.mdl",
    entity = "m9k_ragingbull",
    price = 17000,
    amount = 10,
    separate = true,
    pricesep = 2000,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})

DarkRP.createShipment("Keypad Cracker", {
    model = "models/weapons/w_c4.mdl",
    entity = "3d2dcracker_weapon",
    price = 22000,
    amount = 10,
    separate = true,
    pricesep = 2600,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})

DarkRP.createShipment("Lockpick", {
    model = "models/weapons/w_crowbar.mdl",
    entity = "pro_lockpick_update",
    price = 9350,
    amount = 10,
    separate = true,
    pricesep = 1100,
    noship = false,
    allowed = allowedTeams,
	category = "Weapons"
})
//SARMS

local sarms = {TEAM_SARMS, TEAM_TERRORISTD}

DarkRP.createShipment("Breakable Shield", {
    model = "models/drover/2w_shield.mdl",
    entity = "weapon_shield_breakable",
    price = 150000,
    amount = 10,
    separate = true,
    pricesep = 16000,
    noship = false,
    allowed = sarms,
	category = "Weapons"
})

DarkRP.createShipment("Hex Shield", {
    model = "models/weapons/w_hexshield_grenade.mdl",
    entity = "hex_shield_wep",
    price = 960000,
    amount = 10,
    separate = true,
    pricesep = 100000,
    noship = false,
    allowed = sarms,
	category = "Weapons"
})

DarkRP.createShipment("Deagle", {
    model = "models/weapons/w_tcom_deagle.mdl",
    entity = "m9k_deagle",
    price = 21250,
    amount = 10,
    separate = true,
    pricesep = 2500,
    noship = false,
    allowed = sarms,
	category = "Special Arms"
})

DarkRP.createShipment("Dual Elites", {
    model = "models/weapons/w_pist_elite.mdl",
    entity = "bb_dualelites",
    price = 20400,
    amount = 10,
    separate = true,
    pricesep = 2400,
    noship = false,
    allowed = sarms,
	category = "Special Arms"
})

DarkRP.createShipment("G3SG1", {
    model = "models/weapons/w_snip_g3sg1.mdl",
    entity = "bb_g3sg1",
    price = 153000,
    amount = 10,
    separate = true,
    pricesep = 18000,
    noship = false,
    allowed = sarms,
	category = "Special Arms"
})

DarkRP.createShipment("Scout", {
    model = "models/weapons/w_snip_scout.mdl",
    entity = "bb_scout",
    price = 136000,
    amount = 10,
    separate = true,
    pricesep = 16000,
    noship = false,
    allowed = sarms,
	category = "Special Arms"
})

DarkRP.createShipment("AK74", {
    model = "models/weapons/w_tct_ak47.mdl",
    entity = "m9k_ak74",
    price = 119000,
    amount = 10,
    separate = true,
    pricesep = 14000,
    noship = false,
    allowed = sarms,
	category = "Special Arms"
})

DarkRP.createShipment("Scar", {
    model = "models/weapons/w_fn_scar_h.mdl",
    entity = "m9k_scar",
    price = 119000,
    amount = 10,
	hot = true,
    separate = true,
    pricesep = 14000,
    noship = false,
    allowed = sarms,
	category = "Special Arms"
})

DarkRP.createShipment("PKM", {
    model = "models/weapons/w_mach_russ_pkm.mdl",
    entity = "m9k_pkm",
    price = 127500,
    amount = 10,
    separate = true,
    pricesep = 15000,
    noship = false,
    allowed = sarms,
	category = "Special Arms"
})

DarkRP.createShipment("Minigun", {
    model = "models/weapons/w_m134_minigun.mdl",
    entity = "m9k_minigun",
    price = 425000,
    amount = 10,
    separate = true,
    pricesep = 50000,
    noship = false,
    allowed = sarms,
	category = "Special Arms"
})

DarkRP.createShipment("SPAS-12", {
    model = "models/weapons/w_spas_12.mdl",
    entity = "m9k_spas12",
    price = 144500,
    amount = 10,
    separate = true,
    pricesep = 17000,
    noship = false,
    allowed = sarms,
	category = "Special Arms"
})

DarkRP.createShipment("Striker", {
    model = "models/weapons/w_striker_12g.mdl",
    entity = "m9k_striker12",
    price = 110500,
    amount = 10,
    separate = true,
    pricesep = 13000,
    noship = false,
    allowed = sarms,
	category = "Special Arms"
})

DarkRP.createShipment("MP7", {
    model = "models/weapons/w_mp7_silenced.mdl",
    entity = "m9k_mp7",
    price = 68000,
    amount = 10,
    separate = true,
    pricesep = 8000,
    noship = false,
    allowed = sarms,
	category = "Special Arms"
})

DarkRP.createShipment("MP40", {
    model = "models/weapons/w_mp40smg.mdl",
    entity = "m9k_mp40",
    price = 76500,
    amount = 10,
    separate = true,
	hot = true,
    pricesep = 9000,
    noship = false,
    allowed = sarms,
	category = "Special Arms"
})

DarkRP.createShipment("Remington 1858", {
    model = "models/weapons/w_remington_1858.mdl",
    entity = "m9k_remington1858",
    price = 51000,
    amount = 10,
    separate = true,
    pricesep = 6000,
    noship = false,
    allowed = sarms,
	category = "Special Arms"
})

DarkRP.createShipment("Barret 50cal", {
    model = "models/weapons/w_barrett_m98b.mdl",
    entity = "m9k_m98b",
    price = 80000,
    amount = 10,
    separate = true,
    pricesep = 8500,
    noship = false,
    allowed = sarms,
	category = "Special Arms"
})

DarkRP.createShipment("HE Grenade", {
    model = "models/weapons/w_grenade.mdl",
    entity = "m9k_sticky_grenade",
    price = 127500,
    amount = 10,
    separate = true,
    pricesep = 15000,
    noship = false,
    allowed = sarms,
	category = "Special Arms"
})

DarkRP.createShipment("EMP Grenade", {
    model = "models/weapons/W_grenade.mdl",
    entity = "weapon_emp",
    price = 7000000,
    amount = 10,
    separate = true,
    pricesep = 800000,
    noship = true,
	clip1 = 1,
    clip2 = 0,
    spareammo = 0,
    allowed = sarms,
	category = "Special Arms"
})

DarkRP.createShipment("Mini EMP Grenade", {
    model = "models/weapons/W_grenade.mdl",
    entity = "weapon_emp_mini",
    price = 3000000,
    amount = 10,
    separate = true,
    pricesep = 300000,
    noship = true,
	clip1 = 1,
    clip2 = 0,
    spareammo = 0,
    allowed = {TEAM_SARMS},
	category = "Special Arms"
})

DarkRP.createShipment("RPG", {
    model = "models/weapons/w_rl7.mdl",
    entity = "m9k_rpg7",
    price = 17000000,
    amount = 10,
    separate = true,
    pricesep = 2000000,
    noship = true,
    allowed = sarms,
	category = "Special Arms"
})

DarkRP.createShipment("BO2 M8A1", {
    model = "models/weapons/w_bo2_m8a1.mdl",
    entity = "mac_bo2_m8a1",
    price = 85000,
    amount = 10,
    separate = true,
    pricesep = 10000,
    noship = false,
	hot = true,
    allowed = {TEAM_TERRORISTD},
	category = "Weapons"
})

local dumpster = {
	["m9k_contender"] = {"models/weapons/w_g2_contender.mdl", 6000},
	["m9k_thompson"] = {"models/weapons/w_tommy_gun.mdl", 8000},
	["m9k_sten"] = {"models/weapons/w_sten.mdl", 7000},
	["m9k_acr"] = {"models/weapons/w_masada_acr.mdl", 8000},
}
local allowed_duck = {}

for k, v in pairs(dumpster) do 
	local mdl, price = unpack(v)
	DarkRP.createShipment(k, {
		model = mdl,
		entity = k,
		price = math.ceil(price * 11),
		amount = 10,
		separate = true,
		pricesep = price,
		noship = false,
		allowed = allowed_duck,
		self_supply = true,
		category = "Weapons"
	})
end

local mining = {
    ["Honey Badger"] = {
        swep = "m9k_honeybadger",
		price = 9000,
        model = "models/weapons/w_aac_honeybadger.mdl"
    },
    ["Ithaca"] = {
        swep = "m9k_ithacam37",
		price = 8000,
        model = "models/weapons/w_ithaca_m37.mdl"
    },
    ["F2000"] = {
        swep = "m9k_f2000",
		price = 7000,
        model = "models/weapons/w_fn_f2000.mdl"
    },
    ["C4"] = {
        swep = "bb_css_c4",
		price = 4000000,
        model = "models/weapons/w_c4.mdl"
    },
    ["S&W 627"] = {
        swep = "m9k_model627",
		price = 5000,
        model = "models/weapons/w_sw_model_627.mdl"
    },
    ["Nitroglycerin"] = {
        swep = "m9k_nitro",
		price = 1500000,
        model = "models/weapons/w_nitro.mdl"
    },
    ["Ares Shrike"] = {
        swep = "m9k_ares_shrike",
		price = 9000,
        model = "models/weapons/w_ares_shrike.mdl"
    },
    ["M79GL"] = {
        swep = "m9k_m79gl",
		price = 1500000,
        model = "models/weapons/w_m79_grenadelauncher.mdl"
    },
}

for k, v in pairs(mining) do 
	DarkRP.createShipment(k, {
		model = v.model,
		entity = v.swep,
		price = math.ceil(v.price * 11),
		amount = 10,
		separate = true,
		pricesep = v.price,
		noship = false,
		allowed = allowed_duck,
		self_supply = true,
		category = "Weapons"
	})
end
