-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nx_tow_rope/shared.lua
SWEP.Base = "weapon_base"
SWEP.PrintName = CLIENT and DarkRP.getPhrase("tow_rope_name") or "Tow Rope"
SWEP.Category = "NxRP"
SWEP.Spawnable = false
SWEP.Slot = 1
SWEP.SlotPos = 11
SWEP.ViewModel = "models/nxserv/tow_rope/v_coiled_strap.mdl"
SWEP.ViewModelFOV = 84
SWEP.NXWeaponShakeScale = .6
SWEP.BobScale = 0
SWEP.SwayScale = 0
SWEP.UseHands = true
SWEP.WorldModel = "models/nxserv/tow_rope/w_recovery_strap.mdl"
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.HoldType = "slam"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + .4)
	if SERVER then self:AttachTowRope() end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + .4)
	if SERVER then self:DetachTowRope() end
end

if not CLIENT then return end

SWEP.HUDControls = {
	{"+attack", "tow_rope_attach_control"},
	{"+attack2", "tow_rope_detach_control"},
}

function SWEP:DrawHUD()
	DarkRP.drawWeaponControls(self)
end

