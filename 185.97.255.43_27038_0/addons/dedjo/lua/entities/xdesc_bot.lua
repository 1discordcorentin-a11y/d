-- oink.industries
-- lua source: addons/dedjo/lua/entities/xdesc_bot.lua
AddCSLuaFile()
ENT.PrintName 	= "#xdeshe.xdesc_bot"
ENT.Category 	= "#xdeshe.Category"
ENT.Author 		= "LemonCola3424"
ENT.Base 		= "base_nextbot"
ENT.Spawnable 	= true
ENT.AdminOnly 	= true
ENT.RenderGroup = RENDERGROUP_BOTH

ENT.CanCrouch	= false
ENT.CanRun  	= false
ENT.CanJump 	= false
ENT.CanUpdate 	= false

ENT.NextHold 	= 0
ENT.NextFind 	= 0
ENT.NextPath 	= 0
ENT.NextFire 	= 0
ENT.NextThrow 	= 0
ENT.NextCheck 	= 0
ENT.BurstNum 	= 0
ENT.NextBurst 	= 0
ENT.NextJump 	= 0
ENT.NextDoor 	= 0
ENT.DelayTK 	= 0
ENT.Wait 		= 0
ENT.Ducking 	= 0
ENT.StuckBD 	= 0

ENT.Enemy 		= nil
ENT.Goal 		= nil
ENT.Follower 	= nil
ENT.Weapon 		= nil
ENT.WeaponCls 	= nil
ENT.WeaponDat 	= nil
ENT.Throw 		= nil
ENT.ThrowCls 	= nil
ENT.ThrowNum 	= 0
ENT.AttackPos 	= nil
ENT.Spawned 	= false

ENT.NBType 		= "!V"
ENT.Vox 		= nil
ENT.VoxNext 	= 0

function ENT:SetupDataTables()
	self:NetworkVar( "String", 0, "HoldType" )
	self:NetworkVar( "String", 1, "Nick" )
	self:NetworkVar( "Bool", 0, "Wander" )
	self:NetworkVar( "Int", 0, "Behave" )
	self:NetworkVar( "Int", 1, "Type" )
	self:NetworkVar( "Int", 2, "Clip" )
	self:NetworkVar( "Int", 3, "Diffi" )
	self:NetworkVar( "Int", 4, "AI" )
	self:NetworkVar( "Float", 0, "Speed" )
	self:NetworkVar( "Float", 1, "Health2" )
	self:NetworkVar( "Vector", 0, "PlayerColor" )
	if SERVER then
		self:NetworkVarNotify( "Behave", function( ent, nam, old, new )
			if old == new then return end
			self.CanUpdate = true
			if new != 3 and self.CanCrouch then
				self:SetBehave( 3 )
				return
			end
			local spd = math.min( 2, self:GetSpeed() or 1 )
			self.loco:SetAcceleration( 1000 )
			self.loco:SetDeceleration( 1000 )
			if new == 1 then
				self.loco:SetDesiredSpeed( 0 )
			elseif new == 2 then
				self.loco:SetDesiredSpeed( 190*spd )
			elseif new == 3 then
				self.loco:SetDesiredSpeed( 90*spd )
			elseif new == 4 then
				self.loco:SetDesiredSpeed( 390*spd )
			end
		end )
	end
end
function ENT:Initialize()
	self:AddFlags( FL_OBJECT +FL_NPC )
	if SERVER then
		self:SetCollisionGroup( COLLISION_GROUP_WORLD )
        self:PhysicsInitShadow()
		self:SetUseType( SIMPLE_USE )
		self:SetBloodColor( BLOOD_COLOR_RED )
		self:SetTrigger( true )
		self:DrawShadow( true )
		self:SetRenderMode( RENDERMODE_NORMAL )
		self:SetLagCompensated( true )
		self:SetMaxHealth( 100 )
		self:SetHealth( self:GetMaxHealth() )
		self.Follower = Path( "Follow" )
		self.Follower:SetMinLookAheadDistance( 256 )
		self.Follower:SetGoalTolerance( 0 )
		self.loco:SetStepHeight( 24 )
		self.loco:SetJumpHeight( 64 )
		self.loco:SetDeathDropHeight( 8192 )
		self.loco:SetGravity( 600 )
		self.loco:SetAcceleration( 1000 )
		self.loco:SetDeceleration( 1000 )
		self:SetHoldType( "normal" ) self:GiveWeapon( "!V" ) self:SetBehave( 1 )
		self:SetAI( 1 ) self:SetSpeed( 1 ) self:SetHealth2( self:Health() )
		self:SetWander( false )
	else self:SetIK( true ) end
end

if CLIENT then return end

function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local area = navmesh.GetNearestNavArea( tr.HitPos )
	if !IsValid( area ) then
		xdeshe_HintMessage( ply, "#xdeshe.NoNav", 1, "resource/warning.wav" ) return
	end
	local ent = xdesc.UnitSpawn( "random", tr.HitPos, false, 2, 4, 0 )
	ent:SetPlayerColor( Vector( math.Rand( 0, 1 ), math.Rand( 0, 1 ), math.Rand( 0, 1 ) ) )
	for k, v in RandomPairs( xdesc.vxs ) do if v == "Player" then continue end
		ent.Vox = k  ent.VoxNext = 0 break
	end
	return ent
