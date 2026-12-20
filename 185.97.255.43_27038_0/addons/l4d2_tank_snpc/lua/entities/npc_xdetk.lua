-- oink.industries
-- lua source: addons/l4d2_tank_snpc/lua/entities/npc_xdetk.lua
AddCSLuaFile()

-- Локализация часто используемых глобальных функций для максимальной скорости LuaJIT
local CurTime = CurTime
local IsValid = IsValid
local Vector = Vector
local Angle = Angle
local VectorRand = VectorRand
local LerpAngle = LerpAngle
local FrameTime = FrameTime
local WorldToLocal = WorldToLocal
local DamageInfo = DamageInfo
local SafeRemoveEntityDelayed = SafeRemoveEntityDelayed
local tonumber = tonumber
local ipairs = ipairs
local math_random = math.random
local math_Rand = math.Rand
local math_min = math.min
local math_max = math.max
local math_Clamp = math.Clamp
local math_abs = math.abs
local math_floor = math.floor
local string_Explode = string.Explode
local string_find = string.find
local string_lower = string.lower
local table_insert = table.insert
local bit_bor = bit.bor
local util_TraceHull = util.TraceHull
local util_ScreenShake = util.ScreenShake
local util_IsValidModel = util.IsValidModel
local ents_Create = ents.Create
local ents_FindInSphere = ents.FindInSphere
local sound_Play = sound.Play
local timer_Create = timer.Create
local timer_Simple = timer.Simple
local timer_Remove = timer.Remove
local hook_Call = hook.Call

-- Кэширование ConVar и константных векторов/углов (исключает аллокацию мусора в Think)
local cvar_ai_disabled = GetConVar( "ai_disabled" )

local VEC_ZERO = Vector( 0, 0, 0 )
local ANG_ZERO = Angle( 0, 0, 0 )
local VEC_UP_1 = Vector( 0, 0, 1 )
local VEC_UP_16 = Vector( 0, 0, 16 )
local VEC_UP_128 = Vector( 0, 0, 128 )
local VEC_UP_300 = Vector( 0, 0, 300 )

local VEC_SPAWN_MIN = Vector( -18, -18, 0 )
local VEC_SPAWN_MAX = Vector( 18, 18, 100 )
local VEC_MELEE_BOX_MIN = Vector( -64, -64, -64 )
local VEC_MELEE_BOX_MAX = Vector( 64, 64, 64 )
local VEC_HIT_MIN = Vector( -16, -16, -32 )
local VEC_HIT_MAX = Vector( 16, 16, 32 )
local VEC_RANGE_MIN = Vector( -8, -8, -8 )
local VEC_RANGE_MAX = Vector( 8, 8, 8 )

local ANG_ROCK_CONCRETE = Angle( 0, 90, 0 )
local ANG_ROCK_TRUNK = Angle( 0, 0, 90 )

-- Переиспользуемые структуры для трассировки в основном потоке (Think)
local tr_out = {}
local tr_data = {
	start = VEC_ZERO,
	endpos = VEC_ZERO,
	filter = nil,
	mask = MASK_SHOT_HULL,
	mins = VEC_ZERO,
	maxs = VEC_ZERO,
	output = tr_out
}

-- Квадраты дистанций для замены медленного :Distance() на :DistToSqr()
local DIST_SQR_2048 = 2048 * 2048
local DIST_SQR_1024 = 1024 * 1024
local DIST_SQR_512  = 512 * 512
local DIST_SQR_300  = 300 * 300
local DIST_SQR_160  = 160 * 160
local DIST_SQR_64   = 64 * 64
local DIST_SQR_60   = 60 * 60
local DIST_SQR_32   = 32 * 32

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
ENT.MoveSpeedMult = 1.5 -- Скорость перемещения (1.0 = обычная, 1.5 = быстрее на 50%)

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

	local t2 = util_TraceHull( {
		start = tr.StartPos,
		endpos = tr.HitPos,
		filter = ply,
		mins = VEC_SPAWN_MIN,
		maxs = VEC_SPAWN_MAX,
		mask = MASK_SHOT_HULL
	} )
	local ent = ents_Create( ClassName )
	ent:SetPos( t2.HitPos + t2.HitNormal )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw + 180, 0 ) )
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
		self:NetworkVarNotify( "RunAnim", function( ent, name, old, new )
			local wep = ent:GetActiveWeapon()
			if IsValid( wep ) and wep:GetClass() == "weapon_xdetk" then
				timer_Create( "[" .. ent:EntIndex() .. "]xdetk_run", 0.1, 1, function()
					if IsValid( ent ) and IsValid( wep ) and !ent.IsKilled then
						ent:DropRock()
						wep:SetupWeaponHoldTypeForAI( "normal", false )
						wep:SetHoldType( "normal" )
						ent:SetSchedule( ( ent:IsCurrentSchedule( SCHED_CHASE_ENEMY ) or ent:IsCurrentSchedule( SCHED_RUN_RANDOM ) ) and ent:GetCurrentSchedule() or SCHED_FAIL_NOSTOP )
						ent:SetMeleeFinish( 0 )
						ent:SetRangeFinish( 0 )
					end
				end )
			end
		end )
		return
	end
