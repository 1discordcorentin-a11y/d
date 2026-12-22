-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/hud/cl_notifications.lua
PP = PP or {}
PP.HUD = PP.HUD or {}
PP.HUD.Notifications = PP.HUD.Notifications or {}
PP.HUD.DeathNotices = PP.HUD.DeathNotices or {}
PP.HUD.Pickups = PP.HUD.Pickups or {}
PP.HUD.ProgressNotifications = PP.HUD.ProgressNotifications or {}
PP.HUD.Runtime = PP.HUD.Runtime or {}
PP.HUD.Runtime.NativeNotifications = PP.HUD.Runtime.NativeNotifications or {}

local T = PP.HUD.Theme
local notifications = PP.HUD.Notifications
local deathNotices = PP.HUD.DeathNotices
local pickups = PP.HUD.Pickups
local maxNotifications = 7

local native = PP.HUD.Runtime.NativeNotifications
if notification and not native.Captured then
    native.AddLegacy = notification.AddLegacy
    native.AddProgress = notification.AddProgress
    native.Kill = notification.Kill
    native.Captured = true
end

local function removeNotificationAt(index)
    local data = notifications[index]
    if data and data.progressId ~= nil then
        PP.HUD.ProgressNotifications[tostring(data.progressId)] = nil
    end
    table.remove(notifications, index)
end

local function trimNotifications()
    while #notifications > maxNotifications do removeNotificationAt(#notifications) end
end

