-- oink.industries
-- lua source: addons/tfa_at_bar_1918_verdun/lua/weapons/tfa_verdun_bar1918/shared.lua
-- Variables that are used on both client and server
SWEP.Gun = ("tfa_verdun_bar1918") -- must be the name of your swep but NO CAPITALS!
SWEP.Category				= "TFA Verdun" --Category where you will find your weapons
SWEP.MuzzleAttachment			= "1" 	-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellAttachment			= "2" 	-- Should be "2" for CSS models or "1" for hl2 models
SWEP.Manufacturer = "Colt, Winchester Repeating Arms Company" --Gun Manufactrer (e.g. Hoeckler and Koch )
SWEP.Author				= "The Master MLG"
SWEP.Contact				= ""
SWEP.Purpose				= "The BAR M1918, consuetudinarily and mousily accited as the zeugmatically telamon of the entire phyla of the American automatic rifles and machine guns that was Browning, this weapon snugly gathered momentum and an inquilinious je ne sais quoi in the WW1, and with the effluxion of time (après the WW1 rose to an blearily inverecund crescendo) it was inseverably served up to the chassis of many European countries that would, eventually, be sophronized into ''The Allies'' in the extensity of the WW2, but in agathokakologically and dichotomously vetitive facsimiles. henceforward, i will be shooting the breeze anent the vetitive but tartuffish-to-design facsimiles the BAR M1918 that were waylaid to this postliminious emporium of countries that would tog out and explicitize the interwar period, the phony war period and suchlike; '' Browning wz. 1928'', ''FN Model D'', ''Colt Monitor''. In accended gale-force symbiosis with that agleam datum, it should also be valorously raked in that this weapon also hewed to the succedaneously intercalated fait accompli of it (that was pondered aforehand by America and the allies of it), thereby, Europe's ordnances would no longer demeritoriously and drily snaffle up the disillusionment that was still having their soldiers harness the Chauchat and the M1909 Benét–Mercié, which was somewhat of a scacchic move on both ends. natheless, this stratagem also oiled the wheels of that malefactory turpitude in both France's and Belgian's arrearage due to quite the ongoing but lentitudinous recoupment from what the Germans did to both years ago in the WW1."
SWEP.Instructions				= ""
SWEP.PrintName				= "BAR M1918"		-- Weapon name (Shown on HUD)	
SWEP.Slot				= 2				-- Slot in the weapon selection menu
SWEP.SlotPos				= 3			-- Position in the slot
SWEP.Type				    = "Light machine gun/Automatic rifle"
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox		= false		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   	= false		-- Should the weapon icon bounce?
SWEP.DrawCrosshair			= true		-- set false if you want no crosshair
SWEP.Weight					= 35		-- rank relative ot other weapons. bigger is better
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.HoldType 				= "ar2"		-- how others view you carrying the weapon
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive 
-- you're mostly going to use ar2, smg, shotgun or pistol. rpg makes for good sniper rifles

SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/v_verdun_bar1918.mdl"	-- Weapon view model
SWEP.WorldModel				= "models/weapons/w_verdun_bar1918.mdl"	-- Weapon world model
SWEP.Base				= "tfa_bash_base" --the Base this weapon will work on. PLEASE RENAME THE BASE! 
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater = false
SWEP.ShowWorldModel			= true
SWEP.UseHands = true

