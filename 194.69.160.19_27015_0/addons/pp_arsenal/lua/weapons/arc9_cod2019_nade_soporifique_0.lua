-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_cod2019_nade_soporifique.lua
AddCSLuaFile()
SWEP.Base = "arc9_cod2019_nade_gas"
SWEP.Category = "ARC9 - MW2019"
SWEP.SubCategory = ARC9:GetPhrase("mw19_category_weapon_throwable") or "Grenades"
SWEP.PrintName = "Grenade soporifique"
SWEP.ShortPrintName = "Soporifique"
SWEP.Description = "Libère après deux secondes un nuage magenta pendant 20 s. Cinq secondes d’inhalation provoquent une minute de coma. Un masque à gaz arrête l’exposition."
SWEP.Spawnable = true
SWEP.NotForNPCs = true
SWEP.ShootEnt = "arc9_cod2019_thrown_soporifique"
SWEP.FuseTimer = -1

-- La grenade standard accepte la conversion en STIM dans le deuxième
-- emplacement. Ici la charge est fixe, y compris au chargement d’un préréglage.
SWEP.Attachments = {
	{Hidden = true, Category = {}, ARC9RemovedSlot = true},
	{Hidden = true, Category = {}, ARC9RemovedSlot = true},
}

