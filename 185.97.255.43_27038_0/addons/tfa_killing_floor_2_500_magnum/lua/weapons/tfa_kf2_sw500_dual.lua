-- oink.industries
-- lua source: addons/tfa_killing_floor_2_500_magnum/lua/weapons/tfa_kf2_sw500_dual.lua
SWEP.Base				= "tfa_bash_base"
SWEP.Category			= "TFA Killing Floor 2" --The category.  Please, just choose something generic or something I've already done if you plan on only doing like one swep..
SWEP.Description        = "For the even MORE serious gunslinger."
SWEP.Type				= "Dual Hand Cannons"
SWEP.Manufacturer		= "" --Gun Manufactrer (e.g. Hoeckler and Koch )
SWEP.Author				= "Jade" --Author Tooltip
SWEP.Contact			= "" --Contact Info Tooltip
SWEP.Purpose			= "" --Purpose Tooltip
SWEP.Instructions		= "" --Instructions Tooltip
SWEP.Spawnable			= true --Can you, as a normal user, spawn this?
SWEP.AdminSpawnable		= true --Can an adminstrator spawn this?  Does not tie into your admin mod necessarily, unless its coded to allow for GMod's default ranks somewhere in its code.  Evolve and ULX should work, but try to use weapon restriction rather than these.
SWEP.DrawCrosshair		= true		-- Draw the crosshair?
SWEP.DrawCrosshairIS	= true --Draw the crosshair in ironsights?
SWEP.PrintName			= ".500 Magnums"		-- Weapon name (Shown on HUD)
SWEP.Slot				= 1				-- Slot in the weapon selection menu.  Subtract 1, as this starts at 0.
SWEP.SlotPos			= 54			-- Position in the slot
SWEP.AutoSwitchTo		= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom		= true		-- Auto switch from if you pick up a better weapon
SWEP.Weight				= 62			-- This controls how "good" the weapon is for autopickup.

SWEP.MuzzleAttachment			= "muzzle_r" 		-- Should be "1" for CSS models or "muzzle" for hl2 models
//SWEP.ShellAttachment			= "shell" 		-- Should be "2" for CSS models or "shell" for hl2 models
--SWEP.FlashlightAttachment 		= 4 -- Attachment for dynamic flashlight, normally flashlight.

SWEP.TracerCount 		= 1 	--0 disables, otherwise, 1 in X chance

--[[WEAPON HANDLING]]--
SWEP.Primary.Sound = Sound("KILLING_FLOOR2.SW500.Fire") -- This is the sound of the weapon, when you shoot.
SWEP.Primary.PenetrationMultiplier = 1 --Change the amount of something this gun can penetrate through
SWEP.Primary.Damage = (engine.ActiveGamemode() == "sandbox" and 96) or 430 -- Damage, in standard damage points.
SWEP.Primary.DamageTypeHandled = true --true will handle damagetype in base
SWEP.Primary.DamageType = nil --See DMG enum.  This might be DMG_SHOCK, DMG_BURN, DMG_BULLET, etc.  Leave nil to autodetect.  DMG_AIRBOAT opens doors.
SWEP.Primary.Force = nil --Force value, leave nil to autocalc
SWEP.Primary.Knockback = 0 --Autodetected if nil; this is the velocity kickback
SWEP.Primary.HullSize = 4 --Big bullets, increase this value.  They increase the hull size of the hitscan bullet.
SWEP.Primary.NumShots = 1 --The number of shots the weapon fires.  SWEP.Shotgun is NOT required for this to be >1.
SWEP.Primary.Automatic = false -- Automatic/Semi Auto
SWEP.Primary.RPM_Displayed = 315 -- This is in Rounds Per Minute / RPM
SWEP.Primary.RPM = 315 -- This is in Rounds Per Minute / RPM
//SWEP.Primary.RPM_Burst = 5000
SWEP.Primary.DryFireDelay = nil --How long you have to wait after firing your last shot before a dryfire animation can play.  Leave nil for full empty attack length.  Can also use SWEP.StatusLength[ ACT_VM_BLABLA ]
SWEP.Primary.BurstDelay = nil -- Delay between bursts, leave nil to autocalculate
SWEP.FiresUnderwater = false
SWEP.Akimbo = true
SWEP.AnimCycle = 0 -- Start on the right

