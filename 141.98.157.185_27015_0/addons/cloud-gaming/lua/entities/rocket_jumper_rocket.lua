-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/rocket_jumper_rocket.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Rocket"
ENT.Author = "Cloud Gaming"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

local MODEL = "models/cg/rocket_jumper/rocket_jumper_rocket.mdl"
local FLIGHT_SOUND = "weapons/rpg/rocket1.wav"
local EXPLODE_SOUND = "cg/rocket_jumper/rj_explode.wav"
local BLAST = "rocket_jumper_explosion"
local NOZZLE = 8

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Tube")
end

if SERVER then
	local HULL = Vector(2, 2, 2)

	local function Visible(from, ent)
		return util.TraceLine({start = from, endpos = ent:WorldSpaceCenter(), mask = MASK_SOLID_BRUSHONLY}).Fraction >= 1
	end

	local function Hurt(target, attacker, inflictor, amount, pos)
		local damage = DamageInfo()
		damage:SetDamage(amount)
		damage:SetDamageType(DMG_GENERIC)
		damage:SetAttacker(attacker)
		damage:SetInflictor(inflictor)
		damage:SetDamagePosition(pos)
		damage:SetDamageForce(vector_origin)
		target:TakeDamageInfo(damage)
	end

	local function BlastPush(ply, origin, settings)
		local offset = ply:WorldSpaceCenter() - origin
		local distance = offset:Length()
		local strength = settings.PushSpeed * math.Clamp((settings.Radius - distance) / (settings.Radius - settings.FullPushRange), 0, 1)
		if strength <= 0 then return end
		local push = distance > 0.1 && offset:GetNormalized() * strength || Vector(0, 0, strength)
		if ply:IsOnGround() && offset.z >= 0 && push.z < settings.GroundLift then
			push.z = settings.GroundLift
		end
		return push
	end

	local function Launch(ply, push, maxSpeed)
		local current = ply:GetVelocity()
		local velocity = current + push
		if velocity:Length() > maxSpeed then
			velocity = velocity:GetNormalized() * maxSpeed
		end
		ply:SetVelocity(velocity - current)
		ply.RocketJumperLaunched = true
	end

	function ENT:Initialize()
		self:SetModel(MODEL)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_NONE)
		self.DieTime = CurTime() + self.Settings.Life
		self:EmitSound(FLIGHT_SOUND, 75, 100, 0.6)
	end

	function ENT:Fly()
		local pos = self:GetPos()
		local target = pos + self.Direction * (self.Settings.Speed * FrameTime())
		local trace = util.TraceHull({start = pos, endpos = target, mins = -HULL, maxs = HULL, filter = {self, self:GetOwner()}, mask = MASK_SHOT_HULL})
		if trace.HitSky then
			self:Remove()
			return
		end
		if trace.StartSolid then
			self:Explode(pos, -self.Direction, trace.Entity)
			return
		end
		if trace.Hit then
			self:Explode(trace.HitPos, trace.HitNormal, trace.Entity)
			return
		end
		self:SetPos(target)
	end

	function ENT:Think()
		local now = CurTime()
		if now >= self.DieTime then
			self:Remove()
			return
		end
		self:Fly()
		self:NextThink(now)
		return true
	end

	function ENT:ShowExplosion(pos, normal, center, hitEntity)
		local effect = EffectData()
		effect:SetOrigin(center)
		effect:SetNormal(normal)
		util.Effect(BLAST, effect, true, true)
		sound.Play(EXPLODE_SOUND, center, 90, math.random(95, 105), 1)
		if !IsValid(hitEntity) || !hitEntity:IsPlayer() then
			util.Decal("Scorch", pos + normal, pos - normal)
		end
	end

	function ENT:HurtPlayers(center)
		local owner = self:GetOwner()
		local attacker = IsValid(owner) && owner || self
		local inflictor = IsValid(self.Launcher) && self.Launcher || self
		for _, ent in ipairs(ents.FindInSphere(center, self.Settings.Radius)) do
			if ent:IsPlayer() && ent:Alive() && Visible(center, ent) then
				Hurt(ent, attacker, inflictor, self.Settings.Damage, center)
			end
		end
	end

	function ENT:LaunchOwner(center)
		local owner = self:GetOwner()
		if !IsValid(owner) || !owner:IsPlayer() || !owner:Alive() || !Visible(center, owner) then return end
		local push = BlastPush(owner, center, self.Settings)
		if push then
			Launch(owner, push, self.Settings.MaxSpeed)
		end
	end

	function ENT:Explode(pos, normal, hitEntity)
		if self.Exploded then return end
		self.Exploded = true
		local center = pos + normal * 4
		self:ShowExplosion(pos, normal, center, hitEntity)
		self:HurtPlayers(center)
		self:LaunchOwner(center)
		self:Remove()
	end

	function ENT:OnRemove()
		self:StopSound(FLIGHT_SOUND)
	end

	return
end

local GLOW = Material("sprites/light_glow02_add")
local GLOW_COLOR = Color(255, 170, 90)
local FIRE = {"particles/flamelet1", "particles/flamelet2", "particles/flamelet3", "particles/flamelet4", "particles/flamelet5"}
local SMOKE = {}
for i = 1, 9 do
	SMOKE[i] = "particle/smokesprites_000" .. i
