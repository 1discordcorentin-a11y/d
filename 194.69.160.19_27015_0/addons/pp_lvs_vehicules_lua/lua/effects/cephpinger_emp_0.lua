-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/effects/cephpinger_emp.lua
CEPHPINGER = CEPHPINGER or {}

local P = CEPHPINGER

local MatRefract = Material( "cephpinger/emp/emp_refract" )
local MatGrain = Material( "cephpinger/emp/emp_grain" )
local MatBand = Material( "cephpinger/emp/emp_band" )
local MatStreak = Material( "cephpinger/emp/emp_streak" )
local MatRing = Material( "cephpinger/emp/emp_ring" )
local MatFlash = Material( "cephpinger/emp/emp_flash" )
local MatGlow = Material( "sprites/light_glow02_add" )

P.ActivePings = P.ActivePings or {}

local function Wave( t, W )
	if t < W then return 1 - ( 1 - t / W ) ^ 3 end

	return 1 + ( t - W ) * 0.08
end

local GRAIN = { fresnel = 0.3, rimpow = 1.5, wobble = 0.02 }
local GRAIN_FINE = { fresnel = 0.3, rimpow = 1.5, wobble = 0.02, lat = 32, lon = 56 }
local RIM = { fresnel = 0, rimpow = 4.5, wobble = 0.02, lat = 32, lon = 56 }
local RIM_FINE = RIM
local REFR = {}

local function DrawSphere( C, R, T, Eye, Col )
	P.DrawSphere( C, R, T, Col, REFR )
end

local DISSOLVE_START, DISSOLVE_END = 0.45, 1.6

local function DissolveAt( t )
	return math.Clamp( ( t - DISSOLVE_START ) / ( DISSOLVE_END - DISSOLVE_START ), 0, 1 ) ^ 0.85
end

local TINT = Vector( 0.8, 0.92, 1.15 )
local ONE = Vector( 1, 1, 1 )

local function protectedView()
	local ply = LocalPlayer()

	return PPGM and PPGM.EMP and PPGM.EMP.Protected(ply) or PPLimbo and PPLimbo.InDimension(ply)
end

