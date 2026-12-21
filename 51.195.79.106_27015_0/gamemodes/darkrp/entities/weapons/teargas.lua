-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/teargas.lua
AddCSLuaFile()

SWEP.Base = "nx_throwable_base"
SWEP.PrintName = CLIENT and DarkRP.getPhrase("teargas") or "Tear Gas Grenade"
SWEP.Category = "Blue (Weapons)"
SWEP.Spawnable = true
SWEP.ViewModel = Model("models/weapons/cstrike/c_eq_smokegrenade.mdl")
SWEP.WorldModel = Model("models/weapons/w_eq_smokegrenade.mdl")
SWEP.Primary.Ammo = "teargas"
SWEP.ThrowEntity = "throw_teargas"
SWEP.ThrowDelay = 1.5

