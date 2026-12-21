-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nx_frag.lua
AddCSLuaFile()

SWEP.Base = "nx_throwable_base"
SWEP.PrintName = CLIENT and DarkRP.getPhrase("nx_frag") or "M26 Grenade"
SWEP.Category = "Blue (Weapons)"
SWEP.Spawnable = true
SWEP.ViewModel = Model("models/weapons/cstrike/c_eq_fraggrenade.mdl")
SWEP.WorldModel = Model("models/weapons/w_eq_fraggrenade.mdl")
SWEP.Primary.Ammo = "frag"
SWEP.ThrowEntity = "thrown_frag"
SWEP.ThrowFuse = 3

function SWEP:OnThrow(_, pl)
	ray.Monitoring("GrenadeThrow", "Damage", "monitoring", pl)
end

