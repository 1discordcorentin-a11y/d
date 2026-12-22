-- oink.industries
-- lua source: addons/pp_equipment/lua/entities/jetpack_spectre.lua
AddCSLuaFile()

DEFINE_BASECLASS( "jump_jet_base" )

ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PrintName = "Jetpack"
ENT.Category = "Projet Patate"
ENT.SlotName = "utility_pack"

if CLIENT then
	ENT.MatHeatWave		= Material( "sprites/heatwave" )
	ENT.MatFire			= Material( "effects/fire_cloud1" )

	AccessorFunc( ENT , "NextParticle" , "NextParticle" )
	AccessorFunc( ENT , "LastActive" , "LastActive" )
	AccessorFunc( ENT , "LastFlameTrace" , "LastFlameTrace" )
	AccessorFunc( ENT , "NextFlameTrace" , "NextFlameTrace" )

	ENT.MaxEffectsSize = 0.25
	ENT.MinEffectsSize = 0.1

	ENT.JetpackFireBlue = Color( 0 , 0 , 255 , 128 )
	ENT.JetpackFireWhite = Color( 255 , 255 , 255 , 128 )
	ENT.JetpackFireNone = Color( 255 , 255 , 255 , 0 )
	ENT.JetpackFireRed = Color( 255 , 128 , 128 , 255 )
else
	ENT.StandaloneApeShitAngular = Vector( 0 , 10 , 10 )
	ENT.StandaloneApeShitLinear = Vector( 0 , 0 , 0 )
	ENT.StandaloneAngular = vector_origin
	ENT.StandaloneLinear = Vector( 0 , 0 , 0 )
	ENT.ShowPickupNotice = false
end

ENT.AttachmentInfo = {
	BoneName = "ValveBiped.Bip01_Spine4",
	OffsetVec = Vector( -4.5 , -4.5 , -0.2 ),
	OffsetAng = Angle( 0 , 75 , -90 ),
}

sound.Add( {
	name = "jetpack.thruster_loop",
	channel = CHAN_ITEM,
	volume = 1.0,
	level = 75,
	sound = "^thrusters/jet02.wav"
})

local sv_gravity = GetConVar "sv_gravity"

function ENT:Initialize()
	BaseClass.Initialize( self )
	if SERVER then
		self:SetModel( "models/halo_jetpack.mdl" )
		self:InitPhysics()
		self:SetMaxHealth( 100 )
		self:SetHealth( self:GetMaxHealth() )
		self:SetInfiniteFuel( false )
		self:SetMaxFuel(100)
		self:SetFuel( self:GetMaxFuel() )
		self:SetFuelDrain(3)

		self:SetFuelRecharge(10)
		self:SetSlotName(self.SlotName)
		self:SetActive( false )
		self:SetCanStomp( false )
		self:SetDoGroundSlam( true )
		self:SetAirResistance( 2.5 )
		self:SetRemoveGravity( true )
		self:SetJetpackSpeed( 2000 )
		self:SetJetpackStrafeSpeed( 600 )
		self:SetJetpackVelocity( 1500 )
		self:SetJetpackStrafeVelocity( 1500 )
		self:SetExhaustedUntil(0)
	else
		self:SetLastActive( false )
		self:SetNextParticle( 0 )
		self:SetNextFlameTrace( 0 )
		self:SetLastFlameTrace( nil )
	end
end

function ENT:SetupDataTables()
	BaseClass.SetupDataTables( self )
	self:DefineNWVar( "Bool" , "Active" )
	self:DefineNWVar( "Bool" , "GoneApeshit" , false )
	self:DefineNWVar( "Bool" , "RemoveGravity" )
	self:DefineNWVar( "Bool" , "InfiniteFuel" , false , "Infinite Fuel" )
	self:DefineNWVar( "Bool" , "DoGroundSlam" )
	self:DefineNWVar( "Bool" , "CanStomp" , true , "Can stomp" )
	self:DefineNWVar( "Float" , "Fuel" )
	self:DefineNWVar( "Float" , "MaxFuel" )
	self:DefineNWVar( "Float" , "FuelDrain" , true , "Seconds to drain fuel" , 1 , 60 )
	self:DefineNWVar( "Float" , "FuelRecharge" , true , "Seconds to recharge the fuel" , 1 , 60 )
	self:DefineNWVar( "Float" , "AirResistance" , true , "Air Resistance" , 0 , 10 )
	self:DefineNWVar( "Float" , "GoneApeshitTime" )
	self:DefineNWVar( "Int" , "Key" )
	self:DefineNWVar( "Int" , "JetpackSpeed" , true , "Jetpack idle upward speed" , 1 , 1000 )
	self:DefineNWVar( "Int" , "JetpackStrafeSpeed" , true , "Jetpack idle side speed" , 1 , 1000 )
	self:DefineNWVar( "Int" , "JetpackVelocity" , true , "Jetpack active upward speed" , 1 , 1500 )
	self:DefineNWVar( "Int" , "JetpackStrafeVelocity" , true , "Jetpack active side speed" , 1 , 1500 )

	self:DefineNWVar( "Float", "ExhaustedUntil" )
