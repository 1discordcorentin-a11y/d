-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/config/shipments.lua
local shipcolor_tool = Color(80, 64, 50)
local shipcolor_med = Color(50, 64, 80)

DarkRP.createShipment(DarkRP.getPhrase("lockpick"), {
	model = "models/weapons/w_crowbar.mdl",
	entity = "lockpick",
	pricesep = 450,
	color = shipcolor_tool,
	-- renderangle = Angle(0, 0, 0),
	allowed = {TEAM_TRADE},
	category = DarkRP.getPhrase("devices"),
})

-- if GAMEMODE.Config.cars then
-- 	DarkRP.createShipment("Крюк", {
-- 		model = "models/weapons/w_Physics.mdl",
-- 		entity = "weapon_hook",
-- 		pricesep = 1200,
-- 		allowed = {TEAM_TRADE},
-- 		category = DarkRP.getPhrase("devices"),
-- 	})
-- end

DarkRP.createShipment(DarkRP.getPhrase("weapon_extinguisher"), {
	model = "models/weapons/w_fire_extinguisher.mdl",
	entity = "weapon_extinguisher",
	pricesep = 2500,
	allowed = {TEAM_TRADE},
	color = shipcolor_tool,
	renderangle = Angle(0, -90, 0),
	renderdistmul = 1.3,
	category = DarkRP.getPhrase("devices"),
})

DarkRP.createShipment(DarkRP.getPhrase("nx_flaregun"), {
	model = "models/vj_base/weapons/w_flaregun.mdl",
	entity = "nx_flaregun",
	clip1 = 1,
	spareammo = 9,
	pricesep = 1500,
	allowed = {TEAM_TRADE},
	color = shipcolor_tool,
	category = DarkRP.getPhrase("devices"),
})

--[[
DarkRP.createShipment(DarkRP.getPhrase("teargas"), {
	model = "models/weapons/w_eq_smokegrenade.mdl",
	entity = "teargas",
	pricesep = 2000,
	allowed = {TEAM_TRADE, TEAM_POLICE, TEAM_CHIEF},
	onBought = function(_, _, ent)
		ent.ammoadd = 1
	end,
	category = DarkRP.getPhrase("devices"),
})
]]

DarkRP.createShipment(DarkRP.getPhrase("nx_radio"), {
	model = "models/dean/sh5/radio.mdl",
	entity = "nx_radio",
	pricesep = 300,
	allowed = {TEAM_TRADE},
	color = shipcolor_tool,
	renderangle = Angle(0, 180, 0),
	renderdistmul = 1.3,
	category = DarkRP.getPhrase("devices"),
})

if GAMEMODE.Config.cars then
	DarkRP.createShipment(DarkRP.getPhrase("nx_fuel_empty"), {
		model = "models/props_junk/gascan001a.mdl",
		entity = "nx_fuel",
		pricesep = 100,
		allowed = {TEAM_TRADE},
		onBought = function(_, _, ent)
			ent.ammoadd = 0
		end,
		color = shipcolor_tool,
		renderangle = Angle(0, 0, 0),
		renderdistmul = 1.6,
		category = DarkRP.getPhrase("devices"),
	})
end

DarkRP.createShipment(DarkRP.getPhrase("weapon_vape"), {
	model = "models/swamponions/vape.mdl",
	entity = "weapon_vape",
	pricesep = 1000,
	allowed = {TEAM_TRADE},
	color = shipcolor_tool,
	category = DarkRP.getPhrase("devices"),
})

DarkRP.createShipment(DarkRP.getPhrase("nx_medcenter"), {
	noSell = true,
	model = "models/grinchfox/weapons/w_medcenter.mdl",
	entity = "nx_medcenter",
	pricesep = 6000,
	allowed = {TEAM_MEDIC},
	color = shipcolor_med,
	renderangle = Angle(90, 0, 0),
	category = DarkRP.getPhrase("devices"),
})

-- DarkRP.createShipment(DarkRP.getPhrase("handcuffs"), {
-- 	model = "models/grinchfox/weapons/handcuffs/w_handcuffs.mdl",
-- 	entity = "handcuffs",
-- 	pricesep = 1500,
-- 	allowed = {TEAM_TRADE},
-- 	color = shipcolor_tool,
-- 	category = DarkRP.getPhrase("devices"),
-- })


