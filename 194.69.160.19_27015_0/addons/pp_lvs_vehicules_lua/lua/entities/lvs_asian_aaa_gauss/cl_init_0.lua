-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_asian_aaa_gauss/cl_init.lua
include("shared.lua")
include("sh_tracks.lua")
include("cl_tankview.lua")
include("cl_attached_playermodels.lua")
include("sh_turret.lua")
include("cl_optics.lua")

function ENT:OnSpawn()
	self:CreateBonePoseParameter( "suspension_left_1", self:LookupBone( "sus_l_1" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_2", self:LookupBone( "sus_l_2" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_3", self:LookupBone( "sus_l_3" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_4", self:LookupBone( "sus_l_4" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_5", self:LookupBone( "sus_l_5" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_left_6", self:LookupBone( "sus_l_6" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_1", self:LookupBone( "sus_r_1" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_2", self:LookupBone( "sus_r_2" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_3", self:LookupBone( "sus_r_3" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_4", self:LookupBone( "sus_r_4" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_5", self:LookupBone( "sus_r_5" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
	self:CreateBonePoseParameter( "suspension_right_6", self:LookupBone( "sus_r_6" ), nil, nil, Vector(0,0,10), Vector(0,0,-10) )
end

function ENT:OnEngineActiveChanged( Active )
	if Active then
		self:EmitSound( "crysis/asian_aaa/asian_aaa_start.wav", 85, 100,  LVS.EngineVolume )
	else
		self:EmitSound( "crysis/asian_aaa/asian_aaa_stop.wav", 85, 100,  LVS.EngineVolume )
	end
end

function ENT:OnFrame()
	local FT = RealFrameTime()

	self:AnimRadar(FT)
	self:AimTurret()
end

function ENT:AnimRadar( FT )
	if self:GetEngineActive() then
		self.RadarSpinAdd = 3

		self.RadarSpinAdd = self.RadarSpinAdd and (self.RadarSpinAdd - self.RadarSpinAdd * FT) or 0
		self.RadarSpin = self.RadarSpin and (self.RadarSpin + self.RadarSpinAdd) or 0
		self:SetPoseParameter("radar_yaw", self.RadarSpin)
		self:InvalidateBoneCache()
	end
end

ENT.LVSHudPaintVehicleHealth = PPLVSVehicles.Health
ENT.LVSHudPaintWeaponInfo = PPLVSVehicles.Ammo
ENT.LVSHudPaintSeatSwitcher = PPLVSVehicles.Seats