local function AddNotification(text, nType, length)
    text = tostring(text or "")
    text = string.gsub(text, "%c", " ")
    if text == "" then return end
    nType = math.Clamp(math.floor(tonumber(nType) or 0), 0, 4)
    length = math.Clamp(tonumber(length) or 5, 1.5, 60)

    table.insert(notifications, 1, {
        text = text,
        type = nType,
        start = CurTime(),
        length = math.max(length, math.min(60, 2 + #text / 18)),
        anim = 0
    })

    trimNotifications()

    local soundCfg = PP.HUD.Config.Notifications or {}
    local isAlert = nType == 1 or nType == 2
    local volume = isAlert and (tonumber(soundCfg.AlertSoundVolume) or 0.09) or (tonumber(soundCfg.SoundVolume) or 0.055)
    T.PlaySound(isAlert and "Alert" or "Tick", volume, 100)
end
PP.HUD.AddNotification = AddNotification

local function AddOrUpdateProgress(id, text, fraction)
    id = tostring(id or "")
    text = string.gsub(tostring(text or ""), "%c", " ")
    if id == "" or text == "" then return end

    local data = PP.HUD.ProgressNotifications[id]
    if data then
        data.text = text
        data.start = CurTime()
        data.fraction = tonumber(fraction)
        return
    end

    data = {
        text = text,
        type = 4,
        start = CurTime(),
        progressId = id,
        persistent = true,
        fraction = tonumber(fraction),
        anim = 0
    }
    PP.HUD.ProgressNotifications[id] = data
    table.insert(notifications, 1, data)
    trimNotifications()

    local soundCfg = PP.HUD.Config.Notifications or {}
    T.PlaySound("Tick", tonumber(soundCfg.SoundVolume) or 0.055, 100)
end

local function KillProgress(id)
    id = tostring(id or "")
    PP.HUD.ProgressNotifications[id] = nil
    for index = #notifications, 1, -1 do
        if tostring(notifications[index].progressId or "") == id then
            table.remove(notifications, index)
        end
    end
end

local function useCustom(module)
    local modules = PP.HUD.Config.CustomModules or {}
    return PP.HUD.IsCustomEnabled(module)
end
local legacyToHUD = { [0] = 0, [1] = 2, [2] = 1, [3] = 0, [4] = 4 }
local router = {}
    function router.AddLegacy(text, nType, length)
        if useCustom("Notifications") then
            AddNotification(text, legacyToHUD[tonumber(nType) or 0] or 0, length)
            return
        end
        if PP.HUD.IsSandboxLuaEnabled("Notifications") and native.AddLegacy then
            return native.AddLegacy(text, nType, length)
        end
    end

    function router.AddProgress(id, text, fraction)
        if useCustom("ProgressNotifications") then
            AddOrUpdateProgress(id, text, fraction)
            return
        end
        if PP.HUD.IsSandboxLuaEnabled("Notifications") and native.AddProgress then
            return native.AddProgress(id, text, fraction)
        end
    end

    function router.Kill(id)
        KillProgress(id)

        if native.Kill then return native.Kill(id) end
    end

local function installNotificationRouter()
    if not notification then return end
    for name, fn in pairs(router) do notification[name] = fn end

    local panel = vgui.GetControlTable("NoticePanel")
    if not panel then return end
    for _, name in ipairs({"SetLegacyType", "SetProgress", "KillSelf", "OnRemove"}) do
        local key = "PPNotificationOriginal_" .. name
        if panel[key] == nil then panel[key] = panel[name] or false end
    end
    panel.SetLegacyType = function(self, kind)
        if panel.PPNotificationOriginal_SetLegacyType then panel.PPNotificationOriginal_SetLegacyType(self, kind) end
        if not useCustom("Notifications") then return end
        self:SetVisible(false)
        if not self.PPNotificationForwarded then
            self.PPNotificationForwarded = true
            AddNotification(self.Label:GetText(), legacyToHUD[tonumber(kind) or 0] or 0, self.Length)
        end
    end
    panel.SetProgress = function(self, fraction)
        if panel.PPNotificationOriginal_SetProgress then panel.PPNotificationOriginal_SetProgress(self, fraction) end
        if not useCustom("ProgressNotifications") then return end
        self:SetVisible(false)
        self.PPNotificationProgress = self.PPNotificationProgress or ("native-panel:" .. tostring(self))
        AddOrUpdateProgress(self.PPNotificationProgress, self.Label:GetText(), fraction)
    end
    panel.KillSelf = function(self, ...)
        if self.PPNotificationProgress and (self.Length or -1) >= 0 then KillProgress(self.PPNotificationProgress) end
        if panel.PPNotificationOriginal_KillSelf then return panel.PPNotificationOriginal_KillSelf(self, ...) end
    end
    panel.OnRemove = function(self, ...)
        if self.PPNotificationProgress then KillProgress(self.PPNotificationProgress) end
        if panel.PPNotificationOriginal_OnRemove then return panel.PPNotificationOriginal_OnRemove(self, ...) end
    end
end
installNotificationRouter()
hook.Add("InitPostEntity", "PP.HUD.NotificationRouter", installNotificationRouter)
hook.Add("OnReloaded", "PP.HUD.NotificationRouter", installNotificationRouter)
timer.Create("PP.HUD.NotificationRouter", 1, 0, installNotificationRouter)

hook.Add("AddDeathNotice", "PP.HUD.ReplaceDeathNotice", function(attacker, attackerTeam, inflictor, victim, victimTeam)
    if PP.HUD.IsCustomEnabled("DeathNotices") then
        table.insert(deathNotices, 1, {
            attacker = tostring(attacker or "Inconnu"),
            victim = tostring(victim or "Inconnu"),
            inflictor = language.GetPhrase(tostring(inflictor or "arme inconnue")),
            attackerTeam = attackerTeam,
            victimTeam = victimTeam,
            start = CurTime(),
            length = 7,
            anim = 0
        })
        while #deathNotices > 6 do table.remove(deathNotices) end
        return true
    end

    if not PP.HUD.IsSandboxLuaEnabled("DeathNotices") then
        return true
    end
end)

local function AddPickup(kind, name, amount)
    if not PP.HUD.IsCustomEnabled("PickupHistory") then return end
    table.insert(pickups, 1, {
        kind = kind or "OBJET",
        name = tostring(name or "Inconnu"),
        amount = amount,
        start = CurTime(),
        length = 4.5,
        anim = 0
    })
    while #pickups > 5 do table.remove(pickups) end
end

hook.Add("HUDItemPickedUp", "PP.HUD.PickupItem", function(itemName)
    AddPickup("OBJET", language.GetPhrase(itemName or "objet"))
    return PP.HUD.ShouldSuppressLuaElement("PickupHistory", "PickupHistory") or nil
end)

hook.Add("HUDAmmoPickedUp", "PP.HUD.PickupAmmo", function(itemName, amount)
    AddPickup("MUN.", language.GetPhrase(itemName or "munitions"), amount)
    return PP.HUD.ShouldSuppressLuaElement("PickupHistory", "PickupHistory") or nil
end)

hook.Add("HUDWeaponPickedUp", "PP.HUD.PickupWeapon", function(weapon)
    local name = IsValid(weapon) and (weapon:GetPrintName() ~= "" and weapon:GetPrintName() or weapon:GetClass()) or "arme"
    AddPickup("ARME", language.GetPhrase(name))
    return PP.HUD.ShouldSuppressLuaElement("PickupHistory", "PickupHistory") or nil
end)

function PP.HUD.DrawNotifications()
    local UI = PP.UI.Modern or PP.UI
    local hud = UI.HUD
    hud.rects.notifications = nil
    local showNotices = PP.HUD.IsCustomEnabled("Notifications")
    local showProgress = PP.HUD.IsCustomEnabled("ProgressNotifications")
    if #notifications == 0 or not (showNotices or showProgress) then return end

    local now = CurTime()
    for i = #notifications, 1, -1 do
        local data = notifications[i]
        if not data.persistent and now - data.start > (tonumber(data.length) or 0) + .35 then removeNotificationAt(i) end
    end
    if #notifications == 0 then return end

    local right, top = hud.RightEdge()
    top = top + UI.Scale(41)
    local ply = LocalPlayer()
    if hud.RadioLayout and IsValid(ply) and PPGM.RadioPolicy and PPGM.RadioPolicy:IsRadioPlayer(ply) then
        local radio = hud.RadioLayout(ply.aradioChannelID)
        right, top = radio.right, radio.y + radio.h + UI.Scale(10)
    end
    local limit = ScrH() * .60
    local width = math.min(UI.Scale(390), ScrW() * .38)
    local x, nextY = right - width, top
    local gap = UI.Scale(6)
    local widest = 0
    for _, data in ipairs(notifications) do
        if nextY >= limit then break end
        local allowed = data.persistent and showProgress or not data.persistent and showNotices
        if allowed then
            local age, life = now - data.start, tonumber(data.length) or 0
            local target = math.Clamp(math.min(age / .18, data.persistent and 1 or (life - age) / .4), 0, 1)
            data.anim = UI.Approach(data.anim or 0, target)
            data.presentation = data.presentation or {}
            local p = data.presentation
            p.text, p.alpha = data.text, data.anim
            p.progress = data.persistent and (data.fraction and math.Clamp(data.fraction, 0, 1) or (.5 + .3 * math.sin(now * 3))) or nil
            p.color = data.type == 2 and "danger" or "cyan"
            local height, usedWidth = hud.Notice(p, x, nextY, width, limit - nextY)
            if height then
                nextY = nextY + height + gap
                widest = math.max(widest, usedWidth)
            end
        end
    end
    if nextY > top then
        hud.rects.notifications = {x = right - widest, y = top, w = widest, h = nextY - top - gap, frame = FrameNumber()}
    end
end

function PP.HUD.DrawDeathNotices()
    if not PP.HUD.IsCustomEnabled("DeathNotices") then return end
    local UI=PP.UI local pad=select(1,UI.SafeArea())
    local width=math.min(UI.Scale(330),ScrW()*.28) local y=UI.Scale(240)
    local notices=UI.HUD.GetRect("notifications")
    if notices then y=math.max(y,notices.y+notices.h+UI.Scale(8)) end
    for i=#deathNotices,1,-1 do
        local data=deathNotices[i] local age=CurTime()-data.start
        if age>data.length+.35 then table.remove(deathNotices,i)
        else
            data.anim=UI.Approach(data.anim or 0,math.Clamp(math.min(age/.15,(data.length-age)/.35),0,1))
            data.presentation=data.presentation or {}
            local p=data.presentation
            p.text=data.attacker.."  ›  "..data.victim.."  ·  "..data.inflictor p.alpha=data.anim p.icon="attack"
            y=y+UI.HUD.Feed(p,ScrW()-pad-width,y,width)+UI.Scale(4)
        end
    end
end

function PP.HUD.DrawPickups()
    if not PP.HUD.IsCustomEnabled("PickupHistory") then return end
    local UI=PP.UI local pad=select(1,UI.SafeArea()) local base=UI.HUD.GetRect("biometrics")
    local y=(base and base.y or ScrH()-pad-UI.Scale(120))-UI.Scale(22)
    local width=math.min(UI.Scale(300),ScrW()*.32)
    for i=#pickups,1,-1 do
        local data=pickups[i] local age=CurTime()-data.start
        if age>data.length+.3 then table.remove(pickups,i)
        else
            data.anim=UI.Approach(data.anim or 0,math.Clamp(math.min(age/.12,(data.length-age)/.3),0,1))
            data.presentation=data.presentation or {}
            local p=data.presentation
            p.text=data.name..(data.amount and (" ×"..data.amount) or "") p.alpha=data.anim p.icon="plus"
            y=y-UI.HUD.Feed(p,pad,y,width,true)-UI.Scale(4)
        end
    end
end

return true

