-- oink.industries
-- lua source: addons/m9k/lua/weapons/m9k_thompson_shook/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("m9k_thompson_shook") -- must be the name of your swep but NO CAPITALS!
if (GetConVar(SWEP.Gun.."_allowed")) != nil then 
	if not (GetConVar(SWEP.Gun.."_allowed"):GetBool()) then SWEP.Base = "bobs_blacklisted" SWEP.PrintName = SWEP.Gun return end
end
SWEP.Category				= "M9K Assault Rifles"
SWEP.Author				= "iron angles and models hexed and converted to gmod my Mr Fokkusu"
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1" 	-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment			= "2" 	-- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName				= "M1A1 Thompson"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 2				-- Slot in the weapon selection menu
SWEP.SlotPos				= 39			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight				= 30			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "ar2"		-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/v_notmic_thom.mdl"	-- Weapon view model
SWEP.WorldModel             = "models/weapons/w_RS2_TommyWorld.mdl" -- Weapon world model path
SWEP.UseHands = false
SWEP.Base				= "bobs_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false

SWEP.Primary.Sound			= Sound("Weapon_RS2TommySon.Fp")		-- Script that calls the primary fire sound
SWEP.Primary.TickDelay = 2
SWEP.Primary.ClipSize			= 28
SWEP.Primary.DefaultClip		= 28
SWEP.Primary.KickUp				= 0.2
SWEP.Primary.KickDown			= 0.2
SWEP.Primary.KickHorizontal		= 0.1
SWEP.Primary.Automatic			= true		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= "ar2"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Secondary.IronFOV			= 60		-- How much you 'zoom' in. Less is more! 	

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1

SWEP.Primary.NumShots	= 1
SWEP.Primary.Damage		= 31
SWEP.Primary.Spread		= 0.012
SWEP.Primary.IronAccuracy = 0.012

SWEP.IronSightsPos = Vector(-2.358, 0, 1.2)
SWEP.IronSightsAng = Vector(0.119, 0, 0)
SWEP.SightsPos = Vector(-2.358, 0, 1.2)
SWEP.SightsAng = Vector(0.119, 0, 0)
SWEP.RunSightsPos = Vector(3.44, 0, 1.08)
SWEP.RunSightsAng = Vector(-5.1, 37.799, 0)

SWEP.Offset = {
	Pos = {
		Up = -1.1,
		Right = 1,
		Forward = 1.8
	},
	Ang = {
		Up = 0,
		Right = -10,
		Forward = 180
	},
	Scale = 1
}
