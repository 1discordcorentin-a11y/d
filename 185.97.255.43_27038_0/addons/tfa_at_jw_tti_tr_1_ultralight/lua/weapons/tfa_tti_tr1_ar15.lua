-- oink.industries
-- lua source: addons/tfa_at_jw_tti_tr_1_ultralight/lua/weapons/tfa_tti_tr1_ar15.lua
SWEP.Base				= "tfa_bash_base"
SWEP.Category			= "TFA JW Restyle"
SWEP.Manufacturer 		= "Coharie Arms"
SWEP.Country 			= "America"
SWEP.Description 		= "John Wick used with a shortened barrel, EOTech 553 holographic sight, vertical grip and Magpul PMAG as his primary weapon during the attack on Viggo's church and the following shootout in the parking lot."
SWEP.Author				= "Fulandre"
SWEP.Type 				= "Assault Rifle"
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions			= ""
SWEP.Spawnable			= true
SWEP.AdminSpawnable		= true
SWEP.DrawCrosshair		= true		-- set false if you want no crosshair
SWEP.DrawCrosshairIS	= false -- Draw the crosshair in ironsights?
SWEP.PrintName			= "TTI TR-1 Ultralight"		-- Weapon name (Shown on HUD)
SWEP.Slot				= 2				-- Slot in the weapon selection menu
SWEP.SlotPos				= 15			-- Position in the slot
SWEP.AutoSwitchTo			= true		-- Auto switch to if we pick it up
SWEP.AutoSwitchFrom			= true		-- Auto switch from if you pick up a better weapon
SWEP.Weight				= 35			-- rank relative ot other weapons. bigger is better
SWEP.DrawAmmo				= true		-- Should draw the default HL2 ammo counter
SWEP.DrawWeaponInfoBox			= true		-- Should draw the weapon info box
SWEP.BounceWeaponIcon   		= 	false	-- Should the weapon icon bounce?
SWEP.Ergonomics 		= 63

--[[WEAPON HANDLING]]--
--SWEP.Primary.Sound			= Sound("WM2_415.FP")		-- Script that calls the primary fire sound
SWEP.Primary.Sound			= Sound("WM2_TTI_TR1.FP")		-- Script that calls the primary fire sound
SWEP.Primary.SilencedSound = Sound("WM2_TTI_TR1.SP") -- This is the sound of the weapon, when silenced.
--SWEP.Primary.LoopSound = Sound("WM2_415.loop1")
SWEP.Primary.LoopSound = Sound("WM2_TTI_TR1.loop1")
SWEP.Primary.LoopSoundSilenced = Sound("WM2_TTI_TR1.loop3")
--SWEP.Primary.LoopSoundTail = Sound("WM2_415.loop2")
SWEP.Primary.LoopSoundTail = Sound("WM2_TTI_TR1.loop2")
SWEP.Primary.LoopSoundTailSilenced = Sound("WM2_TTI_TR1.loop4")
SWEP.Primary.LoopSoundAutoOnly = false

SWEP.Primary.PenetrationMultiplier = 1 --Change the amount of something this gun can penetrate through
SWEP.Primary.Damage		= 36	-- Base damage per bullet
SWEP.Primary.DamageTypeHandled = true -- true will handle damagetype in base
SWEP.Primary.DamageType = nil --See DMG enum.  This might be DMG_SHOCK, DMG_BURN, DMG_BULLET, etc.  Leave nil to autodetect.  DMG_AIRBOAT opens doors.
SWEP.Primary.Force = nil --Force value, leave nil to autocalc
SWEP.Primary.NumShots	= 1		-- How many bullets to shoot per trigger pull
SWEP.Primary.Velocity = 867
SWEP.Primary.RPM			= 800			-- This is in Rounds Per Minute
SWEP.Primary.RPM_2nd = 1000 -- RPM for burst fire, overrides semi.  This is in Rounds Per Minute / RPM
SWEP.Primary.Automatic			= true		-- Automatic = true; Semi Auto = false
SWEP.Primary.RPM_Semi = nil -- RPM for semi-automatic or burst fire.  This is in Rounds Per Minute / RPM
SWEP.Primary.RPM_Burst = nil -- RPM for burst fire, overrides semi.  This is in Rounds Per Minute / RPM
SWEP.Primary.Automatic	= true		-- Automatic = true; Semi Auto = false
SWEP.Primary.DryFireDelay = 1
SWEP.Primary.BurstDelay = nil -- Delay between bursts, leave nil to autocalculate
SWEP.FiresUnderwater = false
SWEP.IronSightTime = 0.4 --(((SWEP.Ergonomics * (-0.99 * (SWEP.Weight / 10))) + 40) * 0.01) + 0.25
--Miscelaneous Sounds
SWEP.IronInSound = Sound("AzusaM4.IronIn")
SWEP.IronOutSound = Sound("AzusaM4.IronOut")
--Silencing
SWEP.CanBeSilenced		= false
SWEP.Silenced = false --Silenced by default?
--Selective Fire Stuff
SWEP.SelectiveFire = true -- Allow selecting your firemode?
SWEP.DisableBurstFire = true -- Only auto/single?
SWEP.OnlyBurstFire = false -- No auto, only burst/single?
SWEP.BurstFireCount = nil -- Burst fire count override (autocalculated by the clip size if nil)
SWEP.DefaultFireMode = "auto" -- Default to auto or whatev
SWEP.FireModeName = nil -- Change to a text value to override it
SWEP.FireModes = {
	"Automatic",
	"3Burst",
	"Single",
}
--Ammo Related
SWEP.Primary.ClipSize			= 35		-- Size of a clip
SWEP.Primary.DefaultClip		= 175 -- This is the number of bullets the gun gives you, counting a clip as defined directly above.
SWEP.Primary.Ammo			= "ar2"			-- pistol, 357, smg1, ar2, buckshot, slam, SniperPenetratedRound, AirboatGun
SWEP.Primary.AmmoConsumption = 1 --Ammo consumed per shot
--Pistol, buckshot, and slam like to ricochet. Use AirboatGun for a light metal peircing shotgun pellets
SWEP.DisableChambering = false --Disable round-in-the-chamber
--Recoil Related
SWEP.Primary.KickUp = 0.4 -- This is the maximum upwards recoil (rise)
SWEP.Primary.KickDown = 0.3 -- This is the maximum downwards recoil (skeet)
SWEP.Primary.KickHorizontal = 0.2 -- This is the maximum sideways recoil (no real term)
SWEP.Primary.StaticRecoilFactor = 0.5 --Amount of recoil to directly apply to EyeAngles.  Enter what fraction or percentage (in decimal form) you want.  This is also affected by a convar that defaults to 0.5.
SWEP.viewkickxmult = 1.05 --Kicks the gun down. Use a negative number to make the gun rise.
SWEP.viewkickymult = 2.5 --Kicks the gun to the side. Pretty much no reason to go negative.
SWEP.viewkickzmult = 1 --Rotates the gun around the target point. Subtle at reasonable numbers, but if you set this to 100, you'll know what it does pretty quick.
SWEP.viewkickxmulthip = 0.5 --Kicks the gun down. Use a negative number to make the gun rise.
SWEP.viewkickymulthip = 2 --Kicks the gun to the side. Pretty much no reason to go negative.
SWEP.viewkickzmulthip = 0.75 --Rotates the gun around the target point. Subtle at reasonable numbers, but if you set this to 100, you'll know what it does pretty quick.
--Firing Cone Related
SWEP.Primary.Spread = .022 --This is hip-fire acuracy.  Less is more (1 is horribly awful, .0001 is close to perfect)
SWEP.Primary.IronAccuracy = .0025 -- Ironsight accuracy, should be the same for shotguns
--Unless you can do this manually, autodetect it.  If you decide to manually do these, uncomment this block and remove this line.
SWEP.Primary.SpreadMultiplierMax = 4--How far the spread can expand when you shoot. Example val: 2.5
SWEP.Primary.SpreadIncrement = 0.5 --What percentage of the modifier is added on, per shot.  Example val: 1/3.5
SWEP.Primary.SpreadRecovery = 4--How much the spread recovers, per second. Example val: 3
--Range Related
SWEP.Primary.Range = 0.5 * (3280.84 * 16) -- The distance the bullet can travel in source units.  Set to -1 to autodetect based on damage/rpm.
SWEP.Primary.RangeFalloff = 0.85 -- The percentage of the range the bullet damage starts to fall off at.  Set to 0.8, for example, to start falling off after 80% of the range.
--Penetration Related
SWEP.MaxPenetrationCounter = 4 --The maximum number of ricochets.  To prevent stack overflows.
--Misc
SWEP.IronRecoilMultiplier = 0.4 --Multiply recoil by this factor when we're in ironsights.  This is proportional, not inversely.
SWEP.CrouchAccuracyMultiplier = 0.55 --Less is more.  Accuracy * 0.5 = Twice as accurate, Accuracy * 0.1 = Ten times as accurate
--Movespeed
SWEP.MoveSpeed = 0.825 --Multiply the player's movespeed by this.
SWEP.IronSightsMoveSpeed = SWEP.MoveSpeed  * 0.8 --Multiply the player's movespeed by this when sighting.

