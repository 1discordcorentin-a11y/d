-- oink.industries
-- lua source: addons/pp_events/lua/pp/events/modules/events/entries/pp_mini_events_loader.lua
local project=include("darkrp/gamemode/core/bootstrap.lua")
project.RequirePhase("demand")
project.RequirePhase("critical")
PPMiniEvents = PPMiniEvents or {}

if SERVER then
    AddCSLuaFile("pp/events/modules/events/sh_config.lua")
    AddCSLuaFile("pp/events/modules/events/sh_services.lua")
    AddCSLuaFile("pp/events/modules/events/cl_hud.lua")
    AddCSLuaFile("pp/events/modules/events/cl_fire_oxygen.lua")
    AddCSLuaFile("pp/events/modules/events/sh_incidents.lua")
    AddCSLuaFile("pp/events/modules/events/sh_fire_requirements.lua")
    AddCSLuaFile("pp/events/modules/events/cl_incidents.lua")
    AddCSLuaFile("pp/events/modules/events/cl_gas_models.lua")
    AddCSLuaFile("pp/events/modules/events/sh_point_confirmation.lua")
    AddCSLuaFile("pp/events/modules/events/sh_minigames.lua")
    AddCSLuaFile("pp/events/modules/events/cl_minigames.lua")
    AddCSLuaFile("pp/events/modules/events/cl_fire_editor_net.lua")

    resource.AddWorkshop("2606419395")
    resource.AddWorkshop("2195828192")
end

include("pp/events/modules/events/sh_config.lua")
include("pp/events/modules/events/sh_services.lua")
include("pp/events/modules/events/sh_incidents.lua")
include("pp/events/modules/events/sh_fire_requirements.lua")
include("pp/events/modules/events/sh_minigames.lua")
include("pp/events/modules/events/sh_point_confirmation.lua")

local fireEventConfig = PPMiniEvents.Config and PPMiniEvents.Config.FireOutbreak or {}
local miniEventSounds = PPMiniEvents.Config and PPMiniEvents.Config.Sounds or {}
PPMiniEvents.FireAlarmSoundName = "PPMiniEvents.FireAlarmSpatial"
sound.Add({
    name = PPMiniEvents.FireAlarmSoundName,
    channel = CHAN_STATIC,
    volume = 1,
    level = math.max(60, tonumber(fireEventConfig.FireAlarmSoundLevel) or 95),
    pitch = 100,
    sound = tostring(miniEventSounds.FireAlarm or "ambient/alarms/alarm1.wav")
})

local reconConfig = PPMiniEvents.Config and PPMiniEvents.Config.ReconDrone or {}
if tostring(reconConfig.Model or "") ~= "" then util.PrecacheModel(reconConfig.Model) end
for _, definition in pairs((reconConfig.Deployment or {}).NPCDefinitions or {}) do
    if tostring(definition.Model or "") ~= "" then util.PrecacheModel(definition.Model) end
end

if SERVER then
    include("pp/events/modules/events/sv_core.lua")
    include("pp/events/modules/events/sv_fire_editor_net.lua")
    include("pp/events/modules/events/sv_fire_oxygen.lua")
    include("pp/events/modules/events/sv_minigames.lua")
    include("pp/events/modules/events/sv_gas.lua")
    include("pp/events/modules/events/sv_power.lua")
else
    include("pp/events/modules/events/cl_fire_editor_net.lua")
    include("pp/events/modules/events/cl_hud.lua")
    include("pp/events/modules/events/cl_fire_oxygen.lua")
    include("pp/events/modules/events/cl_gas_models.lua")
    include("pp/events/modules/events/cl_minigames.lua")
    include("pp/events/modules/events/cl_incidents.lua")
end

return true