end

function ENT:HandleFly( predicted , owner , movedata , usercmd )
	self:SetActive( self:CanFly( owner , movedata ) )
	if CLIENT and not predicted then return end
	if not self:GetGoneApeshit() then return end
	if SERVER and self:GetGoneApeshitTime() == 0 and self:GetInfiniteFuel() then
		self:SetGoneApeshitTime( CurTime() + 5 )
	end
	if SERVER and not predicted and self:GetGoneApeshit() then
		local physobj = self:GetPhysicsObject()
		if IsValid( physobj ) and physobj:IsAsleep() then physobj:Wake() end
	end
	if self:GetGoneApeshit() and self:GetGoneApeshitTime() ~= 0 and self:GetGoneApeshitTime() <= CurTime() then
		self:SetGoneApeshit( false )
		self:SetGoneApeshitTime( 0 )
	end
end

function ENT:HandleFuel( predicted )
	if not predicted and CLIENT then return end

	local exhaustedUntil = self:GetExhaustedUntil()
	if exhaustedUntil ~= 0 then
		if CurTime() < exhaustedUntil then
			self:SetFuel(0)
			return
		end
		if exhaustedUntil > 0 then
			self:SetFuel(self:GetMaxFuel())
			self:SetExhaustedUntil(0)
			return
		end
	end

	if self:GetActive() then
		local ft = predicted and FrameTime() or engine.TickInterval()

		local fueltime = self:GetFuelDrain()
		local fuelrate = self:GetMaxFuel() / ( fueltime / ft )
		if self:GetGoneApeshit() then fuelrate = fuelrate * 2 end
		if self:GetInfiniteFuel() then fuelrate = 0 end

		local newFuel = self:GetFuel() - fuelrate
		self:SetFuel(math.max(0, newFuel))

		if self:GetFuel() <= 0 and not self:GetInfiniteFuel() then

			self:SetExhaustedUntil(CurTime() + 20)
			if not self:GetGoneApeshit() then self:SetActive(false) end
		end
	else

		local ply = self:GetControllingPlayer()
		if IsValid(ply) and not ply:OnGround() then return end

		local fueltime = self:GetFuelRecharge()
		local fuel, maxFuel = self:GetFuel(), self:GetMaxFuel()
		if fuel == maxFuel and maxFuel > 0 and fueltime > 0 and not self:GetGoneApeshit() then return end
		local ft = predicted and FrameTime() or engine.TickInterval()
		local fuelrate = maxFuel / ( fueltime / ft )
		self:SetFuel(math.min(maxFuel, fuel + fuelrate))
	end

	if self:GetGoneApeshit() and not self:HasFuel() then
		self:SetGoneApeshit( false )
	end
end

function ENT:HandleLoopingSounds()
	if not self.JetpackSound then
		self.JetpackSound = CreateSound( self, "jetpack.thruster_loop" )
	end

	local isBraking = self.GetIsEmergencyBraking and self:GetIsEmergencyBraking()
	if self:GetActive() or CurTime() < self:GetLandingEffectTime() or isBraking then
		local pitch = 125
		if self:GetGoneApeshit() then pitch = 175 end
		if isBraking then pitch = 100 end
		self.JetpackSound:PlayEx( 0.5  , pitch )
	else
		self.JetpackSound:FadeOut( 0.1 )
	end
end

function ENT:HasFuel()
	return self:GetFuel() > 0 or self:GetInfiniteFuel()
end

function ENT:GetFuelFraction()
	if self:GetInfiniteFuel() then return 1 end
	if self:GetMaxFuel() <= 0 then return 0 end
	return self:GetFuel() / self:GetMaxFuel()