-- Misc

DarkRP.createShipment(DarkRP.getPhrase("stunstick"), {
	model = "models/weapons/w_stunbaton.mdl",
	entity = "stunstick",
	pricesep = 450,
	allowed = {TEAM_TRADE},
	category = DarkRP.getPhrase("other"),
})

DarkRP.createShipment(DarkRP.getPhrase("nxw_dv2"), {
	model = "models/weapons/w_dv2.mdl",
	entity = "nxw_dv2",
	pricesep = 475,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("other"),
})

DarkRP.createShipment(DarkRP.getPhrase("nxw_machete"), {
	model = "models/weapons/w_machete.mdl",
	entity = "nxw_machete",
	pricesep = 700,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("other"),
})


-- Pistols

DarkRP.createShipment("Glock-20", {
	model = "models/weapons/w_glock20.mdl",
	entity = "nxw_glock",
	pricesep = 5000,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("pistols"),
})

DarkRP.createShipment("IMI Desert eagle", {
	model = "models/weapons/w_deserteagle.mdl",
	entity = "nxw_deagle",
	pricesep = 7000,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("pistols"),
})

DarkRP.createShipment("M1911", {
	model = "models/weapons/w_1911.mdl",
	entity = "nxw_m1911",
	pricesep = 3000,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("pistols"),
})

DarkRP.createShipment("P226", {
	model = "models/weapons/w_pist_p228.mdl",
	entity = "nxw_p226",
	pricesep = 2000,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("pistols"),
})

DarkRP.createShipment("Raging Bull", {
	model = "models/weapons/w_357.mdl",
	entity = "nxw_ragingbull",
	pricesep = 7000,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("pistols"),
})


-- SMGs

DarkRP.createShipment("MAC-11", {
	model = "models/weapons/w_mac11.mdl",
	entity = "nxw_mac11",
	pricesep = 5100,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("smg"),
})

DarkRP.createShipment("MP5A5", {
	model = "models/weapons/w_mp5.mdl",
	entity = "nxw_mp5",
	pricesep = 6400,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("smg"),
})

DarkRP.createShipment("PP-19 Bizon", {
	model = "models/weapons/w_smg_biz.mdl",
	entity = "nxw_bizon",
	pricesep = 6800,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("smg"),
})


-- Rifles

DarkRP.createShipment("AK-47", {
	model = "models/weapons/w_ak47.mdl",
	entity = "nxw_ak47",
	pricesep = 7100,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("rifles"),
})

DarkRP.createShipment("M4A1", {
	model = "models/weapons/w_m4.mdl",
	entity = "nxw_m4a1",
	pricesep = 7500,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("rifles"),
})

DarkRP.createShipment("G3A3", {
	model = "models/weapons/w_g3a3.mdl",
	entity = "nxw_g3a3",
	pricesep = 7900,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("rifles"),
})

DarkRP.createShipment("SG 552", {
	model = "models/weapons/w_sg550.mdl",
	entity = "nxw_sg552",
	pricesep = 7600,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("rifles"),
})

DarkRP.createShipment("FAMAS F1", {
	model = "models/weapons/w_famas.mdl",
	entity = "nxw_famas",
	pricesep = 7300,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("rifles"),
})

DarkRP.createShipment("Sako RK-95", {
	model = "models/weapons/world/rifles/rk95.mdl",
	entity = "nxw_rk95",
	pricesep = 7200,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("rifles"),
})


-- Sniper Rifles

DarkRP.createShipment("M24", {
	model = "models/weapons/w_m24.mdl",
	entity = "nxw_m24",
	pricesep = 15000,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("sniper_rifles"),
})

DarkRP.createShipment("SKS", {
	model = "models/weapons/world/rifles/sks.mdl",
	entity = "nxw_sks",
	pricesep = 8500,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("sniper_rifles"),
})


-- Shotguns

DarkRP.createShipment("M3 Super 90", {
	model = "models/weapons/w_m3.mdl",
	entity = "nxw_m3s90",
	pricesep = 6500,
	allowed = {TEAM_GUN},
	category = DarkRP.getPhrase("shotguns"),
})


