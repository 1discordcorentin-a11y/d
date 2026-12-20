-- oink.industries
-- lua source: addons/pulse_poses/lua/autorun/pulse_poses_init.lua
AddCSLuaFile("pulse_poses/sh_config.lua")
AddCSLuaFile("pulse_poses/cl_menu.lua")

include("pulse_poses/sh_config.lua")

if SERVER then
    include("pulse_poses/sv_poses.lua")
else
    include("pulse_poses/cl_menu.lua")
end

