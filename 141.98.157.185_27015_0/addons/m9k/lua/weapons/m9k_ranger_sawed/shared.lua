-- oink.industries
-- lua source: addons/m9k/lua/weapons/m9k_ranger_sawed/shared.lua
SWEP.Gun = ("m9k_ranger_sawed") -- must be the name of your swep but NO CAPITALS!
SWEP.Category				= "M9K Shotguns"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1" 	-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment			= "2" 	-- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName				= "Sawed-off Shotgun"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 3				-- Slot in the weapon selection menu
SWEP.SlotPos				= 21			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight				= 30			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.UseHands = true
SWEP.HoldType 				= "shotgun"	-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.ViewModel			= "models/weapons/tfa_custom/c_custom_ranger.mdl" --Viewmodel path
SWEP.ViewModelFOV			= 74		-- This controls how big the viewmodel looks.  Less is more.
SWEP.ViewModelFlip			= false		-- Set this to true for CSS models, or false for everything else (with a righthanded viewmodel.)

SWEP.WorldModel			= "models/weapons/tfa_custom/w_custom_ranger.mdl" -- Weapon world model path
SWEP.Base 				= "bobs_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true

SWEP.Primary.Sound = Sound("TFA_CUSTOM_RANGER.1") -- This is the sound of the weapon, when you shoot.
SWEP.Primary.RPM				= 180		-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 2
SWEP.Primary.DefaultClip		= 8
SWEP.Primary.KickUp				= 3
SWEP.Primary.KickDown			= 5
SWEP.Primary.KickHorizontal		= 5
SWEP.Primary.Automatic			= false		-- Automatic/Semi Auto
SWEP.Primary.Ammo			= "buckshot"	-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Secondary.IronFOV			= 0		-- How much you 'zoom' in. Less is more! 

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1

SWEP.ShellTime			= 0.9

SWEP.Primary.NumShots	= 7
SWEP.Primary.Damage		= 35
SWEP.Primary.Spread		= 0.15
SWEP.Primary.IronAccuracy = 0.2
SWEP.DeployDelay = 0.5
-- Because irons don't magically give you less pellet spread!

-- Enter iron sight info and bone mod info below
SWEP.SightsPos = Vector(0, 0, 0)
SWEP.SightsAng = Vector(0, 0, 0)

SWEP.RunSightsPos = Vector(2.93, -5.854, -7.8)
SWEP.RunSightsAng = Vector(47.805, 0, 0)

SWEP.Secondary.IronFOV = 80 -- How much you 'zoom' in. Less is more!  Don't have this be <= 0.  A good value for ironsights is like 70.

SWEP.IronSightsPos = Vector(-2.936, 3, 1.992)
SWEP.IronSightsAng = Vector(2, 0, 0)

SWEP.Offset = {
	Pos = {
		Up = -5,
		Right = 1,
		Forward = 10
	},
	Ang = {
		Up = 93,
		Right = -6,
		Forward = 190
	},
	Scale = 1
}
