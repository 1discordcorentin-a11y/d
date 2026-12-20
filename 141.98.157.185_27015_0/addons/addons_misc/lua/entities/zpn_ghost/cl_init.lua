-- oink.industries
-- lua source: addons/addons_misc/lua/entities/zpn_ghost/cl_init.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d61290e2cd6734404bebf3af2023735226936a7566023fdd6b3707dfa77f2f88

function ENT:Initialize()
	zpn.Ghost.Initialize(self)
end

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Draw()
	self:DrawModel()
	zpn.Ghost.Draw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0cc19f78859fd6e5f660b9c6cd03822e699b4191cf02a9c6f92ad3f8398e5a45
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d61290e2cd6734404bebf3af2023735226936a7566023fdd6b3707dfa77f2f88

function ENT:Think()
	zpn.Ghost.OnThink(self)
	self:SetNextClientThink(CurTime())

	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191

function ENT:OnRemove()
	zpn.Ghost.OnRemove(self)
end

