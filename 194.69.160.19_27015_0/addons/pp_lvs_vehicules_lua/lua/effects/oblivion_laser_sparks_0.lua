-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/effects/oblivion_laser_sparks.lua
-- Laser impact, Oblivion (2013) style: every bolt hits like a small explosive round.
--   flash      white-hot core with a plasma tint and a wide orange bloom, a punch of light
--   sparks     the big, long, bright welding sparks that bounce around (the film's signature)
--   geyser     ground / rock is thrown up in a narrow column along the surface normal
--   debris     chunks of the surface (cement / wood / tile / glass flecks), some still glowing
--   plume      a dust cloud in the colour of the surface that hangs in the air
--   burn       a glowing molten spot + dark smoke rising from it, shock ring on the surface
-- What gets thrown depends on the surface: soft ground = big dirt geyser, stone = grey dust and
-- chips, metal = mostly sparks and molten glow, wood = splinters.
-- Flags 1 = hit a living thing: blood, burn smoke and a smaller flash instead.
-- Data: Origin, Normal, Start (bolt colour), Flags, Color (blood colour + 1), SurfaceProp

local Glow = "sprites/light_glow02_add"

local Budget = { t = 0, n = 0 }
local Ring = "effects/select_ring"

local function SmokeSprite()
	return string.format( "particle/smokesprites_%04d", math.random( 1, 9 ) )
end

-- surface profiles
local SOFT, STONE, METAL, WOOD, GLASS = 1, 2, 3, 4, 5

-- (built one by one: a MAT_ constant missing in some branch must not break the file)
local Kinds = {}

local function Kind( kind, ... )
	for _, m in pairs( { ... } ) do
		Kinds[ m ] = kind
	end
end

Kind( SOFT, MAT_DIRT, MAT_GRASS, MAT_SAND, MAT_FOLIAGE, MAT_SNOW, MAT_SLOSH, MAT_ANTLION, MAT_EGGSHELL )
Kind( METAL, MAT_METAL, MAT_GRATE, MAT_VENT, MAT_COMPUTER, MAT_CLIP )
Kind( WOOD, MAT_WOOD )
Kind( GLASS, MAT_GLASS )

local Profiles = {
	[SOFT]  = { dust = Color( 120, 100, 72 ), chunk = Color( 70, 55, 40 ),   flecks = { "effects/fleck_cement1", "effects/fleck_cement2" }, geyser = 1.0, sparks = 0.8 },
	[STONE] = { dust = Color( 150, 145, 138 ), chunk = Color( 105, 100, 95 ), flecks = { "effects/fleck_cement1", "effects/fleck_cement2" }, geyser = 0.6, sparks = 1.0 },
	[METAL] = { dust = Color( 95, 95, 95 ),   chunk = Color( 80, 80, 80 ),    flecks = { "effects/fleck_tile1", "effects/fleck_tile2" },     geyser = 0,   sparks = 1.5 },
	[WOOD]  = { dust = Color( 125, 95, 65 ),  chunk = Color( 110, 80, 50 ),   flecks = { "effects/fleck_wood1", "effects/fleck_wood2" },     geyser = 0.4, sparks = 0.7 },
	[GLASS] = { dust = Color( 200, 210, 215 ), chunk = Color( 210, 225, 230 ), flecks = { "effects/fleck_glass1", "effects/fleck_glass2", "effects/fleck_glass3" }, geyser = 0.2, sparks = 1.0 },
}

local SandCol = Color( 175, 155, 118 )
local SnowCol = Color( 230, 235, 240 )
local GrassCol = Color( 100, 92, 62 )

local function Flash( emitter, Pos, r, g, b, Size, Life )
	local p = emitter:Add( Glow, Pos )

	if not p then return end

	p:SetDieTime( Life )
	p:SetStartAlpha( 255 )
	p:SetEndAlpha( 0 )
	p:SetStartSize( Size )
	p:SetEndSize( Size * 0.2 )
	p:SetColor( r, g, b )
end

--------------------------------------------------------------------
-- parts
--------------------------------------------------------------------
-- the film's big sparks: long, bright, white-yellow when fresh, orange when cooling, they bounce
local function BigSparks( emitter, Pos, Dir, Count )
	for i = 1, Count do
		local p = emitter:Add( "effects/spark", Pos + Dir )

		if p then
			local heat = math.Rand( 0, 1 )

			p:SetVelocity( (Dir * math.Rand( 0.6, 1.5 ) + VectorRand() * 1.1):GetNormalized() * math.Rand( 250, 950 ) )
			p:SetDieTime( math.Rand( 0.35, 1.0 ) )
			p:SetStartAlpha( 255 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( math.Rand( 1.5, 3.2 ) )
			p:SetEndSize( 0 )
			p:SetStartLength( math.Rand( 10, 26 ) )
			p:SetEndLength( 2 )
			p:SetColor( 255, Lerp( heat, 250, 140 ), Lerp( heat, 195, 45 ) )
			p:SetGravity( Vector( 0, 0, -600 ) )
			p:SetAirResistance( 30 )
			p:SetCollide( true )
			p:SetBounce( 0.35 )
		end
	end

	-- a few very long, fast streaks that shoot far out
	for i = 1, math.ceil( Count / 6 ) do
		local s = emitter:Add( "effects/spark", Pos + Dir )

		if s then
			s:SetVelocity( (Dir * 0.5 + VectorRand() * 1.1):GetNormalized() * math.Rand( 900, 1500 ) )
			s:SetDieTime( math.Rand( 0.15, 0.3 ) )
			s:SetStartAlpha( 255 )
			s:SetEndAlpha( 0 )
			s:SetStartSize( 2.5 )
			s:SetEndSize( 0 )
			s:SetStartLength( 60 )
			s:SetEndLength( 10 )
			s:SetColor( 255, 235, 190 )
			s:SetGravity( Vector( 0, 0, -300 ) )
		end
	end
end

-- material thrown up in a narrow column (soft ground the most)
local function Geyser( emitter, Pos, Dir, Prof, Amount )
	if Amount <= 0 then return end

	for i = 1, math.ceil( 5 * Amount ) do
		local p = emitter:Add( SmokeSprite(), Pos + Dir * 4 )

		if p then
			p:SetVelocity( (Dir + VectorRand() * 0.25):GetNormalized() * math.Rand( 180, 460 ) * Amount )
			p:SetDieTime( math.Rand( 0.8, 1.4 ) )
			p:SetStartAlpha( 170 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( math.Rand( 5, 9 ) )
			p:SetEndSize( math.Rand( 26, 40 ) )
			p:SetRoll( math.Rand( 0, 360 ) )
			p:SetRollDelta( math.Rand( -1, 1 ) )
			p:SetGravity( Vector( 0, 0, -380 ) )
			p:SetAirResistance( 70 )
			p:SetColor( Prof.dust.r, Prof.dust.g, Prof.dust.b )
		end
	end
end

-- chunks of the surface; a few of them are still glowing hot
local function Debris( emitter, Pos, Dir, Prof, Count )
	for i = 1, Count do
		local Hot = math.random() < 0.3
		local p = emitter:Add( Prof.flecks[ math.random( 1, #Prof.flecks ) ], Pos + Dir * 2 )

		if p then
			p:SetVelocity( (Dir * math.Rand( 0.7, 1.4 ) + VectorRand() * 0.8):GetNormalized() * math.Rand( 200, 520 ) )
			p:SetDieTime( math.Rand( 1.2, 2.2 ) )
			p:SetStartAlpha( 255 )
			p:SetEndAlpha( 0 )

			local sz = math.Rand( 1.5, 3.5 )

			p:SetStartSize( sz )
			p:SetEndSize( sz )
			p:SetRoll( math.Rand( 0, 360 ) )
			p:SetRollDelta( math.Rand( -8, 8 ) )
			p:SetGravity( Vector( 0, 0, -700 ) )
			p:SetCollide( true )
			p:SetBounce( 0.3 )

			if Hot then
				p:SetColor( 255, 140, 60 )
			else
				p:SetColor( Prof.chunk.r, Prof.chunk.g, Prof.chunk.b )
			end
		end

		-- the hot ones leave a glow behind
		if Hot then
			local e = emitter:Add( Glow, Pos + Dir * 2 )

			if e then
				e:SetVelocity( (Dir + VectorRand() * 0.9):GetNormalized() * math.Rand( 120, 320 ) )
				e:SetDieTime( math.Rand( 0.8, 1.5 ) )
				e:SetStartAlpha( 255 )
				e:SetEndAlpha( 0 )
				e:SetStartSize( math.Rand( 4, 7 ) )
				e:SetEndSize( 0 )
				e:SetColor( 255, 140, 50 )
				e:SetGravity( Vector( 0, 0, -500 ) )
				e:SetCollide( true )
				e:SetBounce( 0.4 )
			end
		end
	end
end

-- the dust cloud that hangs in the air, plus dark smoke from the burn
local function Plume( emitter, Pos, Dir, Prof, Big )
	for i = 1, Big and 2 or 1 do
		local d = emitter:Add( SmokeSprite(), Pos + Dir * 8 + VectorRand() * 6 )

		if d then
			d:SetVelocity( Dir * math.Rand( 40, 90 ) + VectorRand() * 30 + Vector( 0, 0, 15 ) )
			d:SetDieTime( math.Rand( 1.6, 2.8 ) )
			d:SetStartAlpha( Big and 120 or 80 )
			d:SetEndAlpha( 0 )
			d:SetStartSize( 14 )
			d:SetEndSize( math.Rand( 60, 95 ) )
			d:SetRoll( math.Rand( 0, 360 ) )
			d:SetRollDelta( math.Rand( -0.4, 0.4 ) )
			d:SetAirResistance( 90 )
			d:SetGravity( Vector( 0, 0, 12 ) )
			d:SetColor( Prof.dust.r, Prof.dust.g, Prof.dust.b )
		end
	end

	local s = emitter:Add( SmokeSprite(), Pos + Dir * 5 )

	if s then
		s:SetVelocity( Dir * 25 + Vector( 0, 0, math.Rand( 45, 80 ) ) )
		s:SetDieTime( math.Rand( 1.5, 2.5 ) )
		s:SetStartAlpha( 110 )
		s:SetEndAlpha( 0 )
		s:SetStartSize( 8 )
		s:SetEndSize( math.Rand( 45, 70 ) )
		s:SetRoll( math.Rand( 0, 360 ) )
		s:SetRollDelta( math.Rand( -0.6, 0.6 ) )
		s:SetAirResistance( 40 )
		s:SetColor( 38, 36, 34 )
	end
end

local function MoltenSpot( emitter, Pos, Dir, Size )
	local spot = emitter:Add( Glow, Pos + Dir * 1.5 )

	if spot then
		spot:SetDieTime( math.Rand( 0.8, 1.2 ) )
		spot:SetStartAlpha( 230 )
		spot:SetEndAlpha( 0 )
		spot:SetStartSize( Size )
		spot:SetEndSize( Size * 0.3 )
		spot:SetColor( 255, 105, 25 )
	end
end

--------------------------------------------------------------------
function EFFECT:Init( data )
	local Pos = data:GetOrigin()
	local Dir = data:GetNormal()
	local Flesh = data:GetFlags() == 1
	local C = data:GetStart()

	if C:IsZero() then C = Vector( 150, 195, 255 ) end

	-- what was hit
	local Kind = STONE
	local Prof

	if not Flesh then
		local sd = util.GetSurfaceData( data:GetSurfaceProp() )
		local Mat = sd and sd.material

		Kind = Kinds[ Mat ] or STONE
		Prof = table.Copy( Profiles[ Kind ] )

		if Mat == MAT_SAND then Prof.dust = SandCol end
		if Mat == MAT_SNOW then Prof.dust = SnowCol end
		if Mat == MAT_GRASS or Mat == MAT_FOLIAGE then Prof.dust = GrassCol end
	end

	-- level of detail: many drones firing at once must not cost too much
	--   near  everything,  far (> 2000)  fewer sparks, no debris / ring / light,  very far (> 5000)  flash only
	local Dist = EyePos():Distance( Pos )
	local Now = CurTime()

	if Now - Budget.t > 0.1 then
		Budget.t = Now
		Budget.n = 0
	end

	Budget.n = Budget.n + 1

	local Far = Dist > 2000 or Budget.n > 8
	local VeryFar = Dist > 5000 or Budget.n > 20

	local emitter = ParticleEmitter( Pos, false )
	local emitter3D = (not Far) and ParticleEmitter( Pos, true ) or nil

	if IsValid( emitter ) then
		-- 1) flash: orange bloom, plasma tint, white-hot centre
		Flash( emitter, Pos + Dir * 2, 255, 165, 80, Flesh and 90 or 190, 0.18 )
		Flash( emitter, Pos + Dir * 3, C.x, C.y, C.z, Flesh and 70 or 120, 0.12 )
		Flash( emitter, Pos + Dir * 4, 255, 250, 235, Flesh and 35 or 75, 0.07 )

		if VeryFar then
			-- nothing else is visible from that far
		elseif Far then
			BigSparks( emitter, Pos, Dir, Flesh and 4 or math.floor( 10 * (Prof and Prof.sparks or 1) ) )

			if Prof then
				Geyser( emitter, Pos, Dir, Prof, Prof.geyser * 0.6 )
				Plume( emitter, Pos, Dir, Prof, false )
			end
		elseif Flesh then
			-- burnt flesh: thick smoke that rises from the wound
			for i = 1, 4 do
				local s = emitter:Add( SmokeSprite(), Pos + Dir * 3 + VectorRand() * 4 )

				if s then
					s:SetVelocity( Dir * math.Rand( 20, 60 ) + VectorRand() * 20 + Vector( 0, 0, math.Rand( 35, 70 ) ) )
					s:SetDieTime( math.Rand( 1.2, 2.2 ) )
					s:SetStartAlpha( math.Rand( 110, 150 ) )
					s:SetEndAlpha( 0 )
					s:SetStartSize( math.Rand( 6, 10 ) )
					s:SetEndSize( math.Rand( 40, 60 ) )
					s:SetRoll( math.Rand( 0, 360 ) )
					s:SetRollDelta( math.Rand( -0.8, 0.8 ) )
					s:SetAirResistance( 50 )

					local g = math.random( 55, 80 )

					s:SetColor( g, g - 3, g - 6 )
				end
			end

			MoltenSpot( emitter, Pos, Dir, 26 )
			BigSparks( emitter, Pos, Dir, 8 )
		else
			-- 2) the big sparks
			BigSparks( emitter, Pos, Dir, math.floor( 24 * Prof.sparks ) )

			-- 3) ground thrown up
			Geyser( emitter, Pos, Dir, Prof, Prof.geyser )

			-- 4) chunks
			Debris( emitter, Pos, Dir, Prof, Kind == METAL and 3 or 7 )

			-- 5) molten spot (bigger on metal) + dust cloud + smoke
			MoltenSpot( emitter, Pos, Dir, Kind == METAL and 34 or 22 )
			Plume( emitter, Pos, Dir, Prof, Kind == SOFT )
		end

		emitter:Finish()
	end

	-- shock ring lying flat on the surface (a 3D particle faces along the Forward of its angle)
	if IsValid( emitter3D ) then
		local ring = emitter3D:Add( Ring, Pos + Dir * 2 )

		if ring then
			ring:SetAngles( Dir:Angle() )
			ring:SetDieTime( 0.2 )
			ring:SetStartAlpha( 200 )
			ring:SetEndAlpha( 0 )
			ring:SetStartSize( 6 )
			ring:SetEndSize( Flesh and 30 or 65 )
			ring:SetColor( 255, 220, 180 )
		end

		emitter3D:Finish()
	end

	-- blood: a proper spray + impact, in the blood colour of what was hit (sent as colour + 1, 0 = does not bleed)
	local Blood = data:GetColor() - 1

	if Flesh and Blood >= 0 and not VeryFar then
		local b = EffectData()
		b:SetOrigin( Pos )
		b:SetNormal( Dir )
		b:SetColor( Blood )
		b:SetScale( 1 )
		util.Effect( "BloodImpact", b )

		local s = EffectData()
		s:SetOrigin( Pos )
		s:SetNormal( Dir )
		s:SetColor( Blood )
		s:SetScale( 7 )
		s:SetFlags( 7 ) -- drops + gore + cloud
		util.Effect( "bloodspray", s )
	end

	-- the punch of light on the surroundings (only some hits, dynamic lights are limited)
	if not Far and math.random() < 0.6 then
		local dl = DynamicLight( math.random( 3000, 3020 ) )

		if dl then
			dl.pos = Pos + Dir * 10
			dl.r = 255
			dl.g = 185
			dl.b = 120
			dl.brightness = 4
			dl.decay = 3000
			dl.size = 260
			dl.dietime = CurTime() + 0.15
		end
	end

	-- a small jolt when it hits right next to you
	local ply = LocalPlayer()

	if IsValid( ply ) and ply:GetPos():DistToSqr( Pos ) < 250000 then
		util.ScreenShake( Pos, 2, 25, 0.18, 400 )
	end
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

