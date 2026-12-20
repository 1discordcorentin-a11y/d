-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/entities/zmlab_sludge/cl_init.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7d0e679eb416257b201fd5716db621a352e314e9d80199ccad980b86e54397c6

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 628f78fcb4e5dec381ddaf6b2260e358ff7d1f5d3493db30db7a8bb66ae5dd7e

function ENT:Initialize()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

function ENT:Draw()
	self:DrawModel()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7d0e679eb416257b201fd5716db621a352e314e9d80199ccad980b86e54397c6
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

function ENT:DrawTranslucent()
	self:Draw()
end

