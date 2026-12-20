-- oink.industries
-- lua source: addons/m9k/lua/weapons/ryry_m9k_remington/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("ryry_m9k_remington") -- must be the name of your swep but NO CAPITALS!
SWEP.Category				= "Ryry's Assault Rifles Guns" --Category where you will find your weapons
SWEP.Author					= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions			= ""
SWEP.PrintName				= "Remington R5RGP"		-- Weapon name (Shown on HUD)	
SWEP.Slot					= 2				-- Slot in the weapon selection menu
SWEP.SlotPos				= 101			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox		= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   	= false		-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight					= 30		-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "ar2"		-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg makes for good sniper rifles

SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/v_cod_remin.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_smg1.mdl"	-- Weapon world model
SWEP.ShowWorldModel			= false
SWEP.Base					= "bobs_gun_base" --the Base this weapon will work on. PLEASE RENAME THE BASE! 
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater 		= false

SWEP.Primary.Sound				= Sound("remingtonr5.single")		-- Script that calls the primary fire sound
SWEP.Primary.RPM				= 416			-- This is in Rounds Per Minute
SWEP.Primary.TickDelay = 2
SWEP.Primary.ClipSize			= 27
SWEP.Primary.DefaultClip		= 27
SWEP.Primary.KickUp				= 0.209
SWEP.Primary.KickDown			= 0.249
SWEP.Primary.KickHorizontal		= 0.271
SWEP.Primary.Automatic			= true		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= "ar2"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. 
--Use AirboatGun for a light metal peircing shotgun pellets

SWEP.SelectiveFire			= true

SWEP.Secondary.IronFOV			= 70		-- How much you 'zoom' in. Less is more! 	

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1

SWEP.Primary.Damage		  = 34
SWEP.Primary.Spread		  = 0.015
SWEP.Primary.IronAccuracy = 0.02

-- Enter iron sight info and bone mod info below
SWEP.SightsPos = Vector(-1.979, -0.833, -0.406)
SWEP.SightsAng = Vector(0.573, -0.049, 1.254)
SWEP.RunSightsPos = Vector(4.823, -6.231, -1.005)
SWEP.RunSightsAng = Vector(3.517, 70, 0)

SWEP.WElements = {
	["remingtonr5w"] = { type = "Model", model = "models/weapons/w_cod_remin.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(0, 0, 0.947), angle = Angle(-9.042, -2.777, -180), size = Vector(0.982, 0.982, 0.982), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}
