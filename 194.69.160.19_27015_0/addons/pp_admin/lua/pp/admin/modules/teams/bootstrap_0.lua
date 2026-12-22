-- oink.industries
-- lua source: addons/pp_admin/lua/pp/admin/modules/teams/bootstrap.lua
PPStaffTeams = PPStaffTeams or {}

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("pp/admin/modules/teams/sh_config.lua")
    AddCSLuaFile("pp/admin/modules/teams/cl_menu.lua")
end

include("pp/admin/modules/teams/sh_config.lua")

if SERVER then
    include("pp/admin/modules/teams/sv_teams.lua")
else
    include("pp/admin/modules/teams/cl_menu.lua")
end

