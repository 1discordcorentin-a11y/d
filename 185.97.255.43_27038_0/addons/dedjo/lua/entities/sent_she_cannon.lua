-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_cannon.lua
sound.Add( { name = "xdeshe.CannonFire", channel = CHAN_STATIC, volume = 1, level = 0, pitch = { 95, 105 }, sound = "^weapons/blunderbuss/blunderbuss_fire.wav" } )
sound.Add( { name = "xdeshe.CannonLoad", channel = CHAN_ITEM, volume = 0.75, level = 75, pitch = { 95, 105 }, sound = "^weapons/blunderbuss/blunderbuss_specialload.wav" } )

local keys = {
	"#xdeshe.CBall_Empty",
	"#xdeshe.CBall_Round",
	"#xdeshe.CBall_Buckshot",
	"#xdeshe.CBall_Explosive",
	"#xdeshe.CBall_Incendiary",
	"#xdeshe.CBall_Scatter",
	"#xdeshe.CBall_Passenger"
}

AddCSLuaFile()
ENT.PrintName 		= "#xdeshe.sent_cannon"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.XDE_Base 		= nil
ENT.XDE_Wheel1 		= nil
ENT.XDE_Wheel2 		= nil
ENT.XDE_Up 			= false
ENT.XDE_Move 		= false
ENT.XDE_NextUse 	= 0
function ENT:SetupDataTables()
	self:NetworkVar( "Entity", 0, "XDE_OW" )
	self:NetworkVar( "Int", 0, "XDE_Type" )
	self:NetworkVar( "Bool", 0, "XDE_Detach" )
	self:NetworkVar( "Float", 0, "XDE_AG" )
	self:NetworkVar( "Float", 1, "XDE_Load" )
	self:NetworkVar( "Float", 2, "XDE_Launch" )
	if !SERVER then return end
	self:NetworkVarNotify( "XDE_Type", function( self, name, old, new )
		if old == new then return end
		if new == 0 then self:SetColor( Color( 255, 255, 255 ) )
		elseif new == 1 then self:SetColor( Color( 0, 255, 0 ) )
		elseif new == 2 then self:SetColor( Color( 255, 0, 0 ) )
		elseif new == 3 then self:SetColor( Color( 255, 255, 0 ) )
		elseif new == 4 then self:SetColor( Color( 128, 128, 128 ) )
		elseif new == 5 then self:SetColor( Color( 0, 255, 255 ) ) end
	end )
end
function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local p1, a1 = LocalToWorld( Vector( 0, 0, 64 -16 ), Angle( 0, 0, -16 ), tr.HitPos, Angle( 0, ply:EyeAngles().yaw +90, 0 ) )
	local ent = ents.Create( ClassName )
	ent:SetPos( p1 ) ent:SetAngles( a1 )
	ent:Spawn() ent:Activate()
	local p2, a2 = LocalToWorld( Vector( 0, 14, 44 -16 ), Angle( 0, 0, 0 ), tr.HitPos, Angle( 0, ply:EyeAngles().yaw +90, 0 ) )
	local phy = ents.Create( "prop_physics_multiplayer" )
	phy:SetModel( "models/props/seige/cannon_chassis.mdl" )
	phy:SetPos( p2 ) phy:SetAngles( a2 )
	phy:Spawn() phy:Activate() ent:DeleteOnRemove( phy ) ent:SetParent( phy )
	phy:GetPhysicsObject():SetMass( 150 )
	phy:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_PLAYER_PICKUP )
	phy:CallOnRemove( "DetachCannon", function( phy )
		if IsValid( ent ) and !ent.XDE_Killed then
			ent:SetParent()
			ent:PhysicsInit( SOLID_VPHYSICS )
			ent:SetCollisionGroup( COLLISION_GROUP_NONE )
			ent:EmitSound( "Metal_Barrel.BulletImpact" )
			ent:PhysWake()
			ent:SetXDE_Detach( true )
			ent.XDE_Move = false
			if ent.XDE_Snd then ent.XDE_Snd:Stop()  ent.XDE_Snd = nil end
			xdeshe_NoTool( ent, true )
		end
	end )
	local p3, a3 = LocalToWorld( Vector( 0, -16.5, -8 ), Angle( 0, 0, 0 ), phy:GetPos(), phy:GetAngles() )
	local wh1 = ents.Create( "prop_physics_multiplayer" )
	wh1:SetModel( "models/props/seige/cannon_wheels.mdl" )
	wh1:SetPos( p3 ) wh1:SetAngles( a3 ) wh1:SetCollisionGroup( COLLISION_GROUP_WEAPON )
	wh1:Spawn() wh1:Activate() phy:DeleteOnRemove( wh1 )
	wh1:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_PLAYER_PICKUP )
	local p4, a4 = LocalToWorld( Vector( 0, 16.5, -8 ), Angle( 0, 0, 0 ), phy:GetPos(), phy:GetAngles() )
	local wh2 = ents.Create( "prop_physics_multiplayer" )
	wh2:SetModel( "models/props/seige/cannon_wheels.mdl" )
	wh2:SetPos( p4 ) wh2:SetAngles( a4 ) wh2:SetCollisionGroup( COLLISION_GROUP_WEAPON )
	wh2:Spawn() wh2:Activate() phy:DeleteOnRemove( wh2 )
	wh2:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_PLAYER_PICKUP )
	constraint.NoCollide( phy, wh1 ) constraint.NoCollide( phy, wh2 ) constraint.NoCollide( phy, ent )
	local pp1 = WorldToLocal( p3, Angle( 0, 0, 0 ), phy:GetPos(), phy:GetAngles() )
	constraint.Axis( phy, wh1, 0, 0, pp1, Vector( 1, 0, 0 ) )
	local pp2 = WorldToLocal( p4, Angle( 0, 0, 0 ), phy:GetPos(), phy:GetAngles() )
	constraint.Axis( phy, wh2, 0, 0, pp2, Vector( 1, 0, 0 ) )
	ent.XDE_Base = phy  ent.XDE_Wheel1 = wh1  ent.XDE_Wheel2 = wh2
	if NADMOD then
		NADMOD.PlayerMakePropOwner( ply, phy ) NADMOD.PlayerMakePropOwner( ply, wh1 ) NADMOD.PlayerMakePropOwner( ply, wh2 )
	end
	xdeshe_HelperNote( ply, "sent_cannon", { "#xdeshe.CannonHelp" } )
	
	return ent
