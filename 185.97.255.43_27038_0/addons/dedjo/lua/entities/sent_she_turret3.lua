-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_turret3.lua
local BS_F = {
	[ "#xdeshe.T3_1" ] = 1,
	[ "#xdeshe.T3_2" ] = 2,
	[ "#xdeshe.T3_3" ] = 3,
	[ "#xdeshe.T3_4" ] = 4,
	[ "#xdeshe.T3_5" ] = 5,
	[ "#xdeshe.T3_6" ] = 6,
	[ "#xdeshe.T3_7" ] = 7,
	[ "#xdeshe.T3_8" ] = 8,
	[ "#xdeshe.T3_9" ] = 9,
	[ "#xdeshe.T3_10" ] = 10,
	[ "#xdeshe.T3_11" ] = 11
}
local BT_F = {
	[ "#xdeshe.T3_12" ] = 1,
	[ "#xdeshe.T3_13" ] = 2,
	[ "#xdeshe.T3_14" ] = 3,
	[ "#xdeshe.T3_15" ] = 4,
	[ "#xdeshe.T3_16" ] = 5,
	[ "#xdeshe.T3_17" ] = 6
}
local BE_F = {
	[ "#xdeshe.T3_18" ] = 1,
	[ "#xdeshe.T3_19" ] = 2,
	[ "#xdeshe.T3_20" ] = 3,
	[ "#xdeshe.T3_21" ] = 4,
	[ "#xdeshe.T3_22" ] = 5,
	[ "#xdeshe.T3_23" ] = 6
}
local BS_T = { "Weapon_Pistol.NPC_Single", "Weapon_357.Single", "Weapon_SMG1.NPC_Single", "Weapon_functank.Single",
"Weapon_Shotgun.NPC_Single", "PropJeep.FireCannon", "Airboat.FireGunHeavy", "NPC_FloorTurret.Shoot", "NPC_Strider.FireMinigun", "NPC_Sniper.FireBullet", "" }
local BT_T = { "Tracer", "Ar2Tracer", "AirboatGunHeavyTracer", "ToolTracer", "LaserTracer", "" }
local BE_T = { DMG_AIRBOAT, DMG_DISSOLVE, DMG_SLOWBURN, DMG_BLAST, DMG_POISON, DMG_BULLET }

AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.sent_turret3"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.AdminOnly		= true
ENT.Editable 		= true
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup 	= RENDERGROUP_OPAQUE
ENT.Base 			= "base_gmodentity"
ENT.XDE_NextUse 	= 0
ENT.XDE_NextFind 	= 0
ENT.XDE_Firing 		= 0
ENT.XDE_Weapon 		= nil
ENT.XDE_Light 		= nil
ENT.XDE_Texture 	= nil
ENT.XDE_Enemy		= nil
ENT.XDE_Target 		= false

