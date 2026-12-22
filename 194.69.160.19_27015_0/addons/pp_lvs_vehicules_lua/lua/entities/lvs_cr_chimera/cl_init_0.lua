-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_cr_chimera/cl_init.lua
include("shared.lua")

function ENT:OnFrame()
	local FT = RealFrameTime()

	self:AnimLandingGear( FT )
	self:AnimControlSurfaces( FT )
	self:AnimRamp( FT )
	self:AnimRotor( FT )
end

function ENT:AnimRotor( FT )
	local Throttle = self:GetThrottle()
	
	local PhysRot = self:GetThrottle() <= 0.01

	local TargetRPM = 0

	if self:GetEngineActive() then
		TargetRPM = 350 + Throttle * 2300
	elseif self:GetNWBool( "EngineStarting", false ) then
		TargetRPM = 350
	end

	self.RotorRPM = self.RotorRPM and self.RotorRPM + (TargetRPM - self.RotorRPM) * FT or 0
	self._rRPM = self._rRPM and (self._rRPM + self.RotorRPM *  FT * (PhysRot and 4 or 1)) or 0
	
	self.RototL = self:LookupBone( "rotor_l" )
	self.RototR = self:LookupBone( "rotor_r" )
	self.RototT = self:LookupBone( "rotor_t" )
	
	if  self._oldEnActive == true and ThrottleZero2 then 
		local Rot = Angle( self._rRPM,0,0)
		Rot:Normalize()
		self:ManipulateBoneAngles( self.RototL, -Rot )
		self:ManipulateBoneAngles( self.RototR, Rot )
		self:ManipulateBoneAngles( self.RototT, -Rot * 3 )
	else
		local Rot = Angle( self._rRPM,0,0)
		Rot:Normalize() 
		self:ManipulateBoneAngles( self.RototL, -Rot )
		self:ManipulateBoneAngles( self.RototR, Rot )
		self:ManipulateBoneAngles( self.RototT, -Rot * 3 )
	end

	self:SetBodygroup( 8, PhysRot and 0 or 1 )
end

function ENT:AnimRamp( FT )
end

function ENT:AnimLandingGear( frametime )
	self._smLandingGear = self._smLandingGear and self._smLandingGear + ((1 - self:GetLandingGear()) - self._smLandingGear) * frametime * 2 or 0
	local gExp = self._smLandingGear ^ 5.5
	
	self:ManipulateBoneAngles( self:LookupBone( "gear_f" ), Angle( 0,0,88 * self._smLandingGear) )
	self:ManipulateBoneAngles( self:LookupBone( "gear_l" ), Angle( 0,0,88 * self._smLandingGear) )
	self:ManipulateBoneAngles( self:LookupBone( "gear_r" ), Angle( 0,0,88 * self._smLandingGear) )
	
	self:ManipulateBoneAngles( self:LookupBone( "gear_f_hatch_l" ), Angle( 0,-95 * gExp,0) )
	self:ManipulateBoneAngles( self:LookupBone( "gear_f_hatch_r" ), Angle( 0,95 * gExp,0) )
	
	self:ManipulateBoneAngles( self:LookupBone( "gear_b_hatch_l_01" ), Angle( 0,-135 * gExp,0) )
	self:ManipulateBoneAngles( self:LookupBone( "gear_b_hatch_l_02" ), Angle( 0,95 * gExp,0) )
	
	self:ManipulateBoneAngles( self:LookupBone( "gear_b_hatch_r_01" ), Angle( 0,135 * gExp,0) )
	self:ManipulateBoneAngles( self:LookupBone( "gear_b_hatch_r_02" ), Angle( 0,-95 * gExp,0) )
	
	self:ManipulateBoneAngles( self:LookupBone( "wing_b_l" ), Angle( 0,-95 * (1 - self._smLandingGear),0 ) )
	self:ManipulateBoneAngles( self:LookupBone( "wing_b_r" ), Angle( 0,95 * (1 - self._smLandingGear),0 ) )
