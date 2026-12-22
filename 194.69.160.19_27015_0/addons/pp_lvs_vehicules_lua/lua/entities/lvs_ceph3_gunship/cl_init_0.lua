-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_ceph3_gunship/cl_init.lua
include("shared.lua")

function ENT:OnFrame()
	local FT = RealFrameTime()

	self:AnimLandingGear( FT )
	self:AnimControlSurfaces( FT )
	self:AnimRamp( FT )
end

function ENT:AnimRamp( FT )
end

function ENT:AnimLandingGear( frametime )
end

function ENT:AnimControlSurfaces( frametime )
	local FT = frametime * 5

	local Steer = self:GetSteer()		
	local ThrottleZero = self:GetThrottle() <= 0.7
	
	local VelL = self:WorldToLocal( self:GetPos() + self:GetVelocity() * 0.08 )
	
	local Pitch = -Steer.y * 30
	local Yaw = -Steer.z * 20
	
	local EngineMain = self:GetThrottle() * -25
	
	self.smPitch = self.smPitch and self.smPitch + (Pitch - self.smPitch) * FT or 0
	self.smYaw = self.smYaw and self.smYaw + (Yaw - self.smYaw) * FT or 0
	
	self:ManipulateBoneAngles( self:LookupBone( "engine" ) , Angle( 0,0,EngineMain + 10 ) )
	
	if self:GetEngineActive() then
	if ThrottleZero then
		local Roll = -Steer.x * 20
		self.smRoll = self.smRoll and self.smRoll + (Roll - self.smRoll) * FT or 0
		self:ManipulateBoneAngles( self:LookupBone( "wing_l" ), Angle( 0,0,self.smRoll) )
		self:ManipulateBoneAngles( self:LookupBone( "wing_r" ), Angle( 0,0,-self.smRoll) )
	else
		local Roll = Steer.x * 15
		self.smRoll = self.smRoll and self.smRoll + (Roll - self.smRoll) * FT or 0
		self:ManipulateBoneAngles( self:LookupBone( "wing_l" ), Angle( 0,0,self.smRoll) )
		self:ManipulateBoneAngles( self:LookupBone( "wing_r" ), Angle( 0,0,-self.smRoll) )
	end
	end
	
	--self:ManipulateBoneAngles( self:LookupBone( "Wing_mid" ), Angle( 0,0,self.smPitch) )
	
	--self:ManipulateBoneAngles( self:LookupBone( "Wing_L1" ), Angle( 0,0,-self.smRoll ) )
	--self:ManipulateBoneAngles( self:LookupBone( "Wing_R1" ), Angle( 0,0,self.smRoll ) )
end

ENT.LVSHudPaintVehicleHealth = PPLVSVehicles.Health
ENT.LVSHudPaintWeaponInfo = PPLVSVehicles.Ammo
ENT.LVSHudPaintSeatSwitcher = PPLVSVehicles.Seats

