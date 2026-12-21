-- oink.industries
-- lua source: gamemodes/darkrp/entities/effects/nx_m24_trail.lua
AddCSLuaFile()

local trailMaterial = Material("trails/smoke")
local trailColor = Color(170, 180, 190)

function EFFECT:Init(data)
	self.startPos = data:GetStart()
	self.endPos = data:GetOrigin()
	local direction = self.endPos - self.startPos
	local length = direction:Length()
	self.direction = length > 0 and direction / length or Vector(0, 0, 0)
	self.startTime = CurTime()
	self.endTime = self.startTime + 1.5
	self:SetRenderBoundsWS(
		Vector(math.min(self.startPos.x, self.endPos.x), math.min(self.startPos.y, self.endPos.y), math.min(self.startPos.z, self.endPos.z)),
		Vector(math.max(self.startPos.x, self.endPos.x), math.max(self.startPos.y, self.endPos.y), math.max(self.startPos.z, self.endPos.z)),
		Vector(12, 12, 12)
	)

	local emitter = ParticleEmitter(self.startPos)
	if not emitter then return end

	local delta = self.endPos - self.startPos
	local count = math.Clamp(math.ceil(delta:Length() / 32), 1, 128)

	for index = 0, count do
		local particle = emitter:Add("particle/particle_smokegrenade", self.startPos + delta * (index / count))

		if particle then
			particle:SetVelocity(VectorRand() * 3 + Vector(0, 0, 3))
			particle:SetLifeTime(0)
			particle:SetDieTime(1.5)
			particle:SetStartAlpha(65)
			particle:SetEndAlpha(0)
			particle:SetStartSize(2)
			particle:SetEndSize(6)
			particle:SetColor(170, 180, 190)
			particle:SetRoll(math.Rand(0, 360))
			particle:SetLighting(false)
		end
	end

	emitter:Finish()
end

function EFFECT:Think()
	return CurTime() < self.endTime
end

function EFFECT:Render()
	local progress = math.Clamp((CurTime() - self.startTime) / 1.5, 0, 1)
	local fade = 1 - progress
	local alignment = math.abs(render.GetViewSetup(true).angles:Forward():Dot(self.direction))
	local sideVisibility = 1 - math.Clamp((alignment - 0.9) / 0.1, 0, 1)
	trailColor.a = 55 * fade * sideVisibility
	render.SetMaterial(trailMaterial)
	render.DrawBeam(self.startPos, self.endPos, 2 + progress * 4, 0, 1, trailColor)
end

