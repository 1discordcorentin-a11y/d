-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/progression/cl_settings_fix.lua
PP_ARC9 = PP_ARC9 or {}

local NET_REQUEST = "PP_ARC9.SettingsRequest"
local NET_SYNC = "PP_ARC9.SettingsSync"
local NET_SET = "PP_ARC9.SettingsSet"
local RETRY_TIMER = "PP_ARC9.SettingsSyncRetry"

local syncPending = false
local pendingPage = nil
local retryCount = 0
local applyingSnapshot = false
local currentNetworkBridge = nil
local currentMenuWrapper = nil

local function needsServerSync()
    local ply = LocalPlayer()
    return IsValid(ply)
        and ply:IsPlayer()
        and ply:IsAdmin()
        and not game.SinglePlayer()
        and not ply:IsListenServerHost()
end

local function requestServerSnapshot()
    if not needsServerSync() then return false end
    net.Start(NET_REQUEST)
    net.SendToServer()
    return true
end

local function callOriginalSettings(page)
    if PP_ARC9.InstallShotVolumeSetting then PP_ARC9.InstallShotVolumeSetting() end
    local original = PP_ARC9.OriginalARC9OpenSettings
    if isfunction(original) then original(page) end
end

local function beginSettingsSync(page)
    pendingPage = page

    if syncPending then return end
    syncPending = true
    retryCount = 0
    timer.Remove(RETRY_TIMER)

    local function attempt()
        if not syncPending then return end
        retryCount = retryCount + 1
        requestServerSnapshot()

        if retryCount >= 8 then
            syncPending = false
            pendingPage = nil
            timer.Remove(RETRY_TIMER)
            notification.AddLegacy(
                "ARC9 : impossible de charger les réglages du serveur. Réessayez d'ouvrir le menu dans un instant.",
                NOTIFY_ERROR,
                6
            )
            return
        end

        timer.Create(RETRY_TIMER, 0.4, 1, attempt)
    end

    attempt()
end

local function installNetworkBridge()
    if not ARC9 or not istable(ARC9.ConVarData) or not isfunction(ARC9.NetworkConVar) then return false end
    if currentNetworkBridge and ARC9.NetworkConVar == currentNetworkBridge then return true end

    if PP_ARC9.NetworkConVarBridge and ARC9.NetworkConVar == PP_ARC9.NetworkConVarBridge
        and isfunction(PP_ARC9.OriginalARC9NetworkConVar) then
        ARC9.NetworkConVar = PP_ARC9.OriginalARC9NetworkConVar
    end

    PP_ARC9.OriginalARC9NetworkConVar = ARC9.NetworkConVar
    local debounce = {}

    local function bridge(cvar, value)
        if applyingSnapshot then return end

        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:IsAdmin() then return end
        if not ARC9.ShouldNetworkConVar or not ARC9.ShouldNetworkConVar(ply, cvar) then return end
        if (debounce[cvar] or 0) > CurTime() then return end

        net.Start(NET_SET)
            net.WriteString(string.sub(tostring(cvar or ""), 1, 128))
            net.WriteString(string.sub(tostring(value or ""), 1, 256))
        net.SendToServer()

        debounce[cvar] = CurTime() + 0.1
    end

    currentNetworkBridge = bridge
    PP_ARC9.NetworkConVarBridge = bridge
    ARC9.NetworkConVar = bridge
    return true
end

local function installSettingsMenuWrapper()
    if not isfunction(ARC9_OpenSettings) then return false end
    if currentMenuWrapper and ARC9_OpenSettings == currentMenuWrapper then return true end

    if PP_ARC9.SettingsMenuSyncWrapper and ARC9_OpenSettings == PP_ARC9.SettingsMenuSyncWrapper
        and isfunction(PP_ARC9.OriginalARC9OpenSettings) then
        ARC9_OpenSettings = PP_ARC9.OriginalARC9OpenSettings
    end

    PP_ARC9.OriginalARC9OpenSettings = ARC9_OpenSettings

    local function wrapper(page)
        if PP_ARC9.InstallShotVolumeSetting then PP_ARC9.InstallShotVolumeSetting() end
        if not needsServerSync() then
            return PP_ARC9.OriginalARC9OpenSettings(page)
        end

        beginSettingsSync(page)
    end

    currentMenuWrapper = wrapper
    PP_ARC9.SettingsMenuSyncWrapper = wrapper
    ARC9_OpenSettings = wrapper
    return true
end

local function installSettingsFix()
    local networkReady = installNetworkBridge()
    local menuReady = installSettingsMenuWrapper()
    return networkReady and menuReady
end

net.Receive(NET_SYNC, function()
    local count = net.ReadUInt(16)
    local snapshot = {}

    for _ = 1, count do
        local name = net.ReadString()
        local value = net.ReadString()
        snapshot[name] = value
    end

    applyingSnapshot = true
    for name, value in pairs(snapshot) do
        local data = ARC9 and ARC9.ConVarData and ARC9.ConVarData[name] or nil
        if istable(data) and data.client ~= true and data.replicated ~= true then
            local convar = GetConVar(name)
            if convar and convar:GetString() ~= value then
                convar:SetString(value)
            end
        end
    end
    applyingSnapshot = false

    if syncPending then
        local page = pendingPage
        syncPending = false
        pendingPage = nil
        timer.Remove(RETRY_TIMER)

        timer.Simple(0, function()
            callOriginalSettings(page)
        end)
    end
end)

hook.Add("InitPostEntity", "PP_ARC9.ClientSettingsFix", function()
    timer.Simple(0, function()
        if installSettingsFix() then return end

        timer.Create("PP_ARC9.ClientSettingsFixInit", 0.5, 40, function()
            if installSettingsFix() then timer.Remove("PP_ARC9.ClientSettingsFixInit") end
        end)
    end)

end)

hook.Add("OnReloaded", "PP_ARC9.ClientSettingsFixReload", function()
    timer.Simple(0, function()
        installSettingsFix()
    end)
end)