-- Special

DarkRP.createShipment(DarkRP.getPhrase("weapon_rpg"), {
	model = "models/weapons/w_rocket_launcher.mdl",
	entity = "weapon_rpg",
	pricesep = 25000,
	allowed = {TEAM_GUN},
	onBought = function(_, _, ent)
		ent.ammoadd = 2
	end,
	category = DarkRP.getPhrase("other"),
})

if SERVER then hook.Add("EntityTakeDamage", "RPG", function(ent, dmg)
	if dmg:GetInflictor():IsValid() and dmg:GetInflictor():GetClass() == "rpg_missile" and ent:IsPlayer() then
		dmg:ScaleDamage(.1)
	end
end) end

DarkRP.createShipment(DarkRP.getPhrase("nx_frag"), {
	model = "models/weapons/w_eq_fraggrenade.mdl",
	entity = "nx_frag",
	pricesep = 2000,
	allowed = {TEAM_GUN},
	onBought = function(_, _, ent)
		ent.ammoadd = 1
	end,
	category = DarkRP.getPhrase("other"),
})

DarkRP.createShipment(DarkRP.getPhrase("molotov"), {
	model = "models/props_junk/garbage_glassbottle003a.mdl",
	entity = "molotov",
	pricesep = 1500,
	allowed = {TEAM_GUN},
	onBought = function(_, _, ent)
		ent.ammoadd = 1
	end,
	category = DarkRP.getPhrase("other"),
})

-- DarkRP.createShipment(DarkRP.getPhrase("wep_nx_c4"), {
-- 	model = "models/weapons/w_c4_planted.mdl",
-- 	entity = "wep_nx_bomb_c4",
-- 	pricesep = 10000,
-- 	allowed = {TEAM_GUN},
-- 	onBought = function(_, _, ent)
-- 		ent.ammoadd = 1
-- 	end,
-- 	category = DarkRP.getPhrase("other"),
-- })

DarkRP.createShipment(DarkRP.getPhrase("wep_nx_c4_alt"), {
	model = "models/weapons/w_c4_planted.mdl",
	entity = "wep_nx_bomb_emp",
	pricesep = 10000,
	allowed = {TEAM_GUN},
	onBought = function(_, _, ent)
		ent.ammoadd = 1
	end,
	category = DarkRP.getPhrase("other"),
})



DarkRP.createCategory{
	name = DarkRP.getPhrase("devices"),
	categorises = "shipments",
	startExpanded = true,
	color = Color(100, 50, 50),
	canSee = fp{fn.Id, true},
	sortOrder = 1,
}

DarkRP.createCategory{
	name = DarkRP.getPhrase("other"),
	categorises = "shipments",
	startExpanded = true,
	color = Color(100, 50, 50),
	canSee = fp{fn.Id, true},
	sortOrder = 2,
}

DarkRP.createCategory{
	name = DarkRP.getPhrase("pistols"),
	categorises = "shipments",
	startExpanded = true,
	color = Color(100, 50, 50),
	canSee = fp{fn.Id, true},
	sortOrder = 3,
}

DarkRP.createCategory{
	name = DarkRP.getPhrase("smg"),
	categorises = "shipments",
	startExpanded = true,
	color = Color(100, 50, 50),
	canSee = fp{fn.Id, true},
	sortOrder = 4,
}

DarkRP.createCategory{
	name = DarkRP.getPhrase("rifles"),
	categorises = "shipments",
	startExpanded = true,
	color = Color(100, 50, 50),
	canSee = fp{fn.Id, true},
	sortOrder = 6,
}

DarkRP.createCategory{
	name = DarkRP.getPhrase("sniper_rifles"),
	categorises = "shipments",
	startExpanded = true,
	color = Color(100, 50, 50),
	canSee = fp{fn.Id, true},
	sortOrder = 5,
}

DarkRP.createCategory{
	name = DarkRP.getPhrase("shotguns"),
	categorises = "shipments",
	startExpanded = true,
	color = Color(100, 50, 50),
	canSee = fp{fn.Id, true},
	sortOrder = 7,
}

