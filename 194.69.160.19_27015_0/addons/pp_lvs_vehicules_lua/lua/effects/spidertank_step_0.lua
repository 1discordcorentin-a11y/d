-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/effects/spidertank_step.lua
function EFFECT:Init( data )
	local Pos = data:GetOrigin()
	local N = data:GetNormal()
	local Scale = data:GetScale()

	if N:LengthSqr() < 0.5 then N = Vector( 0, 0, 1 ) end

	local Em = ParticleEmitter( Pos, false )

	if not Em then return end

	local Ang = N:Angle()
	local Light = render.GetLightColor( Pos + N * 4 ) * 0.6 + Vector( 0.25, 0.23, 0.2 )
	local Col = Vector( 150, 135, 115 ) * math.Clamp( Light:Length(), 0.3, 1 )

	for i = 1, math.Round( 10 * Scale ) do
		local Dir = Ang:Right() * math.cos( i * 0.7 ) + Ang:Up() * math.sin( i * 0.7 )
		local p = Em:Add( "particle/particle_smokegrenade", Pos + N * 4 + Dir * 6 )

		if p then
			p:SetVelocity( Dir * math.Rand( 60, 140 ) * Scale + N * math.Rand( 10, 40 ) )
			p:SetAirResistance( 120 )
			p:SetGravity( Vector( 0, 0, -15 ) )
			p:SetDieTime( math.Rand( 0.8, 1.6 ) )
			p:SetStartAlpha( 90 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( 8 * Scale )
			p:SetEndSize( math.Rand( 28, 45 ) * Scale )
			p:SetRoll( math.Rand( 0, 360 ) )
			p:SetRollDelta( math.Rand( -0.5, 0.5 ) )
			p:SetColor( Col.x, Col.y, Col.z )
		end
	end

	for i = 1, math.Round( 6 * Scale ) do
		local p = Em:Add( "effects/fleck_cement"..math.random( 1, 2 ), Pos + N * 3 )

		if p then
			p:SetVelocity( (N * math.Rand( 0.6, 1 ) + VectorRand() * 0.5) * math.Rand( 80, 170 ) * Scale )
			p:SetDieTime( math.Rand( 0.6, 1.1 ) )
			p:SetStartAlpha( 255 )
			p:SetEndAlpha( 255 )
			p:SetStartSize( math.Rand( 1, 2.5 ) )
			p:SetEndSize( 0 )
			p:SetGravity( Vector( 0, 0, -600 ) )
			p:SetCollide( true )
			p:SetBounce( 0.3 )
			p:SetRoll( math.Rand( 0, 360 ) )
			p:SetColor( Col.x, Col.y, Col.z )
		end
	end

	Em:Finish()
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

