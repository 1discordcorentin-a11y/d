-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_chopper.lua
sound.Add( { name = "xdeshe.ChopperStart", channel = CHAN_VOICE, volume = 0.5, level = 80, pitch = 150, sound = "npc/attack_helicopter/aheli_charge_up.wav" } )
sound.Add( { name = "xdeshe.ChopperStop", channel = CHAN_VOICE, volume = 0.5, level = 80, pitch = 150, sound = "vehicles/apc/apc_shutdown.wav" } )
sound.Add( { name = "xdeshe.ChopperLoop", channel = CHAN_STATIC, volume = 0.5, level = 80, pitch = 150, sound = "^npc/attack_helicopter/aheli_rotor_loop1.wav" } )
sound.Add( { name = "xdeshe.ChopperGunLoop", channel = CHAN_WEAPON, volume = 1, level = 90, pitch = 150, sound = "weapons/airboat/airboat_gun_loop2.wav" } )
sound.Add( { name = "xdeshe.ChopperGunEnd", channel = CHAN_WEAPON, volume = 1, level = 90, pitch = 150, sound = { "weapons/airboat/airboat_gun_lastshot1.wav", "weapons/airboat/airboat_gun_lastshot2.wav" } } )
sound.Add( { name = "xdeshe.ChopperRocket", channel = CHAN_ITEM, volume = 1, level = 90, pitch = 150, sound = ")weapons/ar2/ar2_altfire.wav" } )
if CLIENT then xdeshe_mat = Material( "sprites/hud/v_crosshair1" ) end xdeshe_chopper = {}

AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.sent_chopper"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.AdminOnly 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_BOTH
ENT.XDE_NextUse 	= 0
ENT.XDE_NextFire 	= 0
ENT.XDE_NextRocket 	= 0
ENT.XDE_SideRocket 	= false
ENT.XDE_FireTick 	= 0
ENT.XDE_NextHeal 	= 0
ENT.XDE_Lerp 		= 0
ENT.ShadowParams	= {}
ENT.XDE_Dead 		= false
ENT.XDE_Snd 		= nil
ENT.XDE_Snd2 		= nil
function ENT:SetupDataTables()
	self:NetworkVar( "Entity", 0, "XDE_OW" )
	self:NetworkVar( "Bool", 0, "XDE_ON" )
	self:NetworkVar( "Float", 0, "XDE_Pit" )
	self:NetworkVar( "Float", 1, "XDE_Yaw" )
	if !SERVER then return end
	self:NetworkVarNotify( "XDE_ON", function( self, name, old, new )
		if old == new then return end
		if self.XDE_Snd then self.XDE_Snd:Stop() self.XDE_Snd = nil end
		if self.XDE_Snd2 then self.XDE_Snd2:Stop() self.XDE_Snd2 = nil end
		self.XDE_NextFire = 0  self.XDE_FireTick = 0
		if new then
			self:ResetSequence( "idle" ) self:SetPlaybackRate( 1 )
			self:EmitSound( "xdeshe.ChopperStart" )
			self.XDE_Snd = CreateSound( self, "xdeshe.ChopperLoop" )
			self.XDE_Snd:Play() self.XDE_Snd:ChangePitch( 150, 0 )
			self.XDE_Snd:SetSoundLevel( 80, 0 ) self.XDE_Snd:ChangeVolume( 0.5, 0 )
		else
			self:ResetSequence( "idle" ) self:SetPlaybackRate( 0 )
			self:EmitSound( "xdeshe.ChopperStop" )
			if self:GetXDE_Pit() != 0 then self:SetXDE_Pit( 0 ) end
			if self:GetXDE_Yaw() != 0 then self:SetXDE_Yaw( 0 ) end
			self:SetXDE_OW( Entity( 0 ) )
		end
	end )
	self:NetworkVarNotify( "XDE_Yaw", function( self, name, old, new )
		if old == new then return end
		self:SetPoseParameter( "weapon_yaw", new )
	end )
	self:NetworkVarNotify( "XDE_Pit", function( self, name, old, new )
		if old == new then return end
		self:SetPoseParameter( "weapon_pitch", new )
	end )
