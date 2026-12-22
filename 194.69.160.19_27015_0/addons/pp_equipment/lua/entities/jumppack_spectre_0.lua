-- oink.industries
-- lua source: addons/pp_equipment/lua/entities/jumppack_spectre.lua
AddCSLuaFile()

DEFINE_BASECLASS( "jump_jet_base" )

ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PrintName = "Jumppack"
ENT.Category = "Projet Patate"
ENT.SlotName = "utility_pack"
ENT.BoostCooldown = 5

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

function ENT:Initialize()
	BaseClass.Initialize( self )
	self.EmergencyCooldownDuration = 3
	self.JumpReleasedInAir = false
	self.LeftGroundTime = 0
	if SERVER then
		self:SetModel( "models/halo_jetpack.mdl" )
		self:InitPhysics()
		self:SetMaxHealth( 100 )
		self:SetHealth( self:GetMaxHealth() )
		self:SetSlotName(self.SlotName)
		self:SetActive( false )
		self:SetNextUseTime(0)
		self:SetDoGroundSlam( false )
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
	self:DefineNWVar( "Bool" , "DoGroundSlam" )
	self:DefineNWVar( "Int" , "Key" )
	self:DefineNWVar( "Float" , "NextUseTime" )
end

function ENT:HandleLoopingSounds()
	if not self.JetpackSound then
		self.JetpackSound = CreateSound( self, "jetpack.thruster_loop" )
	end

	local isBraking = self.GetIsEmergencyBraking and self:GetIsEmergencyBraking()
	if self:GetActive() or CurTime() < self:GetLandingEffectTime() or isBraking then
		local pitch = 150
		if isBraking then pitch = 100 end
		self.JetpackSound:PlayEx( 0.7, pitch )
	else
		self.JetpackSound:FadeOut( 0.1 )
	end
end

function ENT:CanFly( owner , mv )
	if IsValid( owner ) then

		local canActivate = self.LeftGroundTime ~= 0 and CurTime() > self.LeftGroundTime + 0.2
		return canActivate and self.JumpReleasedInAir and mv:KeyDown( IN_JUMP ) and not owner:OnGround() and owner:Alive() and owner:GetMoveType() ~= MOVETYPE_NOCLIP and CurTime() >= self:GetNextUseTime()
	end
	return false
end

function ENT:HandleFly( predicted , owner , movedata , usercmd )
	local canFly = self:CanFly( owner, movedata )

	if self:GetActive() and not canFly then
		self:SetActive(false)
	elseif canFly and not self:GetActive() then
		self:SetActive(true)
		self.JumpReleasedInAir = false
		if (predicted or SERVER) then
			self:SetNextUseTime(CurTime() + self.BoostCooldown)
		end
	end
end

local function thinkDropped(self)
	self:HandleFly( false )
end

function ENT:Think()
	if SERVER and BaseClass.ThinkWithCarrier then
		return BaseClass.ThinkWithCarrier(self,BaseClass,thinkDropped)
	end
	if not self:IsCarried() then thinkDropped(self) end
	return BaseClass.Think( self )
end

function ENT:PredictedSetupMove( owner , mv , usercmd )
	if owner:OnGround() or owner:GetMoveType() == MOVETYPE_NOCLIP then
		self.JumpReleasedInAir = false
		self.LeftGroundTime = 0
		owner.PP_JumpPackBoostUntil = nil
	else
		if not mv:KeyDown(IN_JUMP) then
			self.JumpReleasedInAir = true
		end
		if self.LeftGroundTime == 0 then
			self.LeftGroundTime = CurTime()
		end
	end

	self:HandleFly( true , owner , mv , usercmd )

	if self:GetActive() then
		local forward_vec = owner:EyeAngles():Forward()
		forward_vec.z = 0
		forward_vec:Normalize()
		local upward_vec = Vector(0, 0, 1)

		local forward_boost = 700
		local upward_boost = 700
		local vel = (forward_vec * forward_boost) + (upward_vec * upward_boost)

		owner.PP_JumpPackBoostUntil = CurTime() + 4
		mv:SetMaxClientSpeed(forward_boost)
		mv:SetMaxSpeed(forward_boost)
		mv:SetVelocity(vel)
		mv:SetForwardSpeed( 0 )
		mv:SetSideSpeed( 0 )
	end
end

if CLIENT then
	function ENT:Draw( flags )
		if self:IsCarriedByLocalPlayer( true ) and not self:ShouldDrawLocalPlayer( true ) then return end
		local carrier = self:GetControllingPlayer()
		if IsValid(carrier) and carrier:GetMoveType() == MOVETYPE_NOCLIP then return end
		if IsValid(carrier) and carrier:GetNWBool("PP_VJ_Possessing", false) then return end
		local pos, ang = self:GetCustomParentOrigin()
		if pos and ang then
			self:SetPos( pos )
			self:SetAngles( ang )
			self:SetupBones()
		end
		self:DrawModel( flags )
		local atchpos, atchang = self:GetEffectsOffset()
		local effectsscale = self:GetEffectsScale()

		if self:GetActive() or CurTime() < self:GetLandingEffectTime() or self:GetIsEmergencyBraking() then
			self:DrawJetpackFire( atchpos, atchang, effectsscale )
		end
		self:DrawJetpackSmoke( atchpos, atchang, effectsscale )
	end

	function ENT:GetEffectsScale()
		return self.MaxEffectsSize
	end

	function ENT:GetEffectsOffset()
		local angup = self:GetAngles():Up()
		return self:GetPos() + angup * 5, angup
	end

	function ENT:DrawJetpackFire( pos, normal, scale )
		if self:GetActive() or CurTime() < self:GetLandingEffectTime() or self:GetIsEmergencyBraking() then
			local scroll = 1000 + UnPredictedCurTime() * -10
			render.SetMaterial( self.MatFire )
			render.StartBeam( 3 )
				render.AddBeam( pos, 32 * scale, scroll, self.JetpackFireBlue )
				render.AddBeam( pos + normal * 60 * scale, 64 * scale, scroll + 1, self.JetpackFireWhite )
				render.AddBeam( pos + normal * 120 * scale, 32 * scale, scroll + 3, self.JetpackFireNone )
			render.EndBeam()
		end
	end

	function ENT:DrawJetpackSmoke( pos, normal, scale )
		if self:GetActive() or self:GetIsEmergencyBraking() then
			if not self.JetpackParticleEmitter then
				self.JetpackParticleEmitter = ParticleEmitter( pos )
			end
			if not IsValid(self.JetpackParticleEmitter) then return end
			local particle = self.JetpackParticleEmitter:Add( "particle/particle_noisesphere", pos )
			if particle then
				particle:SetDieTime( 0.2 )
				particle:SetStartAlpha( 25 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( 16 * scale )
				particle:SetEndSize( 64 * scale )
				particle:SetRoll( math.Rand( -10, 10 ) )
				particle:SetRollDelta( math.Rand( -0.2, 0.2 ) )
				particle:SetColor( 255, 255, 255 )
				particle:SetVelocity( normal * 1000 )
			end
		end
	end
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

