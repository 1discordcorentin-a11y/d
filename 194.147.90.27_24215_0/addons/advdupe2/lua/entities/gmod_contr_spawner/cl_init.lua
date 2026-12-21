-- oink.industries
-- lua source: addons/advdupe2/lua/entities/gmod_contr_spawner/cl_init.lua
include("shared.lua")

function ENT:Draw(flags)
self.BaseClass.Draw(self,flags)
self.Entity:DrawModel(flags)
end
