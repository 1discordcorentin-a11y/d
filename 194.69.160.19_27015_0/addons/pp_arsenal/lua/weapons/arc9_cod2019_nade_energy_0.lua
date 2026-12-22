-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_cod2019_nade_energy.lua
AddCSLuaFile()
SWEP.Base = "arc9_cod2019_nade_stun"
SWEP.Category = "ARC9 - MW2019"
SWEP.SubCategory = ARC9:GetPhrase("mw19_category_weapon_throwable") or "Grenades"
SWEP.PrintName = "Grenade IEM"
SWEP.ShortPrintName = "IEM"
SWEP.Description = "Neutralise temporairement l’électronique à proximité après deux secondes, sans souffle explosif."
SWEP.Spawnable = true
SWEP.NotForNPCs = true
SWEP.ShootEnt = "arc9_cod2019_thrown_energy"
SWEP.FuseTimer = -1

