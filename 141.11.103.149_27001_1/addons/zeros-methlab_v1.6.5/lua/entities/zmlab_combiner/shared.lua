-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/entities/zmlab_combiner/shared.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.PrintName = "Combiner"
ENT.Author = "ClemensProduction aka Zerochain"
ENT.Information = "info"
ENT.Category = "Zeros Meth Lab"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 29c271aa37a7dfd495e2f7c89dbdc8333cc6eacca473f2f481f8435cf971b839

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Aluminium")
	self:NetworkVar("Int", 1, "Methylamin")
	self:NetworkVar("Int", 2, "Stage")
	self:NetworkVar("Int", 3, "NeedAluminium")
	self:NetworkVar("Int", 4, "NeedMethylamin")
	self:NetworkVar("Bool", 0, "HasFilter")
	self:NetworkVar("Bool", 1, "HasTray")
	self:NetworkVar("Bool", 2, "IsBusy")
	self:NetworkVar("Float", 0, "StartProcessingTime")
	self:NetworkVar("Float", 1, "MaxProcessingTime")
	self:NetworkVar("Float", 2, "MethSludge")
	self:NetworkVar("Float", 3, "MaxMethSludge")
	self:NetworkVar("Float", 4, "CleaningProgress")

	if SERVER then
		self:SetAluminium(0)
		self:SetMethylamin(0)
		self:SetStage(1)
		self:SetNeedAluminium(0)
		self:SetNeedMethylamin(0)

		self:SetHasFilter(false)
		self:SetHasTray(false)
		self:SetIsBusy(false)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 628f78fcb4e5dec381ddaf6b2260e358ff7d1f5d3493db30db7a8bb66ae5dd7e
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 628f78fcb4e5dec381ddaf6b2260e358ff7d1f5d3493db30db7a8bb66ae5dd7e

		self:SetStartProcessingTime(0)
		self:SetMaxProcessingTime(0)
		self:SetMethSludge(0)
		self:SetMaxMethSludge(0)
		self:SetCleaningProgress(0)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f6244d299fb5b9238406aecb708c65decf8a9547f8074bf76fd4ec2ecf678467
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864

