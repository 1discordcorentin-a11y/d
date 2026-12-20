-- oink.industries
-- lua source: addons/m9k_ak47_printstream/lua/weapons/sh_ak47_printstream/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("sh_ak47_printstream") -- must be the name of your swep but NO CAPITALS!
SWEP.Category				= "Shayush Guns" --Category where you will find your weapons
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.PrintName				= "AK47 PRINTSTREAM"		-- Weapon name (Shown on HUD)

SWEP.Slot				= 2

SWEP.SlotPos				= 3

SWEP.DrawAmmo				= true

SWEP.DrawWeaponInfoBox		= false

SWEP.BounceWeaponIcon   	= false

SWEP.DrawCrosshair			= true

SWEP.Weight					= 43

SWEP.AutoSwitchTo			= true

SWEP.AutoSwitchFrom			= true

SWEP.HoldType 				= "ar2"





SWEP.ViewModelFOV			= 70

SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/v_sh_prnt.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_sh_prnt.mdl"
SWEP.ShowWorldModel			= false
SWEP.Base				= "sh_gun_base" --the Base this weapon will work on. PLEASE RENAME THE BASE!
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false

SWEP.Primary.Sound			= Sound("sh_printstream-1")		-- Script that calls the primary fire sound

SWEP.Primary.RPM			= 666	-- This is in Rounds Per Minute

SWEP.Primary.ClipSize			= 30		-- Size of a clip

SWEP.Primary.DefaultClip		= 60		-- Bullets you start with

SWEP.Primary.KickUp				= 0.3		-- Maximum up recoil (rise)

SWEP.Primary.KickDown			= 0.3		-- Maximum down recoil (skeet)

SWEP.Primary.KickHorizontal		= 0.3		-- Maximum up recoil (stock)

SWEP.Primary.Automatic			= true		-- Automatic = true; Semi Auto = false

SWEP.Primary.Ammo			= "ar2"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun

-- Pistol, buckshot, and slam always ricochet.

--Use AirboatGun for a light metal peircing shotgun pellets

SWEP.SelectiveFire		= true

SWEP.CanBeSilenced		= false



SWEP.Secondary.IronFOV			= 55		-- How much you 'zoom' in. Less is more!



SWEP.data 				= {}				--The starting firemode

SWEP.data.ironsights			= 1



SWEP.Primary.Damage		= 31	-- Base damage per bullet

SWEP.Primary.Spread		= 0.01	-- Define from-the-hip accuracy 1 is terrible, .0001 is exact)

SWEP.Primary.IronAccuracy = .001 -- Ironsight accuracy, should be the same for shotguns



-- Enter iron sight info and bone mod info below

SWEP.SightsPos = Vector(-5.174, -4, 1.879)

SWEP.SightsAng = Vector(-0.239, -0.158, -2)

SWEP.RunSightsPos = Vector(0.804, -9.648, -1)

SWEP.RunSightsAng = Vector(-12.664, 49.245, -15.478)


SWEP.WElements = {

	["sh_printstream_wrld"] = { type = "Model", model = "models/weapons/w_sh_prnt.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(3.444, 1.483, 0.4), angle = Angle(-12.407, 2.015, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }

}

