-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_ceph3_aaa_turret/cl_tankview.lua
include("entities/lvs_tank_wheeldrive/modules/cl_tankview.lua")

function ENT:TankViewOverride( ply, pos, angles, fov, pod )
	if ply == self:GetDriver() then
		if pod:GetThirdPersonMode() then
			pos = self:LocalToWorld( Vector(0,0,600) )
		else
			local vieworigin, found = self:GetTurretViewOrigin()

			if found then pos = vieworigin end
		end
	end

	return pos, angles, fov
end

