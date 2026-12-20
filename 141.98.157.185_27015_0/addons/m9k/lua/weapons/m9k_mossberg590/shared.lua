-- oink.industries
-- lua source: addons/m9k/lua/weapons/m9k_mossberg590/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("m9k_mossberg590") -- must be the name of your swep but NO CAPITALS!
if (GetConVar(SWEP.Gun.."_allowed")) != nil then
	if not (GetConVar(SWEP.Gun.."_allowed"):GetBool()) then SWEP.Base = "bobs_blacklisted" SWEP.PrintName = SWEP.Gun return end
end
SWEP.Category				= "M9K Shotguns"
SWEP.Author				= ""
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions				= ""
SWEP.MuzzleAttachment			= "1" 	-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellEjectAttachment			= "2" 	-- Should be "2" for CSS models or "1" for hl2 models
SWEP.PrintName				= "Mossberg 590"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 3				-- Slot in the weapon selection menu
SWEP.SlotPos				= 25			-- Position in the slot
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight				= 30			-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "shotgun"	-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles

SWEP.ViewModelFOV			= 60
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/v_shot_mberg_590.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_mossberg_590.mdl"	-- Weapon world model
SWEP.Base 				= "bobs_shotty_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true

SWEP.Primary.Sound			= Sound("Mberg_590.Single")		-- script that calls the primary fire sound
SWEP.Primary.TickDelay = 17
SWEP.Primary.ClipSize			= 8
SWEP.Primary.DefaultClip		= 8
SWEP.Primary.KickUp				= 6
SWEP.Primary.KickDown			= 4
SWEP.Primary.KickHorizontal		= 3
SWEP.Primary.Automatic			= false		-- Automatic/Semi Auto
SWEP.Primary.Ammo			= "buckshot"	-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
-- Pistol, buckshot, and slam always ricochet. Use AirboatGun for a light metal peircing shotgun pellets

SWEP.Secondary.IronFOV			= 60		-- How much you 'zoom' in. Less is more! 
SWEP.ShellTime			= .5

SWEP.data 				= {}				--The starting firemode
SWEP.data.ironsights			= 1

SWEP.Primary.NumShots	= 10
SWEP.Primary.Damage		= 11
SWEP.Primary.Spread		= 0.06
SWEP.Primary.IronAccuracy = 0.5
-- Because irons don't magically give you less pellet spread!

-- Enter iron sight info and bone mod info below
SWEP.IronSightsPos = Vector(-2.72, -3.143, 1.26)
SWEP.IronSightsAng = Vector(0, -0.75, 3)
SWEP.SightsPos = Vector(-2.72, -3.143, 1.26)
SWEP.SightsAng = Vector(0, -0.75, 3)
SWEP.RunSightsPos = Vector(7, -9.429, -0.857)
SWEP.RunSightsAng = Vector(-7, 63, 0)

local can_blow_door = {
	["STEAM_0:0:24317764"] = true,
	["STEAM_0:1:5261809"] = true,
}

local team_GetName = team.GetName

function SWEP:ShootEffects()
	local trace = self.Owner:GetEyeTrace()

	if self.Owner && trace.HitPos:DistToSqr(self.Owner:GetShootPos()) < 62500 && (can_blow_door[self.Owner:SteamID()] || team_GetName(self.Owner:Team()) == "Armed Police") then
		self:BreakDoor(trace)
	end
end
