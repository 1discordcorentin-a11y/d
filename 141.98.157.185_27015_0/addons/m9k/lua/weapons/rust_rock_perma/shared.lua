-- oink.industries
-- lua source: addons/m9k/lua/weapons/rust_rock_perma/shared.lua
-- Rust rock (perma variant).
-- Magic sword logic in weapon_lightsaber; Primary.Attacks drives anim and delayed server strike.

SWEP.Base = "weapon_lightsaber"
SWEP.Gun = "rust_rock_perma"

SWEP.PrintName = "Rust Rock"
SWEP.Category = "Rust"

SWEP.MeleeStyle = "rust"
SWEP.HoldType = "melee2"
SWEP.UseHands = true
SWEP.RustSwingSeq = "punch"
SWEP.RustSwingSound = Sound("YURIE_RUSTALPHA.Melee.Swing")
SWEP.SprintFire = true
SWEP.ViewModelFOV = 60
SWEP.DrawAmmo = false
SWEP.ShowWorldModel = true

SWEP.Spawnable = true
SWEP.AdminSpawnable = true

SWEP.ViewModel = "models/weapons/yurie_rustalpha/c-vm-rock.mdl"
SWEP.WorldModel = "models/weapons/yurie_rustalpha/wm-rock.mdl"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Damage = 78
SWEP.Primary.Automatic = true

SWEP.Primary.Attacks = {
	{
		seq = "punch",
		len = 75,
		dmg = 78,
		dmgtype = DMG_CLUB,
		delay = 0.5,
		spr = true,
		snd = "YURIE_RUSTALPHA.Melee.Swing",
		snd_delay = 0.2,
		["end"] = 1.95,
	},
}

SWEP.Offset = {
	Pos = {
		Up = 2,
		Right = 2,
		Forward = 1.5
	},
	Ang = {
		Up = 0,
		Right = 0,
		Forward = 90
	},
	Scale = 1
}
