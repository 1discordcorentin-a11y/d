-- oink.industries
-- lua source: addons/pp_events/lua/pp/events/bootstrap.lua
if SERVER then
    AddCSLuaFile("autorun/pp_mini_events_loader.lua")
    AddCSLuaFile("autorun/sh_pp_weapon_gasmask.lua")
    AddCSLuaFile("entities/mw_infil/cl_init.lua")
    AddCSLuaFile("entities/mw_infil/shared.lua")
    AddCSLuaFile("entities/mw_infil_flare_thrown/cl_init.lua")
    AddCSLuaFile("entities/mw_infil_flare_thrown/shared.lua")
    AddCSLuaFile("entities/mw_infil_soundproxy.lua")
    AddCSLuaFile("entities/pp_minievent_fire/cl_init.lua")
    AddCSLuaFile("entities/pp_minievent_fire/shared.lua")
    AddCSLuaFile("entities/pp_minievent_gas/cl_init.lua")
    AddCSLuaFile("entities/pp_minievent_gas/shared.lua")
    AddCSLuaFile("entities/pp_minievent_vj_crew/cl_init.lua")
    AddCSLuaFile("entities/pp_minievent_vj_crew/shared.lua")
    AddCSLuaFile("entities/pp_minievent_vj_seat/cl_init.lua")
    AddCSLuaFile("entities/pp_minievent_vj_seat/shared.lua")
    AddCSLuaFile("pp/events/bootstrap.lua")
    AddCSLuaFile("pp/events/modules/events/cl_fire_editor_net.lua")
    AddCSLuaFile("pp/events/modules/events/cl_fire_oxygen.lua")
    AddCSLuaFile("pp/events/modules/events/cl_gas_models.lua")
    AddCSLuaFile("pp/events/modules/events/cl_hud.lua")
    AddCSLuaFile("pp/events/modules/events/cl_incidents.lua")
    AddCSLuaFile("pp/events/modules/events/cl_minigames.lua")
    AddCSLuaFile("pp/events/modules/events/entries/pp_mini_events_loader.lua")
    AddCSLuaFile("pp/events/modules/events/entries/sh_pp_weapon_gasmask.lua")
    AddCSLuaFile("pp/events/modules/events/sh_config.lua")
    AddCSLuaFile("pp/events/modules/events/sh_fire_requirements.lua")
    AddCSLuaFile("pp/events/modules/events/sh_incidents.lua")
    AddCSLuaFile("pp/events/modules/events/sh_minigames.lua")
    AddCSLuaFile("pp/events/modules/events/sh_point_confirmation.lua")
    AddCSLuaFile("pp/events/modules/events/sh_services.lua")
    AddCSLuaFile("weapons/gmod_tool/stools/pp_minievent_drone_path.lua")
    AddCSLuaFile("weapons/gmod_tool/stools/pp_minievent_fire_points.lua")
    AddCSLuaFile("weapons/gmod_tool/stools/pp_minievent_gas_points.lua")
end
local entries={
    ["963"]="pp/events/modules/events/entries/pp_mini_events_loader.lua",
    ["964"]="pp/events/modules/events/entries/server/sv_pp_mini_events_sam.lua",
    ["965"]="pp/events/modules/events/entries/sh_pp_weapon_gasmask.lua",
}
return function(key)
    local path=entries[key]
    if not path then error("pp_events unknown entry: "..tostring(key),0) end
    local result=include(path)
    if result~=true then error("pp_events incomplete entry: "..path,0) end
    return result
end

