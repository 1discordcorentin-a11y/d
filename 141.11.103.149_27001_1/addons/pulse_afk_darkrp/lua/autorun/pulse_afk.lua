-- oink.industries
-- lua source: addons/pulse_afk_darkrp/lua/autorun/pulse_afk.lua
PulseAfk = PulseAfk or {}

if SERVER then
    AddCSLuaFile("pulse_afk/cl_afk.lua")
    AddCSLuaFile("pulse_afk/cl_antiafk.lua")
    include("pulse_afk/sv_config.lua")
    include("pulse_afk/sv_afk.lua")
else
    include("pulse_afk/cl_afk.lua")
    include("pulse_afk/cl_antiafk.lua")
end

MsgC(Color(255, 79, 139), "[Pulse AFK] ", color_white, "charge (" .. (SERVER and "serveur" or "client") .. ")\n")

