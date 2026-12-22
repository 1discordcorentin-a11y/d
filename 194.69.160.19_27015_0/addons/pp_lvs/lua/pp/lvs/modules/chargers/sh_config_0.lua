-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/chargers/sh_config.lua
return function(context)

SPECTRE_CHARGERS = SPECTRE_CHARGERS or {}

local CFG = {}
SPECTRE_CHARGERS.Config = CFG

CFG.CAPACITY = 600
CFG.TRANSFER_RATE = 10
CFG.RECHARGE_DELAY = 10
CFG.FULL_RECHARGE_TIME = 300
CFG.SERVER_TICK = 0.10
CFG.USE_DISTANCE = 95
CFG.SCAN_INTERVAL = 20
CFG.GAUGE_SYNC_INTERVAL = 0.10

CFG.MODEL_COLLISION_FIX_ENABLED = true
CFG.MODEL_COLLISION_FIX_DELAY = 0.25
CFG.MODEL_COLLISION_FIX_RETRY_DELAY = 1.50
CFG.MODEL_COLLISION_FIX_MAX_RETRIES = 3
CFG.MODEL_COLLISION_FALLBACK_TO_RENDER_BOUNDS = true
CFG.COLLISION_PROXY_SYNC_INTERVAL = 1.00
CFG.COLLISION_PROXY_ALPHA = 0
CFG.COLLISION_PROXY_NODRAW = true
CFG.PHYSGUN_PARENT_FOLLOW = true
CFG.VISIBLE_RENDER_BOUNDS_PADDING = 8

CFG.VISIBLE_MODEL_SAFEZONE_ENABLED = true
CFG.VISIBLE_MODEL_SAFEZONE_AMOUNT = 1.0
CFG.VISIBLE_MODEL_SAFEZONE_SIGN = 1
CFG.VISIBLE_MODEL_SAFEZONE_APPLY_ALWAYS = true

CFG.CLIENT_FORCE_NATIVE_DRAW_ENABLED = false
CFG.CLIENT_FORCE_NATIVE_DRAW_HIDE_ENGINE_DRAW = false
CFG.CLIENT_FORCE_NATIVE_DRAW_MAX_DISTANCE = 8192
CFG.CLIENT_FORCE_NATIVE_DRAW_BOUNDS_PADDING = 96
CFG.CLIENT_RENDER_SHELL_ENABLED = false
CFG.CLIENT_RENDER_SHELL_HIDE_ORIGINAL = false
CFG.CLIENT_RENDER_SHELL_MAX_DISTANCE = 8192
CFG.CLIENT_RENDER_SHELL_SUPPRESS_ENGINE_LIGHTING = false
CFG.CLIENT_RENDER_SHELL_BRIGHTNESS = 1.0

CFG.NATIVE_GAUGE_MAX = {
    health = 50,
    armor = 75,
}

CFG.HEALTH_CLASSES = {
    ["item_healthcharger"] = true,
}

CFG.ARMOR_CLASSES = {
    ["item_suitcharger"] = true,
}

CFG.NATIVE_SOUNDS = {
    health = {
        start = "WallHealth.Start",
        loop = "WallHealth.LoopingContinueCharge",
        deny = "WallHealth.Deny",
        recharge = "WallHealth.Recharge",
    },
    armor = {
        start = "SuitRecharge.Start",
        loop = "SuitRecharge.ChargingLoop",
        deny = "SuitRecharge.Deny",
        recharge = "SuitRecharge.Start",
    },
}

CFG.ARMOR_WELD_SOUNDS = {
    "ambient/energy/spark1.wav",
    "ambient/energy/spark2.wav",
    "ambient/energy/spark3.wav",
    "ambient/energy/spark4.wav",
    "ambient/energy/spark5.wav",
}

CFG.HEALTH_HEARTBEAT_SOUND = "player/heartbeat1.wav"
CFG.HEALTH_NEEDLE_SOUNDS = {
    "physics/flesh/flesh_squishy_impact_hard1.wav",
    "physics/flesh/flesh_squishy_impact_hard2.wav",
    "physics/flesh/flesh_bloody_break.wav",
}

CFG.HEALTH_DSP_ID = 14
CFG.HEALTH_DSP_THRESHOLD = 0.38

CFG.HEALTH_RAMP_TIME = 7.5
CFG.ARMOR_RAMP_TIME = 2.25
CFG.EFFECT_FADE_SPEED = 0.75

local function IsHealthCharger(ent)
    return IsValid(ent) and CFG.HEALTH_CLASSES[ent:GetClass()] == true
end

local function IsArmorCharger(ent)
    return IsValid(ent) and CFG.ARMOR_CLASSES[ent:GetClass()] == true
end

local function GetChargerType(ent)
    if IsHealthCharger(ent) then return "health" end
    if IsArmorCharger(ent) then return "armor" end
    return nil
end

local function IsManagedCharger(ent)
    return GetChargerType(ent) ~= nil
end

local function SafeCall(fn, ...)
    if not fn then return nil end

    local ok, first, second, third, fourth = pcall(fn, ...)
    if ok then return first, second, third, fourth end

    return nil
end

local function GetNativeMax(ctype)
    return CFG.NATIVE_GAUGE_MAX[ctype] or 100
end

local function ChargeToNative(ctype, charge)
    local frac = math.Clamp(charge / CFG.CAPACITY, 0, 1)
    local nativeMax = GetNativeMax(ctype)
    local nativeFloat = frac * nativeMax
    local nativeInt = math.Clamp(math.floor(nativeFloat + 0.5), 0, nativeMax)
    local cycle = math.Clamp(1 - frac, 0, 1)

    return frac, nativeMax, nativeFloat, nativeInt, cycle
end

local function ApplyModelGauge(ent, ctype, charge, forceIdle)
    if not IsValid(ent) then return end

    local frac, nativeMax, nativeFloat, nativeInt, cycle = ChargeToNative(ctype, charge)

    local idle = SafeCall(ent.LookupSequence, ent, "idle")
    if isnumber(idle) and idle >= 0 and (forceIdle or SafeCall(ent.GetSequence, ent) ~= idle) then
        SafeCall(ent.ResetSequence, ent, idle)
    end

    SafeCall(ent.SetPlaybackRate, ent, 0)
    SafeCall(ent.SetCycle, ent, cycle)
    SafeCall(ent.FrameAdvance, ent, 0)

    SafeCall(ent.SetSaveValue, ent, "m_iJuice", nativeInt)
    SafeCall(ent.SetSaveValue, ent, "m_flJuice", nativeFloat)
    SafeCall(ent.SetSaveValue, ent, "m_iMaxJuice", nativeMax)

    SafeCall(ent.SetPoseParameter, ent, "charge", frac * 100)
    SafeCall(ent.SetPoseParameter, ent, "juice", frac * 100)
    SafeCall(ent.SetPoseParameter, ent, "level", frac * 100)
    SafeCall(ent.InvalidateBoneCache, ent)
end

context.CFG = CFG
context.IsHealthCharger = IsHealthCharger
context.IsArmorCharger = IsArmorCharger
context.GetChargerType = GetChargerType
context.IsManagedCharger = IsManagedCharger
context.SafeCall = SafeCall
context.GetNativeMax = GetNativeMax
context.ChargeToNative = ChargeToNative
context.ApplyModelGauge = ApplyModelGauge
return context
end