end
local SPARK = "effects/spark"
local SMOKE_RISE = Vector(0, 0, 25)
local DEBRIS_GRAVITY = Vector(0, 0, -600)
local TRAIL_INTERVAL = 0.02
local MUZZLE_BLEND = 0.15

local function Spray(normal, spread)
	return (normal + VectorRand() * spread):GetNormalized()
end

local function AddParticle(emitter, material, pos, velocity, life, startSize, endSize, alpha)
	local particle = emitter:Add(material, pos)
	if !particle then return end
	particle:SetVelocity(velocity)
	particle:SetDieTime(life)
	particle:SetStartSize(startSize)
	particle:SetEndSize(endSize)
	particle:SetStartAlpha(alpha)
	particle:SetEndAlpha(0)
	particle:SetRoll(math.Rand(0, 360))
	return particle
end

local function EmitFireball(emitter, pos, normal)
	for _ = 1, 14 do
		local particle = AddParticle(emitter, FIRE[math.random(#FIRE)], pos, Spray(normal, 0.9) * math.Rand(90, 280), math.Rand(0.22, 0.42), math.Rand(10, 16), math.Rand(30, 48), 255)
		if particle then
			particle:SetAirResistance(260)
			particle:SetRollDelta(math.Rand(-3, 3))
		end
	end
end

local function EmitSmoke(emitter, pos, normal)
	for _ = 1, 16 do
		local particle = AddParticle(emitter, SMOKE[math.random(#SMOKE)], pos, Spray(normal, 1) * math.Rand(40, 170), math.Rand(1.2, 2.2), math.Rand(14, 20), math.Rand(55, 85), 150)
		if particle then
			particle:SetAirResistance(110)
			particle:SetGravity(SMOKE_RISE)
			particle:SetRollDelta(math.Rand(-0.8, 0.8))
			particle:SetColor(95, 92, 88)
			particle:SetLighting(true)
		end
	end
end

local function EmitSparks(emitter, pos, normal)
	for _ = 1, 16 do
		local particle = AddParticle(emitter, SPARK, pos, Spray(normal, 1.1) * math.Rand(300, 700), math.Rand(0.3, 0.7), math.Rand(1, 2), 0, 255)
		if particle then
			particle:SetStartLength(math.Rand(10, 22))
			particle:SetEndLength(2)
			particle:SetGravity(DEBRIS_GRAVITY)
			particle:SetCollide(true)
			particle:SetBounce(0.3)
		end
	end
end

local EFFECT = {}

function EFFECT:Init(data)
	local pos, normal = data:GetOrigin(), data:GetNormal()
	local emitter = ParticleEmitter(pos)
	EmitFireball(emitter, pos, normal)
	EmitSmoke(emitter, pos, normal)
	EmitSparks(emitter, pos, normal)
	emitter:Finish()
	local light = DynamicLight(math.random(4096, 8191))
	if light then
		light.pos = pos
		light.r, light.g, light.b = 255, 170, 90
		light.brightness = 4
		light.size = 320
		light.decay = 1600
		light.dietime = CurTime() + 0.3
	end
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

effects.Register(EFFECT, BLAST)

function ENT:Initialize()
	self.Born = CurTime()
	self.Emitter = ParticleEmitter(self:GetPos())
end

function ENT:VisualPos()
	local pos = self:GetPos()
	local blend = (CurTime() - self.Born) / MUZZLE_BLEND
	if blend >= 1 then return pos end
	local owner = self:GetOwner()
	local weapon = IsValid(owner) && owner:IsPlayer() && owner:GetActiveWeapon()
	if !IsValid(weapon) || !weapon.MuzzlePos then return pos end
	local muzzle = weapon:MuzzlePos(self:GetTube())
	if !muzzle then return pos end
	return LerpVector(blend * blend * (3 - 2 * blend), muzzle, pos)
end

function ENT:Draw()
	self.DrawPos = self:VisualPos()
	self:SetRenderOrigin(self.DrawPos)
	self:DrawModel()
	self:SetRenderOrigin()
end

function ENT:DrawTranslucent()
	render.SetMaterial(GLOW)
	render.DrawSprite((self.DrawPos || self:GetPos()) - self:GetForward() * NOZZLE, 20, 20, GLOW_COLOR)
end

function ENT:Think()
	local now = CurTime()
	if self.Emitter then
		local back = -self:GetForward()
		local particle = AddParticle(self.Emitter, SMOKE[math.random(#SMOKE)], self:VisualPos() + back * NOZZLE, back * 40 + VectorRand() * 8, math.Rand(0.8, 1.4), 3, math.Rand(14, 22), 120)
		if particle then
			particle:SetAirResistance(60)
			particle:SetRollDelta(math.Rand(-1, 1))
			particle:SetColor(170, 170, 170)
			particle:SetLighting(true)
		end
	end
	self:SetNextClientThink(now + TRAIL_INTERVAL)
	return true
end

function ENT:OnRemove()
	if !self.Emitter then return end
	self.Emitter:Finish()
	self.Emitter = nil
end

