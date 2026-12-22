-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_rpw_binoculars_vintage/cl_init.lua
include( "shared.lua" )

language.Add("weapon_rpw_binoculars_vintage", "Jumelles Vintage")

SWEP.PrintName 				= "Jumelles VINTAGE"
SWEP.Slot 					= 0
SWEP.SlotPos 				= 1
SWEP.DrawAmmo 				= false
SWEP.DrawCrosshair 			= false
SWEP.ViewModelFlip 			= false

SWEP.WepSelectIcon 			= surface.GetTextureID("vgui/swepicons/weapon_rpw_binoculars_vintage")
SWEP.DrawWeaponInfoBox		= false
SWEP.BounceWeaponIcon 		= false

SWEP.ViewModelFOV			= 65

function SWEP:DrawHUD() end

