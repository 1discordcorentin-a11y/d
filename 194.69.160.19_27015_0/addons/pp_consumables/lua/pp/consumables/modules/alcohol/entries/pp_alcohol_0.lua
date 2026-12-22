-- oink.industries
-- lua source: addons/pp_consumables/lua/pp/consumables/modules/alcohol/entries/pp_alcohol.lua
return function(...)
local project=include("darkrp/gamemode/core/bootstrap.lua")
if SERVER then include("darkrp/gamemode/core/permissions/sh_legacy_provider.lua")(project) end
project.RequirePhase("permissions")
project.RequirePhase("permissions")
if SERVER then project.RequirePhase("use_holds") end
PPAlcohol = PPAlcohol or {}
local files = {"sh_config.lua", "sh_core.lua", "sh_entities.lua"}
for _, name in ipairs(files) do
    if SERVER then AddCSLuaFile("pp/consumables/modules/alcohol/" .. name) end
    include("pp/consumables/modules/alcohol/" .. name)
end
if SERVER then
    AddCSLuaFile("pp/consumables/modules/alcohol/cl_station_menus.lua")
    AddCSLuaFile("pp/consumables/modules/alcohol/cl_bar.lua")
    AddCSLuaFile("pp/consumables/modules/alcohol/cl_effects.lua")
    AddCSLuaFile("pp/consumables/modules/alcohol/cl_interactions.lua")
    include("pp/consumables/modules/alcohol/sv_alcohol.lua")
    include("pp/consumables/modules/alcohol/sv_speech.lua")
    include("pp/consumables/modules/alcohol/sv_interactions.lua")
    resource.AddWorkshop("1759298467")
else
    include("pp/consumables/modules/alcohol/cl_station_menus.lua")
    include("pp/consumables/modules/alcohol/cl_bar.lua")
    include("pp/consumables/modules/alcohol/cl_effects.lua")
    include("pp/consumables/modules/alcohol/cl_interactions.lua")
end

end

