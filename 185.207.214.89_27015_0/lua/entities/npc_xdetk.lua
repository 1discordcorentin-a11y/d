-- oink.industries
-- lua source: lua/entities/npc_xdetk.lua
AddCSLuaFile()

ENT.PrintName 	= "Tank"
ENT.Author 		= "LemonCola3424"
ENT.Base 		= "base_ai"
ENT.Spawnable 	= false
ENT.RenderGroup = RENDERGROUP_BOTH

ENT.HandRock 	= nil 	-- 手持石头
ENT.AimTarget 	= nil 	-- 瞄准目标
ENT.AimStop 	= 0 	-- 瞄准停止
ENT.NextStand 	= 0 	-- 保持不动
ENT.NextPain 	= 0 	-- 下次受击
ENT.NextVoice 	= 0 	-- 下次发声
ENT.NextFlinch 	= 0 	-- 下次受击
ENT.StunTotal 	= 0 	-- 受到一定爆炸伤害会被眩晕
ENT.Stunning 	= 0 	-- 眩晕时间
ENT.NextFeel 	= 0 	-- 搜索区域内敌人
ENT.IsKilled 	= false -- 是否已经死亡
ENT.OnFire 		= false -- 是否燃烧
ENT.OnFloat 	= false -- 是否悬空
ENT.ZBaseFaction= "Zombie"
ENT.XDETK 		= true
ENT.XDEMT       = false

ENT.Model 		= "models/infected/hulk_xde.mdl"
ENT.AltHealth 	= 2000
ENT.Damage 		= 1

ENT.SoundFWater = "XDETK.FootWater"
ENT.SoundFStep	= "XDETK.Footstep"
ENT.SoundPickup = "XDETK.Pickup"
ENT.SoundThrow  = "XDETK.Throw"
ENT.SoundAttack = "XDETK.Attack"
ENT.SoundClimb 	= "XDETK.Climb"
ENT.SoundFound 	= "XDETK.Found"
ENT.SoundIdle 	= "XDETK.Idle"
ENT.SoundPain 	= "XDETK.Pain"
ENT.SoundFire 	= "XDETK.Fire"
ENT.SoundDead 	= "XDETK.Dead"
ENT.SoundHitW 	= "XDETK.Hit"
ENT.SoundHitB 	= "XDETK.BeHit"
ENT.SoundMiss 	= "XDETK.Miss"
ENT.SoundFail 	= "XDETK.Fail"

function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end

	local t2 = util.TraceHull( {
		start = tr.StartPos,
		endpos = tr.HitPos,
		filter = ply,
		mins = Vector( -18, -18, 0 ),
		maxs = Vector( 18, 18, 100 ),
		mask = MASK_SHOT_HULL
	} )
	local ent = ents.Create( ClassName )
	ent:SetPos( t2.HitPos +t2.HitNormal )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw +180, 0 ) )
	ent:Spawn()
	ent:Activate()

	return ent
end

function ENT:SetupDataTables()
	self:NetworkVar( "Int", 0, "RunAnim" ) //奔跑动作
	self:NetworkVar( "Float", 0, "APit" ) //上下瞄准，改参数
	self:NetworkVar( "Float", 1, "AYaw" ) //左右瞄准，改角度
	self:NetworkVar( "Float", 2, "RangeFinish" ) -- 远程攻击
	self:NetworkVar( "Float", 3, "MeleeFinish" ) -- 近战攻击
	self:NetworkVar( "Float", 4, "Burnt" ) -- 烧焦效果

	if SERVER then
		self:NetworkVarNotify( "RunAnim", function( self, name, old, new )
			if IsValid( self:GetActiveWeapon() ) and self:GetActiveWeapon():GetClass() == "weapon_xdetk" then
				local wep = self:GetActiveWeapon()
				timer.Create( "["..self:EntIndex().."]xdetk_run", 0.1, 1, function()
					if IsValid( self ) and IsValid( wep ) and !self.IsKilled then
						self:DropRock()
						wep:SetupWeaponHoldTypeForAI( "normal", false )
						wep:SetHoldType( "normal" )
						self:SetSchedule( ( self:IsCurrentSchedule( SCHED_CHASE_ENEMY ) or self:IsCurrentSchedule( SCHED_RUN_RANDOM ) ) and self:GetCurrentSchedule() or SCHED_FAIL_NOSTOP )
						self:SetMeleeFinish( 0 )
						self:SetRangeFinish( 0 )
					end
				end )
			end
		end )
		return
	end
end

