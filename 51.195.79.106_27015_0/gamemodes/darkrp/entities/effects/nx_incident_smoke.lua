-- oink.industries
-- lua source: gamemodes/darkrp/entities/effects/nx_incident_smoke.lua
function EFFECT:Init(data)
	local pos = data:GetOrigin()
	local emitter = ParticleEmitter(pos)
	if not emitter then return end
	for _ = 1, 4 do
		local particle = emitter:Add("particle/particle_smokegrenade", pos + VectorRand() * 2)
		if particle then
			particle:SetVelocity(Vector(math.Rand(-4, 4), math.Rand(-4, 4), math.Rand(14, 22)))
			particle:SetDieTime(2)
			particle:SetStartAlpha(140)
			particle:SetEndAlpha(0)
			particle:SetStartSize(3)
			particle:SetEndSize(14)
			particle:SetColor(95, 95, 95)
		end
	end
	emitter:Finish()
end

function EFFECT:Think() return false end
function EFFECT:Render() end

