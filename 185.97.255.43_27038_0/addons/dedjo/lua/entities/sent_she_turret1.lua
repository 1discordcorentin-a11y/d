-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_turret1.lua
sound.Add( { name = "xdeshe.50CalFire", channel = CHAN_WEAPON, volume = 1, level = 94, pitch = { 95, 105 }, sound = ")weapons/50cal/50cal_shoot.wav" } )
sound.Add( { name = "xdeshe.TurretSmoke", channel = CHAN_STATIC, volume = 0.75, level = 80, pitch = 100, sound = ")ambient/gas/steam2.wav" } )
sound.Add( { name = "xdeshe.TurretHot", channel = CHAN_STATIC, volume = 0.75, level = 80, pitch = 100, sound = ")weapons/aug/aug_boltpull.wav" } )
sound.Add( { name = "xdeshe.TurretOn", channel = CHAN_ITEM, volume = 0.5, level = 75, pitch = 100, sound = ")weapons/rifle/gunother/rifle_helpinghandretract.wav" } )
sound.Add( { name = "xdeshe.TurretOff", channel = CHAN_ITEM, volume = 0.5, level = 75, pitch = 100, sound = ")weapons/rifle/gunother/rifle_helpinghandextend.wav" } )

CreateConVar( "she_turretcal_infammo", 0, bit.bor( FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE, FCVAR_ARCHIVE ) )

AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.sent_turret1"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.Editable 		= true
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup 	= RENDERGROUP_OPAQUE
ENT.Base 			= "base_gmodentity"
ENT.XDE_NextUse 	= 0
ENT.XDE_Weapon 		= nil
ENT.Emitter 		= nil
ENT.XDE_NextEmit 	= 0
ENT.XDE_Snd 		= nil
function ENT:SetupDataTables()
	self:NetworkVar( "Entity", 0, "XDE_US" )
	self:NetworkVar( "Float", 1, "XDE_Heat" )
	self:NetworkVar( "Float", 2, "XDE_Pit" )
	self:NetworkVar( "Float", 3, "XDE_Yaw" )
	self:NetworkVar( "Float", 4, "XDE_NShot" )
	self:NetworkVar( "Int", 0, "XDE_State" )
	self:NetworkVar( "Bool", 0, "XDE_InfAmmo", { KeyName = "xdeinfammo", Edit = { title = "#xdeshe.TurretI", category = "#xdeshe.Configs", type = "Boolean", order = 0 } } )
	self:NetworkVar( "Bool", 1, "XDE_InfHeat", { KeyName = "xdeinfheat", Edit = { title = "#xdeshe.TurretO", category = "#xdeshe.Configs", type = "Boolean", order = 1 } } )
	if !SERVER then return end
	self:NetworkVarNotify( "XDE_Yaw", function( self, name, old, new )
		if old == new then return end
		self:SetPoseParameter( "MiniGun_Horizontal", new )
	end )
	self:NetworkVarNotify( "XDE_Pit", function( self, name, old, new )
		if old == new then return end
		self:SetPoseParameter( "MiniGun_Vertical", new )
	end )
	self:NetworkVarNotify( "XDE_Heat", function( self, name, old, new )
		if old == new then return end local stt = self:GetXDE_State()
		if new > CurTime() then
			if stt == 0 then
				self.XDE_Snd = CreateSound( self, "xdeshe.TurretSmoke" )
				self.XDE_Snd:ChangeVolume( 0, 0 )
				self.XDE_Snd:ChangePitch( 80, 0 )
				self.XDE_Snd:Play()
				self:SetXDE_State( 1 )
			elseif self.XDE_Snd then
				local het = math.Clamp( ( self:GetXDE_Heat() -CurTime() )/30, 0, 1 )
				self.XDE_Snd:ChangeVolume( 0.5*het, 0.25 )
				self.XDE_Snd:ChangePitch( 80 +20*het, 0.25 )
				if stt != 2 and new > CurTime() +30 then
					self:SetXDE_State( 2 )
					self:EmitSound( "xdeshe.TurretHot" )
				end
			end
		end
	end )
end
function ENT:GetHeat()
	local het = math.Clamp( ( self:GetXDE_Heat() -CurTime() )/30, 0, 1 )
	return 0.001 +het*3
