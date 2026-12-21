-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_m4a1.lua
AddCSLuaFile()

SWEP.Base = "nxw_base"
SWEP.PrintName = "M4A1"
SWEP.Slot = 3

SWEP.Category  = "Blue (Weapons NXW)"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.UseHands = true
SWEP.AimPositionScale = 1.440018
SWEP.ViewModel = Model("models/weapons/view/rifles/m4a1_nxw.mdl")
SWEP.WorldModel = Model("models/weapons/w_m4.mdl")

SWEP.SupportedAttachments = {"suppressor", "compm4", "eotech", "c79"}
SWEP.AttachmentBGs = {["compm4"] = {bg = 2, sbg = 1},
	["eotech"] = {bg = 2, sbg = 2},
	["c79"] = {bg = 2, sbg = 3},
	["suppressor"] = {bg = 3, sbg = 1}}

SWEP.FireSound = Sound("FAS2_M4A1")
SWEP.FireSound_Suppressed = Sound("FAS2_M4A1_S")
SWEP.EmptySound = Sound("weapons/empty_assaultrifles.wav")

SWEP.Primary.Damage = 13
SWEP.Primary.DamageMin = 7
SWEP.Primary.NumShots = 1
SWEP.Primary.Delay = 2/16

SWEP.FalloffBegin = 419
SWEP.FalloffEnd = 2624
SWEP.TerminationDistance = 8192

SWEP.Recoil = 1.3
SWEP.HorizRecoil = {-0.5, 2.0}
SWEP.FirstShotRecoilMul = 2.8

SWEP.ConeStayHip = 0.04
SWEP.ConeStayAim = 0.008
SWEP.ConeMoveHip = 0.05
SWEP.ConeMoveAim = 0.016
SWEP.ConeIncrease = 0.002
SWEP.ConeRecoverySpeed = 0.3

SWEP.Primary.ClipSize = 30
SWEP.Primary.DefaultClip = 60
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "rifleammo"

SWEP.MuzzleFlashEffect = "muzzleflash_6"
SWEP.NoMuzzleFixUpVM = true
SWEP.MuzzleAlways = false

SWEP.IronSightsPos = Vector(-2.044, -4.2, 0.446)
SWEP.IronSightsAng = Vector(0, 0, 0)

SWEP.CompM4Pos = Vector(-2.04, -2, 0.6)
SWEP.CompM4Ang = Vector(-0.631, 0, 0)

SWEP.ELCANPos = Vector(-2.04, -2, 0.43)
SWEP.ELCANAng = Vector(-0.631, 0, 0)

SWEP.EoTechPos = Vector(-2.04, -4.848, 0.537)
SWEP.EoTechAng = Vector(-0.631, 0, 0)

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

