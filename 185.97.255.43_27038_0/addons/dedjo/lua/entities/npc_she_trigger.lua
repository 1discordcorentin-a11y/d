-- oink.industries
-- lua source: addons/dedjo/lua/entities/npc_she_trigger.lua
sound.Add( { name = "xdeshe.TriggerGrowl", channel = CHAN_VOICE, volume = 0.75, level = 80, pitch = { 95, 105 }, sound = { "player/dinosaurs/trigger/growl1.wav", "player/dinosaurs/trigger/growl2.wav" } } )
sound.Add( { name = "xdeshe.TriggerPain", channel = CHAN_VOICE, volume = 0.75, level = 80, pitch = { 95, 105 }, sound = { "player/dinosaurs/trigger/pain1.wav", "player/dinosaurs/trigger/pain2.wav" } } )
sound.Add( { name = "xdeshe.TriggerDeath", channel = CHAN_VOICE, volume = 0.75, level = 80, pitch = { 95, 105 }, sound = { "player/dinosaurs/trigger/death1.wav", "player/dinosaurs/trigger/death2.wav" } } )
sound.Add( { name = "xdeshe.TriggerSpawnNpc", channel = CHAN_VOICE, volume = 1, level = 80, pitch = 100, sound = ")ui/special/special_trigger_spawn.wav" } )
sound.Add( { name = "xdeshe.TriggerSpawnPly", channel = CHAN_VOICE, volume = 0.25, level = 80, pitch = 100, sound = ")ui/special/special_trigger_whistle.wav" } )
sound.Add( { name = "xdeshe.TriggerFire", channel = CHAN_WEAPON, volume = 0.7, level = 140, pitch = { 95, 105 }, sound = "^weapons/30cal_shoot.wav" } )

if CLIENT then
	xdeshe_ddcmat 		= {
		xdeshe_OnceMat( "xdeedited/enemy_target" ),
		xdeshe_OnceMat( "vgui/hud/rechargedisk_companion_off" ),
		xdeshe_OnceMat( "vgui/hud/rechargedisk_companion_on" ),
		xdeshe_OnceMat( "vgui/hud/rechargedisk_goat_off" ),
		xdeshe_OnceMat( "vgui/hud/rechargedisk_goat_on" ),
	}
	xdeshe_ddcle 		= 0
	xdeshe_ddcav		= false
	xdeshe_ddccl 		= ""
end

AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.npc_trigger"
ENT.Base 			= "base_ai"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.AdminOnly 		= true
ENT.AutomaticFrameAdvance = true
ENT.XDE_Killed 		= false
ENT.XDE_NextFind 	= 0
ENT.XDE_NextUse 	= 0
ENT.XDE_NextHeal 	= 0
ENT.XDE_NextFire 	= 0
ENT.XDE_Lerp 		= 0
ENT.XDE_Away 		= 0
ENT.XDE_Grenade 	= 0
ENT.XDE_NextTarget 	= nil

function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos +tr.HitNormal*8 )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw +180, 0 ) )
	ent:Spawn()
	ent:Activate()
	ent:SetVelocity( Vector( 0, 0, 128 ) )
	ply:EmitSound( "xdeshe.TriggerSpawnPly" )
	ent:EmitSound( "xdeshe.TriggerSpawnNpc" )
	xdeshe_BroadEffect( "xdeshe_companion", { Origin = ent:GetPos() } )
	return ent
