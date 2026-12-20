-- oink.industries
-- lua source: lua/autorun/chat_buble.lua
----------------------------------------------------------------
-- НАСТРОЙКИ (КОНФИГУРАЦИЯ)
----------------------------------------------------------------
local CFG = {
    MaxDistance      = 280,   -- Дистанция отрисовки пузыря на клиенте
    MinCamDistance   = 42,    -- Дистанция до камеры, ближе которой пузырь плавно скрывается (чтобы не слепил в упор)
    NetRadius        = 450,   -- Радиус отправки сетевых пакетов от сервера (экономия трафика)
    MaxChars         = 180,   -- Максимальная длина текста (защита от спама огромным текстом)
    MaxWidth         = 340,   -- Максимальная ширина текстового блока в 3D2D
    MaxLines         = 6,     -- Максимальное количество строк в пузыре
    ClientSendRate   = 0.18,  -- Минимальный интервал отправки пакетов с клиента (сек) ~ 5.5 раз/сек
    ServerCooldown   = 0.12,  -- Серверный лимит пакетов от одного игрока (сек)
    TypingDuration   = 2.5,   -- Время жизни пузыря при наборе текста (сек)
    MessageDuration  = 5.5,   -- Время жизни пузыря после отправки сообщения (сек)
    Scale3D2D        = 0.16,  -- Масштаб 3D2D (меньше масштаб + крупнее шрифт = четче текст)
    ShowOwnIn3rdPerson = true -- Показывать ли свой пузырь при включенном виде от 3-го лица (от 1-го лица скрыт всегда)
}

