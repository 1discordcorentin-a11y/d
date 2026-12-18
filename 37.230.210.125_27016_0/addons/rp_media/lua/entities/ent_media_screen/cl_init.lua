-- oink.industries
-- lua source: addons/rp_media/lua/entities/ent_media_screen/cl_init.lua
include("shared.lua")

function ENT:Draw()
  self:DrawModel()
end

function ENT:DrawTranslucent()
  MEDIA.DrawScreen(self)
end

