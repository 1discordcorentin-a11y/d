-- oink.industries
-- lua source: addons/pp_integrations/lua/autorun/pp_core_loader.lua
if SERVER then AddCSLuaFile() end
return include("pp/integrations/bootstrap.lua").CharacterModels()