function ENT:Initialize()
	self:AddFlags( FL_OBJECT +FL_NPC )
	if !SERVER then
		self:SetIK( true )
		return
	end

	self:SetCollisionGroup( COLLISION_GROUP_NPC )
	self:SetLagCompensated( true )
	self:SetModel( self.Model )
	self.VJ_AddEntityToSNPCAttackList = true

	self:DrawShadow( true )
	self:SetRenderMode( RENDERMODE_TRANSCOLOR )
	self:SetSolid( SOLID_BBOX )
	self:SetCollisionGroup( COLLISION_GROUP_NPC )
	self:SetHullType( HULL_MEDIUM_TALL )
	self:SetHullSizeNormal()
	self:SetMaxHealth( self.AltHealth )
	self:SetHealth( self:GetMaxHealth() )

	self:SetBloodColor( BLOOD_COLOR_RED )
	self:SetMoveType( MOVETYPE_STEP )
	self:SetUseType( SIMPLE_USE )

	self:SetKeyValue( "SpawnFlags", 1024 )
	self:SetMaxYawSpeed( 32 )
	self:SetAPit( 0 )
	self:SetAYaw( self:GetAngles().yaw )
	self:SetNPCClass( CLASS_ZOMBIE )
	self:SetRunAnim( math.random( 1, 3 ) )

	self:CapabilitiesAdd( CAP_MOVE_GROUND ) self:CapabilitiesAdd( CAP_AUTO_DOORS ) self:CapabilitiesAdd( CAP_NO_HIT_SQUADMATES )
	self:CapabilitiesAdd( CAP_MOVE_JUMP ) self:CapabilitiesAdd( CAP_MOVE_CLIMB ) self:CapabilitiesAdd( CAP_SQUAD )
	self:CapabilitiesAdd( CAP_OPEN_DOORS )
end

if CLIENT then
	function ENT:FireAnimationEvent( pos, ang, eve, name ) return true end
	matproxy.Add( {
		name = "BurnLevel", 
		init = function( self, mat, values ) self.ResultTo = values.resultvar end,
		bind = function( self, mat, ent ) if IsValid( ent ) and ent.GetNWFloat then mat:SetFloat( self.ResultTo, ent:GetNWFloat( "BBQLevel" ) ) end end,
	} )
	matproxy.Add( {
		name = "BBQLevel", 
		init = function( self, mat, values ) self.ResultTo = values.resultvar end,
		bind = function( self, mat, ent ) if IsValid( ent ) and ent.GetNWFloat then mat:SetFloat( self.ResultTo, ent:GetNWFloat( "BBQLevel" ) ) end end,
	} )
	return
end


function ENT:CanAttack( ent )
	if !IsValid( ent ) or ent:GetClass() == "sent_xdetk" or ( ( !ent:GetModel() or !util.IsValidModel( ent:GetModel() ) ) and ent:Health() <= 0 ) or ent:GetOwner() == self or ent:GetParent() == self then return false end
	if ( ent:IsNPC() or ent:IsPlayer() or ent:IsNextBot() ) and ( self:Disposition( ent ) == D_LI or self:Disposition( ent ) == D_NU ) then return false end
	if ent:Health() <= 0 and ent:GetClass() != "prop_physics" and ent:GetClass() != "prop_physics_multiplayer" then return false end
	return true
end

