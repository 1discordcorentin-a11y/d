-- oink.industries
-- lua source: addons/pp_integrations/lua/autorun/sh_pp_model_compat.lua
if SERVER then AddCSLuaFile() end
return include("pp/integrations/bootstrap.lua").ModelCompatibility()

