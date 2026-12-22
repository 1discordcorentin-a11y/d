-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_ah50_wings_mg/cl_attached_playermodels.lua
include("entities/lvs_tank_wheeldrive/modules/cl_attachable_playermodels.lua")

function ENT:DrawHeliDriver()
end

function ENT:PreDraw()
	self:DrawHeliDriver()

	return true
end

