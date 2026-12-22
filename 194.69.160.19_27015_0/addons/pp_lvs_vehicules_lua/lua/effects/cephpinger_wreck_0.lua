-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/effects/cephpinger_wreck.lua
local LIFE = 30

hook.Add("PP.NPC.LocalCorpseCreated", "PP.Pinger.LocalWreck", function(rag, model)
	if model ~= "models/crysis2/pinger.mdl" then return end
	local function damp(linear, angular)
		if not IsValid(rag) then return end
		for i = 0, rag:GetPhysicsObjectCount() - 1 do
			local phys = rag:GetPhysicsObjectNum(i)
			if IsValid(phys) then phys:SetDamping(linear, angular) end
		end
	end
	damp(.15, 3)
	timer.Simple(4, function() damp(.4, 6) end)
	local fx = EffectData()
	fx:SetOrigin(rag:GetPos())
	fx:SetEntity(rag)
	util.Effect("cephpinger_wreck", fx)
end)

function EFFECT:Init( data )
	self.Ent = data:GetEntity()
	self.Start = CurTime()
	self.Next = 0
	self.NextZap = CurTime() + 0.3
	self.Emitter = ParticleEmitter( data:GetOrigin(), false )

	self:SetRenderBoundsWS( data:GetOrigin() - Vector( 300, 300, 300 ), data:GetOrigin() + Vector( 300, 300, 300 ) )
end

function EFFECT:Think()
	local Ent = self.Ent
	local now = CurTime()
	local t = now - self.Start

	if not IsValid( Ent ) or t > LIFE then
		if self.Emitter then self.Emitter:Finish() end

		return false
	end

	if now < self.Next and (t >= 8 or now < self.NextZap) then return true end
	local em = self.Emitter
	-- Le client peut recevoir la pose réseau d'une épave serveur sans
	-- aucun objet physique local. Dans ce cas, lire les os du modèle.
	local physics = Ent:GetPhysicsObjectCount()
	local Count = physics > 0 and physics or Ent:GetBoneCount()

	if not em or not Count or Count <= 0 then return true end

	local k = 1 - t / LIFE

	local function BonePos()
		local index = math.random(0, Count - 1)
		local bone = physics > 0 and Ent:TranslatePhysBoneToBone(index) or index
		local M = bone >= 0 and Ent:GetBoneMatrix(bone)
		local Pos = M and M:GetTranslation() or Ent:GetPos()
		local Dir = VectorRand()

		Dir.z = math.abs( Dir.z ) + 0.3
		Dir:Normalize()

		local tr = util.TraceLine( {
			start = Pos + Dir * 160,
			endpos = Pos,
			ignoreworld = true,
			filter = function( e ) return e == Ent end,
		} )

		return tr.Hit and not tr.StartSolid and tr.HitPos or Pos
	end

	if now >= self.Next then
		self.Next = now + 0.06 + 0.25 * ( 1 - k )

		local Pos = BonePos()
		local p = em:Add( "particle/smokesprites_000"..math.random( 1, 9 ), Pos )

		if p then
			p:SetVelocity( VectorRand() * 20 + Vector( 0, 0, math.Rand( 50, 120 ) ) )
			p:SetDieTime( math.Rand( 2, 4 ) )
			p:SetStartAlpha( 100 * k + 20 )
			p:SetEndAlpha( 0 )
			p:SetStartSize( math.Rand( 15, 30 ) )
			p:SetEndSize( math.Rand( 90, 160 ) )
			p:SetRoll( math.Rand( -3, 3 ) )
			p:SetRollDelta( math.Rand( -0.5, 0.5 ) )
			p:SetColor( 36, 32, 30 )
			p:SetAirResistance( 40 )
			p:SetGravity( Vector( 0, 0, 25 ) )
		end

		if t < 10 then
			local f = em:Add( "cephpinger/plasma/plasma_fireball", Pos )

			if f then
				f:SetVelocity( VectorRand() * 10 + Vector( 0, 0, math.Rand( 50, 100 ) ) )
				f:SetDieTime( math.Rand( 0.3, 0.6 ) )
				f:SetStartAlpha( 255 * ( 1 - t / 10 ) )
				f:SetEndAlpha( 0 )
				f:SetStartSize( math.Rand( 16, 30 ) )
				f:SetEndSize( 4 )
				f:SetRoll( math.Rand( 0, 360 ) )
				f:SetRollDelta( math.Rand( -3, 3 ) )
			end
		end

		if math.random() < 0.3 * k then
			local e = em:Add( "cephpinger/plasma/plasma_ember", Pos )

			if e then
				e:SetVelocity( VectorRand() * 80 + Vector( 0, 0, 120 ) )
				e:SetDieTime( math.Rand( 0.6, 1.2 ) )
				e:SetStartAlpha( 255 )
				e:SetEndAlpha( 0 )
				e:SetStartSize( 3 )
				e:SetEndSize( 0 )
				e:SetGravity( Vector( 0, 0, -400 ) )
				e:SetCollide( true )
			end
		end
	end

	if t < 8 and now >= self.NextZap then
		self.NextZap = now + math.Rand( 0.2, 0.9 ) + t * 0.1

		local A, B = BonePos(), BonePos()

		if A:DistToSqr( B ) < 160 * 160 and A ~= B then
			local fx = EffectData()
			fx:SetOrigin( A )
			fx:SetStart( B )
			fx:SetFlags( 1 )
			util.Effect( "cephpinger_emp_zap", fx )

			PPLVSAudio.Play( "ambient/energy/zap"..math.random( 1, 9 )..".wav", A, 62, math.random( 80, 110 ), 0.35 )
		end
	end

	return true
end

function EFFECT:Render()
end

