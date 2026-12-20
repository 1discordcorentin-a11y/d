-- oink.industries
-- lua source: addons/m9k/lua/weapons/juju_ppsh/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("juju_ppsh") -- must be the name of your swep but NO CAPITALS!
SWEP.Category				= "Juju's Weapons" --Category where you will find your weapons
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.PrintName				= "PPSh-41"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 2				-- Slot in the weapon selection menu
SWEP.SlotPos				= 4			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox		= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   	= false		-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= false		-- set false if you want no crosshair
SWEP.Weight					= 30		-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "ar2"		-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg makes for good sniper rifles

SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= true
SWEP.ViewModel				= "models/weapons/v_ju_ppsh.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_ju_ppsh.mdl"	-- Weapon world model
SWEP.ShowWorldModel			= false
SWEP.Base				= "bobs_gun_base" --the Base this weapon will work on. PLEASE RENAME THE BASE! 
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false

SWEP.Primary.Sound			= Sound("juju_ppsh_shot")		-- Script that calls the primary fire sound
SWEP.SoundLevel = 50
SWEP.Primary.SilencedSound 	= Sound("")		-- Sound if the weapon is silenced
SWEP.Primary.TickDelay			= 1
SWEP.Primary.ClipSize			= 25
SWEP.Primary.DefaultClip		= 25
SWEP.Primary.KickUp				= 0.3
SWEP.Primary.KickDown			= 0.266
SWEP.Primary.KickHorizontal		= 0.2
SWEP.Primary.Automatic			= true		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= "smg1"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. 
--Use AirboatGun for a light metal peircing shotgun pellets
SWEP.SelectiveFire		= true
SWEP.CanBeSilenced		= false

SWEP.Secondary.IronFOV			= 83		-- How much you 'zoom' in. Less is more! 	

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1

SWEP.Primary.Damage		= 23
SWEP.Primary.Spread		= 0.019
SWEP.Primary.IronAccuracy = 0.019

-- Enter iron sight info and bone mod info below
SWEP.IronSightsPos = Vector(3.91, 0, 1.879)
SWEP.IronSightsAng = Vector(0.4, 0.1, 0)
SWEP.SightsPos = Vector(3.91, 0, 1.879)
SWEP.SightsAng = Vector(0.4, 0.1, 0)
SWEP.RunSightsPos = Vector(0.804, -4.222, -12.061)
SWEP.RunSightsAng = Vector(39.396, -49.951, 0)

SWEP.WElements = {
	["element_name"] = { type = "Model", model = "models/weapons/w_ju_ppsh.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(4.675, 1.557, -4.676), angle = Angle(-169.482, -180, 0), size = Vector(0.82, 0.82, 0.82), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}

