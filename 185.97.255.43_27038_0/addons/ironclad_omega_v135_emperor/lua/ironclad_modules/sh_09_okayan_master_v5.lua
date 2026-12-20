-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_09_okayan_master_v5.lua
--[[
================================================================================
  IRONCLAD DEDOVO OKAYANIE V5.0 - NEON EDITION
  Сервер: «Дедушка|Песочница» | Часть комплекса Ironclad Omega V120.0
================================================================================
  Сохранены ВСЕ 61 фраза окаяния, анти-реконнект (PData), тотальная блокировка
  спавна/оружия/тулов/ноклипа, поджог без урона, 3D2D-метка «ОКАЯННЫЙ ПОДЛЕЦ»
  и финальный выбор осознания (+1000 поинтов или заморозка).
  Новое в V5.0: Неоновое Zero-Overlap меню в стиле Ironclad, пресеты времени
  и причин, выдача/отзыв доступа к окаянию кнопкой из списка, 0 эмодзи и 0 лагов.
================================================================================
]]

local OKAYAN_MESSAGES = {
    "У тебя есть возможность стать частью прекрасного дружного комьюнити, и от тебя зависит Твой выбор.",
    "Админ видит логи, а игроки видят твою суть. Не разочаровывай их.",
    "Разве сложно нормально играть? Зашел на сервер - уважай чужой труд!",
    "Совесть - лучший контролер, но твоя явно в отпуске.",
    "Играешь ты, а стыдно Дедушке.",
    "Если ты разбойник - здесь тебе не место!",
    "Ты горишь не от страха, а от твоих косяков. Одумайся!",
    "Быть крутым - это помогать новичкам, а не мешать всем вокруг.",
    "Ты сейчас как заноза в пятке: больно, бесит и скоро вытащат.",
    "Хочешь хаоса? Иди в одиночную игру, здесь люди отдыхают.",
    "Даже Грэк в шоке от твоих выходок.",
    "Твоя карма сейчас падает быстрее, чем кирпич с крыши.",
    "Не заставляй Дедушку доставать тапок... Виртуальный тапок.",
    "Ты тратишь свое время на пакости. А мог бы стать легендой сервера.",
    "Внимательно читай буквы на экране - в них мудрость поколений.",
    "Твое окаяние - это не конец, это начало твоего исправления.",
    "Сервер - это дом, а в доме не гадят.",
    "Сила есть - ума не надо? Здесь это не работает.",
    "Подумай о своем поведении, а стоило оно того?",
    "Каждый твой клик - это выбор. Ты выбрал путь подлеца.",
    "Мир велик, а ты в нем решил стать помехой.",
    "Дедушкино наставление дойдет до тебя через окаяние.",
    "Уважение не покупается в PointShop, оно заслуживается.",
    "Твой физган - не игрушка для издевательств.",
    "Остановись. Выдохни. Начни играть нормально.",
    "Гармония сервера нарушена твоим неадекватным поведением.",
    "Сквернословие и хаос - удел слабых.",
    "Дедушка не злится, Дедушка разочарован.",
    "Не строй из себя героя, мешая другим.",
    "Правила написаны для всех.",
    "Вернись в реальность и начни созидать!",
    "Не плюй в колодец, из которого пьешь. Тебе здесь еще играть.",
    "Вместо того чтобы портить игру другим, лучше бы сделал что-то полезное.",
    "Твое поведение вызывает лишь снисходительную улыбку, а не уважение.",
    "Токсичность - это не показатель крутости, это признак слабости.",
    "Настоящий скилл - это умение играть честно и по правилам.",
    "Дедушка все видит. От кармы не уйдешь, сколько не прячься.",
    "Думал, что останешься безнаказанным? Это так не работает.",
    "Троллинг - удел тех, кому нечего показать на деле.",
    "Относись к другим игрокам так, как хочешь, чтобы относились к тебе.",
    "Твой путь разрушения привел тебя в этот тупик.",
    "Сервер живет благодаря адекватному комьюнити. Стань его частью, а не язвой.",
    "Смейся, пока можешь. Правосудие сервера неизбежно.",
    "В следующий раз подумай дважды, прежде чем портить людям игру.",
    "Твоя репутация здесь стоит гораздо больше, чем минутная шалость.",
    "Каждое твое действие имеет последствия. И вот одно из них.",
    "Будь человеком, а не ходячей проблемой для сервера.",
    "Даже у ангельского терпения администрации есть предел.",
    "Твои отговорки не исправят испорченного настроения других игроков.",
    "Агрессия и хаос не сделают тебя победителем в этой жизни.",
    "Скрыться не выйдет. Логи сервера помнят каждый твой шаг.",
    "Один глупый поступок может перечеркнуть десятки хороших дел.",
    "Тебе дали возможность играть нормально. Почему ты ей не воспользовался?",
    "Возвращайся к адекватному поведению или готовься к прощанию.",
    "Истинная сила заключается в самоконтроле и уважении.",
    "Нельзя просто так прийти и разрушить чужой труд безнаказанно.",
    "Незнание или глупость не освобождают от дедушкиного окаяния.",
    "Пока ты мешаешь другим, ты в первую очередь теряешь свое время.",
    "Задумайся: для чего ты вообще зашел на этот сервер? Чтобы мешать?",
    "Правила существуют не для того, чтобы их нарушать, а чтобы всем было комфортно.",
    "Исправься, пока не стало слишком поздно. Шанс дается не всегда.",
}