function ENT:HandleAnimEvent( eve, tim, cyc, typ, opt )
	if eve == 503 then
		if !IsValid( self.HandRock ) and self:GetRangeFinish() > CurTime() then
			self:EmitSound( self.SoundPickup )
			self.NextVoice = CurTime() +3 +math.Rand( 1.5, 4.5 )
			self:SetRangeFinish( CurTime() +2 )
			self:SetMeleeFinish( 0 )

			local mdl, fol = "models/props_debris/concrete_chunk01a.mdl", false
			local tr = util.TraceHull( {
				start = self:WorldSpaceCenter(),
				endpos = self:GetPos(),
				filter = self,
				mins = Vector( -16, -16, -32 ),
				maxs = Vector( 16, 16, 32 ),
				mask = MASK_NPCSOLID_BRUSHONLY
			} )
			if tr.Hit and tr.MatType == MAT_GRASS or tr.MatType == MAT_FOLIAGE or tr.MatType == MAT_SNOW then
				mdl, fol = "models/props_foliage/tree_trunk.mdl", true
			end
			
			local att = self:LookupAttachment( "debris" )
			if att and att > 0 then
				local at2 = self:GetAttachment( att )
				local roc = ents.Create( "base_anim" )
				roc:SetPos( at2.Pos )
				roc:SetAngles( at2.Ang +( !fol and Angle( 0, 90, 0 ) or Angle( 0, 0, 90 ) ) )
				roc:SetModel( mdl )
				roc:SetParent( self, att )
				roc:SetOwner( self )
				roc:Spawn()
				roc:Activate()
				self:DeleteOnRemove( roc )
				self.HandRock = roc
			end
		end
		return true
	elseif eve == 504 then
		if self.IsKilled or self:GetRangeFinish() <= CurTime() or !IsValid( self.HandRock ) then return true end
		if self:GetActivity() != ACT_RANGE_ATTACK1 and self:GetActivity() != ACT_RANGE_ATTACK2 then return true end
		local sp, ene, sa = self:WorldSpaceCenter(), self:GetEnemy(), self.HandRock:GetAngles()
		local att = self:LookupAttachment( "debris" )
		if att and att > 0 then
			local at2 = self:GetAttachment( att )
			sp, sa = at2.Pos, at2.Ang +( self.HandRock:GetModel() == "models/props_debris/concrete_chunk01a.mdl" and Angle( 0, 90, 0 ) or Angle( 0, 0, 90 ) )
		end
		local rock = ents.Create( "sent_xdetk" )
		rock:SetPos( sp )
		rock:SetAngles( sa )
		rock:SetModel( self.HandRock:GetModel() )
		rock:SetOwner( self )
		rock:Spawn()
		rock:Activate()
		rock.Damage = self.Damage
		self:EmitSound( self.SoundThrow )
		if IsValid( ene ) then
			local dis = ( ene:HeadTarget( rock:GetPos() ):Distance( rock:GetPos() ) )
			local vel = ( ene:IsNPC() and ene:GetMoveVelocity() or ene:GetVelocity() )
			local spd = 1280
			fan = ( ene:HeadTarget( rock:GetPos() ) +vel*dis/spd -sp ):Angle()
			rock:GetPhysicsObject():SetVelocity( fan:Forward()*spd +Vector( 0, 0, dis/4 ) )
		else
			rock:GetPhysicsObject():SetVelocity( Angle( self:GetAPit(), self:GetAYaw(), 0 ):Forward()*1024 +Vector( 0, 0, 300 ) )
		end
		self.HandRock:Remove() self.HandRock = nil
		return true
	elseif eve == 500 then
		return true
	elseif eve == 501 then
		local st2 = tonumber( string.Explode( " ", opt )[ 2 ] )
		if self.XDEMT then self:SetBodygroup( 0, st2 ) end
		return true
	elseif eve == 502 then
		return true
	elseif eve == 505 then
		self:EmitSound( self:WaterLevel() >= 1 and self.SoundFWater or self.SoundFStep )
		return true
	elseif eve == 506 then
		util.ScreenShake( self:GetPos(), 4, 8, 0.5, 1024 )
		return true
	end
end

local stuns = { SCHED_SPECIAL_ATTACK1, SCHED_SPECIAL_ATTACK2, SCHED_RANGE_ATTACK1, SCHED_RANGE_ATTACK2 }
function ENT:GetStunned( side )
	if !IsValid( self:GetActiveWeapon() ) or self:GetActiveWeapon():GetClass() != "weapon_xdetk" then
		self:Give( "weapon_xdetk" )
	end
	local wep = self:GetActiveWeapon()
	wep:SetHoldType( "normal" )
	wep:SetupWeaponHoldTypeForAI( "normal", true )
	self:SetNPCState( NPC_STATE_NONE )
	self:ClearSchedule()
	self:SetSchedule( stuns[ side ] )
	self.Stunning = CurTime() +math.Rand( 2, 3 )
	self:SetEnemy( nil )
	self:ClearEnemyMemory()
	self:SetMeleeFinish( 0 )
	self:SetRangeFinish( 0 )
	self:EmitSound( self.SoundFail )
	self.NextVoice = CurTime() +math.Rand( 2, 4 )
	self:DropRock()
end

function ENT:DropRock()
	if IsValid( self.HandRock ) then
		local sp, ene, sa = self:WorldSpaceCenter(), self:GetEnemy(), self:GetAngles()
		local att = self:LookupAttachment( "debris" )
		if att and att > 0 then
			local at2 = self:GetAttachment( att )
			sp, sa = at2.Pos +Vector( 0, 0, 16 ), at2.Ang
		end
		local rock = ents.Create( "sent_xdetk" )
		rock:SetPos( sp )
		rock:SetAngles( sa )
		rock:SetModel( self.HandRock:GetModel() )
		rock:SetOwner( self )
		rock:Spawn()
		rock:Activate()
		rock.Damage = self.Damage
		rock:GetPhysicsObject():SetVelocity( VectorRand():GetNormalized()*64 +Vector( 0, 0, 128 ) )
		self.HandRock:Remove() self.HandRock = nil
	end
end