end

local moveData = FindMetaTable("CMoveData")
local keyDown = moveData and moveData.KeyDown
local getInfo = debug and debug.getinfo
local keyDownInfo = isfunction(keyDown) and isfunction(getInfo) and getInfo(keyDown, "S")
local defaultKeyDown = keyDownInfo and keyDownInfo.what == "C" and keyDown
local launchButtons = bit.bor(IN_JUMP, IN_DUCK, IN_SPEED)

function ENT:CanFly( owner , mv )
	if IsValid( owner ) then

		local exhaustedUntil = self:GetExhaustedUntil()
		if exhaustedUntil ~= 0 and CurTime() < exhaustedUntil then return false end

		if self:GetGoneApeshit() then
			return owner:WaterLevel() == 0 and owner:GetMoveType() == MOVETYPE_WALK and self:HasFuel()
		end
		local pressed
		if defaultKeyDown and mv.KeyDown == defaultKeyDown then
			pressed = defaultKeyDown(mv, launchButtons)
		else
			pressed = mv:KeyDown(IN_JUMP) or mv:KeyDown(IN_DUCK) or mv:KeyDown(IN_SPEED)
		end
		return pressed and not owner:OnGround() and owner:WaterLevel() == 0 and owner:GetMoveType() == MOVETYPE_WALK and owner:Alive() and self:HasFuel()
	end
	if self:GetGoneApeshit() and not PPGM.EMP.Active(self) then
		return self:WaterLevel() == 0 and self:HasFuel()
	end
	return false
end

local function thinkDropped(self)
	self:HandleFly( false )
	self:HandleFuel( false )
end

function ENT:Think()
	if SERVER and BaseClass.ThinkWithCarrier then
		return BaseClass.ThinkWithCarrier(self,BaseClass,thinkDropped)
	end
	if not self:IsCarried() then thinkDropped(self) end
	return BaseClass.Think( self )
end

function ENT:PredictedSetupMove( owner , mv , usercmd )
	self:HandleFly( true , owner , mv , usercmd )
	self:HandleFuel( true )
	if self:GetActive() then
		local vel = mv:GetVelocity()
		local frame = FrameTime()
		if mv:KeyDown( IN_JUMP ) and vel.z < self:GetJetpackSpeed() then
			vel.z = vel.z + self:GetJetpackVelocity() * frame
		elseif mv:KeyDown( IN_SPEED ) and vel.z < 0 then
			vel.z = math.Approach( vel.z , 0 , self:GetJetpackVelocity() * frame )
		end
		if self:GetCanStomp() then
			self:SetDoGroundSlam( mv:KeyDown( IN_DUCK ) )
		end
		if mv:KeyDown( IN_DUCK ) then
			vel.z = vel.z - self:GetJetpackVelocity() * frame
		end
		if vel.z == 0 then
			self:SetRemoveGravity( true )
			vel.z = vel.z + sv_gravity:GetFloat() * 0.5 * frame
		end
		if vel:Length2D() < self:GetJetpackStrafeSpeed() then
			local side, forward = mv:GetSideSpeed(), mv:GetForwardSpeed()
			if side ~= 0 or forward ~= 0 then
				local move_vel = Vector( 0, 0, 0 )
				local ang = mv:GetMoveAngles()
				ang.p = 0
				move_vel:Add( ang:Right() * side )
				move_vel:Add( ang:Forward() * forward )
				move_vel:Normalize()
				move_vel:Mul( self:GetJetpackStrafeVelocity() * frame )
				vel:Add( move_vel )
			end
		end
		if self:GetGoneApeshit() then
			local addvel = self:GetAngles():Up() * -1 * self:GetJetpackVelocity() * frame
			vel:Add( addvel )
		end
		vel.x = math.Approach( vel.x, 0, frame * self:GetAirResistance() * vel.x )
		vel.y = math.Approach( vel.y, 0, frame * self:GetAirResistance() * vel.y )
		mv:SetVelocity( vel )
		mv:SetForwardSpeed( 0 )
		mv:SetSideSpeed( 0 )
		mv:SetUpSpeed( 0 )
		mv:SetButtons( bit.band( mv:GetButtons(), bit.bnot( IN_DUCK ) ) )
	end
end

local function predictedMove(self, owner, data)
	if self:GetActive() and self:GetGoneApeshit() then owner:SetGroundEntity( NULL ) end
end

