-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/bootstrap.lua
if SERVER then
    AddCSLuaFile("autorun/client/cl_collision_alert.lua")
    AddCSLuaFile("autorun/client/cl_pp_lvs_camera.lua")
    AddCSLuaFile("autorun/client/cl_pp_lvs_occupants.lua")
    AddCSLuaFile("autorun/client/cl_pp_lvs_visual_budget.lua")
    AddCSLuaFile("autorun/client/cl_pp_vehicle_scale.lua")
    AddCSLuaFile("autorun/pp_lvs_support.lua")
    AddCSLuaFile("autorun/pp_lvs_wrecks.lua")
    AddCSLuaFile("autorun/sh_pp_lvs_gunner.lua")
    AddCSLuaFile("autorun/sh_pp_lvs_staff_lock.lua")
    AddCSLuaFile("autorun/sh_pp_m1151_ammo.lua")
    AddCSLuaFile("autorun/sh_spectre_charger_overhaul.lua")
    AddCSLuaFile("autorun/zz_pp_air_mobility.lua")
    AddCSLuaFile("autorun/zz_pp_lvs_crash_safety.lua")
    AddCSLuaFile("effects/pp_lvs_crash_trail.lua")
    AddCSLuaFile("entities/pp_heli_rope.lua")
    AddCSLuaFile("entities/pp_parachute_canopy.lua")
    AddCSLuaFile("entities/pp_parachute_pack.lua")
    AddCSLuaFile("pp/lvs/bootstrap.lua")
    AddCSLuaFile("pp/lvs/modules/teams/sh_relations.lua")
    AddCSLuaFile("pp/lvs/modules/air_targeting/entries/sh_pp_lvs_staff_lock.lua")
    AddCSLuaFile("pp/lvs/modules/chargers/cl_presentation.lua")
    AddCSLuaFile("pp/lvs/modules/chargers/entries/sh_spectre_charger_overhaul.lua")
    AddCSLuaFile("pp/lvs/modules/chargers/sh_config.lua")
    AddCSLuaFile("pp/lvs/modules/chargers/sh_services.lua")
    AddCSLuaFile("pp/lvs/modules/collision_alert/client/cl_audio.lua")
    AddCSLuaFile("pp/lvs/modules/collision_alert/client/cl_hud.lua")
    AddCSLuaFile("pp/lvs/modules/collision_alert/client/cl_scan.lua")
    AddCSLuaFile("pp/lvs/modules/collision_alert/entries/client/cl_collision_alert.lua")
    AddCSLuaFile("pp/lvs/modules/crash/cl_camera.lua")
    AddCSLuaFile("pp/lvs/modules/crash/entries/zz_pp_lvs_crash_safety.lua")
    AddCSLuaFile("pp/lvs/modules/crash/sh_config.lua")
    AddCSLuaFile("pp/lvs/modules/mobility/cl_hud.lua")
    AddCSLuaFile("pp/lvs/modules/mobility/entries/zz_pp_air_mobility.lua")
    AddCSLuaFile("pp/lvs/modules/mobility/sh_config.lua")
    AddCSLuaFile("pp/lvs/modules/mobility/sh_lvs_weapon.lua")
    AddCSLuaFile("pp/lvs/modules/mobility/sh_parachute.lua")
    AddCSLuaFile("pp/lvs/modules/mobility/sh_rope.lua")
    AddCSLuaFile("pp/lvs/modules/quality/client/cl_hummer_scale.lua")
    AddCSLuaFile("pp/lvs/modules/quality/entries/client/cl_pp_lvs_camera.lua")
    AddCSLuaFile("pp/lvs/modules/quality/entries/client/cl_pp_lvs_occupants.lua")
    AddCSLuaFile("pp/lvs/modules/quality/entries/sh_pp_lvs_gunner.lua")
    AddCSLuaFile("pp/lvs/modules/quality/entries/sh_pp_m1151_ammo.lua")
    AddCSLuaFile("pp/lvs/modules/support/cl_maintenance.lua")
    AddCSLuaFile("pp/lvs/modules/support/entries/pp_lvs_support.lua")
    AddCSLuaFile("pp/lvs/modules/visual_budget/client/cl_lvs.lua")
    AddCSLuaFile("pp/lvs/modules/visual_budget/client/cl_performance_adapter.lua")
    AddCSLuaFile("pp/lvs/modules/wrecks/sh_lvs_wrecks.lua")
end
if not PPLVSTeams or not PPLVSTeams.Relation then
    if include("pp/lvs/modules/teams/sh_relations.lua") ~= true then error("pp_lvs incomplete team rules", 0) end
end
if SERVER and (not PPVehicleAccess or PPVehicleAccess.Owner ~= "pp_lvs" or not PPVehicleAccess.Ready) then
    if include("pp/lvs/modules/teams/sh_k9_seats.lua") ~= true then error("pp_lvs incomplete vehicle access", 0) end
end
local entries={
    ["279"]="pp/lvs/modules/mobility/entries/zz_pp_air_mobility.lua",
    ["386"]="pp/lvs/modules/collision_alert/entries/client/cl_collision_alert.lua",
    ["387"]="pp/lvs/modules/collision_alert/entries/server/sv_collision_alert_resources.lua",
    ["561"]="pp/lvs/modules/quality/client/cl_hummer_scale.lua",
    ["580"]="pp/lvs/modules/chargers/entries/server/sv_spectre_charger_persistence.lua",
    ["581"]="pp/lvs/modules/chargers/entries/sh_spectre_charger_overhaul.lua",
    ["912"]="pp/lvs/modules/air_targeting/entries/server/sv_pp_ah64_targets.lua",
    ["913"]="pp/lvs/modules/air_targeting/entries/sh_pp_lvs_staff_lock.lua",
    ["914"]="pp/lvs/modules/cabin_access/entries/server/sv_pp_lvs_cabin_access.lua",
    ["915"]="pp/lvs/modules/crash/entries/zz_pp_lvs_crash_safety.lua",
    ["920"]="pp/lvs/modules/quality/entries/client/cl_pp_lvs_camera.lua",
    ["921"]="pp/lvs/modules/quality/entries/client/cl_pp_lvs_occupants.lua",
    ["922"]="pp/lvs/modules/quality/entries/server/sv_pp_lvs_unlimited_fuel.lua",
    ["923"]="pp/lvs/modules/quality/entries/sh_pp_lvs_gunner.lua",
    ["924"]="pp/lvs/modules/quality/entries/sh_pp_m1151_ammo.lua",
    ["925"]="pp/lvs/modules/support/entries/pp_lvs_support.lua",
    ["929"]="pp/lvs/modules/teams/entries/server/sv_pp_lvs_teams.lua",
}
return function(key)
    local path=entries[key]
    if not path then error("pp_lvs unknown entry: "..tostring(key),0) end
    local result=include(path)
    if result~=true then error("pp_lvs incomplete entry: "..path,0) end
    return result
end

