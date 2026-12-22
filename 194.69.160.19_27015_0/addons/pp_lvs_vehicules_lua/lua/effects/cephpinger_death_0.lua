-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/effects/cephpinger_death.lua
CEPHPINGER = CEPHPINGER or {}

local P = CEPHPINGER

local MatShell = Material( "cephpinger/emp/emp_shell" )
local MatGlow = Material( "sprites/light_glow02_add" )
local MatSpark = Material( "cephpinger/death/spark_red" )

local SPARK = "cephpinger/death/spark_red"
local FOG = "cephpinger/death/fog_puff"

local FOG_SPHERE = { lat = 10, lon = 18, wobble = 0.1, lump = 0.2, core = 0.05 }

local function Spark( em, Pos, Vel, Die, Size, Len, Grav )
	local s = em:Add( SPARK, Pos )

	if not s then return end

	s:SetVelocity( Vel )
	s:SetDieTime( Die )
	s:SetStartAlpha( 255 )
	s:SetEndAlpha( 0 )
	s:SetStartSize( Size )
	s:SetEndSize( Size * 0.3 )
	s:SetStartLength( Len )
	s:SetEndLength( Len * 0.15 )
	s:SetGravity( Vector( 0, 0, -Grav ) )
	s:SetAirResistance( 35 )
	s:SetCollide( true )
	s:SetBounce( 0.35 )
end

function EFFECT:Init( data )
	local Pos = data:GetOrigin()

	self.Pos = Pos
	self.Start = CurTime()
	self.Life = 3.2
	self.NextPop = CurTime() + 0.08
	self.Pops = 0

	FOG_SPHERE.seed = math.Rand( 0, 1 )

	self:SetRenderBoundsWS( Pos - Vector( 800, 800, 800 ), Pos + Vector( 800, 800, 800 ) )

	local tr = util.TraceLine( { start = Pos, endpos = Pos - Vector( 0, 0, 400 ), mask = MASK_SOLID_BRUSHONLY } )

	if tr.Hit then
		util.Decal( "Scorch", tr.HitPos + tr.HitNormal * 8, tr.HitPos - tr.HitNormal * 16 )
	end

	util.ScreenShake( Pos, 16, 40, 1.3, 2200 )

	local em = ParticleEmitter( Pos, false )

	self.Emitter = em

	if not em then return end

	for i = 1, 170 do
		local Dir = VectorRand():GetNormalized()

		Spark( em, Pos + Dir * math.Rand( 5, 40 ), Dir * math.Rand( 900, 2800 ), math.Rand( 0.5, 1.2 ), math.Rand( 5, 9 ), math.Rand( 60, 170 ), 500 )
	end

	for i = 1, 90 do
		local Dir = ( VectorRand() + Vector( 0, 0, 0.9 ) ):GetNormalized()

		Spark( em, Pos + Dir * math.Rand( 5, 30 ), Dir * math.Rand( 350, 1200 ), math.Rand( 1.2, 2.4 ), math.Rand( 4, 7 ), math.Rand( 25, 50 ), 750 )
	end

	for i = 1, 16 do
		local Dir = VectorRand():GetNormalized()
		local f = em:Add( FOG, Pos + Dir * math.Rand( 10, 70 ) )

		if f then
			f:SetVelocity( Dir * math.Rand( 40, 130 ) + Vector( 0, 0, math.Rand( 10, 40 ) ) )
			f:SetDieTime( math.Rand( 2.2, 3.2 ) )
			f:SetStartAlpha( math.Rand( 70, 110 ) )
			f:SetEndAlpha( 0 )
			f:SetStartSize( math.Rand( 110, 190 ) )
			f:SetEndSize( math.Rand( 380, 520 ) )
			f:SetRoll( math.Rand( 0, 360 ) )
			f:SetRollDelta( math.Rand( -0.4, 0.4 ) )
			f:SetColor( 60, 130, 255 )
			f:SetAirResistance( 70 )
		end
	end

	for i = 1, 8 do
		local Dir = VectorRand():GetNormalized()
		local f = em:Add( FOG, Pos + Dir * math.Rand( 0, 30 ) )

		if f then
			f:SetVelocity( Dir * math.Rand( 20, 60 ) )
			f:SetDieTime( math.Rand( 1, 1.6 ) )
			f:SetStartAlpha( 150 )
			f:SetEndAlpha( 0 )
			f:SetStartSize( math.Rand( 70, 110 ) )
			f:SetEndSize( math.Rand( 220, 300 ) )
			f:SetRoll( math.Rand( 0, 360 ) )
			f:SetRollDelta( math.Rand( -0.8, 0.8 ) )
			f:SetColor( 130, 190, 255 )
			f:SetAirResistance( 90 )
		end
	end

	for i = 1, 22 do
		local d = em:Add( "effects/fleck_cement"..math.random( 1, 2 ), Pos + VectorRand() * 40 )

		if d then
			d:SetVelocity( ( VectorRand() + Vector( 0, 0, 0.8 ) ):GetNormalized() * math.Rand( 300, 1000 ) )
			d:SetDieTime( math.Rand( 2.5, 4 ) )
			d:SetStartAlpha( 255 )
			d:SetEndAlpha( 0 )
			d:SetStartSize( math.Rand( 3, 8 ) )
			d:SetEndSize( 3 )
			d:SetRoll( math.Rand( -3, 3 ) )
			d:SetRollDelta( math.Rand( -10, 10 ) )
			d:SetGravity( Vector( 0, 0, -700 ) )
			d:SetCollide( true )
			d:SetBounce( 0.4 )
			d:SetColor( 50, 46, 46 )
		end
	end