function ENT:SetupDataTables()
	self:NetworkVar( "Entity", 0, "XDE_US" )
	self:NetworkVar( "Entity", 1, "XDE_OW" )
	self:NetworkVar( "Float", 0, "XDE_Pit" )
	self:NetworkVar( "Float", 1, "XDE_Yaw" )
	self:NetworkVar( "Float", 2, "XDE_NShot" )
	self:NetworkVar( "Int", 0, "XDE_State" )
	self:NetworkVar( "Bool", 4, "Flashlight" )
	self:NetworkVar( "Vector", 0, "XDE_Color", { KeyName = "xde_color", Edit = { type = "VectorColor", category = "#xdeshe.Turret3", order = 0, title = "#xdeshe.Turret6" } } )
	self:NetworkVar( "Bool", 0, "XDE_Laser", { KeyName = "xde_laser", Edit = { type = "Bool", category = "#xdeshe.Turret3", order = 1, title = "#xdeshe.Turret7" } } )
	self:NetworkVar( "Bool", 1, "XDE_Light", { KeyName = "xde_light", Edit = { type = "Bool", category = "#xdeshe.Turret3", order = 2, title = "#xdeshe.Turret8" } } )
	self:NetworkVar( "Int", 1, "XDE_BSnd", { KeyName = "xde_bsound", Edit = { type = "Combo", category = "#xdeshe.Turret4", order = 10, title = "#xdeshe.Turret9", values = BS_F } } )
	self:NetworkVar( "Int", 2, "XDE_BTre", { KeyName = "xde_btrace", Edit = { type = "Combo", category = "#xdeshe.Turret4", order = 9, title = "#xdeshe.Turret10", values = BT_F } } )
	self:NetworkVar( "Int", 3, "XDE_BEle", { KeyName = "xde_belement", Edit = { type = "Combo", category = "#xdeshe.Turret4", order = 8, title = "#xdeshe.Turret11", values = BE_F } } )
	self:NetworkVar( "Int", 4, "XDE_BNum" )
	self:NetworkVar( "Float", 3, "XDE_BSpr" )
	self:NetworkVar( "Int", 5, "XDE_BDmg" )
	self:NetworkVar( "Float", 4, "XDE_BDel", { KeyName = "xde_bdel", Edit = { type = "Float", category = "#xdeshe.Turret4", order = 7, title = "#xdeshe.Turret15", min = 0.01, max = 1 } } )
	self:NetworkVar( "Bool", 2, "XDE_TN" )
	self:NetworkVar( "Bool", 3, "XDE_TP" )
	self:NetworkVar( "Bool", 5, "XDE_DTO" )
	self:NetworkVar( "Bool", 6, "XDE_DTN" )
	self:NetworkVar( "Int", 6, "XDE_RA" )
	self:NetworkVar( "Int", 7, "XDE_Type" )

	if !SERVER then return end
	self:NetworkVarNotify( "XDE_Yaw", function( self, name, old, new )
		if old == new then return end
		self:SetPoseParameter( "aim_yaw", new )
	end )
	self:NetworkVarNotify( "XDE_Pit", function( self, name, old, new )
		if old == new then return end
		self:SetPoseParameter( "aim_pitch", new )
	end )
	self:NetworkVarNotify( "XDE_Color", function( self, name, old, new )
		if old == new then return end
		local co2 = ( new.x*510 ).." "..( new.y*510 ).." "..( new.z*510 ).." 510"
		if IsValid( self.XDE_Light ) then self.XDE_Light:SetKeyValue( "rendercolor", co2 ) end
		if IsValid( self.XDE_Texture ) then self.XDE_Texture:SetKeyValue( "lightcolor", co2 ) end
	end )
	self:NetworkVarNotify( "XDE_Light", function( self, name, old, new )
		if old == new then return end
		timer.Simple( 0, function() if IsValid( self ) then
			self:SetFlashlight( IsValid( self:GetXDE_US() ) )
		end end )
	end )
	self:NetworkVarNotify( "Flashlight", function( self, name, old, new )
		if old == new then return end
		if !self:GetXDE_Light() then new = false end
		if !IsValid( self.XDE_Light ) or !IsValid( self.XDE_Texture ) then return end
		self.XDE_Light:Fire( new and "LightOn" or "LightOff" )
		self.XDE_Texture:Fire( new and "TurnOn" or "TurnOff" )
	end )
end

function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw, 0 ) )
	ent:Spawn()
	ent:Activate()
	ent:SetXDE_OW( ply )
	xdeshe_HelperNote( ply, "sent_turret3", { self.PrintName, "#xdeshe.Editable" } )

	return ent
end

function ENT:Initialize()
	if CLIENT then self:SetRenderBounds( self:OBBMins()*2, self:OBBMaxs()*2 ) return end
	self:SetModel( "models/props_combine/bunker_gun01.mdl" )
	self:SetSolid( SOLID_BBOX )
	self:PhysicsInitBox( Vector( -16, -16, 0 ), Vector( 16, 16, 24 ) )
	self:ResetSequence( "idle" )
	self:SetUseType( SIMPLE_USE )
	self:SetCollisionGroup( COLLISION_GROUP_WEAPON )
	self:SetXDE_Color( Vector( 0.5, 1, 1 ) ) self:SetXDE_Laser( false ) self:SetXDE_Light( false ) self:SetXDE_Type( 5 )
	self:SetXDE_TN( false ) self:SetXDE_TP( false ) self:SetXDE_RA( 1024 ) self:SetXDE_BSnd( 4 ) self:SetXDE_BTre( 3 )
	self:SetXDE_BEle( 1 ) self:SetXDE_BNum( 1 ) self:SetXDE_BSpr( 0 ) self:SetXDE_BDmg( 18 ) self:SetXDE_BDel( 0.05 )
	self:SetXDE_DTO( true ) self:SetXDE_DTN( true )
