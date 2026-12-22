-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/police/search/entries/sh_pp_fouille.lua
return function(...)
local ppProject = include("darkrp/gamemode/core/bootstrap.lua")
if SERVER then include("darkrp/gamemode/core/permissions/sh_legacy_provider.lua")(ppProject) end
ppProject.RequirePhase("permissions")
ppProject.RequirePhase("runtime")
ppProject.RequirePhase("characters_catalogue")
if SERVER then ppProject.RequirePhase("characters_server") end
PPFouille = PPFouille or {}
if SERVER then
    AddCSLuaFile("pp/equipment/modules/police/search/sh_context.lua")
    AddCSLuaFile("pp/equipment/modules/police/search/sh_config.lua")
    AddCSLuaFile("pp/equipment/modules/police/search/cl_menu.lua")
end
include("pp/equipment/modules/police/search/sh_context.lua")
include("pp/equipment/modules/police/search/sh_config.lua")
if SERVER then include("pp/equipment/modules/police/search/sv_search.lua") else include("pp/equipment/modules/police/search/cl_menu.lua") end

end

