-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/effects/cephpinger_plasma_impact.lua
local SND = "cephpinger/plasma_explosion.wav"

local MatShell = Material( "cephpinger/emp/emp_shell" )
local MatRing = Material( "cephpinger/emp/emp_ring" )
local MatFire = Material( "cephpinger/plasma/plasma_fireball" )

local SHELL = { lat = 10, lon = 18, wobble = 0.1, fresnel = 0.1 }

local MatCurtain = Material( "cephpinger/plasma/plasma_curtain" )

CEPHPINGER = CEPHPINGER or {}
CEPHPINGER.SplashFX = CEPHPINGER.SplashFX or {}

local SplashFX = CEPHPINGER.SplashFX

hook.Add( "PostDrawTranslucentRenderables", "cephpinger_splash", function( Depth, Sky )
	if Depth or Sky or not next( SplashFX ) then return end

	for fx in pairs( SplashFX ) do
		if fx.Start and CurTime() - fx.Start < 0.65 and fx.DrawBall then
			fx:DrawBall()
		else
			SplashFX[ fx ] = nil
		end
	end
end )

local SOFT = { [ MAT_DIRT ] = true, [ MAT_GRASS ] = true, [ MAT_FOLIAGE ] = true, [ MAT_SAND ] = true, [ MAT_SNOW ] = true, [ MAT_SLOSH ] = true }

local DUST = {
	[ MAT_DIRT ] = Color( 105, 92, 75 ),
	[ MAT_GRASS ] = Color( 100, 92, 74 ),
	[ MAT_FOLIAGE ] = Color( 100, 92, 74 ),
	[ MAT_SAND ] = Color( 150, 135, 105 ),
	[ MAT_SNOW ] = Color( 210, 215, 220 ),
	[ MAT_SLOSH ] = Color( 80, 70, 58 ),
}

local BITS = {
	[ MAT_GRASS ] = Color( 70, 85, 45 ),
	[ MAT_FOLIAGE ] = Color( 70, 85, 45 ),
	[ MAT_DIRT ] = Color( 75, 60, 45 ),
	[ MAT_SAND ] = Color( 140, 120, 90 ),
	[ MAT_SNOW ] = Color( 230, 235, 240 ),
}

