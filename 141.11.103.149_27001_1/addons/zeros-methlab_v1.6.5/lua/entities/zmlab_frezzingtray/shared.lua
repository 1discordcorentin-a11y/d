-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/entities/zmlab_frezzingtray/shared.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 29c271aa37a7dfd495e2f7c89dbdc8333cc6eacca473f2f481f8435cf971b839

ENT.Type = "anim"
ENT.Base = "base_entity"
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.Spawnable = false
ENT.AdminSpawnable = true
ENT.PrintName = "Freezing Tray"
ENT.Author = "ClemensProduction aka Zerochain"
ENT.Information = "info"
ENT.Category = "Zeros Meth Lab"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f6244d299fb5b9238406aecb708c65decf8a9547f8074bf76fd4ec2ecf678467
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1bbec087da02709c8c9af9e10051a2d4e355eb3eb70aad1a918c94ae3e872bc0
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "InBucket")
	self:NetworkVar("Float", 1, "FrezzingProgress")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864

	if SERVER then
		self:SetInBucket(0)
		self:SetFrezzingProgress(0)
	end
end

