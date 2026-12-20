-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_rocket_jumper/shared.lua
SWEP.PrintName = "Rocket Jumper"
SWEP.Author = "Cloud Gaming"
SWEP.Contact = ""
SWEP.Purpose = ""
SWEP.Instructions = "Left click: fire a rocket. R: swap the pack."
SWEP.Category = "Roast's SWEPs"

SWEP.Spawnable = true
SWEP.AdminSpawnable = false

SWEP.ViewModel = Model("models/cg/rocket_jumper/v_rocket_jumper.mdl")
SWEP.WorldModel = Model("models/cg/rocket_jumper/w_rocket_jumper.mdl")
SWEP.ViewModelFOV = 62
SWEP.UseHands = true
SWEP.HoldType = "rpg"

SWEP.Primary.ClipSize = 4
SWEP.Primary.DefaultClip = 4
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.FireDelay = 0.8
SWEP.DeployDelay = 0.6
SWEP.ReloadTime = 2.6
SWEP.ReloadSwapTime = 1.2
SWEP.Rocket = {Speed = 1100, Life = 5, Radius = 120, FullPushRange = 40, PushSpeed = 650, GroundLift = 250, MaxSpeed = 1400, Damage = 1}

local FireSound = Sound("cg/rocket_jumper/rj_fire.wav")
local bodygroupCache = {}

sound.Add({name = "RocketJumper.Draw", channel = CHAN_ITEM, volume = 0.7, level = 60, sound = "weapons/m4a1/m4a1_deploy.wav"})
sound.Add({name = "RocketJumper.LatchOpen", channel = CHAN_ITEM, volume = 0.8, level = 60, sound = "weapons/m249/m249_coverup.wav"})
sound.Add({name = "RocketJumper.PackOff", channel = CHAN_ITEM, volume = 0.8, level = 60, sound = "weapons/m249/m249_boxout.wav"})
sound.Add({name = "RocketJumper.PackOn", channel = CHAN_ITEM, volume = 0.9, level = 60, sound = "weapons/m249/m249_boxin.wav"})
sound.Add({name = "RocketJumper.LatchClose", channel = CHAN_ITEM, volume = 0.8, level = 60, sound = "weapons/m249/m249_coverdown.wav"})

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "ReloadSwap")
	self:NetworkVar("Float", 1, "IdleTime")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PlayAnim(act)
	self:SendWeaponAnim(act)
	local viewModel = self.Owner:GetViewModel()
	if IsValid(viewModel) then
		self:SetIdleTime(CurTime() + viewModel:SequenceDuration())
	end
end

function SWEP:UpdatePackBodygroups(ent)
	local model = ent:GetModel()
	local groups = bodygroupCache[model]
	if !groups then
		groups = {}
		for tube = 1, self.Primary.ClipSize do
			groups[tube] = ent:FindBodygroupByName("tube" .. tube)
		end
		bodygroupCache[model] = groups
	end
	local spent = self.Primary.ClipSize - self:Clip1()
	for tube, group in ipairs(groups) do
		if group >= 0 then
			ent:SetBodygroup(group, tube <= spent && 1 || 0)
		end
	end
end

function SWEP:FireEffect(tube)
	local data = EffectData()
	data:SetEntity(self)
	data:SetAttachment(tube)
	util.Effect("rocket_jumper_fire", data)
end

function SWEP:DropPackEffect()
	local owner = self.Owner
	local facing = Angle(0, owner:EyeAngles().y, 0)
	local data = EffectData()
	data:SetOrigin(owner:GetPos() + facing:Up() * 50 + facing:Right() * 10)
	data:SetAngles(facing)
	data:SetStart(owner:GetVelocity() + facing:Right() * 90 + facing:Up() * 40)
	util.Effect("rocket_jumper_pack", data)
end

function SWEP:PrimaryAttack()
	if self:Clip1() <= 0 then
		self:Reload()
		return
	end
	local tube = self.Primary.ClipSize - self:Clip1() + 1
	self:SetNextPrimaryFire(CurTime() + self.FireDelay)
	self:TakePrimaryAmmo(1)
	self:PlayAnim(ACT_VM_PRIMARYATTACK)
	self.Owner:SetAnimation(PLAYER_ATTACK1)
	if IsFirstTimePredicted() then
		self:EmitSound(FireSound, 85, math.random(97, 103), 0.8, CHAN_WEAPON)
		self:FireEffect(tube)
	end
	if SERVER then
		self:FireRocket(tube)
	end
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
	if self:GetReloadSwap() > 0 || self:GetNextPrimaryFire() > CurTime() then return end
	if self:Clip1() >= self.Primary.ClipSize then
		self:Inspect()
		return
	end
	self:PlayAnim(ACT_VM_RELOAD)
	self.Owner:SetAnimation(PLAYER_RELOAD)
	self:SetReloadSwap(CurTime() + self.ReloadSwapTime)
	self:SetNextPrimaryFire(CurTime() + self.ReloadTime)
end

function SWEP:Inspect()
	local viewModel = self.Owner:GetViewModel()
	if !IsValid(viewModel) || viewModel:GetSequenceActivity(viewModel:GetSequence()) == ACT_VM_FIDGET then return end
	self:PlayAnim(ACT_VM_FIDGET)
end

function SWEP:FinishPackSwap()
	local swap = self:GetReloadSwap()
	if swap <= 0 || CurTime() < swap then return end
	self:SetReloadSwap(0)
	self:SetClip1(self.Primary.ClipSize)
	if IsFirstTimePredicted() then
		self:DropPackEffect()
	end
end

function SWEP:ReturnToIdle()
	local viewModel = self.Owner:GetViewModel()
	if !IsValid(viewModel) || self:GetIdleTime() > CurTime() then return end
	if viewModel:GetSequenceActivity(viewModel:GetSequence()) != ACT_VM_IDLE then
		self:PlayAnim(ACT_VM_IDLE)
	end
end

function SWEP:Think()
	self:FinishPackSwap()
	if SERVER then
		self:SyncWorldBodygroups()
	end
	self:ReturnToIdle()
end

function SWEP:Deploy()
	self:SetReloadSwap(0)
	self:PlayAnim(ACT_VM_DRAW)
	self:SetNextPrimaryFire(CurTime() + self.DeployDelay)
	return true
end

function SWEP:Holster()
	self:SetReloadSwap(0)
	return true
end

