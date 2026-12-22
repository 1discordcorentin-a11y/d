-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/view/entry_shared.lua
if SERVER then
    AddCSLuaFile("pp/communications/modules/view/entry_shared.lua")
    for _,name in ipairs({"sh_access","sh_audio","cl_camera","cl_hud"}) do AddCSLuaFile("pp/communications/modules/view/"..name..".lua") end
end
include("pp/communications/modules/view/sh_access.lua")
if SERVER then
    include("pp/communications/modules/view/sv_sessions.lua").Install(PP_SquadView)
else
    local context=include("pp/communications/modules/view/cl_camera.lua").Install(PP_SquadView)
    include("pp/communications/modules/view/cl_hud.lua").Install(PP_SquadView,context)
end
include("pp/communications/modules/view/sh_audio.lua")
return true

