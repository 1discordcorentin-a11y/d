-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/arrival/entry_shared.lua
if SERVER then
    AddCSLuaFile("pp/interface/modules/arrival/entry_shared.lua")
    AddCSLuaFile("pp/interface/modules/arrival/sh_config.lua")
    AddCSLuaFile("pp/interface/modules/arrival/sh_logic.lua")
    AddCSLuaFile("pp/interface/modules/arrival/cl_intro.lua")
    AddCSLuaFile("pp/interface/modules/arrival/cl_audio.lua")
end
include("pp/interface/modules/arrival/sh_config.lua")
include("pp/interface/modules/arrival/sh_logic.lua")
if CLIENT then include("pp/interface/modules/arrival/cl_intro.lua") end
return true

