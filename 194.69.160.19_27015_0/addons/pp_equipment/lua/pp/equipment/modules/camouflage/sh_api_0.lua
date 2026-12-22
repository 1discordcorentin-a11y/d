-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/camouflage/sh_api.lua
return function()
local WEAPON_CLASS = "weapon_camouflage_optique"
local NET_ACTIVE = "CloakActive"
local NET_TRANSITION_START = "CloakTransitionStart"
local NET_COOLDOWN_END = "CloakCooldownEnd"

local Config = include("pp/equipment/modules/camouflage/sh_config.lua")
local DEFAULT_TRANSITION_DURATION = Config.TransitionDuration
local DEFAULT_COOLDOWN_DURATION = Config.CooldownDuration
local MOVE_REVEAL_SPEED_SQR = 2500
local BOT_REVEAL_DELAY = 1
local BOT_VIEW_CHECK_INTERVAL = 0.1
local BOT_VIEW_DISTANCE = 3500
local BOT_VIEW_DOT = 0.35
local NET_BOT_EXPOSED = "CloakBotExposed"
local ALPHA_VISIBLE = 255
local ALPHA_CLOAKED = 0
local ALPHA_MOVING = 30

PP_Camouflage = PP_Camouflage or {}
function PP_Camouflage.IsActive(ply)
    return IsValid(ply) and ply:GetNWBool(NET_ACTIVE, false)
end
function PP_Camouflage.IsSignatureUnstable(ply)
    return PP_Camouflage.IsActive(ply) and ply:GetVelocity():LengthSqr() > MOVE_REVEAL_SPEED_SQR
end
function PP_Camouflage.IsBotTargetable(ply)
    return PP_Camouflage.IsActive(ply) and ply:GetNWBool(NET_BOT_EXPOSED, false)
end

local function GetTransitionDuration(wep)
    if IsValid(wep) and tonumber(wep.TransitionDuration) then
        return math.max(0.05, tonumber(wep.TransitionDuration))
    end

    return DEFAULT_TRANSITION_DURATION
end

local function GetCooldownDuration(wep)
    if IsValid(wep) and tonumber(wep.CooldownDuration) then
        return math.max(0, tonumber(wep.CooldownDuration))
    end

    return DEFAULT_COOLDOWN_DURATION
end

local function IsCamoWeapon(ent)
    return IsValid(ent) and ent:GetClass() == WEAPON_CLASS
end

local function GetCamoWeapon(ply)
    if not IsValid(ply) then return nil end

    local activeWeapon = ply:GetActiveWeapon()
    if IsCamoWeapon(activeWeapon) then return activeWeapon end

    local camoWeapon = ply:GetWeapon(WEAPON_CLASS)
    if IsCamoWeapon(camoWeapon) then return camoWeapon end

    return nil
end


return WEAPON_CLASS,NET_ACTIVE,NET_TRANSITION_START,NET_COOLDOWN_END,DEFAULT_TRANSITION_DURATION,DEFAULT_COOLDOWN_DURATION,MOVE_REVEAL_SPEED_SQR,BOT_REVEAL_DELAY,BOT_VIEW_CHECK_INTERVAL,BOT_VIEW_DISTANCE,BOT_VIEW_DOT,NET_BOT_EXPOSED,ALPHA_VISIBLE,ALPHA_CLOAKED,ALPHA_MOVING,GetTransitionDuration,GetCooldownDuration,IsCamoWeapon,GetCamoWeapon
end

