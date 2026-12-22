-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_blackops_apc_hmg/cl_init.lua
include("shared.lua")
include("sh_tracks.lua")
include("cl_tankview.lua")
include("cl_attached_playermodels.lua")

ENT.LVSHudPaintFuelText = PPLVSVehicles.Fuel

function ENT:OnFrame()
	local FT = RealFrameTime()

	self:AnimRamp( FT )
end

function ENT:AnimRamp( FT )
	local DoorBack = self:GetDoorBack() and 125 or 0
	
	local Rate = 60 * FT
	
	self.smA = self.smA and self.smA + math.Clamp(DoorBack - self.smA,-Rate,Rate) or 0

	if not self.RampID then
		self.RampID = self:LookupBone( "hatch" ) 
	else
		self:ManipulateBoneAngles( self.RampID, Angle( 0,0,self.smA) )
	end
end

function ENT:CalcViewOverride( ply, pos, angles, fov, pod )
	if pod == self:GetDriverSeat() then

		if pod:GetThirdPersonMode() then
			pos = pos + self:GetUp() * 0 + self:GetRight() * 0 + self:GetForward() * 0, angles, fov
		end

		return pos, angles, fov
	end

	return pos, angles, fov
end

function ENT:OnSpawn()
	self:CreateBonePoseParameter( "suspension_left_1", self:LookupBone( "sus_l_1" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_2", self:LookupBone( "sus_l_2" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_3", self:LookupBone( "sus_l_3" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_4", self:LookupBone( "sus_l_4" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_1", self:LookupBone( "sus_r_1" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_2", self:LookupBone( "sus_r_2" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_3", self:LookupBone( "sus_r_3" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_4", self:LookupBone( "sus_r_4" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
end

function ENT:UpdatePoseParameters( steer, speed_kmh, engine_rpm, throttle, brake, handbrake, clutch, gear, temperature, fuel, oil, ammeter )
	self:SetPoseParameter( "steer_wheels", steer ) -- keep default behavior
end

function ENT:OnEngineActiveChanged( Active )
	if Active then
		--self:EmitSound( "cod_iw/vehicles/apc_noair/veh_apc_ignition.wav", 95, 100,  LVS.EngineVolume )
	else
		--self:EmitSound( "cod_iw/vehicles/apc_noair/veh_apc_gen_stop_01.wav", 95, 100,  LVS.EngineVolume )
	end
end

ENT.LVSHudPaintVehicleHealth = PPLVSVehicles.Health
ENT.LVSHudPaintWeaponInfo = PPLVSVehicles.Ammo
ENT.LVSHudPaintSeatSwitcher = PPLVSVehicles.Seats

