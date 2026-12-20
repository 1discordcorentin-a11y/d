-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/autorun/sh_ironclad_portable_radio.lua
--[[
================================================================================
  IRONCLAD PORTABLE RADIO V2.0 — ПЕРЕНОСНОЕ 3D-РАДИО НА СПИНУ + YOUTUBE
  Сервер: «ДЕДУШКА | ПЕСОЧНИЦА» | Стандарт: Ironclad Omega
  - Работает при надетом аксессуаре «Портативное Радио (На спину)» из DedShop
  - Команды: !радио / !radio (и !прадио / !pradio)
  - 9 встроенных станций + раздел «ДЕДОВ ТОП» (MP3/URL/YouTube)
  - Свои прямые ссылки (http/https .mp3/.ogg/радиопоток) И ссылки YouTube
    (youtube.com/watch?v=..., youtu.be/..., shorts/..., music.youtube.com/...)
  - Кнопка «ВЫКЛЮЧИТЬ РАДИО» прямо в меню (глушит музыку, не снимая модель)
  - Мгновенное отключение звука при снятии аксессуара, продаже или выходе игрока
  - 3D-звук следует за игроком для всех рядом (0 аллокаций в Think)
================================================================================
]]

if SERVER then AddCSLuaFile() end

local IsValid    = IsValid
local CurTime    = CurTime
local ipairs     = ipairs
local pairs      = pairs
local tonumber   = tonumber
local tostring   = tostring
local math_Clamp = math.Clamp
local math_floor = math.floor
local math_sqrt  = math.sqrt

local FALLBACK_STATIONS = {
    { name = "Европа Плюс",     tag = "ПОП / ХИТЫ",  url = "https://ep256.hostingradio.ru:8052/europaplus256.mp3" },
    { name = "Радио Рекорд",    tag = "ЭЛЕКТРО",     url = "https://radiorecord.hostingradio.ru/rr_main96.aacp" },
    { name = "DFM",             tag = "ТАНЦЫ",       url = "https://dfm.hostingradio.ru/dfm96.aacp" },
    { name = "Наше Радио",      tag = "РОК",         url = "https://nashe1.hostingradio.ru/nashe-128.mp3" },
    { name = "Авторадио",       tag = "ДОРОГА",      url = "https://pub0302.101.ru:8443/stream/air/aac/64/100" },
    { name = "Дорожное Радио",  tag = "ДУШЕВНОЕ",    url = "https://dorognoe.hostingradio.ru:8000/dorognoe" },
    { name = "Монте-Карло",     tag = "ЛАУНЖ",       url = "https://montecarlo.hostingradio.ru/montecarlo96.aacp" },
    { name = "Nightride FM",    tag = "SYNTHWAVE",   url = "https://stream.nightride.fm/nightride.m4a" },
    { name = "Groove Salad",    tag = "ЧИЛЛ / ФОН",  url = "https://ice1.somafm.com/groovesalad-128-mp3" },
}

local function GetStationsList()
    if isfunction(_G.IroncladRadio_GetStations) then
        local st = _G.IroncladRadio_GetStations()
        if istable(st) and #st > 0 then return st end
    end
    return FALLBACK_STATIONS
end

local IC_BLOCKED_HOSTS = {
    "localhost", "127.", "10.", "192.168.", "0.0.0.0", "169.254.", "::1",
    "grabify", "iplogger", "2no.co", "yip.su", "blasze", "bmwforum",
    "leancoding", "stopify", "ps3cfw", "canarytokens", "webhook.site", "requestbin",
}

local function NormalizeAndValidateURL(rawUrl)
    if not isstring(rawUrl) then return nil end
    local u = string.Trim(rawUrl)
    u = string.gsub(u, '^["\']+', "")
    u = string.gsub(u, '["\']+$', "")
    u = string.Replace(u, " ", "%20")
    if u == "" then return nil end
    local low = string.lower(u)
    if not string.StartWith(low, "http://") and not string.StartWith(low, "https://") then
        if string.find(u, ".", 1, true) then
            u = "https://" .. u
            low = string.lower(u)
        else
            return nil
        end
    end
    if #u < 8 or #u > 1500 then return nil end
    if string.find(u, "[%c%s]") then return nil end
    local host = string.match(low, "^https?://([^/:%?#@]+)")
    if not host or host == "" then return nil end
    local o1, o2 = string.match(host, "^(%d+)%.(%d+)%.")
    if o1 == "172" and tonumber(o2) and tonumber(o2) >= 16 and tonumber(o2) <= 31 then
        return nil
    end
    for i = 1, #IC_BLOCKED_HOSTS do
        if string.find(host, IC_BLOCKED_HOSTS[i], 1, true) then return nil end
    end
    return u
