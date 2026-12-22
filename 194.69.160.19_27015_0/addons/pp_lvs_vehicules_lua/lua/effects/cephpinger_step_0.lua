-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/effects/cephpinger_step.lua
local LOOK = {
	[ MAT_DIRT ] = { dust = Color( 120, 100, 75 ), bits = Color( 80, 62, 45 ), n = 10 },
	[ MAT_SAND ] = { dust = Color( 175, 155, 115 ), bits = Color( 150, 130, 95 ), n = 12 },
	[ MAT_GRASS ] = { dust = Color( 100, 95, 70 ), bits = Color( 60, 85, 35 ), n = 9 },
	[ MAT_FOLIAGE ] = { dust = Color( 100, 95, 70 ), bits = Color( 60, 85, 35 ), n = 9 },
	[ MAT_SNOW ] = { dust = Color( 225, 230, 235 ), bits = Color( 235, 240, 245 ), n = 14 },
	[ MAT_SLOSH ] = { dust = Color( 70, 60, 50 ), bits = Color( 55, 45, 35 ), n = 8 },
	[ MAT_CONCRETE ] = { dust = Color( 140, 138, 132 ), bits = Color( 110, 108, 104 ), n = 6 },
	[ MAT_TILE ] = { dust = Color( 140, 138, 132 ), bits = Color( 120, 118, 114 ), n = 5 },
	[ MAT_WOOD ] = { dust = Color( 120, 100, 80 ), bits = Color( 110, 85, 60 ), n = 5 },
	[ MAT_METAL ] = { dust = Color( 110, 110, 112 ), n = 3, sparks = true },
	[ MAT_GRATE ] = { dust = Color( 110, 110, 112 ), n = 2, sparks = true },
	[ MAT_VENT ] = { dust = Color( 110, 110, 112 ), n = 2, sparks = true },
}

local DEFAULT = { dust = Color( 130, 125, 115 ), bits = Color( 100, 95, 88 ), n = 6 }

function EFFECT:Init( data )
	local Pos = data:GetOrigin()
	local N = data:GetNormal()
	local S = math.Clamp( data:GetScale(), 0.4, 1.6 )
	local L = LOOK[ data:GetFlags() ] or DEFAULT

	local Side = N:Cross( Vector( 1, 0, 0 ) )

	if Side:LengthSqr() < 0.01 then Side = N:Cross( Vector( 0, 1, 0 ) ) end

	Side:Normalize()

	local Fwd = Side:Cross( N )
	local em = ParticleEmitter( Pos, false )

	if not em then return end

	for i = 1, math.floor( L.n * S ) do
		local a = math.Rand( 0, math.pi * 2 )
		local Out = Side * math.cos( a ) + Fwd * math.sin( a )
		local p = em:Add( "particle/smokesprites_000"..math.random( 1, 9 ), Pos + Out * math.Rand( 5, 20 ) + N * 6 )

		if p then
			p:SetVelocity( Out * math.Rand( 80, 220 ) * S + N * math.Rand( 15, 50 ) )
			p:SetDieTime( math.Rand( 0.8, 1.8 ) )
			p:SetStartAlpha( math.Rand( 45, 80 ) )
			p:SetEndAlpha( 0 )
			p:SetStartSize( math.Rand( 8, 16 ) * S )
			p:SetEndSize( math.Rand( 40, 75 ) * S )
			p:SetRoll( math.Rand( -3, 3 ) )
			p:SetRollDelta( math.Rand( -0.6, 0.6 ) )
			p:SetColor( L.dust.r, L.dust.g, L.dust.b )
			p:SetAirResistance( 180 )
			p:SetGravity( Vector( 0, 0, -20 ) )
			p:SetCollide( true )
		end
	end

	if L.bits then
		for i = 1, math.floor( L.n * 0.8 * S ) do
			local Dir = ( VectorRand() * 0.6 + N ):GetNormalized()
			local d = em:Add( "effects/fleck_cement"..math.random( 1, 2 ), Pos + N * 4 )

			if d then
				d:SetVelocity( Dir * math.Rand( 120, 320 ) * S )
				d:SetDieTime( math.Rand( 0.8, 1.5 ) )
				d:SetStartAlpha( 255 )
				d:SetEndAlpha( 0 )
				d:SetStartSize( math.Rand( 1.5, 3.5 ) )
				d:SetEndSize( 1 )
				d:SetRoll( math.Rand( -3, 3 ) )
				d:SetRollDelta( math.Rand( -8, 8 ) )
				d:SetGravity( Vector( 0, 0, -600 ) )
				d:SetCollide( true )
				d:SetBounce( 0.3 )
				d:SetColor( L.bits.r, L.bits.g, L.bits.b )
			end
		end
	end

	if L.sparks then
		for i = 1, math.floor( 6 * S ) do
			local s = em:Add( "effects/spark", Pos + N * 2 )

			if s then
				s:SetVelocity( ( VectorRand() * 0.8 + N ):GetNormalized() * math.Rand( 150, 400 ) )
				s:SetDieTime( math.Rand( 0.2, 0.5 ) )
				s:SetStartAlpha( 255 )
				s:SetEndAlpha( 0 )
				s:SetStartSize( 1.5 )
				s:SetEndSize( 0 )
				s:SetStartLength( 10 )
				s:SetEndLength( 0 )
				s:SetColor( 255, 210, 160 )
				s:SetGravity( Vector( 0, 0, -600 ) )
				s:SetCollide( true )
			end
		end
	end

	em:Finish()
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

