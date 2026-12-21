-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_bizon.lua
AddCSLuaFile()

SWEP.Base = "nxw_base"
SWEP.PrintName = "PP-19 Bizon"
SWEP.Slot = 3

SWEP.Category  = "Blue (Weapons NXW)"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.UseHands = true
SWEP.AimPositionScale = 1.440018
SWEP.ViewModel = Model("models/weapons/view/smgs/bizon_nxw.mdl")
SWEP.WorldModel = Model("models/weapons/w_smg_biz.mdl")

SWEP.SupportedAttachments = {"suppressor", "compm4"}
SWEP.AttachmentBGs = {["suppressor"] = {bg = 2, sbg = 1},
["compm4"] = {bg = 3, sbg = 1}}

SWEP.FireSound = Sound("FAS2_PP19")
SWEP.FireSound_Suppressed = Sound("FAS2_PP19_S")
SWEP.EmptySound = Sound("weapons/empty_submachineguns.wav")

SWEP.Primary.Damage = 6
SWEP.Primary.DamageMin = 6
SWEP.Primary.NumShots = 1
SWEP.Primary.Delay = 1/16

SWEP.FalloffBegin = 629
SWEP.FalloffEnd = 2099
SWEP.TerminationDistance = 8192

SWEP.Recoil = 1.0
SWEP.HorizRecoil = {-1.5, 1.5}
SWEP.FirstShotRecoilMul = 1

SWEP.ConeStayHip = 0.02
SWEP.ConeStayAim = 0.01
SWEP.ConeMoveHip = 0.03
SWEP.ConeMoveAim = 0.01
SWEP.ConeIncrease = 0.0012
SWEP.ConeRecoverySpeed = 0.3

SWEP.Primary.ClipSize = 60
SWEP.Primary.DefaultClip = 60
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "pistolammo"

SWEP.MuzzleFlashEffect = "muzzleflash_smg"
SWEP.NoMuzzleFixUpVM = true
SWEP.MuzzleAlways = true

SWEP.IronSightsPos = Vector(-1.742, -2, 0.386)
SWEP.IronSightsAng = Vector(0, 0, 0)

SWEP.CompM4Pos = Vector(-1.742, 0, -0.33)
SWEP.CompM4Ang = Vector(0, 0, 0)

SWEP.RunSightsPos = Vector(0, 0, 0)
SWEP.RunSightsAng = Vector(-11.869, 17.129, -16.056)

local fpos = Vector(0, -6, -1.25)
local fang = Vector(0, 0, 180)
SWEP.Offset = {
	Pos = {
		Up = -fpos.z,
		Right = fpos.x,
		Forward = fpos.y,
	},
	Ang = {
		Up = fang.y,
		Right = fang.x,
		Forward = fang.z,
	},
	Scale = 1
}