end
function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos +Vector( 0, 0, 32 ) )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw +180, 0 ) )
	ent:Spawn()
	ent:Activate()
	xdeshe_HelperNote( ply, "sent_chopper", { self.PrintName, "#xdeshe.ChopperHelp" } )

	return ent
end
function ENT:Initialize()
	table.insert( xdeshe_chopper, self )  if CLIENT then return end
	self:SetModel( "models/combine_helicopter.mdl" )
	self:PhysicsInitBox( Vector( -16, -16, -16 ), Vector( 16, 16, 16 ) )
	self:SetCollisionBounds( Vector( -16, -16, -16 ), Vector( 16, 16, 16 ) )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetUseType( SIMPLE_USE )
	self:GetPhysicsObject():SetMass( 128 )
	self:GetPhysicsObject():Wake() self:SetAutomaticFrameAdvance( true )
	self:SetMaxHealth( 200 ) self:SetHealth( self:GetMaxHealth() )
	self:SetCollisionGroup( COLLISION_GROUP_DEBRIS_TRIGGER )
	self:GetPhysicsObject():SetMaterial( "metal" )
	self:SetModelScale( 0.2, 0.001 )
	timer.Simple( 0, function() if IsValid( self ) then self:StartMotionController() end end )
	self:SetXDE_OW( Entity( 0 ) ) self:SetXDE_ON( false )
	self:SetXDE_Pit( 0 ) self:SetXDE_Yaw( 0 )
end
function ENT:RefreshData() if self.XDE_Dead then self:Remove() return end
	self.XDE_NextUse = 0
	self.XDE_NextFire = 0
	self.XDE_NextRocket = 0
	self.XDE_FireTick = 0
	self.XDE_NextHeal = 0
	self.XDE_SideRocket = false
	self.ShadowParams = {}
	self.XDE_Snd = nil
	self.XDE_Snd2 = nil
	self:SetXDE_OW( Entity( 0 ) )
	self:SetXDE_Pit( 0 )
	self:SetXDE_Yaw( 0 )
	self:SetXDE_ON( false )
end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
function ENT:OnRemove()
	if self.XDE_Snd then self.XDE_Snd:Stop() self.XDE_Snd = nil end
	if self.XDE_Snd2 then self.XDE_Snd2:Stop() self.XDE_Snd2 = nil end
end
function ENT:Use( act )
	if self.XDE_ShopPet then return end
	if !IsValid( act ) or !act:IsPlayer() or !act:Alive() or self.XDE_NextUse > CurTime() or self.XDE_Dead then return end
	self.XDE_NextUse = CurTime() +0.5  local own = self:GetXDE_OW()
	if !own:IsPlayer() then self:SetXDE_OW( act ) self:SetXDE_ON( true )
	elseif own == act then self:SetXDE_OW( Entity( 0 ) ) self:SetXDE_ON( false ) end
end
function ENT:FireGun()
	local ow = self:GetXDE_OW()
	if CLIENT or !self:GetXDE_ON() or !IsValid( ow ) or !ow:IsPlayer() then return end
	if self.XDE_ShopPet and ( !XDE_GetPetCfg or XDE_GetPetCfg( "pet_defend_only", true ) ~= false ) then
		local o = self:GetXDE_OW()
		if !IsValid( o._XDE_PetTarget ) or ( o._XDE_PetTargetUntil or 0 ) < CurTime() then return end
	end
	if self.XDE_NextFire <= 0 then
		self.XDE_Snd2 = CreateSound( self, "xdeshe.ChopperGunLoop" )
		self.XDE_Snd2:Play() self.XDE_Snd2:ChangePitch( 150, 0 ) self.XDE_Snd2:SetSoundLevel( 90, 0 )
		self.XDE_FireTick = 0  self.XDE_NextRocket = CurTime() +1
	end self.XDE_NextFire = CurTime() +0.5
