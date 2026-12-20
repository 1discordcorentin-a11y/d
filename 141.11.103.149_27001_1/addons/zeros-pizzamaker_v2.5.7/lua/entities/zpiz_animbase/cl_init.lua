-- oink.industries
-- lua source: addons/zeros-pizzamaker_v2.5.7/lua/entities/zpiz_animbase/cl_init.lua
/*
    Addon id: e226f4ba-3ec8-468a-b615-dd31f974c7f7
    Version: v2.5.7 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 75407c47873d760a24d227c5d1c88cdfb27efd503ba9bc878f3eb2e441dc9e53

include("shared.lua")

function ENT:Draw()
	self:DrawModel()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 323606cd4120506fe077e6a4611d666775e3ea121860fcf81ee6e1bd0602d285

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Think()
	self:SetNextClientThink(CurTime())

	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 19073c703221468091b04370891c596a5217a805fdda00d675349e75b957fa7d
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 75407c47873d760a24d227c5d1c88cdfb27efd503ba9bc878f3eb2e441dc9e53