end

function ENT:RefreshData()
	self.XDE_NextUse = 0
	self.XDE_NextFind = 0
	self.XDE_Firing = 0
	self.XDE_Weapon = nil
	self.XDE_Light = nil
	self.XDE_Texture = nil
	self.XDE_Enemy = nil
	self.XDE_Target = false
	self:SetXDE_US( nil ) self:SetXDE_Pit( 0 ) self:SetXDE_Yaw( 0 )
	self:SetXDE_NShot( 0 ) self:SetXDE_State( 0 )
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
			self:SetFlashlight( false )
			self.XDE_NextUse = CurTime() +0.5
			self.XDE_Firing = 0
		end
	elseif !IsValid( act:GetNWEntity( "XDE_Emplace" ) ) then
		if !IsValid( self:GetXDE_OW() ) then self:SetXDE_OW( act ) end
		local p0 = self:GetPos() -self:GetForward()*32
		local p1 = p0 +Vector( 32, 32, -64 )
		local p2 = p0 +Vector( -32, -32, 64 )
		if !act:WorldSpaceCenter():WithinAABox( p1, p2 ) then return end
		self:SetXDE_US( act )
		self.XDE_Weapon = act:GetActiveWeapon()
		act:SetActiveWeapon( nil )
		act:SetNWEntity( "XDE_Emplace", self )
		act:CrosshairDisable()
		self:EmitSound( "xdeshe.TurretOn" )
		self:SetFlashlight( true )
		self.XDE_NextUse = CurTime() +0.5
		self.XDE_Firing = 0
		self.XDE_Enemy = nil
	end
end

function ENT:FireGun()
	if !IsValid( self ) then return end
	local att = self:GetAttachment( self:LookupAttachment( "muzzle" ) )
	if !att or self:GetXDE_NShot() > CurTime() then return end
	local snd = BS_T[ math.Clamp( math.Round( self:GetXDE_BSnd() ), 1, 11 ) ]
	if snd != "" then self:StopSound( snd ) self:EmitSound( snd ) end
	self:SetXDE_NShot( CurTime() +self:GetXDE_BDel() )
	local tce = ( BT_T[ math.Clamp( math.Round( self:GetXDE_BTre() ), 1, 6 ) ] )
	local own = self:GetXDE_US()
	local aa = IsValid( own ) and att.Ang or ( self:GetAngles() +Angle( self:GetXDE_Pit(), self:GetXDE_Yaw(), 0 ) )
	
	local dmgVal = math.random( 15, 20 )
	local bullet = {}
	bullet.Num		= 1
	bullet.Src		= att.Pos
	bullet.Dir		= aa:Forward()
	bullet.Spread	= Vector( 0, 0, 0 )
	bullet.Tracer	= ( tce == "" and 0 or 1 )
	bullet.Force	= math.ceil( dmgVal / 2 )
	bullet.Damage	= dmgVal
	bullet.TracerName 	= ( tce == "" and "Tracer" or tce )
	bullet.AmmoType = "Ar2"
	bullet.Attacker = IsValid( own ) and own or self
	bullet.HullSize = 1
	local el = math.Clamp( math.Round( self:GetXDE_BEle() ), 1, 6 ) 
	bullet.Callback = function( atk, tr, dmg ) 
		dmg:SetDamageType( BE_T[ el ] ) 
		dmg:SetInflictor( self )
		local ef = EffectData() ef:SetOrigin( tr.HitPos ) ef:SetStart( tr.HitPos ) ef:SetNormal( tr.HitNormal )
		ef:SetMagnitude( 1 ) ef:SetScale( 1 ) ef:SetRadius( 1 ) ef:SetEntity( nil )
		if el == 1 then ef:SetRadius( 6 ) util.Effect( "CBall_Bounce", ef )
		elseif el == 2 then util.Effect( "StunstickImpact", ef )
		elseif el == 3 then ef:SetAngles( tr.HitNormal:Angle() ) ef:SetScale( 2 ) util.Effect( "MuzzleEffect", ef )
			if !tr.Entity:IsOnFire() and tr.Entity:GetModel() then tr.Entity:Ignite( math.Rand( 4, 6 ) ) end
		elseif el == 4 then util.Effect( "HelicopterMegaBomb", ef ) util.BlastDamageInfo( dmg, tr.HitPos+tr.HitNormal, 128 ) dmg:SetDamage( 0 )
		elseif el == 5 then ef:SetScale( 0.5 ) util.Effect( "StriderBlood", ef ) end
		if el != 4 then dmg:SetDamage( dmgVal ) end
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
	self:ResetSequence( "fire" )
