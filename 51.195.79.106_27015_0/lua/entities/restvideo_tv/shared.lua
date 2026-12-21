-- oink.industries
-- lua source: lua/entities/restvideo_tv/shared.lua
ENT.Type = "anim"
ENT.Base = "restvideo_base"
ENT.PrintName = "RestVideo TV"
ENT.Category = "RestVideo"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.Model = "models/gmod_tower/suitetv_large.mdl"
ENT.SpawnClass = "restvideo_tv"

RestVideo = RestVideo or {}
RestVideo.Models = RestVideo.Models or include("restvideo/sh_models.lua")

function ENT:IsSupportedModel(model)
	return RestVideo.Models.Get(model) ~= nil
end

function ENT:GetScreenConfig()
	return RestVideo.Models.Get(self:GetModel()) or RestVideo.Models.Get(self.Model)
end

function ENT:IsCinema()
	return self.RestVideoCinema == true or self:GetScreenConfig().cinema == true or self:GetName() == "club_tv"
end

