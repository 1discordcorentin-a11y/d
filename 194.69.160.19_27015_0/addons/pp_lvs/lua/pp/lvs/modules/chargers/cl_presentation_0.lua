-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/chargers/cl_presentation.lua
return function(context)
local CFG = context.CFG
local GetChargerType = context.GetChargerType
local IsManagedCharger = context.IsManagedCharger
local SafeCall = context.SafeCall
local ApplyModelGauge = context.ApplyModelGauge

local healthIntensity = 0
local armorIntensity = 0
local lastFx = "none"
local nextHeartbeat = 0
local nextArmorSpark = 0
local dspApplied = false
local clientChargers = {}
local RegisterClientCharger

local function HideClientCollisionProxy(ent)
    if not IsValid(ent) then return end
    if ent:GetNW2Bool("sco_collision_proxy", false) then
        ent:SetNoDraw(true)
        ent:AddEffects(EF_NODRAW)
        ent:DrawShadow(false)
    end
end

local function ExpandClientRenderBounds(ent)
    if not IsValid(ent) then return end

    local mins, maxs = SafeCall(ent.GetModelRenderBounds, ent)
    if not mins or not maxs then
        mins = ent:OBBMins()
        maxs = ent:OBBMaxs()
    end

    if mins and maxs then
        local pad = Vector(
            CFG.CLIENT_FORCE_NATIVE_DRAW_BOUNDS_PADDING,
            CFG.CLIENT_FORCE_NATIVE_DRAW_BOUNDS_PADDING,
            CFG.CLIENT_FORCE_NATIVE_DRAW_BOUNDS_PADDING
        )
        ent:SetRenderBounds(mins - pad, maxs + pad)
    end
end

local function ResetClientVisibleSafezone(ent)
    if not IsValid(ent) then return end
    if ent.SCO_VisibleSafezoneApplied then
        SafeCall(ent.SetRenderOrigin, ent)
        ent.SCO_VisibleSafezoneApplied = false
        ent.SCO_LastVisibleSafezoneOrigin = nil
    end
end

local function UpdateClientVisibleSafezone(ent)

    ResetClientVisibleSafezone(ent)
end

local function PrepareClientChargerVisual(ent)
    if not IsValid(ent) or not IsManagedCharger(ent) then return end

    ExpandClientRenderBounds(ent)
    ent:DrawShadow(true)
    ent:SetNoDraw(false)
    ent:RemoveEffects(EF_NODRAW)
    UpdateClientVisibleSafezone(ent)
end

local function ApplyClientGauge(ent)
    if not IsValid(ent) or not IsManagedCharger(ent) then return end

    local ctype = ent:GetNW2String("sco_charger_type", GetChargerType(ent) or "")
    if ctype ~= "health" and ctype ~= "armor" then return end

    local charge = ent:GetNW2Float("sco_charger_charge", CFG.CAPACITY)
    ApplyModelGauge(ent, ctype, charge, false)
end

RegisterClientCharger = function(ent)
    if not IsValid(ent) then return end
    if not IsManagedCharger(ent) then return end

    clientChargers[ent] = true
    PrepareClientChargerVisual(ent)
    ApplyClientGauge(ent)
end

local function ScanCollisionProxies()
    for _, ent in ipairs(ents.GetAll()) do
        HideClientCollisionProxy(ent)
    end
end

local function ClientScanChargers()
    for ent in pairs(clientChargers) do
        if not IsValid(ent) then
            clientChargers[ent] = nil
        else
            PrepareClientChargerVisual(ent)
            ApplyClientGauge(ent)
        end
    end

    for className in pairs(CFG.HEALTH_CLASSES) do
        for _, ent in ipairs(ents.FindByClass(className)) do
            RegisterClientCharger(ent)
        end
    end

    for className in pairs(CFG.ARMOR_CLASSES) do
        for _, ent in ipairs(ents.FindByClass(className)) do
            RegisterClientCharger(ent)
        end
    end
end

timer.Create("sco_charger_client_scan", 10, 0, ClientScanChargers)

hook.Add("InitPostEntity", "sco_charger_client_initial_scan", function()
    timer.Simple(1, function()
        ScanCollisionProxies()
        ClientScanChargers()
    end)
    timer.Simple(5, function()
        ScanCollisionProxies()
        ClientScanChargers()
    end)
end)