end

function ENT:Initialize()
	self:AddFlags( FL_OBJECT + FL_NPC )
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
	self:SetRunAnim( math_random( 1, 3 ) )

	self:CapabilitiesAdd( CAP_MOVE_GROUND )
	self:CapabilitiesAdd( CAP_AUTO_DOORS )
	self:CapabilitiesAdd( CAP_NO_HIT_SQUADMATES )
	self:CapabilitiesAdd( CAP_MOVE_JUMP )
	self:CapabilitiesAdd( CAP_MOVE_CLIMB )
	self:CapabilitiesAdd( CAP_SQUAD )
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

function ENT:OnRemove()
	local idx = self:EntIndex()
	timer_Remove( "[" .. idx .. "]xdetk_run" )
	timer_Remove( "[" .. idx .. "]xdetk_attack" )
	timer_Remove( "[" .. idx .. "]xdetk_die" )
end

function ENT:CanAttack( ent )
	if !IsValid( ent ) or ent == self or ent:GetOwner() == self or ent:GetParent() == self then return false end
	local cls = ent:GetClass()
	if cls == "sent_xdetk" then return false end
	local hp = ent:Health()
	if hp <= 0 then
		local mdl = ent:GetModel()
		if !mdl or !util_IsValidModel( mdl ) then return false end
		if cls != "prop_physics" and cls != "prop_physics_multiplayer" then return false end
	end
	if ent:IsNPC() or ent:IsPlayer() or ent:IsNextBot() then
		local disp = self:Disposition( ent )
		if disp == D_LI or disp == D_NU then return false end
	end
	return true
end

function ENT:HandleAnimEvent( eve, tim, cyc, typ, opt )
	if eve == 503 then
		local ct = CurTime()
		if !IsValid( self.HandRock ) and self:GetRangeFinish() > ct then
			self:EmitSound( self.SoundPickup )
			self.NextVoice = ct + 3 + math_Rand( 1.5, 4.5 )
			self:SetRangeFinish( ct + 2 )
			self:SetMeleeFinish( 0 )

			local mdl, fol = "models/props_debris/concrete_chunk01a.mdl", false
			tr_data.start = self:WorldSpaceCenter()
			tr_data.endpos = self:GetPos()
			tr_data.filter = self
			tr_data.mins = VEC_HIT_MIN
			tr_data.maxs = VEC_HIT_MAX
			tr_data.mask = MASK_NPCSOLID_BRUSHONLY
			util_TraceHull( tr_data )

			if tr_out.Hit and ( tr_out.MatType == MAT_GRASS or tr_out.MatType == MAT_FOLIAGE or tr_out.MatType == MAT_SNOW ) then
				mdl, fol = "models/props_foliage/tree_trunk.mdl", true
			end

			local att = self:LookupAttachment( "debris" )
			if att and att > 0 then
				local at2 = self:GetAttachment( att )
				local roc = ents_Create( "base_anim" )
				roc:SetPos( at2.Pos )
				roc:SetAngles( at2.Ang + ( !fol and ANG_ROCK_CONCRETE or ANG_ROCK_TRUNK ) )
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
		local act = self:GetActivity()
		if act != ACT_RANGE_ATTACK1 and act != ACT_RANGE_ATTACK2 then return true end
		local sp, ene, sa = self:WorldSpaceCenter(), self:GetEnemy(), self.HandRock:GetAngles()
		local att = self:LookupAttachment( "debris" )
		if att and att > 0 then
			local at2 = self:GetAttachment( att )
			sp = at2.Pos
			sa = at2.Ang + ( self.HandRock:GetModel() == "models/props_debris/concrete_chunk01a.mdl" and ANG_ROCK_CONCRETE or ANG_ROCK_TRUNK )
		end
		local rock = ents_Create( "sent_xdetk" )
		rock:SetPos( sp )
		rock:SetAngles( sa )
		rock:SetModel( self.HandRock:GetModel() )
		rock:SetOwner( self )
		rock:Spawn()
		rock:Activate()
		rock.Damage = self.Damage
		self:EmitSound( self.SoundThrow )

		local phys = rock:GetPhysicsObject()
		if IsValid( phys ) then
			if IsValid( ene ) then
				local rpos = rock:GetPos()
				local headPos = ene:HeadTarget( rpos )
				local dis = headPos:Distance( rpos )
				local vel = ene:IsNPC() and ene:GetMoveVelocity() or ene:GetVelocity()
				local spd = 1280
				local fan = ( headPos + vel * ( dis / spd ) - sp ):Angle()
				phys:SetVelocity( fan:Forward() * spd + Vector( 0, 0, dis * 0.25 ) )
			else
				phys:SetVelocity( Angle( self:GetAPit(), self:GetAYaw(), 0 ):Forward() * 1024 + VEC_UP_300 )
			end
		end
		self.HandRock:Remove()
		self.HandRock = nil
		return true
	elseif eve == 500 then
		return true
	elseif eve == 501 then
		local st2 = tonumber( string_Explode( " ", opt )[ 2 ] )
		if self.XDEMT and st2 then self:SetBodygroup( 0, st2 ) end
		return true
	elseif eve == 502 then
		return true
	elseif eve == 505 then
		self:EmitSound( self:WaterLevel() >= 1 and self.SoundFWater or self.SoundFStep )
		return true
	elseif eve == 506 then
		util_ScreenShake( self:GetPos(), 4, 8, 0.5, 1024 )
		return true
	end
