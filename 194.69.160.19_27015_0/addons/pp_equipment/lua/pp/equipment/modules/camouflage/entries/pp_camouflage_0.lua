-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/camouflage/entries/pp_camouflage.lua
return function(...)
if SERVER then
    AddCSLuaFile("pp/equipment/modules/camouflage/entries/pp_camouflage.lua")

    local resources = {
        "sound/camo_on.mp3",
        "sound/camo_off.mp3"
    }

    for _, path in ipairs(resources) do
        resource.AddFile(path)
    end
end

if PP_Camouflage and PP_Camouflage.Runtime then return end
if SERVER then AddCSLuaFile("pp/equipment/modules/camouflage/sh_config.lua") end
if SERVER then AddCSLuaFile("pp/equipment/modules/camouflage/sh_api.lua") end
if SERVER then AddCSLuaFile("pp/equipment/modules/camouflage/sh_visuals.lua") end
if SERVER then AddCSLuaFile("pp/equipment/modules/camouflage/sh_runtime.lua") end
if SERVER then AddCSLuaFile("pp/equipment/modules/camouflage/sh_weapon.lua") end
if SERVER then AddCSLuaFile("pp/equipment/modules/camouflage/cl_hud.lua") end
local WEAPON_CLASS,NET_ACTIVE,NET_TRANSITION_START,NET_COOLDOWN_END,DEFAULT_TRANSITION_DURATION,DEFAULT_COOLDOWN_DURATION,MOVE_REVEAL_SPEED_SQR,BOT_REVEAL_DELAY,BOT_VIEW_CHECK_INTERVAL,BOT_VIEW_DISTANCE,BOT_VIEW_DOT,NET_BOT_EXPOSED,ALPHA_VISIBLE,ALPHA_CLOAKED,ALPHA_MOVING,GetTransitionDuration,GetCooldownDuration,IsCamoWeapon,GetCamoWeapon=include("pp/equipment/modules/camouflage/sh_api.lua")()
local CaptureEntityVisuals,RestoreEntityVisuals,SetEntityAlpha,ResetWeaponVisuals,SetPlayerCloakAlpha,ResetPlayerVisuals,ResetPlayerCloakState=include("pp/equipment/modules/camouflage/sh_visuals.lua")(WEAPON_CLASS,NET_ACTIVE,NET_TRANSITION_START,NET_COOLDOWN_END,DEFAULT_TRANSITION_DURATION,DEFAULT_COOLDOWN_DURATION,MOVE_REVEAL_SPEED_SQR,BOT_REVEAL_DELAY,BOT_VIEW_CHECK_INTERVAL,BOT_VIEW_DISTANCE,BOT_VIEW_DOT,NET_BOT_EXPOSED,ALPHA_VISIBLE,ALPHA_CLOAKED,ALPHA_MOVING,GetTransitionDuration,GetCooldownDuration,IsCamoWeapon,GetCamoWeapon)
PP_Camouflage.Runtime={WEAPON_CLASS,NET_ACTIVE,NET_TRANSITION_START,NET_COOLDOWN_END,DEFAULT_TRANSITION_DURATION,DEFAULT_COOLDOWN_DURATION,MOVE_REVEAL_SPEED_SQR,BOT_REVEAL_DELAY,BOT_VIEW_CHECK_INTERVAL,BOT_VIEW_DISTANCE,BOT_VIEW_DOT,NET_BOT_EXPOSED,ALPHA_VISIBLE,ALPHA_CLOAKED,ALPHA_MOVING,GetTransitionDuration,GetCooldownDuration,IsCamoWeapon,GetCamoWeapon,CaptureEntityVisuals,RestoreEntityVisuals,SetEntityAlpha,ResetWeaponVisuals,SetPlayerCloakAlpha,ResetPlayerVisuals,ResetPlayerCloakState}
include("pp/equipment/modules/camouflage/sh_runtime.lua")(WEAPON_CLASS,NET_ACTIVE,NET_TRANSITION_START,NET_COOLDOWN_END,DEFAULT_TRANSITION_DURATION,DEFAULT_COOLDOWN_DURATION,MOVE_REVEAL_SPEED_SQR,BOT_REVEAL_DELAY,BOT_VIEW_CHECK_INTERVAL,BOT_VIEW_DISTANCE,BOT_VIEW_DOT,NET_BOT_EXPOSED,ALPHA_VISIBLE,ALPHA_CLOAKED,ALPHA_MOVING,GetTransitionDuration,GetCooldownDuration,IsCamoWeapon,GetCamoWeapon,CaptureEntityVisuals,RestoreEntityVisuals,SetEntityAlpha,ResetWeaponVisuals,SetPlayerCloakAlpha,ResetPlayerVisuals,ResetPlayerCloakState)
if CLIENT then include("pp/equipment/modules/camouflage/cl_hud.lua")(WEAPON_CLASS,NET_ACTIVE,NET_TRANSITION_START,NET_COOLDOWN_END,DEFAULT_TRANSITION_DURATION,DEFAULT_COOLDOWN_DURATION,MOVE_REVEAL_SPEED_SQR,BOT_REVEAL_DELAY,BOT_VIEW_CHECK_INTERVAL,BOT_VIEW_DISTANCE,BOT_VIEW_DOT,NET_BOT_EXPOSED,ALPHA_VISIBLE,ALPHA_CLOAKED,ALPHA_MOVING,GetTransitionDuration,GetCooldownDuration,IsCamoWeapon,GetCamoWeapon,CaptureEntityVisuals,RestoreEntityVisuals,SetEntityAlpha,ResetWeaponVisuals,SetPlayerCloakAlpha,ResetPlayerVisuals,ResetPlayerCloakState) end
if SERVER then
hook.Add("Aden_DC_BeforeCharacterSelected","PP.Camouflage.Selection",function(ply)
if IsValid(ply) and (ply:GetNWBool(NET_ACTIVE,false) or ply:GetNWFloat(NET_TRANSITION_START,0)>0 or ply.PP_CamoVisualsApplied) then ResetPlayerCloakState(ply,true) end
end)
end

end

