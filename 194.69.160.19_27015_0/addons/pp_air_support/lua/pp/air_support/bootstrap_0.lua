-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/bootstrap.lua
if SERVER then
    AddCSLuaFile("autorun/02_pp_air_support_loader.lua")
    AddCSLuaFile("effects/pp_500kg_blast/init.lua")
    AddCSLuaFile("effects/pp_air_bomb_blast/init.lua")
    AddCSLuaFile("entities/artillery_he/cl_init.lua")
    AddCSLuaFile("entities/artillery_he/shared.lua")
    AddCSLuaFile("entities/artillery_se/cl_init.lua")
    AddCSLuaFile("entities/artillery_se/shared.lua")
    AddCSLuaFile("entities/mortar_bomb_shell/cl_init.lua")
    AddCSLuaFile("entities/mortar_bomb_shell/shared.lua")
    AddCSLuaFile("entities/mortar_fire_shell/cl_init.lua")
    AddCSLuaFile("entities/mortar_fire_shell/shared.lua")
    AddCSLuaFile("entities/pp_air_support_bomb.lua")
    AddCSLuaFile("entities/pp_air_support_marker.lua")
    AddCSLuaFile("pp/air_support/bootstrap.lua")
    AddCSLuaFile("pp/air_support/modules/strikes/client/cl_airdrop_vfx.lua")
    AddCSLuaFile("pp/air_support/modules/strikes/client/cl_kmas_core.lua")
    AddCSLuaFile("pp/air_support/modules/strikes/client/cl_pp_500kg.lua")
    AddCSLuaFile("pp/air_support/modules/strikes/client/cl_pp_air_support_state.lua")
    AddCSLuaFile("pp/air_support/modules/strikes/client/cl_pp_airdrop_motion.lua")
    AddCSLuaFile("pp/air_support/modules/strikes/load.lua")
    AddCSLuaFile("pp/air_support/modules/strikes/sh_mission_contract.lua")
    AddCSLuaFile("pp/air_support/modules/strikes/shared/sh_config.lua")
    AddCSLuaFile("pp/air_support/modules/strikes/shared/sh_kmas_core.lua")
    AddCSLuaFile("pp/air_support/modules/strikes/shared/sh_pp_air_support_core.lua")
    AddCSLuaFile("pp/air_support/modules/strikes/shared/sh_pp_air_vehicle_hp.lua")
    AddCSLuaFile("pp/air_support/modules/strikes/shared/sh_pp_bomb_fx.lua")
    AddCSLuaFile("pp/air_support/modules/strikes/shared/sh_pp_plane_flight.lua")
    AddCSLuaFile("pp/air_support/modules/strikes/shared/sh_pp_remote_view_prone.lua")
    AddCSLuaFile("weapons/weapon_aas_tablet.lua")
    AddCSLuaFile("weapons/weapon_aas_tablet_staff.lua")
end
local entries={
    ["290"]="pp/air_support/modules/strikes/load.lua",
}
return function(key)
    local path=entries[key]
    if not path then error("pp_air_support unknown entry: "..tostring(key),0) end
    local result=include(path)
    if key=="290" then
        if result~=PPAirSupport or not result.LoaderState or result.LoaderState.status~="loaded" then error("pp_air_support incomplete strikes",0) end
        return result
    end
    if result~=true then error("pp_air_support incomplete entry: "..path,0) end
    return result
end

