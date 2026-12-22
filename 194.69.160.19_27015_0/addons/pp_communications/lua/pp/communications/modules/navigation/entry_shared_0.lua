-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/navigation/entry_shared.lua
local project = include("darkrp/gamemode/core/bootstrap.lua")
if SERVER then include("darkrp/gamemode/core/permissions/sh_legacy_provider.lua")(project) end
project.RequirePhase("permissions")
project.RequirePhase("target_classification")
local PF=PPGM.TargetClassification
PF.Version="2.1.2-pp"
if SERVER then AddCSLuaFile("pp/communications/modules/navigation/entry_shared.lua") end
local files={"sh_config.lua","sh_helpers.lua","sh_device.lua","sh_markers.lua","cl_status_stream.lua","cl_device.lua","cl_presentation.lua"}
if SERVER then for _,name in ipairs(files) do AddCSLuaFile("pp/communications/modules/navigation/"..name) end end
include("pp/communications/modules/navigation/sh_config.lua")
local context=include("pp/communications/modules/navigation/sh_helpers.lua")
include("pp/communications/modules/navigation/sh_device.lua")(context)
include("pp/communications/modules/navigation/sh_markers.lua")(context)
if SERVER then
    local server=include("pp/communications/modules/navigation/sv_markers.lua")(context)
    context.Notify=server.Notify
    include("pp/communications/modules/navigation/sv_admin.lua")(context)
end
include(SERVER and "pp/communications/modules/navigation/sv_status_stream.lua" or "pp/communications/modules/navigation/cl_status_stream.lua")
if CLIENT then
    local view=include("pp/communications/modules/navigation/cl_device.lua")(context)
    for key,value in pairs(view) do context[key]=value end
    include("pp/communications/modules/navigation/cl_presentation.lua")(context)
end
PF.ExtensionReady=true
hook.Run("PPPathfinder.Ready",PF)
return true