end
function ENT:PhysicsSimulate( phy, del )
	if self:IsPlayerHolding() or constraint.FindConstraint( self, "Weld" ) then return end
	if self.XDE_ShopPet and !phy:IsMotionEnabled() then phy:EnableMotion( true ) end
	if !phy:IsMotionEnabled() then return end
	phy:Wake() local own, act = self:GetXDE_OW(), self:GetXDE_ON()  if !own:IsPlayer() or !act then return end
	local dis, di2, idd = own:OBBMins():Distance( own:OBBMaxs() ), own:GetPos():Distance( self:GetPos() ), self:EntIndex()*100
	local pos = own:WorldSpaceCenter() +Vector( 0, 0, own:OBBMaxs().z +math.sin( CurTime()*2 +idd )*2 ) +Angle( 0, idd +CurTime()*16, 0 ):Forward()*64 +Angle( 0, own:EyeAngles().yaw, 0 ):Forward()*16
	local ang = Angle( math.sin( CurTime()*2 +idd )*4, own:EyeAngles().yaw, math.cos( CurTime()*4 +idd )*2 )
	if di2 > 256 then ang = Angle( math.sin( CurTime()*2 +idd )*4, ( own:GetPos() -self:GetPos() ):Angle().yaw, math.cos( CurTime()*4 +idd )*2 ) end
	self.ShadowParams.pos = pos
	self.ShadowParams.angle = ang
	self.ShadowParams.maxangular = 100
	self.ShadowParams.maxangulardamp = 1000
	self.ShadowParams.maxspeed = math.max( 100, di2 )
	self.ShadowParams.maxspeeddamp = 1000
	self.ShadowParams.dampfactor = 0.8
	self.ShadowParams.teleportdistance = 0
	self.ShadowParams.deltatime = deltatime
	phy:ComputeShadowControl( self.ShadowParams )