end
function ENT:SetupDataTables()
	self:NetworkVar( "Entity", 0, "XDE_OW" )
	self:NetworkVar( "Entity", 1, "XDE_MK" )
	self:NetworkVar( "Float", 0, "XDE_HP" )
	self:NetworkVar( "Float", 1, "XDE_Pit" )
	self:NetworkVar( "Float", 2, "XDE_Yaw" )
	self:NetworkVar( "Float", 3, "XDE_MKP" )
	self:NetworkVar( "Float", 4, "XDE_MKH" )
	if !SERVER then return end
	self:NetworkVarNotify( "XDE_Yaw", function( self, name, old, new )
		if old == new then return end
		self:SetPoseParameter( "aim_yaw", new )
	end )
	self:NetworkVarNotify( "XDE_Pit", function( self, name, old, new )
		if old == new then return end
		self:SetPoseParameter( "aim_pitch", new )
	end )
	self:NetworkVarNotify( "XDE_OW", function( self, name, old, new )
		if old == new then return end
		if IsValid( old ) and old:GetNWEntity( "XDEDDC" ) and old:GetNWEntity( "XDEDDC" ) == self then
			old:SetNWEntity( "XDEDDC", nil )
		end
	end )
end
function ENT:Initialize()
	self:AddFlags( bit.bor( FL_NPC, FL_OBJECT ) )
	if CLIENT then return end
	self:DrawShadow( true )
	self:SetRenderMode( RENDERMODE_TRANSCOLOR )
	self:SetModel( "models/xdeedited/trigger.mdl" )
	self:SetSolid( SOLID_BBOX )
	self:SetHullType( HULL_MEDIUM )
	self:SetHullSizeNormal()
	self:SetNPCState( NPC_STATE_IDLE )
	self:SetUseType( SIMPLE_USE )
	self:SetCollisionGroup( COLLISION_GROUP_DEBRIS_TRIGGER )
	self:SetMoveType( MOVETYPE_STEP )
	self:SetBloodColor( BLOOD_COLOR_RED )
	self:SetTrigger( true )
	self:SetMaxHealth( 200 )
	self:SetHealth( self:GetMaxHealth() )
	self:SetNPCClass( CLASS_PLAYER_ALLY )
	self:SetMaxYawSpeed( 32 )
	self:SetBodygroup( 1, 1 )
	self:CapabilitiesAdd( CAP_MOVE_GROUND ) self:CapabilitiesAdd( CAP_MOVE_JUMP ) self:CapabilitiesAdd( CAP_TURN_HEAD )
	self:CapabilitiesAdd( CAP_USE ) self:CapabilitiesAdd( CAP_AUTO_DOORS ) self:CapabilitiesAdd( CAP_OPEN_DOORS )
	self:SetXDE_OW( nil ) self:SetXDE_MK( nil ) self:SetXDE_HP( self:Health() )
	self:SetXDE_Pit( 0 ) self:SetXDE_Yaw( 0 ) self:SetXDE_MKP( 0 ) self:SetXDE_MKH( 0 )
end
function ENT:RefreshData()
	if self.XDE_Killed then self:Remove() return end
	self.XDE_NextFind = 0
	self.XDE_NextUse = 0
	self.XDE_NextHeal = 0
	self.XDE_NextFire = 0
	self.XDE_Lerp = 0
	self.XDE_Away = 0
	self.XDE_Grenade = 0
	self.XDE_NextTarget = nil
	self:SetXDE_Pit( 0 ) self:SetXDE_Yaw( 0 ) self:SetXDE_OW( nil ) self:SetXDE_HP( self:Health() )
	self:SetXDE_MK( nil ) self:SetXDE_MKP( 0 ) self:SetXDE_MKH( 0 )
