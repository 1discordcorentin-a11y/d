-- oink.industries
-- lua source: addons/m9k/lua/weapons/rust_hatchet_perma/shared.lua
-- Rust hatchet (perma variant).
-- Magic sword logic in weapon_lightsaber; Primary.Attacks drives anim and server strike.

SWEP.Base = "weapon_lightsaber"
SWEP.Gun = "rust_hatchet_perma"

SWEP.PrintName = "Rust Hatchet"
SWEP.Category = "Rust"

SWEP.MeleeStyle = "rust"
SWEP.HoldType = "melee"
SWEP.UseHands = true
SWEP.RustSwingSound = Sound("YURIE_RUSTALPHA.Melee.Swing")
SWEP.SprintFire = true
SWEP.ViewModelFOV = 60
SWEP.DrawAmmo = false
SWEP.ShowWorldModel = true

SWEP.Spawnable = true
SWEP.AdminSpawnable = true

SWEP.ViewModel = "models/weapons/yurie_rustalpha/c-vm-hatchet.mdl"
SWEP.WorldModel = "models/weapons/yurie_rustalpha/wm-hatchet.mdl"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Damage = 78
SWEP.Primary.Automatic = true

SWEP.Primary.Attacks = {
	{
		act_hit = ACT_VM_SWINGHIT,
		act_miss = ACT_VM_SWINGMISS,
		len = 75,
		dmg = 78,
		dmgtype = DMG_SLASH,
		delay = 0,
		spr = true,
		snd = "YURIE_RUSTALPHA.Melee.Swing",
		snd_delay = 0,
		viewpunch = Angle(0, 0, 0),
		["end"] = 0.65,
		hull = 16,
	},
}

SWEP.Offset = {
	Pos = {
		Up = -3.5,
		Right = 1.5,
		Forward = 6
	},
	Ang = {
		Up = 0,
		Right = 10,
		Forward = 180
	},
	Scale = 0.9
}