SWEP.Primary.Sound			= Sound("TFA_VERDUN_BAR1918.1")
SWEP.Primary.RPM			= 650			-- This is in Rounds Per Minute
SWEP.Primary.ClipSize			= 20		-- Size of a clip
SWEP.Primary.DefaultClip		= SWEP.Primary.ClipSize * 3		-- Bullets you start with
SWEP.Primary.KickUp			= 0.605		-- Maximum up recoil (rise)
SWEP.Primary.KickDown			= 0.555		-- Maximum down recoil (skeet)
SWEP.Primary.KickHorizontal		= 0.505		-- Maximum up recoil (stock)
SWEP.Primary.StaticRecoilFactor = 0.635
SWEP.IronRecoilMultiplier = 0.615
SWEP.Primary.Automatic			= true	-- Automatic = true; Semi Auto = false
SWEP.Primary.Ammo			= "ar2"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
SWEP.MoveSpeed = 0.95 --Multiply the player's movespeed by this.
SWEP.DisableChambering = true
SWEP.IronSightsMoveSpeed = SWEP.MoveSpeed  * 0.92 --Multiply the player's movespeed by this when sighting.
-- Pistol, buckshot, and slam always ricochet. 
--Use AirboatGun for a light metal peircing shotgun pellets
SWEP.SelectiveFire		= true
SWEP.DisableBurstFire = true --Only auto/single?

SWEP.Secondary.IronFOV			= 70		-- How much you 'zoom' in. Less is more! 	

SWEP.data 				= {}				--The starting firemode

SWEP.Primary.Damage		=  60 -- Base damage per bullet
SWEP.Primary.Spread		= .0175	-- Define from-the-hip accuracy 1 is terrible, .0001 is exact)
SWEP.Primary.IronAccuracy = .00605 -- Ironsight accuracy, should be the same for shotguns

-- Enter iron sight info and bone mod info below
SWEP.IronSightsPos = Vector(-2.31, 0, 1.45)
SWEP.IronSightsAng = Vector(0.1, 0.005, 0)
SWEP.InspectPos = Vector(6.505, -1.204, 0.127)
SWEP.InspectAng = Vector(3.898, 15.122, 9.317)

SWEP.Offset = {
	Pos = {
		Up = -2.35,
		Right = 0.65,
		Forward = 16.65
	},
	Ang = {
		Up = 0,
		Right = -10,
		Forward = 180,
	},
	Scale = 0.9
} --Procedural world model animation, defaulted for CS:S purposes.

SWEP.Attachments = {
                        [1] = { offset = { 0, 0 }, atts = { "bar1918_40m" }, order = 1 },
                        [2] = { offset = { 0, 0 }, atts = { "am_match", "am_magnum" }, order = 2 }
}

SWEP.VElements = {
        ["mag"] = { type = "Model", model = "models/weapons/upgrades/v_verdun_bar1918_20mag.mdl", bone = "A_Suppressor", rel = "", pos = Vector(-2.609, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = true, bonemerge = true },
        ["mag_ext"] = { type = "Model", model = "models/weapons/upgrades/v_verdun_bar1918_40mag.mdl", bone = "A_Suppressor", rel = "", pos = Vector(-2.609, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true }
}


SWEP.WElements = {
	["ref"] = { type = "Model", model = SWEP.WorldModel, bone = "oof", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
                 ["mag"] = { type = "Model", model = "models/weapons/upgrades/w_verdun_bar1918_mag20.mdl", bone = "A_Suppressor", rel = "", pos = Vector(-2.609, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = true, bonemerge = true },
        ["mag_ext"] = { type = "Model", model = "models/weapons/upgrades/w_verdun_bar1918_mag40.mdl", bone = "A_Suppressor", rel = "", pos = Vector(-2.609, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true }
}

SWEP.Idle_Mode = TFA.Enum.IDLE_BOTH --TFA.Enum.IDLE_DISABLED = no idle, TFA.Enum.IDLE_LUA = lua idle, TFA.Enum.IDLE_ANI = mdl idle, TFA.Enum.IDLE_BOTH = TFA.Enum.IDLE_ANI + TFA.Enum.IDLE_LUA

SWEP.BlowbackEnabled = false
SWEP.BlowbackVector = Vector(0,-2,0.0)
SWEP.Blowback_Shell_Effect = "RifleShellEject"

SWEP.LuaShellEject = true

SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_ANI -- ANI = mdl, HYBRID = ani + lua, Lua = lua only

SWEP.SprintAnimation = {
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "base_sprint", --Number for act, String/Number for sequence
		["is_idle"] = true
	}
}

