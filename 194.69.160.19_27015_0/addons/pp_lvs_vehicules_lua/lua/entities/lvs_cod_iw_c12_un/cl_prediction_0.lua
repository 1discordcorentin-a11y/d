-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_cod_iw_c12_un/cl_prediction.lua

function ENT:PredictPoseParamaters()
	local pod = self:GetDriverSeat()

	if not IsValid( pod ) then return end

	local plyL = LocalPlayer()
	local ply = pod:GetDriver()

	if ply ~= plyL then return end

	self:AimTurretCannon()
	self:AimTurretMinigun()
	self:AimBody()
end

