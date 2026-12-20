-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/entities/zmlab_collectcrate/shared.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 29c271aa37a7dfd495e2f7c89dbdc8333cc6eacca473f2f481f8435cf971b839
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7d0e679eb416257b201fd5716db621a352e314e9d80199ccad980b86e54397c6

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Spawnable = true
ENT.AdminSpawnable = false
ENT.PrintName = "TransportCrate"
ENT.Author = "ClemensProduction aka Zerochain"
ENT.Information = "info"
ENT.Category = "Zeros Meth Lab"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 29c271aa37a7dfd495e2f7c89dbdc8333cc6eacca473f2f481f8435cf971b839

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "MethAmount")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 29c271aa37a7dfd495e2f7c89dbdc8333cc6eacca473f2f481f8435cf971b839
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

