-- oink.industries
-- lua source: addons/m9k_silver_engraved_desert_eagle/lua/weapons/m9k_silver_deagle/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("m9k_silver_deagle") -- must be the name of your swep but NO CAPITALS!
SWEP.Category				= "Ayxanov" --Category where you will find your weapons
SWEP.Author					= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions			= ""
SWEP.PrintName				= "Silver Engraved Deagle"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 2				-- Slot in the weapon selection menu
SWEP.SlotPos				= 101			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox		= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   	= false		-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight					= 30		-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "pistol"		-- how others view you carrying the weapon
SWEP.ViewModelFOV			= 90
SWEP.ViewModelFlip			= true
SWEP.ViewModel				= "models/weapons/v_silver_deagle.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_silver_deagle.mdl"	-- Weapon world model
SWEP.ShowWorldModel			= false
SWEP.Base				= "ayxan_gun_base" --the Base this weapon will work on. PLEASE RENAME THE BASE! 
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater 		= false
SWEP.Primary.Sound				= Sound("silver_deagle.Single")		-- Script that calls the primary fire sound
SWEP.Primary.RPM				= 200			-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 7		-- Size of a clip
SWEP.Primary.DefaultClip		= 120		-- Bullets you start with
SWEP.Primary.KickUp				= 2		-- Maximum up recoil (rise)
SWEP.Primary.KickDown			= 0.5		-- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal		= 0.8		-- Maximum up recoil (stock)
SWEP.Primary.Automatic			= false		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= "357"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
SWEP.Secondary.IronFOV			= 65		-- How much you 'zoom' in. Less is more! 	
SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1
SWEP.Primary.Damage		= 90	-- Base damage per bullet
SWEP.Primary.Spread		= .02	-- Define from-the-hip accuracy 1 is terrible, .0001 is exact)
SWEP.Primary.IronAccuracy = .0095 -- Ironsight accuracy, should be the same for shotguns
SWEP.SightsPos = Vector(3.755, 2, 1.65)
SWEP.SightsAng = Vector(0, 0, 0)
SWEP.RunSightsPos = Vector(0, -4.457, -5.046)
SWEP.RunSightsAng = Vector(45, 0, 0)

SWEP.WElements = {
	["m9k_silver_deagle"] = { type = "Model", model = "models/weapons/w_silver_deagle.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(0, 0.56, 0), angle = Angle(-0.136, -5.81, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}
