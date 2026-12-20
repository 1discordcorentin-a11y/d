-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/cg_snowball.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Snowball"
ENT.Author = "Cloud Gaming"
ENT.Spawnable = false

local MODEL = "models/cg/snowball/snowball.mdl"
local RADIUS = 1.8
local LIFETIME = 6
local DECAL = "CGSnowballSplat"
local BURST = "cg_snowball_burst"

game.AddDecal(DECAL, "cg/snowball/sb_splat")

if SERVER then
	hook.Add("EntityTakeDamage", "CGSnowball.NoDamage", function(target, damage)
		local inflictor = damage:GetInflictor()
		if IsValid(inflictor) && inflictor:GetClass() == "cg_snowball" then return true end
	end)

	function ENT:Initialize()
		self:SetModel(MODEL)
		self:PhysicsInitSphere(RADIUS, "default_silent")
		self:SetCollisionBounds(Vector(-RADIUS, -RADIUS, -RADIUS), Vector(RADIUS, RADIUS, RADIUS))
		self:SetCollisionGroup(COLLISION_GROUP_PROJECTILE)

		local phys = self:GetPhysicsObject()
		if IsValid(phys) then
			phys:SetMass(1)
			phys:EnableDrag(false)
			phys:Wake()
		end
		SafeRemoveEntityDelayed(self, LIFETIME)
	end

	function ENT:PhysicsCollide(data)
		if self.Burst then return end
		self.Burst = true

		local effect = EffectData()
		effect:SetOrigin(data.HitPos)
		effect:SetNormal(-data.HitNormal)
		util.Effect(BURST, effect, true, true)

		if data.HitEntity:IsWorld() then
			util.Decal(DECAL, data.HitPos - data.HitNormal * 4, data.HitPos + data.HitNormal * 8, self)
		end

		self:SetNoDraw(true)
		SafeRemoveEntityDelayed(self, 0)
	end

	return
end

local PUFF = "cg/snowball/sb_puff"
local FLAKE = "cg/snowball/sb_flake"
local CHUNK = "cg/snowball/sb_chunk"
local STREAK = "cg/snowball/sb_streak"
local CHUNK_GRAVITY = Vector(0, 0, -600)
local MIST_GRAVITY = Vector(0, 0, -20)
local FLAKE_GRAVITY = Vector(0, 0, -35)
local WORLD_UP, WORLD_FORWARD = Vector(0, 0, 1), Vector(1, 0, 0)
local NEAR_DISTANCE, FAR_DISTANCE = 900, 3000
local CHUNK_SOUNDS = {"cg/snowball/chunk_a.wav", "cg/snowball/chunk_b.wav", "cg/snowball/chunk_c.wav"}
local CHUNK_SOUND_DELAYS = {0.13, 0.27, 0.45}
local TRAIL_INTERVAL = 0.02

local function SnowShade(pos)
	local light = render.GetLightColor(pos)
	local level = math.Clamp((light.x + light.y + light.z) / 3 * 1.6 + 0.15, 0.2, 1)
	return {236 * level, 242 * level, 255 * level}
end

local function Spray(normal, spread)
	return (normal + VectorRand() * spread):GetNormalized()
end

local function AddParticle(emitter, material, pos, velocity, life, startSize, endSize, alpha, shade)
	local particle = emitter:Add(material, pos)
	if !particle then return end

	particle:SetVelocity(velocity)
	particle:SetDieTime(life)
	particle:SetStartSize(startSize)
	particle:SetEndSize(endSize)
	particle:SetStartAlpha(alpha)
	particle:SetEndAlpha(0)
	particle:SetRoll(math.Rand(0, 360))
	particle:SetColor(shade[1], shade[2], shade[3])
	return particle
end

local function EmitCore(emitter, pos, normal, count, shade)
	for _ = 1, count do
		local particle = AddParticle(emitter, PUFF, pos, Spray(normal, 0.9) * math.Rand(60, 200), math.Rand(0.3, 0.55), math.Rand(4, 7), math.Rand(16, 30), 190, shade)
		if particle then particle:SetAirResistance(140) end
	end
end

local function EmitMist(emitter, pos, normal, count, shade)
	for _ = 1, count do
		local particle = AddParticle(emitter, PUFF, pos + normal * 2, Spray(normal, 1) * math.Rand(30, 170), math.Rand(0.9, 1.7), math.Rand(6, 10), math.Rand(26, 50), 70, shade)
		if particle then
			particle:SetAirResistance(90)
			particle:SetGravity(MIST_GRAVITY)
			particle:SetRollDelta(math.Rand(-0.6, 0.6))
		end
	end