end
function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ang = Angle( 0, ply:EyeAngles().yaw, 0 )
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos )
	ent:SetAngles( ang )
	ent:Spawn()
	ent:Activate()
	xdeshe_HelperNote( ply, "sent_turret1", { self.PrintName, "#xdeshe.Turret1" } )
	timer.Simple( 0, function()
		if IsValid( ent ) then
			ent:SetAngles( ang )
			ent:PhysWake()
			local phys = ent:GetPhysicsObject()
			if IsValid(phys) then
				phys:SetMass(100)
				phys:AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
				phys:AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
				phys:EnableMotion( false )
			end
		end
	end )
	return ent
end
function ENT:Initialize()
	if CLIENT then self:SetRenderBounds( self:OBBMins()*2, self:OBBMaxs()*2 ) return end
	self:SetModel( "models/w_models/weapons/50cal.mdl" )
	self:SetSolid( SOLID_BBOX )
	self:PhysicsInitBox( Vector( -16, -16, 0 ), Vector( 16, 16, 48 ) )
	self:SetCollisionBounds( Vector( -16, -16, 0 ), Vector( 16, 16, 48 ) )
	self:SetUseType( SIMPLE_USE )
	self:ResetSequence( "idle" )
	
	if WireLib and WireLib.CreateInputs then
		self.Outputs = WireLib.CreateSpecialOutputs(self, {"Manned","Heat"}, {"NORMAL","NORMAL"})
	end
end
function ENT:RefreshData()
	self.XDE_NextUse = 0
	self.XDE_Weapon = nil
	self.XDE_Snd = nil
	self:SetXDE_Pit( 0 ) self:SetXDE_Yaw( 0 ) self:SetXDE_US( nil )
	self:SetXDE_Heat( 0 ) self:SetXDE_NShot( 0 ) self:SetXDE_State( 0 )
end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
function ENT:Use( act )
	if !IsValid( act ) or !act:IsPlayer() or !act:Alive() or self.XDE_NextUse > CurTime() then return end
	if IsValid( self:GetXDE_US() ) then
		if self:GetXDE_US() == act then
			act:SetNWEntity( "XDE_Emplace", nil )
			if IsValid( self.XDE_Weapon ) and self.XDE_Weapon.Owner == act then
				act:SelectWeapon( self.XDE_Weapon )  self.XDE_Weapon = nil
			end
			self:SetXDE_US( nil )
			act:CrosshairEnable()
			self:EmitSound( "xdeshe.TurretOff" )
			self.XDE_NextUse = CurTime() +0.5
		end
	elseif !IsValid( act:GetNWEntity( "XDE_Emplace" ) ) then
		local p0 = self:GetPos() -self:GetForward()*32
		local p1 = p0 +Vector( 32, 32, 0 )
		local p2 = p0 +Vector( -32, -32, 64 )
		if !act:WorldSpaceCenter():WithinAABox( p1, p2 ) then return end
		self:SetXDE_US( act )
		self.XDE_Weapon = act:GetActiveWeapon()
		act:SetActiveWeapon( nil )
		act:SetNWEntity( "XDE_Emplace", self )
		act:CrosshairDisable()
		self:EmitSound( "xdeshe.TurretOn" )
		self.XDE_NextUse = CurTime() +0.5
	end
