-- oink.industries
-- lua source: lua/entities/restvideo_crt/shared.lua
ENT.Type = "anim"
ENT.Base = "restvideo_base"
ENT.PrintName = "RestVideo CRT TV"
ENT.Category = "RestVideo"
ENT.Spawnable = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.Model = "models/props/de_inferno/tv_monitor01.mdl"
ENT.SpawnClass = "restvideo_crt"

local screenConfig = {width = 14.190309, height = 10.049533}

function ENT:GetScreenConfig()
	return screenConfig
end