end

local function EmitRing(emitter, pos, normal, count, shade)
	local right = normal:Cross(math.abs(normal.z) < 0.9 && WORLD_UP || WORLD_FORWARD):GetNormalized()
	local up = normal:Cross(right)
	for i = 1, count do
		local angle = i / count * math.pi * 2 + math.Rand(-0.2, 0.2)
		local direction = right * math.cos(angle) + up * math.sin(angle) + normal * 0.1
		local particle = AddParticle(emitter, PUFF, pos + normal, direction * math.Rand(220, 360), math.Rand(0.4, 0.62), 5, math.Rand(14, 22), 110, shade)
		if particle then particle:SetAirResistance(260) end
	end
end

local function EmitStreaks(emitter, pos, normal, count, shade)
	for _ = 1, count do
		local particle = AddParticle(emitter, STREAK, pos, Spray(normal, 1.1) * math.Rand(300, 720), math.Rand(0.12, 0.26), math.Rand(1.2, 2.4), 0.5, 150, shade)
		if particle then
			particle:SetStartLength(math.Rand(14, 30))
			particle:SetEndLength(3)
			particle:SetAirResistance(200)
		end
	end
end

local function EmitChunks(emitter, pos, normal, count, shade)
	for _ = 1, count do
		local size = math.Rand(0.7, 1.8)
		local particle = AddParticle(emitter, CHUNK, pos + normal, Spray(normal, 1) * math.Rand(110, 460), math.Rand(1.6, 2.6), size, size * 0.6, 255, shade)
		if particle then
			particle:SetGravity(CHUNK_GRAVITY)
			particle:SetCollide(true)
			particle:SetBounce(0.2)
			particle:SetAirResistance(20)
			particle:SetRollDelta(math.Rand(-8, 8))
		end
	end
end

local function EmitFlakes(emitter, pos, normal, count, shade)
	for _ = 1, count do
		local particle = AddParticle(emitter, FLAKE, pos + normal, Spray(normal, 1.2) * math.Rand(40, 330), math.Rand(1, 2.6), math.Rand(0.5, 1.3), 0.3, 230, shade)
		if particle then
			particle:SetAirResistance(150)
			particle:SetGravity(FLAKE_GRAVITY)
			particle:SetRollDelta(math.Rand(-3, 3))
		end
	end
end

local function PlayHitSounds(pos)
	sound.Play("cg/snowball/impact.wav", pos, 80, math.random(96, 106), 1)
	sound.Play("cg/snowball/powder.wav", pos, 70, math.random(95, 105), 0.6)
	for _, delay in ipairs(CHUNK_SOUND_DELAYS) do
		timer.Simple(delay, function()
			sound.Play(CHUNK_SOUNDS[math.random(#CHUNK_SOUNDS)], pos, 65, math.random(125, 155), 0.3)
		end)
	end
end

local EFFECT = {}

function EFFECT:Init(data)
	local pos, normal = data:GetOrigin(), data:GetNormal()
	PlayHitSounds(pos)

	local distance = EyePos():Distance(pos)
	if distance > FAR_DISTANCE then return end

	local amount = distance > NEAR_DISTANCE && 0.5 || 1
	local shade = SnowShade(pos)
	local emitter = ParticleEmitter(pos)
	EmitCore(emitter, pos, normal, math.ceil(14 * amount), shade)
	EmitMist(emitter, pos, normal, math.ceil(22 * amount), shade)
	EmitRing(emitter, pos, normal, math.ceil(18 * amount), shade)
	EmitStreaks(emitter, pos, normal, math.ceil(24 * amount), shade)
	EmitChunks(emitter, pos, normal, math.ceil(36 * amount), shade)
	EmitFlakes(emitter, pos, normal, math.ceil(60 * amount), shade)
	emitter:Finish()
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

effects.Register(EFFECT, BURST)

function ENT:Initialize()
	self.Emitter = ParticleEmitter(self:GetPos())
end

function ENT:Think()
	local now = CurTime()
	if self.Emitter then
		local pos = self:GetPos()
		local particle = AddParticle(self.Emitter, PUFF, pos, VectorRand() * 6, 0.35, 1.4, 5, 90, SnowShade(pos))
		if particle then particle:SetAirResistance(40) end
	end

	self:SetNextClientThink(now + TRAIL_INTERVAL)
	return true
end

function ENT:OnRemove()
	if !self.Emitter then return end
	self.Emitter:Finish()
	self.Emitter = nil
end

