-- oink.industries
-- lua source: lua/effects/effect_thehand/init.lua
function EFFECT:Init( data )
	
	self.Position = data:GetOrigin()
	self.Position:Add( Vector( 0, 0, 100 ) )
	self.Speed = data:GetMagnitude()

	self.Speed = self.Speed-4

	local emitter = ParticleEmitter( self.Position )
	local particle = emitter:Add( "Effects/strider_pinch_dudv", self.Position)

	particle:SetVelocity( Vector( 0, 0, 0))
	particle:SetDieTime(1)
	particle:SetStartAlpha(10)
	particle:SetEndAlpha(10)
	particle:SetStartSize(100)
	particle:SetEndSize(0)
	particle:SetColor( 0, 0, 0)

	emitter:Finish()
end


function EFFECT:Think( )
	return false	
end

function EFFECT:Render()

end