end
function ENT:Think()
	self:NextThink( CurTime() +0.1 )
	if SERVER then
		local own, act = self:GetXDE_OW(), self:GetXDE_ON()
		if act and ( !own:IsPlayer() or !own:Alive() or own:GetPos():Distance( self:GetPos() ) > 1024 ) then
			self:SetXDE_ON( false )
		elseif !self.XDE_Dead then
			if self:Health() < self:GetMaxHealth() and self.XDE_NextHeal <= CurTime() then
				self:SetHealth( math.min( self:GetMaxHealth(), self:Health() +1 ) )
				self.XDE_NextHeal = CurTime() +0.25
			end
			if act then
				local tr = util.TraceHull( {
					start = self:WorldSpaceCenter(),
					endpos = self:WorldSpaceCenter() +own:EyeAngles():Forward()*4096,
					filter = self,
					mins = Vector( -1, -1, -1 ),
					maxs = Vector( 1, 1, 1 )
				} )
				local ang = ( tr.HitPos -self:WorldSpaceCenter() ):Angle()
				local _, an2 = WorldToLocal( Vector( 0, 0, 0 ), ang, Vector( 0, 0, 0 ), self:GetAngles() )
				self:SetXDE_Yaw( an2.Yaw )  self:SetXDE_Pit( -an2.Pitch )
				if self.XDE_NextFire > 0 then
					if self.XDE_NextFire > CurTime() then
						local dir = ( self:GetAngles() +Angle( -self:GetXDE_Pit(), self:GetXDE_Yaw(), 0 ) ):Forward()
						local aimPos = tr.HitPos
						if self.XDE_ShopPet and IsValid( own ) and IsValid( own._XDE_PetTarget ) then
							aimPos = own._XDE_PetTarget:WorldSpaceCenter()
							dir = ( aimPos - self:WorldSpaceCenter() ):GetNormalized()
						end
						local allowRok = ( !self.XDE_ShopPet ) or ( !XDE_GetPetCfg or XDE_GetPetCfg( "pet_allow_rockets", true ) ~= false )
						if allowRok and self.XDE_NextRocket <= CurTime() then self.XDE_NextRocket = CurTime() + 2.5
							self.XDE_SideRocket = !self.XDE_SideRocket
							local rok = ents.Create( "rpg_missile" ) rok:SetNotSolid( true )
							local pos = ( self:WorldSpaceCenter() + self:EyeAngles():Forward()*24 + self:EyeAngles():Right()*( self.XDE_SideRocket and -20 or 20 ) )
							rok:SetPos( pos ) rok:SetAngles( ( aimPos - pos ):Angle() )
							rok:SetOwner( IsValid( own ) and own or self ) rok:Spawn() rok:Activate() rok:SetGravity( 0 )
							local rDmg = ( self.XDE_ShopPet and XDE_GetPetCfg ) and math.Clamp( tonumber( XDE_GetPetCfg( "pet_rocket_dmg", 2 ) ) or 2, 1, 150 ) or 80
							if self.XDE_ShopPet then rok._XDE_ShopPetRocket = self end
							rok:SetSaveValue( "m_flDamage", rDmg )
							self:EmitSound( "xdeshe.ChopperRocket" ) SafeRemoveEntityDelayed( rok, 3 )
						end
						local src = self:WorldSpaceCenter()
						if self:GetAttachment( 1 ) then src = self:GetAttachment( 1 ).Pos end
						local bullet = {}
						bullet.Num		= 1
						bullet.Src		= src
						bullet.Dir		= dir
						bullet.Spread	= Vector( 0.06, 0.06, 0 )
						bullet.TracerName	= "Ar2Tracer"
						bullet.Force	= 10
						bullet.Damage = ( self.XDE_ShopPet and XDE_GetPetCfg ) and math.Clamp( tonumber( XDE_GetPetCfg( "pet_dmg_player", 2 ) ) or 2, 1, 100 ) or 4
						bullet.Tracer	= 1
						bullet.AmmoType = "Ar2"
						bullet.HullSize = 1
						bullet.Distance = 4096
						bullet.Attacker = own:IsPlayer() and own or self
						bullet.Callback 	= function( atk, tr, dmg )
							dmg:SetDamageType( self.XDE_ShopPet and DMG_BULLET or DMG_AIRBOAT )
							if !tr.HitSky then
								local ef = EffectData()
								ef:SetMagnitude( 1 )
								ef:SetScale( 1 )
								ef:SetRadius( 1 )
								ef:SetOrigin( tr.HitPos )
								ef:SetNormal( tr.HitNormal )
								util.Effect( "Ar2Impact", ef )
							end
						end
						self:FireBullets( bullet )
						local ef = EffectData()
						ef:SetMagnitude( 1 )
						ef:SetScale( 1 )
						ef:SetRadius( 1 )
						ef:SetEntity( self )
						ef:SetAttachment( 1 )
						ef:SetFlags( 5 )
						util.Effect( "MuzzleFlash", ef )
						self:NextThink( CurTime() + ( self.XDE_ShopPet and 0.18 or 0.025 ) )
					else self.XDE_NextFire = 0  self.XDE_FireTick = 0  self:EmitSound( "xdeshe.ChopperGunEnd" )
						if self.XDE_Snd2 then self.XDE_Snd2:Stop() self.XDE_Snd2 = nil end self.XDE_NextRocket = 0
					end
				end
			end
		end
	end
	return true
