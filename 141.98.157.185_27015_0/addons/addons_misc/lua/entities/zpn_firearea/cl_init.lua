-- oink.industries
-- lua source: addons/addons_misc/lua/entities/zpn_firearea/cl_init.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

include("shared.lua")

function ENT:Initialize()
	zclib.Effect.ParticleEffectAttach(zpn.Theme.FireArea.effect, PATTACH_POINT_FOLLOW, self, 0)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

function ENT:DrawTranslucent()
	self:Draw()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0cc19f78859fd6e5f660b9c6cd03822e699b4191cf02a9c6f92ad3f8398e5a45
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0cc19f78859fd6e5f660b9c6cd03822e699b4191cf02a9c6f92ad3f8398e5a45

function ENT:Draw()
	//self:DrawModel()
end

function ENT:OnRemove()
	self:StopParticles()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191

