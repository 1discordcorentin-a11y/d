-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/cinematic/entry_shared.lua
if SERVER then
    AddCSLuaFile("pp/interface/modules/cinematic/entry_shared.lua")
    for _,name in ipairs({"sh_config","sh_state","cl_player","cl_flow"}) do AddCSLuaFile("pp/interface/modules/cinematic/"..name..".lua") end
end
include("pp/interface/modules/cinematic/sh_config.lua")
include("pp/interface/modules/cinematic/sh_state.lua")
if SERVER then
    include("pp/interface/modules/cinematic/sv_storage.lua")
    include("pp/interface/modules/cinematic/sv_sessions.lua")
else
    include("pp/interface/modules/cinematic/cl_player.lua")
    include("pp/interface/modules/cinematic/cl_flow.lua")
end
return true