end

local stuns = { SCHED_SPECIAL_ATTACK1, SCHED_SPECIAL_ATTACK2, SCHED_RANGE_ATTACK1, SCHED_RANGE_ATTACK2 }
function ENT:GetStunned( side )
	local wep = self:GetActiveWeapon()
	if !IsValid( wep ) or wep:GetClass() != "weapon_xdetk" then
		wep = self:Give( "weapon_xdetk" )
	end
	if IsValid( wep ) then
		wep:SetHoldType( "normal" )
		wep:SetupWeaponHoldTypeForAI( "normal", true )
	end
	local ct = CurTime()
	self:SetNPCState( NPC_STATE_NONE )
	self:ClearSchedule()
	self:SetSchedule( stuns[ side ] )
	self.Stunning = ct + math_Rand( 2, 3 )
	self:SetEnemy( nil )
	self:ClearEnemyMemory()
	self:SetMeleeFinish( 0 )
	self:SetRangeFinish( 0 )
	self:EmitSound( self.SoundFail )
	self.NextVoice = ct + math_Rand( 2, 4 )
	self:DropRock()
end

function ENT:DropRock()
	if IsValid( self.HandRock ) then
		local sp, sa = self:WorldSpaceCenter(), self:GetAngles()
		local att = self:LookupAttachment( "debris" )
		if att and att > 0 then
			local at2 = self:GetAttachment( att )
			sp, sa = at2.Pos + VEC_UP_16, at2.Ang
		end
		local rock = ents_Create( "sent_xdetk" )
		rock:SetPos( sp )
		rock:SetAngles( sa )
		rock:SetModel( self.HandRock:GetModel() )
		rock:SetOwner( self )
		rock:Spawn()
		rock:Activate()
		rock.Damage = self.Damage
		local phys = rock:GetPhysicsObject()
		if IsValid( phys ) then
			phys:SetVelocity( VectorRand():GetNormalized() * 64 + VEC_UP_128 )
		end
		self.HandRock:Remove()
		self.HandRock = nil
	end
end

