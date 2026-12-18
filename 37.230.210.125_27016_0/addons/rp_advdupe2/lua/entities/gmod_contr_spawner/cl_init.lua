-- oink.industries
-- lua source: addons/rp_advdupe2/lua/entities/gmod_contr_spawner/cl_init.lua
include("shared.lua")

function ENT:Draw()
	self.BaseClass.Draw(self)
	self.Entity:DrawModel()
end