end

function ENT:Think()
	if CLIENT then
		self:NextThink( CurTime() +0.1 )
		local ply = LocalPlayer()
		if !IsValid( ply ) or !ply:Alive() or ply:GetPos():Distance( self:GetPos() ) > 1024 then return true end
		local p0 = self:GetPos() -self:GetForward()*32
		local p1 = p0 +Vector( 32, 32, -64 )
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

		if !IsValid( self.XDE_Light ) and self:GetAttachment( 2 ) then
			local new = self:GetXDE_Color()
			local col = ( new.x*510 ).." "..( new.y*510 ).." "..( new.z*510 ).." 510"
			local att = self:GetAttachment( 2 )
			local lit = ents.Create( "point_spotlight" )
			lit:SetPos( att.Pos ) lit:SetAngles( att.Ang )
			lit:SetOwner( self ) lit:SetParent( self, 2 )
			lit:SetKeyValue( "SpawnFlags", 2 )
			lit:SetKeyValue( "rendercolor", col )
			lit:SetKeyValue( "SpotlightLength", 96 )
			lit:SetKeyValue( "SpotlightWidth", 24 )
			lit:Spawn() lit:Activate()
			lit:Fire( ( self:GetXDE_Light() and IsValid( self:GetXDE_US() ) ) and "LightOn" or "LightOff" )
			self.XDE_Light = lit
		elseif !IsValid( self.XDE_Texture ) then
			local new = self:GetXDE_Color()
			local co2 = ( new.x*510 ).." "..( new.y*510 ).." "..( new.z*510 ).." 510"
			local att = self:GetAttachment( 2 )
			local lit = ents.Create( "env_projectedtexture" )
			lit:SetPos( att.Pos ) lit:SetAngles( att.Ang )
			lit:SetOwner( self ) lit:SetParent( self, 2 )
			lit:SetKeyValue( "enableshadows", 1 )
			lit:SetKeyValue( "nearz", 12 )
			lit:SetKeyValue( "lightfov", 32 )
			lit:SetKeyValue( "farz", 4096 )
			lit:SetKeyValue( "lightcolor", co2 )
			lit:Spawn() lit:Activate()
			lit:Input( "SpotlightTexture", NULL, NULL, "effects/flashlight001" )
			lit:Fire( ( self:GetXDE_Light() and IsValid( self:GetXDE_US() ) ) and "TurnOn" or "TurnOff" )
			self.XDE_Texture = lit
		end

		local p0 = self:GetPos() -self:GetForward()*32
		local p1 = p0 +Vector( 32, 32, -64 )
		local p2 = p0 +Vector( -32, -32, 64 )
		local act = self:GetXDE_US()

		if IsValid( act ) then
			if act:GetNWEntity( "XDE_Emplace" ) != self or !act:Alive() or !act:WorldSpaceCenter():WithinAABox( p1, p2 ) or IsValid( act:GetActiveWeapon() ) then
				act:SetNWEntity( "XDE_Emplace", nil )
				if IsValid( self.XDE_Weapon ) and self.XDE_Weapon.Owner == act and !IsValid( act:GetActiveWeapon() ) then
					act:SelectWeapon( self.XDE_Weapon )
					self.XDE_Weapon = nil
				end
				act:CrosshairEnable()
				self:SetXDE_US( nil )
				self:EmitSound( "xdeshe.TurretOff" )
				self:SetFlashlight( false )
				self.XDE_NextUse = CurTime() +0.5
				return true
			end

			local _, angL = WorldToLocal( Vector( 0, 0, 0 ), act:EyeAngles(), Vector( 0, 0, 0 ), self:GetAngles() )
			angL = Angle( math.Clamp( angL.Pitch, -45, 45 ), math.Clamp( angL.Yaw, -65, 65 ), 0 )
			local PA, YA = self:GetXDE_Pit(), self:GetXDE_Yaw()
			if PA != angL.Pitch or YA != angL.Yaw then
				self:SetXDE_Pit( math.Clamp( angL.Pitch -PA, -5, 5 ) +PA )
				self:SetXDE_Yaw( math.Clamp( angL.Yaw -YA, -5, 5 ) +YA )
			end

			if act:KeyDown( IN_ATTACK ) then
				self:FireGun()
			end
		end

		return true
	end