--[[BASH BASE PARAMETERS]]--
SWEP.Secondary.CanBash = true -- Set to false to disable bashing
SWEP.Secondary.BashDamage = 60 -- Melee bash damage
SWEP.Secondary.BashSound = Sound("WM2_415_TFA.UGRI.BASH") -- Soundscript name for bash swing sound
SWEP.Secondary.BashHitSound = Sound("WM2_415_TFA.UGRI.BASH.HIT.WORLD") -- Soundscript name for non-flesh hit sound
SWEP.Secondary.BashHitSound_Flesh = Sound("WM2_415_TFA.UGRI.BASH.HIT") -- Soundscript name for flesh hit sound
SWEP.Secondary.BashLength = 54 -- Length of bash melee trace in units
SWEP.Secondary.BashDelay = 0.2 -- Delay (in seconds) from bash start to bash attack trace
SWEP.Secondary.BashDamageType = DMG_SLASH -- Damage type (DMG_ enum value)
SWEP.Secondary.BashEnd = nil -- Bash end time (in seconds), defaults to animation end if undefined
SWEP.Secondary.BashInterrupt = true -- Bash attack interrupts everything (reload, draw, whatever)
	
--[[VIEWMODEL]]--
--SWEP.ViewModel				= "models/weapons/C_M4.mdl"	-- Weapon view model
SWEP.ViewModel				= "models/weapons/c_tti_m4_a1.mdl"	-- Weapon view model
SWEP.ViewModelFOV			= 60
SWEP.ViewModelFlip			= false
SWEP.UseHands	= true
SWEP.VMPos = Vector(2,0,1) --The viewmodel positional offset, constantly.  Subtract this from any other modifications to viewmodel position.
SWEP.VMAng = Vector(0.1,0,0) --The viewmodel angular offset, constantly.   Subtract this from any other modifications to viewmodel angle.
SWEP.VMPos_Additive = false --Set to false for an easier time using VMPos. If true, VMPos will act as a constant delta ON TOP OF ironsights, run, whateverelse
SWEP.CenteredPos = nil --The viewmodel positional offset, used for centering.  Leave nil to autodetect using ironsights.
SWEP.CenteredAng = nil --The viewmodel angular offset, used for centering.  Leave nil to autodetect using ironsights.
SWEP.Bodygroups_V = nil

--[[WORLDMODEL]]--
SWEP.WorldModel				= "models/weapons/w_tti_m4_a.mdl"	-- Weapon world model
SWEP.HoldType 				= "ar2"		-- how others view you carrying the weapon
SWEP.ShowWorldModel = true

--[[SCOPES]]--
SWEP.IronSightsSensitivity = 1 --Useful for a RT scope.  Change this to 0.25 for 25% sensitivity.  This is if normal FOV compenstaion isn't your thing for whatever reason, so don't change it for normal scopes.
SWEP.BoltAction = false --Unscope/sight after you shoot?
SWEP.Scoped = false --Draw a scope overlay?
SWEP.ScopeOverlayThreshold = 0.875 --Percentage you have to be sighted in to see the scope.
SWEP.BoltTimerOffset = 0.25 --How long you stay sighted in after shooting, with a bolt action.
SWEP.ScopeScale = 0.5 --Scale of the scope overlay
SWEP.ReticleScale = 0.7 --Scale of the reticle overlay

--[[SPRINTING]]--
SWEP.RunSightsPos = Vector(2.4, -1.6, -0.8)
SWEP.RunSightsAng = Vector(-24, 32, -32)
SWEP.SprintBobMult = 0

--[[CROUCHING]]--
SWEP.CrouchPos    = Vector(1, -3.2, 1)
SWEP.CrouchAng    = Vector(0, 0, -12.5)

--[[INSPECTION]]--
SWEP.InspectPos = Vector(10, -5, -0.5)
SWEP.InspectAng = Vector(28, 40, 20)

--[SAFETY]--
--SWEP.SafetyPos = Vector(-0.401, -11.457, -4.01)
--SWEP.SafetyAng = Vector(15.149, 6.639, -12.664)
SWEP.SafetyPos = Vector(6.8, -5.457, 2.41)
SWEP.SafetyAng = Vector(-15, 40, -6)

--[[VIEWMODEL ANIMATION HANDLING]]--
SWEP.AllowViewAttachment = true --Allow the view to sway based on weapon attachment while reloading or drawing, IF THE CLIENT HAS IT ENABLED IN THEIR CONVARS.
SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_ANI -- ANI = mdl, HYBRID = ani + lua, Lua = lua only
SWEP.Sights_Mode = TFA.Enum.LOCOMOTION_HYBRID -- ANI = mdl, HYBRID = lua but continue idle, Lua = stop mdl animation
SWEP.Idle_Mode = TFA.Enum.IDLE_BOTH --TFA.Enum.IDLE_DISABLED = no idle, TFA.Enum.IDLE_LUA = lua idle, TFA.Enum.IDLE_ANI = mdl idle, TFA.Enum.IDLE_BOTH = TFA.Enum.IDLE_ANI + TFA.Enum.IDLE_LUA
SWEP.Idle_Blend = 0.25 --Start an idle this far early into the end of a transition
SWEP.Idle_Smooth = 0.05 --Start an idle this far early into the end of another animation	

SWEP.IronSightsReloadEnabled = true
SWEP.IronSightsReloadLock = false
SWEP.ThirdPersonReloadDisable = false

