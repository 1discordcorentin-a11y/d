-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/bootstrap.lua
local project = include("darkrp/gamemode/core/bootstrap.lua")
project.RequirePhase("ui")
local UI=PP.UI
if UI.ExtensionsLoaded then return end
local files={"cl_weapon_sections.lua","cl_sensor_hud.lua","cl_puzzles.lua","cl_challenges.lua","cl_devices.lua","cl_embedded.lua","cl_medical.lua","cl_signals.lua","cl_vision.lua","cl_night_vision.lua","cl_air_support.lua","cl_intro.lua","cl_satellite.lua","cl_hospitality.lua","cl_pack.lua","cl_tools.lua","cl_services.lua","cl_catalogs.lua","cl_relations.lua","cl_utilities.lua","cl_duplication.lua","cl_squad_signals.lua","cl_squad_windows.lua","cl_shield_settings.lua","cl_shield_telemetry.lua","cl_lighting_tools.lua","cl_lighting_screens.lua","cl_lighting_controls.lua","cl_lighting_editor.lua","cl_lighting_preview.lua","cl_lighting_transitions.lua","cl_spirits.lua","cl_raven_visions.lua","cl_refuge.lua","cl_archived_interfaces.lua"}
if SERVER then
    AddCSLuaFile("pp/interface/modules/panels/cl_equipment_dock.lua")
    AddCSLuaFile("pp/interface/modules/panels/cl_hud_theme.lua")
    for _,path in ipairs(files) do AddCSLuaFile("pp/interface/modules/panels/"..path) end
    UI.ExtensionsLoaded=true
    return
end
for _,path in ipairs(files) do include("pp/interface/modules/panels/"..path) end
include("pp/interface/modules/panels/cl_equipment_dock.lua")
UI.ExtensionsLoaded=true
hook.Run("PP.UI.ExtensionsReady",UI)

