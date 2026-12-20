-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/mining_drill_planted/cl_init.lua
include("shared.lua")

local DUST = "particle/particle_smokegrenade"
local FLECKS = {"effects/fleck_cement1", "effects/fleck_cement2"}
local OWNER_DELAY = 0.45

function ENT:Initialize()
	self.Emitter = ParticleEmitter(self:GetPos())
	self.NextDust = 0
end

function ENT:HiddenForPlanter()
	return self:GetPlanter() == LocalPlayer() and CurTime() < self:GetSinkEnd() + OWNER_DELAY
end

function ENT:ShakeAmount()
	local now = CurTime()
	local sinkEnd = self:GetSinkEnd()
	if now < sinkEnd then
		local lift = self.SinkLift * math.ceil(math.Clamp((sinkEnd - now) / 0.5, 0, 1) * 6) / 6
		return lift, 0.35, 1.2
	end

	local charge = self:Charge()
	return 0, 0.12 + 1.5 * charge * charge, 0.4 + 3.4 * charge * charge
end

function ENT:ShakenTransform(lift, amount, tilt)
	local ang = self:GetAngles()
	local pivot = LocalToWorld(self.TipOffset, angle_zero, self:GetPos(), ang)
	local localPos, localAng = WorldToLocal(self:GetPos(), ang, pivot, angle_zero)
	local jitter = Angle(math.Rand(-tilt, tilt), math.Rand(-tilt, tilt), math.Rand(-tilt, tilt))
	local shakenPos, shakenAng = LocalToWorld(localPos, localAng, pivot, jitter)
	return shakenPos + VectorRand() * amount + Vector(0, 0, lift), shakenAng
end

function ENT:Draw(flags)
	if self:HiddenForPlanter() then return end

	local pos, ang = self:ShakenTransform(self:ShakeAmount())
	self:SetRenderOrigin(pos)
	self:SetRenderAngles(ang)
	self:DrawModel(flags)
	self:SetRenderOrigin()
	self:SetRenderAngles()
end

function ENT:EmitDust(base, charge)
	local dust = self.Emitter:Add(DUST, base + VectorRand() * 3)
	if not dust then return end

	local dir = VectorRand()
	dir.z = math.abs(dir.z) * 0.4
	dust:SetVelocity(dir * (40 + 120 * charge))
	dust:SetDieTime(math.Rand(0.8, 1.6))
	dust:SetStartAlpha(110)
	dust:SetEndAlpha(0)
	dust:SetStartSize(4 + 6 * charge)
	dust:SetEndSize(18 + 20 * charge)
	dust:SetColor(120, 110, 95)
	dust:SetAirResistance(80)
	dust:SetGravity(Vector(0, 0, 20))
end

function ENT:EmitFleck(base, charge)
	local fleck = self.Emitter:Add(FLECKS[math.random(#FLECKS)], base + VectorRand() * 2)
	if not fleck then return end

	fleck:SetVelocity(VectorRand() * 60 + Vector(0, 0, 90 + 140 * charge))
	fleck:SetDieTime(1.5)
	fleck:SetStartAlpha(255)
	fleck:SetEndAlpha(255)
	fleck:SetStartSize(1 + math.random())
	fleck:SetEndSize(1)
	fleck:SetRoll(math.Rand(0, 360))
	fleck:SetRollDelta(math.Rand(-4, 4))
	fleck:SetGravity(Vector(0, 0, -600))
	fleck:SetCollide(true)
	fleck:SetBounce(0.3)
	fleck:SetColor(90, 85, 80)
end

function ENT:EmitDebris(charge)
	if not self.Emitter then return end

	local base = self:GroundPos()
	self:EmitDust(base, charge)
	if math.random() < 0.3 + 0.6 * charge then
		self:EmitFleck(base, charge)
	end
end

function ENT:Think()
	local now = CurTime()
	if now >= self.NextDust then
		local charge = now < self:GetSinkEnd() and 0.3 or self:Charge()
		self.NextDust = now + 1 / (5 + 45 * charge)
		self:EmitDebris(charge)
	end

	self:SetNextClientThink(self.NextDust)
	return true
end

function ENT:OnRemove()
	if self.Emitter then
		self.Emitter:Finish()
		self.Emitter = nil
	end
end