function ENT:OnTakeDamage( dmg )
	local dmgAmt = dmg:GetDamage()
	if dmgAmt < 1 then dmg:ScaleDamage( 0 ) return true end
	local atk, inf = dmg:GetAttacker(), dmg:GetInflictor()

	if IsValid( atk ) and atk != self and atk:IsNPC() then
		local atkDisp = atk:Disposition( self )
		local selfDisp = self:Disposition( atk )
		if atkDisp != D_HT and atkDisp != D_FR and selfDisp != D_HT and selfDisp != D_FR then
			dmg:ScaleDamage( 0 )
			return true
		end
	end

	local newHp = math_max( 0, self:Health() - dmgAmt )
	self:SetHealth( newHp )

	if IsValid( inf ) and inf:GetClass() == "entityflame" and inf:GetParent() == self then
		local dm2 = DamageInfo()
		dm2:SetDamagePosition( self:WorldSpaceCenter() )
		dm2:SetDamageForce( VEC_UP_1 )
		dm2:SetDamage( self:GetMaxHealth() * 0.01 )
		dm2:SetAttacker( inf )
		dm2:SetInflictor( self )
		dm2:SetDamageType( DMG_BURN )
		self:TakeDamageInfo( dm2 )
		self:SetNWFloat( "BBQLevel", math_min( 1, self:GetNWFloat( "BBQLevel" ) + 0.02 ) )
		return true
	end

	if self.IsKilled then dmg:ScaleDamage( 0 ) return true end

	local ct = CurTime()
	if newHp > 0 then
		local spo = self:GetPos()
		local ene = self:GetEnemy()
		if IsValid( atk ) and self:Visible( atk ) then
			local atkPos = atk:GetPos()
			local disp = self:Disposition( atk )
			if !IsValid( ene ) or ( ( disp == D_HT or disp == D_FR ) and atkPos:Distance( spo ) + 256 < ene:GetPos():Distance( spo ) ) then
				self:UpdateEnemyMemory( atk, atkPos )
				self:SetEnemy( atk )
			end
		end

		if self:IsCurrentSchedule( SCHED_MELEE_ATTACK1 ) or self:IsCurrentSchedule( SCHED_MELEE_ATTACK2 ) then
			self:SetSchedule( SCHED_FAIL_NOSTOP )
		end

		local fir = false
		local onFire = self:IsOnFire()
		if !onFire and ( dmg:IsDamageType( DMG_BURN ) or dmg:IsDamageType( DMG_SLOWBURN ) ) then
			self:Ignite( 10 )
			onFire = self:IsOnFire()
		end
		if !self.OnFire and onFire and self:GetMeleeFinish() <= ct and self:GetRangeFinish() <= ct then
			self:SetRunAnim( 4 )
			self.OnFire = true
			self.NextVoice = 0
			fir = true
		end
		if ( fir or ( onFire and self.NextVoice <= ct ) or !onFire ) and self.NextPain <= ct then
			self.NextPain = ct + 1
			self.NextVoice = ct + math_Rand( 2, 4 )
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
		if IsValid( atk ) and IsValid( inf ) and atk != Entity( 0 ) then
			hook_Call( "OnNPCKilled", GAMEMODE, self, atk, inf )
		end
		return
	end

	if ( dmg:IsExplosionDamage() or dmg:IsDamageType( DMG_BLAST ) or dmg:IsDamageType( DMG_AIRBOAT ) ) and self.Stunning <= ct then
		self.StunTotal = self.StunTotal + dmgAmt
		local maxHp = self:GetMaxHealth()
		if self.StunTotal >= maxHp * 0.1 and self.NextFlinch <= ct then
			self.StunTotal = -maxHp * 0.2
			self.NextFlinch = ct + 1
			local hitp = dmg:GetDamagePosition()
			local hita = ( hitp - self:GetPos() ):Angle()
			local _, ang = WorldToLocal( VEC_ZERO, Angle( self:GetAPit(), self:GetAYaw(), 0 ), VEC_ZERO, Angle( 0, hita.yaw, 0 ) )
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
		self:RestartGesture( math_random( 1, 2 ) == 1 and ACT_GESTURE_FLINCH_CHEST or ACT_GESTURE_FLINCH_STOMACH )
		self.NextFlinch = ct + 0.1
	end
end

function ENT:BecomeRagdoll( dmg )
	if self.IsKilled then return end
	self.IsKilled = true
	self:DropRock()
	self:SetMaxYawSpeed( 1 )
	self:EmitSound( self.SoundDead )
	local mov = self:GetMoveVelocity():LengthSqr() > 40000 -- 200^2
	local tim = 0
	local act = self:GetActivity()
	self:ClearSchedule()
	self:SetNPCState( NPC_STATE_NONE )
	if self:IsOnGround() and act != ACT_JUMP and act != ACT_CLIMB_DISMOUNT and act != ACT_CLIMB_UP and act != ACT_CLIMB_DOWN then
		self:SetSchedule( mov and SCHED_SPECIAL_ATTACK1 or SCHED_SPECIAL_ATTACK2 )
		tim = mov and 1.4 or 2.8
		if self.XDEMT then
			timer_Simple( 0.2, function()
				if IsValid( self ) and mov then
					self:SetBodygroup( 0, math_random( 3, 8 ) )
				end
			end )
		end
	end
	local pos, fce, dm2 = dmg:GetDamagePosition(), dmg:GetDamageForce(), dmg
	local tname = "[" .. self:EntIndex() .. "]xdetk_die"
	timer_Create( tname, tim, 1, function()
		if !IsValid( self ) then timer_Remove( tname ) return end
		self:SetNoDraw( true )
		self:SetNotSolid( true )
		SafeRemoveEntityDelayed( self, 0.1 )

		local svr = self:GetShouldServerRagdoll()
		local rag = ents_Create( "prop_ragdoll" )
		rag:SetModel( self:GetModel() )
		rag:SetPos( self:GetPos() )
		rag:SetAngles( self:GetAngles() )
		rag:SetNWFloat( "BBQLevel", self:GetNWFloat( "BBQLevel" ) )
		rag:SetOwner( self )
		rag:Spawn()
		rag:SetCollisionGroup( svr and COLLISION_GROUP_NONE or COLLISION_GROUP_DEBRIS )
		local ragPhys = rag:GetPhysicsObject()
		if IsValid( ragPhys ) then
			ragPhys:ApplyForceOffset( fce, pos )
		end
		if self.XDEMT then rag:SetBodygroup( 0, 3 ) end
		rag:TakeDamageInfo( dm2 )
		rag:EmitSound( "XDETK.Ground" )
		if self:IsOnFire() then rag:Ignite( 10 ) end

		if rag:GetNWFloat( "BBQLevel" ) < 1 then
			local burnTimer = "[" .. rag:EntIndex() .. "]xdetk_burn"
			timer_Create( burnTimer, 0.1, 0, function()
				if !IsValid( rag ) or rag:GetNWFloat( "BBQLevel" ) >= 1 then
					timer_Remove( burnTimer )
					return
				end
				if rag:IsOnFire() then
					rag:SetNWFloat( "BBQLevel", math_min( 1, rag:GetNWFloat( "BBQLevel" ) + 0.01 ) )
				end
			end )
		end

		local phy = rag:GetPhysicsObjectCount()
		if phy > 1 then
			for i = 0, phy - 1 do
				local num = rag:GetPhysicsObjectNum( i )
				if IsValid( num ) then
					local bpos, bang = self:GetBonePosition( self:TranslatePhysBoneToBone( i ) )
					if bpos and bang then
						num:SetPos( bpos )
						num:SetAngles( bang )
						if !svr then num:AddGameFlag( FVPHYSICS_NO_SELF_COLLISIONS ) end
					end
				end
			end
		end

		undo.ReplaceEntity( self, rag )
		cleanup.ReplaceEntity( self, rag )
		if !svr then
			timer_Simple( 30, function()
				if IsValid( rag ) then rag:Fire( "FadeAndRemove" ) end
			end )
		end
		hook_Call( "CreateEntityRagdoll", GAMEMODE, self, rag )
	end )
