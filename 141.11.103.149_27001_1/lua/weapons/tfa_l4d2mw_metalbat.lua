-- oink.industries
-- lua source: lua/weapons/tfa_l4d2mw_metalbat.lua
SWEP.Base = "tfa_melee_base"
SWEP.Category = "TFA Modern Warfare"
SWEP.PrintName = "Metal Bat"
SWEP.Type		= "Blunt"
SWEP.Description = ""
SWEP.Author = "teap, mav, ThomasCat"
SWEP.Manufacturer = "Someone..."
SWEP.ViewModel = "models/viewmodels/c_mw2019_metalbat.mdl"
SWEP.ViewModelFOV = 77 -- L4D2 default is 51
SWEP.UseHands = true
SWEP.CameraOffset = Angle(0, 0, 0)
SWEP.WorldModel = "models/worldmodels/w_mw2019_metalbat_wm.mdl"
SWEP.HoldType = "melee2"
SWEP.Primary.Directional = true
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.DisableIdleAnimations = false
SWEP.Secondary.CanBash = true

SWEP.Offset = {
		Pos = {
		Up = 7,
		Right = 1,
		Forward = 3.5,
		},
		Ang = {
		Up = 300,
		Right = 185,
		Forward = 1
		},
		Scale = 1
}

SWEP.Precision = 75
SWEP.Secondary.MaxCombo = -1
SWEP.Primary.MaxCombo = -1

SWEP.InspectPos = Vector(5, -1, -2.688)
SWEP.InspectAng = Vector(15, 40, 10)

SWEP.EventTable = {
	[ACT_VM_DRAW] = {
		{time = 1 / 30, type = "sound", value = Sound("L4D2_MW.MetalBat.Deploy")},
	}
}

SWEP.Primary.Attacks = {
	{
		["act"] = ACT_VM_PRIMARYATTACK, -- Animation; ACT_VM_THINGY, ideally something unique per-sequence
		["len"] = 16 * 6.5, -- Trace distance
		["dir"] = Vector(0,15,-80), -- Trace arc cast
		["dmg"] = 173, --Damage
		["dmgtype"] = DMG_CRUSH, --DMG_SLASH,DMG_CRUSH, etc.
		["delay"] = 0.350, --Delay
		["spr"] = true, --Allow attack while sprinting?
		["snd"] = "L4D2_MW.MetalBat.Swing", -- Sound ID
		["snd_delay"] = 0.165,
		["viewpunch"] = Angle(9, -1, 0), --viewpunch angle
		["end"] = 0.930, --time before next attack
		["hull"] = 105, --Hullsize
		["direction"] = "F", --Swing dir,
		["hitflesh"] = "L4D2_MW.MetalBat.HitFlesh",
		["hitworld"] = "L4D2_MW.MetalBat.HitWorld",
		["combotime"] = 0.1
	},
	{
		["act"] = ACT_VM_HITLEFT, -- Animation; ACT_VM_THINGY, ideally something unique per-sequence
		["len"] = 18 * 4.5, -- Trace distance
		["dir"] = Vector(-100, 0, 0), -- Trace arc cast
		["dmg"] = 135, --Damage
		["dmgtype"] = DMG_CLUB, --DMG_SLASH,DMG_CRUSH, etc.
		["delay"] = 0.215, --Delay
		["spr"] = true, --Allow attack while sprinting?
		["snd"] = "L4D2_MW.MetalBat.Swing", -- Sound ID
		["snd_delay"] = 0.165,
		["viewpunch"] = Angle(0, 6, 0), --viewpunch angle
		["end"] = 0.850, --time before next attack
		["hull"] = 96, --Hullsize
		["direction"] = "L", --Swing dir,
		["hitflesh"] = "L4D2_MW.MetalBat.HitFlesh",
		["hitworld"] = "L4D2_MW.MetalBat.HitWorld",
		["combotime"] = 0.1
	},

	{
		["act"] = ACT_VM_HITRIGHT, -- Animation; ACT_VM_THINGY, ideally something unique per-sequence
		["len"] = 18 * 4.5, -- Trace distance
		["dir"] = Vector(100, 0, 0), -- Trace arc cast
		["dmg"] = 135, --Damage
		["dmgtype"] = DMG_CLUB, --DMG_SLASH,DMG_CRUSH, etc.
		["delay"] = 0.215, --Delay
		["spr"] = true, --Allow attack while sprinting?
		["snd"] = "L4D2_MW.MetalBat.Swing", -- Sound ID
		["snd_delay"] = 0.165,
		["viewpunch"] = Angle(1, 5, -1), --viewpunch angle
		["end"] = 0.850, --time before next attack
		["hull"] = 96, --Hullsize
		["direction"] = "R", --Swing dir,
		["hitflesh"] = "L4D2_MW.MetalBat.HitFlesh",
		["hitworld"] = "L4D2_MW.MetalBat.HitWorld",
		["combotime"] = 0.1
	},
}
