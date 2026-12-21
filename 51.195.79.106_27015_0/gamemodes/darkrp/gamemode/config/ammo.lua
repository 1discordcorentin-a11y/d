-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/config/ammo.lua
local function AddAmmoType(name, text)
	game.AddAmmoType({name = name,
	dmgtype = DMG_BULLET})
	
	if CLIENT then
		language.Add(name .. "_ammo", text)
	end
end

AddAmmoType("pistolammo", "Pistol Ammo")
AddAmmoType("rifleammo", "5.56 Rifle Ammo")
AddAmmoType("gaugebuckshot", "12 Gauge Buckshot")

AddAmmoType("frag", DarkRP.getPhrase("frag_ammo"))
AddAmmoType("teargas", DarkRP.getPhrase("teargas_ammo"))
AddAmmoType("molotov", DarkRP.getPhrase("molotov_ammo"))
AddAmmoType("nx_flare", DarkRP.getPhrase("nx_flare_ammo"))

-- Trader

DarkRP.createAmmoType("nx_flare", {
	name = DarkRP.getPhrase("nx_flare_ammo"),
	model = "models/items/ar2_grenade.mdl",
	price = 300,
	amountGiven = 10,
	customCheck = function(pl) return pl:Team() == TEAM_TRADE end,
	allowed = {TEAM_TRADE},
	category = DarkRP.getPhrase("ammo")
})

-- Gundealer

DarkRP.createAmmoType("RPG_Round", {
	name = DarkRP.getPhrase("RPG_Round"),
	model = "models/weapons/w_missile_closed.mdl",
	price = 10000,
	amountGiven = 10,
	customCheck = function(ply) return ply:Team() == TEAM_GUN end,
	category = DarkRP.getPhrase("ammo")
})

-- All

DarkRP.createAmmoType("pistolammo", {
	name = "Pistol Ammo",
	model = "models/Items/BoxSRounds.mdl",
	price = 125,
	amountGiven = 60,
	category = DarkRP.getPhrase("ammo")
})

DarkRP.createAmmoType("rifleammo", {
	name = "5.56 Rifle Ammo",
	model = "models/Items/BoxMRounds.mdl",
	price = 125,
	amountGiven = 30,
	category = DarkRP.getPhrase("ammo")
})

DarkRP.createAmmoType("gaugebuckshot", {
	name = "12 Gauge Buckshot",
	model = "models/Items/BoxBuckshot.mdl",
	price = 65,
	amountGiven = 16,
	category = DarkRP.getPhrase("ammo")
})

--

DarkRP.createCategory{
    name = DarkRP.getPhrase("ammo"),
    categorises = "ammo",
    startExpanded = true,
    color = Color(100, 50, 50),
    canSee = fp{fn.Id, true},
    sortOrder = 1,
}

