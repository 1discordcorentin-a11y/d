-- oink.industries
-- lua source: gamemodes/base/entities/entities/base_ai/cl_init.lua

include("shared.lua")





function ENT:Draw(flags)
self:DrawModel(flags)
end





function ENT:DrawTranslucent(flags)




self:Draw(flags)

end
