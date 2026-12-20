-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/entities/zmlab_methdropoff/shared.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 628f78fcb4e5dec381ddaf6b2260e358ff7d1f5d3493db30db7a8bb66ae5dd7e

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Spawnable = true
ENT.AdminSpawnable = false
ENT.PrintName = "Meth DropOff"
ENT.Author = "ClemensProduction aka Zerochain"
ENT.Information = "info"
ENT.Category = "Zeros Meth Lab"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 628f78fcb4e5dec381ddaf6b2260e358ff7d1f5d3493db30db7a8bb66ae5dd7e

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Deliver_PlayerID")
	self:NetworkVar("Bool", 0, "IsClosed")

	if SERVER then
		self:SetDeliver_PlayerID("nil")
		self:SetIsClosed(true)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

