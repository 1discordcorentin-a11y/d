-- oink.industries
-- lua source: addons/m9k/lua/weapons/doi_stg44/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("doi_stg44") -- must be the name of your swep but NO CAPITALS!
if CLIENT then SWEP.WepSelectIcon = surface.GetTextureID( "vgui/hud/b_h_power" ) end
SWEP.Category				= "( TFA/M9K ) Collection" --Category where you will find your weapons
SWEP.Author				= "The Master MLG"
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.PrintName				= "STG-44"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 2				-- Slot in the weapon selection menu
SWEP.SlotPos				= 3			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox		= true		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   	= false		-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight					= 45		-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "ar2"		-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg makes for good sniper rifles

SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/v_rif_stg44.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_rif_ak47.mdl"	-- Weapon world model
SWEP.ShowWorldModel			= false
SWEP.Base				= "bobs_gun_base" --the Base this weapon will work on. PLEASE RENAME THE BASE! 
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false
SWEP.ShowWorldModel			= false

SWEP.Primary.Sound			= Sound("weapons/stg44/stg44_fp.wav")		-- Script that calls the primary fire sound
SWEP.Primary.TickDelay = 3
SWEP.Primary.ClipSize			= 20
SWEP.Primary.DefaultClip		= 20
SWEP.Primary.KickUp				= 0.2
SWEP.Primary.KickDown			= 0.2
SWEP.Primary.KickHorizontal		= 0.114
SWEP.Primary.Automatic			= true		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= "ar2"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. 
--Use AirboatGun for a light metal peircing shotgun pellets
SWEP.SelectiveFire		= false
SWEP.CanBeSilenced		= false

SWEP.Secondary.IronFOV			= 55		-- How much you 'zoom' in. Less is more! 	

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1

SWEP.Primary.Damage		= 40
SWEP.Primary.Spread		= 0.01
SWEP.Primary.IronAccuracy = 0.01

-- Enter iron sight info and bone mod info below
SWEP.SightsPos = Vector(-2.32, 0, 0.479)
SWEP.SightsAng = Vector(1.052, 0, 0)
SWEP.RunSightsPos = Vector(7.765, -6.322, -3.639)
SWEP.RunSightsAng = Vector(-4.108, 62.476, -12.658)

SWEP.WElements = {
	["world_model"] = { type = "Model", model = "models/weapons/w_rif_stg44.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(0, 0, 0), angle = Angle(-177.086, -180, 0), size = Vector(0.903, 0.903, 0.903), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}