end

function ENT:OnRemove()
	if IsValid( self.XDE_Light ) then self.XDE_Light:SetParent( NULL ) self.XDE_Light:Fire( "LightOff" ) end
	if IsValid( self.XDE_Texture ) then self.XDE_Texture:SetParent( NULL ) self.XDE_Texture:Fire( "TurnOff" ) end
	if SERVER and IsValid( self:GetXDE_US() ) and self:GetXDE_US():GetNWEntity( "XDE_Emplace" ) == self then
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

function ENT:Draw()
	self:DrawModel()
	if !self.XDE_Laser and self:GetXDE_Laser() then
		self.XDE_Laser = EffectData()
		self.XDE_Laser:SetEntity( self )
		util.Effect( "xdedt_laser", self.XDE_Laser )
	elseif !self:GetXDE_Laser() then self.XDE_Laser = nil end
end

if true then 
	local Mat = Material( "sprites/physbeam" )  
	local Mat2 = Material( "sprites/physg_glow1" )
	local EFFECT = {} 
	function EFFECT:Init( data ) 	
		local ent = data:GetEntity()  if !IsValid( ent ) then return end
		self.Owner = ent  self.LAngP = ent:GetXDE_Pit()  self.LAngY = ent:GetXDE_Yaw()
	end
	function EFFECT:Think() 
		local own = self.Owner
		if IsValid( own ) and own:GetXDE_Laser() then
			local att = own:GetAttachment( 2 ) if !att then return false end
			self.LAngP = Lerp( 0.2, self.LAngP, own:GetXDE_Pit() )
			self.LAngY = Lerp( 0.2, self.LAngY, own:GetXDE_Yaw() )
			local aa = att.Ang
			self.Trace = util.TraceHull( {
				start = att.Pos,
				endpos = att.Pos +aa:Forward()*8192,
				filter = own,
				mask = MASK_SHOT,
				mins = Vector( -0.5, -0.5, -0.5 ),
				maxs = Vector( 0.5, 0.5, 0.5 )
			} )
			self:SetRenderBoundsWS( self.Trace.StartPos, self.Trace.HitPos )
			return true
		end
		return false
	end
	function EFFECT:Render() 
		local own = self.Owner
		if IsValid( own ) and istable( self.Trace ) and own:GetXDE_Laser() and own:GetFlashlight() then
			local tr = self.Trace local alp = 223 +math.abs( math.sin( SysTime()*10 ) )*32
			local col = own:GetXDE_Color()  col = Color( col.r*255, col.g*255, col.b*255, alp )
			render.SetMaterial( Mat )
			render.DrawBeam( tr.StartPos, tr.HitPos, 10, 1, SysTime()*10, col )
			render.SetMaterial( Mat2 )  local size = 16 +math.sin( SysTime()*10 )*4
			render.DrawSprite( tr.HitPos, 10, 10, col )
		end
	end
	effects.Register( EFFECT, "xdedt_laser" )
end