function EFFECT:Init( data )
	local C = data:GetOrigin()
	local R = math.max( data:GetMagnitude(), 200 )
	local W = math.max( data:GetScale(), 0.2 )

	self.C = C
	self.R = R
	self.W = W
	self.Start = CurTime()
	self.Life = 2.8
	self.Seed = math.Rand( 0, 1 )
	self.Emitter = ParticleEmitter( C, false )

	self:SetRenderBoundsWS( C - Vector( R, R, R ) * 1.4, C + Vector( R, R, R ) * 1.4 )

	local Streaks = {}

	for i = 1, 52 do
		local Dir = VectorRand()

		Dir.z = Dir.z * 0.6
		Dir:Normalize()

		Streaks[ i ] = {
			d = Dir,
			t0 = math.Rand( 0, 0.12 ),
			v = R / ( W * 0.45 ) * math.Rand( 0.8, 1.25 ),
			len = math.Rand( 160, 420 ),
			w = math.Rand( 8, 22 ),
		}
	end

	self.Streaks = Streaks

	local tr = util.TraceLine( { start = C, endpos = C - Vector( 0, 0, R ), mask = MASK_SOLID_BRUSHONLY } )

	if tr.Hit then
		self.Ground = tr.HitPos
		self.GN = tr.HitNormal
		self.GH = ( C - tr.HitPos ):Dot( tr.HitNormal )
	end

	local Eye = EyePos()
	local Vis = util.TraceLine( { start = C, endpos = Eye, mask = MASK_SOLID_BRUSHONLY } )

	local protected = protectedView()
	self.Visible = not protected and not Vis.Hit

	if not protected then util.ScreenShake( C, 14, 40, 1.4, R * 1.6 ) end

	local em = ParticleEmitter( C, false )

	if em then
		for i = 1, 70 do
			local s = em:Add( "effects/spark", C + VectorRand() * 20 )

			if s then
				s:SetVelocity( VectorRand():GetNormalized() * math.Rand( 1200, 3400 ) )
				s:SetDieTime( math.Rand( 0.3, 0.9 ) )
				s:SetStartAlpha( 255 )
				s:SetEndAlpha( 0 )
				s:SetStartSize( math.Rand( 2, 4 ) )
				s:SetEndSize( 0 )
				s:SetStartLength( math.Rand( 30, 80 ) )
				s:SetEndLength( 4 )
				s:SetColor( 220, 240, 255 )
				s:SetGravity( Vector( 0, 0, -300 ) )
				s:SetAirResistance( 40 )
			end
		end

		if self.Ground then
			local G, N = self.Ground, self.GN
			local Side = N:Cross( Vector( 1, 0, 0 ) )

			if Side:LengthSqr() < 0.01 then Side = N:Cross( Vector( 0, 1, 0 ) ) end

			Side:Normalize()

			local Fwd = Side:Cross( N )
			local Near = math.Clamp( 1 - self.GH / R, 0, 1 )

			for i = 1, math.floor( 20 + 40 * Near ) do
				local a = math.Rand( 0, math.pi * 2 )
				local Out = Side * math.cos( a ) + Fwd * math.sin( a )
				local p = em:Add( "particle/smokesprites_000"..math.random( 1, 9 ), G + Out * math.Rand( 20, 120 ) + N * 20 )

				if p then
					p:SetVelocity( Out * math.Rand( 500, 1500 ) * Near + N * math.Rand( 40, 160 ) )
					p:SetDieTime( math.Rand( 1.4, 2.6 ) )
					p:SetStartAlpha( 90 * Near )
					p:SetEndAlpha( 0 )
					p:SetStartSize( math.Rand( 40, 70 ) )
					p:SetEndSize( math.Rand( 160, 260 ) )
					p:SetRoll( math.Rand( -3, 3 ) )
					p:SetRollDelta( math.Rand( -0.6, 0.6 ) )
					p:SetColor( 140, 148, 160 )
					p:SetAirResistance( 230 )
					p:SetCollide( true )
				end
			end

			for i = 1, math.floor( 10 + 30 * Near ) do
				local a = math.Rand( 0, math.pi * 2 )
				local Out = Side * math.cos( a ) + Fwd * math.sin( a )
				local d = em:Add( "effects/fleck_cement"..math.random( 1, 2 ), G + Out * math.Rand( 10, 160 ) + N * 6 )

				if d then
					d:SetVelocity( Out * math.Rand( 200, 800 ) * Near + N * math.Rand( 200, 600 ) * Near )
					d:SetDieTime( math.Rand( 2, 3.2 ) )
					d:SetStartAlpha( 255 )
					d:SetEndAlpha( 0 )
					d:SetStartSize( math.Rand( 2, 5 ) )
					d:SetEndSize( 2 )
					d:SetRoll( math.Rand( -3, 3 ) )
					d:SetRollDelta( math.Rand( -8, 8 ) )
					d:SetGravity( Vector( 0, 0, -600 ) )
					d:SetCollide( true )
					d:SetBounce( 0.35 )
					d:SetColor( 90, 90, 90 )
				end
			end
		end

		em:Finish()
	end

	P.ActivePings[ self ] = true
end

function EFFECT:T()
	return CurTime() - self.Start
end

function EFFECT:Think()
	local t = self:T()

	if t >= self.Life then
		P.ActivePings[ self ] = nil

		return false
	end

	local Dis = DissolveAt( t )

	if Dis > 0 and Dis < 1 and self.Emitter and RealTime() >= ( self.NextShard or 0 ) then
		self.NextShard = RealTime() + 0.02

		local Rad = self.R * Wave( t, self.W )

		for i = 1, 6 do
			local Dir = VectorRand():GetNormalized()
			local p = self.Emitter:Add( "sprites/light_glow02_add", self.C + Dir * Rad )

			if p then
				p:SetVelocity( Dir * math.Rand( 60, 220 ) + VectorRand() * 40 )
				p:SetDieTime( math.Rand( 0.5, 1.1 ) )
				p:SetStartAlpha( 200 * ( 1 - Dis ) + 40 )
				p:SetEndAlpha( 0 )
				p:SetStartSize( math.Rand( 30, 70 ) )
				p:SetEndSize( 0 )
				p:SetColor( 90, 165, 255 )
				p:SetAirResistance( 60 )
			end

			if math.random() < 0.5 then
				local s = self.Emitter:Add( "effects/spark", self.C + Dir * Rad )

				if s then
					s:SetVelocity( Dir * math.Rand( 150, 450 ) )
					s:SetDieTime( math.Rand( 0.3, 0.7 ) )
					s:SetStartAlpha( 255 )
					s:SetEndAlpha( 0 )
					s:SetStartSize( 2 )
					s:SetEndSize( 0 )
					s:SetStartLength( 20 )
					s:SetEndLength( 2 )
					s:SetColor( 190, 225, 255 )
					s:SetGravity( Vector( 0, 0, -200 ) )
				end
			end
		end
	end

	if t >= DISSOLVE_END and self.Emitter then
		self.Emitter:Finish()
		self.Emitter = nil
	end

	if t < 1.4 then
		local dl = DynamicLight( 7000 + ( self.Start * 100 ) % 900 )

		if dl then
			local k = ( 1 - t / 1.4 ) ^ 2

			dl.pos = self.C
			dl.r, dl.g, dl.b = 90, 160, 255
			dl.brightness = 8 * k
			dl.decay = 4000
			dl.size = self.R * 1.3 * math.min( Wave( t, self.W ) + 0.2, 1.2 )
			dl.dietime = CurTime() + 0.1
		end
	end

	return true