end
function ENT:FireGun()
	local tname = "["..self:EntIndex().."xde_fire"
	if timer.Exists( tname ) then return end
	timer.Create( tname, 0.01, 1, function()
		if !IsValid( self ) then return end
		local att = self:GetAttachment( self:LookupAttachment( "muzzle_flash" ) )
		if !att or self:GetXDE_NShot() > CurTime() or !IsValid( self:GetXDE_US() ) then return end
		if ( self:GetXDE_US():GetAmmoCount( "Ar2" ) <= 0 and !tobool( GetConVar( "she_turretcal_infammo" ):GetInt() )
		and !self:GetXDE_InfAmmo() ) or ( !self:GetXDE_InfHeat() and self:GetXDE_State() == 2 ) then
			self:EmitSound( "Weapon_Ar2.Empty" )
			self:SetXDE_NShot( CurTime() +0.5 )
			return
		end
		if !tobool( GetConVar( "she_turretcal_infammo" ):GetInt() ) and !self:GetXDE_InfAmmo() then
			self:GetXDE_US():SetAmmo( self:GetXDE_US():GetAmmoCount( "Ar2" ) -1, "Ar2" )
		end
		self:EmitSound( "xdeshe.50CalFire" )
		self:SetXDE_NShot( CurTime() +0.13 )
		if !self:GetXDE_InfHeat() then
			self:SetXDE_Heat( self:GetXDE_Heat() > CurTime() and self:GetXDE_Heat() +0.35 or CurTime() +0.35 )
		end
		util.ScreenShake( self:GetPos(), 10, 10, 1, 128 )
		local own = self:GetXDE_US()
		local bullet = {}
		bullet.Num		= 1
		bullet.Src		= att.Pos
		bullet.Dir		= att.Ang:Forward()
		bullet.Spread	= Vector( 0.02, 0.02, 0 )
		bullet.Tracer	= 1
		bullet.Force	= 30
		bullet.Damage	= 30
		bullet.TracerName 	= "Ar2Tracer"
		bullet.AmmoType = "Ar2"
		bullet.Attacker = IsValid( own ) and own or self
		bullet.HullSize = 1
		bullet.Callback 	= function( atk, tr, dmg )
			dmg:SetInflictor( self )
			dmg:SetDamageType( bit.bor( DMG_AIRBOAT, DMG_BLAST ) )
			if !tr.HitSky then
				local ef = EffectData()
				ef:SetMagnitude( 1 )
				ef:SetScale( 1 )
				ef:SetRadius( 1 )
				ef:SetOrigin( tr.HitPos )
				ef:SetNormal( tr.HitNormal )
				util.Effect( "Sparks", ef )
				util.BlastDamageInfo( dmg, tr.HitPos +tr.HitNormal, 32 )
			end
		end
		self:FireBullets( bullet )
		local ef = EffectData()
		ef:SetMagnitude( 1 )
		ef:SetScale( 1 )
		ef:SetRadius( 1 )
		ef:SetEntity( self )
		ef:SetAttachment( 1 )
		ef:SetFlags( 1 )
		util.Effect( "MuzzleFlash", ef )
		local att = self:GetAttachment( self:LookupAttachment( "Shell" ) )
		ef:SetOrigin( att.Pos )
		ef:SetAngles( att.Ang )
		util.Effect( "RifleShellEject", ef )
	end )
end
function ENT:Think()
	if CLIENT then
		self:NextThink( CurTime() +0.1 )
		local ply = LocalPlayer()
		if !IsValid( ply ) or !ply:Alive() or ply:GetPos():Distance( self:GetPos() ) > 1024 then return true end
		local p0 = self:GetPos() -self:GetForward()*32
		local p1 = p0 +Vector( 32, 32, 0 )
		local p2 = p0 +Vector( -32, -32, 64 )
		if !LocalPlayer():WorldSpaceCenter():WithinAABox( p1, p2 ) or LocalPlayer() == self:GetXDE_US() then return true end
		if !IsValid( self:GetXDE_US() ) then
			halo.Add( { self }, self:BeingLookedAtByLocalPlayer() and Color( 178, 178, 255 ) or Color( 76, 102, 255 ), 2, 1, 1 )
		else
			halo.Add( { self }, Color( 255, 76, 76 ), 1, 1, 1 )
		end
		return true
	else
		self:NextThink( CurTime() +0.05 )
		if self:GetXDE_Heat() <= CurTime() +10 and self:GetXDE_State() == 2 then
			self:SetXDE_State( 1 )
		elseif self:GetXDE_Heat() <= CurTime() and self:GetXDE_State() == 1 then
			self:SetXDE_State( 0 )
			if self.XDE_Snd then self.XDE_Snd:Stop() self.XDE_Snd = nil end
		end
		
		if WireLib then
			WireLib.TriggerOutput(self, "Heat", self:GetHeat()*35)
		end
		
		if self.XDE_Snd and self.XDE_Snd:IsPlaying() then
			local het = math.Clamp( ( self:GetXDE_Heat() -CurTime() )/30, 0, 1 )
			self.XDE_Snd:ChangeVolume( 0.5*het, 0.25 )
			self.XDE_Snd:ChangePitch( 80 +20*het, 0.25 )
		end
		local p0 = self:GetPos() -self:GetForward()*32
		local p1 = p0 +Vector( 32, 32, 0 )
		local p2 = p0 +Vector( -32, -32, 64 )
		local act = self:GetXDE_US()
		if IsValid( act ) and ( act:GetNWEntity( "XDE_Emplace" ) != self or !act:Alive() or !act:WorldSpaceCenter():WithinAABox( p1, p2 ) or IsValid( act:GetActiveWeapon() ) ) then
			act:SetNWEntity( "XDE_Emplace", nil )
			if IsValid( self.XDE_Weapon ) and self.XDE_Weapon.Owner == act and !IsValid( act:GetActiveWeapon() ) then
				act:SelectWeapon( self.XDE_Weapon )
				self.XDE_Weapon = nil
			end
			act:CrosshairEnable()
			self:SetXDE_US( nil )
			self:EmitSound( "xdeshe.TurretOff" )
			self.XDE_NextUse = CurTime() +0.5
			return true
		end
		if WireLib then if IsValid(act) then WireLib.TriggerOutput(self, "Manned", 1) else WireLib.TriggerOutput(self, "Manned", 0) end end
		local _, angL = WorldToLocal( Vector( 0, 0, 0 ), IsValid( act ) and act:EyeAngles() or self:GetAngles(), Vector( 0, 0, 0 ), self:GetAngles() )
		angL = Angle( math.Clamp( angL.Pitch, -35, 50 ), math.Clamp( angL.Yaw, -90, 90 ), 0 )
		local PA, YA = self:GetXDE_Pit(), self:GetXDE_Yaw()
		if PA != angL.Pitch or YA != angL.Yaw then
			self:SetXDE_Pit( math.Clamp( angL.Pitch -PA, -5, 5 ) +PA )
			self:SetXDE_Yaw( math.Clamp( angL.Yaw -YA, -5, 5 ) +YA )
		end
		return true
	end