end

function EFFECT:Think()
	local t = CurTime() - self.Start
	local em = self.Emitter

	if em and self.Pops < 7 and CurTime() >= self.NextPop then
		self.Pops = self.Pops + 1
		self.NextPop = CurTime() + math.Rand( 0.06, 0.14 )

		local At = self.Pos + VectorRand() * math.Rand( 40, 160 )

		for i = 1, 14 do
			local Dir = VectorRand():GetNormalized()

			Spark( em, At, Dir * math.Rand( 300, 1100 ), math.Rand( 0.3, 0.8 ), math.Rand( 3, 6 ), math.Rand( 30, 70 ), 500 )
		end

		PPLVSAudio.Play( "ambient/energy/zap"..math.random( 1, 9 )..".wav", At, 80, math.random( 70, 95 ), 0.6 )
	end

	local dl = DynamicLight( 6000 + math.floor( self.Start * 10 ) % 900 )

	if dl and t < 2.4 then
		local Red = math.Clamp( 1 - t / 0.5, 0, 1 )
		local Blue = math.Clamp( 1 - t / 2.4, 0, 1 )

		dl.pos = self.Pos
		dl.r = 255 * Red + 60 * ( 1 - Red )
		dl.g = 60 * Red + 130 * ( 1 - Red )
		dl.b = 40 * Red + 255 * ( 1 - Red )
		dl.brightness = 8 * Red + 3 * Blue
		dl.decay = 2000
		dl.size = 1200
		dl.dietime = CurTime() + 0.1
	end

	if t >= self.Life then
		if em then em:Finish() end

		self.Emitter = nil

		return false
	end

	return true
end

function EFFECT:Render()
	local t = CurTime() - self.Start
	local Pos = self.Pos

	local FogK = math.Clamp( t / 0.15, 0, 1 ) * math.Clamp( 1 - ( t - 0.4 ) / 1.6, 0, 1 )

	if FogK > 0 then
		FOG_SPHERE.dissolve = math.Clamp( ( t - 0.6 ) / 1.4, 0, 1 )

		render.SetMaterial( MatShell )
		P.DrawSphere( Pos, 140 + 200 * math.min( t / 1.2, 1 ) ^ 0.6, t, Color( 70, 140, 255, 110 * FogK ), FOG_SPHERE )

		render.SetMaterial( MatGlow )
		render.DrawSprite( Pos, 700, 700, Color( 50, 110, 255, 90 * FogK ) )
	end

	if t < 0.3 then
		local k = 1 - t / 0.3
		local S = 500 + 900 * ( 1 - k )

		render.SetMaterial( MatSpark )
		render.DrawSprite( Pos, S, S, Color( 255, 255, 255, 255 * k ^ 1.5 ) )

		render.SetMaterial( MatGlow )
		render.DrawSprite( Pos, S * 0.4, S * 0.4, Color( 255, 240, 230, 255 * k ^ 2 ) )
	end
end

