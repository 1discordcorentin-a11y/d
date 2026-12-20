-- oink.industries
-- lua source: addons/pulse_staff/lua/autorun/pulse_staff.lua
PulseStaff = PulseStaff or {}

if SERVER then
    AddCSLuaFile("pulse_staff/sh_config.lua")
    AddCSLuaFile("pulse_staff/cl_rageui.lua")
    AddCSLuaFile("pulse_staff/cl_menu.lua")
    AddCSLuaFile("pulse_staff/cl_esp.lua")
    AddCSLuaFile("pulse_staff/cl_hud.lua")
    AddCSLuaFile("pulse_staff/cl_owners.lua")
    include("pulse_staff/sh_config.lua")
    include("pulse_staff/sv_main.lua")
    include("pulse_staff/sv_perms.lua")
else
    include("pulse_staff/sh_config.lua")
    include("pulse_staff/cl_rageui.lua")
    include("pulse_staff/cl_menu.lua")
    include("pulse_staff/cl_esp.lua")
    include("pulse_staff/cl_hud.lua")
    include("pulse_staff/cl_owners.lua")
end