end
function ENT:OnDuplicated() if SERVER and !self:GetXDE_Detach() then self:Remove() return end
	self:SetXDE_Type( -1 )  self:SetXDE_AG( -16 ) self.XDE_Move = false  self.XDE_NextUse = 0
	self:SetXDE_Load( 0 ) self:SetXDE_Launch( 0 ) self:SetXDE_Detach( true )
	self:SetCollisionGroup( COLLISION_GROUP_NONE ) self:SetColor( 255, 255, 255 )
end
function ENT:OnRestore() if SERVER and !self:GetXDE_Detach() then self:Remove() return end
	self:SetXDE_Type( -1 )  self:SetXDE_AG( -16 ) self.XDE_Move = false  self.XDE_NextUse = 0
	self:SetXDE_Load( 0 ) self:SetXDE_Launch( 0 ) self:SetXDE_Detach( true )
	self:SetCollisionGroup( COLLISION_GROUP_NONE ) self:SetColor( 255, 255, 255 )
end
function ENT:Initialize()
	if CLIENT then return end
	self:SetModel( "models/props/seige/cannon_barrel.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetUseType( ONOFF_USE )
	self:SetTrigger( true )
	self:SetCollisionGroup( COLLISION_GROUP_WEAPON )
	self:SetXDE_Type( -1 )  self:SetXDE_AG( -16 ) --xdeshe_NoTool( self )
	self:SetXDE_Load( 0 ) self:SetXDE_Launch( 0 ) self:SetXDE_Detach( false )
	
	if WireLib and WireLib.CreateInputs then
		self.Inputs = WireLib.CreateSpecialInputs(self, {"Fire"}, {"NORMAL"})
		self.Outputs = WireLib.CreateSpecialOutputs(self, {"OnFire"}, {"NORMAL"})
	end
	
end

function ENT:TriggerInput( iname, value )
	local ent = self.Entity
	if not ent or not IsValid(ent) then return end
	
	if iname == "Fire" then
		if value > 0 then
			if self:GetXDE_Type() == -1 then
				self:EmitSound( "Metal_Barrel.ImpactSoft" )
			else
				if self.XDE_Sn2 then self.XDE_Sn2:Stop()  self.XDE_Sn2 = nil end
				self.XDE_NextUse = CurTime() +0.25
				self.XDE_Sn2 = CreateSound( self, "Weapon_FlareGun.Burn" )
				self.XDE_Sn2:Play() self.XDE_Sn2:ChangePitch( 80 ) self.XDE_Sn2:ChangeVolume( 0.5 )
				self:SetXDE_Launch( CurTime() +3 )
				self:SetXDE_OW( self )
			end
		end
	end
end

function ENT:Use( act, cal, typ )
	if !IsValid( act ) or !act:IsPlayer() or self:GetXDE_Load() > CurTime() or self:GetXDE_Launch() > CurTime() then return end
	if typ == 1 then
		if !self.XDE_Move and self.XDE_NextUse <= CurTime() then self.XDE_NextUse = CurTime() +0.25
			if act:KeyDown( IN_SPEED ) and !self:GetXDE_Detach() then
				if ( self.XDE_Up and self:GetXDE_AG() <= -16 ) or ( !self.XDE_Up and self:GetXDE_AG() >= 16 ) then
					self.XDE_Up = !self.XDE_Up
				end
				if self.XDE_Snd then self.XDE_Snd:Stop()  self.XDE_Snd = nil end
				self.XDE_Snd = CreateSound( self, "Canister.ScrapeRough" )
				self.XDE_Snd:Play()  self.XDE_Move = true
			else
				if self:GetXDE_Type() == -1 then
					self:EmitSound( "Metal_Barrel.ImpactSoft" )
				else
					if self.XDE_Sn2 then self.XDE_Sn2:Stop()  self.XDE_Sn2 = nil end
					self.XDE_NextUse = CurTime() +0.25
					self.XDE_Sn2 = CreateSound( self, "Weapon_FlareGun.Burn" )
					self.XDE_Sn2:Play() self.XDE_Sn2:ChangePitch( 80 ) self.XDE_Sn2:ChangeVolume( 0.5 )
					self:SetXDE_Launch( CurTime() +3 )
					self:SetXDE_OW( act )
				end
			end
		end
	elseif self.XDE_Move then
		if self.XDE_Snd then self.XDE_Snd:Stop()  self.XDE_Snd = nil end
		self.XDE_Move = false
		self.XDE_Up = !self.XDE_Up
	end
end
function ENT:StartTouch( ent )
	if self:GetXDE_Type() == -1 and IsValid( ent ) and ent:GetClass() == "sent_she_cannonball"
	and !ent.XDE_Used and !ent:GetXDE_FR() and self.XDE_NextUse <= CurTime() then
		self:EmitSound( "xdeshe.CannonLoad" ) self:SetXDE_Type( ent:GetXDE_Type() ) self:SetXDE_Load( CurTime() +2 ) self.XDE_NextUse = CurTime() +0.25
		ent.XDE_Used = true  ent:Remove()
		if self.XDE_Move then
			if self.XDE_Snd then self.XDE_Snd:Stop()  self.XDE_Snd = nil end
			self.XDE_Move = false
			self.XDE_Up = !self.XDE_Up
		end
	end
end
function ENT:OnRemove()
	if self.XDE_Snd then self.XDE_Snd:Stop()  self.XDE_Snd = nil end
	if self.XDE_Sn2 then self.XDE_Sn2:Stop()  self.XDE_Sn2 = nil end
	self.XDE_Killed = true
end
function ENT:GetOverlayText()
	local ang = ( self:GetXDE_Detach() and "" or "\n"..language.GetPhrase( "xdeshe.Angle" )..": "..-math.Round( self:GetXDE_AG(), 1 ).."°" )
	local ppp = ""
	if IsValid( self:GetXDE_OW() ) and self:GetXDE_Type() == 5 and self:GetXDE_OW():GetPos():Distance( self:GetPos() +self:GetRight()*48 ) <= 144 then
		ppp = "\n"..language.GetPhrase( "xdeshe.Passenger" )..": "..self:GetXDE_OW():Nick()
	end
	if self:GetXDE_Load() <= CurTime() and self:GetXDE_Launch() <= CurTime() then
		return self.PrintName.."\n"..language.GetPhrase( "xdeshe.Type" )..": "..language.GetPhrase( keys[ self:GetXDE_Type() +2 ] )..ang..ppp
	elseif self:GetXDE_Load() > CurTime() then
		local per = math.Round( ( 1 -math.Clamp( ( self:GetXDE_Load() -CurTime() )/2, 0, 1 ) )*100 )
		return self.PrintName.."\n"..language.GetPhrase( "xdeshe.Reloading" )..": "..per.."%"..ang..ppp
	elseif self:GetXDE_Launch() > CurTime() then
		local per = math.Round( ( 1 -math.Clamp( ( self:GetXDE_Launch() -CurTime() )/3, 0, 1 ) )*100 )
		return self.PrintName.."\n"..language.GetPhrase( "xdeshe.Firing" )..": "..per.."%"..ang..ppp
	end
end
function ENT:Think()
	self:NextThink( CurTime() +0.1 )
	if CLIENT then
		local ply = LocalPlayer()  if !IsValid( ply ) or !ply:Alive() then return end
		if self:BeingLookedAtByLocalPlayer() then
			local col = ( self:GetXDE_Type() == -1 and Color( 255, 0, 0 ) or Color( 0, 255, 0 ) )
			if self:GetXDE_Load() > CurTime() or self:GetXDE_Launch() > CurTime() then col = Color( 255, 255, 0 ) end
			halo.Add( { self }, col, 2, 2, 2 )
			AddWorldTip( self:EntIndex(), self:GetOverlayText(), 0.5, self:WorldSpaceCenter(), self )
		end
	else
		if self.XDE_Move and !self:GetXDE_Detach() then
			if ( self.XDE_Up and self:GetXDE_AG() <= -16 ) or ( !self.XDE_Up and self:GetXDE_AG() >= 16 ) then
				self:EmitSound( "Metal_Barrel.ImpactSoft" )
				if self.XDE_Snd then self.XDE_Snd:Stop()  self.XDE_Snd = nil end
				self.XDE_Move = false
				self.XDE_Up = !self.XDE_Up
			else
				self:NextThink( CurTime() +0.01 )
				self:SetXDE_AG( math.Clamp( self:GetXDE_AG() +( self.XDE_Up and -0.1 or 0.1 ), -16, 16 ) )
				local pp, aa = LocalToWorld( Vector( 0, 0, 0 ), Angle( 0, 0, self:GetXDE_AG() ), self.XDE_Base:GetPos(), self.XDE_Base:GetAngles() )
				self:SetAngles( aa )
			end
		elseif self:GetXDE_Launch() > CurTime() then
			local per = 1 -math.Clamp( ( self:GetXDE_Launch() -CurTime() )/3, 0, 1 )
			local ef = EffectData()
			ef:SetOrigin( self:GetPos() -self:GetRight()*35 -self:GetForward() +self:GetUp()*12.5 )
			ef:SetNormal( self:GetUp() )
			ef:SetMagnitude( 2 )
			ef:SetScale( 0.1 )
			ef:SetRadius( 1 )
			util.Effect( "ElectricSpark", ef )
		elseif self:GetXDE_Launch() > 0 then
			if WireLib then
				WireLib.TriggerOutput(self, "OnFire", 1)
				timer.Simple(0.1,function()
					if !IsValid(self) then return end
					WireLib.TriggerOutput(self, "OnFire", 0)
				end)
			end
			
			if self.XDE_Sn2 then self.XDE_Sn2:Stop()  self.XDE_Sn2 = nil end
			if self.XDE_Sn2 then self.XDE_Sn2:Stop()  self.XDE_Sn2 = nil end
			local pos = self:GetPos() +self:GetRight()*48
			local ef = EffectData()
			ef:SetOrigin( pos )
			ef:SetNormal( self:GetRight() )
			util.Effect( "xdeshe_cannon", ef )
			util.ScreenShake( pos, 5, 5, 1, 256 )
			local force = ents.Create( "env_physexplosion" )
			force:SetPos( pos )
			force:SetKeyValue( "SpawnFlags", 1 +2 )
			force:SetKeyValue( "magnitude", 48 )
			force:SetKeyValue( "radius", 128 )
			force:Spawn()
			force:Activate()
			force:Fire( "Explode" )
			local bal = ents.Create( "sent_she_cannonball" )
			bal:SetPos( pos ) bal:SetAngles( VectorRand():GetNormalized():Angle() )
			bal:Spawn() bal:Activate() bal:SetXDE_EF( CurTime() +5 )
			bal:SetXDE_OW( self:GetXDE_OW() ) bal:SetXDE_Type( self:GetXDE_Type() ) bal:SetXDE_FR( true )
			bal:GetPhysicsObject():AddVelocity( self:GetRight()*4096 +VectorRand():GetNormalized()*math.Rand( 0, 16 ) )
			bal:GetPhysicsObject():SetMass( 1000 ) bal:SetTrigger( true ) xdeshe_NoTool( bal )
			self:SetXDE_Launch( 0 ) self:SetXDE_Type( -1 ) self:SetXDE_OW( nil ) self:SetColor( Color( 255, 255, 255 ) )
			if bal:GetXDE_Type() == 1 or bal:GetXDE_Type() == 4 or bal:GetXDE_Type() == 5 then bal:SetRenderMode( RENDERMODE_NONE ) end
		end
	end
	return true
end
function ENT:Draw() self:DrawModel() end
if CLIENT then local nam = "xdeshe_cannon"
	local EFFECT = {}
	function EFFECT:Init( data )
        local pos = data:GetOrigin()
		local nor = data:GetNormal()
		self.Emitter = ParticleEmitter( pos )
		self:SetRenderBounds( -Vector( 8192, 8192, 8192 ), Vector( 8192, 8192, 8192 ) )
		sound.Play( "xdeshe.CannonFire", pos )
		for i=1, math.random( 12, 16 ) do
			local particle = self.Emitter:Add( "effects/fire_cloud1", pos )
			if particle then
				particle:SetVelocity( VectorRand():GetNormalized()*48 +nor*math.random( 12, 24 ) )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 0.15, 0.3 ) )
				particle:SetStartAlpha( 255 )
				particle:SetEndAlpha( 0 )
                local Siz = math.Rand( 18, 24 )
				particle:SetStartSize( Siz/2 )
				particle:SetEndSize( Siz )
				particle:SetRoll( math.random( 0, 360 ) )
				particle:SetRollDelta( math.Rand( -1, 1 ) )
				particle:SetColor( 255, 255, 255 )
				particle:SetAirResistance( 32 )
				particle:SetCollide( true )
				particle:SetBounce( math.Rand( 0.5, 1 ) )
			end
		end
		for i=1, math.random( 16, 24 ) do
			local particle = self.Emitter:Add( "effects/fire_cloud1", pos )
			if particle then
				particle:SetVelocity( VectorRand():GetNormalized()*36 +nor*math.random( 72, 128 ) )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 0.2, 0.4 ) )
				particle:SetStartAlpha( 255 )
				particle:SetEndAlpha( 0 )
                local Siz = math.Rand( 36, 48 )
				particle:SetStartSize( Siz/2 )
				particle:SetEndSize( 0 )
				particle:SetStartLength( Siz )
				particle:SetEndLength( Siz )
				particle:SetRoll( math.random( 0, 360 ) )
				particle:SetColor( 255, 255, 255 )
				particle:SetAirResistance( 32 )
				particle:SetGravity( Vector( 0, 0, -32 ) )
				particle:SetCollide( true )
				particle:SetBounce( math.Rand( 0.5, 1 ) )
			end
		end
		for i=1, math.random( 12, 16 ) do
			local particle = self.Emitter:Add( "particle/particle_smokegrenade1", pos +VectorRand():GetNormalized()*math.Rand( 0, 32 ) )
			if particle then
				particle:SetVelocity( VectorRand():GetNormalized()*16 +nor*math.random( -36, 36 ) )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 4, 10 ) )
				particle:SetStartAlpha( 128 )
				particle:SetEndAlpha( 0 )
                local Siz = math.Rand( 36, 48 )
				particle:SetStartSize( Siz/2 )
				particle:SetEndSize( Siz )
				particle:SetRoll( math.random( 0, 360 ) )
				local col = math.random( 16, 64 )
				particle:SetColor( col, col, col )
				particle:SetAirResistance( 32 )
				particle:SetGravity( Vector( 0, 0, math.Rand( 0, 4 ) ) )
				particle:SetCollide( true )
				particle:SetBounce( math.Rand( 0.5, 1 ) )
			end
		end
		for i=1, math.random( 16, 24 ) do
			local particle = self.Emitter:Add( "effects/spark", pos )
			if particle then
				particle:SetVelocity( VectorRand():GetNormalized()*32 +nor*math.random( 32, 128 ) )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 0.5, 1 ) )
				particle:SetStartAlpha( 255 )
				particle:SetEndAlpha( 0 )
                local Siz = math.Rand( 6, 12 )
				particle:SetStartSize( Siz/2 )
				particle:SetEndSize( 0 )
				particle:SetStartLength( Siz )
				particle:SetEndLength( Siz )
				particle:SetRoll( math.random( 0, 360 ) )
				particle:SetColor( 255, 155, 0 )
				particle:SetAirResistance( 32 )
				particle:SetGravity( Vector( 0, 0, -128 ) )
				particle:SetCollide( true )
				particle:SetBounce( math.Rand( 0.5, 1 ) )
			end
		end
		local dlight = DynamicLight( 0 )
		if dlight then
			dlight.pos = pos
			dlight.r = 255
			dlight.g = 155
			dlight.b = 0
			dlight.brightness = 4
			dlight.decay = 1000
			dlight.size = 256
			dlight.dietime = CurTime() +1
		end
	end
	function EFFECT:Think() return false end
	function EFFECT:Render() end
	effects.Register( EFFECT, nam )
end
