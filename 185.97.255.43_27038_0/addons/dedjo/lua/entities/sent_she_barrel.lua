-- oink.industries
-- lua source: addons/dedjo/lua/entities/sent_she_barrel.lua
if CLIENT then
	killicon.AddFont( "sent_she_cannonball", "HL2MPTypeDeath", "9", Color( 255, 80, 0, 255 ) )
end
game.AddParticles( "particles/weapon_fx.pcf" )
PrecacheParticleSystem( "explosion_turret_break" )
sound.Add( { name = "xdeshe.CannonImpact", channel = CHAN_STATIC, volume = 1, level = 80, pitch = { 90, 110 }, sound = ")weapons/loose_cannon_ball_impact.wav" } )
sound.Add( { name = "xdeshe.CannonExplode", channel = CHAN_STATIC, volume = 1, level = 140, pitch = { 90, 110 }, sound = ")weapons/loose_cannon_explode.wav" } )
local types = {
	[ "#xdeshe.CBall_Round" ] = 0,
	[ "#xdeshe.CBall_Buckshot" ] = 1,
	[ "#xdeshe.CBall_Explosive" ] = 2,
	[ "#xdeshe.CBall_Incendiary" ] = 3,
	[ "#xdeshe.CBall_Scatter" ] = 4,
	[ "#xdeshe.CBall_Passenger" ] = 5,
}
local keys = {
	"#xdeshe.CBall_Round",
	"#xdeshe.CBall_Buckshot",
	"#xdeshe.CBall_Explosive",
	"#xdeshe.CBall_Incendiary",
	"#xdeshe.CBall_Scatter",
	"#xdeshe.CBall_Passenger"
}

AddCSLuaFile()

ENT.PrintName 		= "#xdeshe.sent_barrel"
ENT.Category 		= "#xdeshe.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.Editable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_OPAQUE
ENT.XDE_NextUse 	= 0
ENT.XDE_Killed 		= false

function ENT:SetupDataTables()
	self:NetworkVar( "Int", 0, "XDE_Type", { KeyName = "xdetype", Edit = { title = "#xdeshe.CBall_Type", category = "#xdeshe.Configs", type = "Combo", values = types, order = 0 } } )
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
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos +tr.HitNormal )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw, 0 ) )
	ent:Spawn()
	ent:Activate()
	ent:PhysWake()
	xdeshe_HelperNote( ply, "sent_barrel", { self.PrintName, "#xdeshe.Editable" } )

	return ent
