-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/support/entries/pp_lvs_support.lua
local project=include("darkrp/gamemode/core/bootstrap.lua")
if SERVER then project.RequirePhase("critical") end
PPLVSSupport=PPLVSSupport or {}
if SERVER then
    AddCSLuaFile("pp/lvs/modules/support/entries/pp_lvs_support.lua")
    AddCSLuaFile("pp/lvs/modules/support/cl_maintenance.lua")
    include("pp/lvs/modules/support/sv_exit.lua")
    include("pp/lvs/modules/support/sv_maintenance.lua")
else
    include("pp/lvs/modules/support/cl_maintenance.lua")
end

return true

