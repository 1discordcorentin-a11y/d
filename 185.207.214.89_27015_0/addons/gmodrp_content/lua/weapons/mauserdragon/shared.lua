-- oink.industries
-- lua source: addons/gmodrp_content/lua/weapons/mauserdragon/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("mauserdragon")
SWEP.Category				= "Mauser M1896 Royal Dragon"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.PrintName				= "Mauser M1896 Royal Dragon"
SWEP.Slot				= 2
SWEP.SlotPos				= 3
SWEP.DrawAmmo				= true
SWEP.DrawWeaponInfoBox		= false
SWEP.BounceWeaponIcon   	= false
SWEP.DrawCrosshair			= true
SWEP.Weight					= 30
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= true
SWEP.HoldType 				= "pistol"


SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= true
SWEP.ViewModel				= "models/weapons/v_royl_p228.mdl"
SWEP.WorldModel				= "models/weapons/w_royl_p228.mdl"
SWEP.ShowWorldModel			= false
SWEP.Base				= "clout_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false

SWEP.Primary.Sound			= Sound("p250_mehndifire")
SWEP.Primary.SilencedSound 	= Sound("")
SWEP.Primary.RPM			= 400
SWEP.Primary.ClipSize			= 13
SWEP.Primary.DefaultClip		= 26
SWEP.Primary.KickUp				= 0.2
SWEP.Primary.KickDown			= 0.1
SWEP.Primary.KickHorizontal		= 0.1
SWEP.Primary.Automatic			= false
SWEP.Primary.Ammo			= "pistol"


SWEP.SelectiveFire		= false
SWEP.CanBeSilenced		= false

SWEP.Secondary.IronFOV			= 55

SWEP.data 				= {}
SWEP.data.ironsights			= 1

SWEP.Primary.Damage		= 27
SWEP.Primary.Spread		= .045
SWEP.Primary.IronAccuracy = .01

SWEP.IronSightsPos = Vector(4.76, -3.765, 2.799)
SWEP.IronSightsAng = Vector(0.116, 0.059, 0.842)
SWEP.SightsPos = Vector(3.8, -2.765, 2)
SWEP.SightsAng = Vector(0.116, 0.059, 0.842)
SWEP.RunSightsPos = Vector(-0.94, -9.57, -5.051)
SWEP.RunSightsAng = Vector(70 ,0 , 0)

SWEP.WElements = {
    ["p250meh_w"] = { type = "Model", model = "models/weapons/w_royl_p228.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(0, 0.56, 0), angle = Angle(-0.136, -5.81, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}