end
function ENT:OnRemove()
	if CLIENT then
		if self.Emitter then self.Emitter:Finish() end
		return
	end
	if IsValid( self:GetXDE_US() ) and self:GetXDE_US():GetNWEntity( "XDE_Emplace" ) == self then
		local act = self:GetXDE_US()
		if IsValid( self.XDE_Weapon ) and self.XDE_Weapon.Owner == act then
			act:SelectWeapon( self.XDE_Weapon )
			self.XDE_Weapon = nil
		end
		act:SetNWEntity( "XDE_Emplace", nil )
		act:CrosshairEnable()
		self:SetXDE_US( nil )
	end
	if self.XDE_Snd then self.XDE_Snd:Stop() end
end
if SERVER then return end
matproxy.Add( {
    name = "MountedGunHeat", 
    init = function( self, mat, values ) self.ResultTo = values.resultvar end,
    bind = function( self, mat, ent ) if ent.GetHeat then mat:SetFloat( self.ResultTo, ent:GetHeat() ) end end,
} )
function ENT:Draw()
	self:DrawModel()
	if !self.Emitter or !IsValid( self.Emitter ) then
		self.Emitter = ParticleEmitter( self:GetPos() )
	elseif self.XDE_NextEmit <= CurTime() and self:GetXDE_Heat() > CurTime() then
		local het = 1 -math.Clamp( ( self:GetXDE_Heat() -CurTime() )/30, 0, 1 )
		self.XDE_NextEmit = CurTime() +math.max( het/2, 0.1 )
		local att = self:GetAttachment( self:LookupAttachment( "muzzle_flash" ) )
		if !att then return end
		local pos = att.Pos
		local particle = self.Emitter:Add( "particle/particle_smokegrenade1", pos +VectorRand():GetNormalized()*math.Rand( 0, 4 ) )
		if particle then
			particle:SetLifeTime( 0 )
			particle:SetDieTime( math.Rand( 1, 2 ) )
			particle:SetStartAlpha( 128*( 1-het ) )
			particle:SetEndAlpha( 0 )
			local Siz = math.Rand( 8, 16 )
			particle:SetStartSize( Siz/4 )
			particle:SetEndSize( Siz )
			particle:SetRoll( math.random( 0, 360 ) )
			particle:SetColor( 128, 128, 128 )
			particle:SetAirResistance( 32 )
			particle:SetGravity( Vector( 0, 0, math.random( 24, 48 ) ) +VectorRand():GetNormalized()*math.Rand( 0, 16 ) )
			particle:SetCollide( true )
			particle:SetBounce( math.Rand( 0.5, 1 ) )
		end
	end
end