end
function ENT:OnDuplicated() SafeRemoveEntity( self ) end
function ENT:OnRestore() SafeRemoveEntity( self ) end
function ENT:BodyUpdate() self:BodyMoveXY() self:FrameAdvance() end

function ENT:GiveWeapon( new )
	if self.WeaponCls == new then return end
	if new == "_" and !table.IsEmpty( xdesc.wps ) then
		for k, v in RandomPairs( xdesc.wps ) do
			new = k
			break
		end
	end
	if new == "!V" or self:Health() <= 0 then
		if IsValid( self.Weapon ) then self.Weapon:Remove() end
		self:SetHoldType( "normal" )
		self.WeaponDat = nil
		self.WeaponCls = new
	elseif istable( xdesc.wps[ new ] ) then
		if IsValid( self.Weapon ) then self.Weapon:Remove() end
		local tab = xdesc.wps[ new ]
		local str = tab.Model
		if str == "!V" or !string.StartWith( str, "models/" ) or !string.EndsWith( str, ".mdl" ) then
			str = "models/weapons/c_arms.mdl"
		end
		local wep = ents.Create( "base_anim" )
		wep:SetOwner( self )
		wep:SetModel( str )
		wep:SetPos( self:GetPos() )
		wep:SetParent( self )
		wep:Spawn()
		wep:Activate()
		wep:AddEffects( EF_BONEMERGE )
		self:DeleteOnRemove( wep )
		self:SetHoldType( tab.HoldType )
		self:SetClip( tab.ClipSize )
		if tab.Sight then
			local spr = ents.Create( "env_sprite" )
			spr:SetPos( wep:GetPos() +Vector( 0, 0, 12 ) )
			spr:SetParent( wep )
			spr:SetOwner( self )
			spr:SetKeyValue( "model", "sprites/blueflare1_noz_gmod.vmt" )
			spr:SetKeyValue( "scale", 1 )
			spr:Spawn()
			spr:Activate()
			spr:Fire( "ShowSprite" )
			spr:SetRenderMode( RENDERMODE_TRANSADD )
			spr:SetColor( Color( 255, 0, 0 ) )
			self:DeleteOnRemove( spr )
			wep:DeleteOnRemove( wep )
		end
		self.Weapon = wep
		self.WeaponDat = tab
		self.WeaponCls = new
		if new == "throwing" and self.ThrowCls == nil then
			self:GiveThrow( "rock" )
		end
	end
	timer.Remove( "["..self:EntIndex().."]xdesc_fire" )
	self.BurstNum = 0
end
function ENT:StripWeapon()
	self:GiveWeapon( "!V" )
end
function ENT:GiveThrow( new )
	if new == "_" and !table.IsEmpty( xdesc.ths ) then
		for k, v in RandomPairs( xdesc.ths ) do
			new = k
			break
		end
	end
	if !isstring( new ) or new == "!V" then
		self.ThrowCls = nil
		self.ThrowNum = 0
		return
	end
	self.ThrowCls = new
	self.ThrowNum = self:GetDiffi() == 4 and -1 or self:GetDiffi() -1
end
function ENT:StripThrow()
	self:GiveThrow( "!V" )
end
function ENT:OnLeaveGround()
	local act = xdeshe_hts[ self:GetHoldType() ][ 5 ]
	if act and self:GetActivity() != act then
		self:StartActivity( act )
		self:SetPlaybackRate( 1 )
	end
	self.loco:ClearStuck()
end
function ENT:OnLandOnGround()
	local act = xdeshe_hts[ self:GetHoldType() ][ self:GetBehave() ]
	if act and self:GetActivity() != act then
		self:StartActivity( act )
		self:SetPlaybackRate( 1 )
	end
	self.loco:ClearStuck()
end
function ENT:Think()
	local act = xdeshe_hts[ self:GetHoldType() ][ self:GetBehave() ]
	if act and self:GetActivity() != act and ( self.loco:IsOnGround() or self:GetActivity() != xdeshe_hts[ self:GetHoldType() ][ 5 ] ) then
		self:StartActivity( act )
		self:SetPlaybackRate( 1 )
	end
end
function ENT:OnInjured( dmg )
	if self:Health() <= 0 then
		dmg:ScaleDamage( 0 )
		return true
	end
	local atk, ent = dmg:GetAttacker(), GetGlobal2Entity( "XDESC" )
	if !IsValid( ent ) or !IsValid( atk ) or !atk:IsPlayer() then
		if atk:GetClass() == "entityflame" or !IsValid( ent ) then
			return true
		end
		dmg:ScaleDamage( 0 )
		return true
	end
	local pid = ent.PlayerID
	if IsValid( ent ) and ent:GetXDE_State() == 3 and ( !istable( pid ) or !pid[ atk:SteamID() ] ) then
		dmg:ScaleDamage( 0 )
		return true
	end
	if dmg:GetDamage() > 0 then
		self:VoxSound( "Pain" )
		if !IsValid( self.Enemy ) and IsValid( atk ) and atk:GetNWBool( "XDESC" ) then
			self.Enemy = atk
		end
	end
	if IsValid( ent ) and ent:GetXDE_State() == 3 and ent:GetXDE_Boss() == self then
		ent:SetXDE_BossHP( math.Clamp( self:Health()/self:GetMaxHealth(), 0, 1 ) )
	end
