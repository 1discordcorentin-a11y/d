-- oink.industries
-- lua source: addons/pp_integrations/lua/pp/integrations/modules/character_models/bootstrap.lua
local project = include("darkrp/gamemode/core/bootstrap.lua")
if SERVER then include("darkrp/gamemode/core/permissions/sh_legacy_provider.lua")(project) end
project.RequirePhase("permissions")
project.RequirePhase("runtime")
if SERVER then
    AddCSLuaFile("pp/integrations/modules/character_models/cl_k9_legs.lua")
    if file.Exists("materials/pp_brand/logo.png", "GAME") then
        resource.AddFile("materials/pp_brand/logo.png")
    end

else
    include("pp/integrations/modules/character_models/cl_k9_legs.lua")
end
return true

