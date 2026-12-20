-- oink.industries
-- lua source: addons/m9k/lua/weapons/m9k_lewis/shared.lua
SWEP.Gun = ("m9k_lewis") -- must be the name of your swep but NO CAPITALS!
if (GetConVar(SWEP.Gun.."_allowed")) != nil then
	if not (GetConVar(SWEP.Gun.."_allowed"):GetBool()) then SWEP.Base = "bobs_blacklisted" SWEP.PrintName = SWEP.Gun return end
end

SWEP.Category				= "TFA Universal"
SWEP.Author				= "NeoSource"
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= "Fire bullets."
SWEP.MuzzleAttachment			= "1" 	-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment			= "2" 	-- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName				= "Lewis Gun"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 2				-- Slot in the weapon selection menu
SWEP.SlotPos				= 2		-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= true		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight				= 30			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "ar2"		-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.DisableChambering = true
SWEP.CanBeSilenced		= false
SWEP.ViewModelFOV			= 64
SWEP.ViewModelFlip			= false
SWEP.ViewModel =    "models/weapons/v_mach_lewis.mdl"	-- Weapon view model 
SWEP.Base				= "bobs_lmg_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false
SWEP.Akimbo = false
SWEP.AdminOnly = false

SWEP.SelectiveFire		= false
SWEP.WorldModel = "models/weapons/w_smg1.mdl"
SWEP.ShowWorldModel = false
SWEP.WElements = {
	["element_name"] = { type = "Model", model = "models/weapons/w_mach_lewis.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(4.5, 0.493, -0.201), angle = Angle(-3, 0, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}

SWEP.Primary.PenetrationMultiplier = 1
SWEP.Primary.Sound			= Sound("weapons/lewis/fire.wav")		-- Script that calls the primary fire sound
SWEP.Primary.RPM			= 500	-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 75
SWEP.NoEmptyReload			= true	-- Use the normal reload on an empty mag too
SWEP.Primary.DefaultClip		= 150
SWEP.Primary.KickUp				= 0.35
SWEP.Primary.KickDown			= 0.4
SWEP.Primary.KickHorizontal		= 0.3
SWEP.Primary.Automatic			= true	-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= "ar2"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Primary.Knockback = 0

SWEP.Secondary.IronFOV			= 75		-- How much you 'zoom' in. Less is more! 	

SWEP.IronSightsSensitivity = 0.75

SWEP.ForceDryFireOff = true --Disables dryfire.  Set to false to enable them.
SWEP.DisableIdleAnimations = true --Disables idle animations.  Set to false to enable them.
SWEP.ForceEmptyFireOff = false --Disables empty fire animations.  Set to false to enable them.

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1

SWEP.DoMuzzleFlash = true --Do a muzzle flash?
SWEP.CustomMuzzleFlash = true --Disable muzzle anim events and use our custom flashes?
SWEP.AutoDetectMuzzleAttachment = false --For multi-barrel weapons, detect the proper attachment?
SWEP.MuzzleFlashEffect = "tfa_muzzleflash_generic" --Change to a string of your muzzle flash effect

SWEP.TracerCount 		= 1 	--0 disables, otherwise, 1 in X chance
SWEP.Primary.Force = 60
SWEP.Primary.HullSize = 0

SWEP.Primary.NumShots	= 1
SWEP.Primary.Damage				= 38
SWEP.Primary.Spread		= 0.02
SWEP.Primary.IronAccuracy = 0.02
SWEP.MaxPenetrationCounter=4

SWEP.Primary.SpreadMultiplierMax = 1.5 --How far the spread can expand when you shoot.
SWEP.Primary.SpreadIncrement = 1/3.5 --What percentage of the modifier is added on, per shot.
SWEP.Primary.SpreadRecovery = 5 --How much the spread recovers, per second.

-- Enter iron sight info and bone mod info below

SWEP.IronSightsPos = Vector(-3.33, 0, 2.16)
SWEP.IronSightsAng = Vector(-0.101, 0, 0)

SWEP.RunSightsPos = Vector(1.48, 0, -0.681)
SWEP.RunSightsAng = Vector(-8.5, 22.799, 0)
SWEP.InspectPos = Vector(7, 0, 0.68)
SWEP.InspectAng = Vector(6.73, 26.733, 5.627)

SWEP.DeploySlowAnim = false

SWEP.Offset = {
        Pos = {
        Up = -3.6,
        Right = 2,
        Forward = 5.6,
        },
        Ang = {
        Up = 93,
        Right = -3,
        Forward = -175,
        },
		Scale = 1.2
}

