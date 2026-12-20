-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_cg_snowball.lua
AddCSLuaFile()

SWEP.PrintName = "Snowball"
SWEP.Author = "Cloud Gaming"
SWEP.Instructions = "Left click - Throw | Reload - Toss it"
SWEP.Category = "Christmas"
SWEP.Base = "weapon_base"
SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.HoldType = "grenade"
SWEP.ViewModelFOV = 65
SWEP.ViewModelFlip = false
SWEP.UseHands = true
SWEP.ViewModel = "models/cg/snowball/v_snowball.mdl"
SWEP.WorldModel = "models/cg/snowball/snowball.mdl"

SWEP.Weight = 1
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Slot = 4
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local THROW_TIME = 38 / 30
local RELEASE_TIME = 0.365
local NEW_BALL_TIME = 0.71
local DRAW_READY_TIME = 0.9
local TOSS_TIME = 21 / 30
local THROW_SPEED = 1500
local THROW_SPIN = 600
local OWNER_VELOCITY_SHARE = 0.5
local SPAWN_FORWARD, SPAWN_RIGHT, SPAWN_DOWN = 16, 4, 3
local BALL_HULL = Vector(2, 2, 2)
local THROW_PUNCH = Angle(-1.5, 0.8, 0)
local HAND_OFFSET = Vector(3.55, -2.87, 0.05)
local BALL_BODYGROUP = 0

local function AddSound(name, files, volume, level, pitch)
	sound.Add({name = name, channel = CHAN_AUTO, volume = volume, level = level, pitch = pitch, sound = files})
end

AddSound("CGSnowball.Rustle", "cg/snowball/draw_rustle.wav", 0.6, 60, {95, 105})
AddSound("CGSnowball.Settle", "cg/snowball/settle_crunch.wav", 0.7, 60, {95, 105})
AddSound("CGSnowball.Pack", {"cg/snowball/pack_1.wav", "cg/snowball/pack_2.wav"}, 0.9, 60, {95, 105})
AddSound("CGSnowball.Crumb", {"cg/snowball/chunk_a.wav", "cg/snowball/chunk_b.wav", "cg/snowball/chunk_c.wav"}, 0.25, 60, {140, 170})
AddSound("CGSnowball.Toss", "cg/snowball/toss_swish.wav", 0.6, 60, {95, 105})
AddSound("CGSnowball.Catch", "cg/snowball/catch.wav", 0.9, 60, {95, 105})
AddSound("CGSnowball.Windup", "cg/snowball/windup_rustle.wav", 0.7, 60, {95, 105})
AddSound("CGSnowball.Whoosh", "cg/snowball/throw_whoosh.wav", 0.75, 60, {95, 105})
AddSound("CGSnowball.Scoop", "cg/snowball/scoop.wav", 0.9, 60, {95, 105})
AddSound("CGSnowball.Throw", "cg/snowball/throw_whoosh.wav", 0.8, 70, {95, 105})

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "ThrowTime")
	self:NetworkVar("Float", 1, "IdleTime")
	self:NetworkVar("Bool", 0, "Released")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PlayAnimation(activity)
	self:SendWeaponAnim(activity)
	local viewModel = self:GetOwner():GetViewModel()
	self:SetIdleTime(CurTime() + (IsValid(viewModel) && viewModel:SequenceDuration() || 0))
end

function SWEP:Deploy()
	self:SetThrowTime(0)
	self:SetReleased(true)
	self:PlayAnimation(ACT_VM_DRAW)
	self:SetNextPrimaryFire(CurTime() + DRAW_READY_TIME)
	return true
end

function SWEP:PrimaryAttack()
	local now = CurTime()
	self:SetNextPrimaryFire(now + THROW_TIME)
	self:SetThrowTime(now)
	self:SetReleased(false)
	self:PlayAnimation(ACT_VM_THROW)
	self:GetOwner():SetAnimation(PLAYER_ATTACK1)
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
	if !self:GetOwner():KeyPressed(IN_RELOAD) then return end
	if self:GetNextPrimaryFire() > CurTime() then return end

	self:SetNextPrimaryFire(CurTime() + TOSS_TIME)
	self:PlayAnimation(ACT_VM_FIDGET)
end

function SWEP:Think()
	local now = CurTime()
	if !self:GetReleased() && now >= self:GetThrowTime() + RELEASE_TIME then
		self:SetReleased(true)
		self:Release()
	end

	local idleTime = self:GetIdleTime()
	if idleTime > 0 && now >= idleTime then
		self:SetIdleTime(0)
		self:SendWeaponAnim(ACT_VM_IDLE)
	end
end

function SWEP:Release()
	local owner = self:GetOwner()
	if !IsValid(owner) then return end

	owner:ViewPunch(THROW_PUNCH)
	if CLIENT then return end

	self:EmitSound("CGSnowball.Throw")
	self:ThrowSnowball(owner)
end

function SWEP:ThrowSnowball(owner)
	local snowball = ents.Create("cg_snowball")
	if !IsValid(snowball) then return end

	local eyeAngles = owner:EyeAngles()
	local aim = eyeAngles:Forward()
	local origin = owner:GetShootPos()
	local target = origin + aim * SPAWN_FORWARD + eyeAngles:Right() * SPAWN_RIGHT - eyeAngles:Up() * SPAWN_DOWN
	local tr = util.TraceHull({start = origin, endpos = target, mins = -BALL_HULL, maxs = BALL_HULL, filter = owner, mask = MASK_SOLID})

	snowball:SetPos(tr.HitPos)
	snowball:SetAngles(eyeAngles)
	snowball:SetOwner(owner)
	snowball:Spawn()

	local phys = snowball:GetPhysicsObject()
	if !IsValid(phys) then return end

	phys:SetVelocity(aim * THROW_SPEED + owner:GetVelocity() * OWNER_VELOCITY_SHARE)
	phys:AddAngleVelocity(VectorRand(-THROW_SPIN, THROW_SPIN))
end

function SWEP:Holster()
	self:SetReleased(true)
	self:SetIdleTime(0)
	return true
end

function SWEP:ShouldDropOnDie()
	return false
end

if SERVER then return end

function SWEP:BallInFlight()
	local throwTime = self:GetThrowTime()
	local sinceThrow = CurTime() - throwTime
	return throwTime > 0 && sinceThrow >= RELEASE_TIME && sinceThrow < NEW_BALL_TIME
end

function SWEP:PreDrawViewModel(viewModel)
	viewModel:SetBodygroup(BALL_BODYGROUP, self:BallInFlight() && 1 || 0)
end

function SWEP:PostDrawViewModel(viewModel)
	viewModel:SetBodygroup(BALL_BODYGROUP, 0)
end

function SWEP:DrawWorldModel(flags)
	local owner = self:GetOwner()
	if !IsValid(owner) then
		self:DrawModel(flags)
		return
	end
	if self:BallInFlight() then return end

	local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
	local matrix = bone && owner:GetBoneMatrix(bone)
	if !matrix then return end

	local pos, ang = LocalToWorld(HAND_OFFSET, angle_zero, matrix:GetTranslation(), matrix:GetAngles())
	self:SetRenderOrigin(pos)
	self:SetRenderAngles(ang)
	self:DrawModel(flags)
	self:SetRenderOrigin()
	self:SetRenderAngles()
end

