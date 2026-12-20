-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_potion.lua
local pots = {
	[ "models/xdeedited/flask_tube.mdl" ] = { 1, 2, 1 },
	[ "models/xdeedited/flask_erlenmeyer.mdl" ] = { 0, 1, 2 },
	[ "models/xdeedited/flask_vial.mdl" ] = { 2, 0, 3 },
	[ "models/xdeedited/flask_florence.mdl" ] = { 2, 0, 4 },
	[ "models/xdeedited/flask_tub.mdl" ] = { 2, 0, 5 },
	[ "models/xdeedited/flask_bottle.mdl" ] = { 2, 0, 6 }
}

AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.sent_potion"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= false
ENT.AdminOnly 		= true
ENT.Base 			= "base_gmodentity"
ENT.PartLiquid      = 0
ENT.PartCork        = 0
ENT.XDE_NextUse 	= 0
ENT.XDE_Lerp1 		= 0
ENT.XDE_Thrown 		= false
ENT.XDE_Killed 		= false
ENT.XDE_NextEmit 	= 0

function ENT:SetupDataTables()
	self:NetworkVar( "Int", 0, "XDE_AM" )
	self:NetworkVar( "Bool", 0, "XDE_CL" )
	if !SERVER then return end
	self:NetworkVarNotify( "XDE_AM", function( self, name, old, new )
		if old == new then return end
		self:SetSubMaterial( self.PartLiquid, new > 0 and "" or "debug/debugmrmfullbright2" )
		self:SetSubMaterial( self.PartCork, self:GetXDE_CL() and "" or "debug/debugmrmfullbright2" )
	end )
	self:NetworkVarNotify( "XDE_CL", function( self, name, old, new )
		if old == new then return end
		self:SetSubMaterial( self.PartLiquid, self:GetXDE_AM() > 0 and "" or "debug/debugmrmfullbright2" )
		self:SetSubMaterial( self.PartCork, new and "" or "debug/debugmrmfullbright2" )
	end )
end
function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos +tr.HitNormal )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw, 0 ) )
	ent:Spawn()
	ent:Activate()
	xdeshe_HelperNote( ply, "sent_potion", { "#xdeshe.Potion" } )

	return ent
end
function ENT:Initialize()
	if CLIENT then return end local dat = {}
	if self:GetModel() == "models/error.mdl" then
		for k, v in RandomPairs( pots ) do
			self:SetModel( k )
			dat = v  break
		end
		self.PartLiquid = dat[ 1 ]
		self.PartCork = dat[ 2 ]
		self:SetXDE_AM( dat[ 3 ] )
		self:SetXDE_CL( true )
		local col = HSVToColor( CurTime()*100%360, 1, 1 )
		self:SetColor( col )
	end
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetUseType( SIMPLE_USE )
	self:SetCollisionGroup( COLLISION_GROUP_WEAPON )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
	self:GetPhysicsObject():SetMass( 10 )
	self:SetTrigger( true )
	self:GetPhysicsObject():SetDamping( 1, 10 )
	self:SetMaxHealth( 5 )
	self:SetHealth( self:GetMaxHealth() )
	if IsValid( self:GetPhysicsObject() ) then self:PhysWake() end
end
function ENT:RefreshData()
	self.XDE_NextUse = 0
	self.XDE_Thrown = false
	self.XDE_Killed = false
end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
function ENT:Think()
	self:NextThink( CurTime() +0.1 )
	if CLIENT then
		local ply = LocalPlayer()  if !IsValid( ply ) or !ply:Alive() then return end
		if self:BeingLookedAtByLocalPlayer() then
			halo.Add( { self }, self:GetXDE_AM() > 0 and self:GetColor() or Color( 255, 255, 255 ), 2, 2, 2 )
		end
	end
	return true
end
function ENT:Use( act )
	if self.XDE_NextUse > CurTime() then return end self.XDE_NextUse = CurTime() +0.2
	if self.XDE_Thrown or !act:IsPlayer() or !act:Alive() then return end
    if act:KeyDown( IN_SPEED ) then
		self:SetXDE_CL( !self:GetXDE_CL() )
        self:EmitSound( "Weapon_Shotgun.Empty" )
        self:SetSubMaterial( self.PartCork, self:GetXDE_CL() and "" or "debug/debugmrmfullbright2" )
        return
    end
	if self:GetXDE_CL() or self:GetXDE_AM() <= 0 then
		if !self:IsPlayerHolding() and !constraint.FindConstraint( self, "Weld" ) and IsValid(self:GetPhysicsObject()) and self:GetPhysicsObject():IsMotionEnabled() then
			act:PickupObject( self )
		end
	elseif !self:GetXDE_CL() and ( !act.XDE_Cool or act.XDE_Cool <= CurTime() ) then
		act.XDE_Cool = CurTime() +0.5
		act:EmitSound( "xdegd.Drink" )
		act:ViewPunch( Angle( 1, 0, 0 ) )
		act:ScreenFade( SCREENFADE.IN, Color( self:GetColor().r, self:GetColor().g, self:GetColor().b, 32 ), 1, 0 )
		self:SetXDE_AM( self:GetXDE_AM() -1 )
		if IsValid(self:GetPhysicsObject()) then
			self:GetPhysicsObject():AddVelocity( VectorRand():GetNormalized()*16 +Vector( 0, 0, 32 ) )
		end
		xdeshe_DoGesture( act, ACT_HL2MP_GESTURE_RANGE_ATTACK_PHYSGUN )
		XDEBottleHeal( act, 75 )
	end
