-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_cg_snowball_blaster/shared.lua
SWEP.PrintName = "Snowball Blaster"
SWEP.Author = "Cloud Gaming"
SWEP.Contact = ""
SWEP.Purpose = ""
SWEP.Instructions = "Left click: spray snowballs. R: refill the hopper."
SWEP.Category = "Christmas"

SWEP.Spawnable = true
SWEP.AdminSpawnable = false

SWEP.ViewModel = Model("models/cg/snowball_blaster/v_snowball_blaster.mdl")
SWEP.WorldModel = Model("models/cg/snowball_blaster/w_snowball_blaster.mdl")
SWEP.ViewModelFOV = 66
SWEP.UseHands = true
SWEP.HoldType = "ar2"

SWEP.Primary.ClipSize = 100
SWEP.Primary.DefaultClip = 100
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.FireDelay = 1 / 12
SWEP.DeployDelay = 0.7
SWEP.RefillTime = 2.5
SWEP.RefillFullTime = 1.6
SWEP.PourStart = 1.02
SWEP.PourEnd = 1.52
SWEP.SnowballsPerSlice = 5
SWEP.GaugeSweep = 270
SWEP.PaddleStep = 40
SWEP.Snowball = {Speed = 2200, OwnerSpeedShare = 0.5, Gravity = 210, Spread = 1.2, Life = 2, HullSize = 1.5, PushSpeed = 50, PushMax = 150}
SWEP.Splat = {Max = 6, Life = 1.5, SoundGap = 0.1, MinSize = 0.32, MaxSize = 0.42, Slide = 0.03}
SWEP.SplatDecal = "CGSnowballBlasterSplat"

game.AddDecal(SWEP.SplatDecal, "cg/snowball_blaster/sbb_splat")

local RATTLES = {"cg/snowball_blaster/sbb_rattle_1.wav", "cg/snowball_blaster/sbb_rattle_2.wav", "cg/snowball_blaster/sbb_rattle_3.wav"}
local bodygroupCache = {}

local function AddSound(name, files, volume, level, channel, pitch)
	sound.Add({name = name, channel = channel || CHAN_AUTO, volume = volume, level = level, pitch = pitch || {95, 105}, sound = files})
end

AddSound("SnowballBlaster.Fire", {"cg/snowball_blaster/sbb_fire_1.wav", "cg/snowball_blaster/sbb_fire_2.wav", "cg/snowball_blaster/sbb_fire_3.wav"}, 0.75, 75, CHAN_WEAPON)
AddSound("SnowballBlaster.ShotRattle", RATTLES, 0.25, 60)
AddSound("SnowballBlaster.Rattle", RATTLES, 0.6, 60)
AddSound("SnowballBlaster.Draw", "cg/snowball/draw_rustle.wav", 0.7, 60)
AddSound("SnowballBlaster.Latch", "cg/snowball_blaster/sbb_latch.wav", 0.85, 60)
AddSound("SnowballBlaster.LidOpen", "cg/snowball_blaster/sbb_lid_open.wav", 0.9, 60)
AddSound("SnowballBlaster.Pod", {"cg/snowball_blaster/sbb_pod.wav", "cg/snowball/scoop.wav"}, 0.65, 60)
AddSound("SnowballBlaster.Pour", "cg/snowball_blaster/sbb_pour.wav", 0.8, 60)
AddSound("SnowballBlaster.Toss", "cg/snowball/toss_swish.wav", 0.6, 60)
AddSound("SnowballBlaster.LidClose", "cg/snowball_blaster/sbb_lid_close.wav", 1, 60)
AddSound("SnowballBlaster.RackBack", "cg/snowball_blaster/sbb_latch.wav", 0.85, 60, CHAN_AUTO, {85, 92})
AddSound("SnowballBlaster.RackForward", "cg/snowball_blaster/sbb_lid_close.wav", 0.9, 60, CHAN_AUTO, {108, 115})
AddSound("SnowballBlaster.Jam", "cg/snowball_blaster/sbb_pod.wav", 0.8, 60)
AddSound("SnowballBlaster.Slap", "cg/snowball_blaster/sbb_lid_close.wav", 1, 60, CHAN_AUTO, {88, 95})
AddSound("SnowballBlaster.Knock", {"cg/snowball_blaster/sbb_tap_1.wav", "cg/snowball_blaster/sbb_tap_2.wav"}, 0.9, 60)
AddSound("SnowballBlaster.Empty", "weapons/clipempty_rifle.wav", 0.7, 60)

function SWEP.FlightPos(origin, velocity, gravity, age)
	return origin + velocity * age - Vector(0, 0, gravity * age * age / 2)
end

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "RefillStart")
	self:NetworkVar("Float", 1, "IdleTime")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PlayAnim(act)
	self:SendWeaponAnim(act)
	local viewModel = self:GetOwner():GetViewModel()
	if IsValid(viewModel) then
		self:SetIdleTime(CurTime() + viewModel:SequenceDuration())
	end
end

