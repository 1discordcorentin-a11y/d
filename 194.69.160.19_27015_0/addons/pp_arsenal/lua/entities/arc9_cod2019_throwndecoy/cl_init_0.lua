-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/arc9_cod2019_throwndecoy/cl_init.lua
include('shared.lua')

function ENT:Draw()
	self:DrawModel()
end

function ENT:IsTranslucent()
	return true
end
