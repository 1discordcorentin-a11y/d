-- oink.industries
-- lua source: gamemodes/darkrp/entities/effects/nx_fuel_splash.lua
AddCSLuaFile()

function EFFECT:Init(data)
	local origin = data:GetOrigin()
	local direction = data:GetNormal():GetNormalized()
	local scale = math.Clamp(data:GetScale(), .25, 1)
	local emitter = ParticleEmitter(origin)

	if not emitter then return end

	for i = 1, 8 do
		local particle = emitter:Add("effects/splash4", origin + direction * 2)

		if particle then
			particle:SetVelocity((direction * math.Rand(90, 150) + VectorRand() * 20 + Vector(0, 0, 20)) * scale)
			particle:SetLifeTime(0)
			particle:SetDieTime(math.Rand(.25, .4))
			particle:SetStartAlpha(180)
			particle:SetEndAlpha(0)
			particle:SetStartSize(math.Rand(1, 2) * scale)
			particle:SetEndSize(.25 * scale)
			particle:SetColor(240, 235, 210)
			particle:SetRoll(math.Rand(0, 360))
			particle:SetAirResistance(40)
			particle:SetGravity(Vector(0, 0, -80))
			particle:SetCollide(true)
			particle:SetBounce(.25)
			particle:SetLighting(false)
		end

	end

	emitter:Finish()
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