--Miscelaneous Sounds
SWEP.IronInSound = nil --Sound to play when ironsighting in?  nil for default
SWEP.IronOutSound = nil --Sound to play when ironsighting out?  nil for default
--Silencing
SWEP.CanBeSilenced = false --Can we silence?  Requires animations.
SWEP.Silenced = false --Silenced by default?
-- Selective Fire Stuff
SWEP.SelectiveFire = false --Allow selecting your firemode?
SWEP.DisableBurstFire = true --Only auto/single?
SWEP.OnlyBurstFire = false --No auto, only burst/single?
--Ammo Related
SWEP.Primary.ClipSize = 10 -- This is the size of a clip
SWEP.Primary.DefaultClip = SWEP.Primary.ClipSize * 10 -- This is the number of bullets the gun gives you, counting a clip as defined directly above.
SWEP.Primary.Ammo = "357" -- What kind of ammo.  Options, besides custom, include pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, and AirboatGun.
SWEP.Primary.AmmoConsumption = 1 --Ammo consumed per shot
--Pistol, buckshot, and slam like to ricochet. Use AirboatGun for a light metal peircing shotgun pellets
SWEP.DisableChambering = true --Disable round-in-the-chamber
--Recoil Related
SWEP.Primary.KickUp = 4 -- This is the maximum upwards recoil (rise)
SWEP.Primary.KickDown = 2 -- This is the maximum downwards recoil (skeet)
SWEP.Primary.KickHorizontal = 2.5 -- This is the maximum sideways recoil (no real term)
SWEP.Primary.StaticRecoilFactor = .7 --Amount of recoil to directly apply to EyeAngles.  Enter what fraction or percentage (in decimal form) you want.  This is also affected by a convar that defaults to 0.5.
--Firing Cone Related
SWEP.Primary.Spread = .0170 --This is hip-fire acuracy.  Less is more (1 is horribly awful, .0001 is close to perfect)
SWEP.Primary.IronAccuracy = .009 -- Ironsight accuracy, should be the same for shotguns
--Unless you can do this manually, autodetect it.  If you decide to manually do these, uncomment this block and remove this line.
SWEP.Primary.SpreadMultiplierMax = 12.25 --How far the spread can expand when you shoot. Example val: 2.5
SWEP.Primary.SpreadIncrement = 0.65 --What percentage of the modifier is added on, per shot.  Example val: 1/3.5
SWEP.Primary.SpreadRecovery = 4.9 --How much the spread recovers, per second. Example val: 3
--Range Related
SWEP.Primary.Range = -1 -- The distance the bullet can travel in source units.  Set to -1 to autodetect based on damage/rpm.
SWEP.Primary.RangeFalloff = 0.7 -- The percentage of the range the bullet damage starts to fall off at.  Set to 0.8, for example, to start falling off after 80% of the range.
--Penetration Related
SWEP.MaxPenetrationCounter = 1 --The maximum number of ricochets.  To prevent stack overflows.
--Misc
SWEP.IronRecoilMultiplier = 0.6 --Multiply recoil by this factor when we're in ironsights.  This is proportional, not inversely.
SWEP.CrouchAccuracyMultiplier = 0.8 --Less is more.  Accuracy * 0.5 = Twice as accurate, Accuracy * 0.1 = Ten times as accurate
--Movespeed
SWEP.MoveSpeed = 1 --Multiply the player's movespeed by this.
SWEP.IronSightsMoveSpeed = SWEP.MoveSpeed * 0.8 --Multiply the player's movespeed by this when sighting.
--[[VIEWMODEL]]--
SWEP.ViewModel			= "models/viewmodels/c_kf2_sw500_dual.mdl" --Viewmodel path
SWEP.ViewModelFOV			= 65		-- This controls how big the viewmodel looks.  Less is more.
SWEP.ViewModelFlip			= false		-- Set this to true for CSS models, or false for everything else (with a righthanded viewmodel.)
SWEP.UseHands = true --Use gmod c_arms system.
SWEP.VMPos = Vector(-4, 0, 0) --The viewmodel positional offset, constantly.  Subtract this from any other modifications to viewmodel position.
SWEP.VMAng = Vector(0, 0, 0) --The viewmodel angular offset, constantly.   Subtract this from any other modifications to viewmodel angle.
SWEP.VMPos_Additive = false --Set to false for an easier time using VMPos. If true, VMPos will act as a constant delta ON TOP OF ironsights, run, whateverelse
SWEP.CrouchPos = Vector (-4, -2, 0) -- Defaults to nothing, use Vector(0, 0, 0) as starting point
SWEP.CrouchAng = Vector (0, 0, 0) -- Defaults to nothing, use Vector(0, 0, 0) as starting point
SWEP.CameraAttachmentScale = 0
SWEP.CameraAttachment = nil
SWEP.CenteredPos = nil --The viewmodel positional offset, used for centering.  Leave nil to autodetect using ironsights.
SWEP.CenteredAng = nil --The viewmodel angular offset, used for centering.  Leave nil to autodetect using ironsights.
SWEP.Bodygroups_V = {
}

