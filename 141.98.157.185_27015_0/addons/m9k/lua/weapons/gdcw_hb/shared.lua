-- oink.industries
-- lua source: addons/m9k/lua/weapons/gdcw_hb/shared.lua
-- AAC Honey Badger (CoD Ghosts) -- converted from the bundled GDCW base to the M9K base (bobs_gun_base).
-- Models and the custom fire sound are kept from the original addon.
SWEP.Gun = ("gdcw_hb") -- must match the swep folder name, no capitals
if (GetConVar(SWEP.Gun.."_allowed")) != nil then
	if not (GetConVar(SWEP.Gun.."_allowed"):GetBool()) then SWEP.Base = "bobs_blacklisted" SWEP.PrintName = SWEP.Gun return end
end

SWEP.Category				= "Razor's SWEPS"
SWEP.Author					= "Razor"
SWEP.Contact				= ""
SWEP.Purpose				= "Honey"
SWEP.Instructions			= ""
SWEP.MuzzleAttachment		= "1" 	-- "1" for CSS-style models
SWEP.ShellEjectAttachment	= "2" 	-- "2" for CSS-style models
SWEP.PrintName				= "AAC Honey Badger"
SWEP.Slot					= 2
SWEP.SlotPos				= 3
SWEP.DrawAmmo				= true
SWEP.DrawWeaponInfoBox		= false
SWEP.BounceWeaponIcon		= false
SWEP.DrawCrosshair			= true
SWEP.Weight					= 30
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= true
SWEP.HoldType				= "ar2"
SWEP.SelectiveFire			= true

SWEP.ViewModelFOV			= 70
SWEP.ViewModelFlip			= false
SWEP.ViewModel				= "models/weapons/v_rif_aacho.mdl"
SWEP.WorldModel				= "models/weapons/w_rif_aacho.mdl"
SWEP.ShowWorldModel			= true
SWEP.Base					= "bobs_gun_base"
SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true
SWEP.FiresUnderwater		= false

SWEP.Primary.Sound			= Sound("weapons/aacho/hb_fire.wav")	-- own folder, so it never clashes with m9k_honeybadger's sound/weapons/hb
SWEP.Primary.TickDelay		= 2
SWEP.Primary.ClipSize		= 30
SWEP.Primary.DefaultClip	= 30
SWEP.Primary.KickUp			= 0.18
SWEP.Primary.KickDown		= 0.18
SWEP.Primary.KickHorizontal	= 0.12
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo			= "ar2"

SWEP.Secondary.IronFOV		= 65

SWEP.data					= {}
SWEP.data.ironsights		= 1

SWEP.Primary.NumShots		= 1
SWEP.Primary.Damage			= 31		-- tweak to taste; GDCW derived damage from a round entity, so this is a fresh M9K value
SWEP.Primary.Spread			= 0.014
SWEP.Primary.IronAccuracy	= 0.013

-- Iron sight tuning kept from the original Honey Badger viewmodel
SWEP.IronSightsPos = Vector(-3, -6.433, 0.959)
SWEP.IronSightsAng = Vector(0.2, 0.05, 0)
SWEP.SightsPos = Vector(-3, -6.433, 0.959)
SWEP.SightsAng = Vector(0.2, 0.05, 0)
SWEP.RunSightsPos = Vector(1.004, -0.403, 0)
SWEP.RunSightsAng = Vector(-12.664, 31.658, 0)

SWEP.Offset = {
Pos = {
Up = 0,
Right = 1,
Forward = -3,
},
Ang = {
Up = 0,
Right = 0,
Forward = 180,
}
}

if GetConVar("M9KDefaultClip") == nil then
	print("M9KDefaultClip is missing! You may have hit the lua limit!")
else
	if GetConVar("M9KDefaultClip"):GetInt() != -1 then
		SWEP.Primary.DefaultClip = 30
	end
end

if GetConVar("M9KUniqueSlots") != nil then
	if not (GetConVar("M9KUniqueSlots"):GetBool()) then
		SWEP.SlotPos = 2
	end
end

