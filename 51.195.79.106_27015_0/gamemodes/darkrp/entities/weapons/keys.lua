-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/keys.lua
AddCSLuaFile()

if CLIENT then
	SWEP.PrintName = DarkRP.getPhrase("keys")
	SWEP.Slot = 1
	SWEP.SlotPos = 1
	SWEP.DrawAmmo = false
	SWEP.DrawCrosshair = false
end

SWEP.Instructions = ""

SWEP.WorldModel	= ""

SWEP.ViewModelFOV = 62
SWEP.ViewModelFlip = false
SWEP.AnimPrefix	 = "rpg"

SWEP.UseHands = true

SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Category = "Blue (Utility)"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

function SWEP:Initialize()
	self:SetHoldType("normal")
end

function SWEP:Deploy()
	if CLIENT or not IsValid(self:GetOwner()) then return true end
	self:GetOwner():DrawWorldModel(false)
	return true
end

function SWEP:Holster()
	return true
end

function SWEP:PreDrawViewModel()
	return true
end

local function lookingAtLockable(ply, ent)
	if not ent:IsValid() then
		return false
	end

	if ent:isDoorBroken() then return false end

	local eyepos = ply:EyePos()

	if ent:isKeysOwnable() and not ent:getKeysNonOwnable() then
		if ent:isDoor() and eyepos:Distance(ent:NearestPoint(eyepos)) < 65 then
			return true
		end

		if ent:IsVehicle() and eyepos:Distance(ent:NearestPoint(eyepos)) < 100 then
			return true
		end
	end

	if ent:GetClass() == "fading_door" and eyepos:Distance(ent:NearestPoint(eyepos)) < 65 then
		return true
	end

	return false
end

local function doKnock(ply, sound)
	ply:EmitSound(sound, 100, math.random(90, 110))
	ply:DoAnimationEvent(ACT_HL2MP_GESTURE_RANGE_ATTACK_FIST)
end

function SWEP:PrimaryAttack()
	local trace = self:GetOwner():GetEyeTrace()

	if not lookingAtLockable(self:GetOwner(), trace.Entity) then return end

	self:SetNextPrimaryFire(CurTime() + 0.3)

	if CLIENT then return end

	if self:GetOwner():canKeysLock(trace.Entity) then
		trace.Entity:keysLock() -- Lock the door immediately so it won't annoy people
		trace.Entity:keysEffect(self:GetOwner())
	elseif trace.Entity:IsVehicle() then
		DarkRP.notify(self:GetOwner(), 1, 3, DarkRP.getPhrase("do_not_own_ent"))
	else
		doKnock(self:GetOwner(), "physics/wood/wood_crate_impact_hard2.wav")
	end
end

function SWEP:SecondaryAttack()
	local trace = self:GetOwner():GetEyeTrace()

	if not lookingAtLockable(self:GetOwner(), trace.Entity) then return end

	self:SetNextSecondaryFire(CurTime() + 0.3)

	if CLIENT then return end

	if self:GetOwner():canKeysUnlock(trace.Entity) then
		trace.Entity:keysUnLock() -- Unlock the door immediately so it won't annoy people
		trace.Entity:keysEffect(self:GetOwner())
	elseif trace.Entity:IsVehicle() then
		DarkRP.notify(self:GetOwner(), 1, 3, DarkRP.getPhrase("do_not_own_ent"))
	else
		doKnock(self:GetOwner(), "physics/wood/wood_crate_impact_hard3.wav")
	end
end

SWEP.HUDControls = {
	{"+attack", "lock"},
	{"+attack2", "unlock"}
}

function SWEP:DrawHUD()
	DarkRP.drawWeaponControls(self)
end

