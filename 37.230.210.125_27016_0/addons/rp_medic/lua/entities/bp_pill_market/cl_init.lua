-- oink.industries
-- lua source: addons/rp_medic/lua/entities/bp_pill_market/cl_init.lua
include("shared.lua")
ENT.RenderGroup = RENDERGROUP_BOTH

local titleIcon = Material("blues_pharm/ui/title.png", "smooth")

function ENT:Draw()
	self:DrawModel()
	if FastRP_DrawNPCName then FastRP_DrawNPCName(self, 'Скупка таблеток') end
end

function ENT:SetRagdollBones( b )
	self.m_bRagdollSetup = b
end

function ENT:DrawTranslucent()
	self:Draw()
end