--[[VIEWMODEL BLOWBACK]]--
SWEP.BlowbackEnabled = false --Enable Blowback?
SWEP.BlowbackVector = Vector(0, -5, 0) --Vector to move bone <or root> relative to bone <or view> orientation.
SWEP.BlowbackCurrentRoot = 0 --Amount of blowback currently, for root
SWEP.BlowbackCurrent = 0 --Amount of blowback currently, for bones
SWEP.BlowbackBoneMods = nil --Viewmodel bone mods via SWEP Creation Kit
SWEP.Blowback_Only_Iron = false --Only do blowback on ironsights
SWEP.Blowback_PistolMode = true --Do we recover from blowback when empty?
SWEP.Blowback_Shell_Enabled = true --Shoot shells through blowback animations
SWEP.Blowback_Shell_Effect = "RifleShellEject"--Which shell effect to use

--[[EFFECTS]]--
--Attachments
SWEP.MuzzleAttachment			= "muzzle" 		-- Should be "1" for CSS models or "muzzle" for hl2 models
SWEP.ShellAttachment			= "shell" 		-- Should be "2" for CSS models or "shell" for hl2 models
SWEP.MuzzleFlashEnabled = true --Enable muzzle flash
SWEP.MuzzleAttachmentRaw = nil --This will override whatever string you gave.  This is the raw attachment number.  This is overridden or created when a gun makes a muzzle event.
SWEP.AutoDetectMuzzleAttachment = false --For multi-barrel weapons, detect the proper attachment?
SWEP.MuzzleFlashEffect = nil --Change to a string of your muzzle flash effect.  Copy/paste one of the existing from the base.
SWEP.SmokeParticle = nil --Smoke particle (ID within the PCF), defaults to something else based on holdtype; "" to disable
SWEP.EjectionSmokeEnabled = false --Disable automatic ejection smoke
--Shell eject override
SWEP.LuaShellEject = true --Enable shell ejection through lua?
SWEP.LuaShellEjectDelay = 0.03 --The delay to actually eject things
SWEP.LuaShellEffect = "RifleShellEject" --The effect used for shell ejection; Defaults to that used for blowback
--SWEP.LuaShellModel = "models/weapons/tfa_eft/shells/556x45/556x45.mdl"
SWEP.ShellScale = 0.9 -- 2.5
--Tracer Stuff
SWEP.TracerName 		= nil 	--Change to a string of your tracer name.  Can be custom. There is a nice example at https://github.com/garrynewman/garrysmod/blob/master/garrysmod/gamemodes/base/entities/effects/tooltracer.lua
SWEP.TracerCount 		= 3	--0 disables, otherwise, 1 in X chance
--Impact Effects
SWEP.ImpactEffect = nil--Impact Effect
SWEP.ImpactDecal = nil--Impact Decal

DEFINE_BASECLASS( SWEP.Base )

SWEP.Offset = {
        Pos = {
        Up = -5.8,
        Right = 2,
        Forward = -8.8,
        },
        Ang = {
        Up = -0.5,
        Right = -9,
        Forward = 180,
        },
		Scale = 0.9
}

--MDL Animations Below
SWEP.IronAnimation = {
	["shoot"] = {
		["type"] = TFA.Enum.ANIMATION_ACT, --Sequence or act
		["value"] = ACT_VM_PRIMARYATTACK_1, --Number for act, String/Number for sequence
		["value_last"] = ACT_VM_PRIMARYATTACK_2,
		["value_empty"] = "fireirondry"
	} --What do you think
}

SWEP.SprintAnimation = {
	["loop"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, --Sequence or act
		["value"] = "base_sprint", --Number for act, String/Number for sequence
		["value_empty"] = "empty_sprint",
		["is_idle"] = true
	}
}

--[[ANIMATION]]--
SWEP.StatusLengthOverride = {
	[ACT_VM_RELOAD] = 46 / 30,
	[ACT_VM_RELOAD_EMPTY] = 55 / 30,
	["foregrip_reload"] = 46 / 30,
	["foregrip_reloadempty"] = 55 / 30,
	["reload_fast"] = 46 / 30,
	["reload_empty_fast"] = 55 / 30,
}

SWEP.SequenceLengthOverride = {

} --Changes both the status delay and the nextprimaryfire of a given animation

