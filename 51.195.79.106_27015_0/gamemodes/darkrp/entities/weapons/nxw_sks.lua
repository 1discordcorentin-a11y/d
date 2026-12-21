-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_sks.lua
AddCSLuaFile()

SWEP.Base = "nxw_base"
SWEP.PrintName = "SKS"
SWEP.Slot = 4

SWEP.Category  = "Blue (Weapons NXW)"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.UseHands = true
SWEP.AimPositionScale = 1.440018
SWEP.ViewModel = Model("models/weapons/view/rifles/sks_nxw.mdl")
SWEP.WorldModel = Model("models/weapons/world/rifles/sks.mdl")

SWEP.SupportedAttachments = {"suppressor", "compm4", "eotech", "pso1", "sks20mag", "sks30mag"}
SWEP.AttachmentBGs = {["compm4"] = {bg = 2, sbg = 1},
	["eotech"] = {bg = 2, sbg = 2},
	["pso1"] = {bg = 2, sbg = 3},
	["suppressor"] = {bg = 3, sbg = 2},
	["sks20mag"] = {bg = 4, sbg = 1},
	["sks30mag"] = {bg = 4, sbg = 2}}

SWEP.FireSound = Sound("FAS2_SKS")
SWEP.FireSound_Suppressed = Sound("FAS2_SKS_S")
SWEP.EmptySound = Sound("weapons/empty_assaultrifles.wav")

SWEP.Primary.Damage = 25
SWEP.Primary.DamageMin = 20
SWEP.Primary.NumShots = 1
SWEP.Primary.Delay = 7/16

SWEP.FalloffBegin = 787
SWEP.FalloffEnd = 3149
SWEP.TerminationDistance = 8192

SWEP.Recoil = 2.75
SWEP.HorizRecoil = {-1.5, 2.0}
SWEP.FirstShotRecoilMul = 1.0

SWEP.ConeStayHip = 0.05
SWEP.ConeStayAim = 0.002
SWEP.ConeMoveHip = 0.06
SWEP.ConeMoveAim = 0.02
SWEP.ConeIncrease = 0.008
SWEP.ConeRecoverySpeed = 0.2

SWEP.Primary.ClipSize = 10
SWEP.Primary.DefaultClip = 10
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "rifleammo"

SWEP.MuzzleFlashEffect = "muzzleflash_ak47"
SWEP.NoMuzzleFixUpVM = true
SWEP.MuzzleAlways = false

SWEP.IronSightsPos = Vector(-2.11, -2.652, 1.5)
SWEP.IronSightsAng = Vector(0, 0, 0)

SWEP.CompM4Pos = Vector(-2.12, -1, 0.78)
SWEP.CompM4Ang = Vector(0, 0, 0)

SWEP.EoTechPos = Vector(-2.12, -4, 0.48)
SWEP.EoTechAng = Vector(0, 0, 0)

SWEP.PSO1Pos = Vector(-1.898, -3.65, 0.807)
SWEP.PSO1Ang = Vector(0, 0, 0)

SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(-11.869, 17.129, -16.056)

local fpos = Vector(1, -2, -2.5)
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