end

local function ExtractYouTubeID(rawUrl)
    if not isstring(rawUrl) or rawUrl == "" then return nil end
    local low = string.lower(rawUrl)
    if not (string.find(low, "youtube.com", 1, true) or string.find(low, "youtu.be", 1, true)) then
        return nil
    end
    local vid =
        string.match(rawUrl, "[%?&]v=([%w_%-]+)") or
        string.match(rawUrl, "youtu%.be/([%w_%-]+)") or
        string.match(rawUrl, "youtube%.com/shorts/([%w_%-]+)") or
        string.match(rawUrl, "youtube%.com/live/([%w_%-]+)") or
        string.match(rawUrl, "youtube%.com/embed/([%w_%-]+)")
    if vid and #vid == 11 and string.match(vid, "^[%w_%-]+$") then
        return vid
    end
    return nil
end

local RU_LOW = {
    ["А"]="а",["Б"]="б",["В"]="в",["Г"]="г",["Д"]="д",["Е"]="е",["Ё"]="ё",
    ["Ж"]="ж",["З"]="з",["И"]="и",["Й"]="й",["К"]="к",["Л"]="л",["М"]="м",
    ["Н"]="н",["О"]="о",["П"]="п",["Р"]="р",["С"]="с",["Т"]="т",["У"]="у",
    ["Ф"]="ф",["Х"]="х",["Ц"]="ц",["Ч"]="ч",["Ш"]="ш",["Щ"]="щ",["Ъ"]="ъ",
    ["Ы"]="ы",["Ь"]="ь",["Э"]="э",["Ю"]="ю",["Я"]="я",
}
local function LowerRU(s)
    s = string.lower(tostring(s or ""))
    for u, l in pairs(RU_LOW) do s = string.gsub(s, u, l) end
    return s
end