end

function ENT:AnimControlSurfaces( frametime )
	local FT = frametime * 5

	local Steer = self:GetSteer()		
	local ThrottleZero = self:GetThrottle() <= 0.7
	
	local VelL = self:WorldToLocal( self:GetPos() + self:GetVelocity() * 0.08 )
	
	local Pitch = -Steer.y * 30
	local Yaw = -Steer.z * 20
	
	local EngineMain = self:GetThrottle() * 90
	local EngineSecond = self:GetThrottle() * 45
	
	self.smPitch = self.smPitch and self.smPitch + (Pitch - self.smPitch) * FT or 0
	self.smYaw = self.smYaw and self.smYaw + (Yaw - self.smYaw) * FT or 0
	
	self:ManipulateBoneAngles( self:LookupBone( "engine_l" ) , Angle( 0,0,EngineMain - 0 ) )
	self:ManipulateBoneAngles( self:LookupBone( "engine_r" ) , Angle( 0,0,EngineMain - 0 ) )
	
	self:ManipulateBoneAngles( self:LookupBone( "wing_l_01" ) , Angle( 0,0,EngineMain - 90 ) )
	self:ManipulateBoneAngles( self:LookupBone( "wing_r_01" ) , Angle( 0,0,EngineMain - 90 ) )
	self:ManipulateBoneAngles( self:LookupBone( "wing_l_02" ) , Angle( 0,0,EngineSecond - 45 ) )
	self:ManipulateBoneAngles( self:LookupBone( "wing_r_02" ) , Angle( 0,0,EngineSecond - 45 ) )
	--self:ManipulateBoneAngles( self:LookupBone( "wing_r_01" ) , Angle( 0,0,EngineMain - 0 ) )
	
	if ThrottleZero then
		local Roll = -Steer.x * 25
		self.smRoll = self.smRoll and self.smRoll + (Roll - self.smRoll) * FT or 0
		self:ManipulateBoneAngles( self:LookupBone( "flap_l_01" ), Angle(0,0,-self.smRoll) )
		self:ManipulateBoneAngles( self:LookupBone( "flap_l_02" ), Angle(0,0,-self.smRoll) )
		self:ManipulateBoneAngles( self:LookupBone( "flap_r_01" ), Angle(0,0,self.smRoll) )
		self:ManipulateBoneAngles( self:LookupBone( "flap_r_02" ), Angle(0,0,self.smRoll) )
		self:ManipulateBoneAngles( self:LookupBone( "flap_b_l" ), Angle(-self.smRoll,0,0) )
		self:ManipulateBoneAngles( self:LookupBone( "flap_b_r" ), Angle(-self.smRoll,0,0) )
	else
		local Roll = Steer.x * 25
		self.smRoll = self.smRoll and self.smRoll + (Roll - self.smRoll) * FT or 0
		self:ManipulateBoneAngles( self:LookupBone( "flap_l_01" ), Angle(0,0,-self.smRoll) )
		self:ManipulateBoneAngles( self:LookupBone( "flap_l_02" ), Angle(0,0,-self.smRoll) )
		self:ManipulateBoneAngles( self:LookupBone( "flap_r_01" ), Angle(0,0,self.smRoll) )
		self:ManipulateBoneAngles( self:LookupBone( "flap_r_02" ), Angle(0,0,self.smRoll) )
		self:ManipulateBoneAngles( self:LookupBone( "flap_b_l" ), Angle(self.smRoll,0,0) )
		self:ManipulateBoneAngles( self:LookupBone( "flap_b_r" ), Angle(self.smRoll,0,0) )
	end
end

ENT.LVSHudPaintVehicleHealth = PPLVSVehicles.Health
ENT.LVSHudPaintWeaponInfo = PPLVSVehicles.Ammo
ENT.LVSHudPaintSeatSwitcher = PPLVSVehicles.Seats

