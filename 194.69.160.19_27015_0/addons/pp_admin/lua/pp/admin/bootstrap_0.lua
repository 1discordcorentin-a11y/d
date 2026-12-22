-- oink.industries
-- lua source: addons/pp_admin/lua/pp/admin/bootstrap.lua
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("pp/admin/modules/rooms/bootstrap.lua")
    AddCSLuaFile("pp/admin/modules/rooms/cl_rooms.lua")
    AddCSLuaFile("pp/admin/modules/rooms/sh_contract.lua")
    AddCSLuaFile("pp/admin/modules/teams/bootstrap.lua")
    AddCSLuaFile("pp/admin/modules/teams/cl_menu.lua")
    AddCSLuaFile("pp/admin/modules/teams/sh_config.lua")
    AddCSLuaFile("pp/admin/modules/warnings/bootstrap.lua")
    AddCSLuaFile("pp/admin/modules/warnings/cl_warnings.lua")
    AddCSLuaFile("pp/admin/modules/warnings/sh_contract.lua")
end
local M = {}
function M.Rooms()
    return include("pp/admin/modules/rooms/bootstrap.lua")
end
function M.Teams()
    return include("pp/admin/modules/teams/bootstrap.lua")
end
function M.Warnings()
    return include("pp/admin/modules/warnings/bootstrap.lua")
end
return M

