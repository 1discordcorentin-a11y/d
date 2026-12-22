-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/effects/cephpinger_dying.lua
local MatShell = Material( "cephpinger/emp/emp_shell" )
local MatCore = Material( "cephpinger/plasma/plasma_core" )
local MatGlow = Material( "sprites/light_glow02_add" )

local SHELL = { lat = 10, lon = 18, wobble = 0.2, fresnel = 0.2 }

local ZAPS = {}

for i = 1, 9 do ZAPS[ i ] = "ambient/energy/zap"..i..".wav" end

function EFFECT:Init( data )
	self.Ent = data:GetEntity()
	self.Start = CurTime()
	self.Life = math.max( data:GetMagnitude(), 0.5 )
	self.NextArc = 0
	self.NextSpark = 0
	self.NextPull = 0
	self.Emitter = ParticleEmitter( data:GetOrigin(), false )

	self:SetRenderBoundsWS( data:GetOrigin() - Vector( 500, 500, 500 ), data:GetOrigin() + Vector( 500, 500, 500 ) )
end

function EFFECT:Core()
	local Ent = self.Ent

	return Ent.PG_BonePingCenter and Ent:PG_BonePingCenter() or Ent:LocalToWorld( Vector( -17, 0, 104 ) )
end

function EFFECT:Think()
	local Ent = self.Ent
	local t = CurTime() - self.Start

	if not IsValid( Ent ) or t > self.Life + 0.3 then
		if self.Emitter then self.Emitter:Finish() end

		return false
	end

	self:SetRenderBoundsWS( Ent:GetPos() - Vector( 500, 500, 500 ), Ent:GetPos() + Vector( 500, 500, 500 ) )

	local k = math.Clamp( t / self.Life, 0, 1 )
	local T = CurTime()
	local em = self.Emitter

	if T >= self.NextArc and Ent.PG_Zap then
		self.NextArc = T + Lerp( k, 0.12, 0.025 )

		local Hits = Ent._pgHits
		local Near = Hits and #Hits > 0 and math.random() < 0.5 and Hits[ math.random( #Hits ) ] or nil
		local At = Ent:PG_Zap( Near )

		if At and math.random() < 0.3 then
			PPLVSAudio.Play( ZAPS[ math.random( #ZAPS ) ], At, 75, math.random( 70, 100 ), 0.55 )
		end
	end

	if em and T >= self.NextSpark and Ent.PG_RandomSurf then
		self.NextSpark = T + Lerp( k, 0.15, 0.05 )

		local Hits = Ent._pgHits
		local L = Hits and #Hits > 0 and Hits[ math.random( #Hits ) ] or Ent:PG_RandomSurf()

		if L then
			local Pos = Ent:PG_SurfPos( L )

			for i = 1, math.random( 3, 7 ) do
				local s = em:Add( "cephpinger/death/spark_red", Pos )

				if s then
					s:SetVelocity( ( VectorRand() + Vector( 0, 0, 1.2 ) ):GetNormalized() * math.Rand( 200, 600 ) )
					s:SetDieTime( math.Rand( 0.4, 0.9 ) )
					s:SetStartAlpha( 255 )
					s:SetEndAlpha( 0 )
					s:SetStartSize( 4 )
					s:SetEndSize( 0 )
					s:SetStartLength( 18 )
					s:SetEndLength( 2 )
					s:SetColor( 255, 255, 255 )
					s:SetGravity( Vector( 0, 0, -700 ) )
					s:SetCollide( true )
					s:SetBounce( 0.3 )
				end
			end

			if math.random() < 0.4 then
				local p = em:Add( "particle/smokesprites_000"..math.random( 1, 9 ), Pos )

				if p then
					p:SetVelocity( VectorRand() * 25 + Vector( 0, 0, 80 ) )
					p:SetDieTime( math.Rand( 1.5, 2.5 ) )
					p:SetStartAlpha( 80 )
					p:SetEndAlpha( 0 )
					p:SetStartSize( 14 )
					p:SetEndSize( 90 )
					p:SetRoll( math.Rand( -3, 3 ) )
					p:SetColor( 40, 34, 32 )
					p:SetAirResistance( 50 )
				end
			end
		end
	end

	local Left = self.Life - t

	if em and Left < 0.35 and Left > 0 and T >= self.NextPull then
		self.NextPull = T + 0.015

		local C = self:Core()

		for i = 1, 4 do
			local Dir = VectorRand():GetNormalized()
			local From = C + Dir * math.Rand( 160, 260 )
			local p = em:Add( "cephpinger/plasma/plasma_ember", From )

			if p then
				p:SetVelocity( ( C - From ) / 0.28 )
				p:SetDieTime( 0.28 )
				p:SetStartAlpha( 0 )
				p:SetEndAlpha( 255 )
				p:SetStartSize( 4 )
				p:SetEndSize( 9 )
			end
		end
	end

	local dl = DynamicLight( Ent:EntIndex() + 8300 )

	if dl then
		dl.pos = self:Core() + Ent:GetUp() * 60
		dl.r, dl.g, dl.b = 255, 45, 20
		dl.brightness = ( 1.5 + 5 * k ) * ( 0.6 + 0.4 * math.random() )
		dl.decay = 2000
		dl.size = 250 + 400 * k
		dl.dietime = CurTime() + 0.1
	end

	return true
end

function EFFECT:Render()
	local Ent = self.Ent

	if not IsValid( Ent ) then return end

	local t = CurTime() - self.Start
	local k = math.Clamp( t / self.Life, 0, 1 )
	local C = self:Core()
	local Pulse = math.sin( t * ( 10 + 40 * k ) )
	local R = 18 + 22 * k + Pulse * ( 4 + 6 * k )
	local Left = self.Life - t

	render.SetMaterial( MatShell )
	CEPHPINGER.DrawSphere( C, R, t * 4, Color( 255, 50, 25, 160 + 95 * k ), SHELL )

	local S = 30 + 60 * k + Pulse * 10

	if Left < 0.35 then
		S = S + ( 1 - math.max( Left, 0 ) / 0.35 ) * 260
	end

	render.SetMaterial( MatGlow )
	render.DrawSprite( C, S * 2.2, S * 2.2, Color( 255, 40, 15, 200 ) )

	render.SetMaterial( MatCore )
	render.DrawSprite( C, S, S, Color( 255, 255, 255, 230 ) )
end

