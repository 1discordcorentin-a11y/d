-- oink.industries
-- lua source: addons/addons_misc/lua/entities/zpn_loot/cl_init.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

function ENT:Initialize()
	zclib.EntityTracker.Add(self)
	zpn.Loot.Initialize(self)
end

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Draw()
	zpn.Loot.OnDraw(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191

function ENT:OnRemove()
	zpn.Loot.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191