end
function ENT:OnTakeDamage( dmg )
	self:TakePhysicsDamage( dmg )
	if self.XDE_Dead or dmg:GetDamage() < 1 or dmg:GetAttacker() == self:GetXDE_OW() then return end
	self:SetHealth( math.max( 0, self:Health() -dmg:GetDamage() ) )
	self:EmitSound( "NPC_CScanner.Shoot" )
	self.XDE_NextHeal = CurTime() +1
	if self:Health() <= 0 then local pos = self:WorldSpaceCenter()
		self:SetXDE_ON( false ) self:SetXDE_OW( Entity( 0 ) )
		self:GetPhysicsObject():AddVelocity( dmg:GetDamageForce()/10 )
		xdeshe_BroadEffect( "Explosion", { Origin = pos } )  self:Ignite( 360 )
		self:SetModel( "models/gibs/helicopter_brokenpiece_06_body.mdl" )
		self:SetCollisionGroup( COLLISION_GROUP_DEBRIS )
		xdeshe_NoTool( self ) self.XDE_Dead = true
		SafeRemoveEntityDelayed( self, math.Rand( 4, 6 ) )
		local force = ents.Create( "env_physexplosion" )
		force:SetPos( pos )
		force:SetKeyValue( "SpawnFlags", 2 +16 )
		force:SetKeyValue( "magnitude", 100 )
		force:SetKeyValue( "radius", 128 )
		force:Spawn()
		force:Activate()
		force:Fire( "Explode" )
		local tinder = ents.Create( "env_firesource" )
		tinder:SetPos( pos )
		tinder:SetKeyValue( "fireradius", 256 )
		tinder:SetKeyValue( "firedamage", 100 )
		tinder:Spawn()
		tinder:Activate()
		tinder:Fire( "Enable" )
		tinder:Fire( "Kill", "", 0.5 )
		local bls = DamageInfo()
		bls:SetDamagePosition( pos )
		bls:SetAttacker( dmg:GetAttacker() )
		bls:SetInflictor( self )
		bls:SetDamage( 100 )
		bls:SetDamageType( DMG_BLAST )
		util.BlastDamageInfo( bls, pos, 128 )
		self:EmitSound( "NPC_SScanner.Die" )
	end
end
function ENT:PhysicsCollide( dat, phy )
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound( dat.Speed >= 300 and "SolidMetal.ImpactHard" or "SolidMetal.ImpactSoft" )
	end
end
function ENT:Draw()
	self:DrawModel()
	if EyePos():DistToSqr( self:GetPos() ) <= 256^2 and !LocalPlayer():ShouldDrawLocalPlayer() and self:Health() > 0 then
		local alp = math.Clamp( 1 -( EyePos():DistToSqr( self:GetPos() ) )/( 256^2 ), 0, 1 )*255
		local p1, a1 = ( self:GetPos() ), self:GetAngles()
		local yy = ( ( self:GetPos() ) -EyePos() ):Angle().yaw
		local p2, a2 = LocalToWorld( Vector( 0, 0, 18 ), Angle( 0, yy -90, 90 ), p1, Angle( 0, 0, 0 ) )
		local co2 = Color( 255, 255, 255 )
		if IsValid( self:GetXDE_OW() ) and self:GetXDE_OW() == LocalPlayer() then
		co2 = Color( 0, 255, 0 ) elseif IsValid( self:GetXDE_OW() ) then co2 = Color( 255, 0, 0 ) end
		cam.Start3D2D( p2, a2, 0.1 )
			draw.SimpleTextOutlined( language.GetPhrase( self.PrintName ), "xdeshe_Font10", 0, -48,
			Color( co2.r, co2.g, co2.b, alp ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, alp ) )
			local col, per = Color( 0, 128, 0, alp ), math.Clamp( self:Health()/self:GetMaxHealth(), 0, 1 )
			self.XDE_Lerp = Lerp( 0.05, self.XDE_Lerp, per*100 )
			draw.RoundedBox( 0, -150, -20, 300, 30, Color( 0, 0, 0, alp ) )
			draw.RoundedBox( 0, -147, -17, 295*self.XDE_Lerp/100, 24, col )
			surface.SetDrawColor( 255, 255, 255, alp/2 )
			surface.DrawOutlinedRect( -150, -20, 300, 30, 2 )
			surface.SetDrawColor( 0, 0, 0, alp )
			surface.DrawOutlinedRect( -150, -20, 300, 30, 1 )
			draw.TextShadow( {
				text = self:Health(),
				pos = { 0, -4 },
				font = "xdeshe_Font2",
				xalign = TEXT_ALIGN_CENTER,
				yalign = TEXT_ALIGN_CENTER,
				color = Color( 255, 255, 255, alp )
			}, 1, alp )
		cam.End3D2D()
	end
end
