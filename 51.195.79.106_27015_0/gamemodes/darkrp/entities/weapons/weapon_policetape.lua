-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/weapon_policetape.lua
if SERVER then AddCSLuaFile() end

SWEP.Base = "weapon_base"
SWEP.PrintName = CLIENT and DarkRP.getPhrase("policetape_name") or "Police Tape"
SWEP.Author = "asummonster"
SWEP.Category = "NxRP"
SWEP.Spawnable = false
SWEP.Slot = 1
SWEP.SlotPos = 10
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.UseHands = true
SWEP.ViewModel = "models/asummonster/policetape/c_policetape.mdl"
SWEP.WorldModel = "models/asummonster/policetape/w_policetape.mdl"
SWEP.ViewModelFOV = 62
SWEP.HoldType = "pistol"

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
	self.TapePoints = {}
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
	self:SetNextPrimaryFire(CurTime() + .4)
	self:SetNextSecondaryFire(CurTime() + .4)
	if SERVER then self.lastTapeOwner = self:GetOwner() end
	return true
end

function SWEP:Points()
	if SERVER then return self.TapePoints end
	return DarkRP.PoliceTape.LocalBuild or {}
end

local function feedback(wep, act, soundName, gesture)
	wep:SendWeaponAnim(act)
	if gesture then wep:GetOwner():SetAnimation(gesture) end
	if IsFirstTimePredicted() then wep:EmitSound(soundName) end
end

function SWEP:PrimaryAttack()
	local pl, tape = self:GetOwner(), DarkRP.PoliceTape
	if not IsValid(pl) then return end
	self:SetNextPrimaryFire(CurTime() + .3)
	if SERVER then
		if not tape.SV_AddPoint(self, pl) then return end
	elseif not tape.TryPoint(pl, self:Points()) then
		return
	end
	feedback(self, ACT_VM_PRIMARYATTACK, "PoliceTape.Place", PLAYER_ATTACK1)
end

function SWEP:SecondaryAttack()
	local pl = self:GetOwner()
	if not IsValid(pl) then return end
	self:SetNextSecondaryFire(CurTime() + .25)
	if #self:Points() == 0 then return end
	if SERVER and not DarkRP.PoliceTape.SV_Secondary(self, pl) then return end
	feedback(self, ACT_VM_SECONDARYATTACK, "PoliceTape.Undo")
end

function SWEP:Reload()
	local pl = self:GetOwner()
	if not IsValid(pl) or not pl:KeyPressed(IN_RELOAD) then return end
	if CurTime() < (self.nextFinish or 0) then return end
	self.nextFinish = CurTime() + .6
	if SERVER then
		if not DarkRP.PoliceTape.SV_Finish(self, pl) then return end
	elseif #self:Points() < 2 then
		return
	end
	feedback(self, ACT_VM_RELOAD, "PoliceTape.Finish", PLAYER_RELOAD)
end

local function cancel(wep)
	if SERVER then DarkRP.PoliceTape.SV_Cancel(wep, wep.lastTapeOwner or wep:GetOwner()) end
end

function SWEP:Holster()
	cancel(self)
	return true
end

SWEP.OnDrop = cancel
SWEP.OnRemove = cancel

function SWEP:OwnerChanged()
	cancel(self)
	self.lastTapeOwner = self:GetOwner()
end

if CLIENT then
	function SWEP:DrawHUD()
		DarkRP.PoliceTape.DrawWeaponHUD(self)
	end
end

