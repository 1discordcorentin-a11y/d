-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_m3s90.lua
AddCSLuaFile()

SWEP.Base = "nxw_base"
SWEP.PrintName = "M3 Super 90"
SWEP.Slot = 4

SWEP.Category  = "Blue (Weapons NXW)"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.UseHands = true
SWEP.AimPositionScale = 1.080016
SWEP.ViewModel = Model("models/weapons/view/shotguns/m3s90_nxw.mdl")
SWEP.WorldModel = Model("models/weapons/w_m3.mdl")

SWEP.SupportedAttachments = {"compm4"}
SWEP.AttachmentBGs = {["compm4"] = {bg = 2, sbg = 1},
	["slugrounds"] = {bg = 3, sbg = 1}}

SWEP.FireSound = Sound("FAS2_M3S90")
SWEP.FireSound_Suppressed = Sound("FAS2_M3S90")
SWEP.EmptySound = Sound("weapons/empty_shotguns.wav")

SWEP.ReloadHoldType = "shotgun"

SWEP.Primary.Damage = 12
SWEP.Primary.DamageMin = 3
SWEP.Primary.NumShots = 9
SWEP.Primary.Delay = 8/16

SWEP.FalloffBegin = 157
SWEP.FalloffEnd = 630
SWEP.TerminationDistance = 5249

SWEP.Recoil = 5.0
SWEP.HorizRecoil = {-0.5, 1.5}
SWEP.FirstShotRecoilMul = 2.5

SWEP.ConeStayHip = 0.09
SWEP.ConeStayAim = 0.062
SWEP.ConeMoveHip = 0.1
SWEP.ConeMoveAim = 0.076
SWEP.ConeIncrease = 0.012
SWEP.ConeRecoverySpeed = 0.3

SWEP.Primary.ClipSize = 8
SWEP.Primary.DefaultClip = 8
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "gaugebuckshot"

SWEP.MuzzleFlashEffect = "muzzleflash_M3"
SWEP.NoMuzzleFixUpVM = true
SWEP.MuzzleAlways = true
SWEP.IronSightPunchMul = 0.9

SWEP.IronSightsPos = Vector(-2.26, -4, 1.7)
SWEP.IronSightsAng = Vector(0, 0, 0)

SWEP.CompM4Pos = Vector(-2.26, -2, 1.09)
SWEP.CompM4Ang = Vector(0, 0, 0)

SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(-11.869, 17.129, -16.056)

local fpos = Vector(1, -4, -1)
local fang = Vector(6, 180, 180)
SWEP.Offset = {
	Pos = {
		Up = fpos.z,
		Right = fpos.x,
		Forward = -fpos.y,
	},
	Ang = {
		Up = fang.y,
		Right = fang.x,
		Forward = fang.z,
	},
	Scale = 1
}