function EFFECT:InitSplash( Pos, N )
	local tr = util.TraceLine( { start = Pos + N * 10, endpos = Pos - N * 24, mask = MASK_SOLID_BRUSHONLY } )
	local Mat = tr.Hit and tr.MatType or MAT_CONCRETE
	local Soft = SOFT[ Mat ]

	self.Splash = true
	self.Pos = Pos
	self.N = N
	self.Start = CurTime()
	self.Life = 3.5
	self.NextSmoke = 0
	self.Seed = math.Rand( 0, 1 )
	self.Emitter = ParticleEmitter( Pos, false )

	self:SetRenderBoundsWS( Pos - Vector( 500, 500, 500 ), Pos + Vector( 500, 500, 500 ) )

	PPLVSAudio.Play( SND, Pos, 92, math.random( 115, 128 ), 0.75 )

	if tr.Hit then util.Decal( "CephPlasmaScorch", Pos + N * 8, Pos - N * 16 ) end

	local dl = DynamicLight( math.random( 20000, 29999 ) )

	if dl then
		dl.pos = Pos + N * 50
		dl.r, dl.g, dl.b = 150, 140, 255
		dl.brightness = 3.2
		dl.decay = 1800
		dl.size = 460
		dl.dietime = CurTime() + 0.5
	end

	local Side = N:Cross( Vector( 1, 0, 0 ) )

	if Side:LengthSqr() < 0.01 then Side = N:Cross( Vector( 0, 1, 0 ) ) end

	Side:Normalize()

	self.Side, self.Fwd = Side, Side:Cross( N )
	self.NextArc = 0

	local em = self.Emitter

	if not em then return end

	local Curtains = {}

	for i = 1, 8 do
		local a = math.Rand( 0, math.pi * 2 )
		local Out = Side * math.cos( a ) + self.Fwd * math.sin( a )

		Curtains[ i ] = {
			d = ( N + Out * math.Rand( 0.05, 0.5 ) ):GetNormalized(),
			len = math.Rand( 150, 270 ),
			w = math.Rand( 40, 85 ),
			t0 = math.Rand( 0, 0.05 ),
			rise = math.Rand( 0.07, 0.12 ),
			fade = math.Rand( 0.22, 0.34 ),
			seed = math.Rand( 0, 10 ),
		}
	end

	self.Curtains = Curtains

	for i = 1, 70 do
		local Dir = ( VectorRand() * 0.75 + N ):GetNormalized()
		local s = em:Add( "cephpinger/plasma/plasma_ember_blue", Pos + N * 4 + VectorRand() * 4 )

		if s then
			s:SetVelocity( Dir * math.Rand( 250, 1100 ) )
			s:SetDieTime( math.Rand( 0.3, 0.9 ) )
			s:SetStartAlpha( 255 )
			s:SetEndAlpha( 0 )
			s:SetStartSize( math.Rand( 1.5, 3.5 ) )
			s:SetEndSize( 0 )
			s:SetStartLength( math.Rand( 6, 18 ) )
			s:SetEndLength( 1 )
			s:SetColor( 225, 220, 255 )
			s:SetGravity( Vector( 0, 0, -350 ) )
			s:SetAirResistance( 60 )
			s:SetCollide( true )
			s:SetBounce( 0.3 )
		end
	end

	local Bits = BITS[ Mat ] or Color( 60, 58, 56 )

	for i = 1, Soft and 28 or 22 do
		local Dir = ( VectorRand() * 0.55 + N ):GetNormalized()
		local d = em:Add( "effects/fleck_cement"..math.random( 1, 2 ), Pos + N * 4 )

		if d then
			d:SetVelocity( Dir * math.Rand( 250, 700 ) )
			d:SetDieTime( math.Rand( 1.2, 2.4 ) )
			d:SetStartAlpha( 255 )
			d:SetEndAlpha( 0 )
			d:SetStartSize( math.Rand( 2, 7 ) )
			d:SetEndSize( 2 )
			d:SetRoll( math.Rand( -3, 3 ) )
			d:SetRollDelta( math.Rand( -10, 10 ) )
			d:SetGravity( Vector( 0, 0, -700 ) )
			d:SetCollide( true )
			d:SetBounce( 0.35 )
			d:SetColor( Bits.r, Bits.g, Bits.b )
		end
	end

	self.Mat = Mat
	self.Soft = Soft

	SplashFX[ self ] = true
end

