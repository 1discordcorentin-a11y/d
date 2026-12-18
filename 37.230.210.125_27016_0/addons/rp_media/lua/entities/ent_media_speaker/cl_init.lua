-- oink.industries
-- lua source: addons/rp_media/lua/entities/ent_media_speaker/cl_init.lua
include("shared.lua")

function ENT:Draw()
  MEDIA.DrawSpeaker(self)
end

