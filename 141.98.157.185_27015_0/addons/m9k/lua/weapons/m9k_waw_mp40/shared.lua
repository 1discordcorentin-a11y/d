-- oink.industries
-- lua source: addons/m9k/lua/weapons/m9k_waw_mp40/shared.lua
SWEP.BlowbackEnabled = false --Enable Blowback?
SWEP.BlowbackVector = Vector(0,-1,0) --Vector to move bone <or root> relative to bone <or view> orientation.
SWEP.BlowbackCurrentRoot = 0 --Amount of blowback currently, for root
SWEP.BlowbackCurrent = 0 --Amount of blowback currently, for bones
SWEP.BlowbackBoneMods = nil --Viewmodel bone mods via SWEP Creation Kit
SWEP.Blowback_Only_Iron = true --Only do blowback on ironsights
SWEP.Blowback_PistolMode = false --Do we recover from blowback when empty?
SWEP.Blowback_Shell_Enabled = true
SWEP.Blowback_Shell_Effect = "ShellEject"-- ShotgunShellEject shotgun or ShellEject for a SMG    
SWEP.UseHands				= true
SWEP.LuaShellEject			= true
SWEP.DisableChambering		= true
SWEP.Type					= "Sub-Machine Gun"
SWEP.NZPaPName = "The Afterburner"

SWEP.ViewModelBoneMods = {
	["ValveBiped.Bip01_R_Forearm"] = { scale = Vector(1, 1, 1), pos = Vector(-2, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Forearm"] = { scale = Vector(1, 1, 1), pos = Vector(2, 0, 0), angle = Angle(0, 0, 0) },
	["tag_view"] = { scale = Vector(1, 1, 1), pos = Vector(5.818, -0.941, -1.255), angle = Angle(0, 0, 0) }
}


SWEP.DisableIdleAnimations	= true
SWEP.Category				= "Mac's CoD WaW SWEPs"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1" 	-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment			= "2" 	-- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName				= "MP40"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 2				-- Slot in the weapon selection menu
SWEP.SlotPos				= 21			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight				= 30			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "smg"		-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.SelectiveFire		= true
SWEP.CanBeSilenced		= false
SWEP.ViewModelFOV			= 76
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/v_waw_mp40_new.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_waw_mp40_new.mdl"	-- Weapon world model
SWEP.Base				= "bobs_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false

SWEP.Primary.Sound			= Sound("waw_mp40_new.Single")		-- Script that calls the primary fire sound
SWEP.Primary.Sound_SIL			= Sound("weapons/waw_mp40_new/fire_sil.wav")		-- Script that calls the primary fire sound
SWEP.Primary.RPM			= 535			-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 30
SWEP.Primary.DefaultClip		= 30
SWEP.Primary.KickUp				= 0.18
SWEP.Primary.KickDown			= 0.18
SWEP.Primary.KickHorizontal		= 0.14
SWEP.Primary.Automatic			= true		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= "pistol"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Secondary.IronFOV			= 75		-- How much you 'zoom' in. Less is more! 	

SWEP.IronSightsSensitivity = 0.35

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1
SWEP.FireModes = {
	"Auto",
	"Single"
}
SWEP.Primary.NumShots	= 1
SWEP.Primary.Damage		= 30
SWEP.Primary.Spread		= 0.007
SWEP.Primary.IronAccuracy = 0.005

-- Enter iron sight info and bone mod info below
SWEP.SightsPos = Vector(-2.62, 2.2, 1.36)
SWEP.SightsAng = Vector(1.6, -1.101, 0)
SWEP.IronSightsPos_RDS = Vector(-2.465, -5.4, 0.628)
SWEP.IronSightsAng_RDS = Vector(0.72, -1.35, 0)
SWEP.RunSightsPos = Vector (3.88, 0, 0.6)
SWEP.RunSightsAng = Vector (-10.2, 47.599, 0)
SWEP.InspectPos = Vector(4.559, 0, 2.039)
SWEP.InspectAng = Vector(1.399, 22.2, 12.8)


SWEP.Offset = {
        Pos = {
        Up = 1,
        Right = 1,
        Forward = 1,
        },
        Ang = {
        Up = 0,
        Right = -9,
        Forward = 180,
        },
		Scale = 1.0
}

SWEP.Attachments = {
	[1] = {
		header = "Sight",
		offset = {0, 0},
		atts = {"waw_aps"},
	},		
	[2] = {
		header = "Silencer",
		offset = {0, 0},
		atts = {"waw_sil"},
		order = 2,		
	},
	[3] = {
		header = "Perks",
		offset = {0, 0},
		atts = {"waw_reload","waw_putazo"},
		order = 4,		
	},
	[4] = {
		header = "Perks2",
		offset = {0, 0},
		atts = {"waw_fmj"},
		order = 5,
	},
	[5] = {
		header = "ammo",
		offset = {0, 0},
		atts = {"am_match","am_magnum"},
		order = 3,	
		
	}	
}

SWEP.VElements = {
	-- ["waw_aps"] = { type = "Model", model = "models/weapons/attach/Combine_waw.mdl", bone = "tag_weapon", rel = "", pos = Vector(-2, -0.38, 1.82), angle = Angle(0, 45.80, 0), size = Vector(0.4, 0.4, 0.27), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {},active = false },
	-- ["waw_sil"] = { type = "Model", model = "models/weapons/attach/waw_silencer.mdl", bone = "tag_weapon", rel = "", pos = Vector(17, -0.335, 0.12), angle = Angle(0, -0.1, 0), size = Vector(0.451, 0.371, 0.371), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {},active = false }	
}

SWEP.MuzzleFlashEffect          = "tfa_muzzleflash_smg" -- Change to a string of your muzzle flash effect.  Copy/paste one of the existing from the base.