end
function ENT:OnTakeDamage( dmg )
	self:TakePhysicsDamage( dmg )
	if !self.XDE_Killed and dmg:GetDamage() > 0 and !dmg:IsDamageType( DMG_POISON ) then
		self:SetHealth( math.max( 0, self:Health() -dmg:GetDamage() ) )
		if self:Health() <= 0 then self:SetPhysicsAttacker( dmg:GetAttacker() )
			self.XDE_Thrown = true
			self:BottleBreak( self:GetPos(), Vector( 0, 0, 1 ), Entity( 0 ) )
		end
	end
end
function ENT:PhysicsCollide( dat, phy )
	self:BottleBreak( dat.HitPos +dat.HitNormal, dat.HitNormal, dat.HitEntity )
	if dat.Speed >= 60 and dat.DeltaTime > 0.2 then
		self:EmitSound( dat.Speed >= 300 and "GlassBottle.ImpactHard" or "GlassBottle.ImpactSoft" )
	end
end
function ENT:Touch( ent )
	if !IsValid(self:GetPhysicsObject()) then return end
	self:BottleBreak( self:GetPos(), -self:GetPhysicsObject():GetVelocity():GetNormalized(), ent )
end
function ENT:BottleBreak( pos, dir, ent )
	if !self.XDE_Thrown or self.XDE_Killed then return end self.XDE_Killed = true
	
	-- Скрываем энтити, но оставляем жить 2 секунды. Это гарантирует, что C++ и Ironclad
	-- не получат NULL во время работы таймеров урона.
	self:SetNoDraw( true )
	self:SetSolid( SOLID_NONE )
	if IsValid(self:GetPhysicsObject()) then
		self:GetPhysicsObject():EnableCollisions( false )
		self:GetPhysicsObject():EnableMotion( false )
	end
	SafeRemoveEntityDelayed( self, 2 )

	if IsValid( ent ) and !ent:IsWorld() then
		local dmg = DamageInfo()
		if IsValid(self:GetPhysicsObject()) then
			dmg:SetDamage( math.min( 1024, math.ceil( self:GetPhysicsObject():GetVelocity():Length()/64 ) ) )
		else
			dmg:SetDamage( 10 )
		end
		local att = self:GetPhysicsAttacker()
		dmg:SetAttacker( IsValid( att ) and att or self )
		dmg:SetInflictor( self )
		dmg:SetDamageType( DMG_CLUB )
		dmg:SetDamageForce( -dir*2048 )
		dmg:SetDamagePosition( pos )
		ent:TakeDamageInfo( dmg )
	end
	
	local vel = ( self:GetXDE_AM() > 0 and Vector( self:GetColor().r, self:GetColor().g, self:GetColor().b ) or Vector( -1, -1, -1 ) )
	xdeshe_BroadEffect( "xdeshe_flaskbreak", { Origin = pos, Normal = dir, Start = vel, Scale = self:GetXDE_AM(), Radius = 1 } )
	
	if self:GetXDE_AM() <= 0 then return end local pp, am = self:GetPos(), self:GetXDE_AM()
	for i=1, 15 do
		timer.Simple( 0.1*i, function()
			if not IsValid( self ) then return end -- Экстренная защита таймера
			local dmg = DamageInfo()
			dmg:SetDamage( math.ceil( am*10/i ) )
			local at = self:GetPhysicsAttacker()
			dmg:SetAttacker( IsValid( at ) and at or self )
			dmg:SetInflictor( self )
			dmg:SetDamageType( bit.bor( DMG_POISON, DMG_BURN, DMG_ALWAYSGIB ) )
			util.BlastDamageInfo( dmg, pp, 32*am )
		end )
	end