local OWNER_SIDS = { ["STEAM_0:1:381031819"] = true, ["STEAM_0:0:538740715"] = true }

local function IsDedushka(ply)
    if not IsValid(ply) then return false end
    if OWNER_SIDS[ply:SteamID()] or ply:IsSuperAdmin() then return true end
    return string.lower(tostring(ply:GetUserGroup() or "")) == "superadmin"
end

local function CanUseOkayan(ply)
    if not IsValid(ply) then return false end
    if IsDedushka(ply) then return true end
    local group = string.lower(tostring(ply:GetUserGroup() or ""))
    if group == "superadmin" or group == "admin" or group == "ga" or group == "operator" then return true end
    return ply:GetPData("OkayanAccess", "0") == "1"
end

if SERVER then
    util.AddNetworkString("StartOkayanEffect")
    util.AddNetworkString("StopOkayanEffect")
    util.AddNetworkString("OpenOkayanMenu")
    util.AddNetworkString("SendOkayanAction")
    util.AddNetworkString("OkayanToggleAccess")
    util.AddNetworkString("OkayanFinishChoice")
    util.AddNetworkString("StopOkayanForce")
    util.AddNetworkString("OkayanColoredChat")

    local function SendColoredChat(target, ...)
        local args = { ... }
        net.Start("OkayanColoredChat")
        net.WriteUInt(#args, 8)
        for i = 1, #args do
            local v = args[i]
            if IsColor(v) then
                net.WriteBool(true)
                net.WriteUInt(v.r, 8); net.WriteUInt(v.g, 8); net.WriteUInt(v.b, 8)
            else
                net.WriteBool(false)
                net.WriteString(tostring(v))
            end
        end
        if target then net.Send(target) else net.Broadcast() end
    end

    local function FullCleanPlayer(ply)
        if not IsValid(ply) then return end
        ply:SetNWBool("IsBeingOkayan", false)
        ply:SetNWBool("IsFrozenBadly", false)
        ply:SetPData("Okayan_ActiveUntil", 0)
        ply:SetPData("Okayan_JailTime", 0)
        ply.Okayan_AwaitingChoice = false
        ply:UnLock()
        ply:Extinguish()
        ply:SetColor(Color(255, 255, 255, 255))
        timer.Remove("OkayanProc_" .. ply:SteamID64())
        timer.Remove("JailRelease_" .. ply:SteamID64())
    end

    hook.Add("PlayerSay", "OkayanChatCommands", function(ply, text)
        if not IsValid(ply) then return end
        local low = string.lower(string.Trim(text or ""))
        if low == "!окаяниевыдача" or low == "/окаяниевыдача" then
            if not IsDedushka(ply) then return "" end
            local tr = ply:GetEyeTrace()
            local target = tr and tr.Entity
            if IsValid(target) and target:IsPlayer() then
                local has = target:GetPData("OkayanAccess", "0") == "1"
                target:SetPData("OkayanAccess", has and "0" or "1")
                SendColoredChat(ply, has and Color(255, 68, 96) or Color(40, 225, 130),
                    has and "[ОКАЯНИЕ] Доступ ЗАБРАН у " or "[ОКАЯНИЕ] Доступ ВЫДАН игроку ", Color(0, 215, 255), target:Nick())
            else
                SendColoredChat(ply, Color(255, 196, 48), "[ОКАЯНИЕ] Нужно смотреть на игрока!")
            end
            return ""
        elseif low == "!окаяние" or low == "/окаяние" or low == "!okayan" then
            if not CanUseOkayan(ply) then return "" end
            net.Start("OpenOkayanMenu")
            net.WriteBool(IsDedushka(ply))
            net.Send(ply)
            return ""
        end
    end)


    concommand.Add("ironclad_open_okayan", function(ply)
        if not IsValid(ply) or not CanUseOkayan(ply) then
            if IsValid(ply) then SendColoredChat(ply, Color(255, 68, 96), "[ОКАЯНИЕ] У тебя нет доступа к Дедову Окаянию!") end
            return
        end
        net.Start("OpenOkayanMenu")
        net.WriteBool(IsDedushka(ply))
        net.Send(ply)
    end)

    hook.Add("PlayerSpawn", "OkayanMaintainEffects", function(ply)
        timer.Simple(0.1, function()
            if not IsValid(ply) then return end
            if ply:GetNWBool("IsBeingOkayan") then
                local remain = (tonumber(ply:GetPData("Okayan_ActiveUntil", 0)) or 0) - os.time()
                if remain > 0 then ply:Ignite(remain); ply:StripWeapons() end
            end
            if ply:GetNWBool("IsFrozenBadly") then
                ply:Lock(); ply:StripWeapons(); ply:SetColor(Color(255, 40, 40, 255))
            end
        end)
    end)

    hook.Add("PlayerAuthed", "OkayanAntiReconnect", function(ply)
        if not IsValid(ply) then return end
        local now = os.time()
        local activeUntil = tonumber(ply:GetPData("Okayan_ActiveUntil", 0)) or 0
        local jailUntil = tonumber(ply:GetPData("Okayan_JailTime", 0)) or 0

        if activeUntil > now then
            local remain = activeUntil - now
            ply:SetNWBool("IsBeingOkayan", true)
            net.Start("StartOkayanEffect"); net.Send(ply)
            timer.Create("OkayanProc_" .. ply:SteamID64(), remain, 1, function()
                if IsValid(ply) then
                    ply:SetNWBool("IsBeingOkayan", false); ply:Extinguish()
                    ply.Okayan_AwaitingChoice = true
                    net.Start("StopOkayanEffect"); net.Send(ply)
                end
            end)
        end
        if jailUntil > now then
            ply:SetNWBool("IsFrozenBadly", true)
            timer.Create("JailRelease_" .. ply:SteamID64(), jailUntil - now, 1, function() FullCleanPlayer(ply) end)
        end
    end)

    hook.Add("PlayerCanPickupWeapon", "OkayanPreventWeaponPickup", function(ply)
        if IsValid(ply) and (ply:GetNWBool("IsBeingOkayan") or ply:GetNWBool("IsFrozenBadly")) then return false end
    end)

    local function PreventOkayanSpawn(ply)
        if IsValid(ply) and (ply:GetNWBool("IsBeingOkayan") or ply:GetNWBool("IsFrozenBadly")) then return false end
    end
    for _, hk in ipairs({
        "PlayerSpawnProp", "PlayerSpawnVehicle", "PlayerSpawnNPC", "PlayerSpawnRagdoll",
        "PlayerSpawnSENT", "PlayerSpawnSWEP", "PlayerGiveSWEP", "PlayerSpawnEffect",
        "CanTool", "CanProperty", "PlayerDrive", "PlayerNoClip",
    }) do
        hook.Add(hk, "OkayanPrevent_" .. hk, PreventOkayanSpawn)
    end

    net.Receive("OkayanToggleAccess", function(_, ply)
        if not IsDedushka(ply) then return end
        local target = net.ReadEntity()
        if not IsValid(target) or not target:IsPlayer() then return end
        local has = target:GetPData("OkayanAccess", "0") == "1"
        target:SetPData("OkayanAccess", has and "0" or "1")
        SendColoredChat(ply, has and Color(255, 68, 96) or Color(40, 225, 130),
            has and "[ОКАЯНИЕ] Доступ ЗАБРАН у " or "[ОКАЯНИЕ] Доступ ВЫДАН игроку ", Color(0, 215, 255), target:Nick())
    end)

    local function FormatMinutesRu(m)
        m = math.max(1, math.floor(tonumber(m) or 1))
        if m >= 1440 then
            local d = math.floor(m / 1440)
            local h = math.floor((m % 1440) / 60)
            local rm = m % 60
            return string.format("%d мин. (%d дн. %d ч. %d м.)", m, d, h, rm)
        elseif m >= 60 then
            return string.format("%d мин. (%d ч. %d м.)", m, math.floor(m / 60), m % 60)
        end
        return m .. " мин."
    end

    -- Глобальный серверный API Окаяния (для Мики, Голосований и модулей Ironclad)
    function _G.Ironclad_StopOkayan(target, initiatorName)
        if not IsValid(target) or not target:IsPlayer() then return false end
        FullCleanPlayer(target)
        net.Start("StopOkayanForce"); net.Send(target)
        SendColoredChat(nil, Color(185, 105, 255), "[ОКАЯНИЕ] ", Color(0, 215, 255), tostring(initiatorName or "Администратор"), Color(240, 244, 255), " помиловал игрока ", Color(40, 225, 130), target:Nick())
        return true
    end

    function _G.Ironclad_ApplyOkayan(target, durationSec, reason, initiatorName, freezeMins)
        if not IsValid(target) or not target:IsPlayer() then return false end
        local duration = math.Clamp(math.floor(tonumber(durationSec) or 60), 15, 525600 * 60)
        local oMins = math.max(1, math.floor((duration + 59) / 60))
        local fMins = math.Clamp(math.floor(tonumber(freezeMins) or 5), 1, 525600)
        local cleanReason = string.sub(string.Trim(tostring(reason or "Нарушение правил")), 1, 140)
        if cleanReason == "" then cleanReason = "Нарушение правил" end
        local actor = tostring(initiatorName or "МИКА")

        target.Okayan_FreezeDuration = fMins
        target:SetNWBool("IsBeingOkayan", true)
        target:SetPData("Okayan_ActiveUntil", os.time() + duration)
        target.Okayan_AwaitingChoice = false
        target:StripWeapons()
        target:Ignite(duration)

        local durLabel = (duration < 60) and (duration .. " сек.") or FormatMinutesRu(oMins)
        SendColoredChat(nil, Color(255, 196, 48), "========================================")
        SendColoredChat(nil, Color(255, 68, 96), "[ДЕДОВО ОКАЯНИЕ] Настигло игрока ", Color(0, 215, 255), target:Nick(), Color(255, 68, 96), "!")
        SendColoredChat(nil, Color(255, 196, 48), "Каитель: ", Color(0, 215, 255), actor, Color(255, 196, 48), "  |  Срок: ", Color(40, 225, 130), durLabel)
        SendColoredChat(nil, Color(255, 196, 48), "Причина: ", Color(240, 244, 255), cleanReason)
        SendColoredChat(nil, Color(255, 196, 48), "========================================")

        net.Start("StartOkayanEffect"); net.Send(target)
        timer.Create("OkayanProc_" .. target:SteamID64(), duration, 1, function()
            if IsValid(target) then
                target:SetNWBool("IsBeingOkayan", false); target:Extinguish()
                target.Okayan_AwaitingChoice = true
                net.Start("StopOkayanEffect"); net.Send(target)
            end
        end)
        return true
    end

    net.Receive("SendOkayanAction", function(_, ply)
        if not IsValid(ply) or not CanUseOkayan(ply) then return end
        local now = CurTime()
        ply._ironcladNetCD = ply._ironcladNetCD or {}
        if (ply._ironcladNetCD["SendOkayanAction"] or 0) > now then return end
        ply._ironcladNetCD["SendOkayanAction"] = now + 0.35

        local target = net.ReadEntity()
        local oMins = math.Clamp(net.ReadUInt(32) or 1, 1, 525600)
        local fMins = math.Clamp(net.ReadUInt(32) or 1, 1, 525600)
        local isStop = net.ReadBool()
        local reason = string.sub(string.Trim(net.ReadString() or "Нарушение правил"), 1, 140)
        if not IsValid(target) or not target:IsPlayer() then return end
        if IsDedushka(target) and not IsDedushka(ply) then return end

        if isStop then
            FullCleanPlayer(target)
            net.Start("StopOkayanForce"); net.Send(target)
            SendColoredChat(nil, Color(185, 105, 255), "[ОКАЯНИЕ] ", Color(0, 215, 255), ply:Nick(), Color(240, 244, 255), " помиловал игрока ", Color(40, 225, 130), target:Nick())
        else
            local duration = oMins * 60
            target.Okayan_FreezeDuration = fMins
            target:SetNWBool("IsBeingOkayan", true)
            target:SetPData("Okayan_ActiveUntil", os.time() + duration)
            target.Okayan_AwaitingChoice = false
            target:StripWeapons()
            target:Ignite(duration)

            SendColoredChat(nil, Color(255, 196, 48), "========================================")
            SendColoredChat(nil, Color(255, 68, 96), "[ДЕДОВО ОКАЯНИЕ] Настигло игрока ", Color(0, 215, 255), target:Nick(), Color(255, 68, 96), "!")
            SendColoredChat(nil, Color(255, 196, 48), "Каитель: ", Color(0, 215, 255), ply:Nick(), Color(255, 196, 48), "  |  Срок: ", Color(40, 225, 130), FormatMinutesRu(oMins))
            SendColoredChat(nil, Color(255, 196, 48), "Причина: ", Color(240, 244, 255), reason)
            SendColoredChat(nil, Color(255, 196, 48), "========================================")

            net.Start("StartOkayanEffect"); net.Send(target)
            timer.Create("OkayanProc_" .. target:SteamID64(), duration, 1, function()
                if IsValid(target) then
                    target:SetNWBool("IsBeingOkayan", false); target:Extinguish()
                    target.Okayan_AwaitingChoice = true
                    net.Start("StopOkayanEffect"); net.Send(target)
                end
            end)
        end
    end)

    net.Receive("OkayanFinishChoice", function(_, ply)
        if not IsValid(ply) or not ply.Okayan_AwaitingChoice then return end
        ply.Okayan_AwaitingChoice = false
        if net.ReadBool() then
            if ply.PS_GivePoints then pcall(ply.PS_GivePoints, ply, 1000) end
            if ply.PS2_AddStandardPoints then pcall(ply.PS2_AddStandardPoints, ply, 1000) end
            SendColoredChat(nil, Color(255, 196, 48), "[ОКАЯНИЕ] ", Color(0, 215, 255), ply:Nick(), Color(40, 225, 130), " осознал свои ошибки и получил +1 000 поинтов!")
            FullCleanPlayer(ply)
        else
            SendColoredChat(nil, Color(255, 68, 96), "[ОКАЯНИЕ] ", Color(0, 215, 255), ply:Nick(), Color(255, 68, 96), " отверг наставления и застыл в бесчестии!")
            local duration = (ply.Okayan_FreezeDuration or 30) * 60
            ply:SetPData("Okayan_JailTime", os.time() + duration)
            ply:SetNWBool("IsFrozenBadly", true)
            ply:Lock(); ply:StripWeapons(); ply:SetColor(Color(255, 40, 40, 255))
            timer.Create("JailRelease_" .. ply:SteamID64(), duration, 1, function() FullCleanPlayer(ply) end)
        end
    end)

    hook.Add("EntityTakeDamage", "OkayanNoDamage", function(target, dmginfo)
        if IsValid(target) and target:IsPlayer() and target:GetNWBool("IsBeingOkayan") and dmginfo:IsDamageType(DMG_BURN) then
            dmginfo:SetDamage(0)
        end
    end)
end

if CLIENT then
    surface.CreateFont("OkayanMedium",  { font = "Roboto", size = 42, weight = 800, extended = true })
    surface.CreateFont("Okayan_Title",  { font = "Roboto", size = 23, weight = 800, extended = true })
    surface.CreateFont("Okayan_Sec",    { font = "Roboto", size = 16, weight = 700, extended = true })
    surface.CreateFont("Okayan_Text",   { font = "Roboto", size = 15, weight = 500, extended = true })
    surface.CreateFont("Okayan_Small",  { font = "Roboto", size = 13, weight = 500, extended = true })

    local C = {
        bg      = Color(10, 13, 24, 248),
        hdr     = Color(16, 20, 36, 255),
        card    = Color(20, 26, 44, 244),
        cardH   = Color(28, 38, 64, 252),
        inp     = Color(12, 16, 28, 255),
        border  = Color(52, 66, 108, 190),
        text    = Color(240, 244, 255, 255),
        muted   = Color(152, 168, 202, 255),
        white   = Color(255, 255, 255, 255),
        black   = Color(0, 0, 0, 255),
        gold    = Color(255, 196, 48, 255),
        crimson = Color(255, 64, 96, 255),
        green   = Color(40, 225, 130, 255),
        cyan    = Color(0, 215, 255, 255),
        cyanS   = Color(0, 215, 255, 40),
        purple  = Color(185, 105, 255, 255),
    }

    local RAND_COLS = { C.crimson, C.green, C.cyan, C.gold, C.purple, C.white }
    local VEC_TAG   = Vector(0, 0, 95)
    local ANG_TAG   = Angle(0, 0, 90)
    local PP_TAB    = {
        ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
        ["$pp_colour_brightness"] = -0.05, ["$pp_colour_contrast"] = 1.1, ["$pp_colour_colour"] = 2,
        ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
    }

    net.Receive("OkayanColoredChat", function()
        local count = net.ReadUInt(8)
        local args = {}
        for i = 1, count do
            if net.ReadBool() then
                args[#args + 1] = Color(net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8))
            else
                args[#args + 1] = net.ReadString()
            end
        end
        if #args > 0 then chat.AddText(unpack(args)) end
    end)

    local msgIndex, curMsg, msgDieTime, curCol = 1, "", 0, C.white
    local wrappedLines = {}
    net.Receive("StartOkayanEffect", function() msgIndex, curMsg, msgDieTime = 1, "", 0; wrappedLines = {} end)
    net.Receive("StopOkayanForce", function() curMsg = ""; wrappedLines = {} end)

    local function WrapText(text, font, maxW)
        local words = string.Explode(" ", text)
        local lines, cur = {}, ""
        surface.SetFont(font)
        for i = 1, #words do
            local test = cur == "" and words[i] or (cur .. " " .. words[i])
            if surface.GetTextSize(test) > maxW then lines[#lines + 1] = cur; cur = words[i] else cur = test end
        end
        lines[#lines + 1] = cur
        return lines
    end

    hook.Add("HUDPaint", "OkayanVisualsMain", function()
        local lp = LocalPlayer()
        if not IsValid(lp) or not lp:GetNWBool("IsBeingOkayan") then return end
        if CurTime() > msgDieTime then
            curMsg = OKAYAN_MESSAGES[msgIndex]
            curCol = RAND_COLS[math.random(1, #RAND_COLS)]
            msgIndex = (msgIndex % #OKAYAN_MESSAGES) + 1
            msgDieTime = CurTime() + 5
            wrappedLines = WrapText(curMsg, "OkayanMedium", ScrW() * 0.8)
        end
        if #wrappedLines > 0 then
            local startY = ScrH() * 0.5 - 200
            for i = 1, #wrappedLines do
                draw.SimpleTextOutlined(wrappedLines[i], "OkayanMedium", ScrW() * 0.5, startY + (i * 48), curCol, 1, 1, 2, C.black)
            end
        end
        lp:ViewPunch(Angle(math.random(-2, 2), math.random(-2, 2), math.random(-4, 4)))
    end)

    hook.Add("RenderScreenspaceEffects", "OkayanFX", function()
        local lp = LocalPlayer()
        if not IsValid(lp) or not lp:GetNWBool("IsBeingOkayan") then return end
        DrawMotionBlur(0.1, 0.8, 0.05)
        DrawSharpen(1.5, 1.2)
        local t = CurTime()
        PP_TAB["$pp_colour_addr"] = math.sin(t) * 0.1
        PP_TAB["$pp_colour_addg"] = math.cos(t * 1.5) * 0.1
        PP_TAB["$pp_colour_addb"] = math.sin(t * 0.5) * 0.1
        DrawColorModify(PP_TAB)
    end)

    hook.Add("PostPlayerDraw", "OkayanTagFix", function(ply)
        if not IsValid(ply) or not ply:GetNWBool("IsFrozenBadly") then return end
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        ANG_TAG.y = lp:EyeAngles().y - 90
        cam.Start3D2D(ply:GetPos() + VEC_TAG, ANG_TAG, 0.12)
            draw.SimpleText("ОКАЯННЫЙ ПОДЛЕЦ", "OkayanMedium", 0, 0, C.crimson, 1)
        cam.End3D2D()
    end)

    -- Новое Неоновое Zero-Overlap меню Дедова Окаяния V5.0
    local function NeonBtn(parent, txt, col, onClick)
        local b = vgui.Create("DButton", parent)
        b:SetText(""); b:SetCursor("hand")
        b.Paint = function(self, w, h)
            local hov = self:IsHovered()
            draw.RoundedBox(9, 0, 0, w, h, hov and C.cardH or C.card)
            draw.RoundedBoxEx(9, 0, h - 3, w, 3, col, false, false, true, true)
            surface.SetDrawColor(hov and col or C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText(txt, "Okayan_Sec", w * 0.5, h * 0.5 - 1, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function() surface.PlaySound("UI/buttonclick.wav"); if onClick then onClick() end end
        return b
    end

    net.Receive("OpenOkayanMenu", function()
        local isDed = net.ReadBool()
        local f = vgui.Create("DFrame")
        f:SetSize(860, 620); f:Center(); f:SetTitle(""); f:MakePopup(); f:ShowCloseButton(false)
        f:DockPadding(14, 72, 14, 14)

        f.Paint = function(self, w, h)
            Derma_DrawBackgroundBlur(self, self.m_fCreateTime)
            draw.RoundedBox(14, 0, 0, w, h, C.bg)
            draw.RoundedBoxEx(14, 0, 0, w, 60, C.hdr, true, true, false, false)
            surface.SetDrawColor(C.gold); surface.DrawRect(0, 58, w, 2)
            surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText("ДЕДОВО ОКАЯНИЕ V5.1 - IRONCLAD NEON", "Okayan_Title", 18, 28, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local bBack = NeonBtn(f, "<- В ХАБ [F7]", C.cyan, function() f:Close(); RunConsoleCommand("ironclad_hub") end)
        bBack:SetSize(144, 34); bBack:SetPos(860 - 202, 13)
        local closeX = NeonBtn(f, "X", C.crimson, function() f:Close() end)
        closeX:SetSize(36, 34); closeX:SetPos(860 - 50, 13)

        local split = vgui.Create("DPanel", f); split:Dock(FILL); split.Paint = function() end
        local left = vgui.Create("DPanel", split); left.Paint = function() end
        local right = vgui.Create("DPanel", split); right.Paint = function() end
        split.PerformLayout = function(_, w, h)
            local lw = math.floor(w * 0.44)
            left:SetPos(0, 0); left:SetSize(lw, h)
            right:SetPos(lw + 12, 0); right:SetSize(w - lw - 12, h)
        end

        local selPly = nil
        local scroll = vgui.Create("DScrollPanel", left); scroll:Dock(FILL)
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) then
                local row = vgui.Create("DButton", scroll)
                row:Dock(TOP); row:SetTall(46); row:DockMargin(0, 0, 4, 6); row:SetText(""); row:SetCursor("hand")
                row.Paint = function(self, w, h)
                    local sel = (selPly == p)
                    draw.RoundedBox(8, 0, 0, w, h, sel and C.cyanS or (self:IsHovered() and C.cardH or C.inp))
                    if sel then surface.SetDrawColor(C.gold); surface.DrawOutlinedRect(0, 0, w, h, 2) end
                    draw.SimpleText(IsValid(p) and p:Nick() or "?", "Okayan_Sec", 12, 16, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    local st = (IsValid(p) and p:GetNWBool("IsBeingOkayan")) and "В ОКАЯНИИ" or ((IsValid(p) and p:GetNWBool("IsFrozenBadly")) and "ЗАМОРОЖЕН" or "Чист")
                    local stCol = (st == "Чист") and C.green or C.crimson
                    draw.SimpleText(st, "Okayan_Small", w - 12, h * 0.5, stCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
                row.DoClick = function() selPly = p; surface.PlaySound("UI/buttonclick.wav") end
            end
        end

        local function MakeInput(lbl, def, isNum)
            local l = vgui.Create("DLabel", right); l:Dock(TOP); l:SetTall(18); l:SetFont("Okayan_Small"); l:SetTextColor(C.muted); l:SetText(lbl)
            local e = vgui.Create("DTextEntry", right); e:Dock(TOP); e:SetTall(34); e:DockMargin(0, 2, 0, 8)
            e:SetFont("Okayan_Text"); e:SetText(def); e:SetNumeric(isNum); e:SetTextColor(C.text); e:SetCursorColor(C.gold)
            e.Paint = function(self, w, h) draw.RoundedBox(8, 0, 0, w, h, C.inp); surface.SetDrawColor(self:HasFocus() and C.gold or C.border); surface.DrawOutlinedRect(0, 0, w, h, 1); self:DrawTextEntryText(C.text, C.cyanS, C.gold) end
            return e
        end

        local eO = MakeInput("Минут окаяния (до 525600 мин / 30 дн = 43200):", "10", true)
        local tRow = vgui.Create("DPanel", right); tRow:Dock(TOP); tRow:SetTall(28); tRow:DockMargin(0, 0, 0, 8); tRow.Paint = function() end
        local tBtns = {
            { "15м", 15 }, { "1ч", 60 }, { "6ч", 360 }, { "24ч", 1440 }, { "7д", 10080 }, { "30д", 43200 }
        }
        local tCreated = {}
        for idx = 1, #tBtns do
            local tb = NeonBtn(tRow, tBtns[idx][1], C.gold, function() eO:SetText(tostring(tBtns[idx][2])) end)
            tCreated[idx] = tb
        end
        tRow.PerformLayout = function(_, w, h)
            local n = #tCreated
            local bw = math.floor((w - (n - 1) * 4) / n)
            for idx = 1, n do
                tCreated[idx]:SetPos((idx - 1) * (bw + 4), 0)
                tCreated[idx]:SetSize((idx == n) and (w - (idx - 1) * (bw + 4)) or bw, h)
            end
        end
        local eF = MakeInput("Минут заморозки (если выберет «Мне плевать»):", "30", true)
        local eR = MakeInput("Причина наказания (обязательно):", "", false)

        -- Быстрые пресеты причин
        local presets = { "Проп-килл / Проп-пуш", "Неадекват / Токсичность", "Помеха строительству", "Нарушение правил сервера" }
        for i = 1, #presets, 2 do
            local r = vgui.Create("DPanel", right); r:Dock(TOP); r:SetTall(32); r:DockMargin(0, 0, 0, 6); r.Paint = function() end
            local b1 = NeonBtn(r, presets[i], C.cyan, function() eR:SetText(presets[i]) end)
            local b2 = NeonBtn(r, presets[i + 1], C.purple, function() eR:SetText(presets[i + 1]) end)
            r.PerformLayout = function(_, w, h)
                local hw = math.floor((w - 8) * 0.5)
                b1:SetPos(0, 0); b1:SetSize(hw, h); b2:SetPos(hw + 8, 0); b2:SetSize(w - hw - 8, h)
            end
        end

        local function DoAct(stop)
            if not IsValid(selPly) then chat.AddText(C.crimson, "[ОКАЯНИЕ] ", C.text, "Сначала выбери игрока слева!"); return end
            if not stop and string.Trim(eR:GetValue() or "") == "" then
                surface.PlaySound("buttons/button10.wav"); chat.AddText(C.crimson, "[ОКАЯНИЕ] ", C.text, "Укажи причину наказания!"); return
            end
            net.Start("SendOkayanAction")
            net.WriteEntity(selPly)
            net.WriteUInt(math.Clamp(math.floor(tonumber(eO:GetValue()) or 10), 1, 525600), 32)
            net.WriteUInt(math.Clamp(math.floor(tonumber(eF:GetValue()) or 30), 1, 525600), 32)
            net.WriteBool(stop)
            net.WriteString(eR:GetValue() or "")
            net.SendToServer()
            f:Close()
        end

        local bPun = NeonBtn(right, "НАСЛАТЬ ДЕДОВО ОКАЯНИЕ!", C.gold, function() DoAct(false) end)
        bPun:Dock(TOP); bPun:SetTall(44); bPun:DockMargin(0, 8, 0, 8)

        local bMer = NeonBtn(right, "ПОМИЛОВАТЬ И СНЯТЬ ЭФФЕКТЫ", C.green, function() DoAct(true) end)
        bMer:Dock(TOP); bMer:SetTall(40); bMer:DockMargin(0, 0, 0, 8)

        if isDed then
            local bAcc = NeonBtn(right, "ВЫДАТЬ / ЗАБРАТЬ ДОСТУП К ОКАЯНИЮ", C.purple, function()
                if not IsValid(selPly) then return end
                net.Start("OkayanToggleAccess"); net.WriteEntity(selPly); net.SendToServer()
            end)
            bAcc:Dock(TOP); bAcc:SetTall(38)
        end
    end)

    -- Финальное неоновое окно «ВРЕМЯ ОСОЗНАНИЯ»
    net.Receive("StopOkayanEffect", function()
        local frame = vgui.Create("DFrame")
        frame:SetSize(420, 250); frame:Center(); frame:MakePopup(); frame:SetDraggable(false); frame:ShowCloseButton(false); frame:SetTitle("")
        frame:DockPadding(20, 82, 20, 20)
        frame.Paint = function(self, w, h)
            Derma_DrawBackgroundBlur(self, self.m_fCreateTime)
            draw.RoundedBox(14, 0, 0, w, h, C.bg)
            surface.SetDrawColor(C.gold); surface.DrawRect(0, 0, w, 3)
            surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText("ВРЕМЯ ОСОЗНАНИЯ", "Okayan_Title", w * 0.5, 34, C.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Ты осознал свои ошибки перед сервером?", "Okayan_Text", w * 0.5, 62, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        local bYes = NeonBtn(frame, "Я ВСЕ ПОНЯЛ (+1 000 ПОИНТОВ)", C.green, function()
            net.Start("OkayanFinishChoice"); net.WriteBool(true); net.SendToServer(); frame:Close()
        end)
        bYes:Dock(TOP); bYes:SetTall(48); bYes:DockMargin(0, 10, 0, 12)
        local bNo = NeonBtn(frame, "МНЕ ПЛЕВАТЬ (ЗАМОРОЗКА)", C.crimson, function()
            net.Start("OkayanFinishChoice"); net.WriteBool(false); net.SendToServer(); frame:Close()
        end)
        bNo:Dock(TOP); bNo:SetTall(44)
    end)
end

