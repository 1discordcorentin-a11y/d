-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_sg552.lua
AddCSLuaFile()

SWEP.Base = "nxw_base"
SWEP.PrintName = "SG 552"
SWEP.Slot = 3

SWEP.Category  = "Blue (Weapons NXW)"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.UseHands = true
SWEP.AimPositionScale = 1.440018
SWEP.ViewModel = Model("models/weapons/view/rifles/sg552_nxw.mdl")
SWEP.WorldModel = Model("models/weapons/w_sg550.mdl")

SWEP.SupportedAttachments = {"suppressor", "compm4", "eotech", "sg55x30mag"}
SWEP.AttachmentBGs = {["compm4"] = {bg = 3, sbg = 1},
	["eotech"] = {bg = 3, sbg = 2},
	["suppressor"] = {bg = 2, sbg = 1},
	["sg55x30mag"] = {bg = 4, sbg = 1}}

SWEP.FireSound = Sound("FAS2_SG552")
SWEP.FireSound_Suppressed = Sound("FAS2_SG552_S")
SWEP.EmptySound = Sound("weapons/empty_assaultrifles.wav")

SWEP.Primary.Damage = 13
SWEP.Primary.DamageMin = 7
SWEP.Primary.NumShots = 1
SWEP.Primary.Delay = 2/16

SWEP.FalloffBegin = 419
SWEP.FalloffEnd = 2624
SWEP.TerminationDistance = 8192

SWEP.Recoil = 1.25
SWEP.HorizRecoil = {-1.0, 2.0}
SWEP.FirstShotRecoilMul = 2.2

SWEP.ConeStayHip = 0.04
SWEP.ConeStayAim = 0.008
SWEP.ConeMoveHip = 0.05
SWEP.ConeMoveAim = 0.016
SWEP.ConeIncrease = 0.002
SWEP.ConeRecoverySpeed = 0.3

SWEP.Primary.ClipSize = 20
SWEP.Primary.DefaultClip = 20
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "rifleammo"

SWEP.MuzzleFlashEffect = "muzzleflash_6"
SWEP.NoMuzzleFixUpVM = true
SWEP.MuzzleAlways = true

SWEP.IronSightsPos = Vector(-1.649, -2.757, 0.463)
SWEP.IronSightsAng = Vector(0.282, 0, 0)

SWEP.CompM4Pos = Vector(-1.65, -1, -0.03)
SWEP.CompM4Ang = Vector(0, 0, 0)

SWEP.EoTechPos = Vector(-1.65, -2.727, -0.134)
SWEP.EoTechAng = Vector(0, 0, 0)

SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(-11.869, 17.129, -16.056)

local fpos = Vector(1, -3, -0.25)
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