hook.Add("OnEntityCreated", "sco_charger_client_register_created", function(ent)
    local function registerCreatedEntity()
        if not IsValid(ent) then return end
        HideClientCollisionProxy(ent)
        RegisterClientCharger(ent)
    end

    timer.Simple(0, registerCreatedEntity)
    timer.Simple(0.5, registerCreatedEntity)
    timer.Simple(2, registerCreatedEntity)
end)

hook.Add("EntityRemoved", "sco_charger_client_reset_removed_safezone", function(ent)
    if IsValid(ent) and ent.SCO_VisibleSafezoneApplied then
        SafeCall(ent.SetRenderOrigin, ent)
    end
    clientChargers[ent] = nil
end)

timer.Create("sco_charger_client_gauge_apply", CFG.GAUGE_SYNC_INTERVAL, 0, function()
    for ent in pairs(clientChargers) do
        if not IsValid(ent) then
            clientChargers[ent] = nil
        else
            PrepareClientChargerVisual(ent)
            ApplyClientGauge(ent)
        end
    end
end)

local function GetWallSafeRenderOffset(ent)
    if not CFG.CLIENT_WALL_RENDER_NUDGE_ENABLED then return vector_origin end
    if not IsValid(ent) then return vector_origin end

    local amount = tonumber(CFG.CLIENT_WALL_RENDER_NUDGE_AMOUNT) or 0
    if amount <= 0 then return vector_origin end

    local forward = ent:GetForward()
    if not forward or forward:IsZero() then return vector_origin end

    local center = ent:WorldSpaceCenter()
    local traceLen = math.max(tonumber(CFG.CLIENT_WALL_RENDER_NUDGE_TRACE) or amount, amount)

    local trBack = util.TraceLine({
        start = center,
        endpos = center - forward * traceLen,
        filter = ent,
        mask = MASK_SOLID_BRUSHONLY,
    })

    local trFront = util.TraceLine({
        start = center,
        endpos = center + forward * traceLen,
        filter = ent,
        mask = MASK_SOLID_BRUSHONLY,
    })

    local sign = CFG.CLIENT_WALL_RENDER_NUDGE_DEFAULT_SIGN or 1
    if trBack and trBack.Hit and not (trFront and trFront.Hit) then
        sign = 1
    elseif trFront and trFront.Hit and not (trBack and trBack.Hit) then
        sign = -1
    end

    return forward * amount * sign
end

local function DrawNativeChargerModel(ent)
    if not IsValid(ent) then return end

    ApplyClientGauge(ent)
    ExpandClientRenderBounds(ent)

    local wasNoDraw = SafeCall(ent.GetNoDraw, ent) == true
    ent:SetNoDraw(false)
    ent:RemoveEffects(EF_NODRAW)

    local offset = GetWallSafeRenderOffset(ent)
    local hasOffset = offset and not offset:IsZero()
    if hasOffset then

        SafeCall(ent.SetRenderOrigin, ent, ent:GetPos() + offset)
        SafeCall(ent.SetupBones, ent)
    end

    render.SetBlend(1)
    render.SetColorModulation(1, 1, 1)
    render.SuppressEngineLighting(false)
    ent:DrawModel()

    if hasOffset then
        SafeCall(ent.SetRenderOrigin, ent)
    end

    if CFG.CLIENT_FORCE_NATIVE_DRAW_HIDE_ENGINE_DRAW or wasNoDraw then
        ent:SetNoDraw(true)
    end
end

hook.Add("PostDrawOpaqueRenderables", "sco_charger_force_native_draw", function()
    if not CFG.CLIENT_FORCE_NATIVE_DRAW_ENABLED then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local maxDistSqr = CFG.CLIENT_FORCE_NATIVE_DRAW_MAX_DISTANCE * CFG.CLIENT_FORCE_NATIVE_DRAW_MAX_DISTANCE
    local oldBlend = render.GetBlend and render.GetBlend() or 1

    for ent in pairs(clientChargers) do
        if not IsValid(ent) then
            clientChargers[ent] = nil
        elseif ply:GetPos():DistToSqr(ent:GetPos()) <= maxDistSqr then
            DrawNativeChargerModel(ent)
        end
    end

    render.SetColorModulation(1, 1, 1)
    render.SetBlend(oldBlend or 1)
end)

