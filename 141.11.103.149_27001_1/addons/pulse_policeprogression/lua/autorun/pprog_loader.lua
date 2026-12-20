-- oink.industries
-- lua source: addons/pulse_policeprogression/lua/autorun/pprog_loader.lua
PPROG = PPROG or {}

if SERVER then
    AddCSLuaFile("pprog/sh_config.lua")
    AddCSLuaFile("pprog/sh_armory.lua")
    AddCSLuaFile("pprog/cl_pprog.lua")
    AddCSLuaFile("pprog/cl_armory.lua")
    include("pprog/sh_config.lua")
    include("pprog/sh_armory.lua")
    include("pprog/sv_pprog.lua")
    include("pprog/sv_armory.lua")
else
    include("pprog/sh_config.lua")
    include("pprog/sh_armory.lua")
    include("pprog/cl_pprog.lua")
    include("pprog/cl_armory.lua")
end

