-- oink.industries
-- lua source: lua/entities/restvideo_base/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "RestVideo Base"
ENT.Category = "RestVideo"
ENT.Spawnable = false
ENT.IsRestVideoEntity = true

function ENT:IsSupportedModel(model)
	return model == self.Model
end

function ENT:IsCinema()
	return self.RestVideoCinema == true
end

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "ScreenID")
end

function ENT:GetScreen()
	if not RestVideo then return end
	if SERVER then return RestVideo.Screens and RestVideo.Screens:Get(self:GetScreenID()) end
	return RestVideo.GetScreen(self:GetScreenID())
end