end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
if CLIENT then local nam = "xdeshe_companion"
	local EFFECT = {}
	function EFFECT:Init( data )
        local pos = data:GetOrigin()
		self.Emitter = ParticleEmitter( pos )
		self:SetRenderBounds( -Vector( 64, 64, 64 ), Vector( 64, 64, 64 ) )
		for i=1, math.random( 28, 32 ) do
			local particle = self.Emitter:Add( "particle/particle_smokegrenade1", pos +VectorRand():GetNormalized()*math.Rand( 0, 32 ) )
			if particle then
				particle:SetVelocity( VectorRand():GetNormalized()*math.random( 16, 64 ) )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 1, 2 ) )
				particle:SetStartAlpha( 255 )
				particle:SetEndAlpha( 0 )
                local Siz = math.Rand( 32, 48 )
				particle:SetStartSize( Siz/2 )
				particle:SetEndSize( Siz )
				particle:SetRoll( math.random( 0, 360 ) )
				particle:SetColor( 128, 128, 128 )
				particle:SetAirResistance( 32 )
				particle:SetGravity( Vector( 0, 0, 16 ) )
				particle:SetCollide( true )
				particle:SetBounce( math.Rand( 0.5, 1 ) )
			end
		end
		for i=1, 1 do
			local particle = self.Emitter:Add( "particle/warp5_warp", pos )
			if particle then
				particle:SetLifeTime( 0 )
				particle:SetDieTime( 0.5 )
				particle:SetStartAlpha( 255 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( 0 )
				particle:SetEndSize( 128 )
				particle:SetRoll( math.random( 0, 360 ) )
				particle:SetColor( 255, 255, 255 )
			end
		end
		local dlight = DynamicLight( 0 )
		if dlight then
			dlight.pos = pos
			dlight.r = 255
			dlight.g = 255
			dlight.b = 255
			dlight.brightness = 1
			dlight.decay = 1000
			dlight.size = 256
			dlight.dietime = CurTime() +1
		end
	end
	function EFFECT:Think() return false end
	function EFFECT:Render() end
	effects.Register( EFFECT, nam )
end
if CLIENT then
	function ENT:Draw()
		self:DrawModel()
		if EyePos():DistToSqr( self:GetPos() ) <= 256^2 and !LocalPlayer():ShouldDrawLocalPlayer() then
			local alp = math.Clamp( 1 -( EyePos():DistToSqr( self:GetPos() ) )/( 256^2 ), 0, 1 )*255
			local p1, a1 = ( self:GetPos() ), self:GetAngles()
			local yy = ( ( self:GetPos() ) -EyePos() ):Angle().yaw
			local p2, a2 = LocalToWorld( Vector( 0, 0, 48 ), Angle( 0, yy -90, 90 ), p1, Angle( 0, 0, 0 ) )
			local co2 = Color( 255, 255, 255 )
			if IsValid( self:GetXDE_OW() ) and self:GetXDE_OW() == LocalPlayer() then
			co2 = Color( 0, 255, 0 ) elseif IsValid( self:GetXDE_OW() ) then co2 = Color( 255, 0, 0 ) end
			cam.Start3D2D( p2, a2, 0.1 )
				draw.SimpleTextOutlined( language.GetPhrase( self.PrintName ), "xdeshe_Font10", 0, -48,
				Color( co2.r, co2.g, co2.b, alp ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, alp ) )
				local col, per = Color( 0, 128, 0, alp ), math.Clamp( self:GetXDE_HP()/self:GetMaxHealth(), 0, 1 )
				self.XDE_Lerp = Lerp( 0.05, self.XDE_Lerp, per*100 )
				draw.RoundedBox( 0, -150, -20, 300, 30, Color( 0, 0, 0, alp ) )
				draw.RoundedBox( 0, -147, -17, 295*self.XDE_Lerp/100, 24, col )
				surface.SetDrawColor( 255, 255, 255, alp/2 )
				surface.DrawOutlinedRect( -150, -20, 300, 30, 2 )
				surface.SetDrawColor( 0, 0, 0, alp )
				surface.DrawOutlinedRect( -150, -20, 300, 30, 1 )
				draw.SimpleTextOutlined( self:GetXDE_HP(), "xdeshe_Font2", 0, -4,
				Color( 255, 255, 255, alp ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, alp ) )
			cam.End3D2D()
		end
	end
	return
end
function ENT:AttackTrace( dist, size )
	if !SERVER or !IsValid( self ) or self:GetNPCState() == NPC_STATE_DEAD or !IsValid( self:GetEnemy() ) then return nil end
	if !self:GetEnemy():IsNPC() and !self:GetEnemy():IsPlayer() then return nil end
	if ( self:GetEnemy():IsNPC() and self:GetEnemy():GetNPCState() == NPC_STATE_DEAD ) or ( self:GetEnemy():IsPlayer() and !self:GetEnemy():Alive() ) then return nil end
	local sp = ( self:GetPos() +self:OBBCenter() )
	local fixAng = ( self:GetEnemy():HeadTarget( sp ) +self:GetEnemy():GetVelocity()*0.1 -sp ):Angle()
	local tr = util.TraceHull( {
		start = sp,
		endpos = sp +fixAng:Forward()*dist,
		filter = self,
		mask = MASK_SHOT,
		mins = Vector( -size, -size, -size ),
		maxs = Vector( size, size, size )
	} )
	if tr.Entity == self:GetEnemy() then return tr end
	if !IsValid( tr.Entity ) or tr.Entity:Health() <= 0 then return nil end
	if ( tr.Entity:IsPlayer() or tr.Entity:IsNPC() ) and self:Disposition( tr.Entity ) != D_HT then return nil end
	local t2 = util.TraceHull( {
		start = sp,
		endpos = sp +fixAng:Forward()*dist,
		filter = self,
		mask = MASK_SOLID_BRUSHONLY,
		mins = Vector( -size, -size, -size ),
		maxs = Vector( size, size, size )
	} )
	if !t2.Hit then return tr end
end
function ENT:Think()
	if self.XDE_Killed then return end
	if self.XDE_NextHeal <= CurTime() and self:Health() < self:GetMaxHealth() then
		self:SetHealth( math.min( self:GetMaxHealth(), self:Health() +1 ) )
		self.XDE_NextHeal = CurTime() +1
	end
	if self:Health() != self:GetXDE_HP() then
		self:SetXDE_HP( self:Health() )
	end
	if IsValid( self:GetXDE_MK() ) and self:GetXDE_MK():Health() <= 0 then
		self:SetXDE_MK( nil ) self:SetXDE_MKP( 0 ) self:SetXDE_MKH( 0 )
	end
	if self:GetNPCState() == NPC_STATE_SCRIPT or !self:IsOnGround() then return end
	if self.XDE_Grenade < CurTime() and !self:IsCurrentSchedule( SCHED_CHASE_ENEMY ) then
		self.XDE_Grenade = CurTime() +0.25
		for _, ent in pairs( ents.FindInSphere( self:GetPos(), 300 ) ) do
			if ent:GetClass() == "npc_grenade_frag" and #ent:GetChildren() >= 2 and self:Disposition( ent ) != D_HT then
				self:AddEntityRelationship( ent, D_HT, 1 )  self:UpdateEnemyMemory( ent, ent:GetPos() )
			end
		end
	end
	local snd = sound.GetLoudestSoundHint( SOUND_BULLET_IMPACT, self:GetPos() )
	if !IsValid( self:GetEnemy() ) and istable( snd ) then local tar = snd.owner
		if IsValid( tar ) and ( tar:IsPlayer() or tar:IsNPC() ) and !self:IsUnreachable( tar ) and tar != self then
			local dis = self:Disposition( tar )
			if dis == D_HT or self:Disposition( tar ) == D_FR then
				self:UpdateEnemyMemory( tar, tar:GetPos() )
			end
		end
	end
	local own, ene = self:GetXDE_OW(), self:GetEnemy()
	if IsValid( own ) and !own:Alive() then self:SetXDE_OW( nil ) return end
	if IsValid( own ) and self.XDE_NextFind <= CurTime() then
		self.XDE_NextFind = CurTime() +0.5
		for k, v in pairs( ents.FindByClass( "npc_*" ) ) do
			if IsValid( v ) and v:IsNPC() and v:GetNPCState() != NPC_STATE_DEAD then
				local dis = v:Disposition( own )  if dis == D_FR then dis = D_HT end
				if dis != self:Disposition( v ) then
					self:AddEntityRelationship( v, dis, 1 )
					v:AddEntityRelationship( self, dis, 1 )
				elseif dis == D_HT and v:GetPos():Distance( self:GetPos() ) <= 4096 then
					self:UpdateEnemyMemory( v, v:GetPos() )
				end
			end
		end
		if self:IsCurrentSchedule( SCHED_RUN_RANDOM ) and !self:IsCurrentSchedule( SCHED_TARGET_CHASE ) and self:GetPos():Distance( own:GetPos() ) > 256 and !self:IsUnreachable( own ) then
			self:SetTarget( own )
			self:SetSchedule( SCHED_TARGET_CHASE )
		end
	end
	if IsValid( ene ) then
		local tr = self:AttackTrace( 2048, 1 )
		if ene:IsPlayer() and !ene:Alive() then
			self:AddEntityRelationship( ene, D_LI, 1 )
			self:SetEnemy( nil )
		end
		if tr and self:IsUnreachable( ene ) then
			if !self:IsCurrentSchedule( SCHED_COMBAT_FACE ) then
				self:SetSchedule( SCHED_COMBAT_FACE )
				self:SetEnemy( nil )
			end
			self:SetAngles( Angle( self:GetAngles().Pitch, self:GetXDE_Yaw(), 0 ) )
			return
		end
		if tr and self:GetEnemy():GetClass() != "npc_grenade_frag" then
			local src = ( self:GetPos() +self:OBBCenter() )
			local ang = ( ene:HeadTarget( src ) +ene:GetVelocity()*0.1 -src ):Angle()
			self:SetAngles( Angle( self:GetAngles().Pitch, ang.yaw, self:GetAngles().Roll ) )
			local _, an2 = WorldToLocal( Vector( 0, 0, 0 ), ang, Vector( 0, 0, 0 ), Angle( 0, self:GetXDE_Yaw() +self:GetAngles().Yaw, 0 ) )
			self:SetXDE_Yaw( self:GetXDE_Yaw() +math.Clamp( an2.yaw, -30, 30 ) )
			local _, an3 = WorldToLocal( Vector( 0, 0, 0 ), ang, Vector( 0, 0, 0 ), self:GetAngles() )
			self:SetXDE_Pit( an3.Pitch )
			if self.XDE_NextFire <= 0 then self.XDE_NextFire = CurTime() +math.Rand( 0.1, 0.3 )
			elseif self.XDE_NextFire <= CurTime() then self.XDE_NextFire = CurTime() +0.1
				local dir = ( self:GetAngles() +Angle( self:GetXDE_Pit(), self:GetXDE_Yaw(), 0 ) ):Forward()
				local bullet = {}
				bullet.Num		= 1
				bullet.Src		= src
				bullet.Dir		= dir
				bullet.Spread	= Vector( 0.03, 0.03, 0 )
				bullet.Tracer	= 1
				bullet.Force	= 6
				bullet.Damage = ( self.XDE_ShopPet and XDE_GetPetCfg ) and math.Clamp( tonumber( XDE_GetPetCfg( "pet_dmg_player", 2 ) ) or 2, 1, 100 ) or 6
				bullet.TracerName 	= "Ar2Tracer"
				bullet.AmmoType = "Ar2"
				bullet.HullSize = 1
				bullet.Attacker = IsValid( own ) and own or self
				self:FireBullets( bullet )
				self:EmitSound( "xdeshe.TriggerFire" )
				timer.Simple( 0, function()
					if !IsValid( self ) then return end
					local ef = EffectData()
					ef:SetOrigin( src )
					ef:SetNormal( dir )
					ef:SetFlags( 2 )
					ef:SetAttachment( 1 )
					ef:SetScale( 1 )
					ef:SetMagnitude( 1 )
					ef:SetRadius( 1 )
					ef:SetEntity( self )
					util.Effect( "MuzzleFlash", ef )
				end )
			end
		end
	else
		if self:GetXDE_Pit() != 0 then self:SetXDE_Pit( 0 ) end
		if self:GetXDE_Yaw() != 0 then self:SetXDE_Yaw( 0 ) end
		if self.XDE_NextFire > 0 then self.XDE_NextFire = 0 end
	end
	self:NextThink( CurTime() +0.1 )
	return true
end
function ENT:StartTouch( ent )
	if self.XDE_Killed or self:GetNPCState() == NPC_STATE_SCRIPT or self.XDE_Away > 0 then return end
	if self:OnCondition( 67 ) or GetConVar( "ai_disabled" ):GetBool() or self:IsMoving() then return end
	if ent == self:GetXDE_OW() and !self:IsCurrentSchedule( SCHED_MOVE_AWAY ) and self:Disposition( ent ) == D_LI then
		self:SetTarget( ent )
		self:SetLastPosition( self:GetPos() )
		self:SetSchedule( SCHED_MOVE_AWAY )
		self.XDE_Away = CurTime() +0.5
	end
end
function ENT:Use( act )
	if self.XDE_ShopPet then return end
	if !IsValid( act ) or !act:IsPlayer() or self.XDE_Killed or self.XDE_NextUse > CurTime() then return end
	if self:Disposition( act ) == D_HT then xdeshe_ChatMessage( act, "#xdeshe.Pet_Dislike", "weapons/ar2/ar2_empty.wav" ) return end
	local ddc = act:GetNWEntity( "XDEDDC" )  self.XDE_NextUse = CurTime() +0.5
	if IsValid( ddc ) then
		if ddc == self then
			xdeshe_ChatMessage( act, "#xdeshe.Pet_NotFollow", "ui/hint.wav" )
			self:SetXDE_OW( nil )
			act:SetNWEntity( "XDEDDC", nil )
			self:EmitSound( "xdeshe.TriggerGrowl" )
			self:SetTarget( act )
			self:SetSchedule( SCHED_TARGET_FACE )
		else
			xdeshe_ChatMessage( act, "#xdeshe.Pet_OnlyOne", "weapons/ar2/ar2_empty.wav" )
		end
	else
		local own = self:GetXDE_OW()
		if IsValid( own ) then
			xdeshe_ChatMessage( act, "#xdeshe.Pet_Owned", "weapons/ar2/ar2_empty.wav" )
		else
			xdeshe_ChatMessage( act, "#xdeshe.Pet_Follow", "ui/hint.wav" )
			self:EmitSound( "xdeshe.TriggerGrowl" )
			self:SetXDE_OW( act )
			act:SetNWEntity( "XDEDDC", self )
			self:SetTarget( act )
			self:SetSchedule( SCHED_TARGET_FACE )
		end
	end
end
function ENT:OnTakeDamage( dmg )
	if dmg:GetDamage() < 1 then return true end local atk, inf = dmg:GetAttacker(), dmg:GetInflictor()
	if IsValid( atk ) and ( atk:IsNPC() and atk:Disposition( self ) == D_LI ) or atk == self:GetXDE_OW() then
		dmg:ScaleDamage( 0 ) return true
	end
	if IsValid( atk ) and ( atk:IsPlayer() or atk:IsNPC() ) and self:Disposition( atk ) != D_HT then
		self:AddEntityRelationship( atk, D_HT, 1 )
		if !IsValid( self:GetEnemy() ) then self:SetEnemy( atk ) self:UpdateEnemyMemory( atk, atk:GetPos() ) end
	end
	if ( atk:IsNPC() or atk:IsPlayer() ) and self:Disposition( atk ) == D_HT then self:UpdateEnemyMemory( atk, atk:GetPos() ) end
	self:StopSound( "xdeshe.TriggerPain" ) self:StopSound( "xdeshe.TriggerGrowl" )
	dmg:SetDamage( math.min( self:GetMaxHealth()/2, dmg:GetDamage() ) )
	self.XDE_NextHeal = CurTime() +1
	self:SetHealth( math.max( 0, self:Health() -dmg:GetDamage() ) )
	self:SetXDE_HP( self:Health() )
	if self:Health() <= 0 then
		if !self.XDE_Killed then
			self.XDE_Killed = true
			if IsValid( self:GetXDE_OW() ) and self:GetXDE_OW():GetNWEntity( "XDEDDC" ) == self then
				xdeshe_ChatMessage( self:GetXDE_OW(), "#xdeshe.Pet_Dead", "weapons/ar2/ar2_empty.wav" )
			end
			hook.Run( "OnNPCKilled", self, dmg:GetAttacker(), dmg:GetInflictor() )
			local rag = xdeshe_BecomeRagdoll( self )
			rag:GetPhysicsObject():AddVelocity( dmg:GetDamageForce()/10 )
			rag:EmitSound( "xdeshe.TriggerDeath" )
			if self:GetShouldServerRagdoll() then
				undo.ReplaceEntity( self, rag )
				cleanup.ReplaceEntity( self, rag )
			else
				timer.Simple( 5, function()
					if IsValid( rag ) then rag:Fire( "FadeAndRemove" ) end
				end )
			end
		end
	else
		self:EmitSound( "xdeshe.TriggerPain" )
		sound.EmitHint( SOUND_COMBAT, self:GetPos(), 512, 1, self )
	end
end
function ENT:SelectSchedule()
	local own, ene = self:GetXDE_OW(), self:GetEnemy()
	if IsValid( own ) and own:GetPos():Distance( self:GetPos() ) > 128 then
		if own:IsOnGround() and own:GetPos():Distance( self:GetPos() ) > 1024 then
			local tr = util.TraceHull( {
				start = own:GetPos(),
				endpos = own:GetPos(),
				filter = own,
				mins = self:OBBMins(),
				maxs = self:OBBMaxs(),
				mask = MASK_NPCSOLID
			} )
			if !tr.Hit then
				sound.Play( "xdeshe.Teleport", own:GetPos() )
				xdeshe_BroadEffect( "xdeshe_companion", { Origin = own:GetPos() } )
				self:SetPos( own:GetPos() )
			end
		end
		self:SetTarget( own )
		self:SetSchedule( SCHED_TARGET_CHASE )
	elseif !self:IsCurrentSchedule( SCHED_TARGET_CHASE ) or !self:IsUnreachable( own ) then
		if IsValid( ene ) and self:GetPos():Distance( ene:GetPos() ) <= 2048 then self:SetSchedule( SCHED_RUN_RANDOM )
		elseif !IsValid( own ) and !IsValid( ene ) then self:SetSchedule( math.random( 1, 2 ) == 1 and SCHED_IDLE_STAND or SCHED_RUN_RANDOM ) end
	end
	if !self:IsMoving() and self.XDE_Away > 0 and self.XDE_Away <= CurTime()
	and !self:IsCurrentSchedule( SCHED_TAKE_COVER_FROM_ORIGIN ) and !self:IsCurrentSchedule( SCHED_MOVE_AWAY ) then
		self:SetTarget( Entity( 0 ) )  self.XDE_Away = 0
		if !IsValid( self:GetEnemy() ) then self:SetSchedule( SCHED_TARGET_FACE ) end
	end
	if IsValid( ene ) then
		if self:GetEnemy():GetClass() == "npc_grenade_frag" then
			if self:GetPos():Distance( ene:GetPos() ) > 400 then
				self:AddEntityRelationship( ene, D_LI, 99 )  self:SetEnemy( nil )
			elseif !self:IsCurrentSchedule( SCHED_RUN_FROM_ENEMY_FALLBACK ) then
				self:SetSchedule( SCHED_RUN_FROM_ENEMY_FALLBACK )
			end
			return
		end
	end
	if !self:IsCurrentSchedule( SCHED_IDLE_STAND ) and !self:IsCurrentSchedule( SCHED_TARGET_FACE ) then
		self:SetPoseParameter( "move_x", 1 )
		self:SetMovementActivity( ACT_WALK )
	end
end
