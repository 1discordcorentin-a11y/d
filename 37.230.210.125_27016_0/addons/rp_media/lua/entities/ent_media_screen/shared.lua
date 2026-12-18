-- oink.industries
-- lua source: addons/rp_media/lua/entities/ent_media_screen/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = CLIENT and MEDIA and MEDIA.T and MEDIA.T("Screen") or "Screen"
ENT.Author = "media"
ENT.Category = "Media"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
  self:NetworkVar("Entity", 0, "owning_ent")
end

