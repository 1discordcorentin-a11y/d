-- oink.industries
-- lua source: addons/addons_misc/lua/entities/pyrozooka_bricklet.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Pyrozooka Firecracker"
ENT.Author = "ZeroChain"
ENT.Spawnable = false

if CLIENT then return end

local MODEL = "models/zerochain/pyrozooka/pyro_bricklet.mdl"
local FUSE_DELAY = 0.1
local HOP_DELAY = {0.5, 1}
local HOP_FORCE = {1000, 2000}
local HOP_SPIN = 25
local BURST_DELAY = 0.5
local REMOVE_DELAY = 2
local EFFECT_ATTACHMENT = 1
local DEFAULT_BURST = "pyrozooka_explosion_01_red"

function ENT:Initialize()
	self:SetModel(MODEL)
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetCollisionGroup(COLLISION_GROUP_WEAPON)

	local now = CurTime()
	self.BurstEffect = self.BurstEffect || DEFAULT_BURST
	self.FuseAt = now + FUSE_DELAY
	self.HopAt = now + math.Rand(HOP_DELAY[1], HOP_DELAY[2])
	self.BurstAt = self.HopAt + BURST_DELAY
end

function ENT:LightFuse()
	ParticleEffectAttach("pyrozooka_brickletfuse", PATTACH_POINT_FOLLOW, self, EFFECT_ATTACHMENT)
	self:EmitSound("Pyrozooka.Fuse")
end

function ENT:Hop()
	local phys = self:GetPhysicsObject()
	if !IsValid(phys) then return end

	local force = math.random(HOP_FORCE[1], HOP_FORCE[2])
	phys:Wake()
	phys:AddAngleVelocity(VectorRand(-HOP_SPIN, HOP_SPIN) * force)
	phys:ApplyForceCenter(Vector(0, 0, force))
end

function ENT:Burst()
	local phys = self:GetPhysicsObject()
	if IsValid(phys) then phys:EnableMotion(false) end

	self:SetNoDraw(true)
	ParticleEffectAttach(self.BurstEffect, PATTACH_POINT_FOLLOW, self, EFFECT_ATTACHMENT)
	self:EmitSound("Pyrozooka.Shot")
	self:EmitSound("Pyrozooka.Crackle")
	self.RemoveAt = CurTime() + REMOVE_DELAY
end

function ENT:Think()
	local now = CurTime()
	if self.FuseAt && now >= self.FuseAt then
		self.FuseAt = nil
		self:LightFuse()
	end

	if self.HopAt && now >= self.HopAt then
		self.HopAt = nil
		self:Hop()
	end

	if self.BurstAt && now >= self.BurstAt then
		self.BurstAt = nil
		self:Burst()
	end

	if self.RemoveAt && now >= self.RemoveAt then
		self:Remove()
		return
	end

	self:NextThink(now)
	return true
end