function ENT:OnTakeDamage( dmg )
	if dmg:GetDamage() < 1 then dmg:ScaleDamage( 0 ) return true end
	local atk, inf = dmg:GetAttacker(), dmg:GetInflictor()
	if IsValid( atk ) and atk != self and atk:IsNPC() and atk:Disposition( self ) != D_HT and atk:Disposition( self ) != D_FR
	and self:Disposition( atk ) != D_HT and self:Disposition( atk ) != D_FR then dmg:ScaleDamage( 0 ) return true end
	self:SetHealth( math.max( 0, self:Health() -dmg:GetDamage() ) )
	
	if IsValid( inf ) and inf:GetClass() == "entityflame" and inf:GetParent() == self then
		local dm2 = DamageInfo()
		dm2:SetDamagePosition( self:WorldSpaceCenter() )
		dm2:SetDamageForce( Vector( 0, 0, 1 ) )
		dm2:SetDamage( self:GetMaxHealth()*0.01 )
		dm2:SetAttacker( inf )
		dm2:SetInflictor( self )
		dm2:SetDamageType( DMG_BURN )
		self:TakeDamageInfo( dm2 )
		self:SetNWFloat( "BBQLevel", math.min( 1, self:GetNWFloat( "BBQLevel" ) +0.02 ) )
		return true
	end

	if self.IsKilled then dmg:ScaleDamage( 0 ) return true end

	if self:Health() > 0 then
		local spo = self:GetPos()
		if IsValid( atk ) and self:Visible( atk ) and ( ( !IsValid( self:GetEnemy() ) ) or ( ( self:Disposition( atk ) == D_HT
		or self:Disposition( atk ) == D_FR ) and atk:GetPos():Distance( spo ) +256 < self:GetEnemy():GetPos():Distance( spo ) ) ) then
			self:UpdateEnemyMemory( atk, atk:GetPos() )
			self:SetEnemy( atk )
		end

		if self:IsCurrentSchedule( SCHED_MELEE_ATTACK1 ) or self:IsCurrentSchedule( SCHED_MELEE_ATTACK2 ) then
			self:SetSchedule( SCHED_FAIL_NOSTOP )
		end

		local fir = false
		if !self:IsOnFire() and ( dmg:IsDamageType( DMG_BURN ) or dmg:IsDamageType( DMG_SLOWBURN ) ) then
			self:Ignite( 10 )
		end
		if !self.OnFire and self:IsOnFire() and self:GetMeleeFinish() <= CurTime() and self:GetRangeFinish() <= CurTime() then
			self:SetRunAnim( 4 )
			self.OnFire = true
			self.NextVoice = 0
			fir = true
		end
		if ( fir or ( self:IsOnFire() and self.NextVoice <= CurTime() ) or !self:IsOnFire() ) and self.NextPain <= CurTime() then
			self.NextPain = CurTime() +1
			self.NextVoice = CurTime() +math.Rand( 2, 4 )
			self:StopSound( self.SoundPain )
			self:EmitSound( fir and self.SoundFire or self.SoundPain )
		end
	else
		self.Stunning = 0
		local wep = self:GetActiveWeapon()
		if IsValid( wep ) and wep:GetClass() == "weapon_xdetk" then
			wep:SetHoldType( "normal" )
			wep:SetupWeaponHoldTypeForAI( "normal", false )
		end
		self:ClearSchedule()
		self:BecomeRagdoll( dmg )
		
		local arena = nw.GetGlobal( 'MagicArena' )
		local arenaMob = self.ArenaMob
		local arenaZone = self.ArenaZone
		if arena and arenaMob and arenaZone then
			local attacker = arena[arenaZone]
			if IsValid( attacker ) then
				inf = atk
				atk = attacker
			end
		end

		if IsValid( atk ) and IsValid( inf ) and atk != Entity( 0 ) then
			hook.Call( "OnNPCKilled", GAMEMODE, self, atk, inf )
		end
		return
	end

	if ( dmg:IsExplosionDamage() or dmg:IsDamageType( DMG_BLAST ) or dmg:IsDamageType( DMG_AIRBOAT ) ) and self.Stunning <= CurTime() then
		self.StunTotal = self.StunTotal +dmg:GetDamage()
		if self.StunTotal >= self:GetMaxHealth()*0.1 and self.NextFlinch <= CurTime() then
			self.StunTotal = -self:GetMaxHealth()*0.2
			self.NextFlinch = CurTime() +1
			local hitp = dmg:GetDamagePosition()
			local hita = ( hitp -self:GetPos() ):Angle()
			local _, ang = WorldToLocal( Vector(), Angle( self:GetAPit(), self:GetAYaw(), 0 ), Vector(), Angle( 0, hita.yaw, 0 ) )
			local yy, ss = ang.yaw, 0
			if yy >= -45 and yy < 45 then
				ss = 2
			elseif yy >= 45 and yy < 135 then
				ss = 3
			elseif yy >= 135 or yy < -135 then
				ss = 1
			else
				ss = 4
			end
			self:GetStunned( ss )
		end
	end
	if self.NextFlinch <= 0 then
		self:RestartGesture( math.random( 1, 2 ) == 1 and ACT_GESTURE_FLINCH_CHEST or ACT_GESTURE_FLINCH_STOMACH )
		self.NextFlinch = CurTime() +0.1
	end