----------------------------------------------------------------
-- SERVER
----------------------------------------------------------------
if SERVER then
    util.AddNetworkString("ChatBubbleTyping")

    -- Безопасная обрезка UTF-8 строки без повреждения кириллицы
    local function SanitizeText(str, maxChars)
        if not isstring(str) or str == "" then return "" end
        -- Убираем переносы строк и управляющие символы
        str = string.gsub(str, "[%c]", " ")
        str = string.Trim(str)

        if #str > maxChars * 2 then
            str = string.sub(str, 1, maxChars * 2)
        end

        str = utf8.force(str)
        local len = utf8.len(str)
        if len and len > maxChars then
            local byteOffset = utf8.offset(str, maxChars + 1)
            if byteOffset then
                str = string.sub(str, 1, byteOffset - 1) .. "..."
            end
        end

        return str
    end

    -- Отправка только игрокам поблизости (вместо тяжелого net.Broadcast)
    local function SendToNearbyPlayers(sender, txt)
        local senderPos = sender:GetPos()
        local maxDistSqr = CFG.NetRadius * CFG.NetRadius
        local recipients = {}

        for _, v in player.Iterator() do
            if IsValid(v) and not v:IsBot() and v:GetPos():DistToSqr(senderPos) <= maxDistSqr then
                recipients[#recipients + 1] = v
            end
        end

        if #recipients == 0 then return end

        net.Start("ChatBubbleTyping")
            net.WriteEntity(sender)
            net.WriteString(txt)
        net.Send(recipients)
    end

    net.Receive("ChatBubbleTyping", function(_, ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end

        -- Защита от сетевого спама (Anti Net-DDoS)
        local now = CurTime()
        if (ply.NextChatBubbleNet or 0) > now then return end
        ply.NextChatBubbleNet = now + CFG.ServerCooldown

        local rawTxt = net.ReadString()
        local isPrivate = net.ReadBool()

        -- Если это личное сообщение (ЛС) или игрок мертв — ничего не рассылаем
        if isPrivate or not ply:Alive() then return end

        local cleanTxt = SanitizeText(rawTxt, CFG.MaxChars)

        -- Если игрок прислал тот же самый текст повторно — не тратим сеть
        if ply.LastChatBubbleText == cleanTxt and cleanTxt ~= "" then return end
        ply.LastChatBubbleText = cleanTxt

        SendToNearbyPlayers(ply, cleanTxt)
    end)

    hook.Add("PlayerDisconnected", "ChatBubbleCleanupSV", function(ply)
        ply.NextChatBubbleNet = nil
        ply.LastChatBubbleText = nil
    end)

    return
end

----------------------------------------------------------------
-- CLIENT
----------------------------------------------------------------
local bubbles = bubbles or {}

-- Создаем четкие шрифты специально под 3D2D
surface.CreateFont("ChatBubble_MainFont", {
    font = "Roboto",
    size = 36,
    weight = 600,
    antialias = true,
    extended = true
})

surface.CreateFont("ChatBubble_SubFont", {
    font = "Roboto",
    size = 20,
    weight = 700,
    antialias = true,
    extended = true
})

-- Кэшируем глобальные функции для ускорения рендера
local CurTime = CurTime
local IsValid = IsValid
local LocalPlayer = LocalPlayer
local GetViewEntity = GetViewEntity
local EyePos = EyePos
local EyeAngles = EyeAngles
local cam_Start3D2D = cam.Start3D2D
local cam_End3D2D = cam.End3D2D
local surface_SetDrawColor = surface.SetDrawColor
local surface_DrawRect = surface.DrawRect
local surface_DrawOutlinedRect = surface.DrawOutlinedRect
local draw_RoundedBox = draw.RoundedBox
local draw_SimpleText = draw.SimpleText
local math_max = math.max
local math_sin = math.sin
local math_Clamp = math.Clamp
local math_floor = math.floor

-- Кэшированные цвета для неонового стиля (0 нагрузки на Garbage Collector)
local COL_BG_DARK      = Color(10, 12, 22, 235)
local COL_BG_INNER     = Color(18, 22, 38, 200)
local COL_TEXT_SHADOW  = Color(0, 0, 0, 220)
local COL_TEXT_WHITE   = Color(245, 250, 255, 255)

-- Палитра: Печатает (Неоновый Циан)
local THEME_TYPING = {
    main   = Color(0, 240, 255, 255),
    glow1  = Color(0, 240, 255, 28),
    glow2  = Color(0, 240, 255, 65),
    border = Color(0, 240, 255, 190),
    corner = Color(160, 255, 255, 255),
    label  = "ПЕЧАТАЕТ"
}

-- Палитра: Отправлено (Неоновый Пурпур / Киберпанк)
local THEME_SENT = {
    main   = Color(200, 60, 255, 255),
    glow1  = Color(190, 40, 255, 28),
    glow2  = Color(190, 40, 255, 65),
    border = Color(200, 60, 255, 190),
    corner = Color(245, 180, 255, 255),
    label  = "СООБЩЕНИЕ"
}

local renderAng = Angle(0, 0, 90)
local fallbackOffset = Vector(0, 0, 82)
local headOffset = Vector(0, 0, 14)

----------------------------------------------------------------
-- Проверка: личный чат CustomChat (DM)
----------------------------------------------------------------
local function IsPrivateCustomChat()
    if not CustomChat or not IsValid(CustomChat.frame) then return false end

    local channelId = CustomChat.frame.lastChannelId
    if not channelId then return false end

    if channelId == "global" or channelId == "team" then
        return false
    end

    return util.SteamIDTo64(channelId) ~= "0"
end

----------------------------------------------------------------
-- Проверка: нужно ли рисовать пузырь локального игрока (ТОЛЬКО от 3-го лица)
----------------------------------------------------------------
local function ShouldDrawLocalBubble(ply)
    if not CFG.ShowOwnIn3rdPerson then return false end
    if not IsValid(ply) then return false end

    -- Если игрок смотрит через внешнюю камеру или включен режим 3-го лица
    local viewEnt = GetViewEntity()
    if IsValid(viewEnt) and viewEnt ~= ply then
        return true
    end

    return ply:ShouldDrawLocalPlayer()
end

----------------------------------------------------------------
-- Умный перенос текста с поддержкой UTF-8 (вызывается ТОЛЬКО при обновлении текста)
----------------------------------------------------------------
local function SplitTextUTF8(text, font, maxwidth)
    surface.SetFont(font)

    local lines = {}
    local words = string.Explode(" ", text)
    local curLine = ""

    for i = 1, #words do
        local word = words[i]

        -- Если одно длинное слово шире всего окна — режем его по UTF-8 символам
        local wordW = surface.GetTextSize(word)
        if wordW > maxwidth then
            if curLine ~= "" then
                lines[#lines + 1] = curLine
                curLine = ""
                if #lines >= CFG.MaxLines then break end
            end

            local subWord = ""
            for _, code in utf8.codes(word) do
                local ch = utf8.char(code)
                local test = subWord .. ch
                if surface.GetTextSize(test) > maxwidth and subWord ~= "" then
                    lines[#lines + 1] = subWord
                    subWord = ch
                    if #lines >= CFG.MaxLines then break end
                else
                    subWord = test
                end
            end
            curLine = subWord
        else
            local testLine = (curLine == "") and word or (curLine .. " " .. word)
            if surface.GetTextSize(testLine) > maxwidth and curLine ~= "" then
                lines[#lines + 1] = curLine
                curLine = word
                if #lines >= CFG.MaxLines then break end
            else
                curLine = testLine
            end
        end
    end

    if curLine ~= "" and #lines < CFG.MaxLines then
        lines[#lines + 1] = curLine
    end

    return lines
end

----------------------------------------------------------------
-- Создание / обновление кэшированных данных пузыря (Без нагрузки на FPS в рендере)
----------------------------------------------------------------
local function SetPlayerBubble(ply, text, isTyping, duration)
    if not IsValid(ply) then return end

    text = string.Trim(text or "")
    if text == "" then
        if bubbles[ply] and bubbles[ply].typing then
            bubbles[ply] = nil
        end
        return
    end

    local existing = bubbles[ply]
    local now = CurTime()

    -- Если текст не изменился, просто обновляем таймер без пересчета размеров
    if existing and existing.text == text and existing.typing == isTyping then
        existing.expire = now + duration
        return
    end

    local font = "ChatBubble_MainFont"
    local lines = SplitTextUTF8(text, font, CFG.MaxWidth)
    surface.SetFont(font)

    local maxw, totalh = 0, 0
    local lineHeights = {}

    for i = 1, #lines do
        local w, h = surface.GetTextSize(lines[i])
        if w > maxw then maxw = w end
        lineHeights[i] = h
        totalh = totalh + h
    end

    -- Минимальная ширина под неоновую шапку статуса
    maxw = math_max(maxw, 140)

    bubbles[ply] = {
        text        = text,
        lines       = lines,
        lineHeights = lineHeights,
        maxw        = maxw,
        totalh      = totalh,
        startTime   = existing and existing.startTime or now,
        expire      = now + duration,
        typing      = isTyping
    }
end

----------------------------------------------------------------
-- Отправка текста при наборе (С защитой от спама пакетами)
----------------------------------------------------------------
local lastSentTime = 0
local lastSentText = ""

local function SendTypingPacket(text, isPrivate)
    if isPrivate then return end
    if text == lastSentText then return end

    lastSentText = text
    lastSentTime = CurTime()

    net.Start("ChatBubbleTyping")
        net.WriteString(text)
        net.WriteBool(isPrivate)
    net.SendToServer()
end

hook.Add("ChatTextChanged", "TypingChatBubbleSend", function(text)
    local isPrivate = IsPrivateCustomChat()
    if isPrivate then
        timer.Remove("ChatBubble_ThrottleSend")
        return
    end

    -- Ограничиваем длину локально перед отправкой
    if #text > CFG.MaxChars * 2 then
        text = string.sub(text, 1, CFG.MaxChars * 2)
    end

    local now = CurTime()
    local timeLeft = (lastSentTime + CFG.ClientSendRate) - now

    if timeLeft <= 0 then
        timer.Remove("ChatBubble_ThrottleSend")
        SendTypingPacket(text, false)
    else
        -- Отложенная отправка, чтобы не спамить на сервер при зажатой клавише
        timer.Create("ChatBubble_ThrottleSend", timeLeft, 1, function()
            SendTypingPacket(text, IsPrivateCustomChat())
        end)
    end
end)

-- Очищаем пузырь набора при закрытии чата
hook.Add("FinishChat", "TypingChatBubbleFinish", function()
    timer.Remove("ChatBubble_ThrottleSend")
    if lastSentText ~= "" then
        SendTypingPacket("", IsPrivateCustomChat())
    end
end)

----------------------------------------------------------------
-- Получаем от сервера и обновляем пузырь
----------------------------------------------------------------
net.Receive("ChatBubbleTyping", function()
    local ply = net.ReadEntity()
    local text = net.ReadString()
    if not IsValid(ply) then return end

    if text ~= "" then
        SetPlayerBubble(ply, text, true, CFG.TypingDuration)
    elseif bubbles[ply] and bubbles[ply].typing then
        bubbles[ply] = nil
    end
end)

----------------------------------------------------------------
-- Сообщение отправлено (держится дольше и меняет неоновый стиль)
----------------------------------------------------------------
hook.Add("OnPlayerChat", "AddChatBubble", function(ply, text, teamChat)
    if teamChat then return end
    if not IsValid(ply) then return end
    if IsPrivateCustomChat() then return end

    SetPlayerBubble(ply, text, false, CFG.MessageDuration)
end)

----------------------------------------------------------------
-- Отрисовка неоновых угловых скобок (Киберпанк-акценты)
----------------------------------------------------------------
local function DrawNeonCorners(x, y, w, h, len, thick, col)
    surface_SetDrawColor(col.r, col.g, col.b, col.a)

    -- Верхний левый
    surface_DrawRect(x, y, len, thick)
    surface_DrawRect(x, y, thick, len)

    -- Верхний правый
    surface_DrawRect(x + w - len, y, len, thick)
    surface_DrawRect(x + w - thick, y, thick, len)

    -- Нижний левый
    surface_DrawRect(x, y + h - thick, len, thick)
    surface_DrawRect(x, y + h - len, thick, len)

    -- Нижний правый
    surface_DrawRect(x + w - len, y + h - thick, len, thick)
    surface_DrawRect(x + w - thick, y + h - len, thick, len)
end

----------------------------------------------------------------
-- Отрисовка пузыря (Ультра-легкий рендер по готовому кэшу)
----------------------------------------------------------------
local function DrawBubble(ply, b)
    local viewer = IsValid(GetViewEntity()) and GetViewEntity() or LocalPlayer()
    local plyPos = ply:GetPos()
    local distSqr = viewer:GetPos():DistToSqr(plyPos)
    local maxDistSqr = CFG.MaxDistance * CFG.MaxDistance
    if distSqr > maxDistSqr then return end

    local now = CurTime()
    local timeLeft = b.expire - now
    if timeLeft <= 0 then return end

    -- Позиционирование над головой с плавным левитированием
    local pos
    local headBone = ply:LookupBone("ValveBiped.Bip01_Head1")
    if headBone then
        local bonePos = ply:GetBonePosition(headBone)
        if bonePos and bonePos ~= plyPos then
            pos = bonePos + headOffset
        end
    end
    if not pos then
        pos = plyPos + fallbackOffset
    end

    pos.z = pos.z + math_sin(now * 3.2) * 1.2

    -- Защита камеры: если камера игрока слишком близко к пузырю, плавно скрываем его, чтобы не закрывал экран
    local camDistSqr = EyePos():DistToSqr(pos)
    local minCamSqr = CFG.MinCamDistance * CFG.MinCamDistance
    if camDistSqr < minCamSqr * 0.35 then return end
    local camNearFactor = math_Clamp((camDistSqr - minCamSqr * 0.35) / (minCamSqr * 0.65), 0, 1)

    -- Плавное появление, исчезновение и затухание на дистанции
    local fadeIn = math_Clamp((now - b.startTime) * 6, 0, 1)
    local fadeOut = math_Clamp(timeLeft * 3, 0, 1)
    local distFactor = 1 - math_Clamp((distSqr / maxDistSqr - 0.7) / 0.3, 0, 1)
    local alphaMul = fadeIn * fadeOut * distFactor * camNearFactor
    if alphaMul <= 0.01 then return end

    renderAng.y = EyeAngles().y - 90

    local theme = b.typing and THEME_TYPING or THEME_SENT
    local padX, padY = 28, 20
    local headerH = 26
    local boxW = b.maxw + padX * 2
    local boxH = b.totalh + padY * 2 + headerH
    local boxX = -boxW * 0.5
    -- Окно растет строго ВВЕРХ от точки над головой (не опускается на лицо и камеру при длинном тексте)
    local boxY = -boxH - 10

    -- Пульсация неона
    local pulse = 0.75 + math_sin(now * 6) * 0.25

    cam_Start3D2D(pos, renderAng, CFG.Scale3D2D)
        surface.SetAlphaMultiplier(alphaMul)

        -- 1. Внешнее неоновое свечение (2 мягких контура)
        draw_RoundedBox(12, boxX - 6, boxY - 6, boxW + 12, boxH + 12, theme.glow1)
        draw_RoundedBox(10, boxX - 3, boxY - 3, boxW + 6, boxH + 6, theme.glow2)

        -- 2. Основной темный корпус
        draw_RoundedBox(8, boxX, boxY, boxW, boxH, COL_BG_DARK)
        draw_RoundedBox(6, boxX + 3, boxY + 3, boxW - 6, boxH - 6, COL_BG_INNER)

        -- 3. Тонкая неоновая обводка
        surface_SetDrawColor(theme.border.r, theme.border.g, theme.border.b, theme.border.a * pulse)
        surface_DrawOutlinedRect(boxX, boxY, boxW, boxH, 2)

        -- 4. Неоновый индикатор-привязка снизу по центру (указывает на голову игрока)
        surface_SetDrawColor(theme.main.r, theme.main.g, theme.main.b, 220 * pulse)
        surface_DrawRect(-16, boxY + boxH + 2, 32, 3)
        surface_DrawRect(-6, boxY + boxH + 6, 12, 2)

        -- 5. Неоновая линия-разделитель шапки
        local lineY = boxY + headerH + 6
        surface_SetDrawColor(theme.main.r, theme.main.g, theme.main.b, 90)
        surface_DrawRect(boxX + 14, lineY, boxW - 28, 1)

        -- 6. Кибер-уголки по краям рамки
        DrawNeonCorners(boxX - 1, boxY - 1, boxW + 2, boxH + 2, 14, 3, theme.corner)

        -- 7. Верхний статус-бар (ПЕЧАТАЕТ... / СООБЩЕНИЕ)
        local statusText = theme.label
        if b.typing then
            local dots = math_floor((now * 3) % 4)
            statusText = statusText .. string.rep(".", dots)
        end

        draw_SimpleText(
            statusText,
            "ChatBubble_SubFont",
            0,
            boxY + headerH * 0.5 + 3,
            theme.main,
            TEXT_ALIGN_CENTER,
            TEXT_ALIGN_CENTER
        )

        -- 8. Отрисовка кэшированных строк текста с мягкой тенью
        local y = lineY + padY * 0.5 - 2
        local lines = b.lines
        local heights = b.lineHeights

        for i = 1, #lines do
            local line = lines[i]
            local h = heights[i]
            local centerY = y + h * 0.5

            -- Тень для идеальной читаемости на любом фоне
            draw_SimpleText(line, "ChatBubble_MainFont", 2, centerY + 2, COL_TEXT_SHADOW, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            -- Основной текст
            draw_SimpleText(line, "ChatBubble_MainFont", 0, centerY, COL_TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            y = y + h
        end

        surface.SetAlphaMultiplier(1)
    cam_End3D2D()
end

----------------------------------------------------------------
-- Рисование пузырей других игроков
----------------------------------------------------------------
hook.Add("PostPlayerDraw", "DrawChatBubble", function(ply)
    -- Локального игрока контролирует нижний хук
    if ply == LocalPlayer() then return end

    local b = bubbles[ply]
    if not b then return end

    if not IsValid(ply) or not ply:Alive() or b.expire <= CurTime() then
        bubbles[ply] = nil
        return
    end

    DrawBubble(ply, b)
end)

----------------------------------------------------------------
-- Рисование пузыря локального игрока (ТОЛЬКО от 3-го лица, от 1-го лица не мешает камере)
----------------------------------------------------------------
hook.Add("PostDrawTranslucentRenderables", "DrawLocalChatBubble", function(bDrawingDepth, bDrawingSkybox)
    if bDrawingSkybox then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    -- От первого лица свой пузырь не рисуем вообще, чтобы он никогда не загораживал обзор
    if not ShouldDrawLocalBubble(ply) then return end
    if IsPrivateCustomChat() then return end

    local b = bubbles[ply]
    if not b then return end

    if not ply:Alive() or b.expire <= CurTime() then
        bubbles[ply] = nil
        return
    end

    DrawBubble(ply, b)
end)

hook.Add("EntityRemoved", "RemoveChatBubble", function(ent)
    bubbles[ent] = nil
end)
