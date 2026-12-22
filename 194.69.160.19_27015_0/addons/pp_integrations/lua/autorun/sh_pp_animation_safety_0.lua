-- oink.industries
-- lua source: addons/pp_integrations/lua/autorun/sh_pp_animation_safety.lua
if SERVER then AddCSLuaFile() end
return include("pp/integrations/bootstrap.lua").AnimationSafety()

