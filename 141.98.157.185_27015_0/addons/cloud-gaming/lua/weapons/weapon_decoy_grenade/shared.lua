-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_decoy_grenade/shared.lua
SWEP.Gun = "weapon_decoy_grenade"
SWEP.Category = "Terrorist"
SWEP.PrintName = "Decoy Grenade"
SWEP.Author = "CG"
SWEP.Slot = 4
SWEP.SlotPos = 16
SWEP.DrawAmmo = true
SWEP.DrawCrosshair = false
SWEP.Weight = 2
SWEP.HoldType = "grenade"
SWEP.ViewModelFOV = 55
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/weapons/cstrike/c_eq_smokegrenade.mdl"
SWEP.WorldModel = "models/weapons/w_eq_smokegrenade.mdl"
SWEP.UseHands = true
SWEP.Base = "bobs_nade_base"
SWEP.Spawnable = true
SWEP.AdminSpawnable = true

SWEP.Primary.Sound = Sound("")
SWEP.Primary.RPM = 60
SWEP.Primary.ClipSize = 2
SWEP.Primary.DefaultClip = 2
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "grenade"
SWEP.Primary.Round = "ent_decoy_grenade"
SWEP.Primary.NumShots = 0
SWEP.Primary.Damage = 0
SWEP.Primary.Spread = 0
SWEP.Primary.IronAccuracy = 0

SWEP.Secondary.IronFOV = 0

SWEP.IronSightsPos = Vector(0, 0, 0)
SWEP.IronSightsAng = Vector(0, 0, 0)
SWEP.SightsPos = Vector(0, 0, 0)
SWEP.SightsAng = Vector(0, 0, 0)
SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(0, 0, 0)