end
function ENT:Initialize()
	timer.Simple( 0, function()
		if IsValid( self ) then
			if SERVER then
				self.XDE_NextUse = 0
				self.XDE_Killed = false
			end
		end
	end )
	if CLIENT then return end
	self:SetModel( "models/hurtcules/barrel_bolted.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetUseType( SIMPLE_USE )
	
	local phys = self:GetPhysicsObject()
	if IsValid(phys) then
		phys:SetMass( 500 )
		phys:Wake()
	end
	
	self:SetMaxHealth( 200 ) self:SetHealth( self:GetMaxHealth() )
end
function ENT:RefreshData()
	if self.XDE_Killed then self:Remove() return end
	self.XDE_NextUse = 0
end
function ENT:OnDuplicated() self:RefreshData() end
function ENT:OnRestore() if SERVER then self:RefreshData() end end
function ENT:Use( act )
	if self.XDE_NextUse > CurTime() or self.XDE_Killed then return end self.XDE_NextUse = CurTime() +0.25
	if !act:IsPlayer() or !act:Alive() then return end
	if act:KeyDown( IN_SPEED ) then
		if !self:IsPlayerHolding() and !constraint.FindConstraint( self, "Weld" ) and self:GetPhysicsObject():IsMotionEnabled() then
			act:PickupObject( self )
		end
	elseif act:KeyDown( IN_RELOAD ) then
		if !self:IsPlayerHolding() and !constraint.FindConstraint( self, "Weld" ) and self:GetPhysicsObject():IsMotionEnabled() then
			self:SetPos( self:GetPos() +Vector( 0, 0, 8 ) )
			self:SetAngles( Angle( 0, self:GetAngles().yaw, 0 ) )
			self:EmitSound( "Wood_Box.ImpactSoft" )
			self:PhysWake()
		end
	elseif act:CheckLimit( "sents" ) and util.IsInWorld( self:WorldSpaceCenter() +self:GetUp()*64 ) then
		local ent = ents.Create( "sent_she_cannonball" )
		ent:SetPos( self:WorldSpaceCenter() +self:GetUp()*64 )
		ent:SetAngles( VectorRand():GetNormalized():Angle() )
		ent:Spawn() ent:Activate() act:PickupObject( ent )
		ent:SetXDE_Type( self:GetXDE_Type() )
		if self:GetXDE_Type() == 0 then self:SetColor( Color( 255, 255, 255 ) )
		elseif self:GetXDE_Type() == 1 then self:SetColor( Color( 0, 255, 0 ) )
		elseif self:GetXDE_Type() == 2 then self:SetColor( Color( 255, 0, 0 ) )
		elseif self:GetXDE_Type() == 3 then self:SetColor( Color( 255, 255, 0 ) )
		elseif self:GetXDE_Type() == 4 then self:SetColor( Color( 128, 128, 128 ) )
		elseif self:GetXDE_Type() == 5 then self:SetColor( Color( 0, 255, 255 ) ) end
		undo.Create( "Cannonball" )
		undo.AddEntity( ent )
		undo.SetPlayer(act )
		undo.Finish()
		if NADMOD then NADMOD.PlayerMakePropOwner( act, ent ) end
	end
end
function ENT:OnTakeDamage( dmg )
	self:TakePhysicsDamage( dmg )
	if !self:IsOnFire() and self:WaterLevel() < 1 and xdeshe_IsFireDmg( dmg ) then self:Ignite( 30 ) end
	if dmg:GetDamage() > 0 then
		self:SetHealth( math.max( 0, self:Health() -dmg:GetDamage() ) )
		if self:Health() <= 0 and !self.XDE_Killed then self.XDE_Killed = true
			local atk, ttt, pos = dmg:GetAttacker(), 0, self:WorldSpaceCenter()
			for i=1, math.random( 4, 6 ) do local tim = math.Rand( 0.1, 0.3 )
				ttt = ttt +tim
				timer.Simple( ttt, function()
					pos = ( IsValid( self ) and self:WorldSpaceCenter() or pos )
					local ppp = pos +VectorRand():GetNormalized()*math.random( 16, 32 )
					ParticleEffect( "explosion_turret_break", ppp, AngleRand() )
					local own = IsValid( atk ) and atk or ( IsValid( self ) and self or Entity( 0 ) )
					local exp = ents.Create( "env_explosion" )
					exp:SetPos( ppp )
					exp:SetOwner( own )
					exp:SetKeyValue( "SpawnFlags", 4 +8 +16 +32 +64 +256 +4096 )
					exp:SetKeyValue( "iMagnitude", 512 )
					exp:SetKeyValue( "iRadiusOverride", 256 )
					exp:Spawn() exp:Activate()
					exp:Fire( "Explode" )
					util.ScreenShake( ppp, 5, 5, 1, 256 )
					local force = ents.Create( "env_physexplosion" )
					force:SetPos( ppp )
					force:SetKeyValue( "SpawnFlags", 1 +2 +16 )
					force:SetKeyValue( "magnitude", 100 )
					force:SetKeyValue( "radius", 256 )
					force:Spawn()
					force:Activate()
					force:Fire( "Explode" ) SafeRemoveEntityDelayed( force, 0.1 )
					sound.Play( "xdeshe.CannonExplode", ppp )
				end )
			end
			SafeRemoveEntityDelayed( self, ttt )
		end
	end
end
function ENT:PhysicsCollide( dat, phy )
	if dat.Speed >= 60 and dat.DeltaTime > 0.2 then
		self:EmitSound( dat.Speed >= 300 and "Wood_Box.ImpactHard" or "Wood_Box.ImpactSoft" )
	end
end
function ENT:GetOverlayText()
	local txt = self.PrintName.."\n"..language.GetPhrase( "xdeshe.Type" )..": "..language.GetPhrase( keys[ self:GetXDE_Type() +1 ] )
	return txt.."\n"..language.GetPhrase( "xdeshe.WithCannon" )
end
function ENT:Think()
	self:NextThink( CurTime() +0.1 )
	if CLIENT then
		local ply = LocalPlayer()  if !IsValid( ply ) or !ply:Alive() then return end
		if self:BeingLookedAtByLocalPlayer() then
			halo.Add( { self }, self:GetColor(), 2, 2, 2 )
			AddWorldTip( self:EntIndex(), self:GetOverlayText(), 0.5, self:WorldSpaceCenter(), self )
		end
	end
	return true
end
function ENT:Draw() self:DrawModel() end
if true then
	local SENT 			= {}
	SENT.PrintName 		= "#xdeshe.CBall"
	SENT.Base 			= "base_gmodentity"
	SENT.Spawnable 		= false
	SENT.RenderGroup 	= RENDERGROUP_OPAQUE
	SENT.XDE_Used 		= false
	SENT.XDE_Trail 		= nil
	function SENT:SetupDataTables()
		self:NetworkVar( "Entity", 0, "XDE_OW" )
		self:NetworkVar( "Bool", 0, "XDE_FR" )
		self:NetworkVar( "Int", 0, "XDE_Type" )
		self:NetworkVar( "Float", 0, "XDE_EF" )
		if !SERVER then return end
		self:NetworkVarNotify( "XDE_FR", function( self, name, old, new )
			if old == new or new == false then return end
			self.XDE_Trail = util.SpriteTrail( self, 0, Color( 32, 32, 32, 192 ), false, 16, 0, 0.5, 1/8, "trails/smoke" )
			if self:GetXDE_Type() == 3 then self:Ignite( 360 ) end
		end )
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
	function SENT:Initialize()
		if !SERVER then return end
		self:SetModel( "models/props/seige/cannonball.mdl" )
		self:PhysicsInit( SOLID_VPHYSICS )
		self:SetSolid( SOLID_VPHYSICS )
		self:SetMoveType( MOVETYPE_VPHYSICS )
		self:SetUseType( SIMPLE_USE )
		self:SetCollisionGroup( COLLISION_GROUP_NONE )
		self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
		self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
		self:GetPhysicsObject():AddGameFlag( FVPHYSICS_WAS_THROWN )
		self:GetPhysicsObject():SetMass( 75 )
		self:PhysWake()
		self:SetXDE_Type( 0 ) self:SetXDE_FR( false )
		self:GetPhysicsObject():SetDamping( 0.25, 1 )
		self:UseTriggerBounds( true, 4 ) local pp = self:GetPos()
		timer.Simple( 0, function()
			if IsValid( self ) and self.GetXDE_FR and self:GetXDE_FR() then
				local dir = self:GetPhysicsObject():GetVelocity():GetNormalized()
				if self:GetXDE_Type() == 1 then
					local bullet = {}
					bullet.Num		= 36
					bullet.Src		= self:WorldSpaceCenter()
					bullet.Dir		= dir
					bullet.Spread	= Vector( 0.2, 0.2, 0 )
					bullet.Tracer	= 1
					bullet.Force	= 25
					bullet.TracerName   = "Tracer"
					bullet.HullSize = 4
					bullet.Damage	= 50
					bullet.AmmoType = "Buckshot"
					bullet.Attacker = self:GetXDE_OW()
					self:FireBullets( bullet )
					self:SetRenderMode( RENDERMODE_NONE ) self.XDE_Used = true
					self:SetXDE_EF( 0 ) self:Remove()
				elseif self:GetXDE_Type() == 4 then
					for i=1, 24 do
						local sca = ents.Create( "sent_she_cannongib" )
						sca:SetPos( pp )
						sca:SetAngles( dir:Angle() )
						sca:Spawn() sca:Activate()
						sca:SetXDE_OW( self:GetXDE_OW() )
						sca:GetPhysicsObject():AddVelocity( dir*math.Rand( 3072, 3584 ) +VectorRand():GetNormalized()*math.Rand( 0, 192 ) )
					end
					self:SetRenderMode( RENDERMODE_NONE ) self.XDE_Used = true
					self:SetXDE_EF( 0 ) self:Remove()
				elseif self:GetXDE_Type() == 5 then
					local own = self:GetXDE_OW()
					if IsValid( own ) and own:Alive() and !own:InVehicle() and own:GetPos():Distance( pp ) <= 144 then
						local seat = ents.Create( "prop_vehicle_prisoner_pod" )
						seat:SetModel( "models/nova/airboat_seat.mdl" )
						seat:SetPos( pp )
						seat:SetAngles( Angle( 0, dir:Angle().yaw -90, dir:Angle().roll ) )
						seat:SetVehicleClass( "Seat_Airboat" )
						seat:Spawn() seat:Activate()
						seat:SetKeyValue( "limitview", 0 )
						seat:SetCollisionGroup( COLLISION_GROUP_PLAYER )
						seat:GetPhysicsObject():SetMass( 200 )
						seat:PhysWake() xdeshe_NoTool( seat )
						seat:GetPhysicsObject():SetDamping( 0.1, 1 )
						seat:SetRenderMode( RENDERMODE_NONE ) seat:SetNoDraw( true )
						seat:GetPhysicsObject():AddVelocity( dir*4096 +VectorRand():GetNormalized()*math.Rand( 0, 16 ) )
						seat.XDE_Trail = util.SpriteTrail( seat, 0, Color( 32, 32, 32, 192 ), false, 4, 0, 0.5, 1/2, "trails/smoke" )
						seat.XDE_Hit = false  local timername = "["..seat:EntIndex().."]xdeplayercannon"
						seat:AddCallback( "PhysicsCollide", function( seat, data )
							if seat.XDE_Used then return end seat.XDE_Used = true
							seat:EmitSound( "Flesh.ImpactHard" ) local ent = data.HitEntity
							if IsValid( own ) then
								local dmg = DamageInfo()
								dmg:SetDamage( math.floor( data.Speed/50 ) )
								dmg:SetAttacker( IsValid( ent ) and ent or Entity( 0 ) )
								dmg:SetInflictor( Entity( 0 ) )
								dmg:SetDamageType( DMG_FALL )
								dmg:SetDamageForce( seat:GetPhysicsObject():GetVelocity()*8 )
								dmg:SetDamagePosition( data.HitPos )
								own:TakeDamageInfo( dmg )
							end
						end )
						seat:SetPhysicsAttacker( own, 120 ) SafeRemoveEntityDelayed( seat, 120 )
						own:EnterVehicle( seat ) own:SetEyeAngles( Angle( 0, 90, 0 ) )
						timer.Create( timername, 0.25, 0, function()
							if !IsValid( seat ) or seat:WaterLevel() > 0 or !IsValid( own )
							or !own:Alive() or !own:InVehicle() or own:GetVehicle() != seat or seat.XDE_Used then
								if IsValid( seat ) then seat:Remove() end timer.Remove( timername )
							end
						end )
					end
					self:SetRenderMode( RENDERMODE_NONE ) self.XDE_Used = true
					self:SetXDE_EF( 0 ) self:Remove()
				end
			end
		end )
	end
	function SENT:GetOverlayText()
		return self.PrintName.."\n"..language.GetPhrase( "xdeshe.Type" )..": "..language.GetPhrase( keys[ self:GetXDE_Type() +1 ] ).."\n"..language.GetPhrase( "xdeshe.WithCannon" )
	end
	function SENT:Use( act )
		if !IsValid( act ) or !act:IsPlayer() or self:GetXDE_FR() or self.XDE_Used then return end
		if !self:IsPlayerHolding() and !constraint.FindConstraint( self, "Weld" ) and self:GetPhysicsObject():IsMotionEnabled() then
			act:PickupObject( self )
		end
	end
	function SENT:OnTakeDamage( dmg ) self:TakePhysicsDamage( dmg ) end
	function SENT:PhysicsCollide( dat, phy )
		if dat.Speed >= 60 and dat.DeltaTime > 0.01 then
			if !( self:GetXDE_FR() and !self.XDE_Used ) then self:EmitSound( dat.Speed >= 300 and "SolidMetal.ImpactHard" or "SolidMetal.ImpactSoft" ) end
		end
		if ( self:GetXDE_FR() and !self.XDE_Used ) then self:Detonate( dat.HitEntity ) end
	end
	function SENT:StartTouch( ent )
		if IsValid( ent ) and ent:GetClass() != "sent_she_cannon" then self:Detonate( ent ) end
	end
	function SENT:Detonate( ent )
		if CLIENT or !self:GetXDE_FR() or self:GetRenderMode() == RENDERMODE_NONE then return end
		if self:GetXDE_Type() == 1 or self:GetXDE_Type() == 4 or self:GetXDE_Type() == 5 then return end
		if IsValid( ent ) then
			local dmg = DamageInfo()
			dmg:SetDamage( math.ceil( self:GetPhysicsObject():GetVelocity():Length()*( ( self:GetXDE_Type() == 0 and !self.XDE_Used ) and 1 or 0.2 ) ) )
			dmg:SetAttacker( IsValid( self:GetXDE_OW() ) and self:GetXDE_OW() or self )
			dmg:SetInflictor( self )
			dmg:SetDamageType( DMG_CRUSH )
			dmg:SetDamageForce( self:GetPhysicsObject():GetVelocity()*16 )
			dmg:SetDamagePosition( self:GetPos() )
			ent:TakeDamageInfo( dmg )
			self:EmitSound( "xdeshe.CannonImpact" )
		end
		if self.XDE_Used then return end
		self:GetPhysicsObject():SetDamping( 1, 1 )
		if self:GetXDE_Type() == 0 then
			local ef = EffectData()
			ef:SetOrigin( self:WorldSpaceCenter() )
			ef:SetNormal( -self:GetPhysicsObject():GetVelocity():GetNormalized() )
			ef:SetMagnitude( 2 )
			ef:SetScale( 8 )
			ef:SetRadius( 8 )
			util.Effect( "ElectricSpark", ef )
			util.ScreenShake( self:WorldSpaceCenter(), 5, 5, 1, 256 )
			for i=1, 2 do
				local force = ents.Create( "env_physexplosion" )
				force:SetPos( self:WorldSpaceCenter() )
				force:SetKeyValue( "SpawnFlags", 1 +2 +16 )
				force:SetKeyValue( "magnitude", 100 )
				force:SetKeyValue( "radius", 128 )
				force:Spawn()
				force:Activate()
				force:Fire( "Explode" )
			end
		elseif self:GetXDE_Type() == 2 then
			ParticleEffect( "explosion_turret_break", self:GetPos(), self:GetAngles() )
			for i=1, 2 do
				local exp = ents.Create( "env_explosion" )
				exp:SetPos( self:WorldSpaceCenter() )
				exp:SetOwner( self:GetXDE_OW() )
				exp:SetKeyValue( "SpawnFlags", 4 +8 +32 +64 +256 +4096 )
				exp:SetKeyValue( "iMagnitude", 2048 )
				exp:SetKeyValue( "iRadiusOverride", 256 )
				exp:Spawn() exp:Activate()
				exp:Fire( "Explode" )
			end
			util.ScreenShake( self:WorldSpaceCenter(), 10, 10, 1, 256 )
			local force = ents.Create( "env_physexplosion" )
			force:SetPos( self:WorldSpaceCenter() )
			force:SetKeyValue( "SpawnFlags", 1 +2 +16 )
			force:SetKeyValue( "magnitude", 100 )
			force:SetKeyValue( "radius", 256 )
			force:Spawn()
			force:Activate()
			force:Fire( "Explode" )
			self:EmitSound( "xdeshe.CannonExplode" )
		elseif self:GetXDE_Type() == 3 then
			local ef = EffectData()
			ef:SetOrigin( self:WorldSpaceCenter() )
			ef:SetNormal( -self:GetPhysicsObject():GetVelocity():GetNormalized() )
			ef:SetMagnitude( 1 )
			ef:SetScale( 1 )
			ef:SetRadius( 1 )
			util.Effect( "HelicopterMegaBomb", ef )
			local dmg = DamageInfo()
			dmg:SetDamage( 256 )
			dmg:SetAttacker( IsValid( self:GetXDE_OW() ) and self:GetXDE_OW() or self )
			dmg:SetInflictor( self )
			dmg:SetDamageType( DMG_BURN )
			util.BlastDamageInfo( dmg, self:WorldSpaceCenter(), 256 )
			util.ScreenShake( self:WorldSpaceCenter(), 5, 5, 1, 256 )
			local pos = self:WorldSpaceCenter()
			timer.Simple( 0, function()
				for i=1, math.random( 12, 16 ) do
					local rand = VectorRand():GetNormal()
					rand = Vector( rand.x, rand.y, math.abs( rand.z )*math.Rand( 1, 2 ) )
					local gas = ents.Create( "sent_she_gas" )
					gas:SetPos( pos )
					gas:SetAngles( rand:Angle() )
					gas:SetOwner( IsValid( self:GetXDE_OW() ) and self:GetXDE_OW() or self )
					gas:Spawn()
					gas:Activate()
					gas:GetPhysicsObject():SetVelocity( rand*math.random( 128, 384 ) )
					SafeRemoveEntityDelayed( gas, 15 )
					gas:Ignite( 360 )
				end
			end )
			self:EmitSound( "coast.gaspump_ignite" )
		end
		timer.Simple( self:GetXDE_Type() == 0 and 1 or 0.01, function() if IsValid( self ) then
			self:SetMoveType( MOVETYPE_NONE )
			self:SetRenderMode( RENDERMODE_NONE )
			self:SetNotSolid( true )
		end end )
		if self:GetXDE_Type() != 0 then self:DrawShadow( false ) end
		SafeRemoveEntityDelayed( self, 1 )
		self:SetXDE_EF( 0 )  self.XDE_Used = true
	end
	if CLIENT then
		function SENT:Think()
			if self:BeingLookedAtByLocalPlayer() and !self:GetXDE_FR() then
				halo.Add( { self }, self:GetColor(), 2, 2, 2 )
				AddWorldTip( self:EntIndex(), self:GetOverlayText(), 0.5, self:WorldSpaceCenter(), self )
			end
			self:NextThink( CurTime() +0.1 )
			return true
		end
		function SENT:Draw() self:DrawModel() end
	end
	scripted_ents.Register( SENT, "sent_she_cannonball" )
end
if true then
	local SENT 			= {}
	SENT.PrintName 		= "#xdeshe.CBall"
	SENT.Base 			= "base_gmodentity"
	SENT.Spawnable 		= false
	SENT.RenderGroup 	= RENDERGROUP_OPAQUE
	SENT.XDE_Used 		= false
	SENT.XDE_Trail 		= nil
	function SENT:SetupDataTables()
		self:NetworkVar( "Entity", 0, "XDE_OW" )
	end
	function SENT:Initialize()
		if !SERVER then return end
		self:SetModel( "models/bullets/w_pbullet1.mdl" )
		self:PhysicsInit( SOLID_VPHYSICS )
		self:SetSolid( SOLID_VPHYSICS )
		self:SetMoveType( MOVETYPE_VPHYSICS )
		self:SetUseType( SIMPLE_USE )
		self:SetCollisionGroup( COLLISION_GROUP_DEBRIS_TRIGGER )
		self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
		self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
		self:GetPhysicsObject():AddGameFlag( FVPHYSICS_WAS_THROWN )
		self:GetPhysicsObject():SetMass( 25 )
		self:PhysWake() xdeshe_NoTool( self )
		self:GetPhysicsObject():SetDamping( 0.1, 1 )
		self:SetTrigger( true ) self:UseTriggerBounds( true, 4 )
		self.XDE_Trail = util.SpriteTrail( self, 0, Color( 32, 32, 32, 192 ), false, 4, 0, 0.5, 1/2, "trails/smoke" )
	end
	function SENT:PhysicsCollide( dat, phy )
		self:Detonate( dat.HitEntity )
	end
	function SENT:StartTouch( ent )
		if IsValid( ent ) and ent:GetClass() != "sent_she_cannon" and ent:GetClass() != "sent_she_cannongib" and ent:GetClass() != "sent_she_cannoninf" then
			self:Detonate( ent )
		end
	end
	if CLIENT then
		function SENT:Draw() self:DrawModel() end
	end
	function SENT:Detonate( ent )
		if CLIENT or self:GetRenderMode() == RENDERMODE_NONE or self.XDE_Used then return end
		if IsValid( ent ) then
			local dmg = DamageInfo()
			dmg:SetDamage( self:GetPhysicsObject():GetVelocity():Length()*0.1 )
			dmg:SetAttacker( IsValid( self:GetXDE_OW() ) and self:GetXDE_OW() or self )
			dmg:SetInflictor( self )
			dmg:SetDamageType( DMG_CRUSH )
			dmg:SetDamageForce( self:GetPhysicsObject():GetVelocity()*16 )
			dmg:SetDamagePosition( self:GetPos() )
			ent:TakeDamageInfo( dmg )
		end
		self:GetPhysicsObject():SetDamping( 1, 1 )
		local ef = EffectData()
		ef:SetOrigin( self:WorldSpaceCenter() )
		ef:SetNormal( -self:GetPhysicsObject():GetVelocity():GetNormalized() )
		ef:SetMagnitude( 2 )
		ef:SetScale( 1 )
		ef:SetRadius( 1 )
		util.Effect( "ElectricSpark", ef )
		self:SetRenderMode( RENDERMODE_NONE ) self.XDE_Used = true
		timer.Simple( 0.01, function() if IsValid( self ) then
			self:SetMoveType( MOVETYPE_NONE )
			self:SetRenderMode( RENDERMODE_NONE )
			self:SetNotSolid( true )
		end end )
		SafeRemoveEntityDelayed( self, 0.5 )
		self:EmitSound( IsValid( ent ) and "Metal.SawbladeStick" or "MetalGrate.BulletImpact" )
	end
	scripted_ents.Register( SENT, "sent_she_cannongib" )
end
