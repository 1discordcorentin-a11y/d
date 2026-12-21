-- oink.industries
-- lua source: lua/effects/q3nailtrail/init.lua
function EFFECT:Init(data)
	local Pos = data:GetOrigin()
	
	local emitter = ParticleEmitter(Pos)

	local particle = emitter:Add("sprites/q3/nailtrail", Pos)
		particle:SetVelocity(Vector(0,0,0))
		particle:SetAirResistance(400)
		particle:SetGravity(Vector(0, 0, 100))
		particle:SetDieTime(.25)
		particle:SetStartAlpha(math.random(200, 255))
		particle:SetEndAlpha(0)
		particle:SetStartSize(4)
		particle:SetEndSize(16)
		particle:SetRoll(math.Rand(-90, 90))
		particle:SetRollDelta(math.Rand(-1, 1))
		particle:SetColor(255, 255, 255)

	emitter:Finish()		
end

function EFFECT:Think()		
	return false
end

function EFFECT:Render()
	return false
end
