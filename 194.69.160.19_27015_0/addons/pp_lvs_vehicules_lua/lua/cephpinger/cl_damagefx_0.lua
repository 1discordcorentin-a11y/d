-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/cephpinger/cl_damagefx.lua
local P = CEPHPINGER

local ZAPS = {}

for i = 1, 9 do ZAPS[ i ] = "ambient/energy/zap"..i..".wav" end

local NOROT = Angle( 0, 0, 0 )
local ORIGIN = Vector( 0, 0, 0 )

function ENT:PG_SurfPos( i )
	local S = P.Surf[ i ]

	if not S then return self:GetPos(), self:GetUp() end

	local M = self:GetBoneMatrix( S.b )

	if not M then
		return self:LocalToWorld( S.e ), self:GetUp()
	end

	local BPos, BAng = M:GetTranslation(), M:GetAngles()

	return LocalToWorld( S.p, NOROT, BPos, BAng ), LocalToWorld( S.n, NOROT, ORIGIN, BAng )
end

function ENT:PG_NearestSurf( L, MaxDist )
	local Best, BestD

	for i, S in ipairs( P.Surf ) do
		local d = S.e:DistToSqr( L )

		if not BestD or d < BestD then Best, BestD = i, d end
	end

	if Best and BestD <= ( MaxDist or 90 ) ^ 2 then return Best end
end

function ENT:PG_RandomSurf( Near, MinD, MaxD )
	local Count = #P.Surf

	if not Near then return math.random( Count ) end

	local E = P.Surf[ Near ].e
	local Lo, Hi = ( MinD or 25 ) ^ 2, ( MaxD or 90 ) ^ 2

	for _ = 1, 24 do
		local i = math.random( Count )
		local d = P.Surf[ i ].e:DistToSqr( E )

		if d >= Lo and d <= Hi then return i end
	end
end

net.Receive( "cephpinger_hit", function()
	local ent = net.ReadEntity()
	local L = net.ReadVector()

	if not IsValid( ent ) or not ent.PG_NearestSurf then return end

	local i = ent:PG_NearestSurf( L, 110 )

	if not i then return end

	ent._pgHits = ent._pgHits or {}

	table.insert( ent._pgHits, 1, i )

	if #ent._pgHits > 6 then table.remove( ent._pgHits ) end
end )

function ENT:PG_DamageStop()
	if self._pgFire then
		self._pgFire:Stop()
		self._pgFire = nil
	end
end

