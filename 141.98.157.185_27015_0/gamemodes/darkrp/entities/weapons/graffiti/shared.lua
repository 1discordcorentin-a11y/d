-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/graffiti/shared.lua
SWEP.Author                     = "Roast"
SWEP.Contact                    = ""
SWEP.DrawAmmo				    = false
SWEP.Spawnable                  = true
SWEP.ViewModel = "models/weapons/v_smg1.mdl" //hardcore
SWEP.WorldModel = "models/weapons/w_pistol.mdl"
SWEP.ViewModelFOV = 50
SWEP.ViewModelFlip = true
SWEP.PrintName 		            = "Graffiti"

SWEP.Slot				= 1
SWEP.SlotPos			= 1
SWEP.DrawAmmo			= false
SWEP.DrawCrosshair		= false
SWEP.Base = "bobs_gun_base"
SWEP.ShowWorldModel = false
SWEP.HasNoIcon = true


SWEP.HoldType 				= "pistol"
SWEP.AdminSpawnable             = false

SWEP.Primary.ClipSize           = -1
SWEP.Primary.DefaultClip        = -1
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo               = "none"
SWEP.Category                   = "Roast's SWEPs"
SWEP.Secondary.ClipSize         = -1
SWEP.Secondary.DefaultClip      = -1
SWEP.Secondary.Automatic        = true
SWEP.Secondary.Ammo             = "none"
SWEP.Sprays = 100

SWEP.VElements = {
	["m"] = { type = "Model", model = "models/props_junk/propane_tank001a.mdl", bone = "ValveBiped.Bip01_L_Hand", rel = "", pos = Vector(-1.558, -4.676, 1.5), angle = Angle(66.623, 66.623, 87.662), size = Vector(0.4, 0.4, 0.4), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}

SWEP.WElements = {
	["spr"] = { type = "Model", model = "models/props_junk/propane_tank001a.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(3.635, 1.5, 2.596), angle = Angle(0, -100, 180), size = Vector(0.36, 0.36, 0.36), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}

SWEP.ViewModelBoneMods = { //HAND!!!11
	["ValveBiped.Bip01_L_Finger1"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 21.111, 0) },
	["ValveBiped.Bip01_L_Finger11"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 45.555, 0) },
	["ValveBiped.base"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(2.036, -6.853, 11.666), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Finger02"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, -14.445, 0) },
	["ValveBiped.Bip01_L_Forearm"] = { scale = Vector(1, 1, 1), pos = Vector(-6.853, 6.48, 5.369), angle = Angle(-23.334, -1.111, 43.333) },
	["ValveBiped.Bip01_L_Finger0"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, -30, -47.778) },
	["ValveBiped.Bip01_L_Finger4"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(7.777, -23.334, -12.223) },
	["ValveBiped.Bip01_L_Finger3"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, -12.223, -3.333) },
	["ValveBiped.Bip01_L_Hand"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(-50, -56.667, 81.111) }
}

//---water decals
game.AddDecal("mhsWaterDecal", "effects/mhs_water_decal")
game.AddDecal("mhsWaterDecalSmall", "effects/mhs_water_decal2")

//---spray decals
game.AddDecal("mhsSprayRed", "effects/spray_decalred")
game.AddDecal("mhsSprayGreen", "effects/spray_decalgreen")
game.AddDecal("mhsSprayBlue", "effects/spray_decalblue")
game.AddDecal("mhsSprayYellow", "effects/spray_decalyellow")
game.AddDecal("mhsSprayOrange", "effects/spray_decalorange")
game.AddDecal("mhsSprayPink", "effects/spray_decalpink")
game.AddDecal("mhsSprayNeonPink", "effects/spray_decalneonpink")
game.AddDecal("mhsSprayPurple", "effects/spray_decalpurple")
game.AddDecal("mhsSprayCyan", "effects/spray_decalcyan")
game.AddDecal("mhsSpraySilver", "effects/spray_decalsilver")
game.AddDecal("mhsSprayBlack", "effects/spray_decalblack")
game.AddDecal("mhsSprayWhite", "effects/spray_decalwhite")
