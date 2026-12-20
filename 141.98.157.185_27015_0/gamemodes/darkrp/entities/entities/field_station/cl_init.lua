-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/field_station/cl_init.lua
include("shared.lua")

ENT.RenderGroup = RENDERGROUP_BOTH

local RING = Material("cg/medic/md_ring")
local SHIELD_CLASS = "shield_projector"
local UP = Vector(0, 0, 1)
local SKIN_GREEN, SKIN_AMBER, SKIN_OFF = 0, 1, 2
local ringColor = Color(255, 255, 255, 255)
local pulseColor = Color(255, 255, 255, 255)
local segmentGroups = {}

function ENT:Initialize()
	local edge = math.max(self.Radius, self.UpgradedRadius) + 8
	self:SetRenderBounds(Vector(-edge, -edge, -4), Vector(edge, edge, 48))
end

function ENT:LightSkin()
	local now = CurTime()
	if self:GetPackAt() > 0 then
		return now - self:GetPackAt() < 0.15 && SKIN_GREEN || SKIN_OFF
	end
	if now < self:GetSpawnTime() + self.LightsOnTime then
		return SKIN_OFF
	end
	if self:GetCharge() <= 0 then
		return math.floor(now * 2) % 2 == 0 && SKIN_AMBER || SKIN_OFF
	end
	return SKIN_GREEN
end

function ENT:SegmentGroups()
	local model = self:GetModel()
	local groups = segmentGroups[model]
	if groups then return groups end
	groups = {}
	for segment = 1, self.Segments do
		groups[segment] = self:FindBodygroupByName("seg" .. segment)
	end
	segmentGroups[model] = groups
	return groups
end

function ENT:UpdateSegments()
	local lit = self.LitSegments(self:GetCharge(), self:GetCapacity())
	for segment, group in ipairs(self:SegmentGroups()) do
		if group >= 0 then
			self:SetBodygroup(group, segment <= lit && 0 || 1)
		end
	end
end

function ENT:Draw()
	self:SetSkin(self:LightSkin())
	self:UpdateSegments()
	self:DrawModel()
end

function ENT:RingAlpha()
	if self:GetPackAt() > 0 || self:GetCharge() <= 0 then return 0 end
	return math.Clamp((CurTime() - self:GetSpawnTime() - self.UnfoldTime + 0.4) / 0.4, 0, 1)
end

function ENT:ForceFieldDome()
	if IsValid(self.Dome) then return self.Dome end
	local shield = scripted_ents.GetStored(SHIELD_CLASS).t
	self.Dome = ClientsideModel(shield.Model, RENDERGROUP_TRANSLUCENT)
	if !IsValid(self.Dome) then return end
	self.Dome:SetNoDraw(true)
	self.Dome:SetModelScale(self.ForceFieldRadius / shield.Radius)
	return self.Dome
end

function ENT:RemoveForceFieldDome()
	if IsValid(self.Dome) then
		self.Dome:Remove()
	end
end

function ENT:DrawForceField()
	if !self:GetForceField() then
		self:RemoveForceFieldDome()
		return
	end
	local dome = self:ForceFieldDome()
	if !IsValid(dome) then return end
	dome:SetPos(self:GetPos())
	dome:SetAngles(self:GetAngles())
	dome:DrawModel()
end

function ENT:DrawTranslucent()
	self:DrawForceField()
	self:DrawRing()
end

function ENT:OnRemove(fullUpdate)
	if fullUpdate then return end
	self:RemoveForceFieldDome()
end

function ENT:DrawRing()
	local alpha = self:RingAlpha()
	if alpha <= 0 then return end
	local pos = self:GetPos() + UP * 0.6
	local ringRadius = self:GetRingRadius()
	render.SetMaterial(RING)
	ringColor.a = 215 * alpha
	render.DrawQuadEasy(pos, UP, ringRadius * 2, ringRadius * 2, ringColor, 0)
	local pulse = CurTime() % 1
	local radius = 20 + (ringRadius - 20) * (1 - (1 - pulse) ^ 2)
	pulseColor.a = 230 * alpha * (1 - pulse)
	render.DrawQuadEasy(pos, UP, radius * 2, radius * 2, pulseColor, 0)
end

function ENT:Think()
	if self:GetDamaged() then
		local effect = EffectData()
		effect:SetOrigin(self:GetPos() + UP * 8 + VectorRand() * 6)
		effect:SetNormal(UP)
		effect:SetMagnitude(1)
		effect:SetScale(1)
		effect:SetRadius(2)
		util.Effect("Sparks", effect)
	end
	self:SetNextClientThink(CurTime() + 0.5)
	return true
end

local HEAL = {}

function HEAL:Init(data)
	local ply = data:GetEntity()
	local pos = IsValid(ply) && ply:WorldSpaceCenter() || data:GetOrigin()
	local emitter = ParticleEmitter(pos)
	if !emitter then return end
	local particle = emitter:Add("cg/medic/md_plus", pos + Vector(math.Rand(-4, 4), math.Rand(-4, 4), math.Rand(4, 10)))
	if particle then
		particle:SetVelocity(Vector(0, 0, 24))
		particle:SetDieTime(1.1)
		particle:SetStartAlpha(255)
		particle:SetEndAlpha(0)
		particle:SetStartSize(3)
		particle:SetEndSize(4)
	end
	emitter:Finish()
end

function HEAL:Think()
	return false
end

function HEAL:Render()
end

effects.Register(HEAL, "field_station_heal")