end

function ENT:BecomeRagdoll( dmg )
	if self.IsKilled then return end
	self.IsKilled = true
	self:DropRock()
	self:SetMaxYawSpeed( 1 )
	self:EmitSound( self.SoundDead )
	local mov, tim, act = self:GetMoveVelocity():Length() > 200, 0, self:GetActivity()
	self:ClearSchedule()
	self:SetNPCState( NPC_STATE_NONE )
	if self:IsOnGround() and act != ACT_JUMP and act != ACT_CLIMB_DISMOUNT and act != ACT_CLIMB_UP and act != ACT_CLIMB_DOWN then
		self:SetSchedule( mov and SCHED_SPECIAL_ATTACK1 or SCHED_SPECIAL_ATTACK2 )
		tim = mov and 1.4 or 2.8
		if self.XDEMT then
            timer.Simple( 0.2, function()
                if IsValid( self ) and mov then
                    self:SetBodygroup( 0, math.random( 3, 8 ) )
                end
            end )
        end
	end
	local pos, fce, dm2 = dmg:GetDamagePosition(), dmg:GetDamageForce(), dmg
	local tname = "["..self:EntIndex().."]xdetk_die"
	timer.Create( tname, tim, 1, function()
		if !IsValid( self ) then timer.Remove( tname ) return end
		self:SetNoDraw( true )
		self:SetNotSolid( true )
		SafeRemoveEntityDelayed( self, 0.1 )

		local svr = self:GetShouldServerRagdoll()
		local rag = ents.Create( "prop_ragdoll" )
		rag:SetModel( self:GetModel() )
		rag:SetPos( self:GetPos() )
		rag:SetAngles( self:GetAngles() )
		rag:SetNWFloat( "BBQLevel", self:GetNWFloat( "BBQLevel" ) )
		rag:SetOwner( self )
		rag:Spawn()
		rag:SetCollisionGroup( svr and COLLISION_GROUP_NONE or COLLISION_GROUP_DEBRIS )
		rag:GetPhysicsObject():ApplyForceOffset( fce, pos )
		if self.XDEMT then rag:SetBodygroup( 0, 3 ) end
		rag:TakeDamageInfo( dm2 )
		rag:EmitSound( "XDETK.Ground" )
		if self:IsOnFire() then rag:Ignite( 10 ) end

		if rag:GetNWFloat( "BBQLevel" ) < 1 then
			local tname = "["..rag:EntIndex().."]xdetk_burn"
			timer.Create( tname, 0.1, 0, function()
				if !IsValid( rag ) or rag:GetNWFloat( "BBQLevel" ) >= 1 then
					timer.Remove( tname )
					return
				end
				if rag:IsOnFire() then
					rag:SetNWFloat( "BBQLevel", math.min( 1, rag:GetNWFloat( "BBQLevel" ) +0.01 ) )
				end
			end )
		end

		local phy = rag:GetPhysicsObjectCount()
		if phy > 1 then
			for i=0, phy -1 do
				if i < 0 then continue end
				local num, fro = rag:GetPhysicsObjectNum( i )
				if IsValid( num ) then
					pos, ang = self:GetBonePosition( self:TranslatePhysBoneToBone( i ) )
					if pos == nil or ang == nil then continue end
					num:SetPos( pos )
					num:SetAngles( ang )
					if !svr then num:AddGameFlag( FVPHYSICS_NO_SELF_COLLISIONS ) end
				end
			end
		end

		undo.ReplaceEntity( self, rag )
		cleanup.ReplaceEntity( self, rag )
		if !svr then
			timer.Simple( 30, function()
				if IsValid( rag ) then rag:Fire( "FadeAndRemove" ) end
			end )
		end
		hook.Call( "CreateEntityRagdoll", GAMEMODE, self, rag )
	end )
end

