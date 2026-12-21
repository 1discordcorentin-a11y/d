-- oink.industries
-- lua source: lua/effects/q3smoketrail/init.lua
function EFFECT:Init(data)
	local Pos = data:GetOrigin()
	
	local emitter = ParticleEmitter(Pos)

	local particle = emitter:Add("sprites/q3/smokepuff"..math.random(2,3), Pos)
		particle:SetVelocity(Vector(0,0,0))
		particle:SetAirResistance(400)
		particle:SetGravity(Vector(0, 0, 100))
		particle:SetDieTime(data:GetScale())
		particle:SetStartAlpha(math.Rand(30, 40))
		particle:SetEndAlpha(0)
		particle:SetStartSize(8)
		particle:SetEndSize(30)
		particle:SetRoll(math.Rand(-25, 25))
		particle:SetRollDelta(math.Rand(-0.05, 0.05))
		particle:SetColor(200, 200, 200)

	emitter:Finish()
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
	return false
end
