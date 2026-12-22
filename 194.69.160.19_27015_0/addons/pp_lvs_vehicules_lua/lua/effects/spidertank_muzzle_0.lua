-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/effects/spidertank_muzzle.lua
local FLASH = { "effects/muzzleflash1", "effects/muzzleflash2", "effects/muzzleflash3", "effects/muzzleflash4" }

local KIND = {
	[ 1 ] = { size = 95, len = 7, speed = 900, smoke = 26, smokeSize = 150, smokeLife = 3.2, sparks = 22, light = 520, side = true, heat = true, dust = true },
	[ 2 ] = { size = 30, len = 4, speed = 260, smoke = 4, smokeSize = 34, smokeLife = 0.9, sparks = 5, light = 180, shells = true },
	[ 3 ] = { size = 30, len = 3, speed = 240, smoke = 3, smokeSize = 32, smokeLife = 0.9, sparks = 5, light = 170 },
}

function EFFECT:Init( data )
	local Pos = data:GetOrigin()
	local Dir = data:GetNormal()
	local Tank = data:GetEntity()
	local K = KIND[ data:GetFlags() ] or KIND[ 3 ]

	if Dir:LengthSqr() < 0.5 then return end

	if IsValid( Tank ) and Tank.ST_AddHeat then Tank:ST_AddHeat( data:GetFlags() ) end

	local Vel = IsValid( Tank ) and Tank:GetVelocity() or Vector( 0, 0, 0 )
	local Ang = Dir:Angle()
	local Right, Up = Ang:Right(), Ang:Up()

	local Em = ParticleEmitter( Pos, false )

	if not Em then return end

	for i = 0, K.len do
		local f = i / K.len
		local p = Em:Add( FLASH[ math.random( #FLASH ) ], Pos + Dir * f * K.size * 1.2 )

		if p then
			p:SetVelocity( Vel + Dir * K.speed * (0.4 + f) )
			p:SetDieTime( K.side and 0.11 or 0.05 )
			p:SetStartAlpha( 255 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( K.size * (1.1 - f * 0.7) )
			p:SetEndSize( K.size * 0.35 )
			p:SetRoll( math.Rand( 0, 360 ) )
			p:SetColor( 255, 225, 170 )
		end
	end

	if K.side then
		for side = -1, 1, 2 do
			for i = 1, 3 do
				local p = Em:Add( FLASH[ math.random( #FLASH ) ], Pos + Right * side * i * 14 )

				if p then
					p:SetVelocity( Vel + Right * side * 500 + Dir * 120 )
					p:SetDieTime( 0.1 )
					p:SetStartAlpha( 230 )
					p:SetEndAlpha( 0 )
					p:SetStartSize( 50 - i * 8 )
					p:SetEndSize( 20 )
					p:SetRoll( math.Rand( 0, 360 ) )
					p:SetColor( 255, 210, 150 )
				end
			end
		end
	end

	if K.heat then
		local p = Em:Add( "sprites/heatwave", Pos + Dir * 40 )

		if p then
			p:SetVelocity( Vel + Dir * 200 )
			p:SetDieTime( 0.5 )
			p:SetStartAlpha( 255 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( 110 )
			p:SetEndSize( 160 )
		end
	end

	for i = 1, K.smoke do
		local p = Em:Add( "particle/particle_smokegrenade", Pos + Dir * math.Rand( 0, K.size ) )

		if p then
			local Spread = VectorRand() * 0.35

			p:SetVelocity( Vel * 0.5 + (Dir + Spread):GetNormalized() * math.Rand( 0.2, 1 ) * K.speed * 0.6 )
			p:SetAirResistance( K.side and 180 or 250 )
			p:SetGravity( Vector( 0, 0, math.Rand( 6, 25 ) ) )
			p:SetDieTime( K.smokeLife * math.Rand( 0.6, 1 ) )
			p:SetStartAlpha( K.side and 150 or 90 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( K.smokeSize * 0.2 )
			p:SetEndSize( K.smokeSize * math.Rand( 0.7, 1.2 ) )
			p:SetRoll( math.Rand( 0, 360 ) )
			p:SetRollDelta( math.Rand( -0.6, 0.6 ) )

			local g = math.random( 150, 185 )

			p:SetColor( g, g, g - 6 )
		end
	end

	for i = 1, K.sparks do
		local p = Em:Add( "effects/spark", Pos )

		if p then
			p:SetVelocity( Vel + (Dir + VectorRand() * 0.4):GetNormalized() * math.Rand( 300, 900 ) * (K.side and 1.4 or 1) )
			p:SetDieTime( math.Rand( 0.1, 0.35 ) )
			p:SetStartAlpha( 255 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( K.side and 3 or 1.5 )
			p:SetEndSize( 0 )
			p:SetStartLength( 12 )
			p:SetEndLength( 2 )
			p:SetGravity( Vector( 0, 0, -400 ) )
			p:SetColor( 255, 200, 120 )
		end
	end

	if K.shells then
		local p = Em:Add( "effects/spark", Pos - Dir * 30 + Right * 6 )

		if p then
			p:SetVelocity( Vel + Right * math.Rand( 120, 200 ) + Up * math.Rand( 60, 140 ) )
			p:SetDieTime( 0.8 )
			p:SetStartAlpha( 255 )
			p:SetEndAlpha( 255 )
			p:SetStartSize( 1.2 )
			p:SetEndSize( 1.2 )
			p:SetStartLength( 3 )
			p:SetEndLength( 3 )
			p:SetGravity( Vector( 0, 0, -600 ) )
			p:SetCollide( true )
			p:SetBounce( 0.4 )
			p:SetColor( 200, 160, 70 )
		end
	end

	if K.dust then
		local tr = util.TraceLine( { start = Pos, endpos = Pos - Vector( 0, 0, 220 ), mask = MASK_SOLID_BRUSHONLY } )

		if tr.Hit then
			local Ground = tr.HitPos + tr.HitNormal * 4
			local f = 1 - tr.Fraction

			for i = 1, 20 do
				local a = (i / 20) * math.pi * 2
				local Out = Vector( math.cos( a ), math.sin( a ), 0 )
				local p = Em:Add( "particle/particle_smokegrenade", Ground )

				if p then
					p:SetVelocity( Out * math.Rand( 300, 600 ) * (0.4 + f) + Dir * 200 )
					p:SetAirResistance( 160 )
					p:SetDieTime( math.Rand( 1.2, 2.2 ) )
					p:SetStartAlpha( 100 * (0.3 + f) )
					p:SetEndAlpha( 0 )
					p:SetStartSize( 20 )
					p:SetEndSize( 90 )
					p:SetRoll( math.Rand( 0, 360 ) )
					p:SetColor( 160, 145, 125 )
				end
			end
		end
	end

	Em:Finish()

	local dl = DynamicLight( IsValid( Tank ) and Tank:EntIndex() + 4096 * data:GetFlags() or 0 )

	if dl then
		dl.pos = Pos + Dir * 20
		dl.r, dl.g, dl.b = 255, 190, 110
		dl.brightness = K.side and 5 or 2
		dl.size = K.light
		dl.decay = K.light * (K.side and 6 or 14)
		dl.dietime = CurTime() + (K.side and 0.15 or 0.05)
	end
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

