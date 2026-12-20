-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/shield_projector/cl_init.lua
include("shared.lua")

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

local RING = Material("cg/medic/md_ring")
local HEX = Material("cg/medic/md_hex")
local UP = Vector(0, 0, 1)
local DOWN = Vector(0, 0, -1)
local SKIN_WHOLE, SKIN_CRACKED = 0, 1
local SLOTS_DARK = 6
local BOTTOM = -0.12
local edgeColor = Color(255, 255, 255, 255)
local hitColor = Color(255, 255, 255, 255)

local function Smooth(from, to, value)
	local t = math.Clamp((value - from) / (to - from), 0, 1)
	return t * t * (3 - 2 * t)
end

function ENT:Initialize()
	local edge = self.Radius + 8
	self:SetRenderBounds(Vector(-edge, -edge, -20), Vector(edge, edge, self.Radius + 16))
	self:CreateSpike()
end

function ENT:CreateSpike()
	self.Spike = ClientsideModel(self.SpikeModel, RENDERGROUP_OPAQUE)
	if IsValid(self.Spike) then
		self.Spike:SetNoDraw(true)
	end
end

function ENT:OnRemove(fullUpdate)
	if fullUpdate then return end
	if IsValid(self.Spike) then
		self.Spike:Remove()
	end
end

function ENT:SpikeState(now)
	if self:IsEnding() then
		local sinceEnd = now - self:GetEndTime()
		return "burnout", math.Clamp(sinceEnd / self.BurnoutTime, 0, 1), sinceEnd > self.BurnoutTime * 0.5 && SLOTS_DARK || 0
	end
	if self:GetStrained() then
		return "strain", now % 1, 0
	end
	local age = now - self:GetStartTime()
	if age < self.DeployTime then
		return "deploy", age / self.DeployTime, 0
	end
	return "idle", (age - self.DeployTime) % 4 / 4, 0
end

function ENT:DrawSpike(now)
	if !IsValid(self.Spike) then
		self:CreateSpike()
	end
	local spike = self.Spike
	if !IsValid(spike) then return end
	local name, cycle, skin = self:SpikeState(now)
	if spike.SequenceName != name then
		spike.SequenceName = name
		spike:ResetSequence(spike:LookupSequence(name))
	end
	spike:SetCycle(cycle)
	spike:SetSkin(skin)
	spike:SetPos(self:GetPos())
	spike:SetAngles(self:GetAngles())
	spike:InvalidateBoneCache()
	spike:DrawModel()
end

function ENT:DomeHeight(now)
	local bottom, top = BOTTOM * self.Radius, self.Radius + 2
	if self:IsEnding() then
		return top - (top - bottom) * Smooth(0, self.SinkTime, now - self:GetEndTime())
	end
	return bottom + (top - bottom) * Smooth(self.GrowDelay, self.GrowDelay + self.GrowTime, now - self:GetStartTime())
end

function ENT:DomeBrightness()
	if !self:GetStrained() then return 1 end
	return 0.45 + 0.55 * math.random()
end

function ENT:DrawGrowEdge(pos, height)
	if height <= 0 || height >= self.Radius then return end
	local radius = math.sqrt(self.Radius ^ 2 - height ^ 2)
	render.SetMaterial(RING)
	render.DrawQuadEasy(pos + UP * height, UP, radius * 2, radius * 2, edgeColor, 0)
end

function ENT:DrawDome(now)
	local height = self:DomeHeight(now)
	if self:GetBroken() || height <= BOTTOM * self.Radius then return end
	local pos = self:GetPos()
	local brightness = self:DomeBrightness()
	local clipping = render.EnableClipping(true)
	render.PushCustomClipPlane(DOWN, -(pos.z + height))
	render.SetColorModulation(brightness, brightness, brightness)
	self:SetSkin(self:GetStrained() && SKIN_CRACKED || SKIN_WHOLE)
	self:DrawModel()
	render.SetColorModulation(1, 1, 1)
	render.PopCustomClipPlane()
	render.EnableClipping(clipping)
	self:DrawGrowEdge(pos, height)
end

function ENT:DrawTranslucent()
	local now = CurTime()
	self:DrawSpike(now)
	self:DrawDome(now)
end

local HIT = {}

function HIT:Init(data)
	self.HitPos = data:GetOrigin()
	self.HitNormal = data:GetNormal()
	self.Scale = data:GetScale()
	self.Start = CurTime()
	self.Life = 0.35
	self:SetPos(self.HitPos)
	self:SetRenderBounds(Vector(-24, -24, -24), Vector(24, 24, 24))
end

function HIT:Think()
	return CurTime() - self.Start < self.Life
end

function HIT:Render()
	local fade = math.Clamp((CurTime() - self.Start) / self.Life, 0, 1)
	local size = (14 + 10 * fade) * self.Scale
	hitColor.a = 255 * (1 - fade)
	render.SetMaterial(HEX)
	render.DrawQuadEasy(self.HitPos, self.HitNormal, size, size, hitColor, 0)
end

effects.Register(HIT, "shield_projector_hit")

local SHATTER = {}

function SHATTER:Init(data)
	local center = data:GetOrigin()
	local radius = data:GetRadius()
	local emitter = ParticleEmitter(center)
	if !emitter then return end
	for _ = 1, 70 do
		local direction = VectorRand()
		direction.z = math.abs(direction.z)
		direction:Normalize()
		local particle = emitter:Add("cg/medic/md_hex", center + direction * radius)
		if particle then
			particle:SetVelocity(direction * math.Rand(60, 180))
			particle:SetGravity(Vector(0, 0, -300))
			particle:SetDieTime(math.Rand(0.9, 1.5))
			particle:SetStartAlpha(255)
			particle:SetEndAlpha(0)
			particle:SetStartSize(math.Rand(5, 9))
			particle:SetEndSize(2)
			particle:SetRoll(math.Rand(0, 360))
			particle:SetRollDelta(math.Rand(-4, 4))
			particle:SetCollide(true)
			particle:SetBounce(0.3)
		end
	end
	emitter:Finish()
end

function SHATTER:Think()
	return false
end

function SHATTER:Render()
end

effects.Register(SHATTER, "shield_projector_shatter")

