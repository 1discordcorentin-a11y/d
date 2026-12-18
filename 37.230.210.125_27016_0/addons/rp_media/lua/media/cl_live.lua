-- oink.industries
-- lua source: addons/rp_media/lua/media/cl_live.lua
MEDIA.Live = MEDIA.Live or {
  channels = {},
  heard = setmetatable({}, { __mode = "k" }),
  screens = {},
}

