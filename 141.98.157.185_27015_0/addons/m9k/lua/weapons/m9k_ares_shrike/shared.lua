-- oink.industries
-- lua source: addons/m9k/lua/weapons/m9k_ares_shrike/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("m9k_ares_shrike") -- must be the name of your swep but NO CAPITALS!
if (GetConVar(SWEP.Gun.."_allowed")) != nil then
	if not (GetConVar(SWEP.Gun.."_allowed"):GetBool()) then SWEP.Base = "bobs_blacklisted" SWEP.PrintName = SWEP.Gun return end
end
SWEP.Category				= "M9K Machine Guns"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1" 	-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment			= "2" 	-- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName				= "Ares Shrike"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 3				-- Slot in the weapon selection menu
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

SWEP.ViewModelFOV			= 65
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/v_ares_shrike01.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_ares_shrike.mdl"	-- Weapon world model
SWEP.Base				= "bobs_lmg_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false

SWEP.LMG = true
SWEP.Primary.Sound			= Sound("Weapon_shrk.Single")		-- Script that calls the primary fire sound
SWEP.Primary.TickDelay			= 2
SWEP.Primary.ClipSize			= 200
SWEP.Primary.DefaultClip		= 200
SWEP.Primary.KickUp				= 0.55
SWEP.Primary.KickDown			= 0.55
SWEP.Primary.KickHorizontal		= 0.25
SWEP.Primary.Automatic			= true		-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= "ar2"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Secondary.IronFOV			= 65		-- How much you 'zoom' in. Less is more! 	

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1

SWEP.Primary.NumShots	= 1
SWEP.Primary.Damage		= 30
SWEP.Primary.Spread		= 0.027
SWEP.Primary.IronAccuracy = 0.027

-- Enter iron sight info and bone mod info below
SWEP.IronSightsPos = Vector(-3.804, 0, 0.495)
SWEP.IronSightsAng = Vector(0.119, -0.019, 0)
SWEP.SightsPos = Vector(-3.804, 0, 0.495)
SWEP.SightsAng = Vector(0.119, -0.019, 0)
SWEP.RunSightsPos = Vector(1.639, -3.444, 0)
SWEP.RunSightsAng = Vector(-7.46, 47.048, 0)

SWEP.DeployDelay = 2
SWEP.DeploySlowAnim = true
SWEP.ReloadMultiply = .4
SWEP.RunSpeed = 150
SWEP.WalkSpeed = 120