local function PlayLocalSound(soundPath, volume, pitch)
    local ply = LocalPlayer()
    if not IsValid(ply) or not soundPath then return end

    ply:EmitSound(soundPath, 42, pitch or 100, math.min(volume or 0.2, 0.24), CHAN_AUTO)
end

hook.Add("Think", "sco_charger_client_fx_update", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local fx = ply:GetNW2String("sco_charger_fx", "none")
    local startTime = ply:GetNW2Float("sco_charger_fx_start", CurTime())
    local ft = FrameTime()
    local now = CurTime()

    if fx ~= lastFx then
        if fx == "health" then
            PlayLocalSound(table.Random(CFG.HEALTH_NEEDLE_SOUNDS), 0.38, math.random(92, 108))
        end

        lastFx = fx
    end

    local healthTarget = 0
    if fx == "health" then

        healthTarget = math.Clamp((now - startTime) / CFG.HEALTH_RAMP_TIME, 0, 1)
    end

    local armorTarget = 0
    if fx == "armor" then
        armorTarget = math.Clamp((now - startTime) / CFG.ARMOR_RAMP_TIME, 0, 1)
    end

    if fx == "health" then
        healthIntensity = math.Approach(healthIntensity, healthTarget, ft / math.max(CFG.HEALTH_RAMP_TIME, 0.01))
    else
        healthIntensity = math.Approach(healthIntensity, 0, ft * CFG.EFFECT_FADE_SPEED)
    end

    if fx == "armor" then
        armorIntensity = math.Approach(armorIntensity, armorTarget, ft / math.max(CFG.ARMOR_RAMP_TIME, 0.01))
    else
        armorIntensity = math.Approach(armorIntensity, 0, ft * 1.15)
    end

    if healthIntensity > CFG.HEALTH_DSP_THRESHOLD and not dspApplied then
        ply:SetDSP(CFG.HEALTH_DSP_ID, false)
        dspApplied = true
    elseif healthIntensity <= 0.05 and dspApplied then
        ply:SetDSP(0, true)
        dspApplied = false
    end

    if healthIntensity > 0.20 and now >= nextHeartbeat then
        local vol = Lerp(healthIntensity, 0.08, 0.72)
        local pitch = math.floor(Lerp(healthIntensity, 92, 78))
        nextHeartbeat = now + Lerp(healthIntensity, 1.35, 0.62)
        PlayLocalSound(CFG.HEALTH_HEARTBEAT_SOUND, vol, pitch)
    end

    if armorIntensity > 0.22 and now >= nextArmorSpark then
        local vol = Lerp(armorIntensity, 0.05, 0.32)
        nextArmorSpark = now + Lerp(armorIntensity, 0.65, 0.25)
        PlayLocalSound(table.Random(CFG.ARMOR_WELD_SOUNDS), vol, math.random(92, 114))
    end
end)

hook.Add("HUDPaint", "sco_charger_screen_vignette", function()
    PP.UI.Vision.ChargerVignette(healthIntensity, armorIntensity)
end)

hook.Add("RenderScreenspaceEffects", "sco_charger_screen_effects", function()
    PP.UI.Vision.ChargerFilter(healthIntensity, armorIntensity)
end)

hook.Add("ShutDown", "sco_charger_client_reset_dsp", function()
    local ply = LocalPlayer()
    if IsValid(ply) and dspApplied then
        ply:SetDSP(0, true)
    end
end)

context.healthIntensity = healthIntensity
context.armorIntensity = armorIntensity
context.lastFx = lastFx
context.nextHeartbeat = nextHeartbeat
context.nextArmorSpark = nextArmorSpark
context.dspApplied = dspApplied
context.clientChargers = clientChargers
context.RegisterClientCharger = RegisterClientCharger
context.HideClientCollisionProxy = HideClientCollisionProxy
context.ExpandClientRenderBounds = ExpandClientRenderBounds
context.ResetClientVisibleSafezone = ResetClientVisibleSafezone
context.UpdateClientVisibleSafezone = UpdateClientVisibleSafezone
context.PrepareClientChargerVisual = PrepareClientChargerVisual
context.ApplyClientGauge = ApplyClientGauge
context.ScanCollisionProxies = ScanCollisionProxies
context.ClientScanChargers = ClientScanChargers
context.GetWallSafeRenderOffset = GetWallSafeRenderOffset
context.DrawNativeChargerModel = DrawNativeChargerModel
context.PlayLocalSound = PlayLocalSound
return context
end

