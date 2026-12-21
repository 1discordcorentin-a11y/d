-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_rk95.lua
AddCSLuaFile()

SWEP.Base = "nxw_base"
SWEP.PrintName = "Sako RK-95"
SWEP.Slot = 3

SWEP.Category  = "Blue (Weapons NXW)"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.UseHands = true
SWEP.AimPositionScale = 1.440018
SWEP.ViewModel = Model("models/weapons/view/rifles/rk95_nxw.mdl")
SWEP.WorldModel = Model("models/weapons/world/rifles/rk95.mdl")

SWEP.SupportedAttachments = {"suppressor", "compm4"}
SWEP.AttachmentBGs = {["compm4"] = {bg = 3, sbg = 1},
	["suppressor"] = {bg = 2, sbg = 1}}

SWEP.FireSound = Sound("FAS2_RK95")
SWEP.FireSound_Suppressed = Sound("FAS2_RK95_S")
SWEP.EmptySound = Sound("weapons/empty_assaultrifles.wav")

SWEP.Primary.Damage = 12
SWEP.Primary.DamageMin = 8
SWEP.Primary.NumShots = 1
SWEP.Primary.Delay = 2/16

SWEP.FalloffBegin = 419
SWEP.FalloffEnd = 2624
SWEP.TerminationDistance = 8192

SWEP.Recoil = 1.3
SWEP.HorizRecoil = {-0.5, 2.0}
SWEP.FirstShotRecoilMul = 2.5

SWEP.ConeStayHip = 0.05
SWEP.ConeStayAim = 0.004
SWEP.ConeMoveHip = 0.06
SWEP.ConeMoveAim = 0.02
SWEP.ConeIncrease = 0.002
SWEP.ConeRecoverySpeed = 0.3

SWEP.Primary.ClipSize = 30
SWEP.Primary.DefaultClip = 60
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "rifleammo"

SWEP.MuzzleFlashEffect = "muzzleflash_ak47"
SWEP.NoMuzzleFixUpVM = true
SWEP.MuzzleAlways = true

SWEP.IronSightsPos = Vector(-2.997, -4.053, 0.437)
SWEP.IronSightsAng = Vector(-0.084, 0, 0)

SWEP.CompM4Pos = Vector(-2.997, -2, -0.01)
SWEP.CompM4Ang = Vector(-0.084, 0, 0)

SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(-11.869, 17.129, -16.056)

local fpos = Vector(1, -6.5, -2.5)
local fang = Vector(0, 0, 180)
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

