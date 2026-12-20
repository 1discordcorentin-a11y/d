-- oink.industries
-- lua source: addons/m9k/lua/weapons/weapon_dc15s/shared.lua
-- DC-15S blaster (Jenssons) -- converted to the M9K base (bobs_gun_base).
-- Original model, blaster fire sound and blue tracer are kept.

-- Keep the original reload sound registrations (used by the viewmodel reload animation)
sound.Add({
	name		= "Weapon_starwars.Magin",
	channel		= CHAN_WEAPON,
	volume		= 1,
	soundlevel	= 150,
	pitchstart	= 100,
	pitchend	= 100,
	sound		= "weapons/magin.wav"
})

sound.Add({
	name		= "Weapon_starwars.Magout",
	channel		= CHAN_WEAPON,
	volume		= 1,
	soundlevel	= 150,
	pitchstart	= 100,
	pitchend	= 100,
	sound		= "weapons/magout.wav"
})

SWEP.Gun = ("weapon_dc15s")
if (GetConVar(SWEP.Gun.."_allowed")) != nil then
	if not (GetConVar(SWEP.Gun.."_allowed"):GetBool()) then SWEP.Base = "bobs_blacklisted" SWEP.PrintName = SWEP.Gun return end
end

SWEP.Category				= "Jenssons"
SWEP.Author					= "Jenssons"
SWEP.Contact				= ""
SWEP.Purpose				= ""
SWEP.Instructions			= ""
SWEP.MuzzleAttachment		= "1"
SWEP.ShellEjectAttachment	= "2"
SWEP.PrintName				= "DC-15S"
SWEP.Slot					= 2
SWEP.SlotPos				= 6
SWEP.DrawAmmo				= true
SWEP.DrawWeaponInfoBox		= false
SWEP.BounceWeaponIcon		= false
SWEP.DrawCrosshair			= true
SWEP.Weight					= 30
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= true
SWEP.HoldType				= "ar2"

SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/v_dc15s_gun.mdl"
SWEP.WorldModel				= "models/weapons/w_dc15s_gun.mdl"
SWEP.ShowWorldModel			= true
SWEP.UseHands				= true
SWEP.Base					= "bobs_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater		= false

SWEP.Primary.Sound			= Sound("weapons/Cloneblaster.wav")	-- original blaster fire sound
SWEP.Primary.TickDelay		= 1
SWEP.Primary.ClipSize		= 30
SWEP.Primary.DefaultClip	= 30
SWEP.Primary.KickUp			= 0.4
SWEP.Primary.KickDown		= 0.4
SWEP.Primary.KickHorizontal	= 0.2
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo			= "smg1"

SWEP.Secondary.IronFOV		= 65

SWEP.data					= {}
SWEP.data.ironsights		= 1

SWEP.Primary.NumShots		= 1
SWEP.Primary.Damage			= 23		-- tweak to taste
SWEP.Primary.Spread			= 0.018
SWEP.Primary.IronAccuracy	= 0.02

-- Blue plasma tracer using the bundled "bluetracer" effect (original code referenced a missing "plasmatracer")
SWEP.BulletTracer			= "bluetracer"
SWEP.Tracer					= 0

-- NOTE: the original DC-15S had no working ironsights, so these are placeholder values.
-- Right-click now aims down sights on the M9K base; tune these in-game if the alignment looks off.
SWEP.IronSightsPos = Vector(-3.2, -2, 1.1)
SWEP.IronSightsAng = Vector(0, 0, 0)
SWEP.SightsPos = Vector(-3.2, -2, 1.1)
SWEP.SightsAng = Vector(0, 0, 0)
SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(0, 0, 0)

