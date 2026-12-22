-- oink.industries
-- lua source: addons/pp_access/lua/autorun/pp_access_loader.lua
if SERVER then AddCSLuaFile("pp/access/bootstrap.lua") AddCSLuaFile("autorun/pp_access_loader.lua") AddCSLuaFile("pp/access/modules/doors/entries/pp_access_loader.lua") end
return include("pp/access/bootstrap.lua")("223")

