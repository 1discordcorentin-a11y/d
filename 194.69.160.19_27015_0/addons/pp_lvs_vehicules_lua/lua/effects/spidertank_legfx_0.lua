-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/effects/spidertank_legfx.lua
local SMOKE = {}

for i = 1, 9 do SMOKE[ i ] = "particle/smokesprites_000"..i end

function EFFECT:Init( data )
	local Pos = data:GetOrigin()
	local Dir = data:GetNormal()
	local Kind = data:GetFlags()
	local Vel = data:GetStart() * 0.6

	if Dir:LengthSqr() < 0.5 then Dir = Vector( 0, 0, 1 ) end

	local Em = ParticleEmitter( Pos, false )

	if not Em then return end

	local Stump = Kind == 1

	if Stump or math.random() < 0.3 then
		for i = 1, Stump and math.random( 2, 5 ) or 1 do
			local p = Em:Add( "effects/spark", Pos )

			if p then
				p:SetVelocity( Vel + (Dir * math.Rand( 0.3, 1 ) + VectorRand() * 0.7) * math.Rand( 120, 320 ) )
				p:SetDieTime( math.Rand( 0.3, 0.7 ) )
				p:SetStartAlpha( 255 )
				p:SetEndAlpha( 0 )
				p:SetStartSize( math.Rand( 1.5, 3 ) )
				p:SetEndSize( 0 )
				p:SetStartLength( math.Rand( 8, 18 ) )
				p:SetEndLength( 2 )
				p:SetGravity( Vector( 0, 0, -600 ) )
				p:SetCollide( true )
				p:SetBounce( 0.35 )
				p:SetColor( 255, math.random( 190, 230 ), 140 )
			end
		end

		if math.random() < (Stump and 0.12 or 0.05) then
			PPLVSAudio.Play( "ambient/energy/spark"..math.random( 1, 6 )..".wav", Pos, 65, math.random( 90, 115 ), 0.45 )
		end
	end

	local p = Em:Add( SMOKE[ math.random( #SMOKE ) ], Pos )

	if p then
		local Dark = Stump and math.random( 25, 45 ) or math.random( 90, 120 )

		p:SetVelocity( Vel + Vector( 0, 0, math.Rand( 30, 60 ) ) + VectorRand() * 10 )
		p:SetAirResistance( 40 )
		p:SetGravity( Vector( 0, 0, 30 ) )
		p:SetDieTime( math.Rand( 1.4, 2.4 ) )
		p:SetStartAlpha( Stump and 140 or 70 )
		p:SetEndAlpha( 0 )
		p:SetStartSize( Stump and 6 or 4 )
		p:SetEndSize( Stump and math.Rand( 35, 55 ) or math.Rand( 20, 30 ) )
		p:SetRoll( math.Rand( 0, 360 ) )
		p:SetRollDelta( math.Rand( -0.6, 0.6 ) )
		p:SetColor( Dark, Dark, Dark )
	end

	if Stump and math.random() < 0.3 then
		local f = Em:Add( "effects/lvs_base/flamelet"..math.random( 1, 5 ), Pos + Dir * 3 )

		if f then
			local Size = math.Rand( 8, 14 )

			f:SetVelocity( Vel + Dir * 40 + Vector( 0, 0, 50 ) )
			f:SetDieTime( math.Rand( 0.2, 0.35 ) )
			f:SetStartAlpha( 255 )
			f:SetEndAlpha( 0 )
			f:SetStartSize( Size )
			f:SetEndSize( Size * 0.3 )
			f:SetRoll( math.Rand( 0, 360 ) )
			f:SetRollDelta( math.Rand( -3, 3 ) )
			f:SetColor( 255, 255, 255 )
		end
	end

	Em:Finish()
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

