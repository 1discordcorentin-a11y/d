-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ztm_buyermachine/cl_init.lua
/*
    Addon id: 28ddc61a-392d-42d6-8fb0-ed07a8920d3c
    Version: v1.6.3 (stable)
*/

include("shared.lua")

function ENT:Initialize()
	if ztm.Buyermachine then
		ztm.Buyermachine.Initialize(self)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 371555c605680fcdec023a8b416c9f85d091e03e36598cae7da24ffa4f511f0f
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3c6fc4ae65f575076dcad00fc576cd60eebc097717b6fd358bec03f56b5d78e4

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Draw()
	self:DrawModel()
	if ztm.Buyermachine then
		ztm.Buyermachine.Draw(self)
	end
end

function ENT:Think()
	if ztm.Buyermachine then
		ztm.Buyermachine.Think(self)
	end
	self:SetNextClientThink(CurTime())

	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 30dbbc77b6f52097810ad6a55580bc1ff0a4c1b9c12944e727195be9e05e8c37
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789370

function ENT:OnRemove()
	if ztm.Buyermachine then
		ztm.Buyermachine.OnRemove(self)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3c6fc4ae65f575076dcad00fc576cd60eebc097717b6fd358bec03f56b5d78e4