--[[EVENT TABLE]]--
SWEP.EventTable = {
	[ACT_VM_DRAW] = {
		{time = 0, type = "sound", value = Sound("WM2_415_TFA_DEVL.Draw")},
		{time = 5 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
	},
	[ACT_VM_DRAW_EMPTY] = {
		{time = 0, type = "sound", value = Sound("WM2_415_TFA_DEVL.Draw")},
		{time = 5 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
	},
	--[[[ACT_VM_DRAW_DEPLOYED] = {
		{time = 0, type = "sound", value = Sound("TFA_DEVL.Draw")},
		{time = 0, type = "sound", value = Sound("TFA_DEVL.GearMovement")},
	},]]
	[ACT_VM_HOLSTER] = {
		{time = 0, type = "sound", value = Sound("WM2_415_TFA_EFT.Holster")},
		{time = 5 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")}
	},
	[ACT_VM_HOLSTER_EMPTY] = {
		{time = 0, type = "sound", value = Sound("WM2_415_TFA_EFT.Holster")},
		{time = 5 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")}
	},
	--["base_sprint"] = {
		--{time = 0, type = "sound", value = Sound("TFA_DEVL.GearMovement")},
		--{time = 14 / 45, type = "sound", value = Sound("TFA_DEVL.GearMovement")}
	--},
	[ACT_VM_DRYFIRE] = {
		{time = 0, type = "sound", value = Sound("AzusaM4.Empty")}
	},
	[ACT_VM_RELOAD] = {
		{time = 0, type = "sound", value = Sound("AzusaM4.IronOut")},
		{time = 0, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		{time = 7 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
		{time = 9 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.MagPullout")},
		{time = 21 / 30, type = "sound", value = Sound("WM2_415_TFA.UGRI.Mag")},
		{time = 45 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		--{time = 46 / 30, type = "sound", value = Sound("TFA.UGRI.Mag.Lock")},
		{time = 47 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
		{time = 50 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.MagPullin")},
		{time = 90 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.HandGrip")},
	},
	[ACT_VM_RELOAD_EMPTY] = {
		{time = 0, type = "sound", value = Sound("AzusaM4.IronOut")},
		{time = 2 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		{time = 13 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
		{time = 15 / 30, type = "sound", value = Sound("WM2_415_TFA.UGRI.Mag")},
		{time = 26 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		{time = 32 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.MagDrop")},
		{time = 36 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.MagPullout")},
		{time = 50 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		--{time = 58 / 30, type = "sound", value = Sound("TFA.UGRI.Mag.Lock")},
		{time = 65 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
		{time = 90 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.HandGrip")}
	},
	["base_melee_bash"] = {
		{time = 0, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		{time = 5 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
		{time = 15 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.HandGrip")}
	},
	["base_melee_bash_empty"] = {
		{time = 0, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		{time = 5 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
		{time = 15 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.HandGrip")}
	},
	["foregrip_bash"] = {
		{time = 0, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		{time = 5 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
		{time = 15 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.HandGrip")}
	},
	["foregrip_bash_empty"] = {
		{time = 0, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		{time = 5 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
		{time = 15 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.HandGrip")}
	},
	["foregrip_draw"] = {
		{time = 0, type = "sound", value = Sound("WM2_415_TFA_DEVL.Draw")},
		{time = 5 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
	},
	["foregrip_draw_EMPTY"] = {
		{time = 0, type = "sound", value = Sound("WM2_415_TFA_DEVL.Draw")},
		{time = 5 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
	},
	["foregrip_ready"] = {
		{time = 0, type = "sound", value = Sound("WM2_415_TFA_DEVL.Draw")},
		{time = 5 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")}
	},
	["foregrip_holster"] = {
		{time = 0, type = "sound", value = Sound("WM2_415_TFA_EFT.Holster")},
		{time = 5 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")}
	},
	["foregrip_holster_EMPTY"] = {
		{time = 0, type = "sound", value = Sound("WM2_415_TFA_EFT.Holster")},
		{time = 5 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
	},
	["foregrip_dryfire"] = {
		{time = 0, type = "sound", value = Sound("AzusaM4.Empty")}
	},
	--["foregrip_sprint"] = {
		--{time = 0, type = "sound", value = Sound("TFA_DEVL.GearMovement")},
		--{time = 14 / 45, type = "sound", value = Sound("TFA_DEVL.GearMovement")}
	--},
	["foregrip_reload"] = {
		{time = 0, type = "sound", value = Sound("AzusaM4.IronOut")},
		{time = 0, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		{time = 7 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
		{time = 9 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.MagPullout")},
		{time = 21 / 30, type = "sound", value = Sound("WM2_415_TFA.UGRI.Mag")},
		{time = 45 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		--{time = 46 / 30, type = "sound", value = Sound("TFA.UGRI.Mag.Lock")},
		{time = 47 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
		{time = 50 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.MagPullin")},
		{time = 90 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.HandGrip")},
	},
	["foregrip_reload_empty"] = {
		{time = 0, type = "sound", value = Sound("AzusaM4.IronOut")},
		{time = 2 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		{time = 13 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
		{time = 15 / 30, type = "sound", value = Sound("WM2_415_TFA.UGRI.Mag")},
		{time = 26 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		{time = 32 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.MagDrop")},
		{time = 36 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.MagPullout")},
		{time = 50 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		--{time = 58 / 30, type = "sound", value = Sound("TFA.UGRI.Mag.Lock")},
		{time = 65 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
		{time = 90 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.HandGrip")}
	},
	["reload_fast"] = {
		{time = 0, type = "sound", value = Sound("AzusaM4.IronOut")},
		{time = 2 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		{time = 6 / 30, type = "sound", value = Sound("WM2_415_TFA.UGRI.Mag")},
		{time = 13 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
		{time = 15 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.MagDrop")},
		{time = 16 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		{time = 19 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
		{time = 20 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.MagPullout")},
		--{time = 39 / 30, type = "sound", value = Sound("TFA.UGRI.Mag.Lock")},
		{time = 50 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.HandGrip")}
	},
	["reload_empty_fast"] = {
		{time = 0, type = "sound", value = Sound("AzusaM4.IronOut")},
		{time = 2 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		{time = 6 / 30, type = "sound", value = Sound("WM2_415_TFA.UGRI.Mag")},
		{time = 13 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
		{time = 15 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.MagDrop")},
		{time = 16 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.ClothMovement")},
		{time = 19 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.GearMovement")},
		{time = 20 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.MagPullout")},
		--{time = 39 / 30, type = "sound", value = Sound("TFA.UGRI.Mag.Lock")},
		{time = 58 / 30, type = "sound", value = Sound("WM2_415_TFA_DEVL.HandGrip")}
	},
	["inspect_fast"] = {
		{time = 32 / 30, type = "sound", value = Sound("WM2_415_TFA.UGRI.HAND.HIT")},
	},
	["inspect_fast_empty"] = {
		{time = 50 / 30, type = "sound", value = Sound("WM2_415_TFA.UGRI.BOLT.IN.FAST")},
		{time = 58 / 30, type = "sound", value = Sound("WM2_415_TFA.UGRI.BOLT.IN")},
		{time = 66 / 30, type = "sound", value = Sound("WM2_415_TFA.UGRI.BOLT.IN")},
		--{time = 89 / 30, type = "sound", value = Sound("TFA.UGRI.Mag.Lock")},
	}
}

--[[IRONSIGHTS]]--
SWEP.data = {}
SWEP.data.ironsights = 1 --Enable Ironsights
SWEP.Secondary.IronFOV = 65 -- How much you 'zoom' in. Less is more!  Don't have this be <= 0.  A good value for ironsights is like 70.
SWEP.IronSightsPos = Vector(-0.765, 0, 1.74)
SWEP.IronSightsAng = Vector(0.1, 0, 6)
SWEP.IronSightsOffsetSmoothing = 11

--SWEP.IronSightsPos_45RD = Vector(-2.41, -2, 2.22)
--SWEP.IronSightsAng_45RD = Vector(-0.72, 0.02, -39)
SWEP.IronSightsPos_45RD = Vector(-2.49, -2, 2.09)
SWEP.IronSightsAng_45RD = Vector(-0.02, 0.12, -39)
SWEP.Secondary.IronFOV_45RD = 65

SWEP.IronSightsPos_TTIEOT = Vector(-0.75, -2, 1.67)
--SWEP.IronSightsAng_TTIEOT = Vector(0.1, 0, 6)
SWEP.IronSightsAng_TTIEOT = Vector(0, 0, 6)
SWEP.Secondary.IronFOV_TTIEOT = 55
SWEP.Secondary.ScopeZoom = 3
SWEP.RTRedrawViewModel_TTIEOT = false

SWEP.IronSightsPos_Kobra = Vector(-0.77, 0, 2)
SWEP.IronSightsAng_Kobra = Vector(-0.2, 0.02, 6)
SWEP.Secondary.IronFOV_Kobra = 70

SWEP.IronSightsPos_EOTech = Vector(-0.8, -2, 2.22)
SWEP.IronSightsAng_EOTech = Vector(-0.2, 0.02, 6)
SWEP.Secondary.IronFOV_EOTech = 65

SWEP.IronSightsPos_RDS = Vector(-0.77, -2, 2)
SWEP.IronSightsAng_RDS = Vector(-0.2, 0.02, 6)
SWEP.Secondary.IronFOV_RDS = 60

--SWEP.IronSightsPos_2XRDS = Vector(-0.77, -2, 1.93)
--SWEP.IronSightsAng_2XRDS = Vector(0, 0, 6)
--SWEP.Secondary.IronFOV_2XRDS = 60
--SWEP.RTRedrawViewModel_2XRDS = false

SWEP.IronSightsPos_2XRDS = Vector(-0.77, -2, 1.93)
SWEP.IronSightsAng_2XRDS = Vector(0, 0, 6)
SWEP.Secondary.IronFOV_2XRDS = 60
SWEP.RTRedrawViewModel_2XRDS = false

SWEP.IronSightsPos_C79 = Vector(-0.76, -2, 1.805)
SWEP.IronSightsAng_C79 = Vector(0, 0, 6)
SWEP.Secondary.IronFOV_C79 = 55
SWEP.RTRedrawViewModel_C79 = false

SWEP.IronSightsPos_PO4X = Vector(-0.75, -4, 2.28)
SWEP.IronSightsAng_PO4X = Vector(0, 0, 6)
SWEP.Secondary.IronFOV_PO4X = 55
SWEP.RTRedrawViewModel_PO4X = false


--[[Offsets
SWEP.SightOffset_Nil = Vector(0.047, 3, 1.007)
SWEP.SightOffset_PK120 = SWEP.SightOffset_Nil + Vector(0, -0.75, -1.41)
SWEP.SightOffset_UH1_GEN2 = SWEP.SightOffset_Nil + Vector(0, -1, -1.34)
SWEP.SightOffset_T2_Unity = SWEP.SightOffset_Nil + Vector(0.035, -0.5, -1.76)
SWEP.SightOffset_T2_Tall = SWEP.SightOffset_Nil + Vector(-0.03, -0.5, -1.14)
SWEP.SightOffset_T2_Short = SWEP.SightOffset_Nil + Vector(-0.1, -0.5, -0.48)
SWEP.SightOffset_LCO = SWEP.SightOffset_Nil + Vector(-0.035, -0.75, -1.075)]]

--[[RENDER TARGET]]--
SWEP.RTMaterialOverride = nil -- Take the material you want out of print(LocalPlayer():GetViewModel():GetMaterials()), subtract 1 from its index, and set it to this.
SWEP.RTOpaque = true -- Do you want your render target to be opaque?
SWEP.RTCode = nil--function(self) return end --This is the function to draw onto your rendertarget

--[[FLASHLIGHT]]--
--SWEP.FlashlightMaterial = "effects/flashlight001_tarkov.vmt"
--SWEP.FlashlightSoundToggleOn = Sound("TFA_DEVL.Flashlight")
--SWEP.FlashlightSoundToggleOff = Sound("TFA_DEVL.Flashlight")

--[[
	Selectable reticle code.
	If you're gonna use it in your weapon you must credit me (YuRaNnNzZZ) for that.
]]--


--[[ATTACHMENTS]]--
SWEP.ViewModelBoneMods = {
	["A_Muzzle"] = { scale = Vector(1, 1, 1), pos = Vector(-2, 0, 0), angle = Angle(0, 0, 0) },
	["A_Muzzle_Supp"] = { scale = Vector(1, 1, 1), pos = Vector(-1, 0, 0), angle = Angle(0, 0, 0) },
	["A_Suppressor"] = { scale = Vector(1, 1, 1), pos = Vector(-2, 0, 0), angle = Angle(0, 0, 0) },
	--["A_Foregrip"] = { scale = Vector(0.4, 0.4, 0.32), pos = Vector(1, 0, 0), angle = Angle(90, 0, -90) }, --att ver
	["A_Foregrip"] = { scale = Vector(0.4, 0.4, 0.28), pos = Vector(1.4, 0, 0), angle = Angle(90, 0, -90) },
	--["A_Optic"] = { scale = Vector(1, 1, 1), pos = Vector(-0.8, 0.2, -0.05), angle = Angle(0, 0, 0) },
	["A_Optic"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0.2, -0.05), angle = Angle(0, 0, 0) },
	["A_LaserFlashlight"] = { scale = Vector(1, 1, 1), pos = Vector(-1.5, -1.4, -1.3), angle = Angle(0, -0.6, 0) },
	["A_Laser"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, -0.4, 0) },
}

SWEP.WorldModelBoneMods = {
	["A_Muzzle"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["A_Muzzle_Supp"] = { scale = Vector(1, 1, 1), pos = Vector(1.6, 0, 0), angle = Angle(0, 0, 0) },
	["A_Suppressor"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["A_Foregrip"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["A_Optic"] = { scale = Vector(.9, .9, .9), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["A_LaserFlashlight"] = { scale = Vector(1, 1, 1), pos = Vector(-3, -1.6, -1.3), angle = Angle(0, 0, 0) },
}

SWEP.VElements = {
--SUPPRESSOR--------------------------------------------------------------------------------------------------------
	["base_flashhider"] = { type = "Model", model = "models/weapons/upgrades/c_m4_jw_tti_att_muzz.mdl", bone = "A_Suppressor", rel = "", pos = Vector(-34.3, -1.3, 4.55), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = true, active = true }, --01
	["suppressor_monster556"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_suppressor_sec.mdl", bone = "A_Suppressor", rel = "", pos = Vector(-3.5, -0.15, 0), angle = Angle(0, 0, 0), size = Vector(0.8, 0.6, 0.6), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	--["dmn-mb-01"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/muzzles/dmn-mb-01/dmnmb01.mdl", bone = "A_Suppressor", rel = "", pos = Vector(-3.5, -0.15, 0), angle = Angle(90, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	--["dmn-nsp-01"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/silencers/dmn-nsp-01/dmnnsp01.mdl", bone = "A_Suppressor", rel = "", pos = Vector(-3.5, -0.15, 0), angle = Angle(90, 0, -90), size = Vector(1, 1, 1), color = Color(200, 200, 200, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
	--["suppressor_osprey"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/silencers/osprey45/v_osprey.mdl", bone = "A_Suppressor", rel = "",  pos = Vector(-3.5, -0.15, 0), angle = Angle(90, -90, 0), size = Vector(1.1, 1.1, 1.1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
--HANDGUARDS--------------------------------------------------------------------------------------------------------
	--00["default_handguard"] = { type = "Model", model = "models/weapons/upgrades/m4_barrel.mdl", bone = "zhuti", rel = "", pos = Vector(0, -1.28, -5), angle = Angle(90, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = true, active = true }, --01
	--00["original_handguard"] = { type = "Model", model = "models/weapons/skins/m4_barrel.mdl", bone = "zhuti", rel = "", pos = Vector(0, -1.28, -5), angle = Angle(90, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = true, active = false },
	--["handguard_lvoa_s"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/handguards/m4a1_lvoa_s/v_lvoa_s.mdl", bone = "zhuti", rel = "", pos = Vector(9.39, -3.13, -0.02), angle = Angle(180, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
--CHARGING HANDLES--------------------------------------------------------------------------------------------------
	--00["m4_ch"]= { type = "Model", model = "models/weapons/upgrades/m4_ch.mdl", bone = "zhuti", rel = "", pos = Vector(0.4, -3.85, -0.025), angle = Angle(180, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = true, active = true }, --01
	--["charge_cinder"] = { type = "Model", model = "models/weapons/skins/m4_ch.mdl", bone = "zhuti", rel = "", pos = Vector(0.4, -3.85, -0.025), angle = Angle(180, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = true, active = false },
	--["charge_raptor_blk"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/charges/m4a1/raptor_black/raptor.mdl", bone = "zhuti", rel = "", pos = Vector(0.4, -3.85, -0.025), angle = Angle(180, 0, -90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
--IRON SIGHTS-------------------------------------------------------------------------------------------------------
	["sights_folded"] = { type = "Model", model = "models/weapons/upgrades/c_tti_m4_iron_up2.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = true, bonemerge = true }, --01
	--01["rail_sights"] = { type = "Model", model = "models/weapons/upgrades/c_m4_jw_tti_att_45dot_a.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true }, --01
	--00["rail_sights"] = { type = "Model", model = "models/weapons/upgrades/c_tti_m4_iron_down.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true }, --01
	--00["sights_folded"] = { type = "Model", model = "models/weapons/upgrades/m4_ironsight.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = true, bonemerge = true }, --01
	--00["original_sights"] = { type = "Model", model = "models/weapons/skins/m4_ironsight.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	--["sights_mpx_f"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/ironsights/mpx/v_mpx_front.mdl", bone = "A_Sight", rel = "", pos = Vector(0.05, 0.25, 14.85), angle = Angle(90, 0, 90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	--["sights_mpx_r"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/ironsights/mpx/v_mpx_rear.mdl", bone = "A_Optic", rel = "", pos = Vector(0.05, 0.25, -2.5), angle = Angle(90, 0, 90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	--["sights_mpx_folded_f"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/ironsights/mpx/v_mpx_front_folded.mdl", bone = "A_Sight", rel = "", pos = Vector(0.05, 0.25, 14.85), angle = Angle(90, 0, 90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	--["sights_mpx_folded_r"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/ironsights/mpx/v_mpx_rear_folded.mdl", bone = "A_Optic", rel = "", pos = Vector(0.05, 0.25, -2.5), angle = Angle(90, 0, 90), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
--SIGHTS------------------------------------------------------------------------------------------------------------
	["sight_kobra"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_optic_kobra_l.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_kobra_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_kobra") or nil,
	["sight_eotech"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_optic_eotech_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_eotech_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_eotech") or nil,
	["sight_rds"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_optic_aimpoint.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_rds_lens"] = (TFA.INS2 and TFA.INS2.GetHoloSightReticle) and TFA.INS2.GetHoloSightReticle("sight_rds") or nil,
	["scope_2xrds"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_optic_aimp2x.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["scope_c79"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_optic_elcan_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["scope_po4x"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_optic_po4x24_m.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["sight_45rd"] = { type = "Model", model = "models/weapons/upgrades/a_optic_tti_elcan_a.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	["scope_ttieot"] = { type = "Model", model = "models/weapons/upgrades/a_optic_tti_elcan_a.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = true },
	
	--["sight_553"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/553/v_553.mdl", bone = "A_Optic", rel = "", pos = Vector(0.05, 0.25, 0.25), angle = Angle(90, 90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	--["sight_553_lens"] = (TFA.EFT and TFA.EFT.GetHoloSightReticle) and TFA.EFT.GetHoloSightReticle("sight_553") or nil,
	--["sight_xps3"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/xps3/v_xps3.mdl", bone = "A_Optic", rel = "", pos = Vector(0.05, 0.2, 0.25), angle = Angle(90, 90, 0), size = Vector(1.1, 1.1, 1.1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	--["sight_xps3_lens"] = (TFA.EFT and TFA.EFT.GetHoloSightReticle) and TFA.EFT.GetHoloSightReticle("sight_xps3") or nil,
	--["sight_rmr_canted"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/sights/reflex/v_canted_rmr.mdl", bone = "A_Optic", rel = "", pos = Vector(0.05, 0.24, 1.25), angle = Angle(90, 90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	--["sight_rmr_canted_lens"] = {type = "Quad", rel = "sight_rmr_canted", bone = "A_RenderReticle", pos = Vector(4.5, 1.385, 0.58), angle = Angle(90, 0, 0), size = 0.3, draw_func_outer = function(wep,p,a,s) TFA.EFT.DrawHoloSight(wep, "models/weapons/tfa_eft/upgrades/scopes/MRS/mrs_reticle_2", nil, p, a, s) end, active = false },
--SCOPES------------------------------------------------------------------------------------------------------------
	--["scope_ps320"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/ASSAULT/PS320/v_ps320.mdl", bone = "A_Optic", rel = "", pos = Vector(0.05, 0.22, 0.25), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	--["scope_elcan"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/ASSAULT/ELCAN/v_elcan.mdl", bone = "A_Optic", rel = "", pos = Vector(0.05, 0.17, 0.25), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	--["scope_elcan_tan"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/ASSAULT/ELCAN/fde/v_elcan.mdl", bone = "A_Optic", rel = "", pos = Vector(0.05, 0.17, 0.25), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
	--["scope_hamr"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/scopes/ASSAULT/HAMR/v_hamr.mdl", bone = "A_Optic", rel = "", pos = Vector(0.05, 0.17, 0.25), angle = Angle(90, 90, 0), size = Vector(1.0, 1.0, 1.0), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = false, bonemerge = false },
--FOREGRIPS---------------------------------------------------------------------------------------------------------
	--00["cqr_foregrip"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_foregrip_sec.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.485, 0.485, 0.485), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	--["base_foregrip"] = { type = "Model", model = "models/weapons/upgrades/c_m4_jw_tti_att_grip2.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.485, 0.485, 0.485), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = true },
	["base_foregrip"] = { type = "Model", model = "models/weapons/upgrades/c_m4_jw_tti_att_grip3a1.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.485, 0.485, 0.485), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = true },
	--["afg_foregrip_blk"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/AFG/v_afg_blk.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0, 0.2, 0.1), angle = Angle(0, 0, -90), size = Vector(0.4, 0.4, 0.4), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	--["afg_foregrip_fde"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/AFG/v_afg_fde.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0, 0.2, 0.1), angle = Angle(0, 0, -90), size = Vector(0.4, 0.4, 0.4), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	--["cqr_foregrip"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/foregrips/CQR/v_cqr.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0.7, 0.2, 0.1), angle = Angle(0, 0, -90), size = Vector(0.4, 0.4, 0.4), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
--LASERS------------------------------------------------------------------------------------------------------------
	["base_laser"] = { type = "Model", model = "models/weapons/upgrades/c_m4_jw_tti_att_flash.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.485, 0.485, 0.485), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = true },
	["laser_beam"] = { type = "Model", model = "models/tfa/lbeam.mdl", bone = "A_LaserFlashlight", rel = "laser", pos = Vector(0, 0, 10), angle = Angle(0, 0, 0), size = Vector(2, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },	
	--["laser_beam"] = { type = "Model", model = "models/weapons/grovez_customs/laser_beam/laser_beam.mdl", bone = "A_Laser", rel = "", pos = Vector(3, -0.9, -1.1), angle = Angle(0, 0, 0), size = Vector(2, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },	
	--["mawl_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/mawl/a_mawl_combo.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0, -0.5, 0.4), angle = Angle(-90, -90, 0), size = Vector(0.375, 0.375, 0.375), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	--["tbl_laser"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/TBL/TBL.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(2, -1.675, -0.6), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
--FLASHLIGHTS-------------------------------------------------------------------------------------------------------	
	--["flashlight_2irs"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/2IRS/2IRS.mdl", bone = "A_Flashlight", rel = "", pos = Vector(1, -1.65, 1.4), angle = Angle(0, 0, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	--["flashlight_dbalpl"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/DBALPL/DBALPL.mdl", bone = "A_Flashlight", rel = "", pos = Vector(1, -1.65, 1.4), angle = Angle(0, 0, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	--["flashlight_xhp35"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/tactical/XHP35/XHP35.mdl", bone = "A_Flashlight", rel = "", pos = Vector(1, -1.65, 1.4), angle = Angle(0, 0, 180), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },	
--GRIPS-------------------------------------------------------------------------------------------------------------
	--00["base_pistolgrip"] = { type = "Model", model = "models/weapons/upgrades/m4_grip.mdl", bone = "zhuti", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, -90, 0), size = Vector(1, 1, 1), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = true },--01
	--00["original_grip"] = { type = "Model", model = "models/weapons/skins/m4_grip.mdl", bone = "zhuti", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, -90, 0), size = Vector(1, 1, 1), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	--["a2_pistolgrip"] = { type = "Model", model = "models/eft/pistolgrips/a2.mdl", bone = "zhuti", rel = "", pos = Vector(-1.7, -1.02, 0), angle = Angle(180, 0, -90), size = Vector(0.8, 0.8, 0.8), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	--["v2_pistolgrip"] = { type = "Model", model = "models/eft/pistolgrips/v2.mdl", bone = "zhuti", rel = "", pos = Vector(-1.7, -1.02, 0), angle = Angle(180, 0, -90), size = Vector(0.8, 0.8, 0.8), color = color_white, surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },	
--STOCKS------------------------------------------------------------------------------------------------------------
	--00["default_stock"] = { type = "Model", model = "models/weapons/upgrades/m4_stock.mdl", bone = "zhuti", rel = "", pos = Vector(0, -1.28, -5), angle = Angle(90, 0, -90), size = Vector(1.25, 1.25, 1.25), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = true, active = false }, --01
	--00["original_stock"] = { type = "Model", model = "models/weapons/skins/m4_stock.mdl", bone = "zhuti", rel = "", pos = Vector(0, -1.28, -5), angle = Angle(90, 0, -90), size = Vector(1.25, 1.25, 1.25), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = true, active = false },
	--["stock_vltor_emod"] = { type = "Model", model = "models/weapons/tfa_eft/upgrades/stocks/vltor_emod/v_vltor_emod.mdl", bone = "zhuti", rel = "", pos = Vector(4.4, -2.2, 0), angle = Angle(0, 180, 90), size = Vector(0.5, 0.7, 0.7), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = false, active = false },
--OTHERS------------------------------------------------------------------------------------------------------------
	--["optic_shield"] = { type = "Model", model = "models/auditor/r6s/stuff/scar-cqc/attach_rifle-shield.mdl", bone = "A_LaserFlashlight", rel = "", pos = Vector(0.5, -1.2, 0.5), angle = Angle(0, 0, 90), size = Vector(0.88, 0.88, 0.88), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
}

SWEP.WElements = {
    ["ref"] = { type = "Model", model = SWEP.WorldModel, bone = "oof", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["base_flashhider"] = { type = "Model", model = "models/weapons/upgrades/c_m4_jw_tti_att_muzz.mdl", bone = "A_Suppressor", rel = "", pos = Vector(-34.3, -1.3, 4.55), angle = Angle(0, 0, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} , bonemerge = true, active = true }, --01
	["sights_folded"] = { type = "Model", model = "models/weapons/upgrades/c_tti_m4_iron_up2.mdl", bone = "A_Optic", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 0, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, active = true, bonemerge = true }, --01
	--["base_foregrip"] = { type = "Model", model = "models/weapons/upgrades/c_m4_jw_tti_att_grip2.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0, -2, 7), angle = Angle(90, 0, 90), size = Vector(0.75, 0.75, 0.6), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = true },
	["base_foregrip"] = { type = "Model", model = "models/weapons/upgrades/c_m4_jw_tti_att_grip3a1.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0, -2, 7), angle = Angle(90, 0, 90), size = Vector(0.75, 0.75, 0.6), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = true },
	["suppressor_monster556"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/a_suppressor_sec.mdl", bone = "A_Suppressor", rel = "", pos = Vector(-1, -0.1, 0), angle = Angle(0, 0, 0), size = Vector(0.62, 0.62, 0.62), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	--["optic_shield"] = { type = "Model", model = "models/auditor/r6s/stuff/scar-cqc/attach_rifle-shield.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -0.6, 12.8), angle = Angle(90, 0, 90), size = Vector(0.88, 0.88, 0.88), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },		
	["base_laser"] = { type = "Model", model = "models/weapons/upgrades/c_m4_jw_tti_att_flash.mdl", bone = "A_Foregrip", rel = "", pos = Vector(0, 0, 0), angle = Angle(0, 90, 0), size = Vector(0.485, 0.485, 0.485), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = true },
	
	
	["sight_kobra"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/w_kobra.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -22.5, -38.5), angle = Angle(90, 0, 90), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["sight_eotech"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/w_eotech.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -18, 0.5), angle = Angle(90, 0, 90), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["sight_rds"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/w_aimpoint.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -12.9, -50.5), angle = Angle(90, 0, 90), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
    ["scope_2xrds"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/w_magaim.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -12.9, -38.5), angle = Angle(90, 0, 90), size = Vector(0.9, 0.9, 0.9), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["scope_c79"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/w_elcan.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -12.1, -58.5), angle = Angle(90, 0, 90), size = Vector(0.85, 0.85, 0.85), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["scope_po4x"] = { type = "Model", model = "models/weapons/tfa_ins2/upgrades/w_po.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -12.1, -67), angle = Angle(90, 0, 90), size = Vector(0.85, 0.85, 0.85), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = false, active = false },
	["sight_45rd"] = { type = "Model", model = "models/weapons/upgrades/w_optic_tti_elcan_a1.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -12.1, -58.5), angle = Angle(90, 0, 90), size = Vector(0.85, 0.85, 0.85), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	["scope_ttieot"] = { type = "Model", model = "models/weapons/upgrades/w_optic_tti_elcan_a1.mdl", bone = "A_Optic", rel = "", pos = Vector(0, -12.1, -58.5), angle = Angle(90, 0, 90), size = Vector(0.85, 0.85, 0.85), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {}, bonemerge = true, active = false },
	
}

SWEP.Attachments = {
--SUPPRESSOR--------------------------------------------------------------------------------------------------------
	[1] = {atts = {"tti_suppressor_t1", "ins2_br_heavy"}},
	--[1] = { atts = { "dmn-mb-01", "dmn-nsp-01", "m4_flashhider_1", "devl_md_dragon556", "devl_ar_muzzle_mb", "devl_ar_muzzle_hill", "devl_ar_muzzle_6012", "devl_muzz_annihilator", "devl_sil_monster556_smol", "devl_sil_monster556", "devl_sil_nt4", "devl_osprey" }, },
--HANDGUARDS--------------------------------------------------------------------------------------------------------
	--[2] = { atts = { "original_hg", "devl_hg_kac_ris", "devl_hg_ris2_95_blk", "devl_hg_ris2_95_fde", "devl_hg_ris2_1225", "devl_hg_ris2_fsp", "devl_hg_vypr", "devl_hg_lvoa_c", "devl_hg_lvoa_s" } },
--CHARGING HANDLES--------------------------------------------------------------------------------------------------
	--[3] = { atts = { --[["ugri_ch_ar15",]] "devl_ch_badger", "devl_ch_hk", "devl_ch_geisele", "devl_ch_raptor", "devl_ch_raptor_blk" }, },
--IRON SIGHTS-------------------------------------------------------------------------------------------------------
	[2] = {atts = {"tti_si_c79", "tti_si_eotech", "ins2_si_kobra", "ins2_si_eotech", "ins2_si_rds", "ins2_si_2xrds", "ins2_si_c79", "ins2_si_po4x"}, sel = 1},
	--[4] = { atts = { "eft_sights_mpx_folded", "eft_sights_mp7_folded", "eft_sights_kac_folded", "eft_sights_mbus_folded", "eft_sights_mbus_fde_folded" }, },	
--SIGHTS & SCOPES---------------------------------------------------------------------------------------------------
	--[5] = { atts = { "original_sight", "eft_sights_mpx", "eft_sights_mp7", "eft_sights_kac", "eft_sights_mbus", "eft_sights_mbus_fde", --[["grovez_scope_pk120", "grovez_scope_uh1_gen2", "grovez_scope_t2_unity_black", "grovez_scope_t2_unity_tan", "grovez_scope_t2_tall", "grovez_scope_t2_short", "grovez_scope_lco",]] "eft_si_553", "eft_si_xps3", "eft_si_exps3-2", "eft_si_exps3-2_tan", "eft_si_uh1","eft_si_1p87", "eft_si_hs401g5", "eft_si_m4", "eft_si_okp7", "eft_si_srs", "eft_si_mrs", "eft_si_pilad", "eft_si_cobra", "eft_si_pk06", "eft_si_ff3", "eft_si_dp", "eft_si_t1", "eft_si_rmr", "eft_si_romeo4", "devl_si_ps320", "devl_si_elcan", "devl_si_elcan_tan", "eft_si_hamr", "eft_si_bravo4", "eft_si_prism", "eft_si_prism_2x", "eft_si_acog_ta01nsn", "eft_si_acog_ta01nsn_tan", "eft_si_acog_ta11d", "eft_spec_si_reap-ir", "eft_spec_si_vulcan", "devl_si_vudu" }, },
	--[6] = { atts = { "ugri_si_canted_rmr", "r6s_optic_shield" }, },
--FOREGRIPS---------------------------------------------------------------------------------------------------------
	--[7] = {atts = {"tti_foregrip"}}, --abandoned
	--[7] = { atts = { "ugri_fg_afg_blk", "ugri_fg_afg_fde", "ugri_fg_afg_od", "ugri_fg_afg_fg", "ugri_fg_cobra", "ugri_fg_se5", "ugri-dmn-fg-06", "ugri-dmn-fg-06_handstop", "ugri_fg_shift", "ugri_fg_uvg","ugri_fg_bgv_blk", "ugri_fg_bgv_fde", "ugri_fg_bgv_fg", "ugri_fg_rvg", "ugri_fg_bcm_mod3", "ugri_fg_vpg", "ugri_fg_rk0", "ugri_fg_rk1", "ugri_fg_rk2", "ugri_fg_rk4", "ugri_fg_rk5", "ugri_fg_rk6", "ugri_fg_cqr" }, },
--LASERS------------------------------------------------------------------------------------------------------------
	[8] = { atts = { "ins2_ub_laser", "tti_ub_flashlight" }, },
	--[8] = { atts = { "ugri-devl_mawl_c1", "ugri-devl_ld_dbal2", "ugri-devl_ld_perst4", "devl_ld_perst3", "devl_ld_ls321", "devl_ld_la5", "devl_ld_anpeq15", "devl_ld_anpeq15_blk", "devl_ld_anpeq2", "devl_ld_tbl" }, },
--FLASHLIGHTS-------------------------------------------------------------------------------------------------------
	--[9] = { atts = { "devl_fl_2irs", "devl_fl_dbalpl", "devl_fl_gl21", "devl_fl_x400", "devl_fl_xc1", "devl_fl_lastac2", "devl_fl_2u", "devl_fl_wf501b", "devl_fl_xhp35hi" }, },
--GRIPS-------------------------------------------------------------------------------------------------------------
	--[10] = { atts = { "original_grip", "tfa_devl_a2", "tfa_devl_anodized", "tfa_devl_battle_grip", "tfa_devl_beavertail", "tfa_devl_dlg", "tfa_devl_ecs", "tfa_devl_f1_st1", "tfa_devl_f1_st2", "tfa_devl_f1_st2_pc", "tfa_devl_grals", "tfa_devl_hexgrip", "tfa_devl_hg15", "tfa_devl_mcx_grip", "tfa_devl_miad", "tfa_devl_moe_blk", "tfa_devl_moe_fde", "tfa_devl_om_blk", "tfa_devl_om_fde", "tfa_devl_om_ge", "tfa_devl_om_gg", "tfa_devl_om_od", "tfa_devl_psg1", "tfa_devl_stark_blk", "tfa_devl_stark_fde", "tfa_devl_v2", }, },		
--STOCKS------------------------------------------------------------------------------------------------------------
	--[11] = { atts = { "original_stock", "ugri-dmn-stk-01", "devl_ar_stock_pdw", "devl_ar_stock_ctr", "devl_ar_stock_hk", "devl_ar_stock_magpul_gen3", "ugri-devl_stock_glshock", "ugri-devl_stock_gl_core", "ugri-devl_stock_si_viper", "ugri-devl_stock_vltor_emod" } },
--ANIMATIONS--------------------------------------------------------------------------------------------------------
	[12] = { atts = { "tacrun", "legacyrun" } },
	--[13] = { atts = { "veteran" } },
	[13] = { atts = { "form_change" } },
--SKINS-------------------------------------------------------------------------------------------------------------
	--[14] = { atts = { "original_receiver" } },
	--[15] = { atts = { "original_pmag" } },
--AMMO--------------------------------------------------------------------------------------------------------------
	--[55] = { atts = { "300blk_convert" }, },
	[55] = {atts = {"am_match", "am_magnum"}, },
	--[56] = { atts = { "devl_300blk_fmj", "devl_300blk_ap", "devl_300blk_sparta", "devl_300blk_hornady", "devl_300blk_subsonic", "devl_300blk_0-2" }, },
	--[54] = { atts = { "devl_556x45_fmj", "devl_556x45_hp", "devl_556x45_m855", "devl_556x45_m855a1", "devl_556x45_m856", "devl_556x45_m856a1", "devl_556x45_m995", "devl_556x45_mk255", "devl_556x45_warmage" }, },
}

--SWEP.AttachmentDependencies = {

--}

--SWEP.AttachmentExclusions = {

--}

SWEP.MuzzleAttachmentSilenced = 2
SWEP.LaserSightModAttachment = 8
SWEP.LaserSightModAttachmentWorld = 6
SWEP.LaserDotISMovement = true



DEFINE_BASECLASS( SWEP.Base )

-- hyperburst logic, auto and burst only. Thank you to YuRaNnNzZZ for the hyberburst logic.

--0000
-- less delay after first shot

--function SWEP:GetFireDelay(...)
--	local fm = self:GetFireMode()
--	local fmn = string.lower(self:GetStat("FireModes")[fm])

--	if (fmn:StartWith("auto") and self.ShotsFired == 0) or (fmn:EndsWith("burst") and self:GetBurstCount() == 0) then
--		local rpm2 = self:GetStat("Primary.RPM_2nd")

--		if rpm2 and rpm2 > 0 then
--			return 60 / rpm2
--		end
--	end

--	return BaseClass.GetFireDelay(self, ...)
--end

--0000
-- no recoil after first shot

--function SWEP:Recoil(...)
--	local fm = self:GetFireMode()
--	local fmn = string.lower(self:GetStat("FireModes")[fm])

--	if (fmn:StartWith("auto") and self.ShotsFired == 1) or (fmn:EndsWith("burst") and self:GetBurstCount() == 1) and self:Clip1() > 1 then
--		return
--	end

--	return BaseClass.Recoil(self, ...)
--end

--0000

--SWEP.AttachmentTableOverride = {

--}

--0000

--SWEP.StatCache_Blacklist = {

--}

--DEFINE_BASECLASS( SWEP.Base )

--Here are GroveZ's IR and NV stuff

SWEP.AllowViewAttachment = true --Allow the view to sway based on weapon attachment while reloading or drawing, IF THE CLIENT HAS IT ENABLED IN THEIR CONVARS.

SWEP.ScopeOverlayTransforms = {0, 0}
SWEP.ScopeOverlayTransformMultiplier = 0.8
SWEP.ScopeShadow = nil
SWEP.ScopeReticule = nil
SWEP.ScopeDirt = nil
SWEP.ScopeReticule_CrossCol = false
SWEP.ScopeReticule_Scale = {1, 1}
SWEP.ScopeAngleTransforms = {}
SWEP.ScopeLegacyOrientation = false --used to align with eyeangles instead of vm angles

SWEP.BO4Weapon = true
SWEP.FirstDeployEnabled = true
SWEP.LaserDotISMovement = true


SWEP.CurrentSightState = 1
SWEP.CurrentZoomState = 1

SWEP.AttInteractions = {
	["zoom_switch"] = {
		["type"] = TFA.Enum.ANIMATION_SEQ, 
		["value"] = "",
		["enabled"] = true 
	}
}

