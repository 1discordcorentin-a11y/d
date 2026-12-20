-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/cloud_atm/cl_init.lua
include("shared.lua")

function ENT:Draw()
	self:DrawModel()
	if ATM and ATM.Draw3D2D then
		ATM.Draw3D2D(self)
	end
end