end
function XDEBottleHeal( ent, amo )
	if !SERVER or not IsValid( ent ) or ( not ent:IsPlayer() and not ent:IsNPC() ) or ent:Health() <= 0 then return end
	if not isnumber( ent.XDE_Heal ) then ent.XDE_Heal = amo else ent.XDE_Heal = ent.XDE_Heal +amo end
	local tname = "["..ent:EntIndex().."]xdeshe_heal"
	timer.Create( tname, 0.05, 0, function()
		if not IsValid( ent ) then
			timer.Remove( tname )
			return
		end
		
		local arm = ( not ent:IsPlayer() or ent:Armor() >= ent:GetMaxArmor()*2 )
		if ent:Health() <= 0 or ent.XDE_Heal <= 0 or ( ent:Health() >= ent:GetMaxHealth()*2 and arm ) then
			timer.Remove( tname )
			return
		end
		ent:SetHealth( math.min( ent:GetMaxHealth()*2, ent:Health() +1 ) )
		if ent:IsPlayer() then ent:SetArmor( math.min( ent:GetMaxArmor()*2, ent:Armor() +1 ) ) end
		ent.XDE_Heal = ent.XDE_Heal -1
	end )
end
function ENT:OnRemove() if self.Emitter then self.Emitter:Finish() end end
if SERVER then return end
function ENT:Draw()
	self:DrawModel()
	local ply = LocalPlayer()
	local maax = pots[ self:GetModel() ] and pots[ self:GetModel() ][ 3 ] or 1
	self.XDE_Lerp1 = math.min( Lerp( 0.1, self.XDE_Lerp1, self:GetXDE_AM()/maax ), 1 )
	if self.XDE_Lerp1 <= 0.1 and self:GetXDE_AM() <= 0 then self.XDE_Lerp1 = 0 end
	if !IsValid( ply ) or !ply:Alive() or ply:GetPos():DistToSqr( self:GetPos() ) > 256^2 then return end
	if self:BeingLookedAtByLocalPlayer() and self:GetXDE_AM() > 0 then
		local p1, a1 = self:GetPos(), self:GetAngles()
		local yy = ( self:GetPos() -LocalPlayer():EyePos() ):Angle().yaw
		local p2, a2 = LocalToWorld( Vector( 0, 0, 10 ), Angle( 0, 0, 0 ), p1, a1 )
		cam.Start3D2D( self:GetPos() +Vector( 0, 0, 8 ), Angle( 0, -90 +yy, 90 ), 0.01 )
			draw.RoundedBox( 0, -400, 0, 800, 200, Color( 0, 0, 0, 128 ) )
			draw.RoundedBox( 0, -400, 0, 800*self.XDE_Lerp1, 200, self:GetColor() )
			surface.SetDrawColor( 0, 0, 0 )
			surface.DrawOutlinedRect( -400, 0, 800, 200, 20 )
			surface.SetDrawColor( 255, 255, 255 )
			surface.DrawOutlinedRect( -400, 0, 800, 200, 10 )
			draw.SimpleTextOutlined( self:GetXDE_AM().." / "..maax, "xdeshe_Font7", 0, 100,
			Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 10, Color( 64, 64, 64 ) )
		cam.End3D2D()
	end
	if !self:GetXDE_CL() and self:GetXDE_AM() > 0 then
		if !self.Emitter then
			self.Emitter = ParticleEmitter( self:GetPos() )
		elseif self.XDE_NextEmit <= CurTime() then
			self.XDE_NextEmit = CurTime() +0.2
			self.Emitter:SetPos( self:WorldSpaceCenter() )
			local particle = self.Emitter:Add( "xdeedited/bubble2", self:GetPos() +self:GetUp()*( self:OBBMaxs().z*0.5 ) )
			if particle then
				particle:SetVelocity( self:GetUp()*math.Rand( 4, 8 ) +VectorRand():GetNormalized()*4 )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 1, 2 ) )
				particle:SetStartAlpha( 200 )
				particle:SetEndAlpha( 0 )
                local Siz = math.Rand( 1, 3 )
				particle:SetStartSize( Siz/4 )
				particle:SetEndSize( Siz )
				particle:SetRoll( math.random( 0, 360 ) )
				particle:SetGravity( Vector( 0, 0, 25 ) )
				particle:SetColor( self:GetColor().r, self:GetColor().g, self:GetColor().b )
				particle:SetAirResistance( 100 )
			end
		end
	end
