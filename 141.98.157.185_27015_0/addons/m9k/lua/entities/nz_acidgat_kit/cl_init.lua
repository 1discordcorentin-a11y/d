-- oink.industries
-- lua source: addons/m9k/lua/entities/nz_acidgat_kit/cl_init.lua
include('shared.lua')

function ENT:Draw()
self.Entity:DrawModel()
end

function ENT:IsTranslucent()
return true
end
