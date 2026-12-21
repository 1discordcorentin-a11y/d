-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_mac11.lua
AddCSLuaFile()

SWEP.Base = "nxw_base"
SWEP.PrintName = "MAC-11"
SWEP.Slot = 2

SWEP.Category  = "Blue (Weapons NXW)"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.UseHands = true
SWEP.AimPositionScale = 1.440018
SWEP.ViewModel = Model("models/weapons/view/smgs/mac11_nxw.mdl")
SWEP.WorldModel = Model("models/weapons/w_mac11.mdl")

SWEP.SupportedAttachments = {"suppressor"}
SWEP.AttachmentBGs = {["suppressor"] = {bg = 2, sbg = 1}}

SWEP.FireSound = Sound("FAS2_MAC11")
SWEP.FireSound_Suppressed = Sound("FAS2_MAC11_S")
SWEP.EmptySound = Sound("weapons/empty_submachineguns.wav")

SWEP.HipHoldType = "pistol"
SWEP.IronHoldType = "revolver"
SWEP.ReloadHoldType = "pistol"
SWEP.PassiveHoldType = "normal"

SWEP.Primary.Damage = 6
SWEP.Primary.DamageMin = 4
SWEP.Primary.NumShots = 1
SWEP.Primary.Delay = 1/16

SWEP.FalloffBegin = 314
SWEP.FalloffEnd = 2414*0.5
SWEP.TerminationDistance = 8192

SWEP.Recoil = 1.2
SWEP.HorizRecoil = {-1.5, 1.5}
SWEP.FirstShotRecoilMul = 1.0

SWEP.ConeStayHip = 0.03
SWEP.ConeStayAim = 0.016
SWEP.ConeMoveHip = 0.04
SWEP.ConeMoveAim = 0.016
SWEP.ConeIncrease = 0.004
SWEP.ConeRecoverySpeed = 0.3

SWEP.Primary.ClipSize = 32
SWEP.Primary.DefaultClip = 32
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "pistolammo"

SWEP.MuzzleFlashEffect = "muzzleflash_smg"
SWEP.NoMuzzleFixUpVM = true
SWEP.MuzzleAlways = true
SWEP.IronSightPunchMul = 0.7
SWEP.IronFOV = 0

SWEP.IronSightsPos = Vector(-2.031, -5.177, 0.294)
SWEP.IronSightsAng = Vector(2.391, 0, 0)

SWEP.RunSightsPos = Vector(0, -2, 2.5)
SWEP.RunSightsAng = Vector(-30.433, 0, 0)

local fpos = Vector(1, -3, 0)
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

