-- oink.industries
-- lua source: addons/gmodrp_content/lua/weapons/bender_dsr50/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("bender_dsr50") -- must be the name of your swep but NO CAPITALS!
SWEP.Category				= "Bender Weapons" --Category where you will find your weapons
SWEP.Author				= "Bender"
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.PrintName				= "DSR50"		-- Weapon name (Shown on HUD)
SWEP.Slot				= 3				-- Slot in the weapon selection menu
SWEP.SlotPos				= 5			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- Set false if you want no crosshair from hip
SWEP.Weight				= 30			-- Rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.XHair					= true		-- Used for returning crosshair after scope. Must be the same as DrawCrosshair
SWEP.BoltAction				= true		-- Is this a bolt action rifle?
SWEP.HoldType 				= "ar2"		-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.ViewModelFOV			= 50
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/v_dsr50_sd.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_dsr50_sd.mdl"	-- Weapon world model
SWEP.ShowWorldModel			= false
SWEP.Base 				= "bender_scoped_base" --the Base this weapon will work on. PLEASE RENAME THE BASE!
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true

SWEP.Primary.Sound			= Sound("DSR.Single")		-- script that calls the primary fire sound
SWEP.Primary.RPM				= 50		-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 5		-- Size of a clip
SWEP.Primary.DefaultClip			= 30	-- Bullets you start with
SWEP.Primary.KickUp			= .8				-- Maximum up recoil (rise)
SWEP.Primary.KickDown			= .8			-- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal			= .12		-- Maximum up recoil (stock)
SWEP.Primary.Automatic			= false		-- Automatic/Semi Auto
SWEP.Primary.Ammo			= "SniperPenetratedRound"	-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Secondary.ScopeZoom			= 4
SWEP.Secondary.UseMilDot		= true	-- I mean it, only one

SWEP.data 				= {}
SWEP.data.ironsights			= 1
SWEP.ScopeScale 			= 0.5
SWEP.ReticleScale 				= 0.6

SWEP.Primary.Damage		= 200	--base damage per bullet
SWEP.Primary.Spread		= .001	--define from-the-hip accuracy 1 is terrible, .0001 is exact)
SWEP.Primary.IronAccuracy = .0001 -- ironsight accuracy, should be the same for shotguns

-- enter iron sight info and bone mod info below

SWEP.IronSightsPos = Vector(-3.201, 5.76, 0.759)
SWEP.IronSightsAng = Vector(-0.101, 0.1, 0)
SWEP.RunSightsPos = Vector (2.799, -0.721, 1.399)
SWEP.RunSightsAng = Vector (-6.801, 27.1, 0)

SWEP.WElements = {
    ["bender_dsr50"] = { type = "Model", model = "models/weapons/w_dsr50_sd.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(-1.364, 0, 0), angle = Angle(-172.842, 176.932, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} }
}

