-- oink.industries
-- lua source: gamemodes/darkrp/entities/effects/door_ram_dust/init.lua
function EFFECT:Init(data)
	local origin = data:GetOrigin()
	local normal = data:GetNormal()
	if normal:LengthSqr() < 0.01 then normal = Vector(0, 0, 1) end
	normal:Normalize()

	local scale = math.Clamp(data:GetScale(), 0.5, 2)
	local emitter = ParticleEmitter(origin)
	if not emitter then return end

	for particleIndex = 1, 18 do
		local side = particleIndex % 2 == 0 and 1 or -1
		local spread = VectorRand()
		spread = spread - normal * spread:Dot(normal)
		local particle = emitter:Add("particle/particle_smokegrenade", origin + spread * 3 * scale)

		if particle then
			local velocity = normal * side * math.Rand(30, 65)
				+ spread * math.Rand(15, 40) + VectorRand() * 8
			particle:SetVelocity(velocity * scale)
			particle:SetLifeTime(0)
			particle:SetDieTime(math.Rand(0.45, 0.85))
			particle:SetStartAlpha(math.random(140, 190))
			particle:SetEndAlpha(0)
			particle:SetStartSize(math.Rand(3, 6) * scale)
			particle:SetEndSize(math.Rand(12, 22) * scale)
			particle:SetRoll(math.Rand(0, math.pi * 2))
			particle:SetRollDelta(math.Rand(-1, 1))
			particle:SetColor(165, 151, 130)
			particle:SetAirResistance(180)
			particle:SetGravity(Vector(0, 0, -35))
			particle:SetLighting(false)
			-- Let the backward burst pass through the door instead of bouncing off it.
			particle:SetCollide(false)
		end
	end

	emitter:Finish()
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

