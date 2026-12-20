-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/config/sh_ammo.lua
/*---------------------------------------------------------------------------
Ammo cost: 0.4% of net worth, capped at AMMO_COST_CAP (shared so server charge and client display match).
Optional per-type ammoCostCap on DarkRP.createAmmoType (e.g. RPG rockets).
---------------------------------------------------------------------------*/
AMMO_COST_MIN = 100
AMMO_COST_CAP = 10000
AMMO_COST_PERCENT = 0.004 -- 0.4%
function GetAmmoCost(ply, ammo)
	if not IsValid(ply) then return 0 end
	local networth = ply:GetNetVar("money") or 0
	local min = AMMO_COST_MIN
	local cap = AMMO_COST_CAP
	local percent = AMMO_COST_PERCENT
	if istable(ammo) and isnumber(ammo.ammoCostMin) and ammo.ammoCostMin > 0 then
		min = ammo.ammoCostMin
	end
	if istable(ammo) and isnumber(ammo.ammoCostCap) and ammo.ammoCostCap > 0 then
		cap = ammo.ammoCostCap
	end
	if istable(ammo) and isnumber(ammo.ammoCostPercent) and ammo.ammoCostPercent > 0 then
		percent = ammo.ammoCostPercent
	end
	return math.max(min, math.min(cap, math.Round(networth * percent)))
end

/*---------------------------------------------------------------------------
Ammo types
---------------------------------------------------------------------------
Ammo boxes that can be purchased in the F4 menu.

Add your custom ammo types in this file. Here's the syntax:
DarkRP.createAmmoType("ammoType", {
    name = "Ammo name",
    model = "Model",
    price = 1234,
    amountGiven = 5678,
    customCheck = function(ply) return ply:IsAdmin()
})

ammoType: The name of the ammo that Garry's mod recognizes
	If you open your SWEP's shared.lua, you can find the ammo name next to
	SWEP.Primary.Ammo = "AMMO NAME HERE"
	or
	SWEP.Secondary.Ammo = "AMMO NAME HERE"

name: The name you want to give to the ammo. This can be anything.

model: The model you want the ammo to have in the F4 menu

price: the price of your ammo in dollars

amountGiven: How much bullets of this ammo is given every time the player buys it

customCheck: (Optional! Advanced!) a Lua function that describes who can buy the ammo.
	Similar to the custom check function for jobs and shipments
	Parameters:
		ply: the player who is trying to buy the ammo

Examples are below!


Add new ammo types under the next line!
---------------------------------------------------------------------------*/

DarkRP.createAmmoType("RPG_Round", {
	name = "RPG Rocket",
	model = "models/items/ammocrates/craterockets.mdl",
	price = 30000,
	ammoCostMin = 30000,
	ammoCostCap = 60000,
	ammoCostPercent = 0.008, -- 0.8%
	amountGiven = 2,
	category = "Ammo"
})

DarkRP.createAmmoType("pistol", {
	name = "Pistol Ammo",
	model = "models/Items/BoxSRounds.mdl",
	price = 300,
	amountGiven = 60,
	category = "Ammo"
})

DarkRP.createAmmoType("smg1", {
	name = "SMG Ammo",
	model = "models/Items/BoxMRounds.mdl",
	price = 600,
	max = 1,
	amountGiven = 90,
	category = "Ammo"
})

DarkRP.createAmmoType("357", {
	name = "357 Ammo",
	model = "models/items/357ammo.mdl",
	price = 400,
	max = 1,
	amountGiven = 20,
	category = "Ammo"
})

DarkRP.createAmmoType("ar2", {
	name = "Rifle Ammo",
	model = "models/Items/BoxMRounds.mdl",
	price = 1000,
	amountGiven = 90,
	category = "Ammo"
})

DarkRP.createAmmoType("buckshot", {
	name = "Shotgun Ammo",
	model = "models/Items/BoxSRounds.mdl",
	price = 1200,
	max = 1,
	amountGiven = 16,
	category = "Ammo"
})

DarkRP.createAmmoType("SniperPenetratedRound", {
	name = "Sniper Ammo",
	model = "models/Items/BoxSRounds.mdl",
	price = 1500,
	max = 1,
	amountGiven = 30,
	category = "Ammo"
})

DarkRP.createAmmoType("XBowBolt", {
	name = "Bolts",
	model = "models/Items/BoxSRounds.mdl",
	price = 1000,
	max = 1,
	amountGiven = 20,
	category = "Ammo"
})