end
if true then local nam = "xdeshe_flaskbreak"
	local EFFECT = {}
	function EFFECT:Init( data )
        local pos = data:GetOrigin()
		local rad = data:GetRadius()
		self.Emitter = ParticleEmitter( pos )
        self.NextEmit = 0
		self:SetRenderBoundsWS( pos -Vector( 128, 128, 128 ), pos +Vector( 128, 128, 128 ) )
		if rad != 2 then sound.Play( "Glass.Break", pos ) end
		for i=1, math.random( 8, 12 ) do
            local pp = ( pos -data:GetNormal()*8 )
			local particle = self.Emitter:Add( "xdeedited/shine1", pp )
			if particle then
				particle:SetVelocity( VectorRand():GetNormalized()*128 +data:GetNormal()*math.random( 128, 256 ) )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 1, 3 ) )
				particle:SetStartAlpha( 255 )
				particle:SetEndAlpha( 0 )
                local Siz = math.Rand( 2, 4 )
				particle:SetStartSize( Siz )
				particle:SetEndSize( Siz )
				particle:SetRoll( math.random( 0, 360 ) )
				particle:SetRollDelta( math.Rand( -1, 1 ) )
				particle:SetColor( 255, 255, 255 )
				particle:SetGravity( Vector( 0, 0, -400 ) )
				particle:SetAirResistance( 50 )
				particle:SetCollide( true )
				particle:SetBounce( math.Rand( 0.5, 1 ) )
			end
		end
		for i=1, rad == 2 and 0 or math.random( 4, 6 ) do
            local pp = ( pos +VectorRand():GetNormalized()*5 -data:GetNormal()*5 )
			local particle = self.Emitter:Add( "xdeedited/cartoon_fuse2", pp )
			if particle then
				particle:SetVelocity( VectorRand():GetNormalized()*30 )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 0.4, 0.8 ) )
				particle:SetStartAlpha( 155 )
				particle:SetEndAlpha( 0 )
                local Siz = math.Rand( 6, 8 )
				particle:SetStartSize( Siz )
				particle:SetEndSize( Siz*2 )
				particle:SetRoll( math.random( 0, 360 ) )
				particle:SetRollDelta( math.Rand( -3, 3 ) )
				particle:SetColor( 255, 255, 255 )
				particle:SetGravity( Vector( 0, 0, 0 ) )
				particle:SetAirResistance( 100 )
				particle:SetCollide( false )
				particle:SetBounce( 0 )
			end
		end
        if data:GetStart() == Vector( -1, -1, -1 ) then return end
        local sca = data:GetScale()
        if rad == 1 then sound.Play( "Physics.WaterSplash", data:GetOrigin() +data:GetNormal() ) end
		for i=1, math.random( 26, 32 ) do
            local pp = ( pos +VectorRand():GetNormalized()*8 )
			local particle = self.Emitter:Add( "particle/smokestack", pp )
			if particle then
				particle:SetVelocity( VectorRand():GetNormalized()*math.Rand( 64, 192 )*sca/3 -data:GetNormal()*32*sca/3 )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( rad == 2 and math.Rand( 9, 12 ) or math.Rand( 1.5, 3 ) )
				particle:SetStartAlpha( 64 )
				particle:SetEndAlpha( 0 )
                local Siz = math.Rand( 16, 28 )*sca/3
				particle:SetStartSize( Siz )
				particle:SetEndSize( Siz*3 )
                local col = Color( math.Clamp( data:GetStart().x, 0, 255 ), math.Clamp( data:GetStart().y, 0, 255 ), math.Clamp( data:GetStart().z, 0, 255 ) )
				particle:SetColor( col.r, col.g, col.b )
				particle:SetGravity( VectorRand():GetNormalized()*math.Rand( 0, 16 ) )
				particle:SetAirResistance( 100 )
				particle:SetRollDelta( math.Rand( -1, 1 ) )
				particle:SetCollide( false )
				particle:SetRoll( math.random( 0, 360 ) )
			end
		end
		for i=1, rad == 2 and 0 or math.ceil( math.random( 32, 48 )*sca/3 ) do
			local particle = self.Emitter:Add( "xdeedited/bubble2", pos )
			particle:SetVelocity( VectorRand():GetNormalized()*math.random( 32, 128 )*sca/3 )
			particle:SetColor( 255, 255, 155 )
			particle:SetDieTime( math.Rand( 1, 3 ) )
			particle:SetStartAlpha( 192 )
			particle:SetEndAlpha( 0 )
			particle:SetStartSize( math.Rand( 3, 6 )*sca/3 )
			particle:SetEndSize( 0 )
			particle:SetRoll( math.Rand( 0, 360 ) )
			particle:SetAirResistance( 64 )
			local col = Color( math.Clamp( data:GetStart().x, 0, 255 ), math.Clamp( data:GetStart().y, 0, 255 ), math.Clamp( data:GetStart().z, 0, 255 ) )
			particle:SetColor( col.r, col.g, col.b )
			particle:SetThinkFunction( function( particle )
				particle:SetGravity( VectorRand():GetNormalized()*128 +Vector( 0, 0, 16 ) )
				particle:SetNextThink( CurTime() +0.1 )
			end ) particle:SetNextThink( CurTime() +0.1 )
		end
		self.Emitter:Finish()
	end
	function EFFECT:Think() return false end
	function EFFECT:Render() end
	effects.Register( EFFECT, nam )
end
