-- oink.industries
-- lua source: addons/rp_media/lua/autorun/client/media_load.lua


for _, path in ipairs(include("media/sh_files.lua")) do
  if file.Exists(path, "LUA") then include(path) end
end

scripted_ents.Alias("ent_radio_screen", "ent_media_screen")