end
function ENT:OnTakeDamage( dmg )
	local spec = xdesc.GetSpec()
	if istable( spec ) and spec.OnHurt then spec:OnHurt( 1, self, dmg ) end
	timer.Create( "["..self:EntIndex().."]xdesc_hp", 0, 1, function()
		if IsValid( self ) and self:Health() > 0 then
			self:SetHealth2( self:Health() )
		end
	end )
end
local sups = {
	{ 0, 4 }, { 1, 3 }, { 2, 6 },
	{ 3, 8 }, { 4, 1 }, { 5, 2 },
	{ 6, 4 }, { 7, 4 }
}
function ENT:OnKilled( dmg )
	local spec = xdesc.GetSpec()
	if istable( spec ) and spec.OnDeath then
		spec:OnDeath( 1, self, dmg:GetAttacker(), dmg:GetInflictor() )
	end
	self:SetHealth( 0 )
	self:StripWeapon()
	self:BecomeRagdoll( dmg )
	self.VoxNext = 0
	self:VoxSound( "Die" )
	local ent = GetGlobal2Entity( "XDESC" )
	if IsValid( ent ) and ent:GetXDE_State() == 3 then
		if dmg:GetAttacker() != self then ent:RecordResult( 3 ) end
		if dmg:GetAttacker():IsPlayer() and !dmg:GetAttacker():IsBot() then
			ent:RecordResult( 1, dmg:GetAttacker():SteamID() )
		end
		if ent.StoreDat[ 2 ] != 1 and ent:GetXDE_Supply() < 4 then
			local chn = ( ent:GetXDE_Boss() == self or math.random( 1, xdesc.dts[ 2 ][ ent.StoreDat[ 2 ] ] ) == 1 )
			if chn == true then
				local ran = math.random( 1, 4 )
				if math.random( 1, 4 ) == 1 then ran = ( math.random( 1, 4 ) == 1 and math.random( 6, 8 ) or 5 ) end
				local sss = sups[ ran ]
				local sup = ents.Create( "sent_she_supply" )
				sup:SetPos( self:GetPos() )
				sup:SetAngles( self:GetAngles() )
				sup:Spawn() sup:Activate()
				sup:SetXDE_Type( sss[ 1 ] ) sup:SetXDE_Pack( sss[ 2 ] ) sup:SetXDE_SC( true )
				ent:DeleteOnRemove( sup )
			end
		end
		if ent:GetXDE_Gamemode() == 2 then ent:SetXDE_Timer( math.max( 0, ent:GetXDE_Timer() -1 ) ) end
		if ent:GetXDE_Boss() == self then ent:SetXDE_BossHP( 0 )
			if dmg:GetAttacker():IsPlayer() and !dmg:GetAttacker():IsBot() then
				ent.Result[ 3 ][ 2 ] = dmg:GetAttacker():Nick()
			end
			if ent:GetXDE_Gamemode() == 3 then
				for k, v in pairs( ent.PlayerJoin ) do
					if IsValid( v ) and v:IsPlayer() and !v:Alive() then v:Spawn() end
				end
			end
		end
	end
	SafeRemoveEntityDelayed( self, 0.1 )