--[[WORLDMODEL]]--
SWEP.WorldModel			= "models/worldmodels/w_kf2_sw500_dual_wm.mdl" --Wmodel path
SWEP.Bodygroups_W = {

}
SWEP.HoldType = "duel" -- This is how others view you carrying the weapon. Options include:
-- normal melee melee2 fist knife smg ar2 pistol rpg physgun grenade shotgun crossbow slam passive
-- You're mostly going to use ar2, smg, shotgun or pistol. rpg and crossbow make for good sniper rifles
SWEP.Offset = {
	Pos = {
		Up = -8.25,
		Right = 2,
		Forward = -19
	},
	Ang = {
		Up = 0,
		Right = 95,
		Forward = 170
	},
	Scale = 1.28
} --Procedural world model animation, defaulted for CS:S purposes.
SWEP.ThirdPersonReloadDisable = false --Disable third person reload?  True disables.
--[[SPRINTING]]--
SWEP.RunSightsPos = Vector(3, -6, -1)
SWEP.RunSightsAng = Vector(-16, 42, -20)
SWEP.SafetyPos = Vector(-4, -10, -4)
SWEP.SafetyAng = Vector(40, 0, 0)

--[[IRONSIGHTS]]--
SWEP.data = {}
SWEP.data.ironsights = 1 --Enable Ironsights
SWEP.Secondary.IronFOV = 70 -- How much you 'zoom' in. Less is more!  Don't have this be <= 0.  A good value for ironsights is like 70.
SWEP.IronSightsPos = Vector(-4, 0, 1)
SWEP.IronSightsAng = Vector(-0, -0.0, 0)
SWEP.IronSightsPos_RDS = Vector(-2.931, -2, 0.5)
SWEP.IronSightsAng_RDS = Vector(-0.2, 0, 0)

--[[INSPECTION]]--
SWEP.InspectPos = Vector(-4, -6, -4)
SWEP.InspectAng = Vector(30, 0, 0)

--[[VIEWMODEL ANIMATION HANDLING]]--
SWEP.AllowViewAttachment = true --Allow the view to sway based on weapon attachment while reloading or drawing, IF THE CLIENT HAS IT ENABLED IN THEIR CONVARS.

