-- oink.industries
-- lua source: addons/rp_media/lua/entities/ent_media_speaker/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = CLIENT and MEDIA and MEDIA.T and MEDIA.T("Speaker") or "Speaker"
ENT.Author = "media"
ENT.Category = "Media"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
  self:NetworkVar("Entity", 0, "owning_ent")
end

