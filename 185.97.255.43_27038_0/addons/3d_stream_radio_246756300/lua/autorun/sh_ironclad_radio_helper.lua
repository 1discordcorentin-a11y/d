-- oink.industries
-- lua source: addons/3d_stream_radio_246756300/lua/autorun/sh_ironclad_radio_helper.lua
--[[
================================================================================
  IRONCLAD 3D STREAM RADIO V3.0 — ПУЛЬТ (!радио) + «ДЕДОВ ТОП» + YOUTUBE
  Сервер: "ДЕДУШКА | ПЕСОЧНИЦА" | Стандарт: Ironclad Omega
  - Раздел «ДЕДОВ ТОП»:
      * Авто-скан локальных MP3/OGG/WAV из папки sound/dedov_top/
      * Добавление треков по прямым URL-ссылкам И ссылкам YouTube
      * SuperAdmin-редактор прямо в игре без рестарта (data/ironclad_dedov_top.json)
  - Раздел «РАДИО И ССЫЛКА»:
      * 9 живых станций в 1 клик
      * Воспроизведение своих прямых потоков (http/https) И YouTube (youtube.com / youtu.be)
        с защитой Ironclad Anti-SSRF / Anti-IPLogger и 3D-затуханием по дистанции
      * Общий API (_G.IroncladRadio_GetStations / _G.IroncladRadio_GetDedovTop / _G.IroncladRadio_OpenStationaryMenu)
        для интеграции с Портативным Радио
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

local STATIONS = {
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

_G.IroncladRadio_GetStations = function()
    return STATIONS
end

local function IsDedushkaSuperAdmin(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local sid = ply:SteamID()
    if sid == "STEAM_0:1:381031819" or sid == "STEAM_0:0:538740715" then return true end
    return ply:IsSuperAdmin()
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

if SERVER then
    util.AddNetworkString("IC_Radio_Open")
    util.AddNetworkString("IC_Radio_Act")
    util.AddNetworkString("IC_Radio_Chat")
    util.AddNetworkString("IC_Radio_YTSync")

    local function RegisterNetChannelsWithIronclad()
        if _G.IroncladAPI and isfunction(_G.IroncladAPI.RegisterNetChannel) then
            _G.IroncladAPI.RegisterNetChannel("IC_Radio_Open",   { rateLimit = 6 })
            _G.IroncladAPI.RegisterNetChannel("IC_Radio_Act",    { rateLimit = 10 })
            _G.IroncladAPI.RegisterNetChannel("IC_Radio_Chat",   { rateLimit = 10 })
            _G.IroncladAPI.RegisterNetChannel("IC_Radio_YTSync", { rateLimit = 12 })
        end
    end
    timer.Simple(0, RegisterNetChannelsWithIronclad)
    hook.Add("InitPostEntity", "Ironclad_Radio_RegNet", RegisterNetChannelsWithIronclad)

    local DEDOV_TOP_FILE = "ironclad_dedov_top.json"
    local DEDOV_TOP_DIR  = "dedov_top" -- sound/dedov_top/*.mp3|ogg|wav
    local MAX_TOP_TRACKS = 100

    local DedovCfg = {
        custom  = {}, -- { { id = "url_...", title = "...", url = "https://..." } }
        renames = {}, -- { ["dedov_top/song.mp3"] = "Красивое название" }
        hidden  = {}, -- { ["dedov_top/song.mp3"] = true }
    }
    local LocalFilesCache = {}
    local ActiveYTRadios  = {} -- [ent] = { entIdx = N, vid = "...", title = "..." }

    local function BroadcastRadioYT(ent, data, targetPly)
        local entIdx = IsValid(ent) and ent:EntIndex() or (data and data.entIdx)
        if not entIdx then return end
        net.Start("IC_Radio_YTSync")
            net.WriteUInt(entIdx, 16)
            if data and isstring(data.vid) and data.vid ~= "" then
                net.WriteBool(true)
                net.WriteString(data.vid)
                net.WriteString(tostring(data.title or "YouTube"))
            else
                net.WriteBool(false)
            end
        if IsValid(targetPly) then
            net.Send(targetPly)
        else
            net.Broadcast()
        end
    end

    local function StopRadioYT(ent)
        local rec = ActiveYTRadios[ent]
        if not rec then return end
        ActiveYTRadios[ent] = nil
        BroadcastRadioYT(ent, { entIdx = rec.entIdx })
    end

    hook.Add("EntityRemoved", "Ironclad_Radio_YTCleanupEnt", function(ent)
        if ActiveYTRadios[ent] then
            StopRadioYT(ent)
        end
    end)

    hook.Add("PlayerInitialSpawn", "Ironclad_Radio_YTSyncJoin", function(ply)
        timer.Simple(3.2, function()
            if not IsValid(ply) then return end
            for ent, rec in pairs(ActiveYTRadios) do
                if IsValid(ent) then
                    BroadcastRadioYT(ent, rec, ply)
                else
                    ActiveYTRadios[ent] = nil
                end
            end
        end)
    end)

    local function SaveDedovCfg()
        file.Write(DEDOV_TOP_FILE, util.TableToJSON(DedovCfg, true) or "{}")
    end

    local function LoadDedovCfg()
        if file.Exists(DEDOV_TOP_FILE, "DATA") then
            local raw = file.Read(DEDOV_TOP_FILE, "DATA")
            local dec = raw and util.JSONToTable(raw)
            if istable(dec) then
                DedovCfg.custom  = istable(dec.custom)  and dec.custom  or {}
                DedovCfg.renames = istable(dec.renames) and dec.renames or {}
                DedovCfg.hidden  = istable(dec.hidden)  and dec.hidden  or {}
            end
        end
    end

    local function IsSafeAudioFilename(fn)
        if not isstring(fn) or fn == "" or #fn > 120 then return false end
        if string.find(fn, "..", 1, true) or string.find(fn, "/", 1, true) or string.find(fn, "\\", 1, true) then
            return false
        end
        local low = string.lower(fn)
        return string.EndsWith(low, ".mp3") or string.EndsWith(low, ".ogg") or string.EndsWith(low, ".wav")
    end

    local function PrettyFileTitle(fn)
        local t = string.gsub(tostring(fn or ""), "%.[mMoOwW][pPgGaA][3gGvV]$", "")
        t = string.gsub(t, "[_%-]+", " ")
        return string.Trim(t)
    end

    local function ScanDedovTopFolder(addResources)
        local list = {}
        local files = file.Find("sound/" .. DEDOV_TOP_DIR .. "/*", "GAME") or {}
        table.sort(files)
        for i = 1, #files do
            local fn = files[i]
            if IsSafeAudioFilename(fn) then
                local rel = DEDOV_TOP_DIR .. "/" .. fn
                list[#list + 1] = { fn = fn, rel = rel }
                if addResources then
                    resource.AddSingleFile("sound/" .. rel)
                end
            end
        end
        LocalFilesCache = list
        return #list
    end

    local function BuildDedovTopList()
        local out = {}
        for i = 1, #LocalFilesCache do
            if #out >= MAX_TOP_TRACKS then break end
            local f = LocalFilesCache[i]
            if not DedovCfg.hidden[f.rel] then
                out[#out + 1] = {
                    id    = f.rel,
                    title = DedovCfg.renames[f.rel] or PrettyFileTitle(f.fn),
                    url   = f.rel,
                    kind  = "file",
                }
            end
        end
        for i = 1, #DedovCfg.custom do
            if #out >= MAX_TOP_TRACKS then break end
            local c = DedovCfg.custom[i]
            if istable(c) and isstring(c.url) and c.url ~= "" then
                out[#out + 1] = {
                    id    = tostring(c.id or ("url_" .. i)),
                    title = tostring(c.title or "Трек Дедушки"),
                    url   = tostring(c.url),
                    kind  = "url",
                }
            end
        end
        return out
    end

    _G.IroncladRadio_GetDedovTop = BuildDedovTopList

    LoadDedovCfg()
    ScanDedovTopFolder(true)

    local function SendRadioChat(ply, msg, msgType)
        if not IsValid(ply) then return end
        net.Start("IC_Radio_Chat")
            net.WriteString(tostring(msg or ""))
            net.WriteUInt(tonumber(msgType) or 0, 4)
        net.Send(ply)
    end

    local function GetPlayerRadios(ply)
        local list = {}
        for _, ent in ipairs(ents.FindByClass("sent_streamradio")) do
            if IsValid(ent) then
                local own = (ent.GetRealRadioOwner and ent:GetRealRadioOwner()) or (ent.CPPIGetOwner and ent:CPPIGetOwner()) or ent._IC_RadioOwner
                if own == ply then
                    list[#list + 1] = ent
                end
            end
        end
        return list
    end

    local function SpawnRadioForPlayer(ply)
        local owned = GetPlayerRadios(ply)
        local limit = math.max(1, GetConVar("sbox_maxstreamradio") and GetConVar("sbox_maxstreamradio"):GetInt() or 2)
        if #owned >= limit then
            SendRadioChat(ply, "Лимит радиоприёмников: " .. limit .. " шт. Удали старое в меню !радио.", 2)
            return nil
        end

        local tr = ply:GetEyeTrace()
        local pos
        if tr and tr.Hit and tr.HitPos:DistToSqr(ply:GetPos()) <= (260 * 260) then
            pos = tr.HitPos + Vector(0, 0, 12)
        else
            pos = ply:GetPos() + ply:GetForward() * 68 + Vector(0, 0, 18)
        end
        local ang = Angle(0, ply:EyeAngles().y + 180, 0)

        local ent
        if StreamRadioLib and StreamRadioLib.SpawnRadio then
            ent = StreamRadioLib.SpawnRadio(ply, "models/props_lab/citizenradio.mdl", pos, ang, {
                StreamVolume = 0.65,
                Radius = 900,
                Sound3D = true,
                DisableInput = false,
                DisableDisplay = false,
            })
        else
            ent = ents.Create("sent_streamradio")
            if IsValid(ent) then
                ent:SetModel("models/props_lab/citizenradio.mdl")
                ent:SetPos(pos)
                ent:SetAngles(ang)
                ent:Spawn()
                ent:Activate()
            end
        end

        if IsValid(ent) then
            ent._IC_RadioOwner = ply
            if ent.CPPISetOwner then ent:CPPISetOwner(ply) end
            undo.Create("3D Stream Radio")
                undo.AddEntity(ent)
                undo.SetPlayer(ply)
            undo.Finish()
            return ent
        end
        return nil
    end

    local function FindNearestOwnedRadio(ply)
        local owned = GetPlayerRadios(ply)
        if #owned == 0 then return nil end
        local ppos = ply:GetPos()
        local best, bestD = nil, math.huge
        for i = 1, #owned do
            local d = owned[i]:GetPos():DistToSqr(ppos)
            if d < bestD then bestD = d; best = owned[i] end
        end
        return best
    end

    local function PlayOnPlayerRadio(ply, rawUrl, title, isLocalFile)
        local url = string.Trim(tostring(rawUrl or ""))
        if url == "" then return end

        local ytId = nil
        if isLocalFile then
            if string.find(url, "..", 1, true) or not string.StartWith(url, DEDOV_TOP_DIR .. "/") then
                SendRadioChat(ply, "Некорректный путь к файлу.", 2)
                return
            end
        else
            url = NormalizeAndValidateURL(url)
            if not url then
                SendRadioChat(ply, "Ссылка отклонена защитой Ironclad (нужна безопасная http/https ссылка на поток или YouTube).", 2)
                return
            end
            if StreamRadioLib and StreamRadioLib.IroncladIsUrlSafe and not StreamRadioLib.IroncladIsUrlSafe(url) then
                SendRadioChat(ply, "Ссылка заблокирована защитой Ironclad.", 2)
                return
            end
            ytId = ExtractYouTubeID(url)
            if not ytId then
                local lowC = string.lower(url)
                if string.find(lowC, "music.yandex", 1, true) or string.find(lowC, "spotify.com", 1, true)
                    or string.find(lowC, "vk.com/audio", 1, true) or string.find(lowC, "vk.com/music", 1, true) then
                    SendRadioChat(ply, "Страницы VK/Яндекс/Spotify не поддерживаются. Используй YouTube или прямую ссылку на .mp3/.ogg/радиопоток.", 2)
                    return
                end
            end
        end

        local radio = FindNearestOwnedRadio(ply)
        local spawnedNow = false
        if not IsValid(radio) then
            radio = SpawnRadioForPlayer(ply)
            if not IsValid(radio) then return end
            spawnedNow = true
        end

        if ytId then
            if radio.StopStreamInternal then radio:StopStreamInternal() end
            local rec = { entIdx = radio:EntIndex(), vid = ytId, title = tostring(title or ("YouTube [" .. ytId .. "]")) }
            ActiveYTRadios[radio] = rec
            if spawnedNow then
                timer.Simple(0.35, function()
                    if IsValid(radio) and ActiveYTRadios[radio] then
                        BroadcastRadioYT(radio, ActiveYTRadios[radio])
                    end
                end)
                SendRadioChat(ply, "Радио поставлено и включён YouTube! (Для YouTube в GMod рекомендуется x86-64 / Chromium).", 1)
            else
                BroadcastRadioYT(radio, rec)
                SendRadioChat(ply, "На радио включён YouTube: " .. rec.title, 1)
            end
            return
        end

        -- Обычный поток / локальный MP3 -> останавливаем YouTube на этом радио
        StopRadioYT(radio)

        if spawnedNow then
            timer.Simple(0.35, function()
                if IsValid(radio) and radio.PlayStreamInternal then
                    radio:PlayStreamInternal(url, title or "Онлайн-поток")
                end
            end)
            SendRadioChat(ply, "Радио поставлено и включено: " .. tostring(title or "Поток"), 1)
        else
            if radio.PlayStreamInternal then
                radio:PlayStreamInternal(url, title or "Онлайн-поток")
            elseif radio.SetStreamURL then
                radio:SetStreamURL(url)
            end
            SendRadioChat(ply, "Включено: " .. tostring(title or "Поток"), 1)
        end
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

    local function OpenMenuFor(ply, tabIdx)
        if not IsValid(ply) then return end
        local owned = GetPlayerRadios(ply)
        local payload = {
            myCount = #owned,
            isSA    = IsDedushkaSuperAdmin(ply),
            tab     = tonumber(tabIdx) or 1,
            top     = BuildDedovTopList(),
        }
        local comp = util.Compress(util.TableToJSON(payload) or "{}") or ""
        timer.Simple(0.05, function()
            if not IsValid(ply) then return end
            net.Start("IC_Radio_Open")
                net.WriteUInt(#comp, 16)
                net.WriteData(comp, #comp)
            net.Send(ply)
        end)
    end
    _G.IroncladRadio_OpenStationaryMenu = OpenMenuFor

    hook.Add("PlayerSay", "Ironclad_Radio_ChatCmd", function(ply, text)
        local low = string.Trim(LowerRU(text))
        if low == "!радио" or low == "/радио" or low == "!radio" or low == "/radio" then
            if isfunction(_G.IroncladPRadio_HasEquipped) and _G.IroncladPRadio_HasEquipped(ply) then
                return
            end
            OpenMenuFor(ply, 1)
            return ""
        end
    end)

    concommand.Add("ic_radio", function(ply)
        if IsValid(ply) then OpenMenuFor(ply, 1) end
    end)

    hook.Add("PlayerDisconnected", "Ironclad_Radio_CleanupOnLeave", function(ply)
        if not IsValid(ply) then return end
        for _, ent in ipairs(GetPlayerRadios(ply)) do
            if IsValid(ent) then
                StopRadioYT(ent)
                ent:Remove()
            end
        end
    end)

    local actCD = {}
    net.Receive("IC_Radio_Act", function(_, ply)
        if not IsValid(ply) then return end
        local now = CurTime()
        if (actCD[ply] or 0) > now then return end
        actCD[ply] = now + 0.4

        local act = net.ReadString()
        if act == "spawn" then
            local ent = SpawnRadioForPlayer(ply)
            if IsValid(ent) then
                SendRadioChat(ply, "Радио поставлено! Выбери трек в «Дедов топ», радиостанцию или вставь ссылку YouTube в !радио.", 1)
                OpenMenuFor(ply, 1)
            end
        elseif act == "preset" then
            local idx = net.ReadUInt(8)
            local st = STATIONS[idx]
            if st then PlayOnPlayerRadio(ply, st.url, st.name, false) end
        elseif act == "custom" then
            local url = string.sub(tostring(net.ReadString() or ""), 1, 1500)
            PlayOnPlayerRadio(ply, url, "Свой поток", false)
        elseif act == "play_top" then
            local tid = string.sub(tostring(net.ReadString() or ""), 1, 160)
            local list = BuildDedovTopList()
            for i = 1, #list do
                if list[i].id == tid then
                    PlayOnPlayerRadio(ply, list[i].url, list[i].title, list[i].kind == "file")
                    return
                end
            end
        elseif act == "stop" then
            for _, ent in ipairs(GetPlayerRadios(ply)) do
                if IsValid(ent) then
                    StopRadioYT(ent)
                    if ent.StopStreamInternal then ent:StopStreamInternal() end
                end
            end
            SendRadioChat(ply, "Воспроизведение на твоих радио остановлено.", 0)
        elseif act == "remove_all" then
            local owned = GetPlayerRadios(ply)
            for i = 1, #owned do
                if IsValid(owned[i]) then
                    StopRadioYT(owned[i])
                    owned[i]:Remove()
                end
            end
            SendRadioChat(ply, "Твои радиоприёмники удалены (" .. #owned .. " шт.).", 0)
            OpenMenuFor(ply, 1)

        -- ====== SUPERADMIN УПРАВЛЕНИЕ «ДЕДОВ ТОП» ======
        elseif act == "sa_rescan" then
            if not IsDedushkaSuperAdmin(ply) then return end
            local cnt = ScanDedovTopFolder(false)
            SendRadioChat(ply, "Папка sound/dedov_top/ пересканирована! Найдено файлов: " .. cnt, 1)
            OpenMenuFor(ply, 1)

        elseif act == "sa_add_url" then
            if not IsDedushkaSuperAdmin(ply) then return end
            local title = string.Trim(string.sub(tostring(net.ReadString() or ""), 1, 72))
            local url   = NormalizeAndValidateURL(string.sub(tostring(net.ReadString() or ""), 1, 1500))
            if title == "" or not url then
                SendRadioChat(ply, "Укажи название и корректную http/https или YouTube ссылку!", 2)
                return
            end
            if StreamRadioLib and StreamRadioLib.IroncladIsUrlSafe and not StreamRadioLib.IroncladIsUrlSafe(url) then
                SendRadioChat(ply, "Небезопасная ссылка отклонена защитой Ironclad.", 2)
                return
            end
            if #DedovCfg.custom >= MAX_TOP_TRACKS then
                SendRadioChat(ply, "Достигнут лимит треков (" .. MAX_TOP_TRACKS .. ").", 2)
                return
            end
            DedovCfg.custom[#DedovCfg.custom + 1] = {
                id    = "url_" .. tostring(os.time()) .. "_" .. tostring(math.random(100, 999)),
                title = title,
                url   = url,
            }
            SaveDedovCfg()
            SendRadioChat(ply, "Трек добавлен в «Дедов топ»: " .. title, 1)
            OpenMenuFor(ply, 1)

        elseif act == "sa_rename" then
            if not IsDedushkaSuperAdmin(ply) then return end
            local tid      = string.sub(tostring(net.ReadString() or ""), 1, 160)
            local newTitle = string.Trim(string.sub(tostring(net.ReadString() or ""), 1, 72))
            if tid == "" or newTitle == "" then return end

            local found = false
            for i = 1, #DedovCfg.custom do
                if DedovCfg.custom[i].id == tid then
                    DedovCfg.custom[i].title = newTitle
                    found = true
                    break
                end
            end
            if not found then
                DedovCfg.renames[tid] = newTitle
            end
            SaveDedovCfg()
            SendRadioChat(ply, "Трек переименован -> " .. newTitle, 1)
            OpenMenuFor(ply, 1)

        elseif act == "sa_delete" then
            if not IsDedushkaSuperAdmin(ply) then return end
            local tid = string.sub(tostring(net.ReadString() or ""), 1, 160)
            if tid == "" then return end

            local removedUrl = false
            for i = #DedovCfg.custom, 1, -1 do
                if DedovCfg.custom[i].id == tid then
                    table.remove(DedovCfg.custom, i)
                    removedUrl = true
                    break
                end
            end
            if not removedUrl then
                DedovCfg.hidden[tid] = true
            end
            SaveDedovCfg()
            SendRadioChat(ply, removedUrl and "Трек удалён из «Дедов топ»." or "Файл скрыт из «Дедов топ».", 0)
            OpenMenuFor(ply, 1)

        elseif act == "sa_unhide_all" then
            if not IsDedushkaSuperAdmin(ply) then return end
            DedovCfg.hidden = {}
            SaveDedovCfg()
            ScanDedovTopFolder(false)
            SendRadioChat(ply, "Все скрытые локальные MP3 возвращены в «Дедов топ»!", 1)
            OpenMenuFor(ply, 1)
        end
    end)
end

if CLIENT then
    local C_TAG   = Color(0, 224, 255)
    local C_GOLD  = Color(255, 198, 48)
    local C_INFO  = Color(230, 244, 255)
    local C_OK    = Color(75, 255, 165)
    local C_ERR   = Color(255, 95, 110)
    local C_BG    = Color(10, 15, 26, 248)
    local C_CARD  = Color(18, 26, 44, 235)
    local C_ROW   = Color(14, 20, 34, 235)
    local C_LINE  = Color(0, 210, 255, 130)
    local C_BTN   = Color(0, 155, 210, 210)
    local C_BTNH  = Color(0, 215, 255, 245)
    local C_GRN   = Color(32, 185, 115, 220)
    local C_GRNH  = Color(48, 225, 145, 245)
    local C_RED   = Color(205, 55, 75, 215)
    local C_REDH  = Color(245, 75, 95, 240)
    local C_MUT   = Color(155, 175, 205)

    -- ====== КЛИЕНТСКИЙ 3D YOUTUBE-ПЛЕЕР ДЛЯ СТАЦИОНАРНЫХ РАДИО ======
    local RadioYTPlayers = {} -- [entIdx] = { ytPanel = DHTML, vid = "", lastVol = -1, nextTick = 0 }
    local RadioYTRemote  = {} -- [entIdx] = { vid = "" }

    local function BuildRadioYouTubeHTML(vid, initVol)
        local volInt = math_Clamp(math_floor((tonumber(initVol) or 0.7) * 100 + 0.5), 0, 100)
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

    local function StopClientRadioYT(entIdx, clearRemote)
        if clearRemote then RadioYTRemote[entIdx] = nil end
        local rec = RadioYTPlayers[entIdx]
        if not rec then return end
        if IsValid(rec.ytPanel) then rec.ytPanel:Remove() end
        RadioYTPlayers[entIdx] = nil
    end

    local function StartClientRadioYT(entIdx, vid)
        if not (vid and #vid == 11 and string.match(vid, "^[%w_%-]+$")) then return end
        RadioYTRemote[entIdx] = { vid = vid }
        StopClientRadioYT(entIdx, false)
        local cvMute = GetConVar("cl_streamradio_mute")
        if cvMute and cvMute:GetBool() then return end

        local pnl = vgui.Create("DHTML")
        if not IsValid(pnl) then return end
        pnl:SetSize(1, 1)
        pnl:SetPos(-10, -10)
        pnl:SetMouseInputEnabled(false)
        pnl:SetKeyboardInputEnabled(false)
        pnl:SetAllowLua(false)
        pnl:SetVisible(true)
        local cvVol = GetConVar("cl_streamradio_volume")
        local initVol = cvVol and math_Clamp(cvVol:GetFloat(), 0, 1) or 0.7
        pnl:SetHTML(BuildRadioYouTubeHTML(vid, initVol))
        RadioYTPlayers[entIdx] = { ytPanel = pnl, vid = vid, lastVol = math_floor(initVol * 100 + 0.5), nextTick = 0 }
    end

    net.Receive("IC_Radio_YTSync", function()
        local entIdx = net.ReadUInt(16)
        local active = net.ReadBool()
        if not active then
            StopClientRadioYT(entIdx, true)
            return
        end
        local vid = net.ReadString()
        local _title = net.ReadString()
        StartClientRadioYT(entIdx, vid)
    end)

    hook.Add("ShutDown", "Ironclad_Radio_YTClientCleanup", function()
        for entIdx in pairs(RadioYTPlayers) do
            StopClientRadioYT(entIdx, true)
        end
    end)

    local YT_MAX_DIST = 1100
    local YT_MAX_DIST_SQR = YT_MAX_DIST * YT_MAX_DIST
    local YT_FULL_DIST = 220

    hook.Add("Think", "Ironclad_Radio_YT3DUpdate", function()
        if not next(RadioYTPlayers) then return end
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        local lpPos = lp:GetPos()
        local cvMute = GetConVar("cl_streamradio_mute")
        local cvVol  = GetConVar("cl_streamradio_volume")
        local muted  = cvMute and cvMute:GetBool() or false
        local vol    = muted and 0 or (cvVol and math_Clamp(cvVol:GetFloat(), 0, 1) or 0.7)
        local now    = CurTime()

        for entIdx, rec in pairs(RadioYTPlayers) do
            local ent = Entity(entIdx)
            if not IsValid(ent) then
                StopClientRadioYT(entIdx, true)
            elseif IsValid(rec.ytPanel) and now >= (rec.nextTick or 0) then
                rec.nextTick = now + 0.25
                local distSqr = ent:GetPos():DistToSqr(lpPos)
                local targetVol = 0
                if not muted and vol > 0 and distSqr < YT_MAX_DIST_SQR then
                    local dist = math_sqrt(distSqr)
                    local factor = 1
                    if dist > YT_FULL_DIST then
                        factor = math_Clamp(1 - (dist - YT_FULL_DIST) / (YT_MAX_DIST - YT_FULL_DIST), 0, 1)
                    end
                    targetVol = math_floor(vol * factor * 100 + 0.5)
                end
                if targetVol ~= rec.lastVol then
                    rec.lastVol = targetVol
                    rec.ytPanel:RunJavascript("if(window.icSetVol){window.icSetVol(" .. targetVol .. ");}")
                end
            end
        end
    end)

    net.Receive("IC_Radio_Chat", function()
        local msg = net.ReadString()
        local t = net.ReadUInt(4)
        local col = (t == 1) and C_OK or ((t == 2) and C_ERR or C_INFO)
        chat.AddText(C_TAG, "[РАДИО] ", col, msg)
    end)

    surface.CreateFont("IC_Rad_Title", { font = "Roboto", size = 20, weight = 800, extended = true })
    surface.CreateFont("IC_Rad_Text",  { font = "Roboto", size = 15, weight = 600, extended = true })
    surface.CreateFont("IC_Rad_Small", { font = "Roboto", size = 13, weight = 500, extended = true })

    local activeFrame
    local function BuildRadioUI(st)
        if IsValid(activeFrame) then activeFrame:Remove() end
        local myCount = tonumber(st.myCount) or 0
        local isSA    = st.isSA == true
        local topList = istable(st.top) and st.top or {}
        local curTab  = tonumber(st.tab) or 1

        local fr = vgui.Create("DFrame")
        activeFrame = fr
        fr:SetSize(640, 595)
        fr:Center()
        fr:SetTitle("")
        fr:ShowCloseButton(false)
        fr:MakePopup()
        fr.Paint = function(self, w, h)
            draw.RoundedBox(10, 0, 0, w, h, C_BG)
            surface.SetDrawColor(C_LINE)
            surface.DrawOutlinedRect(0, 0, w, h, 2)
            draw.SimpleText("IRONCLAD | 3D РАДИО + YOUTUBE И «ДЕДОВ ТОП» (!радио)", "IC_Rad_Title", 18, 14, C_TAG)
            draw.SimpleText("Твоих радио на карте: " .. myCount .. " / 2  |  Поддержка прямых потоков и ссылок YouTube", "IC_Rad_Small", 18, 38, C_MUT)
        end

        local closeBtn = vgui.Create("DButton", fr)
        closeBtn:SetSize(30, 30)
        closeBtn:SetPos(fr:GetWide() - 40, 12)
        closeBtn:SetText("X")
        closeBtn:SetFont("IC_Rad_Text")
        closeBtn:SetTextColor(color_white)
        closeBtn.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and C_REDH or C_CARD)
        end
        closeBtn.DoClick = function() fr:Close() end

        -- Контейнер для вкладок
        local content = vgui.Create("DPanel", fr)
        content:SetPos(16, 104)
        content:SetSize(fr:GetWide() - 32, 428)
        content.Paint = function() end

        local function RenderTab(tabId)
            curTab = tabId
            content:Clear()

            if tabId == 1 then
                -- === ВКЛАДКА 1: ДЕДОВ ТОП ===
                local topH = isSA and 346 or 424
                local card = vgui.Create("DPanel", content)
                card:SetPos(0, 0)
                card:SetSize(content:GetWide(), topH)
                card.Paint = function(self, w, h)
                    draw.RoundedBox(8, 0, 0, w, h, C_CARD)
                    draw.SimpleText("ДЕДОВ ТОП (" .. #topList .. " треков)  |  Папка MP3: sound/dedov_top/", "IC_Rad_Small", 12, 10, C_GOLD)
                end

                local sc = vgui.Create("DScrollPanel", card)
                sc:SetPos(8, 32)
                sc:SetSize(card:GetWide() - 16, card:GetTall() - 40)

                if #topList == 0 then
                    local empty = vgui.Create("DLabel", sc)
                    empty:Dock(TOP)
                    empty:SetTall(44)
                    empty:SetFont("IC_Rad_Text")
                    empty:SetTextColor(C_MUT)
                    empty:SetText("  Пока пусто. Дедушка может закинуть .mp3 в sound/dedov_top/ или добавить трек по ссылке ниже!")
                else
                    for i = 1, #topList do
                        local item = topList[i]
                        local row = vgui.Create("DPanel", sc)
                        row:Dock(TOP)
                        row:DockMargin(2, 2, 2, 4)
                        row:SetTall(38)
                        local isYt = (item.kind ~= "file") and (ExtractYouTubeID(tostring(item.url or "")) ~= nil)
                        local badge = (item.kind == "file") and "[MP3]" or (isYt and "[YT]" or "[URL]")
                        local bCol  = (item.kind == "file") and C_GOLD or (isYt and C_ERR or C_TAG)
                        row.Paint = function(self, w, h)
                            draw.RoundedBox(6, 0, 0, w, h, C_ROW)
                            draw.SimpleText(badge, "IC_Rad_Small", 10, h * 0.5, bCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                            draw.SimpleText(tostring(item.title), "IC_Rad_Text", 58, h * 0.5, C_INFO, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        end

                        if isSA then
                            local bDel = vgui.Create("DButton", row)
                            bDel:Dock(RIGHT); bDel:DockMargin(4, 5, 6, 5); bDel:SetWide(68)
                            bDel:SetText("УДАЛ."); bDel:SetFont("IC_Rad_Small"); bDel:SetTextColor(color_white)
                            bDel.Paint = function(self, w, h) draw.RoundedBox(5, 0, 0, w, h, self:IsHovered() and C_REDH or C_RED) end
                            bDel.DoClick = function()
                                net.Start("IC_Radio_Act")
                                    net.WriteString("sa_delete")
                                    net.WriteString(item.id)
                                net.SendToServer()
                            end

                            local bRen = vgui.Create("DButton", row)
                            bRen:Dock(RIGHT); bRen:DockMargin(4, 5, 0, 5); bRen:SetWide(64)
                            bRen:SetText("ИЗМ."); bRen:SetFont("IC_Rad_Small"); bRen:SetTextColor(color_white)
                            bRen.Paint = function(self, w, h) draw.RoundedBox(5, 0, 0, w, h, self:IsHovered() and C_BTNH or C_BTN) end
                            bRen.DoClick = function()
                                Derma_StringRequest("Переименовать трек", "Введи новое название трека:", item.title, function(txt)
                                    net.Start("IC_Radio_Act")
                                        net.WriteString("sa_rename")
                                        net.WriteString(item.id)
                                        net.WriteString(txt or "")
                                    net.SendToServer()
                                end)
                            end
                        end

                        local bPlay = vgui.Create("DButton", row)
                        bPlay:Dock(RIGHT); bPlay:DockMargin(4, 5, 4, 5); bPlay:SetWide(92)
                        bPlay:SetText("ИГРАТЬ"); bPlay:SetFont("IC_Rad_Small"); bPlay:SetTextColor(color_white)
                        bPlay.Paint = function(self, w, h) draw.RoundedBox(5, 0, 0, w, h, self:IsHovered() and C_GRNH or C_GRN) end
                        bPlay.DoClick = function()
                            net.Start("IC_Radio_Act")
                                net.WriteString("play_top")
                                net.WriteString(item.id)
                            net.SendToServer()
                        end
                    end
                end

                -- Панель управления SuperAdmin для «Дедов топ»
                if isSA then
                    local saBox = vgui.Create("DPanel", content)
                    saBox:SetPos(0, 354)
                    saBox:SetSize(content:GetWide(), 72)
                    saBox.Paint = function(self, w, h)
                        draw.RoundedBox(8, 0, 0, w, h, C_CARD)
                        draw.SimpleText("УПРАВЛЕНИЕ ДЕДУШКИ (SUPERADMIN):", "IC_Rad_Small", 12, 8, C_GOLD)
                    end

                    local bScan = vgui.Create("DButton", saBox)
                    bScan:SetPos(12, 30); bScan:SetSize(188, 32)
                    bScan:SetText("ОБНОВИТЬ ПАПКУ MP3"); bScan:SetFont("IC_Rad_Small"); bScan:SetTextColor(color_white)
                    bScan.Paint = function(self, w, h) draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and C_BTNH or C_BTN) end
                    bScan.DoClick = function()
                        net.Start("IC_Radio_Act"); net.WriteString("sa_rescan"); net.SendToServer()
                    end

                    local bAdd = vgui.Create("DButton", saBox)
                    bAdd:SetPos(208, 30); bAdd:SetSize(192, 32)
                    bAdd:SetText("+ ДОБАВИТЬ ТРЕК (URL/YT)"); bAdd:SetFont("IC_Rad_Small"); bAdd:SetTextColor(color_white)
                    bAdd.Paint = function(self, w, h) draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and C_GRNH or C_GRN) end
                    bAdd.DoClick = function()
                        Derma_StringRequest("Новый трек в «Дедов топ»", "Шаг 1/2: Введи название трека:", "", function(titleTxt)
                            if string.Trim(titleTxt or "") == "" then return end
                            Derma_StringRequest("Новый трек в «Дедов топ»", "Шаг 2/2: Вставь ссылку YouTube или прямую ссылку (.mp3/.ogg/поток):", "", function(urlTxt)
                                net.Start("IC_Radio_Act")
                                    net.WriteString("sa_add_url")
                                    net.WriteString(titleTxt)
                                    net.WriteString(urlTxt or "")
                                net.SendToServer()
                            end)
                        end)
                    end

                    local bUnhide = vgui.Create("DButton", saBox)
                    bUnhide:SetPos(408, 30); bUnhide:SetSize(188, 32)
                    bUnhide:SetText("ВЕРНУТЬ СКРЫТЫЕ MP3"); bUnhide:SetFont("IC_Rad_Small"); bUnhide:SetTextColor(color_white)
                    bUnhide.Paint = function(self, w, h) draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and C_BTNH or C_ROW) end
                    bUnhide.DoClick = function()
                        net.Start("IC_Radio_Act"); net.WriteString("sa_unhide_all"); net.SendToServer()
                    end
                end
            else
                -- === ВКЛАДКА 2: РАДИОСТАНЦИИ, СВОЯ ССЫЛКА (РАДИО / YOUTUBE) И ГРОМКОСТЬ ===
                local stCard = vgui.Create("DPanel", content)
                stCard:SetPos(0, 0)
                stCard:SetSize(content:GetWide(), 248)
                stCard.Paint = function(self, w, h)
                    draw.RoundedBox(8, 0, 0, w, h, C_CARD)
                    draw.SimpleText("ПОПУЛЯРНЫЕ РАДИОСТАНЦИИ (ВКЛЮЧЕНИЕ В 1 КЛИК):", "IC_Rad_Small", 12, 10, C_TAG)
                end

                for i = 1, #STATIONS do
                    local stItem = STATIONS[i]
                    local colIdx = (i - 1) % 2
                    local rowIdx = math.floor((i - 1) / 2)
                    local b = vgui.Create("DButton", stCard)
                    b:SetSize(288, 36)
                    b:SetPos(12 + colIdx * 296, 32 + rowIdx * 42)
                    b:SetText("")
                    b.Paint = function(self, w, h)
                        draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and C_BTNH or C_BTN)
                        draw.SimpleText(stItem.name, "IC_Rad_Text", 12, h * 0.5, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        draw.SimpleText(stItem.tag, "IC_Rad_Small", w - 10, h * 0.5, C_INFO, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    end
                    b.DoClick = function()
                        net.Start("IC_Radio_Act")
                            net.WriteString("preset")
                            net.WriteUInt(i, 8)
                        net.SendToServer()
                    end
                end

                local urlCard = vgui.Create("DPanel", content)
                urlCard:SetPos(0, 256)
                urlCard:SetSize(content:GetWide(), 82)
                urlCard.Paint = function(self, w, h)
                    draw.RoundedBox(8, 0, 0, w, h, C_CARD)
                    draw.SimpleText("СВОЯ ССЫЛКА (РАДИО / .MP3 / .OGG ИЛИ YOUTUBE):", "IC_Rad_Small", 12, 8, C_TAG)
                    draw.SimpleText("Работают прямые ссылки http/https и ссылки youtube.com / youtu.be", "IC_Rad_Small", 12, 62, C_MUT)
                end

                local urlIn = vgui.Create("DTextEntry", urlCard)
                urlIn:SetPos(12, 28); urlIn:SetSize(458, 30); urlIn:SetFont("IC_Rad_Text")
                urlIn:SetPlaceholderText("https://youtu.be/... или https://... (.mp3 / радиопоток)")

                local function SubmitCustom()
                    local u = string.Trim(urlIn:GetValue() or "")
                    if u == "" then return end
                    net.Start("IC_Radio_Act"); net.WriteString("custom"); net.WriteString(u); net.SendToServer()
                end
                urlIn.OnEnter = SubmitCustom

                local playBtn = vgui.Create("DButton", urlCard)
                playBtn:SetPos(478, 28); playBtn:SetSize(118, 30)
                playBtn:SetText("ВКЛЮЧИТЬ"); playBtn:SetFont("IC_Rad_Text"); playBtn:SetTextColor(color_white)
                playBtn.Paint = function(self, w, h) draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and C_GRNH or C_GRN) end
                playBtn.DoClick = SubmitCustom

                local cfgCard = vgui.Create("DPanel", content)
                cfgCard:SetPos(0, 346)
                cfgCard:SetSize(content:GetWide(), 76)
                cfgCard.Paint = function(self, w, h)
                    draw.RoundedBox(8, 0, 0, w, h, C_CARD)
                    draw.SimpleText("ЛИЧНАЯ ГРОМКОСТЬ РАДИО НА СЕРВЕРЕ (ТОЛЬКО ДЛЯ ТЕБЯ):", "IC_Rad_Small", 12, 10, C_TAG)
                end

                local cvMute = GetConVar("cl_streamradio_mute")
                local cvVol  = GetConVar("cl_streamradio_volume")

                local muteBtn = vgui.Create("DButton", cfgCard)
                muteBtn:SetPos(12, 32); muteBtn:SetSize(230, 32)
                muteBtn:SetFont("IC_Rad_Text"); muteBtn:SetTextColor(color_white)
                local function UpdateMuteLabel()
                    local muted = cvMute and cvMute:GetBool()
                    muteBtn:SetText(muted and "ЗВУК ВЫКЛ (ВКЛЮЧИТЬ)" or "ЗАГЛУШИТЬ ВСЁ РАДИО")
                end
                UpdateMuteLabel()
                muteBtn.Paint = function(self, w, h)
                    local muted = cvMute and cvMute:GetBool()
                    local col = muted and (self:IsHovered() and C_GRNH or C_GRN) or (self:IsHovered() and C_REDH or C_RED)
                    draw.RoundedBox(6, 0, 0, w, h, col)
                end
                muteBtn.DoClick = function()
                    local muted = cvMute and cvMute:GetBool()
                    RunConsoleCommand("cl_streamradio_mute", muted and "0" or "1")
                    if not muted then
                        for entIdx in pairs(RadioYTPlayers) do
                            StopClientRadioYT(entIdx, false)
                        end
                    else
                        for entIdx, stYt in pairs(RadioYTRemote) do
                            if not RadioYTPlayers[entIdx] and IsValid(Entity(entIdx)) then
                                StartClientRadioYT(entIdx, stYt.vid)
                            end
                        end
                    end
                    timer.Simple(0.05, UpdateMuteLabel)
                end

                local volSlider = vgui.Create("DNumSlider", cfgCard)
                volSlider:SetPos(256, 30); volSlider:SetSize(340, 36)
                volSlider:SetText("Громкость:"); volSlider:SetMin(0); volSlider:SetMax(1); volSlider:SetDecimals(2)
                volSlider:SetValue(cvVol and cvVol:GetFloat() or 0.7)
                volSlider.OnValueChanged = function(_, val)
                    RunConsoleCommand("cl_streamradio_volume", tostring(math_Clamp(val, 0, 1)))
                end
            end
        end

        -- Кнопки переключения вкладок
        local t1 = vgui.Create("DButton", fr)
        t1:SetPos(16, 62); t1:SetSize(300, 34)
        t1:SetText("ДЕДОВ ТОП (" .. #topList .. ")"); t1:SetFont("IC_Rad_Text"); t1:SetTextColor(color_white)
        t1.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, (curTab == 1) and C_GOLD or (self:IsHovered() and C_BTNH or C_CARD))
        end
        t1.DoClick = function() RenderTab(1) end

        local t2 = vgui.Create("DButton", fr)
        t2:SetPos(324, 62); t2:SetSize(300, 34)
        t2:SetText("РАДИОСТАНЦИИ И СВОЯ ССЫЛКА"); t2:SetFont("IC_Rad_Text"); t2:SetTextColor(color_white)
        t2.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, (curTab == 2) and C_BTN or (self:IsHovered() and C_BTNH or C_CARD))
        end
        t2.DoClick = function() RenderTab(2) end

        RenderTab(curTab)

        -- Нижняя панель действий
        local bSpawn = vgui.Create("DButton", fr)
        bSpawn:SetPos(16, 540); bSpawn:SetSize(196, 40)
        bSpawn:SetText("ПОСТАВИТЬ РАДИО"); bSpawn:SetFont("IC_Rad_Text"); bSpawn:SetTextColor(color_white)
        bSpawn.Paint = function(self, w, h) draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and C_GRNH or C_GRN) end
        bSpawn.DoClick = function() net.Start("IC_Radio_Act"); net.WriteString("spawn"); net.SendToServer() end

        local bStop = vgui.Create("DButton", fr)
        bStop:SetPos(222, 540); bStop:SetSize(196, 40)
        bStop:SetText("СТОП МУЗЫКА"); bStop:SetFont("IC_Rad_Text"); bStop:SetTextColor(color_white)
        bStop.Paint = function(self, w, h) draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and C_BTNH or C_BTN) end
        bStop.DoClick = function() net.Start("IC_Radio_Act"); net.WriteString("stop"); net.SendToServer() end

        local bDel = vgui.Create("DButton", fr)
        bDel:SetPos(428, 540); bDel:SetSize(196, 40)
        bDel:SetText("УДАЛИТЬ МОИ РАДИО"); bDel:SetFont("IC_Rad_Text"); bDel:SetTextColor(color_white)
        bDel.Paint = function(self, w, h) draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and C_REDH or C_RED) end
        bDel.DoClick = function() net.Start("IC_Radio_Act"); net.WriteString("remove_all"); net.SendToServer() end
    end

    net.Receive("IC_Radio_Open", function()
        local sz = net.ReadUInt(16)
        if sz <= 0 or sz > 60000 then return end
        local raw = net.ReadData(sz)
        local json = util.Decompress(raw) or "{}"
        local st = util.JSONToTable(json)
        if not istable(st) then st = {} end
        local ok, err = xpcall(function() BuildRadioUI(st) end, debug.traceback)
        if not ok then
            chat.AddText(C_ERR, "[РАДИО ОШИБКА UI] ", C_INFO, tostring(err))
        end
    end)
end