end

function ENT:Think()
	local ct = CurTime()
	self:NextThink( ct + 0.1 )

	if self.IsKilled or ( cvar_ai_disabled and cvar_ai_disabled:GetBool() ) then
		return true
	end

	local meleeFinish = self:GetMeleeFinish()
	local rangeFinish = self:GetRangeFinish()
	local isMoving = self:IsMoving()

	if meleeFinish <= ct and rangeFinish <= ct then
		if isMoving and !self.OnFloat then
			self:SetPlaybackRate( self.MoveSpeedMult )
		else
			self:SetPlaybackRate( 1.0 )
		end
	end

	local wep = self:GetActiveWeapon()
	if !IsValid( wep ) or wep:GetClass() != "weapon_xdetk" then
		wep = self:Give( "weapon_xdetk" )
	end

	local isOnFire = self:IsOnFire()
	local waterLvl = self:WaterLevel()

	if self.OnFire and ( !isOnFire or waterLvl > 2 ) then
		self.OnFire = false
		self:Extinguish()
		isOnFire = false
		self:SetRunAnim( math_random( 1, 3 ) )
	end

	if self.StunTotal != 0 then
		self.StunTotal = math_floor( self.StunTotal * 0.99 )
	end

	local isOnGround = self:IsOnGround()
	local act = self:GetActivity()
	local flo = !isOnGround and ( act == ACT_CLIMB_UP or act == ACT_CLIMB_DOWN or act == ACT_JUMP )
	if self.OnFloat != flo then
		self.OnFloat = flo
		if flo then
			self.NextVoice = ct + math_Rand( 1.5, 4.5 )
			self:EmitSound( self.SoundClimb )
			if self.XDEMT then self:SetBodygroup( 0, 1 ) end
		elseif isOnGround then
			self:RestartGesture( ACT_LAND )
			self:EmitSound( waterLvl >= 1 and self.SoundFWater or self.SoundFStep )
		end
	elseif !self.OnFloat and isMoving then
		self:SetSaveValue( "m_flTimeLastMovement", 0 )
	end

	local selfPos = self:GetPos()
	local ene = self:GetEnemy()
	local validEne = IsValid( ene )

	if self.NextVoice <= ct then
		if validEne and ene:GetPos():DistToSqr( selfPos ) <= DIST_SQR_1024 and self:Visible( ene ) then
			if math_random( 1, 4 ) == 1 then
				self:EmitSound( isOnFire and self.SoundPain or self.SoundFound )
				self.NextVoice = ct + math_Rand( 3, 6 )
				if self.XDEMT then self:SetBodygroup( 0, math_random( 5, 7 ) ) end
			end
		else
			if math_random( 1, 4 ) == 1 then
				self:EmitSound( isOnFire and self.SoundPain or self.SoundIdle )
				self.NextVoice = ct + math_Rand( 3, 6 )
				if self.XDEMT then self:SetBodygroup( 0, 2 ) end
			end
		end
	end

	if self.OnFloat or self.Stunning > ct then return true end

	if self.Stunning > 0 and self.Stunning <= ct then
		self.Stunning = 0
		if IsValid( wep ) then
			wep:SetHoldType( "normal" )
			wep:SetupWeaponHoldTypeForAI( "normal", false )
		end
		self:SetSchedule( SCHED_FAIL_NOSTOP )
		self:SetNPCState( validEne and NPC_STATE_COMBAT or NPC_STATE_IDLE )
		self:DropRock()
	end

	if self.AimStop > 0 and self.AimStop <= ct then
		self.AimStop, self.AimTarget = 0, nil
	end

	-- Оптимизированный поиск врагов: сначала быстрые проверки типов и Disposition, и только в конце тяжелый IsUnreachable
	if self.NextFeel <= ct and ( !validEne or self:IsUnreachable( ene ) ) then
		self.NextFeel = ct + 1
		local nearEnts = ents_FindInSphere( selfPos, 1024 )
		for i = 1, #nearEnts do
			local v = nearEnts[ i ]
			if !IsValid( v ) or v == self then continue end
			if !v:IsPlayer() and !v:IsNPC() and !v:IsNextBot() then continue end
			if v:Health() <= 0 then continue end
			local disp = self:Disposition( v )
			if disp != D_HT and disp != D_FR then continue end
			if self:IsUnreachable( v ) then continue end
			self:UpdateEnemyMemory( v, v:GetPos() )
		end
	end

	-- Поворот и расчёт PoseParameter без лишних вызовов API
	local moveVel = self:GetMoveVelocity()
	local selfFwd = self:GetForward()
	local TAR = self.AimTarget != nil and self.AimTarget or ( selfPos + selfFwd * 8 + moveVel )
	if TAR:DistToSqr( selfPos ) > 1 then
		local AIM = ( TAR - selfPos ):GetNormalized():Angle()
		local curPit, curYaw = self:GetAPit(), self:GetAYaw()
		local LER = LerpAngle( math_min( 1, FrameTime() * 30 ), Angle( curPit, curYaw, 0 ), Angle( AIM.pitch, AIM.yaw, 0 ) )
		local AP, AY = LER.pitch, LER.yaw
		self:SetAPit( AP )
		self:SetAYaw( AY )

		local VM = moveVel:GetNormalized():Angle()
		local VA = Angle( AP, AY, 0 )
		local _, AA = WorldToLocal( VEC_ZERO, VA, VEC_ZERO, VM )
		local NP = 1
		local NY = AA.yaw / 90
		if NY > 0 and NY <= 1 then
			NP = 1 - NY
		elseif NY > 1 and NY <= 2 then
			NY = 1 - ( NY - 1 )
			NP = -1 + NY
		elseif NY <= 0 and NY > -1 then
			NP = 1 + NY
		elseif NY <= -1 and NY >= -2 then
			NY = -1 - ( NY + 1 )
			NP = -( 1 + NY )
		end

		local per = math_Clamp( meleeFinish - ct, 0, 1 ) * 0.25
		local invPer = 1 - per
		self:SetPoseParameter( "move_x", NP * invPer )
		self:SetPoseParameter( "move_y", NY * invPer )
		if math_abs( AA.yaw ) > 1 then
			self:SetAngles( Angle( 0, AY, 0 ) )
		end
	end

	ene = self:GetEnemy()
	validEne = IsValid( ene )

	if validEne and rangeFinish <= ct and !self:IsCurrentSchedule( SCHED_MELEE_ATTACK1 ) and !self:IsCurrentSchedule( SCHED_MELEE_ATTACK2 ) then
		if ( ene:IsNPC() and ( ene:GetNPCState() == NPC_STATE_DEAD or ene:GetNPCState() == NPC_STATE_PLAYDEAD ) ) or ( ene:IsPlayer() and !ene:Alive() ) then
			self:SetEnemy( nil )
			validEne = false
		end
		local sche = self.NextStand > ct and SCHED_COMBAT_STAND or ( ( validEne and self:IsUnreachable( ene ) ) and SCHED_RUN_RANDOM or SCHED_CHASE_ENEMY )
		if self.AimTarget != nil and sche == SCHED_CHASE_ENEMY and validEne and selfPos:DistToSqr( ene:GetPos() ) <= DIST_SQR_64 and meleeFinish > ct then
			sche = SCHED_COMBAT_FACE
		end
		if !self:IsCurrentSchedule( sche ) then
			self:SetSchedule( sche )
		end
	elseif !validEne then
		local sche = ( self.NextStand > ct or math_random( 1, 3 ) == 1 ) and SCHED_IDLE_STAND or SCHED_IDLE_WANDER
		if !self:IsCurrentSchedule( SCHED_IDLE_STAND ) and !self:IsCurrentSchedule( SCHED_IDLE_WANDER ) and rangeFinish <= ct and meleeFinish <= ct then
			self:SetSchedule( sche )
		end
	end

	if meleeFinish > 0 and meleeFinish <= ct then
		if math_random( 1, 4 ) == 1 and !self.OnFire then
			local eneDistSqr = validEne and ene:GetPos():DistToSqr( selfPos ) or 0
			if !validEne or eneDistSqr > DIST_SQR_300 or eneDistSqr <= DIST_SQR_60 then
				self:SetSchedule( math_random( 1, 2 ) == 1 and SCHED_MELEE_ATTACK1 or SCHED_MELEE_ATTACK2 )
			end
		end
		self:SetMeleeFinish( 0 )
		self:SetRangeFinish( 0 )
		meleeFinish = 0
		rangeFinish = 0
		self:DropRock()
		self:EmitSound( self.SoundFound )
		self.NextVoice = ct + math_Rand( 3, 6 )
	elseif rangeFinish > 0 and rangeFinish <= ct then
		if math_random( 1, 4 ) == 1 and !self.OnFire then
			local eneDistSqr = validEne and ene:GetPos():DistToSqr( selfPos ) or 0
			if !validEne or eneDistSqr > DIST_SQR_300 or eneDistSqr <= DIST_SQR_60 then
				self:SetSchedule( math_random( 1, 2 ) == 1 and SCHED_MELEE_ATTACK1 or SCHED_MELEE_ATTACK2 )
			end
		end
		self:SetMeleeFinish( 0 )
		self:SetRangeFinish( 0 )
		meleeFinish = 0
		rangeFinish = 0
		self:DropRock()
		self:EmitSound( self.SoundFound )
		self.NextVoice = ct + math_Rand( 3, 6 )
	end

	-- Блок ближней и дальней атаки (с отсечением ненужных TraceHull)
	local hasHandRock = IsValid( self.HandRock )
	local canDoMelee = ( meleeFinish <= ct and rangeFinish <= ct and !hasHandRock )
	local needStandCheck = ( validEne and selfPos:DistToSqr( ene:GetPos() ) <= DIST_SQR_160 )

	local didMeleeAttack = false

	if canDoMelee or needStandCheck then
		local ep = self.AimTarget != nil and self.AimTarget or ( selfPos + selfFwd * 64 )
		local traceEnd = selfPos + ( ep - selfPos ):GetNormalized() * 96

		tr_data.start = selfPos
		tr_data.endpos = traceEnd
		tr_data.filter = self
		tr_data.mask = MASK_SHOT_HULL
		tr_data.mins = VEC_MELEE_BOX_MIN
		tr_data.maxs = VEC_MELEE_BOX_MAX
		util_TraceHull( tr_data )

		local hitEnt = tr_out.Entity
		local canAtk = self:CanAttack( hitEnt )

		-- Второй (узкий) TraceHull запускается ТОЛЬКО если широкий луч упёрся в геометрию/неатакуемый проп
		if tr_out.Hit and !canAtk then
			tr_data.mins = self:OBBMins()
			tr_data.maxs = self:OBBMaxs()
			util_TraceHull( tr_data )
			hitEnt = tr_out.Entity
			canAtk = self:CanAttack( hitEnt )
		end

		local hitDistSqr = tr_out.StartPos:DistToSqr( tr_out.HitPos )
		if validEne and hitEnt == ene and hitDistSqr <= DIST_SQR_32 then
			self.NextStand = ct + 0.5
		end

		if canDoMelee and canAtk and hitDistSqr <= DIST_SQR_64 then
			didMeleeAttack = true
			self:RemoveGesture( ACT_GESTURE_MELEE_ATTACK1 )
			self:RemoveGesture( ACT_GESTURE_MELEE_ATTACK2 )
			self:RestartGesture( isMoving and ACT_GESTURE_MELEE_ATTACK2 or ACT_GESTURE_MELEE_ATTACK1 )
			self:EmitSound( self.SoundAttack )
			self.NextVoice = ct + math_Rand( 1.5, 4.5 )
			self:SetPlaybackRate( 1 )
			self:SetMeleeFinish( ct + 1.5 )
			self:SetRangeFinish( 0 )
			self:NextThink( ct )
			self.AimTarget = tr_out.HitPos
			self.AimStop = ct + 0.2

			timer_Create( "[" .. self:EntIndex() .. "]xdetk_attack", 0.3, 1, function()
				if !IsValid( self ) or self.IsKilled then return end
				local sp = self:WorldSpaceCenter()
				local tow = self.AimTarget != nil and ( self.AimTarget - sp ):Angle() or self:GetAngles()
				local tr = util_TraceHull( {
					start = sp,
					endpos = sp + tow:Forward() * 128,
					filter = { self, Entity( 0 ) },
					mins = VEC_HIT_MIN,
					maxs = VEC_HIT_MAX,
					mask = MASK_SHOT_HULL
				} )
				local hit = false
				if tr.Hit then
					local tent = tr.Entity
					if !tent:IsWorld() then
						sound_Play( self.SoundHitW, tr.HitPos )
						hit = true
					end
					if IsValid( tent ) then
						if ( tent:IsPlayer() or tent:IsNPC() or tent:IsNextBot() ) and tent:Health() > 0 then
							tent:EmitSound( self.SoundHitB )
						end
						util_ScreenShake( tr.HitPos, 16, 16, 0.5, 256 )
						local eye = self:GetForward()
						local dmg = DamageInfo()
						dmg:SetDamageType( bit_bor( DMG_AIRBOAT, DMG_CRUSH ) )
						dmg:SetDamage( math_random( 25, 50 ) * self.Damage )
						dmg:SetAttacker( self )
						dmg:SetInflictor( self )
						dmg:SetDamagePosition( tr.HitPos )
						dmg:SetDamageForce( eye * 16384 )
						tent:DispatchTraceAttack( dmg, tr )

						local isPly = tent:IsPlayer()
						if !isPly then
							local phys = tent:GetPhysicsObject()
							if IsValid( phys ) then
								phys:AddVelocity( eye * 1024 )
							end
						end
						local punt = isPly and Vector( eye.x * 512, eye.y * 512, math_random( 300, 400 ) ) or Vector( eye.x * 1024, eye.y * 1024, math_random( 128, 256 ) )
						tent:SetVelocity( punt )
					end
				end
				if !hit then
					self:EmitSound( self.SoundMiss )
				end
			end )
		end
	end

	if !didMeleeAttack and !self.OnFloat then
		if self.NextStand > 0 then self.NextStand = 0 end
		local sp = self:WorldSpaceCenter()
		local ep = validEne and ene:BodyTarget( sp ) or ( sp + selfFwd * 64 )

		tr_data.start = sp
		tr_data.endpos = ep
		tr_data.filter = self
		tr_data.mask = MASK_NPCSOLID_BRUSHONLY
		tr_data.mins = VEC_RANGE_MIN
		tr_data.maxs = VEC_RANGE_MAX
		util_TraceHull( tr_data )

		if !tr_out.Hit then
			self.AimTarget = tr_out.HitPos
			self.AimStop = ct + 0.2

			-- Второй дальнобойный TraceHull выполняется ТОЛЬКО когда все быстрые условия для броска камня уже совпали
			if validEne and canDoMelee and ene:WaterLevel() <= 2 and self:HasEnemyMemory() then
				local distSqr = sp:DistToSqr( ep )
				if distSqr > DIST_SQR_512 and distSqr <= DIST_SQR_2048 then
					if math_random( 1, self:IsUnreachable( ene ) and 20 or 40 ) == 1 and self:Visible( ene ) then
						tr_data.mask = MASK_SHOT_HULL
						util_TraceHull( tr_data )

						local hitEnt = tr_out.Entity
						if !tr_out.Hit or hitEnt == ene or ( IsValid( hitEnt ) and hitEnt:Health() > 0 and self:Disposition( hitEnt ) != D_LI and self:Disposition( hitEnt ) != D_NU ) then
							local disSqr = tr_out.StartPos:DistToSqr( tr_out.HitPos )
							if disSqr > DIST_SQR_512 and disSqr <= DIST_SQR_2048 then
								self:SetSchedule( math_random( 1, 2 ) == 1 and SCHED_RANGE_ATTACK1 or SCHED_RANGE_ATTACK2 )
								self:SetRangeFinish( ct + 3 )
								self:SetMeleeFinish( 0 )
							end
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

