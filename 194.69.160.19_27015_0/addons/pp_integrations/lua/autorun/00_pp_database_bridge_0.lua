-- oink.industries
-- lua source: addons/pp_integrations/lua/autorun/00_pp_database_bridge.lua
if SERVER then AddCSLuaFile() end
return include("pp/integrations/bootstrap.lua").DatabaseEnvironment()