local function predictedFinishMove(self, owner, movedata)
	if self:GetActive() then
		if self:GetRemoveGravity() then
			local vel = movedata:GetVelocity()
			vel.z = vel.z + sv_gravity:GetFloat() * 0.5 * FrameTime()
			movedata:SetVelocity( vel )
			self:SetRemoveGravity( false )
		end
	end
end

ENT.PredictedMove = predictedMove
ENT.PredictedFinishMove = predictedFinishMove

function ENT:HandlePredictedMove(owner, data)
	if self.PredictedMove == predictedMove and not self:GetGoneApeshit() then return end
	return BaseClass.HandlePredictedMove(self, owner, data)
end

function ENT:HandlePredictedFinishMove(owner, movedata)
	if self.PredictedFinishMove == predictedFinishMove and (not self:GetActive() or not self:GetRemoveGravity()) then return end
	return BaseClass.HandlePredictedFinishMove(self, owner, movedata)
end

function ENT:PredictedHitGround( ply , inwater , onfloater , speed, isGroundSlam )
	if isGroundSlam then
		self:EmitPESound( "Player.FallDamage" , nil , nil , nil , nil , true )
		local fraction = self:GetJetpackStrafeVelocity() / speed
		local effect = EffectData()
		effect:SetEntity( ply )
		effect:SetOrigin( ply:WorldSpaceCenter() )
		effect:SetScale( 128 )
		util.Effect( "ThumperDust" , effect , true )
		if SERVER then
			ply:LagCompensation( true )
			if SERVER and not game.SinglePlayer() then SuppressHostEvents( ply ) end
			util.ScreenShake( self:GetPos() , 1.5 , 250 , 1 , 500 )
			if SERVER and not game.SinglePlayer() then SuppressHostEvents( NULL ) end
			ply:LagCompensation( false )
		end
		ply:AnimRestartGesture( GESTURE_SLOT_JUMP, ACT_LAND, true )
		return true
	end
end

if SERVER then
	function ENT:OnTakeDamage( dmginfo )
		if self:Health() <= 0 then return end
		self:TakePhysicsDamage( dmginfo )
		local oldhealth = self:Health()
		local newhealth = math.Clamp( self:Health() - dmginfo:GetDamage() , 0 , self:GetMaxHealth() )
		self:SetHealth( newhealth )
		if self:Health() <= 0 then
			if IsValid( self:GetControllingPlayer() ) then self:Remove( true ) end
			self:Detonate( dmginfo:GetAttacker() )
			return
		end
		if dmginfo:GetDamage() > 3 and not self:GetGoneApeshit() then
			local rand = math.random( 1 , 10 )
			if rand <= 2 then
				if IsValid( self:GetControllingPlayer() ) then self:Remove( true ) end
				self:SetGoneApeshit( true )
			end
		end
	end
	function ENT:OnAttach( ply ) self:SetDoGroundSlam( false ) end
	function ENT:CanAttach( ply ) if self:GetGoneApeshit() then return false end end
	function ENT:OnDrop( ply , forced )
		if IsValid( ply ) and not ply:Alive() then
			if self:GetActive() then self:SetGoneApeshit( true ) end
		else
			self:SetActive( false )
		end
	end
	function ENT:OnInitPhysics( physobj )
		if IsValid( physobj ) then
			physobj:SetMass( 75 )
			self:StartMotionController()
		end
		self:SetCollisionGroup( COLLISION_GROUP_NONE )
	end
	function ENT:OnRemovePhysics( physobj )
		self:StopMotionController()
		self:SetCollisionGroup( COLLISION_GROUP_DEBRIS_TRIGGER )
	end
	function ENT:PhysicsSimulate( physobj , delta )
		if self:GetActive() and not self:GetBeingHeld() then
			physobj:Wake()
			local force = self.StandaloneLinear
			local angular = self.StandaloneAngular
			if self:GetGoneApeshit() then
				force = self.StandaloneApeShitLinear
				angular = self.StandaloneApeShitAngular
			end
			force.z = -self:GetJetpackVelocity()
			return angular * physobj:GetMass() , force * physobj:GetMass() , SIM_LOCAL_FORCE
		end
	end
	function ENT:PhysicsCollide( data , physobj )
		if data.DeltaTime >= 0.05 and data.Speed >= 70 then
			local volume = data.Speed * data.Speed * ( 1 / ( 320 * 320 ) )
			if volume > 1 then volume = 1 end
			self:EmitSound( "SolidMetal.ImpactHard" , nil , nil , volume , CHAN_BODY )
		end
		if self:CheckDetonate( data , physobj ) then self:Detonate() end
	end
	function ENT:CheckDetonate( data , physobj ) return self:GetActive() and data.Speed > 500 and not self:GetBeingHeld() end
	function ENT:Detonate( attacker )
		if self:IsEFlagSet( EFL_KILLME ) then return end
		self:Remove()
		local fuel = self:GetFuel()
		local atk = IsValid( attacker ) and attacker or self
		local dmg = 1.5 * fuel
		local radius = 2.5 * fuel
		util.BlastDamage( self , atk , self:GetPos() , radius , dmg )
		util.ScreenShake( self:GetPos() , 1.5 , dmg , 0.25 , radius * 2 )
		local effect = EffectData()
		effect:SetOrigin( self:GetPos() )
		effect:SetMagnitude( dmg )
		effect:SetFlags( bit.bor( 0x80 , 0x20 ) )
		util.Effect( "Explosion" , effect )
	end