end

function EFFECT:Render()
	local t = self:T()
	local C, R, W = self.C, self.R, self.W
	local Eye = EyePos()
	local Rad = R * Wave( t, W )
	local Dis = DissolveAt( t )
	local Shell = math.Clamp( t / 0.05, 0, 1 ) * ( 1 - Dis ) ^ 0.6
	local Ref = math.Clamp( t / 0.05, 0, 1 ) * ( 1 - Dis ) ^ 1.6

	if Ref > 0.005 then
		MatRefract:SetFloat( "$refractamount", 0.28 * Ref )
		MatRefract:SetVector( "$refracttint", LerpVector( Ref, ONE, TINT ) )

		render.UpdateRefractTexture()
		render.SetMaterial( MatRefract )
		DrawSphere( C, Rad, t, Eye, Color( 255, 255, 255, 255 ), false, Dis * 0.9, self.Seed )
	end

	if Shell > 0.005 then
		local Fine = Dis > 0

		local G = Fine and GRAIN_FINE or GRAIN
		G.dissolve, G.seed = Dis, self.Seed

		render.SetMaterial( MatGrain )
		P.DrawSphere( C, Rad, t, Color( 150, 190, 255, 140 * Shell ), G )

		local Rm = Fine and RIM_FINE or RIM
		Rm.dissolve, Rm.seed = Dis, self.Seed

		P.DrawSphere( C, Rad * 1.006, t, Color( 225, 240, 255, 255 * Shell ), Rm )
	end

	if self.Ground and Shell > 0 then
		local h = self.GH
		local rr = math.sqrt( math.max( Rad * Rad - h * h, 0 ) )

		if rr > 1 then
			render.SetMaterial( MatRing )
			render.DrawQuadEasy( self.Ground + self.GN * 3, self.GN, rr * 2.44, rr * 2.44, Color( 120, 185, 255, 160 * Shell ), 0 )

			render.SetMaterial( MatBand )
			render.DrawQuadEasy( self.Ground + self.GN * 4, self.GN, rr * 2.44, rr * 2.44, Color( 235, 245, 255, 255 * Shell ), 0 )
		end
	end

	render.SetMaterial( MatStreak )

	for _, S in ipairs( self.Streaks ) do
		local dt = t - S.t0

		if dt > 0 then
			local Dist = S.v * dt
			local A = math.Clamp( 1 - Dist / ( R * 1.15 ), 0, 1 )

			if A > 0 then
				local Head = C + S.d * Dist
				local Tail = Head - S.d * math.min( S.len, Dist )

				render.DrawBeam( Tail, Head, S.w, 0, 1, Color( 200, 230, 255, 255 * A ) )
			end
		end
	end

	if t < 0.5 then
		local f = t / 0.5
		local A = 255 * ( 1 - f ) ^ 2
		local S = 500 + 2600 * f ^ 0.5

		render.SetMaterial( MatFlash )
		render.DrawSprite( C, S, S, Color( 210, 235, 255, A ) )

		render.SetMaterial( MatGlow )
		render.DrawSprite( C, S * 0.4, S * 0.4, Color( 255, 255, 255, A ) )
		render.DrawSprite( C, S * 0.8, S * 0.8, Color( 80, 150, 255, A * 0.7 ) )
	end