function ENT:PG_Vents()
	local Vents = {}

	for i, H in ipairs( self._pgHits or {} ) do
		if i > 3 then break end

		Vents[ #Vents + 1 ] = H
	end

	if not self._pgFallback then
		self._pgFallback = {}

		for _ = 1, 40 do
			local i = math.random( #P.Surf )

			if P.Surf[ i ].e.z > 60 then
				self._pgFallback[ #self._pgFallback + 1 ] = i

				if #self._pgFallback >= 3 then break end
			end
		end
	end

	local f = 1

	while #Vents < 3 and self._pgFallback[ f ] do
		Vents[ #Vents + 1 ] = self._pgFallback[ f ]
		f = f + 1
	end

	return Vents
end

function ENT:PG_Zap( Near )
	local A = Near or self:PG_RandomSurf()
	local B = self:PG_RandomSurf( A, 25, 90 )

	if not A or not B then return end

	local WA = self:PG_SurfPos( A )
	local fx = EffectData()
	fx:SetOrigin( WA )
	fx:SetStart( ( self:PG_SurfPos( B ) ) )
	fx:SetEntity( self )
	fx:SetFlags( 1 )
	util.Effect( "cephpinger_emp_zap", fx )

	return WA
end

function ENT:PG_DamageFX()
	local Max = self:GetMaxHP()

	if Max <= 0 then return end

	local Frac = self:GetHP() / Max

	if self:PG_Dead() or Frac >= 0.6 then
		self:PG_DamageStop()

		return
	end

	local T = CurTime()
	local Vents = self:PG_Vents()

	if #Vents == 0 then return end

	if T >= ( self._pgNextZap or 0 ) then
		self._pgNextZap = T + math.Rand( 0.5, 1.6 ) * ( 0.4 + Frac )

		local At = self:PG_Zap( Vents[ math.random( #Vents ) ] )

		if At and math.random() < 0.5 then
			PPLVSAudio.Play( ZAPS[ math.random( #ZAPS ) ], At, 65, math.random( 80, 110 ), 0.4 )
		end
	end

	if Frac >= 0.4 then
		self:PG_DamageStop()

		return
	end

	local em = self._pgDmgEm

	if not em or not em:IsValid() then
		em = ParticleEmitter( self:GetPos(), false )
		self._pgDmgEm = em
	end

	if not em then return end

	local Burning = Frac < 0.2
	local Vel = self._pgVel or Vector( 0, 0, 0 )

	if T >= ( self._pgNextSmoke or 0 ) then
		self._pgNextSmoke = T + ( Burning and 0.045 or 0.1 )

		for v = 1, math.min( #Vents, Burning and 3 or 2 ) do
			local Pos, N = self:PG_SurfPos( Vents[ v ] )
			local p = em:Add( "particle/smokesprites_000"..math.random( 1, 9 ), Pos + N * 4 )

			if p then
				p:SetVelocity( Vel * 0.9 + N * math.Rand( 20, 50 ) + Vector( 0, 0, math.Rand( 40, 90 ) ) )
				p:SetDieTime( math.Rand( 1.5, 3 ) )
				p:SetStartAlpha( Burning and 110 or 70 )
				p:SetEndAlpha( 0 )
				p:SetStartSize( math.Rand( 6, 12 ) )
				p:SetEndSize( math.Rand( 60, 110 ) )
				p:SetRoll( math.Rand( -3, 3 ) )
				p:SetRollDelta( math.Rand( -0.8, 0.8 ) )
				p:SetColor( 45, 38, 36 )
				p:SetAirResistance( 60 )
				p:SetGravity( Vector( 0, 0, 30 ) )
			end

			if Burning then
				local f = em:Add( "cephpinger/plasma/plasma_fireball", Pos + N * 2 )

				if f then
					f:SetVelocity( Vel + N * math.Rand( 10, 30 ) + Vector( 0, 0, math.Rand( 25, 55 ) ) )
					f:SetDieTime( math.Rand( 0.18, 0.32 ) )
					f:SetStartAlpha( 255 )
					f:SetEndAlpha( 0 )
					f:SetStartSize( math.Rand( 7, 12 ) )
					f:SetEndSize( math.Rand( 2, 4 ) )
					f:SetRoll( math.Rand( 0, 360 ) )
					f:SetRollDelta( math.Rand( -3, 3 ) )
				end
			end
		end
	end

	if T >= ( self._pgNextDrip or 0 ) then
		self._pgNextDrip = T + math.Rand( 0.1, 0.35 )

		local d = em:Add( "cephpinger/plasma/plasma_ember", ( self:PG_SurfPos( Vents[ math.random( #Vents ) ] ) ) )

		if d then
			d:SetVelocity( Vel + VectorRand() * 20 )
			d:SetDieTime( math.Rand( 0.8, 1.4 ) )
			d:SetStartAlpha( 255 )
			d:SetEndAlpha( 0 )
			d:SetStartSize( math.Rand( 1.5, 3 ) )
			d:SetEndSize( 1 )
			d:SetGravity( Vector( 0, 0, -600 ) )
			d:SetCollide( true )
			d:SetBounce( 0.1 )
		end
	end

	if Burning then
		if not self._pgFire then
			self._pgFire = CreateSound( self, "ambient/fire/fire_small_loop2.wav" )
			self._pgFire:SetSoundLevel( 72 )
			self._pgFire:PlayEx( ( 0.7 ) * ( PPLVSAudio and PPLVSAudio.Volume() or 1 ), 100 )
		end

		local dl = DynamicLight( self:EntIndex() + 8200 )

		if dl then
			local LPos, LN = self:PG_SurfPos( Vents[ 1 ] )

			dl.pos = LPos + LN * 45 + Vector( 0, 0, 20 )
			dl.r, dl.g, dl.b = 255, 110, 40
			dl.brightness = 0.6 + math.random() * 0.5
			dl.decay = 1000
			dl.size = 260
			dl.dietime = CurTime() + 0.1
		end
	else
		self:PG_DamageStop()
	end
end

