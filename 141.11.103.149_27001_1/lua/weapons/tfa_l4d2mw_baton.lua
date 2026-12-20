-- oink.industries
-- lua source: lua/weapons/tfa_l4d2mw_baton.lua
SWEP.Base = "tfa_melee_base"
SWEP.Category = "TFA Modern Warfare"
SWEP.PrintName = "Baton"
SWEP.Type		= "Small Blunt"
SWEP.Description = ""
SWEP.Purpose = ""
SWEP.Author = "teap, mav, ThomasCat, Global"
SWEP.Manufacturer = "XRK"
SWEP.ViewModel = "models/viewmodels/c_mw2019_baton.mdl"
SWEP.ViewModelFOV = 67 -- L4D2 default is 51
SWEP.UseHands = true
SWEP.CameraOffset = Angle(0, 0, 0)
SWEP.WorldModel = "models/worldmodels/w_mw2019_baton_wm.mdl"
SWEP.HoldType = "melee"
SWEP.Primary.Directional = true
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.DisableIdleAnimations = false
SWEP.Secondary.CanBash = true

SWEP.Offset = {
		Pos = {
		Up = -1.999,
		Right = 1.5,
		Forward = 3,
		},
		Ang = {
		Up = 200,
		Right = 185,
		Forward = 7
		},
		Scale = 1
}

SWEP.Precision = 50
SWEP.Secondary.MaxCombo = -1
SWEP.Primary.MaxCombo = -1

SWEP.InspectPos = Vector(8, -1, -2.688)
SWEP.InspectAng = Vector(15, 40, 10)

SWEP.EventTable = {
	[ACT_VM_DRAW] = {
		{time = 1 / 24, type = "sound", value = Sound("L4D2_MW.Baton.Deploy")},
	}
}

SWEP.Primary.Attacks = {
	{
		["act"] = ACT_VM_PRIMARYATTACK, -- Animation; ACT_VM_THINGY, ideally something unique per-sequence
		["len"] = 16 * 4.5, -- Trace distance
		["dir"] = Vector(0,15,-80), -- Trace arc cast
		["dmg"] = 110, --Damage
		["dmgtype"] = DMG_CLUB, --DMG_SLASH,DMG_CRUSH, etc.
		["delay"] = 0.1, --Delay
		["spr"] = true, --Allow attack while sprinting?
		["snd"] = "L4D2_MW.Baton.Swing", -- Sound ID
		["snd_delay"] = 0.01,
		["viewpunch"] = Angle(6, -1, 0), --viewpunch angle
		["end"] = 0.6, --time before next attack
		["hull"] = 100, --Hullsize
		["direction"] = "F", --Swing dir,
		["hitflesh"] = "L4D2_MW.Baton.HitFlesh",
		["hitworld"] = "L4D2_MW.Baton.HitWorld",
		["combotime"] = 0.1
	},
	{
		["act"] = ACT_VM_HITLEFT, -- Animation; ACT_VM_THINGY, ideally something unique per-sequence
		["len"] = 16 * 4.5, -- Trace distance
		["dir"] = Vector(-100, 0, 0), -- Trace arc cast
		["dmg"] = 110, --Damage
		["dmgtype"] = DMG_CLUB, --DMG_SLASH,DMG_CRUSH, etc.
		["delay"] = 0.1, --Delay
		["spr"] = true, --Allow attack while sprinting?
		["snd"] = "L4D2_MW.Baton.Swing", -- Sound ID
		["snd_delay"] = 0.01,
		["viewpunch"] = Angle(0, 6, 0), --viewpunch angle
		["end"] = 0.5, --time before next attack
		["hull"] = 96, --Hullsize
		["direction"] = "L", --Swing dir,
		["hitflesh"] = "L4D2_MW.Baton.HitFlesh",
		["hitworld"] = "L4D2_MW.Baton.HitWorld",
		["combotime"] = 0.1
	},

	{
		["act"] = ACT_VM_HITRIGHT, -- Animation; ACT_VM_THINGY, ideally something unique per-sequence
		["len"] = 16 * 4.5, -- Trace distance
		["dir"] = Vector(100, 0, 0), -- Trace arc cast
		["dmg"] = 110, --Damage
		["dmgtype"] = DMG_CLUB, --DMG_SLASH,DMG_CRUSH, etc.
		["delay"] = 0.185, --Delay
		["spr"] = true, --Allow attack while sprinting?
		["snd"] = "L4D2_MW.Baton.Swing", -- Sound ID
		["snd_delay"] = 0.165,
		["viewpunch"] = Angle(1, 5, -1), --viewpunch angle
		["end"] = 0.5, --time before next attack
		["hull"] = 96, --Hullsize
		["direction"] = "R", --Swing dir,
		["hitflesh"] = "L4D2_MW.Baton.HitFlesh",
		["hitworld"] = "L4D2_MW.Baton.HitWorld",
		["combotime"] = 0.1
	},

	{
		["act"] = ACT_VM_MISSRIGHT, -- Animation; ACT_VM_THINGY, ideally something unique per-sequence
		["len"] = 16 * 4.5, -- Trace distance
		["dir"] = Vector(100, 0, 0), -- Trace arc cast
		["dmg"] = 110, --Damage
		["dmgtype"] = DMG_CLUB, --DMG_SLASH,DMG_CRUSH, etc.
		["delay"] = 0.185, --Delay
		["spr"] = true, --Allow attack while sprinting?
		["snd"] = "L4D2_MW.Baton.Swing", -- Sound ID
		["snd_delay"] = 0.165,
		["viewpunch"] = Angle(1, 5, -1), --viewpunch angle
		["end"] = 0.5, --time before next attack
		["hull"] = 96, --Hullsize
		["direction"] = "R", --Swing dir,
		["hitflesh"] = "L4D2_MW.Baton.HitFlesh",
		["hitworld"] = "L4D2_MW.Baton.HitWorld",
		["combotime"] = 0.1
	},
}
