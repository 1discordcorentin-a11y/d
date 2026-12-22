-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/effects/spidertank_impact.lua
local CLASS = {
	[ MAT_METAL ] = "metal", [ MAT_VENT ] = "metal", [ MAT_GRATE ] = "metal", [ MAT_COMPUTER ] = "metal",
	[ MAT_WOOD ] = "wood",
	[ MAT_GLASS ] = "glass",
	[ MAT_FLESH ] = "flesh", [ MAT_BLOODYFLESH ] = "flesh", [ MAT_ALIENFLESH ] = "flesh", [ MAT_ANTLION ] = "flesh",
	[ MAT_DIRT ] = "soil", [ MAT_SAND ] = "soil", [ MAT_GRASS ] = "soil", [ MAT_FOLIAGE ] = "soil", [ MAT_SNOW or -1 ] = "soil",
}

local LOOK = {
	hard = { dust = Vector( 175, 172, 165 ), fleck = "effects/fleck_cement", decal = "Impact.Concrete", sound = "physics/concrete/concrete_impact_bullet", n = 4 },
	soil = { dust = Vector( 140, 118, 90 ), fleck = "effects/fleck_cement", decal = "Impact.Sand", sound = "physics/surfaces/sand_impact_bullet", n = 4 },
	metal = { dust = Vector( 120, 120, 125 ), fleck = "effects/fleck_cement", decal = "Impact.Metal", sound = "physics/metal/metal_solid_impact_bullet", n = 4 },
	wood = { dust = Vector( 150, 120, 85 ), fleck = "effects/fleck_wood", decal = "Impact.Wood", sound = "physics/wood/wood_solid_impact_bullet", n = 5 },
	glass = { dust = Vector( 200, 210, 215 ), fleck = "effects/fleck_glass", decal = "Impact.Glass", sound = "physics/glass/glass_impact_bullet", n = 4 },
	flesh = { dust = Vector( 120, 20, 15 ), fleck = "effects/fleck_cement", decal = "Blood", sound = "physics/flesh/flesh_impact_bullet", n = 5 },
}

local GLOW = Material( "sprites/light_glow02_add" )

local function Puff( Em, Pos, Vel, Size, Life, Col, Alpha, Res )
	local p = Em:Add( "particle/particle_smokegrenade", Pos )

	if not p then return end

	p:SetVelocity( Vel )
	p:SetAirResistance( Res or 200 )
	p:SetGravity( Vector( 0, 0, -20 ) )
	p:SetDieTime( Life )
	p:SetStartAlpha( Alpha )
	p:SetEndAlpha( 0 )
	p:SetStartSize( Size * 0.25 )
	p:SetEndSize( Size )
	p:SetRoll( math.Rand( 0, 360 ) )
	p:SetRollDelta( math.Rand( -0.5, 0.5 ) )
	p:SetColor( Col.x, Col.y, Col.z )
end

local function Chips( Em, Pos, N, Count, Speed, Mat, Col, Size )
	for i = 1, Count do
		local p = Em:Add( Mat..math.random( 1, 2 ), Pos + N * 2 )

		if p then
			p:SetVelocity( (N * math.Rand( 0.5, 1.2 ) + VectorRand() * 0.6):GetNormalized() * Speed * math.Rand( 0.5, 1.2 ) )
			p:SetDieTime( math.Rand( 0.8, 1.8 ) )
			p:SetStartAlpha( 255 )
			p:SetEndAlpha( 255 )
			p:SetStartSize( Size * math.Rand( 0.6, 1.3 ) )
			p:SetEndSize( 0 )
			p:SetGravity( Vector( 0, 0, -700 ) )
			p:SetCollide( true )
			p:SetBounce( 0.3 )
			p:SetRoll( math.Rand( 0, 360 ) )
			p:SetRollDelta( math.Rand( -6, 6 ) )
			p:SetColor( Col.x, Col.y, Col.z )
		end
	end