end
if CLIENT then
	function ENT:Draw( flags )
		if self:IsCarriedByLocalPlayer( true ) and not self:ShouldDrawLocalPlayer( true ) then return end
		local carrier = self:GetControllingPlayer()
		if IsValid(carrier) and carrier:GetMoveType() == MOVETYPE_NOCLIP then return end
		if IsValid(carrier) and carrier:GetNWBool("PP_VJ_Possessing", false) then return end
		local pos , ang = self:GetCustomParentOrigin()
		if pos and ang then
			self:SetPos( pos )
			self:SetAngles( ang )
			self:SetupBones()
		end
		self:DrawModel( flags )
		local atchpos , atchang = self:GetEffectsOffset()
		local effectsscale = self:GetEffectsScale()
		if self:GetActive() or CurTime() < self:GetLandingEffectTime() or self:GetIsEmergencyBraking() then
			self:DrawJetpackFire( atchpos , atchang , effectsscale )
		end
		self:DrawJetpackSmoke( atchpos  , atchang , effectsscale )
	end
	function ENT:GetEffectsScale() return Lerp( self:GetFuelFraction() , self.MinEffectsSize , self.MaxEffectsSize ) end
	function ENT:GetEffectsOffset()
		local angup = self:GetAngles():Up()
		return self:GetPos() + angup * 5, angup
	end
	function ENT:DrawJetpackFire( pos , normal , scale )
		local scroll = 1000 + UnPredictedCurTime() * -10
		local tracelength = 148 * scale
		if self:GetNextFlameTrace() < UnPredictedCurTime() or not self:GetLastFlameTrace() then
			local tr = { start = pos, endpos = pos + normal * tracelength, mask = MASK_OPAQUE, filter = { self:GetControllingPlayer(), self }, }
			self:SetLastFlameTrace( util.TraceLine( tr ) )
			self:SetNextFlameTrace( UnPredictedCurTime() +  engine.TickInterval() )
		end
		local traceresult = self:GetLastFlameTrace()
		if not traceresult then return end
		render.SetMaterial( self.MatFire )
		render.StartBeam( 3 )
			render.AddBeam( pos, 8 * scale , scroll , self.JetpackFireBlue )
			render.AddBeam( pos + normal * 60 * scale , 32 * scale , scroll + 1, self.JetpackFireWhite )
			render.AddBeam( traceresult.HitPos , 32 * scale , scroll + 3, self.JetpackFireNone )
		render.EndBeam()
		render.SetMaterial( self.MatFire )
		render.StartBeam( 3 )
			render.AddBeam( pos, 100 * scale , scroll , self.JetpackFireBlue )
			render.AddBeam( pos + normal * 60 * scale , 40 * scale , scroll + 1, self.JetpackFireWhite )
			render.AddBeam( traceresult.HitPos , 32 * scale , scroll + 3, self.JetpackFireNone )
		render.EndBeam()
		scroll = scroll * 0.5
		render.UpdateRefractTexture()
		render.SetMaterial( self.MatHeatWave )
		render.StartBeam( 3 )
			render.AddBeam( pos, 8 * scale , scroll , self.JetpackFireBlue )
			render.AddBeam( pos + normal * 32 * scale, 32 * scale , scroll + 2, color_white )
			render.AddBeam( traceresult.HitPos, 48 * scale , scroll + 5, self.JetpackFireNone )
		render.EndBeam()
		scroll = scroll * 1.3
		render.SetMaterial( self.MatHeatWave )
		render.StartBeam( 3 )
			render.AddBeam( pos , 8 * scale , scroll, self.JetpackFireBlue )
			render.AddBeam( pos + normal * 60 * scale , 16 * scale , scroll + 1 , self.JetpackFireWhite )
			render.AddBeam( traceresult.HitPos , 16 * scale , scroll + 3 , self.JetpackFireNone )
		render.EndBeam()
		local light = DynamicLight( self:EntIndex() )
		if not light then return end
		light.Pos = traceresult.HitPos
		light.r = self.JetpackFireRed.r
		light.g = self.JetpackFireRed.g
		light.b = self.JetpackFireRed.b
		light.Brightness = 3
		light.Dir = normal
		light.InnerAngle = -45
		light.OuterAngle = 45
		light.Size = 250 * scale
		light.Style = 1
		light.Decay = 1000
		light.DieTime = UnPredictedCurTime() + 1
	end
	function ENT:DrawJetpackSmoke( pos , normal , scale )
		if not self.JetpackParticleEmitter then
			local emittr = ParticleEmitter( pos )
			if not emittr then return end
			self.JetpackParticleEmitter = emittr
		end
		local particlenodraw = self:IsCarriedByLocalPlayer( true )
		self.JetpackParticleEmitter:SetNoDraw( particlenodraw )
		if self:GetNextParticle() < UnPredictedCurTime() and (self:GetActive() or self:GetIsEmergencyBraking()) then
			local particle = self.JetpackParticleEmitter:Add( "particle/particle_noisesphere", pos )
			if particle then
				self:SetNextParticle( UnPredictedCurTime() + 0.01 )
				particle:SetLighting( true )
				particle:SetCollide( true )
				particle:SetBounce( 0.25 )
				particle:SetVelocity( normal * self:GetJetpackSpeed() )
				particle:SetDieTime( 0.1 )
				particle:SetStartAlpha( 15 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( 16 * scale )
				particle:SetEndSize( 64 * scale )
				particle:SetRoll( math.Rand( -10 , 10  ) )
				particle:SetRollDelta( math.Rand( -0.2 , 0.2 ) )
				particle:SetColor( 255 , 255 , 255 )
			end
		end
		if particlenodraw then self.JetpackParticleEmitter:Draw() end
	end
end

local function jetpackActivity(self, ply)
	if self:GetDoGroundSlam() then return ACT_MP_CROUCH_IDLE, ACT_INVALID end
	if IsValid(ply:GetActiveWeapon()) then return ACT_MP_SWIM, ACT_INVALID end
	return ACT_HL2MP_IDLE + 9, ACT_INVALID
end

local function jetpackPlayback(ply)
	ply:SetPlaybackRate(0)
	return true
end

local function mainActivityOverride(self, ply)
	if self:GetActive() then return jetpackActivity(self, ply) end
end

local function updateAnimationOverride(self, ply)
	if self:GetActive() then return jetpackPlayback(ply) end
end

ENT.HandleMainActivityOverride = mainActivityOverride
ENT.HandleUpdateAnimationOverride = updateAnimationOverride

function ENT:HandleCalcMainActivity(ply, velocity)
	if self.HandleMainActivityOverride ~= mainActivityOverride then
		return BaseClass.HandleCalcMainActivity(self, ply, velocity)
	end
	if self:GetActive() and self:IsCarriedBy(ply) then return jetpackActivity(self, ply) end
end

function ENT:HandleUpdateAnimation(ply, velocity, maxseqgroundspeed)
	if self.HandleUpdateAnimationOverride ~= updateAnimationOverride then
		return BaseClass.HandleUpdateAnimation(self, ply, velocity, maxseqgroundspeed)
	end
	if self:GetActive() and self:IsCarriedBy(ply) then return jetpackPlayback(ply) end
end

function ENT:OnRemove()
	if CLIENT then
		if self.JetpackSound then
			self.JetpackSound:Stop()
			self.JetpackSound = nil
		else
			self:StopSound( "jetpack.thruster_loop" )
		end
		if self.JetpackParticleEmitter then
			self.JetpackParticleEmitter:Finish()
			self.JetpackParticleEmitter = nil
		end
	end
	BaseClass.OnRemove( self )
end

