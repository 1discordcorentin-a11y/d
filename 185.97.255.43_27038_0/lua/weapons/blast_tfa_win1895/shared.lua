-- oink.industries
-- lua source: lua/weapons/blast_tfa_win1895/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("blast_tfa_win1895") -- must be the name of your swep but NO CAPITALS!
SWEP.Category				= "Blast's TFA Assault Rifles" --Category where you will find your weapons
SWEP.Author					= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions			= ""
SWEP.PrintName				= "Winchester Model 1895"		-- Weapon name (Shown on HUD)	
SWEP.Slot					= 2			-- Slot in the weapon selection menu
SWEP.SlotPos				= 9			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox		= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   	= false		-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight					= 30		-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "ar2"		-- how others view you carrying the weapon
SWEP.UseHands				= true
SWEP.Type					= "Rifle"
SWEP.Manufacturer			= "Winchester Repeating Arms Company & Browning Arms Company"
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg makes for good sniper rifles

SWEP.ViewModelFOV			= 50
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/c_rif_win1895.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_snip_awp.mdl"	-- Weapon world model
SWEP.ShowWorldModel 		= false
SWEP.Base					= "tfa_gun_base" --the Base this weapon will work on. PLEASE RENAME THE BASE! 
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater 		= false

SWEP.Primary.Sound				= Sound("win1895.Single")	-- script that calls the primary fire sound
SWEP.Primary.RPM				= 53		-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 5			-- Size of a clip
SWEP.Primary.DefaultClip		= 70		-- Bullets you start with
SWEP.Primary.KickUp				= .8		-- Maximum up recoil (rise)
SWEP.Primary.KickDown			= .8		-- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal		= .8		-- Maximum up recoil (stock)
SWEP.Primary.Automatic			= false		-- Automatic/Semi Auto
SWEP.Primary.Ammo				= "ar2"		-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
SWEP.DefaultFireMode 			= ""
SWEP.FireModeName 				= "Lever-Action"
SWEP.MoveSpeed 					= 0.91
SWEP.IronSightsMoveSpeed 		= 0.81
SWEP.IronSightsSensitivity		= 0.8
SWEP.IronSightTime 				= 0.5
SWEP.ShotgunEmptyAnim_Shell = true --Enable insertion of a shell directly into the chamber on empty reload?
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets
--Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Secondary.IronFOV			= 50		-- How much you 'zoom' in. Less is more! 	

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1

SWEP.Primary.NumShots	= 1		--how many bullets to shoot per trigger pull
SWEP.Primary.Damage		= 80	--base damage per bullet
SWEP.Primary.Range 			= 19500 * 4 / 3-- The distance the bullet can travel in source units.  Set to -1 to autodetect based on damage/rpm.
SWEP.Primary.Spread		= .015	--define from-the-hip accuracy 1 is terrible, .0001 is exact)
SWEP.Primary.IronAccuracy = .005 -- ironsight accuracy, should be the same for shotguns

SWEP.Shotgun = true --Enable shotgun style reloading.
SWEP.ShotgunEmptyAnim = true --Enable emtpy reloads on shotguns?
SWEP.ShotgunEmptyAnim_Shell = false --Enable insertion of a shell directly into the chamber on empty reload?
SWEP.ShellTime = 0.7 -- For shotguns, how long it takes to insert a shell.

-- Enter iron sight info and bone mod info below
SWEP.SightsPos = Vector(-2.05, 0.839, 0.757)
SWEP.SightsAng = Vector(-0.094, -0.013, 0.28)
SWEP.RunSightsPos = Vector(4.829, -2.287, -5.43)
SWEP.RunSightsAng = Vector(-7.198, 33.539, -30.251)
SWEP.InspectPos = Vector(15.609, -0.839, 2.96)
SWEP.InspectAng = Vector(17.406, 35.182, 30.954)

SWEP.WElements = {
	["win1895"] = { type = "Model", model = "models/weapons/w_rif_win1895.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(11.289, 0.801, -3.36), angle = Angle(-10.216, 0, -180), size = Vector(0.85, 0.85, 0.85), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}