-- =========================================================================
-- АБСОЛЮТНЫЙ ИММУНИТЕТ: ГЛОБАЛЬНЫЙ БЛОКИРАТОР УРОНА ДЛЯ ТАНКА
-- Срабатывает до того, как движок попытается растворить или убить энтити
-- =========================================================================
if SERVER then
	hook.Add( "EntityTakeDamage", "XDETK_AbsoluteImmunity", function( tar, dmg )
		-- Мгновенная проверка по полю таблицы tar.XDETK без вызова C++ GetClass() на каждый урон на сервере
		if !IsValid( tar ) or !tar.XDETK or tar:GetClass() != "npc_xdetk" then return end

		local atk = dmg:GetAttacker()
		local inf = dmg:GetInflictor()

		-- 1. Полный запрет на растворение от шаров AR2 (импульсной винтовки)
		if dmg:IsDamageType( DMG_DISSOLVE ) or ( IsValid( inf ) and inf:GetClass() == "prop_combine_ball" ) then
			return true
		end

		-- 2. Полный запрет на урон от любых турелей (ванильных, из VR-мода и т.д.)
		if IsValid( atk ) and string_find( string_lower( atk:GetClass() ), "turret", 1, true ) then
			return true
		end
		if IsValid( inf ) and string_find( string_lower( inf:GetClass() ), "turret", 1, true ) then
			return true
		end

		-- 3. Жёсткое правило: урон может наносить ТОЛЬКО живой игрок или сам мир (падение)
		if IsValid( atk ) and atk != tar and !atk:IsPlayer() and atk:EntIndex() != 0 then
			return true
		end
	end )
end
