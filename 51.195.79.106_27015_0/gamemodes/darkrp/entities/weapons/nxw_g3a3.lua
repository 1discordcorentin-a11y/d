-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_g3a3.lua
AddCSLuaFile()

SWEP.Base = "nxw_base"
SWEP.PrintName = "G3A3"
SWEP.Slot = 3

SWEP.Category  = "Blue (Weapons NXW)"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.UseHands = true
SWEP.AimPositionScale = 1.440018
SWEP.ViewModel = Model("models/weapons/view/rifles/g3_nxw.mdl")
SWEP.WorldModel = Model("models/weapons/w_g3a3.mdl")

SWEP.SupportedAttachments = {"suppressor", "compm4", "eotech"}
SWEP.AttachmentBGs = {["compm4"] = {bg = 3, sbg = 1},
	["eotech"] = {bg = 3, sbg = 2},
	["suppressor"] = {bg = 2, sbg = 1}}

SWEP.FireSound = Sound("FAS2_G3")
SWEP.FireSound_Suppressed = Sound("FAS2_G3_S")
SWEP.EmptySound = Sound("weapons/empty_assaultrifles.wav")

SWEP.Primary.Damage = 19
SWEP.Primary.DamageMin = 13
SWEP.Primary.NumShots = 1
SWEP.Primary.Delay = 3/16

SWEP.FalloffBegin = 419
SWEP.FalloffEnd = 3149
SWEP.TerminationDistance = 8192

SWEP.Recoil = 2.25
SWEP.HorizRecoil = {-2.25, 3}
SWEP.FirstShotRecoilMul = 2.5

SWEP.ConeStayHip = 0.07
SWEP.ConeStayAim = 0.006
SWEP.ConeMoveHip = 0.08
SWEP.ConeMoveAim = 0.03
SWEP.ConeIncrease = 0.0024
SWEP.ConeRecoverySpeed = 0.3

SWEP.Primary.ClipSize        = 20
SWEP.Primary.DefaultClip    = 40
SWEP.Primary.Automatic       = true
SWEP.Primary.Ammo             = "rifleammo"

SWEP.MuzzleFlashEffect = "muzzleflash_g3"
SWEP.NoMuzzleFixUpVM = true
SWEP.MuzzleAlways = true

SWEP.IronSightsPos = Vector(-2.004, -2.652, 0.18)
SWEP.IronSightsAng = Vector(0.814, 0, 0)

SWEP.CompM4Pos = Vector(-2, -1.5, -0.477)
SWEP.CompM4Ang = Vector(0, 0, 0)

SWEP.EoTechPos = Vector(-2, -5.191, -0.447)
SWEP.EoTechAng = Vector(0, 0, 0)

SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(-11.869, 17.129, -16.056)

local fpos = Vector(1, -3, 0.25)
local fang = Vector(0, 180, 180)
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