--Shell eject override
SWEP.LuaShellEject = true --Enable shell ejection through lua?
SWEP.LuaShellEjectDelay = 0.002 --The delay to actually eject things
SWEP.LuaShellEffect = "LuaShellEject"
--[[EVENT TABLE]]--
SWEP.EventTable = {
	[ACT_VM_RELOAD] = {
		{time = 1 / 59, type = "sound", value = Sound("KILLING_FLOOR2.SW500.OpenCylinder")},
		{time = 23 / 59, type = "sound", value = Sound("KILLING_FLOOR2.SW500.BulletsOut")},
		{time = 27 / 59, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Empty")},
		{time = 63 / 59, type = "sound", value = Sound("KILLING_FLOOR2.SW500.BulletsIn")},
		{time = 85 / 59, type = "sound", value = Sound("KILLING_FLOOR2.SW500.CloseCylinder")},
		{time = 106 / 59, type = "sound", value = Sound("KILLING_FLOOR2.SW500.OpenCylinder")},
		{time = 132 / 59, type = "sound", value = Sound("KILLING_FLOOR2.SW500.BulletsOut")},
		{time = 136 / 59, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Empty2")},
		{time = 154 / 59, type = "sound", value = Sound("KILLING_FLOOR2.SW500.BulletsIn")},
		{time = 200 / 59, type = "sound", value = Sound("KILLING_FLOOR2.SW500.CloseCylinder")},
	},
	[ACT_VM_PRIMARYATTACK] = {
		{time = 9 / 96, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Hammer")},
	},
	[ACT_VM_SECONDARYATTACK] = {
		{time = 9 / 96, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Hammer")},
	},
	[ACT_VM_PRIMARYATTACK_1] = {
		{time = 9 / 96, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Hammer")},
	},
	[ACT_VM_ISHOOT_M203] = {
		{time = 9 / 96, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Hammer")},
	},
	["reload_fast"] = {
		{time = 5 / 48, type = "sound", value = Sound("KILLING_FLOOR2.SW500.InspectMovement")},
		{time = 14 / 48, type = "sound", value = Sound("KILLING_FLOOR2.SW500.InspectMovement")},
		{time = 23 / 48, type = "sound", value = Sound("KILLING_FLOOR2.SW500.InspectMovement")},
		{time = 5 / 48, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
		{time = 14 / 48, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
		{time = 23 / 48, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
		{time = 29 / 48, type = "sound", value = Sound("KILLING_FLOOR2.SW500.OpenCylinder")},
		{time = 32 / 48, type = "sound", value = Sound("KILLING_FLOOR2.SW500.OpenCylinder")},
		{time = 31 / 48, type = "sound", value = Sound("KILLING_FLOOR2.SW500.BulletsOut")},
		{time = 34 / 48, type = "sound", value = Sound("KILLING_FLOOR2.SW500.BulletsOut")},
		{time = 35 / 48, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Empty")},
		{time = 37 / 48, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Empty2")},
		{time = 62 / 48, type = "sound", value = Sound("KILLING_FLOOR2.SW500.BulletsIn")},
		{time = 64 / 48, type = "sound", value = Sound("KILLING_FLOOR2.SW500.BulletsIn")},
		{time = 95 / 48, type = "sound", value = Sound("KILLING_FLOOR2.SW500.CloseCylinder")},
		{time = 97 / 48, type = "sound", value = Sound("KILLING_FLOOR2.SW500.CloseCylinder")},
	},
	["draw_fast"] = {
		{time = 3 / 85, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
	},
	["holster_fast"] = {
		{time = 3 / 85, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
	},
	["inspect1"] = {
		{time = 2 / 30, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
		{time = 40 / 30, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
	},
	["inspect2"] = {
		{time = 4 / 30, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
		{time = 28 / 30, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
	},
	["inspect3"] = {
		{time = 1 / 30, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
		{time = 30 / 30, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
		{time = 45 / 30, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
	},
	["idle_inspect1"] = {
		{time = 2 / 30, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
		{time = 40 / 30, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
	},
	["idle_inspect2"] = {
		{time = 4 / 30, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
		{time = 28 / 30, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
	},
	["idle_inspect3"] = {
		{time = 1 / 30, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
		{time = 30 / 30, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
		{time = 45 / 30, type = "sound", value = Sound("KILLING_FLOOR2.SW500.Movement")},
	},
}

SWEP.ForceDryFireOff = true --Disables dryfire.  Set to false to enable them.
SWEP.DisableIdleAnimations = false --Disables idle animations.  Set to false to enable them.
SWEP.ForceEmptyFireOff = false --Disables empty fire animations.  Set to false to enable them.

SWEP.StatusLengthOverride = {
//	[ACT_VM_DRAW] = 10 / 46.5455,
//	[ACT_VM_RELOAD_EMPTY] = 91 / 72,
//	["reload_fast"] = 71 / 72,
//	["reload_empty_fast"] = 63 / 66,
//	[ACT_VM_RELOAD] = 101 / 75,
}

SWEP.SequenceLengthOverride = {
	[ACT_VM_DRAW] = 10 / 32,
	[ACT_VM_RELOAD] = 220 / 59,
	["reload_fast"] = 115 / 48
}

SWEP.Scoped				= false  --Draw a scope overlay?

SWEP.ScopeOverlayThreshold = 0.875 --Percentage you have to be sighted in to see the scope.
SWEP.ScopeScale = 0.5 --Scale of the scope overlay
SWEP.ReticleScale = 0.7 --Scale of the reticle overlay

--GDCW Overlay Options.  Only choose one.

SWEP.Secondary.UseACOG			= false	 --Overlay option
SWEP.Secondary.UseMilDot			= false			 --Overlay option
SWEP.Secondary.UseSVD			= false		 --Overlay option
SWEP.Secondary.UseParabolic		= false		 --Overlay option
SWEP.Secondary.UseElcan			= false	 --Overlay option
SWEP.Secondary.UseGreenDuplex		= true		 --Overlay option


SWEP.Secondary.BashLength = 45
SWEP.Secondary.BashDamage = 48
SWEP.Secondary.BashDelay = 0.2

--[[VIEWMODEL BLOWBACK]]--
SWEP.BlowbackEnabled = false --Enable Blowback?
SWEP.BlowbackVector = Vector(0,-1,0) --Vector to move bone <or root> relative to bone <or view> orientation.
SWEP.BlowbackCurrentRoot = 0 --Amount of blowback currently, for root
SWEP.BlowbackCurrent = 0 --Amount of blowback currently, for bones
--SWEP.BlowbackBoneMods = { "tag_origin", "ValveBipod.Bip01_Spine4" } --Viewmodel bone mods via SWEP Creation Kit
SWEP.Blowback_Only_Iron = true --Only do blowback on ironsights
SWEP.Blowback_PistolMode = true --Do we recover from blowback when empty?
SWEP.Blowback_Shell_Enabled = false --Shoot shells through blowback animations
SWEP.Blowback_Shell_Effect = "ShellEject"--Which shell effect to use

--[[ATTACHMENTS]]--
SWEP.Attachments = {
	[1] = { atts = { "skill_speedloader" }, order = 1 },
}

--[[EXTRA ANIMATIONS]]--
--[[SWEP.Walk_Mode = TFA.Enum.LOCOMOTION_ANI

SWEP.WalkAnimation = {
    ["loop"] = {
        ["type"] = TFA.Enum.ANIMATION_SEQ,
        ["value"] = "walk",
		["value_empty"] = "walk_empty",
        ["is_idle"] = true
    }
}
--]]
SWEP.Idle_Mode                  = TFA.Enum.IDLE_BOTH
SWEP.Idle_Blend                 = 0.25 -- Start an idle this far early into the end of a transition
SWEP.Idle_Smooth                = 0.05 -- Start an idle this far early into the end of another animation

SWEP.Sprint_Mode                = TFA.Enum.LOCOMOTION_ANI

SWEP.SprintAnimation = {
	["in"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, -- Sequence or act
		["value"] = "sprint_in", -- Number for act, String/Number for sequence
		["value_empty"] = "sprint_in_empty",
		["transition"] = true
	}, -- Inward transition
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, -- Sequence or act
		["value"] = "sprint_loop", -- Number for act, String/Number for sequence
		["value_empty"] = "sprint_loop_empty",
		["is_idle"] = true
	}, -- looping animation
	["out"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, -- Sequence or act
		["value"] = "sprint_out", -- Number for act, String/Number for sequence
		["value_empty"] = "sprint_out_empty",
		["transition"] = true
	} -- Outward transition
}

SWEP.Sights_Mode                = TFA.Enum.LOCOMOTION_HYBRID

SWEP.IronAnimation = {
	["in"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, -- Sequence or act
		["value"] = "idle_to_iron", -- Number for act, String/Number for sequence
//		["value_empty"] = "Idle_To_Iron_Dry",
		["transition"] = true
	}, -- Inward transition
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, -- Sequence or act
		["value"] = "idle_iron", -- Number for act, String/Number for sequence
//		["value_empty"] = "Idle_Iron_Dry"
	}, -- Looping Animation
	["out"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, -- Sequence or act
		["value"] = "iron_to_idle", -- Number for act, String/Number for sequence
//		["value_empty"] = "Iron_To_Idle_Dry",
		["transition"] = true
	}, -- Outward transition
//	["shoot"] = {
//		["type"] = TFA.Enum.ANIMATION_SEQ, -- Sequence or act
//		["value"] = "Fire_Iron", -- Number for act, String/Number for sequence
//		["value_last"] = "Fire_Iron_Last",
//		["value_empty"] = "Fire_Iron_Dry"
//	} -- What do you think
}

DEFINE_BASECLASS(SWEP.Base)
