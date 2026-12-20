-- oink.industries
-- lua source: addons/cloud-gaming/lua/effects/cool_effect/init.lua
EFFECT.Mat = Material( "Effects/blueblacklargebeam" )

function EFFECT:Init( data )
	self.StartPos 	= data:GetOrigin()
	self.Start = CurTime()
	self:SetRenderBoundsWS( self.StartPos, self.StartPos)
	self.DieTime = CurTime() + 1.5
	self.Emitter = ParticleEmitter( self.StartPos )
	for k=1,35 do
		local SPos =  Vector(math.random(-25,25),math.random(-25,25),math.random(50,100))
		local particle = self.Emitter:Add( "sprites/glow04_noz", self.StartPos)
		if (particle) then
			particle:SetGravity( Vector(0,0,-300) )
			particle:SetCollide(true)
			particle:SetBounce(1)
			particle:SetVelocity( SPos*2.5)
			particle:SetLifeTime( 0 )
			particle:SetDieTime( 4 )
			particle:SetStartAlpha( 200 )
			particle:SetEndAlpha( 0 )
			particle:SetStartSize( 50 )
			particle:SetEndSize( 20 )
			particle:SetColor( math.random(0,255),math.random(0,255),math.random(0,255) )
		end
	end
end

function EFFECT:Think( )
	if ( CurTime() > self.DieTime ) then
		self:Remove()
		return false 
	end
	return true	
end

function EFFECT:Render( )
end