function SWEP:HopperGroups(entity)
	local model = entity:GetModel()
	local groups = bodygroupCache[model]
	if groups then return groups end
	groups = {}
	for slice = 1, self.Primary.ClipSize / self.SnowballsPerSlice do
		groups[slice] = entity:FindBodygroupByName(string.format("balls%02d", slice))
	end
	bodygroupCache[model] = groups
	return groups
end

function SWEP:UpdateHopperBodygroups(entity, slices)
	for slice, group in ipairs(self:HopperGroups(entity)) do
		if group >= 0 then
			entity:SetBodygroup(group, slice <= slices && 0 || 1)
		end
	end
end

function SWEP:PouredFraction()
	local refillStart = self:GetRefillStart()
	if refillStart <= 0 then return 0 end
	return math.Clamp((CurTime() - refillStart - self.PourStart) / (self.PourEnd - self.PourStart), 0, 1)
end

function SWEP:ShownSnowballs()
	local left = self:Clip1()
	return left + (self.Primary.ClipSize - left) * self:PouredFraction()
end

function SWEP:ShownSlices()
	return math.ceil(self:ShownSnowballs() / self.SnowballsPerSlice)
end

function SWEP:SprayDirection(aim)
	local angles = aim:Angle()
	local radius = math.tan(math.rad(self.Snowball.Spread)) * math.sqrt(util.SharedRandom("SnowballBlaster.Radius", 0, 1))
	local turn = util.SharedRandom("SnowballBlaster.Turn", 0, math.pi * 2)
	return (aim + angles:Right() * (math.cos(turn) * radius) + angles:Up() * (math.sin(turn) * radius)):GetNormalized()
end

function SWEP:ShotVelocity()
	local owner = self:GetOwner()
	return self:SprayDirection(owner:GetAimVector()) * self.Snowball.Speed + owner:GetVelocity() * self.Snowball.OwnerSpeedShare
end

function SWEP:ScheduleNextShot()
	local now = CurTime()
	local previous = self:GetNextPrimaryFire()
	local start = now - previous < engine.TickInterval() && previous || now
	self:SetNextPrimaryFire(start + self.FireDelay)
end

function SWEP:ShotEffect(origin, velocity)
	local data = EffectData()
	data:SetEntity(self)
	data:SetOrigin(origin)
	data:SetStart(velocity)
	util.Effect("cg_snowball_blaster_shot", data)
end

function SWEP:AdvancePaddle()
	self.PaddleTurn = ((self.PaddleTurn || 0) + self.PaddleStep) % 360
end

function SWEP:PrimaryAttack()
	if self:Clip1() <= 0 then
		self:EmptyClick()
		return
	end
	self:ScheduleNextShot()
	self:TakePrimaryAmmo(1)
	self:PlayAnim(ACT_VM_PRIMARYATTACK)
	local owner = self:GetOwner()
	owner:SetAnimation(PLAYER_ATTACK1)
	local origin, velocity = owner:GetShootPos(), self:ShotVelocity()
	if IsFirstTimePredicted() then
		self:EmitSound("SnowballBlaster.Fire")
		self:EmitSound("SnowballBlaster.ShotRattle")
		self:ShotEffect(origin, velocity)
		self:AdvancePaddle()
	end
	if SERVER then
		self:LaunchSnowball(origin, velocity)
	end
end

function SWEP:EmptyClick()
	if IsFirstTimePredicted() then
		self:EmitSound("SnowballBlaster.Empty")
	end
	self:Reload()
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
	if self:GetRefillStart() > 0 || self:GetNextPrimaryFire() > CurTime() then return end
	if self:Clip1() >= self.Primary.ClipSize then
		self:Inspect()
		return
	end
	self:PlayAnim(ACT_VM_RELOAD)
	self:GetOwner():SetAnimation(PLAYER_RELOAD)
	self:SetRefillStart(CurTime())
	self:SetNextPrimaryFire(CurTime() + self.RefillTime)
end

function SWEP:Inspect()
	if !self:GetOwner():KeyPressed(IN_RELOAD) then return end
	self:PlayAnim(ACT_VM_FIDGET)
end

function SWEP:FinishRefill()
	local refillStart = self:GetRefillStart()
	if refillStart <= 0 || CurTime() < refillStart + self.RefillFullTime then return end
	self:SetRefillStart(0)
	self:SetClip1(self.Primary.ClipSize)
end

function SWEP:ReturnToIdle()
	local viewModel = self:GetOwner():GetViewModel()
	if !IsValid(viewModel) || self:GetIdleTime() > CurTime() then return end
	if viewModel:GetSequenceActivity(viewModel:GetSequence()) != ACT_VM_IDLE then
		self:PlayAnim(ACT_VM_IDLE)
	end
end

function SWEP:Think()
	self:FinishRefill()
	if SERVER then
		self:SyncWorldBodygroups()
	end
	self:ReturnToIdle()
end

function SWEP:Deploy()
	self:SetRefillStart(0)
	self:PlayAnim(ACT_VM_DRAW)
	self:SetNextPrimaryFire(CurTime() + self.DeployDelay)
	return true
end

function SWEP:Holster()
	self:SetRefillStart(0)
	return true
end

