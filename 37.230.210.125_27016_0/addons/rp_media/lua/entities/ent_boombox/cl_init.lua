-- oink.industries
-- lua source: addons/rp_media/lua/entities/ent_boombox/cl_init.lua
include("shared.lua")

function ENT:Draw()
  MEDIA.DrawRadio(self)
end

