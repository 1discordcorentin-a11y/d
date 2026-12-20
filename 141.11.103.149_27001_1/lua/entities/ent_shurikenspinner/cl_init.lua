-- oink.industries
-- lua source: lua/entities/ent_shurikenspinner/cl_init.lua
include("shared.lua")

function ENT:Draw()
	self:DrawModel()
end

/*function ENT:IsTranslucent()
	return true
end
