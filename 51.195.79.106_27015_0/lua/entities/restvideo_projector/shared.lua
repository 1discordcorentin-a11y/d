-- oink.industries
-- lua source: lua/entities/restvideo_projector/shared.lua
ENT.Type = "anim"
ENT.Base = "restvideo_base"
ENT.PrintName = "RestVideo Projector"
ENT.Category = "RestVideo"
ENT.Spawnable = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.Model = "models/props/cs_office/projector.mdl"
ENT.SpawnClass = "restvideo_projector"

local screenConfig = {width = 16, height = 9}

function ENT:GetScreenConfig()
	return screenConfig
end

