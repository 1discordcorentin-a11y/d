-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/medic_syringe_wep/shared.lua
SWEP.PrintName = "Medic Syringe"
SWEP.Author = "Cloud Gaming"
SWEP.Contact = ""
SWEP.Purpose = "Heals you to 100 health."
SWEP.Instructions = "Left click: inject yourself to heal to 100 health. Ready again 60 seconds after each shot."
SWEP.Category = "DarkRP (Utility)"
SWEP.Slot = 4
SWEP.SlotPos = 4
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModel = Model("models/cg/medic/c_medic_syringe.mdl")
SWEP.WorldModel = Model("models/pg_props/pg_stargate/pg_shot.mdl")
SWEP.ViewModelFOV = 66
SWEP.UseHands = true
SWEP.HoldType = "slam"
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.HealTo = 100
SWEP.InjectDelay = 1.6
SWEP.Cooldown = 60
SWEP.Cues = {
	{0.6, "weapons/ak47/ak47_clipout.wav", 40, 170},
	{1.5, "weapons/slam/mine_mode.wav", 75, 100}
}

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "InjectAt")
	self:NetworkVar("Float", 1, "ReadyAt")
	self:NetworkVar("Float", 2, "IdleTime")
	self:NetworkVar("Bool", 0, "Redraw")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:CooldownLeft()
	return math.max(self:GetReadyAt() - CurTime(), 0)
end

function SWEP:PlayAnim(act)
	self:SendWeaponAnim(act)
	local viewModel = self:GetOwner():GetViewModel()
	if IsValid(viewModel) then
		self:SetIdleTime(CurTime() + viewModel:SequenceDuration())
	end
end

function SWEP:Deploy()
	self:SetInjectAt(0)
	self:SetRedraw(false)
	self:PlayAnim(ACT_VM_DRAW)
	return true
end

function SWEP:Holster()
	self:SetInjectAt(0)
	return true
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)
	if self:GetInjectAt() > 0 then return end
	if self:CooldownLeft() > 0 then
		if SERVER then
			self:Notify("Medic Syringe ready in " .. string.FormattedTime(math.ceil(self:CooldownLeft()), "%i:%02i"))
		end
		return
	end
	local owner = self:GetOwner()
	if owner:Health() >= self.HealTo then
		if SERVER then
			self:Notify("You're already at full health.")
		end
		return
	end
	self:SetInjectAt(CurTime() + self.InjectDelay)
	self:SetRedraw(true)
	self:PlayAnim(ACT_VM_PRIMARYATTACK)
	owner:SetAnimation(PLAYER_ATTACK1)
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

function SWEP:PlayCues(now)
	local injectAt = self:GetInjectAt()
	if injectAt <= 0 || (CLIENT && !IsFirstTimePredicted()) then return end
	if !self.CueInjectAt || math.abs(self.CueInjectAt - injectAt) > 0.01 then
		self.CueInjectAt, self.CueIndex = injectAt, 1
	end
	local cue = self.Cues[self.CueIndex]
	if cue && now >= injectAt - self.InjectDelay + cue[1] then
		self.CueIndex = self.CueIndex + 1
		self:EmitSound(cue[2], cue[3], cue[4])
	end
end

function SWEP:Think()
	local now = CurTime()
	self:PlayCues(now)
	if SERVER then
		self:ServerThink(now)
	end
	if self:GetIdleTime() > 0 && now >= self:GetIdleTime() then
		self:SetIdleTime(0)
		if self:GetRedraw() then
			self:SetRedraw(false)
			self:PlayAnim(ACT_VM_DRAW)
		else
			self:SendWeaponAnim(ACT_VM_IDLE)
		end
	end
end