end
function ENT:SelectGoal( pos, ran )
	if self:Health() <= 0 or ( self.Wait > CurTime() and self.AttackPos ) then return end
	if IsValid( self:GetPhysicsObject() ) then
		self:GetPhysicsObject():SetPos( self:GetPos() )
		self:GetPhysicsObject():SetAngles( self:GetAngles() )
		self:GetPhysicsObject():Wake()
	end
	if ( !self.Goal or ( self.NextPath > 0 and self.NextPath < CurTime() ) or self.CanUpdate ) then
		local areas = navmesh.Find( pos, ran, self.loco:GetDeathDropHeight(), self.loco:GetJumpHeight() )
		if #areas > 0 then
			self.CanUpdate = false  self.Follower:Invalidate()
			local ran = VectorRand():GetNormalized()*math.random( -ran, ran )
			self.Goal = areas[ math.random( #areas ) ]:GetClosestPointOnArea( pos +Vector( ran.x, ran.y, 0 ) )
			self.NextPath = CurTime() +1
			if !self.Follower:Compute( self, self.Goal ) then self.Goal = nil end
		end
	end
	if self.AttackPos and self:GetAI() != 3 and self.WeaponDat and !self.WeaponDat.Melee then
		if self.WeaponDat.Sight then
			self.Wait = CurTime() +math.Rand( 3, 6 )
		else
			self.Wait = CurTime() +math.Rand( 0, 3 )
		end
		if self.Ducking <= CurTime() and math.random( 1, 3 ) != 1 then
			self.Ducking = self.Wait
		end
	end
end
function ENT:OnGoal()
	self.Follower:Invalidate()  self.Goal = nil
	if self.AttackPos and self:GetAI() != 3 and self.WeaponCls and !self.WeaponDat.Melee then
		if self.WeaponDat.Sight then
			self.Wait = CurTime() +math.Rand( 3, 6 )
		else
			self.Wait = CurTime() +math.Rand( 0, 3 )
		end
		if self.Ducking <= CurTime() and math.random( 1, 3 ) != 1 then
			self.Ducking = self.Wait
		end
	end
	self.loco:ClearStuck()
end
function ENT:DoReload()
	if self:Health() <= 0 or !self.WeaponDat or self.NextFire > CurTime() then return end
	local dat, aii = self.WeaponDat, self:GetAI()
	if dat.ClipSize <= 0 or dat.ClipSize <= self:GetClip() then return end
	if dat.SoundReload != "!V" then self:EmitSound( dat.SoundReload ) end
	self:SetClip( dat.ClipSize )
	if ( self:GetBehave() == 1 or ( self:GetBehave() == 2 and math.random( 1, 3 ) == 1 ) ) and aii < 3 then
		self:SetBehave( 3 )
	end
	self:RestartGesture( xdeshe_hts[ self:GetHoldType() ][ 7 ] )
	self.NextFire = CurTime() +0.1 +math.max( 0, dat.TimeReload )
	timer.Remove( "["..self:EntIndex().."]xdesc_fire" )
	self.CanUpdate = true
	self.AttackPos = nil
	if self.Wait > CurTime() then
		self.Ducking = self.Wait
		if self:GetAI() < 3 then self:SetBehave( 3 ) end
	end
end
function ENT:VoxSound( str )
	if !isstring( str ) then return end
	if !self.Vox or !istable( xdesc.vxs[ self.Vox ] ) or self.VoxNext > CurTime() or !xdesc.vxs[ self.Vox ][ str ] then return end
	self:EmitSound( xdesc.vxs[ self.Vox ][ str ] )
	self.VoxNext = CurTime() +math.Rand( 2, 6 )
end
function ENT:OnContact( ent )
	if ent:GetClass() == self:GetClass() or ent:IsWorld() or ent:IsPlayer() then return end
	if ( ent:GetClass() == "prop_door_rotating" or ent:GetClass() == "func_door" or ent:GetClass() == "func_door_rotating" ) and self.NextDoor <= CurTime() then
		if ( ent:GetSaveTable().m_eDoorState == 0 and ent:GetClass() == "prop_door_rotating" )
		or ( ent:GetSaveTable().m_toggle_state != 0 and ( ent:GetClass() == "func_door" or ent:GetClass() == "func_door_rotating" ) ) then
			local prop = ents.Create( "prop_physics" )
			prop:SetPos( ent:GetPos() +self:GetForward()*16 )
			prop:SetAngles( ent:GetAngles() )
			prop:SetModel( ent:GetModel() )
			prop:SetSkin( ent:GetSkin() or 0 )
			prop:Spawn()
			prop:GetPhysicsObject():AddVelocity( self:GetForward()*256 )
			prop:SetPhysicsAttacker( ent )
			ent:EmitSound( "doors/vent_open"..math.random( 1, 2 )..".wav", 80, math.random( 95, 105 ), 1, CHAN_STATIC )
			ent:SetNoDraw( true ) ent:SetNotSolid( true ) ent:DeleteOnRemove( prop ) ent:Fire( "Open" )
			timer.Create( "["..ent:EntIndex().."]respawndoor", 60, 1, function()
				if IsValid( prop ) then prop:Remove() end
				if IsValid( ent ) then
					ent:SetNotSolid( false )  ent:SetNoDraw( false )
				end
			end )
		end
		self.NextDoor = CurTime() +0.25
		self.CanUpdate = true
		self.loco:ClearStuck()
		return
	end
	if ent:Health() > 0 and self.NextDoor <= CurTime() and ( !vsmg or !vsmg.filter[ ent:GetClass() ] ) and ent:GetClass() != self:GetClass() then
		local dmg = DamageInfo()
		dmg:SetAttacker( self )
		dmg:SetInflictor( self )
		dmg:SetDamageType( DMG_CRUSH )
		dmg:SetDamage( ent:Health() )
		dmg:SetDamagePosition( self:GetPos() )
		dmg:SetDamageForce( self:GetAngles():Forward()*8192 )
		ent:TakeDamageInfo( dmg )
		ent:EmitSound( "Flesh.ImpactHard" )
		self.NextDoor = CurTime() +0.5
	end
	if IsValid( ent:GetPhysicsObject() ) and ent:GetMoveType() == MOVETYPE_VPHYSICS then
		if !ent:GetPhysicsObject():IsMotionEnabled() then
			ent:EmitSound( "doors/vent_open"..math.random( 1, 2 )..".wav", 80, math.random( 95, 105 ), 1, CHAN_STATIC )
		end
		ent:GetPhysicsObject():EnableMotion( true )
		ent:GetPhysicsObject():Wake()
		ent:GetPhysicsObject():AddVelocity( self:GetForward()*256 )
		constraint.RemoveAll( ent )
		self.NextDoor = CurTime() +0.25
	end
end
function ENT:HandleStuck()
	local ppp = self:GetPos()
	if self:GetBehave() == 1 then self.loco:ClearStuck() return end
	if istable( self.Follower:NextSegment() ) then
		ppp = self.Follower:NextSegment().pos
	end
	for i=1, 4 do
		local pos = ppp +VectorRand( -self.StuckBD, self.StuckBD )
		local area = navmesh.GetNearestNavArea( pos )
		if IsValid( area ) then
			self.StuckBD = math.min( self.StuckBD +4, 1024 )
			local pos = area:GetClosestPointOnArea( pos ) +Vector( 0, 0, self.loco:GetStepHeight()/2 )
			local mi, ma = self:GetCollisionBounds()
			local tr = util.TraceHull( {
				start = pos,
				endpos = pos,
				mins = mi,
				maxs = ma,
				mask = MASK_NPCSOLID
			} )
			debugoverlay.Box( pos, mi, ma, 5, Color( 255, 255, 0, 192 ) )
			if tr.Hit then continue end
			self.loco:ClearStuck()
			self:SetPos( tr.HitPos +tr.HitNormal )
			self.StuckBD = 0
			self.NextCheck = 0
			self.DelayTK = 0
			self.Spawned = false
			self:OnGoal()
			break
		end
	end
	if self.StuckBD >= 1024 then self:TakeDamage( self:Health() ) end
end
function ENT:RunBehaviour()
	while true do
		if GetConVar( "ai_disabled" ):GetInt() > 0 then
			if self.Goal then self:OnGoal() end
			coroutine.yield() continue
		end
		if ( self.loco:IsStuck() or self.Spawned ) and ( !self.Goal or self:GetPos():Distance( self.Goal ) > 64 ) then self:HandleStuck() end
		if IsValid( self.Enemy ) and self.Enemy:Health() <= 0 then
			self.Enemy = nil  self.BurstNum = 0
			timer.Remove( "["..self:EntIndex().."]xdesc_fire" )
		end
		if self.NextCheck <= CurTime() then self.NextCheck = CurTime() +0.25
			if self.Goal and istable( self.Follower:NextSegment() ) and istable( self.Follower:LastSegment() ) then
				local pos = ( self.Follower:NextSegment().pos -self:GetPos() ):GetNormalized()*32
				local ent = util.TraceHull( {
					start = self:GetPos() +Vector( 0, 0, self.loco:GetStepHeight() ),
					endpos = self:GetPos() +Vector( 0, 0, self.loco:GetStepHeight() ) +Vector( pos.x, pos.y, 0 ),
					filter = self,
					mask = MASK_SHOT,
					mins = Vector( -8, -8, 0 ),
					maxs = Vector( 8, 8, 8 )
				} ).Entity
				if IsValid( ent ) then self:OnContact( ent ) end
			end
		end
		if self:GetBehave() != 1 and self.loco:IsOnGround() and self.CanJump and self.NextJump <= CurTime() and self.Follower:NextSegment() then
			local gap, seg = false, self.Follower:NextSegment()
			if ( seg.pos.z -self:GetPos().z > self.loco:GetStepHeight() and seg.pos.z -self:GetPos().z <= self.loco:GetJumpHeight() )
			or seg.type == 3 or ( self.AttackPos and self:GetAI() > 1 and self:GetBehave() != 3 and math.random( 1, 32 -math.ceil( 28*self:GetAI()/3 ) ) == 1 ) then
				gap = true
			end
			if gap then
				local tr = util.TraceHull( {
					start = self:GetPos() +Vector( 0, 0, self.loco:GetJumpHeight()*1.5 ),
					endpos = self:GetPos() +Vector( 0, 0, self.loco:GetJumpHeight()*1.5 ),
					filter = self,
					mask = MASK_NPCSOLID,
					mins = self:OBBMins(),
					maxs = self:OBBMaxs()
				} )
				if !tr.Hit then
					local area = navmesh.GetNearestNavArea( self:GetPos(), false, 64 )
					if area and !area:HasAttributes( NAV_MESH_CROUCH ) and !area:HasAttributes( NAV_MESH_NO_JUMP ) and !area:HasAttributes( NAV_MESH_STAIRS ) then
						self.loco:ClearStuck() self:SetBehave( 1 ) self.loco:Jump()  local pos = seg.pos
						timer.Simple( 0.25, function()
							if IsValid( self ) and !self.loco:IsOnGround() and self.Goal then
								local vel = ( pos -self:GetPos() ):GetNormalized()
								self.loco:SetVelocity( self.loco:GetVelocity() +Vector( vel.x, vel.y, 0 )*128 )
								if IsValid( self:GetPhysicsObject() ) then
									self:GetPhysicsObject():SetPos( self:GetPos() )
									self:GetPhysicsObject():SetAngles( self:GetAngles() )
									self:GetPhysicsObject():Wake()
								end
							end
						end )
						self.NextJump = CurTime() +0.5 +math.Rand( 1/self:GetAI(), 6/self:GetAI() )
						self.CanUpdate = true
					end
				end
			else self.NextJump = CurTime() +0.5 end
		end
		local ep = ( self:GetPos() +self:OBBCenter()*1.75 )
		if IsValid( self.Weapon ) and self.Weapon:GetAttachment( 1 ) then
			fr = self.Weapon:GetAttachment( 1 ).Pos
		end
		if self.DelayTK <= CurTime() then
			if self:Health() <= 0 then self:Remove() return end
			if self.Goal or ( IsValid( self.Enemy ) and self.Enemy:Health() > 0 ) then
				local pos = ( ( IsValid( self.Enemy ) and self.Enemy:Health() > 0 ) and self.Enemy:HeadTarget( ep ) or self.Goal )
				local tr = util.TraceLine( {
					start = ep,
					endpos = pos,
					mask = MASK_SHOT,
					filter = self
				} )
				if !tr.Hit or tr.Entity != Entity( 0 ) then
					if IsValid( tr.Entity ) and ( tr.Entity:GetClass() == "xdesc_bot" or tr.Entity:Health() <= 0 ) then
						self.AttackPos = nil
					elseif !IsValid( self.Enemy ) or self.Enemy:Health() <= 0 then
						self.AttackPos = nil  if self.Ducking > CurTime() then self.Ducking = 0 end
					else
						if self.WeaponDat and !self.WeaponDat.Melee and !self.AttackPos and self.NextFire <= CurTime() then
							local tim = self.WeaponDat.FireMode[ 1 ]
							self.NextFire = CurTime() +math.Rand( 0, tim*2 )/self:GetDiffi()
						end
						self.AttackPos = pos
						local dis = self.Enemy:GetPos():Distance( ep )
						if dis <= 96 and self.NextFire <= CurTime() and ( !self.WeaponDat or !self.WeaponDat.Melee ) then
							if self.NextFire < CurTime() +0.5 then self.NextFire = CurTime() +0.5 end
							timer.Remove( "["..self:EntIndex().."]xdesc_fire" )
							self:RestartGesture( ACT_GMOD_GESTURE_MELEE_SHOVE_1HAND )
							local dmg = DamageInfo()
							dmg:SetAttacker( self )
							dmg:SetInflictor( self )
							dmg:SetDamageType( DMG_FALL )
							dmg:SetDamage( 10 )
							dmg:SetDamagePosition( tr.HitPos )
							dmg:SetDamageForce( self:EyeAngles():Forward()*8192 )
							self.Enemy:TakeDamageInfo( dmg )
							self.Enemy:EmitSound( "NPC_Combine.WeaponBash" )
							self.Enemy:SetVelocity( dmg:GetDamageForce()/5 )
							if IsValid( self.Enemy:GetPhysicsObject() ) then
								self.Enemy:GetPhysicsObject():SetVelocity( dmg:GetDamageForce()/5 )
							end
						elseif self.AttackPos and self.ThrowCls != nil and ( self.ThrowNum > 0 or self.ThrowNum < 0 ) and self.NextThrow <= CurTime() and ( self.WeaponCls == "throwing" or math.random( 1, 28 ) == 1 ) then
							local tab, dis = xdesc.ths[ self.ThrowCls ], self:GetPos():Distance( self.Enemy:GetPos() )
							if istable( tab ) and dis <= tab.Range and ( dis > tab.Range/4 or self.WeaponCls == "throwing" ) then
								for i=1, 5 do self.loco:FaceTowards( self.AttackPos ) end
								self.NextThrow = CurTime() +math.Rand( 6, 18 )
								self.NextFire = CurTime() +1  self.BurstNum = 0
								timer.Remove( "["..self:EntIndex().."]xdesc_fire" )
								self.ThrowNum = ( self.ThrowNum > 0 and self.ThrowNum -1 or self.ThrowNum )
								self:RestartGesture( tab.Anim or ACT_HL2MP_GESTURE_RANGE_ATTACK_GRENADE )
								self:OnGoal()
								local pos = ep
								local bon = self:LookupBone( "ValveBiped.Bip01_R_Hand" )
								if bon then
									local mat = self:GetBoneMatrix( bon )
									if mat then pos = mat:GetTranslation() end
								end
								local dis = ( self.Enemy:BodyTarget( self:WorldSpaceCenter() ):Distance( self:WorldSpaceCenter() ) )
								local hed = ( self.Enemy:BodyTarget( self:WorldSpaceCenter() ) -self:WorldSpaceCenter() )
								local vel = Vector( 0, 0, 0 )
								if xdesc.ths[ self.ThrowCls ].Straight then
									local ran = xdesc.ths[ self.ThrowCls ].Range
									vel = ( hed +( self.Enemy:GetVelocity()*dis/ran ) )*2 +Vector( 0, 0, math.sqrt( ran )*4 )
								else
									vel = ( hed +( self.Enemy:GetVelocity()*dis/hed:Length() ) ) +Vector( 0, 0, math.sqrt( dis )*2 ) +VectorRand():GetNormalized()*128/self:GetDiffi()
								end
								xdesc.ThrowSpawn( self.ThrowCls, pos, vel, self:GetDiffi(), self )
							end
						elseif istable( self.WeaponDat ) and self.NextFire <= CurTime() then
							local ran, fim = self.WeaponDat.Range, self.WeaponDat.FireMode
							if dis <= ran and ( self.WeaponDat.ClipSize <= 0 or self:GetClip() > 0 ) then
								if self.BurstNum <= 0 then
									self.BurstNum = ( fim[ 2 ] > 1 and math.ceil( fim[ 2 ] ) or 1 )
									self.NextFire = CurTime() +math.Rand( 0, fim[ 3 ] )/self:GetAI()
								else
									if ( self.WeaponDat.ClipSize > 0 and self:GetClip() <= 0 ) then
										self:DoReload()
									else
										self.NextFire = CurTime() +math.max( 0, fim[ 1 ] )*self.BurstNum +math.max( 0, fim[ 3 ] )/self:GetAI()
										local tname = "["..self:EntIndex().."]xdesc_fire"
										timer.Create( tname, math.max( 0, fim[ 1 ] ), 0, function()
											if !IsValid( self ) or !IsValid( self.Weapon ) or !self.WeaponDat or ( self.BurstNum <= 0 and fim[ 2 ] != 0 )
											or self:Health() <= 0 or !self.AttackPos or ( self.WeaponDat.ClipSize > 0 and self:GetClip() <= 0 ) or !IsValid( self.Enemy ) then
												timer.Remove( tname )
												return
											end
											if self:GetPos():Distance( self.Enemy:GetPos() ) > self.WeaponDat.Range then
												timer.Remove( tname )
												return
											end
											self.BurstNum = math.max( 0, self.BurstNum -1 )
											self:SetClip( math.max( 0, self:GetClip() -1 ) )
											if self.WeaponDat.SoundFire != "!V" then self:EmitSound( self.WeaponDat.SoundFire ) end
											self.Weapon:ResetSequence( 1 )
											self.WeaponDat:FuncFire( self, self.Weapon )
										end )
										if self:GetHoldType() != "normal" then self:RestartGesture( xdeshe_hts[ self:GetHoldType() ][ 6 ] ) end
									end
								end
							elseif ( self.WeaponDat.ClipSize > 0 and self:GetClip() <= 0 ) then
								self:DoReload()
							end
						end
					end
				elseif self.AttackPos then self.AttackPos = nil  if self.Ducking > CurTime() then self.Ducking = 0 end end
			else
				if self.AttackPos then self.AttackPos = nil
					if self.Ducking > CurTime() then self.Ducking = 0 end
					if self.Wait > CurTime() then self.Wait = 0 end
				end
				if !IsValid( self.Enemy ) and istable( self.WeaponDat ) and ( self.WeaponDat.ClipSize > 0 and self:GetClip() < self.WeaponDat.ClipSize ) then
					self:DoReload()
				end
			end
			if self.AttackPos and self.WeaponDat then for i=1, 5 do self.loco:FaceTowards( self.AttackPos ) end end
			if self.AttackPos and self.WeaponDat and !self.WeaponDat.Melee then
				local aa = self:LocalToWorldAngles( ( self.AttackPos -ep ):Angle() )
				local p2 = Lerp( 10*FrameTime(), ( self:GetPoseParameter( "head_pitch" ) +self:GetPoseParameter( "aim_pitch" ) )/2, aa.pitch )
				self:SetPoseParameter( "head_pitch", p2 )
				self:SetPoseParameter( "aim_pitch", p2 )
			else
				local p2 = Lerp( 10*FrameTime(), ( self:GetPoseParameter( "head_pitch" ) +self:GetPoseParameter( "aim_pitch" ) )/2, 0 )
				self:SetPoseParameter( "head_pitch", p2 )
				self:SetPoseParameter( "aim_pitch", p2 )
			end
			local area = navmesh.GetNearestNavArea( self:GetPos() )
			local aii = self:GetAI()
			if IsValid( area ) and self.NextHold <= CurTime() then
				self.NextHold = CurTime() +0.25
				self.CanRun = !area:HasAttributes( NAV_MESH_WALK ) and !self.CanCrouch
				self.CanJump = !area:HasAttributes( NAV_MESH_STAIRS ) and !area:HasAttributes( NAV_MESH_NO_JUMP )
				self.CanCrouch = area:HasAttributes( NAV_MESH_CROUCH ) 
			elseif self.NextHold <= CurTime() then
				self:Remove()
			end
			if self.AttackPos and math.random( 1, 36 ) == 1 then
				self:VoxSound( "Idle" )
			end
			local gen, typ = GetGlobal2Entity( "XDESC" ), self:GetWander()
			if self.AttackPos and self:GetAI() < 3 then
				if self.Ducking <= CurTime() and self.WeaponCls and !self.WeaponDat.Melee then
					if ( IsValid( self.Enemy ) and math.random( 1, 512 ) == 1 ) or self.CanCrouch then
						self.Ducking = CurTime() +math.Rand( 4, 16 )
						self.loco:ClearStuck()
					end
				end
			elseif self.Ducking > CurTime() and !area:HasAttributes( NAV_MESH_CROUCH ) then
				self.Ducking = 0
			end
			if IsValid( gen ) and gen:GetXDE_State() >= 3 and istable( gen.PlayerJoin ) and self:Health() > 0 and ( self.NextFind <= CurTime() or !IsValid( self.Enemy ) ) then
				local com, enm, cho = -1, self.Enemy, nil
				if GetConVar( "ai_ignoreplayers" ):GetInt() <= 0 then
					for k, v in RandomPairs( gen.PlayerJoin ) do
						if !IsValid( v ) or !v:IsPlayer() or !v:Alive() then continue end
						local dis = v:GetPos():Distance( self:GetPos() )
						if com == -1 or com > dis +128 then
							local tr = util.TraceLine( {
								start = ep,
								endpos = v:HeadTarget( ep ),
								filter = self,
								mask = MASK_SOLID_BRUSHONLY
							} )
							if !IsValid( cho ) or !tr.Hit then
								com = dis
								cho = v
							end
						end
					end
				end
				if IsValid( cho ) and self.WeaponDat and !self.AttackPos and self.NextFire <= CurTime() then
					local tim = self.WeaponDat.FireMode[ 1 ]
					self.NextFire = CurTime() +math.Rand( tim*2, tim*6 )/self:GetDiffi()
				end
				self.Enemy = cho
				self.NextFind = CurTime() +( !IsValid( cho ) and 1 or math.Rand( 1, 3 ) )
			elseif self:Health() > 0 and ( self.NextFind <= CurTime() or !IsValid( self.Enemy ) ) then
				local com, enm, cho = -1, self.Enemy, nil
				if GetConVar( "ai_ignoreplayers" ):GetInt() <= 0 then
					for k, v in RandomPairs( player.GetAll() ) do
						if !IsValid( v ) or !v:IsPlayer() or !v:Alive() then continue end
						local dis = v:GetPos():Distance( self:GetPos() )
						if com == -1 or com > dis +128 then
							local tr = util.TraceLine( {
								start = ep,
								endpos = v:HeadTarget( ep ),
								filter = self,
								mask = MASK_SOLID_BRUSHONLY
							} )
							if !IsValid( cho ) or !tr.Hit then
								com = dis
								cho = v
							end
						end
					end
				end
				self.Enemy = cho
				self.NextFind = CurTime() +( !IsValid( cho ) and 1 or math.Rand( 1, 3 ) )
			end
			if IsValid( self.Enemy ) and !self.Enemy:Alive() then
				self.NextFind = 0
				self.Enemy = nil
			end
			if typ then
				if self.WeaponDat and self.WeaponDat.Melee and IsValid( self.Enemy ) then
					local ran = self.WeaponDat.Range
					self:SelectGoal( self.Enemy:GetPos(), math.max( 2, ran/2 ) )
					self:SetBehave( aii >= 2 and 4 or 2 )
				else
					local ran = self.WeaponDat and self.WeaponDat.Range or 1024
					self:SelectGoal( self:GetPos(), math.max( 512, math.random( ran/2, ran ) ) )
					self:SetBehave( self.Ducking > CurTime() and 3 or ( aii > 2 and 4 or 2 ) )
				end
			else
				if !IsValid( self.Enemy ) or self.Enemy:Health() <= 0 then
					if self.Wait <= CurTime() then
						self:SelectGoal( self:GetPos(), math.random( 512, 2048 ) )
						self:SetBehave( aii >= 2 and 4 or 2 )
					end
				else
					if self.WeaponCls != "!V" and IsValid( self.Weapon ) and self.WeaponDat then
						local ran = self.WeaponDat.Range
						local dis = self:GetPos():Distance( self.Enemy:GetPos() )
						if self.WeaponDat.Melee then
							self:SelectGoal( self.Enemy:GetPos(), math.max( 2, ran/2 ) )
							if !stay then self:SetBehave( aii >= 2 and 4 or 2 ) end
							if self.NextPath > CurTime()+0.25 then self.NextPath = CurTime() +0.25 end
						else
							if ran > 192 and dis <= 192 then
								if self.Wait > 0 then self.Wait = 0 end
								if math.random( 1, 3 ) != 1 then
									self:SelectGoal( self:GetPos() -self:GetForward()*64, math.random( 32, 96 ) )
								else
									self:SelectGoal( self.Enemy:GetPos(), 256 )
								end
								if !stay then self:SetBehave( aii >= 2 and 4 or 2 ) end
							elseif ( dis > ran or !self.AttackPos ) and self.Wait <= CurTime() then
								if !stay then self:SetBehave( aii >= 2 and 4 or 2 ) end
								self:SelectGoal( self.Enemy:GetPos(), 192 )
							elseif self.Wait <= CurTime() then
								if self.WeaponDat.Sight and !stay then
									self:SetBehave( aii >= 2 and ( dis == 3 and 4 or 3 ) or 1 )
								elseif !stay then
									self:SetBehave( self.Ducking > CurTime() and 3 or ( aii > 2 and 4 or 2 ) )
								end
								self:SelectGoal( self.Enemy:GetPos(), math.max( 192, ran/2 ) )
							end
							if !self.Goal and self:GetBehave() != 3 and self:GetBehave() != 1 then
								self:SetBehave( 1 )
							end
						end
					end
				end
			end
			self.DelayTK = CurTime() +0.01
			if self.Goal then
				local age = 1
				if IsValid( self.Enemy ) and self.Enemy:Health() > 0 then
					age = ( ( self.WeaponDat and self.WeaponDat.Melee ) and 0.25 or math.Rand( 1, 4 ) )
				end
				if !self.loco:IsStuck() and self.Follower:GetAge() > age then
					rou = self.Follower:Compute( self, self.Goal )
					if !rou then self:OnGoal() end
				end
				if GetConVar( "developer" ):GetInt() > 0 then self.Follower:Draw() end
				if self.Goal and self:GetPos():DistToSqr( self.Goal ) <= 32^2 then
					self:OnGoal()
				elseif self.Goal then self.Follower:Update( self ) end
			end
		end
		coroutine.yield()
	end
end