-- ============================================================================
-- SERVER
-- ============================================================================
if SERVER then
    util.AddNetworkString("IC_PRadio_Open")
    util.AddNetworkString("IC_PRadio_Act")
    util.AddNetworkString("IC_PRadio_Sync")

    local function RegisterNetChannelsWithIronclad()
        if _G.IroncladAPI and isfunction(_G.IroncladAPI.RegisterNetChannel) then
            _G.IroncladAPI.RegisterNetChannel("IC_PRadio_Open", { rateLimit = 6 })
            _G.IroncladAPI.RegisterNetChannel("IC_PRadio_Act",  { rateLimit = 10 })
            _G.IroncladAPI.RegisterNetChannel("IC_PRadio_Sync", { rateLimit = 12 })
        end
    end
    timer.Simple(0, RegisterNetChannelsWithIronclad)
    hook.Add("InitPostEntity", "Ironclad_PRadio_RegNet", RegisterNetChannelsWithIronclad)

    -- ActiveStreams[ply] = { url = "...", title = "...", isLocal = false }
    local ActiveStreams = {}
    local ActionCD = {}

    local function BroadcastStreamState(ply, streamData, targetPly)
        if not IsValid(ply) then return end
        net.Start("IC_PRadio_Sync")
            net.WriteUInt(ply:EntIndex(), 16)
            if streamData and isstring(streamData.url) and streamData.url ~= "" then
                net.WriteBool(true)
                net.WriteBool(streamData.isLocal == true)
                net.WriteString(streamData.url)
                net.WriteString(tostring(streamData.title or "Радио"))
            else
                net.WriteBool(false)
            end
        if IsValid(targetPly) then
            net.Send(targetPly)
        else
            net.Broadcast()
        end
    end

    function _G.IroncladPRadio_Stop(ply, silent)
        if not IsValid(ply) then return end
        if ActiveStreams[ply] then
            ActiveStreams[ply] = nil
            BroadcastStreamState(ply, nil)
            if not silent then
                ply:ChatPrint("[Портативное Радио] Воспроизведение выключено.")
            end
        end
    end

    local function HasPortableRadioEquipped(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return false end
        if ply:GetNWBool("IC_PRadio_Equipped", false) then return true end
        if ply.PS_HasItemEquipped and ply:PS_HasItemEquipped("portable_radio") then
            ply:SetNWBool("IC_PRadio_Equipped", true)
            return true
        end
        return false
    end
    _G.IroncladPRadio_HasEquipped = HasPortableRadioEquipped

    hook.Add("PlayerSpawn", "Ironclad_PRadio_SpawnSync", function(ply)
        timer.Simple(0.5, function()
            if not IsValid(ply) then return end
            if ply.PS_HasItemEquipped and ply:PS_HasItemEquipped("portable_radio") then
                ply:SetNWBool("IC_PRadio_Equipped", true)
            end
        end)
    end)

    function _G.IroncladPRadio_OpenMenu(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        if not HasPortableRadioEquipped(ply) then
            ply:ChatPrint("[Портативное Радио] Сначала купи и надень «Портативное Радио (На спину)» в DedShop -> Прочее!")
            return
        end
        local cur = ActiveStreams[ply]
        local topList = isfunction(_G.IroncladRadio_GetDedovTop) and _G.IroncladRadio_GetDedovTop() or {}
        local payload = {
            playing = cur ~= nil,
            title   = cur and cur.title or "",
            url     = cur and cur.url or "",
            top     = topList,
        }
        local comp = util.Compress(util.TableToJSON(payload) or "{}") or ""
        timer.Simple(0.04, function()
            if not IsValid(ply) then return end
            net.Start("IC_PRadio_Open")
                net.WriteUInt(#comp, 16)
                net.WriteData(comp, #comp)
            net.Send(ply)
        end)
    end

    hook.Add("PlayerSay", "Ironclad_PRadio_ChatCmd", function(ply, text)
        local low = string.Trim(LowerRU(text))
        if low == "!прадио" or low == "/прадио" or low == "!pradio" or low == "/pradio" then
            _G.IroncladPRadio_OpenMenu(ply)
            return ""
        end
        if low == "!радио" or low == "/радио" or low == "!radio" or low == "/radio" then
            if HasPortableRadioEquipped(ply) then
                _G.IroncladPRadio_OpenMenu(ply)
                return ""
            end
        end
    end)

    concommand.Add("ic_pradio", function(ply)
        if IsValid(ply) then _G.IroncladPRadio_OpenMenu(ply) end
    end)

    hook.Add("PlayerInitialSpawn", "Ironclad_PRadio_SyncJoin", function(ply)
        timer.Simple(3, function()
            if not IsValid(ply) then return end
            for owner, data in pairs(ActiveStreams) do
                if IsValid(owner) then
                    BroadcastStreamState(owner, data, ply)
                else
                    ActiveStreams[owner] = nil
                end
            end
        end)
    end)

    hook.Add("PlayerDisconnected", "Ironclad_PRadio_Cleanup", function(ply)
        if ActiveStreams[ply] then
            local entIdx = ply:EntIndex()
            ActiveStreams[ply] = nil
            net.Start("IC_PRadio_Sync")
                net.WriteUInt(entIdx, 16)
                net.WriteBool(false)
            net.Broadcast()
        end
        ActionCD[ply] = nil
    end)

    net.Receive("IC_PRadio_Act", function(_, ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        local now = CurTime()
        if (ActionCD[ply] or 0) > now then return end
        ActionCD[ply] = now + 0.35

        local act = net.ReadString()
        if act == "open_stationary" then
            if isfunction(_G.IroncladRadio_OpenStationaryMenu) then
                _G.IroncladRadio_OpenStationaryMenu(ply, 1)
            end
            return
        end

        if not HasPortableRadioEquipped(ply) then
            ply:ChatPrint("[Портативное Радио] Аксессуар не надет! Надень его в DedShop -> Прочее.")
            _G.IroncladPRadio_Stop(ply, true)
            return
        end

        if act == "stop" then
            _G.IroncladPRadio_Stop(ply, false)
            _G.IroncladPRadio_OpenMenu(ply)

        elseif act == "preset" then
            local idx = net.ReadUInt(8)
            local st = GetStationsList()[idx]
            if not st then return end
            ActiveStreams[ply] = { url = st.url, title = st.name, isLocal = false }
            BroadcastStreamState(ply, ActiveStreams[ply])
            ply:ChatPrint("[Портативное Радио] Включена станция: " .. st.name)
            _G.IroncladPRadio_OpenMenu(ply)

        elseif act == "custom" then
            local raw = string.sub(tostring(net.ReadString() or ""), 1, 1500)
            local clean = NormalizeAndValidateURL(raw)
            if not clean then
                ply:ChatPrint("[Портативное Радио] Некорректная или небезопасная ссылка (нужна ссылка YouTube или прямая http/https ссылка на поток/MP3).")
                return
            end
            local ytId = ExtractYouTubeID(clean)
            if ytId then
                ActiveStreams[ply] = { url = "yt:" .. ytId, title = "YouTube [" .. ytId .. "]", isLocal = false }
                BroadcastStreamState(ply, ActiveStreams[ply])
                ply:ChatPrint("[Портативное Радио] Запущен YouTube-трек! (Для YouTube в GMod рекомендуется ветка x86-64 / Chromium).")
                _G.IroncladPRadio_OpenMenu(ply)
                return
            end
            local lowC = string.lower(clean)
            if string.find(lowC, "music.yandex", 1, true) or string.find(lowC, "spotify.com", 1, true)
                or string.find(lowC, "vk.com/audio", 1, true) or string.find(lowC, "vk.com/music", 1, true) then
                ply:ChatPrint("[Портативное Радио] Страницы VK/Яндекс/Spotify движок GMod не играет. Используй ссылку YouTube или прямую ссылку на .mp3/.ogg/радиопоток.")
                return
            end
            ActiveStreams[ply] = { url = clean, title = "Своя ссылка", isLocal = false }
            BroadcastStreamState(ply, ActiveStreams[ply])
            ply:ChatPrint("[Портативное Радио] Запущен ваш поток!")
            _G.IroncladPRadio_OpenMenu(ply)

        elseif act == "play_top" then
            local tid = string.sub(tostring(net.ReadString() or ""), 1, 160)
            local topList = isfunction(_G.IroncladRadio_GetDedovTop) and _G.IroncladRadio_GetDedovTop() or {}
            for i = 1, #topList do
                local item = topList[i]
                if item.id == tid then
                    local isLocal = (item.kind == "file")
                    local targetUrl = tostring(item.url or "")
                    if isLocal then
                        if string.find(targetUrl, "..", 1, true) or not string.StartWith(targetUrl, "dedov_top/") then return end
                    else
                        targetUrl = NormalizeAndValidateURL(targetUrl)
                        if not targetUrl then return end
                        local ytId = ExtractYouTubeID(targetUrl)
                        if ytId then
                            targetUrl = "yt:" .. ytId
                        end
                    end
                    ActiveStreams[ply] = { url = targetUrl, title = tostring(item.title or "Дедов топ"), isLocal = isLocal }
                    BroadcastStreamState(ply, ActiveStreams[ply])
                    ply:ChatPrint("[Портативное Радио] Включено: " .. tostring(item.title or "Трек"))
                    _G.IroncladPRadio_OpenMenu(ply)
                    return
                end
            end
        end
    end)

    return
end

-- ============================================================================
-- CLIENT: 3D AUDIO (BASS + YOUTUBE DHTML) FOLLOWING PLAYER + NEON CONTROL MENU
-- ============================================================================
local cvPRadioVol  = CreateClientConVar("cl_ironclad_pradio_vol", "0.65", true, false, "Громкость портативного радио (0..1)")
local cvPRadioMute = CreateClientConVar("cl_ironclad_pradio_mute", "0", true, false, "Заглушить чужие и своё портативное радио")

local ClientChannels = {} -- [entIdx] = { chan = IGModAudioChannel, ytPanel = DHTML, lastYtVol = -1, nextYtTick = 0, reqId = N, url = "", isLocal = false }
local ActiveRemoteStreams = {} -- [entIdx] = { url = "", isLocal = false }
local ReqCounter = 0

local function BuildYouTubeEmbedHTML(vid, initVol)
    local volInt = math_Clamp(math_floor((tonumber(initVol) or 0.65) * 100 + 0.5), 0, 100)
    return [[<!DOCTYPE html><html><head><meta charset="utf-8"><style>html,body{margin:0;padding:0;background:#000;overflow:hidden;width:1px;height:1px;}</style></head><body><div id="p"></div><script>
var icPlayer=null,icReady=false,icVol=]] .. tostring(volInt) .. [[;
window.icSetVol=function(v){icVol=Math.max(0,Math.min(100,v|0));if(icReady&&icPlayer&&icPlayer.setVolume){try{icPlayer.setVolume(icVol);if(icVol<=0&&icPlayer.mute){icPlayer.mute();}else if(icVol>0&&icPlayer.unMute){icPlayer.unMute();}}catch(e){}}};
var tag=document.createElement('script');tag.src='https://www.youtube.com/iframe_api';document.head.appendChild(tag);
window.onYouTubeIframeAPIReady=function(){
  icPlayer=new YT.Player('p',{height:'1',width:'1',videoId:']] .. vid .. [[',playerVars:{autoplay:1,controls:0,disablekb:1,fs:0,loop:1,playlist:']] .. vid .. [[',rel:0,playsinline:1},events:{
    onReady:function(e){icReady=true;try{e.target.setVolume(icVol);if(icVol>0){e.target.unMute();}else{e.target.mute();}e.target.playVideo();}catch(err){}},
    onStateChange:function(e){if(e.data===0){try{e.target.playVideo();}catch(err){}}}
  }});
};
</script></body></html>]]
end

local function StopClientChannel(entIdx, clearRemote)
    if clearRemote then ActiveRemoteStreams[entIdx] = nil end
    local rec = ClientChannels[entIdx]
    if not rec then return end
    rec.reqId = -1
    if IsValid(rec.chan) then
        pcall(function() rec.chan:Stop() end)
    end
    if IsValid(rec.ytPanel) then
        rec.ytPanel:Remove()
    end
    ClientChannels[entIdx] = nil
end

local function StartClientChannel(entIdx, url, isLocal)
    ActiveRemoteStreams[entIdx] = { url = url, isLocal = isLocal }
    StopClientChannel(entIdx, false)
    if cvPRadioMute:GetBool() then return end

    ReqCounter = ReqCounter + 1
    local myReq = ReqCounter
    local rec = { chan = nil, ytPanel = nil, lastYtVol = -1, nextYtTick = 0, reqId = myReq, url = url, isLocal = isLocal }
    ClientChannels[entIdx] = rec

    -- Режим YouTube (скрытый DHTML с 3D-затуханием громкости)
    if not isLocal and isstring(url) and string.StartWith(url, "yt:") then
        local vid = string.sub(url, 4)
        if not (vid and #vid == 11 and string.match(vid, "^[%w_%-]+$")) then
            ClientChannels[entIdx] = nil
            return
        end
        local pnl = vgui.Create("DHTML")
        if not IsValid(pnl) then
            ClientChannels[entIdx] = nil
            return
        end
        pnl:SetSize(1, 1)
        pnl:SetPos(-10, -10)
        pnl:SetMouseInputEnabled(false)
        pnl:SetKeyboardInputEnabled(false)
        pnl:SetAllowLua(false)
        pnl:SetVisible(true)
        local initVol = math_Clamp(cvPRadioVol:GetFloat(), 0, 1)
        pnl:SetHTML(BuildYouTubeEmbedHTML(vid, initVol))
        rec.ytPanel = pnl
        rec.lastYtVol = math_floor(initVol * 100 + 0.5)
        return
    end

    local function onLoaded(chan, errId, errName)
        if not ClientChannels[entIdx] or ClientChannels[entIdx].reqId ~= myReq then
            if IsValid(chan) then pcall(function() chan:Stop() end) end
            return
        end
        if not IsValid(chan) then
            local owner = Entity(entIdx)
            if owner == LocalPlayer() then
                chat.AddText(Color(255, 90, 90), "[Портативное Радио] ", color_white, "Не удалось загрузить поток (" .. tostring(errName or errId or "ошибка") .. "). Проверь, что ссылка прямая на .mp3/.ogg/радиопоток или используй YouTube.")
            end
            ClientChannels[entIdx] = nil
            return
        end
        rec.chan = chan
        local owner = Entity(entIdx)
        if IsValid(owner) then
            chan:SetPos(owner:WorldSpaceCenter())
        end
        chan:Set3DFadeDistance(220, 950)
        chan:SetVolume(math_Clamp(cvPRadioVol:GetFloat(), 0, 1))
        if isLocal then
            chan:EnableLooping(true)
        end
        chan:Play()
    end

    if isLocal then
        sound.PlayFile("sound/" .. url, "3d noplay", onLoaded)
    else
        sound.PlayURL(url, "3d noplay", onLoaded)
    end
end

net.Receive("IC_PRadio_Sync", function()
    local entIdx = net.ReadUInt(16)
    local active = net.ReadBool()
    if not active then
        StopClientChannel(entIdx, true)
        return
    end
    local isLocal = net.ReadBool()
    local url     = net.ReadString()
    local _title  = net.ReadString()
    StartClientChannel(entIdx, url, isLocal)
end)

cvars.AddChangeCallback("cl_ironclad_pradio_mute", function(_, _, newVal)
    if tonumber(newVal) == 0 then
        for entIdx, st in pairs(ActiveRemoteStreams) do
            if not ClientChannels[entIdx] and IsValid(Entity(entIdx)) then
                StartClientChannel(entIdx, st.url, st.isLocal)
            end
        end
    else
        for entIdx in pairs(ClientChannels) do
            StopClientChannel(entIdx, false)
        end
    end
end, "Ironclad_PRadio_MuteToggle")

hook.Add("ShutDown", "Ironclad_PRadio_ClientCleanup", function()
    for entIdx in pairs(ClientChannels) do
        StopClientChannel(entIdx, true)
    end
end)

-- Zero-GC Think loop updating 3D positions & volume (BASS + YouTube DHTML)
local MAX_HEAR_DIST     = 1200
local MAX_HEAR_DIST_SQR = MAX_HEAR_DIST * MAX_HEAR_DIST
local FULL_VOL_DIST     = 220

hook.Add("Think", "Ironclad_PRadio_3DPosUpdate", function()
    if not next(ClientChannels) then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local lpPos = lp:GetPos()
    local muted = cvPRadioMute:GetBool()
    local vol   = muted and 0 or math_Clamp(cvPRadioVol:GetFloat(), 0, 1)
    local now   = CurTime()

    for entIdx, rec in pairs(ClientChannels) do
        local owner = Entity(entIdx)
        if not IsValid(owner) or not owner:IsPlayer() then
            StopClientChannel(entIdx, true)
        elseif IsValid(rec.chan) then
            local oPos = owner:WorldSpaceCenter()
            rec.chan:SetPos(oPos)
            if oPos:DistToSqr(lpPos) > MAX_HEAR_DIST_SQR then
                rec.chan:SetVolume(0)
            else
                rec.chan:SetVolume(vol)
            end
        elseif IsValid(rec.ytPanel) then
            if now >= (rec.nextYtTick or 0) then
                rec.nextYtTick = now + 0.25
                local distSqr = owner:WorldSpaceCenter():DistToSqr(lpPos)
                local targetVol = 0
                if not muted and vol > 0 and distSqr < MAX_HEAR_DIST_SQR then
                    local dist = math_sqrt(distSqr)
                    local factor = 1
                    if dist > FULL_VOL_DIST then
                        factor = math_Clamp(1 - (dist - FULL_VOL_DIST) / (MAX_HEAR_DIST - FULL_VOL_DIST), 0, 1)
                    end
                    targetVol = math_floor(vol * factor * 100 + 0.5)
                end
                if targetVol ~= rec.lastYtVol then
                    rec.lastYtVol = targetVol
                    rec.ytPanel:RunJavascript("if(window.icSetVol){window.icSetVol(" .. targetVol .. ");}")
                end
            end
        end
    end
end)

-- Fonts
surface.CreateFont("IC_PRad_Title", { font = "Roboto", size = 20, weight = 800, extended = true })
surface.CreateFont("IC_PRad_Sub",   { font = "Roboto", size = 14, weight = 700, extended = true })
surface.CreateFont("IC_PRad_Text",  { font = "Roboto", size = 15, weight = 600, extended = true })
surface.CreateFont("IC_PRad_Small", { font = "Roboto", size = 13, weight = 500, extended = true })

local C_BG    = Color(14, 18, 28, 246)
local C_HEAD  = Color(20, 28, 44, 255)
local C_CARD  = Color(24, 33, 52, 235)
local C_BTN   = Color(34, 48, 76, 255)
local C_BTNH  = Color(48, 74, 118, 255)
local C_CYAN  = Color(0, 224, 255)
local C_GOLD  = Color(255, 200, 70)
local C_GRN   = Color(36, 175, 105)
local C_GRNH  = Color(46, 205, 125)
local C_RED   = Color(205, 52, 68)
local C_REDH  = Color(235, 68, 86)
local C_MUTED = Color(165, 180, 205)

local ActiveFrame = nil

net.Receive("IC_PRadio_Open", function()
    local len = net.ReadUInt(16)
    if len <= 0 or len > 60000 then return end
    local raw = util.Decompress(net.ReadData(len) or "")
    local data = raw and util.JSONToTable(raw) or {}

    if IsValid(ActiveFrame) then ActiveFrame:Remove() end

    local f = vgui.Create("DFrame")
    ActiveFrame = f
    f:SetSize(640, 570)
    f:Center()
    f:SetTitle("")
    f:MakePopup()
    f:ShowCloseButton(false)
    f.Paint = function(s, w, h)
        draw.RoundedBox(12, 0, 0, w, h, C_BG)
        draw.RoundedBoxEx(12, 0, 0, w, 52, C_HEAD, true, true, false, false)
        surface.SetDrawColor(0, 224, 255, 150)
        surface.DrawRect(0, 51, w, 2)
        draw.SimpleText("ПОРТАТИВНОЕ 3D-РАДИО НА СПИНУ (РАДИО + YOUTUBE)", "IC_PRad_Title", 18, 17, C_CYAN, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local statusTxt = data.playing and ("СЕЙЧАС ИГРАЕТ: " .. tostring(data.title or "Поток")) or "СТАТУС: ВЫКЛЮЧЕНО"
        draw.SimpleText(statusTxt, "IC_PRad_Small", 18, 38, data.playing and C_GOLD or C_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local closeBtn = vgui.Create("DButton", f)
    closeBtn:SetSize(84, 30)
    closeBtn:SetPos(f:GetWide() - 96, 11)
    closeBtn:SetText("ЗАКРЫТЬ")
    closeBtn:SetFont("IC_PRad_Sub")
    closeBtn:SetTextColor(color_white)
    closeBtn.Paint = function(s, w, h) draw.RoundedBox(6, 0, 0, w, h, s:IsHovered() and C_REDH or C_RED) end
    closeBtn.DoClick = function() f:Close() end

    -- Кнопка ВЫКЛЮЧИТЬ РАДИО + Стационарное радио
    local topBar = vgui.Create("DPanel", f)
    topBar:SetPos(14, 62)
    topBar:SetSize(f:GetWide() - 28, 38)
    topBar.Paint = function() end

    local stopBtn = vgui.Create("DButton", topBar)
    stopBtn:SetPos(0, 0)
    stopBtn:SetSize(250, 38)
    stopBtn:SetText("ВЫКЛЮЧИТЬ РАДИО")
    stopBtn:SetFont("IC_PRad_Text")
    stopBtn:SetTextColor(color_white)
    stopBtn.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C_REDH or C_RED)
    end
    stopBtn.DoClick = function()
        net.Start("IC_PRadio_Act") net.WriteString("stop") net.SendToServer()
    end

    local statBtn = vgui.Create("DButton", topBar)
    statBtn:SetPos(260, 0)
    statBtn:SetSize(190, 38)
    statBtn:SetText("3D-РАДИО (ПРОП)")
    statBtn:SetFont("IC_PRad_Sub")
    statBtn:SetTextColor(color_white)
    statBtn.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C_BTNH or C_BTN)
    end
    statBtn.DoClick = function()
        f:Close()
        net.Start("IC_PRadio_Act") net.WriteString("open_stationary") net.SendToServer()
    end

    local muteBtn = vgui.Create("DButton", topBar)
    muteBtn:SetPos(458, 0)
    muteBtn:SetSize(154, 38)
    muteBtn:SetFont("IC_PRad_Sub")
    muteBtn:SetTextColor(color_white)
    local function RefreshMute()
        muteBtn:SetText(cvPRadioMute:GetBool() and "ЗВУК ВЫКЛ (ВКЛ)" or "МУТ ДЛЯ СЕБЯ")
    end
    RefreshMute()
    muteBtn.Paint = function(s, w, h)
        local m = cvPRadioMute:GetBool()
        draw.RoundedBox(8, 0, 0, w, h, m and (s:IsHovered() and C_GRNH or C_GRN) or (s:IsHovered() and C_BTNH or C_BTN))
    end
    muteBtn.DoClick = function()
        RunConsoleCommand("cl_ironclad_pradio_mute", cvPRadioMute:GetBool() and "0" or "1")
        timer.Simple(0.05, RefreshMute)
    end

    -- Скролл с контентом
    local scr = vgui.Create("DScrollPanel", f)
    scr:SetPos(14, 110)
    scr:SetSize(f:GetWide() - 28, f:GetTall() - 124)

    -- 1. Своя ссылка (Радио / MP3 / YouTube)
    local urlCard = vgui.Create("DPanel", scr)
    urlCard:Dock(TOP) urlCard:SetTall(86) urlCard:DockMargin(0, 0, 0, 10)
    urlCard.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, C_CARD)
        draw.SimpleText("СВОЯ ССЫЛКА (РАДИОПОТОК / .MP3 / .OGG ИЛИ YOUTUBE):", "IC_PRad_Small", 12, 10, C_CYAN)
        draw.SimpleText("Поддерживаются прямые ссылки http/https и ссылки youtube.com / youtu.be", "IC_PRad_Small", 12, 66, C_MUTED)
    end

    local urlIn = vgui.Create("DTextEntry", urlCard)
    urlIn:SetPos(12, 30) urlIn:SetSize(460, 30) urlIn:SetFont("IC_PRad_Text")
    urlIn:SetPlaceholderText("https://youtu.be/... или https://... (радио / .mp3)")

    local function SubmitCustomUrl()
        local u = string.Trim(urlIn:GetValue() or "")
        if u == "" then return end
        net.Start("IC_PRadio_Act") net.WriteString("custom") net.WriteString(u) net.SendToServer()
    end
    urlIn.OnEnter = SubmitCustomUrl

    local urlPlay = vgui.Create("DButton", urlCard)
    urlPlay:SetPos(480, 30) urlPlay:SetSize(116, 30)
    urlPlay:SetText("ВКЛЮЧИТЬ") urlPlay:SetFont("IC_PRad_Text") urlPlay:SetTextColor(color_white)
    urlPlay.Paint = function(s, w, h) draw.RoundedBox(6, 0, 0, w, h, s:IsHovered() and C_GRNH or C_GRN) end
    urlPlay.DoClick = SubmitCustomUrl

    -- 2. Громкость
    local volCard = vgui.Create("DPanel", scr)
    volCard:Dock(TOP) volCard:SetTall(44) volCard:DockMargin(0, 0, 0, 10)
    volCard.Paint = function(s, w, h) draw.RoundedBox(8, 0, 0, w, h, C_CARD) end

    local volSlider = vgui.Create("DNumSlider", volCard)
    volSlider:SetPos(12, 4) volSlider:SetSize(580, 36)
    volSlider:SetText("Личная громкость портативного радио:")
    volSlider:SetMin(0) volSlider:SetMax(1) volSlider:SetDecimals(2)
    volSlider:SetValue(cvPRadioVol:GetFloat())
    volSlider.OnValueChanged = function(_, val)
        RunConsoleCommand("cl_ironclad_pradio_vol", tostring(math_Clamp(val, 0, 1)))
    end

    -- 3. Раздел «ДЕДОВ ТОП»
    local topList = istable(data.top) and data.top or {}
    if #topList > 0 then
        local topCard = vgui.Create("DPanel", scr)
        topCard:Dock(TOP) topCard:SetTall(36 + #topList * 38) topCard:DockMargin(0, 0, 0, 10)
        topCard.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, C_CARD)
            draw.SimpleText("ДЕДОВ ТОП (" .. #topList .. " ТРЕКОВ):", "IC_PRad_Sub", 12, 10, C_GOLD)
        end
        for i = 1, #topList do
            local tr = topList[i]
            local b = vgui.Create("DButton", topCard)
            b:SetPos(12, 32 + (i - 1) * 38)
            b:SetSize(580, 32)
            b:SetText("")
            local isYt = (tr.kind ~= "file") and (ExtractYouTubeID(tostring(tr.url or "")) ~= nil)
            local tagTxt = (tr.kind == "file") and "MP3" or (isYt and "YOUTUBE" or "URL")
            b.Paint = function(s, w, h)
                draw.RoundedBox(6, 0, 0, w, h, s:IsHovered() and C_BTNH or C_BTN)
                draw.SimpleText(tostring(tr.title or "Трек"), "IC_PRad_Text", 12, h * 0.5, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(tagTxt, "IC_PRad_Small", w - 12, h * 0.5, isYt and C_REDH or C_GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                net.Start("IC_PRadio_Act") net.WriteString("play_top") net.WriteString(tostring(tr.id or "")) net.SendToServer()
            end
        end
    end

    -- 4. Встроенные радиостанции
    local stations = GetStationsList()
    local rows = math.ceil(#stations / 2)
    local stCard = vgui.Create("DPanel", scr)
    stCard:Dock(TOP) stCard:SetTall(38 + rows * 42) stCard:DockMargin(0, 0, 0, 10)
    stCard.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, C_CARD)
        draw.SimpleText("РАДИОСТАНЦИИ В 1 КЛИК:", "IC_PRad_Sub", 12, 10, C_CYAN)
    end
    for i = 1, #stations do
        local st = stations[i]
        local colIdx = (i - 1) % 2
        local rowIdx = math.floor((i - 1) / 2)
        local b = vgui.Create("DButton", stCard)
        b:SetPos(12 + colIdx * 294, 34 + rowIdx * 42)
        b:SetSize(286, 36)
        b:SetText("")
        b.Paint = function(s, w, h)
            draw.RoundedBox(6, 0, 0, w, h, s:IsHovered() and C_BTNH or C_BTN)
            draw.SimpleText(st.name, "IC_PRad_Text", 12, h * 0.5, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(st.tag, "IC_PRad_Small", w - 10, h * 0.5, C_MUTED, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            net.Start("IC_PRadio_Act") net.WriteString("preset") net.WriteUInt(i, 8) net.SendToServer()
        end
    end
end)

