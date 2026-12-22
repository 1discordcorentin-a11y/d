-- oink.industries
-- lua source: addons/pp_access/lua/pp/access/modules/doors/entries/pp_access_loader.lua
local project=include("darkrp/gamemode/core/bootstrap.lua")
project.RequirePhase("demand")
project.RequirePhase("critical")
PPAccess = PPAccess or {}

if SERVER then
    AddCSLuaFile("pp/access/modules/doors/sh_config.lua")
    AddCSLuaFile("pp/access/modules/doors/sh_services.lua")
    AddCSLuaFile("pp/access/modules/doors/sh_admin_contract.lua")
    AddCSLuaFile("pp/access/modules/doors/cl_access.lua")
    AddCSLuaFile("pp/access/modules/doors/cl_hacking.lua")
    AddCSLuaFile("pp/access/modules/doors/cl_admin.lua")

    include("pp/access/modules/doors/sh_config.lua")
    include("pp/access/modules/doors/sh_services.lua")
    include("pp/access/modules/doors/sh_admin_contract.lua")
    include("pp/access/modules/doors/sv_access.lua")
    include("pp/access/modules/doors/sv_domain_api.lua")
    include("pp/access/modules/doors/sv_hacking.lua")
else
    include("pp/access/modules/doors/sh_config.lua")
    include("pp/access/modules/doors/sh_services.lua")
    include("pp/access/modules/doors/sh_admin_contract.lua")
    include("pp/access/modules/doors/cl_access.lua")
    include("pp/access/modules/doors/cl_hacking.lua")
    include("pp/access/modules/doors/cl_admin.lua")
end

return true