end

local function Sparks( Em, Pos, N, Count, Speed, Size )
	for i = 1, Count do
		local p = Em:Add( "effects/spark", Pos )

		if p then
			p:SetVelocity( (N + VectorRand() * 0.8):GetNormalized() * Speed * math.Rand( 0.4, 1.2 ) )
			p:SetDieTime( math.Rand( 0.15, 0.6 ) )
			p:SetStartAlpha( 255 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( Size )
			p:SetEndSize( 0 )
			p:SetStartLength( Size * 6 )
			p:SetEndLength( Size )
			p:SetGravity( Vector( 0, 0, -500 ) )
			p:SetCollide( true )
			p:SetBounce( 0.4 )
			p:SetColor( 255, 205, 130 )
		end
	end
end

function EFFECT:Init( data )
	local Pos = data:GetOrigin()
	local N = data:GetNormal()
	local Dir = data:GetStart()
	local Kind = data:GetFlags()
	local Class = CLASS[ data:GetDamageType() ] or "hard"
	local L = LOOK[ Class ]

	if N:LengthSqr() < 0.5 then N = -Dir end
	if Dir:LengthSqr() < 0.5 then Dir = -N end

	N:Normalize()
	Dir:Normalize()

	local Bounce = (Dir - N * 2 * Dir:Dot( N )):GetNormalized()
	local Light = render.GetLightColor( Pos + N * 4 )
	local Lit = math.Clamp( 0.35 + (Light.x + Light.y + Light.z) * 0.6, 0.35, 1 )
	local Dust = L.dust * Lit

	self.Pos, self.N, self.Kind = Pos, N, Kind
	self.Born = CurTime()
	self.Life = Kind == 4 and 0.45 or 0.08

	self:SetRenderBoundsWS( Pos - Vector( 400, 400, 400 ), Pos + Vector( 400, 400, 400 ) )

	local Em = ParticleEmitter( Pos, false )

	if not Em then return end

	if Kind <= 2 then
		local Heavy = Kind == 2
		local Sc = Heavy and 1.5 or 1

		if Class == "flesh" then
			local fx = EffectData()
			fx:SetOrigin( Pos )
			fx:SetNormal( N )
			util.Effect( "BloodImpact", fx )
		else

			for i = 1, Heavy and 4 or 2 do
				Puff( Em, Pos + N * 3, (N * math.Rand( 40, 110 ) + Bounce * math.Rand( 20, 80 )) * Sc, 34 * Sc, math.Rand( 0.6, 1.2 ), Dust, 110, 260 )
			end

			Chips( Em, Pos, (N + Bounce * 0.5):GetNormalized(), math.random( 3, 6 ) * (Heavy and 2 or 1), 220 * Sc, L.fleck, Dust, 1.6 * Sc )

			if Class == "soil" then

				for i = 1, Heavy and 5 or 3 do
					Puff( Em, Pos, (N * math.Rand( 120, 260 ) + VectorRand() * 40) * Sc, 22 * Sc, math.Rand( 0.5, 0.9 ), Dust * 0.85, 160, 180 )
				end
			end
		end

		if Class == "metal" then
			Sparks( Em, Pos, (N + Bounce):GetNormalized(), Heavy and 14 or 8, 520, Heavy and 2.2 or 1.6 )

			if math.random() < 0.35 then
				PPLVSAudio.Play( "weapons/fx/rics/ric"..math.random( 1, 5 )..".wav", Pos, 72, math.random( 90, 115 ), 0.6 )
			end
		end

		local p = Em:Add( "sprites/light_glow02_add", Pos + N * 2 )

		if p then
			p:SetDieTime( 0.06 )
			p:SetStartAlpha( 220 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( 14 * Sc )
			p:SetEndSize( 4 )
			p:SetColor( 255, 190, 120 )
		end

		PPLVSAudio.Play( L.sound..math.random( 1, L.n )..".wav", Pos, 70, math.random( 92, 108 ), Heavy and 0.75 or 0.55 )
		util.Decal( L.decal, Pos + N * 4, Pos - N * 8 )

	elseif Kind == 3 then

		for i = 1, 10 do
			Puff( Em, Pos + N * 4, (N * math.Rand( 80, 300 ) + VectorRand() * 90), 90, math.Rand( 1.2, 2.5 ), Dust, 160, 160 )
		end

		Chips( Em, Pos, N, 28, 520, L.fleck, Dust, 3 )
		Sparks( Em, Pos, N, 24, 700, 2.5 )

		PPLVSAudio.Play( "physics/concrete/concrete_break"..math.random( 2, 3 )..".wav", Pos, 95, math.random( 75, 90 ), 1 )
		util.Decal( "Scorch", Pos + N * 4, Pos - N * 8 )

	elseif Kind == 4 then

		for i = 1, 16 do
			local p = Em:Add( "particles/flamelet"..math.random( 1, 5 ), Pos + N * 20 )

			if p then
				p:SetVelocity( (N * 0.8 + VectorRand()):GetNormalized() * math.Rand( 150, 520 ) )
				p:SetAirResistance( 260 )
				p:SetDieTime( math.Rand( 0.35, 0.7 ) )
				p:SetStartAlpha( 255 )
				p:SetEndAlpha( 0 )
				p:SetStartSize( math.Rand( 40, 70 ) )
				p:SetEndSize( math.Rand( 90, 150 ) )
				p:SetRoll( math.Rand( 0, 360 ) )
				p:SetRollDelta( math.Rand( -2, 2 ) )
			end
		end

		for i = 1, 14 do
			local p = Em:Add( "particle/particle_smokegrenade", Pos + N * 30 )

			if p then
				p:SetVelocity( N * math.Rand( 120, 380 ) + VectorRand() * 120 )
				p:SetAirResistance( 70 )
				p:SetGravity( Vector( 0, 0, math.Rand( 30, 70 ) ) )
				p:SetDieTime( math.Rand( 4, 7 ) )
				p:SetStartAlpha( 200 )
				p:SetEndAlpha( 0 )
				p:SetStartSize( 50 )
				p:SetEndSize( math.Rand( 220, 320 ) )
				p:SetRoll( math.Rand( 0, 360 ) )
				p:SetRollDelta( math.Rand( -0.3, 0.3 ) )

				local g = math.random( 35, 60 )

				p:SetColor( g, g, g )
			end
		end

		local Ang = N:Angle()
		local R, U = Ang:Right(), Ang:Up()

		for i = 1, 28 do
			local a = (i / 28) * math.pi * 2
			local Out = R * math.cos( a ) + U * math.sin( a )

			Puff( Em, Pos + N * 10, Out * math.Rand( 500, 900 ) + N * 40, 120, math.Rand( 1.5, 2.6 ), Dust, 140, 150 )
		end

		Chips( Em, Pos, N, 40, 900, L.fleck, Dust, 4 )
		Sparks( Em, Pos, N, 40, 1100, 3 )

		local dl = DynamicLight( 0x5354 + math.random( 0, 100 ) )

		if dl then
			dl.pos = Pos + N * 30
			dl.r, dl.g, dl.b = 255, 160, 80
			dl.brightness = 6
			dl.size = 700
			dl.decay = 2400
			dl.dietime = CurTime() + 0.35
		end
	end

	Em:Finish()
end

function EFFECT:Think()
	return CurTime() - self.Born < self.Life
end

function EFFECT:Render()
	if self.Kind ~= 4 then return end

	local f = (CurTime() - self.Born) / self.Life

	render.SetMaterial( GLOW )
	render.DrawSprite( self.Pos + self.N * 30, 500 * (1 - f), 500 * (1 - f), Color( 255, 190, 120, 255 * (1 - f) ^ 2 ) )
end

