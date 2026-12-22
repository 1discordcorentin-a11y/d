-- oink.industries
-- lua source: addons/pp_air_support/lua/autorun/02_pp_air_support_loader.lua
if SERVER then AddCSLuaFile("pp/air_support/bootstrap.lua") AddCSLuaFile("autorun/02_pp_air_support_loader.lua") AddCSLuaFile("pp/air_support/modules/strikes/load.lua") end
return include("pp/air_support/bootstrap.lua")("290")

