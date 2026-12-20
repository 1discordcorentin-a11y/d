-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_27_ironclad_smart_chat.lua
-- ============================================================================
-- IRONCLAD OMEGA V135 EMPEROR - SMART CHAT & EDITABLE ANNOUNCEMENTS
-- Стильный, мягкий и ненавязчивый чат с динамическими {SHOP}, {CURRENCY}, {SERVER}
-- Все сообщения и интервал редактируются Дедушкой прямо в Командном Центре
-- ============================================================================

AddCSLuaFile()

_G.Ironclad = _G.Ironclad or {}
Ironclad.SmartChat = Ironclad.SmartChat or {}

Ironclad.SmartChat.DefaultTips = {
    "Нажми [F7] чтобы открыть Навигатор Сервера - все системы, кланы, дуэли и гайды в одном месте.",
    "Загляни в {SHOP} на [F3]: 3D-примерка, подгонка аксессуаров, редкие акции и Рынок Игроков за {CURRENCY}!",
    "Не забудь забрать награду за ежедневную серию и проверить 3 цели дня командой !прогресс.",
    "Администратор помог тебе разобраться или провёл крутой ивент? Отметь его командой !спасибо <ник>!",
    "Хочешь спокойно строить без PvP? Переключи режим командой !build. А для поднятия FPS нажми !fps.",
    "Есть вопрос по серверу или нужна помощь без админов? Подойди к Мике (нажми E) или открой !мика.",
}

if SERVER then
    util.AddNetworkString("IC_SmartChat_Msg")
    util.AddNetworkString("IC_SmartChat_SaveTips")

    sql.Query([[
        CREATE TABLE IF NOT EXISTS ironclad_v135_chat_tips (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            text TEXT NOT NULL
        )
    ]])

    Ironclad.SmartChat.Tips = {}

    function Ironclad.SmartChat.LoadTips()
        local rows = sql.Query("SELECT text FROM ironclad_v135_chat_tips ORDER BY id ASC")
        if istable(rows) and #rows > 0 then
            Ironclad.SmartChat.Tips = {}
            for i = 1, #rows do
                Ironclad.SmartChat.Tips[i] = tostring(rows[i].text or "")
            end
        else
            Ironclad.SmartChat.Tips = table.Copy(Ironclad.SmartChat.DefaultTips)
            for i = 1, #Ironclad.SmartChat.Tips do
                sql.Query("INSERT INTO ironclad_v135_chat_tips (text) VALUES (" .. sql.SQLStr(Ironclad.SmartChat.Tips[i]) .. ")")
            end
        end
    end
    Ironclad.SmartChat.LoadTips()

    local tipIdx = 0
    local nextTipTime = CurTime() + 180

    timer.Create("Ironclad_V135_SmartChatLoop", 15, 0, function()
        if _G._IRONCLAD_CUSTOM_CHAT_ACTIVE then return end
        if not Ironclad.Settings.chat_ads_enabled then return end
        if #player.GetAll() == 0 then return end
        local now = CurTime()
        if now < nextTipTime then return end

        local interval = math.Clamp(tonumber(Ironclad.Settings.chat_ads_interval) or 600, 120, 3600)
        nextTipTime = now + interval

        local list = Ironclad.SmartChat.Tips
        if not list or #list == 0 then return end
        tipIdx = (tipIdx % #list) + 1
        local raw = tostring(list[tipIdx] or "")
        if raw == "" then return end

        -- Динамическая подстановка названия магазина, валюты и сервера
        local msg = raw
        msg = string.gsub(msg, "{SHOP}", Ironclad.GetShopName())
        msg = string.gsub(msg, "{CURRENCY}", Ironclad.GetCurrencyName())
        msg = string.gsub(msg, "{SERVER}", tostring(Ironclad.Settings.server_name or "ДЕДУШКА | ПЕСОЧНИЦА"))

        net.Start("IC_SmartChat_Msg")
            net.WriteString(Ironclad.GetShopName() .. " | " .. tostring(Ironclad.Settings.server_name or "СЕРВЕР"))
            net.WriteString(msg)
        net.Broadcast()
    end)

    net.Receive("IC_SmartChat_SaveTips", function(_, ply)
        if not IsValid(ply) or not Ironclad.CanUseOwnerPower(ply) then return end
        local len = net.ReadUInt(16)
        if not len or len == 0 or len > 40000 then return end
        local raw = util.Decompress(net.ReadData(len))
        local tbl = raw and util.JSONToTable(raw)
        if not istable(tbl) then return end

        sql.Query("DELETE FROM ironclad_v135_chat_tips")
        Ironclad.SmartChat.Tips = {}
        for i = 1, math.min(#tbl, 25) do
            local line = string.Trim(tostring(tbl[i] or ""))
            if line ~= "" then
                Ironclad.SmartChat.Tips[#Ironclad.SmartChat.Tips + 1] = line
                sql.Query("INSERT INTO ironclad_v135_chat_tips (text) VALUES (" .. sql.SQLStr(line) .. ")")
            end
        end
        Ironclad.SendNotify(ply, "Список сообщений чата сохранён (" .. #Ironclad.SmartChat.Tips .. " шт.).", "success", 5)
    end)
    return
end

-- ============================================================================
-- CLIENT: ПРИЯТНОЕ, НЕНАВЯЗЧИВОЕ ОФОРМЛЕНИЕ СООБЩЕНИЙ В ЧАТЕ (ПОД ТЕМУ)
-- ============================================================================
local COL_BRACKET = Color(115, 140, 175)
local COL_TEXT    = Color(235, 242, 252)

net.Receive("IC_SmartChat_Msg", function()
    local tag = net.ReadString()
    local msg = net.ReadString()
    local acc = (Ironclad.UI and Ironclad.UI.C and Ironclad.UI.C.accent) or Color(0, 220, 255)
    chat.AddText(COL_BRACKET, "[", acc, tag, COL_BRACKET, "] ", COL_TEXT, msg)
end)