function EFFECT:EmitDust()
	local em = self.Emitter

	if not em then return end

	local Pos, N, Soft = self.Pos, self.N, self.Soft
	local Base = DUST[ self.Mat ] or Color( 120, 116, 110 )
	local Dust = Color( Lerp( 0.55, Base.r, 175 ), Lerp( 0.55, Base.g, 175 ), Lerp( 0.55, Base.b, 178 ) )

	for i = 1, Soft and 14 or 7 do
		local Dir = ( VectorRand() * 0.8 + N ):GetNormalized()
		local p = em:Add( "particle/smokesprites_000"..math.random( 1, 9 ), Pos + N * 10 + VectorRand() * 14 )

		if p then
			p:SetVelocity( Dir * math.Rand( 90, 300 ) )
			p:SetDieTime( Soft and math.Rand( 2.5, 4.5 ) or math.Rand( 1.2, 2.2 ) )
			p:SetStartAlpha( Soft and math.Rand( 100, 140 ) or 80 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( math.Rand( 24, 40 ) )
			p:SetEndSize( Soft and math.Rand( 150, 230 ) or math.Rand( 70, 110 ) )
			p:SetRoll( math.Rand( -3, 3 ) )
			p:SetRollDelta( math.Rand( -0.5, 0.5 ) )
			p:SetColor( Dust.r, Dust.g, Dust.b )
			p:SetAirResistance( 140 )
			p:SetGravity( Vector( 0, 0, Soft and -15 or 10 ) )
			p:SetCollide( true )
		end
	end
end

function EFFECT:ThinkSplash()
	local t = CurTime() - self.Start
	local em = self.Emitter

	if not self.DustDone and t >= 0.15 then
		self.DustDone = true
		self:EmitDust()
	end

	if t > 0.65 then SplashFX[ self ] = nil end

	if t < 0.45 and CurTime() >= ( self.NextArc or 0 ) then
		self.NextArc = CurTime() + math.Rand( 0.04, 0.09 )

		local a = math.Rand( 0, math.pi * 2 )
		local Out = self.Side * math.cos( a ) + self.Fwd * math.sin( a )
		local fx = EffectData()
		fx:SetOrigin( self.Pos + self.N * 3 + Out * math.Rand( 5, 25 ) )
		fx:SetStart( self.Pos + self.N * math.Rand( 3, 30 ) + Out * math.Rand( 40, 110 ) )
		fx:SetFlags( 0 )
		util.Effect( "cephpinger_emp_zap", fx )
	end

	if em and t > 0.3 and CurTime() >= self.NextSmoke then
		self.NextSmoke = CurTime() + 0.18

		local p = em:Add( "particle/smokesprites_000"..math.random( 1, 9 ), self.Pos + self.N * 4 + VectorRand() * 6 )

		if p then
			local k = 1 - t / self.Life

			p:SetVelocity( self.N * math.Rand( 15, 35 ) + VectorRand() * 6 + Vector( 0, 0, 20 ) )
			p:SetDieTime( math.Rand( 1.5, 2.5 ) )
			p:SetStartAlpha( 70 * k )
			p:SetEndAlpha( 0 )
			p:SetStartSize( math.Rand( 6, 10 ) )
			p:SetEndSize( math.Rand( 30, 50 ) )
			p:SetRoll( math.Rand( -3, 3 ) )
			p:SetRollDelta( math.Rand( -0.6, 0.6 ) )
			p:SetColor( 150, 150, 150 )
			p:SetAirResistance( 40 )
		end
	end

	if t >= self.Life then
		if em then em:Finish() end

		self.Emitter = nil
		SplashFX[ self ] = nil

		return false
	end

	return true
end

function EFFECT:RenderSplash()
end

local function CurtainColor( u, k )
	local White = math.Clamp( 1 - u * 2.2, 0, 1 )
	local Fade = ( 1 - u ) ^ 1.3

	return Color( Lerp( White, 150, 245 ), Lerp( White, 140, 245 ), 255, 255 * k * Fade )
end

function EFFECT:DrawCurtain( C, t, Pos, N )
	local tt = t - C.t0

	if tt <= 0 then return end

	local g = math.Clamp( tt / C.rise, 0, 1 )
	local k = math.Clamp( 1 - ( tt - C.rise ) / C.fade, 0, 1 )

	if k <= 0 then return end

	g = 1 - ( 1 - g ) ^ 2

	local Len = C.len * ( 0.3 + 0.7 * g )
	local Scroll = -t * 3.2 + C.seed

	for pass = 1, 2 do
		local W = pass == 1 and C.w or C.w * 0.4
		local A = pass == 1 and k * 0.55 or k * 0.8

		render.StartBeam( 6 )

		for s = 0, 5 do
			local u = s / 5

			render.AddBeam( Pos + N * 2 + C.d * Len * u, W * ( 0.35 + 0.9 * u ), Scroll + u * 1.2, CurtainColor( u, A ) )
		end

		render.EndBeam()
	end
end

function EFFECT:DrawBall()
	local t = CurTime() - self.Start

	if t > 0.6 then return end

	local Pos, N = self.Pos, self.N

	render.SetMaterial( MatCurtain )

	for _, C in ipairs( self.Curtains or {} ) do
		self:DrawCurtain( C, t, Pos, N )
	end

	if t < 0.1 then
		local k = 1 - t / 0.1

		render.StartBeam( 3 )
		render.AddBeam( Pos + N * 1, 26 * k + 6, 0, Color( 255, 255, 255, 255 * k ) )
		render.AddBeam( Pos + N * 45, 14 * k + 4, 0.5, Color( 235, 235, 255, 200 * k ) )
		render.AddBeam( Pos + N * 110, 4, 1, Color( 200, 190, 255, 0 ) )
		render.EndBeam()
	end
end

function EFFECT:Init( data )
	local Pos = data:GetOrigin()
	local N = data:GetNormal()
	local M = math.Clamp( data:GetMagnitude(), 0.3, 2 )
	local Heavy = M > 0.9

	if not Heavy then
		self:InitSplash( Pos, N )

		return
	end

	self.Pos = Pos
	self.N = N
	self.M = M
	self.Start = CurTime()
	self.Life = 0.3 + 0.25 * M
	self.Rot = math.Rand( 0, 360 )

	self:SetRenderBoundsWS( Pos - Vector( 600, 600, 600 ), Pos + Vector( 600, 600, 600 ) )

	PPLVSAudio.Play( SND, Pos, Heavy and 110 or 88, Heavy and math.random( 82, 92 ) or math.random( 125, 140 ), Heavy and 1 or 0.6 )

	util.Decal( Heavy and "Scorch" or "FadingScorch", Pos + N * 8, Pos - N * 16 )

	local dl = DynamicLight( math.random( 20000, 29999 ) )

	if dl then
		dl.pos = Pos + N * 10
		dl.r, dl.g, dl.b = 255, 105, 35
		dl.brightness = 4 * M
		dl.decay = 1400 / M
		dl.size = 450 * M
		dl.dietime = CurTime() + 0.5
	end

	local em = ParticleEmitter( Pos, false )

	if not em then return end

	for i = 1, math.floor( 3 + 4 * M ) do
		local f = em:Add( "cephpinger/plasma/plasma_fireball", Pos + N * 8 * M + VectorRand() * 10 * M )

		if f then
			f:SetVelocity( ( VectorRand() * 0.7 + N ):GetNormalized() * math.Rand( 40, 160 ) * M )
			f:SetDieTime( math.Rand( 0.22, 0.45 ) * ( 0.7 + 0.4 * M ) )
			f:SetStartAlpha( 255 )
			f:SetEndAlpha( 0 )
			f:SetStartSize( math.Rand( 25, 45 ) * M )
			f:SetEndSize( math.Rand( 90, 150 ) * M )
			f:SetRoll( math.Rand( 0, 360 ) )
			f:SetRollDelta( math.Rand( -4, 4 ) )
			f:SetAirResistance( 200 )
		end
	end

	for i = 1, math.floor( 14 + 24 * M ) do
		local Dir = ( VectorRand() + N * 0.9 ):GetNormalized()
		local e = em:Add( "cephpinger/plasma/plasma_ember", Pos + N * 4 )

		if e then
			e:SetVelocity( Dir * math.Rand( 250, 950 ) * M )
			e:SetDieTime( math.Rand( 0.4, 1.1 ) )
			e:SetStartAlpha( 255 )
			e:SetEndAlpha( 0 )
			e:SetStartSize( math.Rand( 2, 5 ) * M )
			e:SetEndSize( 0 )
			e:SetGravity( Vector( 0, 0, -600 ) )
			e:SetAirResistance( 60 )
			e:SetCollide( true )
			e:SetBounce( 0.35 )
		end
	end

	for i = 1, math.floor( 3 + 6 * M ) do
		local p = em:Add( "particle/smokesprites_000"..math.random( 1, 9 ), Pos + N * 12 + VectorRand() * 10 * M )

		if p then
			p:SetVelocity( ( VectorRand() * 0.6 + N ):GetNormalized() * math.Rand( 40, 140 ) * M )
			p:SetDieTime( math.Rand( 1.2, 2.4 ) * M )
			p:SetStartAlpha( 80 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( 20 * M )
			p:SetEndSize( 100 * M )
			p:SetRoll( math.Rand( -3, 3 ) )
			p:SetRollDelta( math.Rand( -1, 1 ) )
			p:SetColor( 55, 40, 35 )
			p:SetAirResistance( 100 )
			p:SetGravity( Vector( 0, 0, 40 ) )
		end
	end

	em:Finish()

	if Heavy then util.ScreenShake( Pos, 6 * M, 20, 0.6, 900 * M ) end
end

function EFFECT:Think()
	if self.Splash then return self:ThinkSplash() end

	return CurTime() < self.Start + self.Life
end

function EFFECT:Render()
	if self.Splash then
		self:RenderSplash()

		return
	end

	local t = CurTime() - self.Start
	local f = math.Clamp( t / self.Life, 0, 1 )
	local A = 255 * ( 1 - f ) ^ 1.5
	local M = self.M

	render.SetMaterial( MatShell )
	CEPHPINGER.DrawSphere( self.Pos + self.N * 6 * M, ( 20 + 150 * f ^ 0.45 ) * M, t * 3, Color( 255, 120, 45, A ), SHELL )

	render.SetMaterial( MatFire )
	render.DrawQuadEasy( self.Pos + self.N * 10, -EyeVector(), ( 70 + 120 * f ) * M, ( 70 + 120 * f ) * M, Color( 255, 255, 255, A ), self.Rot + t * 90 )

	render.SetMaterial( MatRing )
	local R = ( 40 + 340 * f ^ 0.5 ) * M
	render.DrawQuadEasy( self.Pos + self.N * 3, self.N, R, R, Color( 255, 130, 50, A ), 0 )
end

