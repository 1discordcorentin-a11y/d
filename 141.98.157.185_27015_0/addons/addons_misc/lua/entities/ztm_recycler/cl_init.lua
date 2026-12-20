-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ztm_recycler/cl_init.lua
/*
    Addon id: 28ddc61a-392d-42d6-8fb0-ed07a8920d3c
    Version: v1.6.3 (stable)
*/

include("shared.lua")

function ENT:Initialize()
	ztm.Recycler.Initialize(self)
end

function ENT:Draw()
	self:DrawModel()
	ztm.Recycler.Draw(self)
end

function ENT:Think()
	ztm.Recycler.Think(self)
	self:SetNextClientThink(CurTime())
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3c6fc4ae65f575076dcad00fc576cd60eebc097717b6fd358bec03f56b5d78e4

	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789347

function ENT:UpdateVisuals()
	ztm.Recycler.UpdateVisuals(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1e8fa7f3e26d39acce50cebc3315e1384e6657f4579f29db5a2c05ee91e42c90

function ENT:OnRemove()
	ztm.Recycler.OnRemove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3c6fc4ae65f575076dcad00fc576cd60eebc097717b6fd358bec03f56b5d78e4
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789370

