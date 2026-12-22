-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_extinguisher_infinite.lua
SWEP.PrintName = "Extincteur (Infini)"
SWEP.Category = "Projet Patate"
SWEP.Purpose = "Pour éteindre le feu !"
SWEP.Instructions = "Clic gauche pour éteindre le feu."
SWEP.AdminOnly = true
SWEP.Base = "weapon_extinguisher"

SWEP.SlotPos = 36
SWEP.IsInfinite = true
SWEP.Spawnable = true

SWEP.Primary.Ammo = "none"

function SWEP:Ammo1()
	return 500
end

if ( SERVER ) then return end

SWEP.WepSelectIcon = Material( "icons/rb655_extinguisher_icon_inf.png" )

function SWEP:CustomAmmoDisplay()
	return { Draw = false }
end