function ENT:Think()
	self:NextThink( CurTime() +0.1 )
	local wep, ene = self:GetActiveWeapon(), self:GetEnemy()
	if GetConVar( "ai_disabled" ):GetInt() > 0 or self.IsKilled then
		return true
	end
	if !IsValid( self:GetActiveWeapon() ) or self:GetActiveWeapon():GetClass() != "weapon_xdetk" then
		self:Give( "weapon_xdetk" )
	end

	if self.OnFire and ( !self:IsOnFire() or self:WaterLevel() > 2 ) then
		self.OnFire = false
		self:Extinguish()
		self:SetRunAnim( math.random( 1, 3 ) )
	end
	if self.StunTotal != 0 then
		self.StunTotal = math.floor( self.StunTotal*0.99 )
	end

	local flo = !self:IsOnGround() and ( self:GetActivity() == ACT_CLIMB_UP or self:GetActivity() == ACT_CLIMB_DOWN or self:GetActivity() == ACT_JUMP )
	if self.OnFloat != flo then
		self.OnFloat = flo
		if flo then
			self.NextVoice = CurTime() +math.Rand( 1.5, 4.5 )
			self:EmitSound( self.SoundClimb )
			if self.XDEMT then self:SetBodygroup( 0, 1 ) end
		elseif self:IsOnGround() then
			self:RestartGesture( ACT_LAND )
			self:EmitSound( self:WaterLevel() >= 1 and self.SoundFWater or self.SoundFStep )
		end
	elseif !self.OnFloat then
		if self:IsMoving() then
			self:SetSaveValue( "m_flTimeLastMovement", 0 )
		end
	end
	if self.NextVoice <= CurTime() then
		if IsValid( ene ) and self:Visible( ene ) and ene:GetPos():Distance( self:GetPos() ) <= 1024 then
			if math.random( 1, 4 ) == 1 then
				self:EmitSound( self:IsOnFire() and self.SoundPain or self.SoundFound )
				self.NextVoice = CurTime() +math.Rand( 3, 6 )
				if self.XDEMT then self:SetBodygroup( 0, math.random( 5, 7 ) ) end
			end
		else
			if math.random( 1, 4 ) == 1 then
				self:EmitSound( self:IsOnFire() and self.SoundPain or self.SoundIdle )
				self.NextVoice = CurTime() +math.Rand( 3, 6 )
				if self.XDEMT then self:SetBodygroup( 0, 2 ) end
			end
		end
	end
	if self.OnFloat or self.Stunning > CurTime() then return true end
	if self.Stunning > 0 and self.Stunning <= CurTime() then
		self.Stunning = 0
		local wep = self:GetActiveWeapon()
		wep:SetHoldType( "normal" )
		wep:SetupWeaponHoldTypeForAI( "normal", false )
		self:SetSchedule( SCHED_FAIL_NOSTOP )
		self:SetNPCState( IsValid( ene ) and NPC_STATE_COMBAT or NPC_STATE_IDLE )
		self:DropRock()
	end
	if self.AimStop > 0 and self.AimStop <= CurTime() then
		self.AimStop, self.AimTarget = 0, nil
	end

	if self.NextFeel <= CurTime() and ( !IsValid( ene ) or self:IsUnreachable( ene ) ) then
		self.NextFeel = CurTime() +1
		for k, v in ipairs( ents.FindInSphere( self:GetPos(), 1024 ) ) do
			if !IsValid( v ) or ( !v:IsPlayer() and !v:IsNPC() and !v:IsNextBot() ) or self:IsUnreachable( v ) then
				continue
			end
			if self:Disposition( v ) != D_HT and self:Disposition( v ) != D_FR then continue end
			self:UpdateEnemyMemory( v, v:GetPos() )
		end
	end

	if true then
		local head = self:GetPos()
		local TAR = self.AimTarget != nil and self.AimTarget or head +self:GetForward()*8 +self:GetMoveVelocity()
		if TAR:Distance( head ) > 1 then
			local AIM = ( TAR -head ):GetNormalized():Angle()
			local LER = LerpAngle( math.min( 1, FrameTime()*30 ), Angle( self:GetAPit(), self:GetAYaw(), 0 ), Angle( AIM.pitch, AIM.yaw, 0 ) )
			self:SetAPit( LER.pitch )
			self:SetAYaw( LER.yaw )

			local AP, AY = self:GetAPit(), self:GetAYaw()
			local VM = self:GetMoveVelocity():GetNormalized():Angle()
			local VA = Angle( AP, AY, 0 )
			local _, AA = WorldToLocal( Vector(), VA, Vector(), VM )
			local NP = 1
			local NY = AA.yaw/90
			if ( NY > 0 and NY <= 1 ) then
				NY = NY
				NP = 1 -NY
			elseif ( NY > 1 and NY <= 2 ) then
				NY = 1 -( NY -1 )
				NP = -1 +NY
			elseif ( NY <= 0 and NY > -1 ) then
				NY = NY
				NP = 1 +NY
			elseif ( NY <= -1 and NY >= -2 ) then
				NY = -1 -( NY +1 )
				NP = -( 1 +NY )
			end

			local per = math.Clamp( self:GetMeleeFinish() -CurTime(), 0, 1 )*0.25
			self:SetPoseParameter( "move_x", NP*( 1 -per ) )
			self:SetPoseParameter( "move_y", NY*( 1 -per ) )
			if math.abs( AA.yaw ) > 1 then self:SetAngles( Angle( 0, AY, 0 ) ) end
		end
	end
	
	local ene = self:GetEnemy()
	if IsValid( ene ) and self:GetRangeFinish() <= CurTime() and !self:IsCurrentSchedule( SCHED_MELEE_ATTACK1 ) and !self:IsCurrentSchedule( SCHED_MELEE_ATTACK2 ) then
		if ( ene:IsNPC() and ( ene:GetNPCState() == NPC_STATE_DEAD or ene:GetNPCState() == NPC_STATE_PLAYDEAD ) ) or ( ene:IsPlayer() and !ene:Alive() ) then
			self:SetEnemy( nil )
		end
		local sche = self.NextStand > CurTime() and SCHED_COMBAT_STAND or ( self:IsUnreachable( ene ) and SCHED_RUN_RANDOM or SCHED_CHASE_ENEMY )
		if self.AimTarget != nil and sche == SCHED_CHASE_ENEMY and IsValid( ene ) and self:GetPos():Distance( ene:GetPos() ) <= 64
		and self:GetMeleeFinish() > CurTime() then sche = SCHED_COMBAT_FACE end
		if !self:IsCurrentSchedule( sche ) then self:SetSchedule( sche ) end
	elseif !IsValid( ene ) then
		local sche = ( self.NextStand > CurTime() or math.random( 1, 3 ) == 1 ) and SCHED_IDLE_STAND or SCHED_IDLE_WANDER
		if !self:IsCurrentSchedule( SCHED_IDLE_STAND ) and !self:IsCurrentSchedule( SCHED_IDLE_WANDER ) and self:GetRangeFinish() <= CurTime() and self:GetMeleeFinish() <= CurTime() then
			self:SetSchedule( sche )
		end
	end
	if self:GetMeleeFinish() > 0 and self:GetMeleeFinish() <= CurTime() then
		if math.random( 1, 4 ) == 1 and !self.OnFire and ( !IsValid( ene ) or ene:GetPos():Distance( self:GetPos() ) > 300 or ene:GetPos():Distance( self:GetPos() ) <= 60 ) then
			self:SetSchedule( math.random( 1, 2 ) == 1 and SCHED_MELEE_ATTACK1 or SCHED_MELEE_ATTACK2 )
		end
		self:SetMeleeFinish( 0 ) self:SetRangeFinish( 0 )
		self:DropRock()
		self:EmitSound( self.SoundFound )
		self.NextVoice = CurTime() +math.Rand( 3, 6 )
	elseif self:GetRangeFinish() > 0 and self:GetRangeFinish() <= CurTime() then
		if math.random( 1, 4 ) == 1 and !self.OnFire and ( !IsValid( ene ) or ene:GetPos():Distance( self:GetPos() ) > 300 or ene:GetPos():Distance( self:GetPos() ) <= 60 ) then
			self:SetSchedule( math.random( 1, 2 ) == 1 and SCHED_MELEE_ATTACK1 or SCHED_MELEE_ATTACK2 )
		end
		self:SetRangeFinish( 0 ) self:SetRangeFinish( 0 )
		self:DropRock()
		self:EmitSound( self.SoundFound )
		self.NextVoice = CurTime() +math.Rand( 3, 6 )
	end

	if true then
		local sp = self:GetPos()
		local ep = self.AimTarget != nil and self.AimTarget or sp +self:GetForward()*64
		local tr = util.TraceHull( {
			start = sp,
			endpos = sp +( ep -sp ):GetNormalized()*96,
			filter = self,
			mask = MASK_SHOT_HULL,
			mins = Vector( -64, -64, -64 ),
			maxs = Vector( 64, 64, 64 )
		} )
		if !self:CanAttack( tr.Entity ) then
			tr = util.TraceHull( {
				start = sp,
				endpos = sp +( ep -sp ):GetNormalized()*96,
				filter = self,
				mask = MASK_SHOT_HULL,
				mins = self:OBBMins(),
				maxs = self:OBBMaxs(),
			} )
		end
		if tr.Entity == ene then
			if tr.StartPos:Distance( tr.HitPos ) <= 32 then self.NextStand = CurTime() +0.5 end
		end
		if self:CanAttack( tr.Entity ) and self:GetMeleeFinish() <= CurTime() and tr.StartPos:Distance( tr.HitPos ) <= 64 and self:GetRangeFinish() <= CurTime() and !IsValid( self.HandRock ) then
			self:RemoveGesture( ACT_GESTURE_MELEE_ATTACK1 )
			self:RemoveGesture( ACT_GESTURE_MELEE_ATTACK2 )
			self:RestartGesture( self:IsMoving() and ACT_GESTURE_MELEE_ATTACK2 or ACT_GESTURE_MELEE_ATTACK1 )
			self:EmitSound( self.SoundAttack )
			self.NextVoice = CurTime() +math.Rand( 1.5, 4.5 )
			self:SetPlaybackRate( 1 )
			self:SetMeleeFinish( CurTime() +1.5 )
			self:SetRangeFinish( 0 )
			self:NextThink( CurTime() )
			self.AimTarget = tr.HitPos
			self.AimStop = CurTime() +0.2
			timer.Create( "["..self:EntIndex().."]xdetk_attack", 0.3, 1, function()
				if !IsValid( self ) or self.IsKilled then return end
				local filt, hit, sp = { self, Entity( 0 ) }, false, self:WorldSpaceCenter()
				local tow = self.AimTarget != nil and ( self.AimTarget -sp ):Angle() or self:GetAngles()
				while true do
					local tr = util.TraceHull( {
						start = sp,
						endpos = sp +tow:Forward()*128,
						filter = filt,
						mins = Vector( -16, -16, -32 ),
						maxs = Vector( 16, 16, 32 ),
						mask = MASK_SHOT_HULL
					} )
					if tr.Hit then
						if !hit and !tr.Entity:IsWorld() then
							sound.Play( self.SoundHitW, tr.HitPos )
							hit = true
						end
						if ( tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsNextBot() ) and tr.Entity:Health() > 0 then tr.Entity:EmitSound( self.SoundHitB ) end
						util.ScreenShake( tr.HitPos, 16, 16, 0.5, 256 )
						if IsValid( tr.Entity ) then
							local str = !( tr.Entity:IsNPC() or tr.Entity:IsPlayer() or tr.Entity:IsNextBot() )
							local eye = self:GetForward()
							local dmg = DamageInfo()
							dmg:SetDamageType( bit.bor( DMG_AIRBOAT, DMG_CRUSH ) )
							dmg:SetDamage( math.random( 25, 50 )*self.Damage )
							dmg:SetAttacker( self )
							dmg:SetInflictor( self )
							dmg:SetDamagePosition( tr.HitPos )
							dmg:SetDamageForce( eye*16384 )
							tr.Entity:DispatchTraceAttack( dmg, tr )
							table.insert( filt, tr.Entity )
							if IsValid( tr.Entity:GetPhysicsObject() ) and !tr.Entity:IsPlayer() then
								tr.Entity:GetPhysicsObject():AddVelocity( eye*1024 )
							end
							local punt = tr.Entity:IsPlayer() and Vector( eye.x*512, eye.y*512, math.random( 300, 400 ) ) or Vector( eye.x*1024, eye.y*1024, math.random( 128, 256 ) )
							tr.Entity:SetVelocity( punt )
						end
					end
					break
				end
				if !hit then self:EmitSound( self.SoundMiss ) end
			end )
		elseif !self.OnFloat then
			if self.NextStand > 0 then self.NextStand = 0 end
			local sp, ep = self:WorldSpaceCenter(), IsValid( ene ) and ene:BodyTarget( sp ) or ( sp +self:GetForward()*64 )
			local tr = util.TraceHull( {
				start = sp,
				endpos = ep,
				filter = self,
				mask = MASK_NPCSOLID_BRUSHONLY,
				mins = Vector( -8, -8, -8 ),
				maxs = Vector( 8, 8, 8 )
			} )
			if !tr.Hit then
				self.AimTarget = tr.HitPos
				self.AimStop = CurTime() +0.2
				tr = util.TraceHull( {
					start = sp,
					endpos = ep,
					filter = self,
					mask = MASK_SHOT_HULL,
					mins = Vector( -8, -8, -8 ),
					maxs = Vector( 8, 8, 8 )
				} )
				if IsValid( ene ) and ( !tr.Hit or tr.Entity == ene or ( tr.Entity:Health() > 0 and self:Disposition( tr.Entity ) != D_LI and self:Disposition( tr.Entity ) != D_NU ) ) then
					if self:GetMeleeFinish() <= CurTime() and self:GetRangeFinish() <= CurTime() and IsValid( ene ) and self:Visible( ene ) and ene:WaterLevel() <= 2 and self:HasEnemyMemory() and !IsValid( self.HandRock ) then
						local dis = tr.StartPos:Distance( tr.HitPos )
						if dis > 512 and dis <= 2048 and self:GetRangeFinish() <= CurTime() and math.random( 1, self:IsUnreachable( ene ) and 20 or 40 ) == 1 then
							local qui = math.random( 1, 2 ) == 1
							self:SetSchedule( qui and SCHED_RANGE_ATTACK1 or SCHED_RANGE_ATTACK2 )
							self:SetRangeFinish( CurTime() +3 )
							self:SetMeleeFinish( 0 )
						end
					end
				end
			end
		end
	end
	return true
end

function ENT:SelectSchedule()
	self:SetSchedule( SCHED_FAIL_NOSTOP )
end
