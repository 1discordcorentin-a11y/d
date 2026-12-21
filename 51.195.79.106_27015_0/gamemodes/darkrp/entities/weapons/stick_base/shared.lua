-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/stick_base/shared.lua
AddCSLuaFile()

if CLIENT then
	SWEP.DrawAmmo = false
	SWEP.DrawCrosshair = false
end

SWEP.Author = "DarkRP Developers"
SWEP.Contact = ""
SWEP.Purpose = ""
SWEP.IconLetter = ""

SWEP.ViewModelFOV = 54
SWEP.ViewModelFlip = false
SWEP.AnimPrefix = "stunstick"

SWEP.AdminOnly = true

SWEP.ViewModel = Model("models/weapons/c_stunstick.mdl")
SWEP.WorldModel = Model("models/weapons/w_stunbaton.mdl")
SWEP.UseHands = true

SWEP.Sound = Sound("weapons/stunstick/stunstick_swing1.wav")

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

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "SeqIdling")
	self:NetworkVar("Float", 0, "SeqIdleTime")
	self:NetworkVar("Float", 1, "HoldTypeChangeTime")
end

function SWEP:Deploy()
	local vm = self:GetOwner():GetViewModel()
	if not IsValid(vm) then return true end
	vm:SendViewModelMatchingSequence(vm:LookupSequence("idle01"))
	return true
end

function SWEP:ResetStick(force)
	if game.SinglePlayer() then force = true end
	if not IsValid(self:GetOwner()) or (not force and (not IsValid(self:GetOwner():GetActiveWeapon()) or self:GetOwner():GetActiveWeapon():GetClass() ~= self:GetClass())) then return end
	self:SetSeqIdling(false)
	self:SetSeqIdleTime(0)
	self:SetHoldTypeChangeTime(0)
end

function SWEP:Holster()
	self:ResetStick(false)
	return true
end

function SWEP:OnRemove()
	self:ResetStick(true)
end

function SWEP:Think()
	if self:GetSeqIdling() then
		self:SetSeqIdling(false)

		if not IsValid(self:GetOwner()) then return end
		self:GetOwner():SetAnimation(PLAYER_ATTACK1)
		self:EmitSound(self.Sound)

		local vm = self:GetOwner():GetViewModel()
		if not IsValid(vm) then return end
		vm:SendViewModelMatchingSequence(vm:LookupSequence("hitcenter3"))
		vm:SetPlaybackRate(1)
		local duration = vm:SequenceDuration() / vm:GetPlaybackRate() -- 0.5
		local time = CurTime() + 0.5
		self:SetSeqIdleTime(time)
		self:SetNextPrimaryFire(time)
	end
	if self:GetSeqIdleTime() ~= 0 and CurTime() >= self:GetSeqIdleTime() then
		self:SetSeqIdleTime(0)

		if not IsValid(self:GetOwner()) then return end
		local vm = self:GetOwner():GetViewModel()
		if not IsValid(vm) then return end
		vm:SendViewModelMatchingSequence(vm:LookupSequence("idle01"))
	end
	if self:GetHoldTypeChangeTime() ~= 0 and CurTime() >= self:GetHoldTypeChangeTime() then
		self:SetHoldTypeChangeTime(0)
		self:SetHoldType("normal")
	end
end

function SWEP:PrimaryAttack()
	self:SetHoldType("melee")
	self:SetHoldTypeChangeTime(CurTime() + 0.3)

	self:SetNextPrimaryFire(CurTime() + 0.51) -- Actual delay is set later.

	local vm = self:GetOwner():GetViewModel()
	if IsValid(vm) then
		vm:SendViewModelMatchingSequence(vm:LookupSequence("idle01"))
		self:SetSeqIdling(true)
	end
end

function SWEP:SecondaryAttack()
	-- Do nothing
end

function SWEP:Reload()
	-- Do nothing
end