end

local Tint = {
	[ "$pp_colour_addr" ] = 0,
	[ "$pp_colour_addg" ] = 0,
	[ "$pp_colour_addb" ] = 0,
	[ "$pp_colour_brightness" ] = 0,
	[ "$pp_colour_contrast" ] = 1,
	[ "$pp_colour_colour" ] = 1,
	[ "$pp_colour_mulr" ] = 0,
	[ "$pp_colour_mulg" ] = 0,
	[ "$pp_colour_mulb" ] = 0,
}

hook.Add( "RenderScreenspaceEffects", "cephpinger_emp_screen", function()
	if not next( P.ActivePings ) or protectedView() then return end
	if P.cvScreenFX and not P.cvScreenFX:GetBool() then return end

	local Eye = EyePos()
	local Fwd = EyeAngles():Forward()
	local Blue, Red, White, Frost = 0, 0, 0, 0

	for fx in pairs( P.ActivePings ) do
		if not fx.Start or CurTime() - fx.Start > 3 then
			P.ActivePings[ fx ] = nil
		elseif fx.Visible then
			local t = CurTime() - fx.Start
			local Dist = Eye:Distance( fx.C )
			local Close = math.Clamp( 1 - Dist / ( fx.R * 1.6 ), 0, 1 )

			if not fx.Red and Dist < fx.R * 1.05 then
				local Rad = fx.R * Wave( t, fx.W )
				local Front = math.Clamp( 1 - math.abs( Dist - Rad ) / 220, 0, 1 )
				local After = Dist < Rad and math.Clamp( 1 - ( t - fx.W ) / 0.8, 0, 1 ) * 0.35 or 0

				Frost = math.max( Frost, math.max( Front, After ) * math.Clamp( 1 - ( t - 0.2 ) / 1.4, 0, 1 ) )
			end

			if Close > 0 then
				local Inside = Dist < fx.R * Wave( t, fx.W ) and 1 or 0.5

				local k = Close ^ 0.7 * Inside * math.Clamp( 1 - ( t - 0.1 ) / 1.2, 0, 1 )

				if fx.Red then
					Red = math.max( Red, k )
				else
					Blue = math.max( Blue, k )
				end

				if t < 0.4 then
					local Facing = math.Clamp( Fwd:Dot( ( fx.C - Eye ):GetNormalized() ), 0, 1 )

					White = math.max( White, Close ^ 0.6 * ( 1 - t / 0.4 ) ^ 2 * ( 0.35 + 0.65 * Facing ) )
				end
			end
		end
	end

	if Blue > 0.01 or Red > 0.01 then
		local k = math.max( Blue, Red )

		Tint[ "$pp_colour_addr" ] = 0.12 * Red
		Tint[ "$pp_colour_addg" ] = 0.03 * Blue
		Tint[ "$pp_colour_addb" ] = 0.14 * Blue
		Tint[ "$pp_colour_brightness" ] = 0.02 * k
		Tint[ "$pp_colour_contrast" ] = 1 + 0.12 * k
		Tint[ "$pp_colour_colour" ] = 1 - 0.45 * k

		DrawColorModify( Tint )
	end

	if Frost > 0.01 then
		local W, H = ScrW(), ScrH()
		local Tile = 256 * ( H / 1080 ) * 0.8
		local S = RealTime() * 0.7

		cam.Start2D()
			surface.SetMaterial( MatGrain )
			surface.SetDrawColor( 200, 225, 255, 210 * Frost )
			surface.DrawTexturedRectUV( 0, 0, W, H, S, S * 0.6, W / Tile + S, H / Tile + S * 0.6 )
			surface.SetDrawColor( 170, 205, 255, 90 * Frost )
			surface.DrawTexturedRectUV( 0, 0, W, H, -S * 1.3, S, W / Tile * 0.5 - S * 1.3, H / Tile * 0.5 + S )
		cam.End2D()
	end

	if White > 0.01 then
		cam.Start2D()
			surface.SetDrawColor( 225, 240, 255, 255 * White )
			surface.DrawRect( 0, 0, ScrW(), ScrH() )
		cam.End2D()
	end
end )

