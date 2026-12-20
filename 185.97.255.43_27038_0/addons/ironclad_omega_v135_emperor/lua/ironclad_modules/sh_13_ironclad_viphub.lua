-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_13_ironclad_viphub.lua
-- ============================================================================
-- IRONCLAD OMEGA V123.0 - VIP-ХАБ (ПРИВИЛЕГИИ, ЦЕНЫ В РУБЛЯХ, TELEGRAM ДЕДУШКИ)
-- Не конфликтует с отдельным NPC VIP-Хаба на карте!
-- Единая вкладка VIP-Хаба в меню сервера [F7] + команды: !vip, !вип, !донат
-- ============================================================================

AddCSLuaFile()

_G.IronVIPHub = _G.IronVIPHub or {}
IronVIPHub.Version = "2.0.0 NEON VIP-HUB"

IronVIPHub.OwnerSteamIDs = {
    ["STEAM_0:1:381031819"] = true,
    ["STEAM_0:0:538740715"] = true,
}

function IronVIPHub.IsDedushka(ply)
    if not IsValid(ply) then return false end
    if IronVIPHub.OwnerSteamIDs[ply:SteamID()] then return true end
    return ply:IsSuperAdmin()
end

IronVIPHub.Categories = {
    "Все",
    "Привилегии",
    "Зоны и Бизнес",
    "Услуги и Связь"
}

-- ============================================================================
-- SERVER: SQLITE КАТАЛОГ VIP-ХАБА, ЦЕНЫ, КНОПКИ СВЯЗИ И TELEGRAM ДЕДУШКИ
-- ============================================================================
if SERVER then
    local NET_CHANNELS = {
        "IronVIP_Open",
        "IronVIP_Action",
        "IronVIP_Notify",
    }
    for i = 1, #NET_CHANNELS do
        util.AddNetworkString(NET_CHANNELS[i])
    end

    local function SendCompressed(netName, tbl, target)
        local json = util.TableToJSON(tbl or {})
        if not json then return end
        local comp = util.Compress(json)
        if not comp then return end
        net.Start(netName)
            net.WriteUInt(#comp, 32)
            net.WriteData(comp, #comp)
        if target then net.Send(target) else net.Broadcast() end
    end

    local function ReadCompressed()
        local len = net.ReadUInt(32)
        if not len or len == 0 or len > 65536 then return nil end
        local data = net.ReadData(len)
        local json = util.Decompress(data)
        if not json then return nil end
        return util.JSONToTable(json)
    end

    local function VIPNotify(ply, msg, isErr)
        if not IsValid(ply) then return end
        net.Start("IronVIP_Notify")
            net.WriteString(tostring(msg or ""))
            net.WriteBool(tobool(isErr))
        net.Send(ply)
    end

    sql.Query([[
        CREATE TABLE IF NOT EXISTS ironviphub_items_v2 (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            category TEXT NOT NULL DEFAULT 'Привилегии',
            badge TEXT NOT NULL DEFAULT 'VIP',
            price_text TEXT NOT NULL DEFAULT '199 руб',
            use_contact_instead INTEGER NOT NULL DEFAULT 0,
            btn_text TEXT NOT NULL DEFAULT 'ОФОРМИТЬ В TELEGRAM',
            custom_url TEXT NOT NULL DEFAULT '',
            accent TEXT NOT NULL DEFAULT 'gold',
            perks TEXT NOT NULL DEFAULT '',
            enabled INTEGER NOT NULL DEFAULT 1,
            sort_order INTEGER NOT NULL DEFAULT 10
        )
    ]])

    sql.Query([[
        CREATE TABLE IF NOT EXISTS ironviphub_buttons_v2 (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            label TEXT NOT NULL,
            accent TEXT NOT NULL DEFAULT 'cyan',
            target_url TEXT NOT NULL DEFAULT '',
            sort_order INTEGER NOT NULL DEFAULT 10
        )
    ]])

    sql.Query([[
        CREATE TABLE IF NOT EXISTS ironviphub_settings_v2 (
            k TEXT PRIMARY KEY,
            v TEXT NOT NULL
        )
    ]])

    IronVIPHub.DefaultSettings = {
        headline     = "VIP-ХАБ | ДЕДУШКА ПЕСОЧНИЦА",
        subtitle     = "Официальные привилегии, личные неоновые зоны и прямая связь с Дедушкой",
        promo_text   = "Мы ничего не навязываем - просто делаем настоящее качество. Все вопросы и выдача напрямую через Telegram Дедушки!",
        telegram_url = "https://t.me/virtual_friend_pro_bot",
        discord_url  = "https://discord.gg/f5JR7ssZu8",
    }

    local SEED_ITEMS = {
        {
            title = "PRO-СТАТУС",
            category = "Привилегии",
            badge = "СТАРТ",
            price_text = "149 руб / навсегда",
            use_contact_instead = 0,
            btn_text = "ОФОРМИТЬ В TELEGRAM",
            custom_url = "",
            accent = "cyan",
            perks = "Увеличенные лимиты пропов и инструментов\nДоступ к продвинутым тулам строительства\nВыделенный префикс и цвет в чате\nБыстрый старт на сервере без долгого ожидания",
            sort_order = 1
        },
        {
            title = "VIP-СТАТУС",
            category = "Привилегии",
            badge = "ХИТ",
            price_text = "249 руб / навсегда",
            use_contact_instead = 0,
            btn_text = "ОФОРМИТЬ В TELEGRAM",
            custom_url = "",
            accent = "gold",
            perks = "Все преимущества PRO + расширенные лимиты\nДоступ к личным неоновым зонам и VIP-сфере\nПриоритетная поддержка и бонусы в ивентах\nЗащита построек и уважение комьюнити",
            sort_order = 2
        },
        {
            title = "LEGENDARY-СТАТУС",
            category = "Привилегии",
            badge = "ЛЕГЕНДА",
            price_text = "449 руб / навсегда",
            use_contact_instead = 0,
            btn_text = "ОФОРМИТЬ В TELEGRAM",
            custom_url = "",
            accent = "magenta",
            perks = "Максимальные лимиты для любых мега-проектов\nЛичная неоновая зона с 5 эффектами в подарок\nЭксклюзивный статус Легенды в Зале Славы\nОсобые возможности и прямой контакт с Дедушкой",
            sort_order = 3
        },
        {
            title = "ЛИЧНАЯ НЕОНОВАЯ ЗОНА",
            category = "Зоны и Бизнес",
            badge = "ЗОНЫ",
            price_text = "199 руб",
            use_contact_instead = 0,
            btn_text = "ЗАКАЗАТЬ ЗОНУ В TG",
            custom_url = "",
            accent = "emerald",
            perks = "Куб, сфера или цилиндр в выбранном месте карты\n5 ярких неоновых 3D-эффектов и 3D-вывеска\nПолная защита от гриферов, пароль и свой чат\nИдеально для базы клана, шоурума или тусовки",
            sort_order = 4
        },
        {
            title = "БИЗНЕС-ЛИЦЕНЗИЯ НА ЗОНЫ",
            category = "Зоны и Бизнес",
            badge = "БИЗНЕС",
            price_text = "Договорная",
            use_contact_instead = 1,
            btn_text = "ОБСУДИТЬ В TELEGRAM",
            custom_url = "",
            accent = "orange",
            perks = "Возможность ставить платный вход на свои зоны\nГибкая настройка паролей, билетов и доступа\nСобственная касса и полная аналитика посещений\nВыдается лично Дедушкой после обсуждения",
            sort_order = 5
        },
        {
            title = "СВЯЗЬ С ДЕДУШКОЙ / ЗАКАЗ",
            category = "Услуги и Связь",
            badge = "TELEGRAM",
            price_text = "Прямая связь",
            use_contact_instead = 1,
            btn_text = "НАПИСАТЬ В TELEGRAM",
            custom_url = "",
            accent = "cyan",
            perks = "Индивидуальные предложения, скины и кланы\nВопросы по привилегиям и переносу статуса\nИдеи по улучшению сервера и сотрудничество\nОтвечаю лично и помогаю с любым вопросом",
            sort_order = 6
        }
    }

    local SEED_BUTTONS = {
        { label = "TELEGRAM ДЕДУШКИ", accent = "cyan",    target_url = "", sort_order = 1 },
        { label = "НАШ DISCORD",      accent = "magenta", target_url = "https://discord.gg/f5JR7ssZu8", sort_order = 2 },
        { label = "ОТКРЫТЬ ЗОНЫ",     accent = "emerald", target_url = "cmd:!зоны", sort_order = 3 },
    }

    IronVIPHub.Items = {}
    IronVIPHub.Buttons = {}
    IronVIPHub.Settings = table.Copy(IronVIPHub.DefaultSettings)

    local function LoadVIPData()
        local rows = sql.Query("SELECT * FROM ironviphub_items_v2 ORDER BY sort_order ASC, id ASC")
        if not istable(rows) or #rows == 0 then
            for i = 1, #SEED_ITEMS do
                local it = SEED_ITEMS[i]
                sql.Query(string.format(
                    "INSERT INTO ironviphub_items_v2 (title, category, badge, price_text, use_contact_instead, btn_text, custom_url, accent, perks, enabled, sort_order) VALUES (%s,%s,%s,%s,%d,%s,%s,%s,%s,1,%d)",
                    sql.SQLStr(it.title), sql.SQLStr(it.category), sql.SQLStr(it.badge),
                    sql.SQLStr(it.price_text), it.use_contact_instead, sql.SQLStr(it.btn_text),
                    sql.SQLStr(it.custom_url), sql.SQLStr(it.accent), sql.SQLStr(it.perks), it.sort_order
                ))
            end
            rows = sql.Query("SELECT * FROM ironviphub_items_v2 ORDER BY sort_order ASC, id ASC") or {}
        end
        IronVIPHub.Items = rows

        local bRows = sql.Query("SELECT * FROM ironviphub_buttons_v2 ORDER BY sort_order ASC, id ASC")
        if not istable(bRows) or #bRows == 0 then
            for i = 1, #SEED_BUTTONS do
                local bt = SEED_BUTTONS[i]
                sql.Query(string.format(
                    "INSERT INTO ironviphub_buttons_v2 (label, accent, target_url, sort_order) VALUES (%s,%s,%s,%d)",
                    sql.SQLStr(bt.label), sql.SQLStr(bt.accent), sql.SQLStr(bt.target_url), bt.sort_order
                ))
            end
            bRows = sql.Query("SELECT * FROM ironviphub_buttons_v2 ORDER BY sort_order ASC, id ASC") or {}
        end
        IronVIPHub.Buttons = bRows

        IronVIPHub.Settings = table.Copy(IronVIPHub.DefaultSettings)
        local sRows = sql.Query("SELECT k, v FROM ironviphub_settings_v2")
        if istable(sRows) then
            for i = 1, #sRows do
                if IronVIPHub.DefaultSettings[sRows[i].k] ~= nil then
                    IronVIPHub.Settings[sRows[i].k] = tostring(sRows[i].v)
                end
            end
        end
    end

    LoadVIPData()

    local function RegisterVIPWithIronclad()
        if _G.Ironclad and _G.Ironclad.RegisterModule then
            _G.Ironclad.RegisterModule("vip_hub", {
                name = "VIP-Хаб (Привилегии + Telegram)",
                version = IronVIPHub.Version,
                author = "Дедушка | Ironclad Omega"
            })
        end
    end
    hook.Add("Ironclad_CoreReady", "IronVIPHub_Register", RegisterVIPWithIronclad)
    timer.Simple(3, RegisterVIPWithIronclad)

    function IronVIPHub.OpenForPlayer(ply, tabIdx)
        if not IsValid(ply) then return end
        local isDed = IronVIPHub.IsDedushka(ply)
        local visibleItems = {}
        for i = 1, #IronVIPHub.Items do
            local it = IronVIPHub.Items[i]
            if isDed or tonumber(it.enabled) == 1 then
                visibleItems[#visibleItems + 1] = it
            end
        end

        SendCompressed("IronVIP_Open", {
            tab      = tonumber(tabIdx) or 1,
            isDed    = isDed,
            group    = ply:GetUserGroup() or "user",
            settings = IronVIPHub.Settings,
            items    = visibleItems,
            buttons  = IronVIPHub.Buttons,
        }, ply)
    end

    net.Receive("IronVIP_Action", function(_, ply)
        if not IsValid(ply) then return end
        local data = ReadCompressed()
        if not istable(data) then return end
        local act = tostring(data.act or "")

        if act == "open" then
            IronVIPHub.OpenForPlayer(ply, data.tab or 1)
            return
        end

        if not IronVIPHub.IsDedushka(ply) then
            VIPNotify(ply, "Редактирование VIP-Хаба доступно только Дедушке!", true)
            return
        end

        if act == "save_item" then
            local id         = tonumber(data.id) or 0
            local title      = string.sub(string.Trim(tostring(data.title or "")), 1, 64)
            local category   = string.sub(string.Trim(tostring(data.category or "Привилегии")), 1, 32)
            local badge      = string.sub(string.Trim(tostring(data.badge or "VIP")), 1, 18)
            local price_text = string.sub(string.Trim(tostring(data.price_text or "")), 1, 48)
            local use_c      = data.use_contact_instead and 1 or 0
            local btn_text   = string.sub(string.Trim(tostring(data.btn_text or "ОФОРМИТЬ В TELEGRAM")), 1, 36)
            local custom_url = string.sub(string.Trim(tostring(data.custom_url or "")), 1, 200)
            local accent     = string.lower(string.Trim(tostring(data.accent or "gold")))
            local perks      = string.sub(tostring(data.perks or ""), 1, 640)
            local enabled    = data.enabled == false and 0 or 1
            local sort_order = math.Clamp(math.floor(tonumber(data.sort_order) or 10), 1, 999)

            if title == "" then VIPNotify(ply, "Укажите название карточки!", true) return end
            if btn_text == "" then btn_text = "СВЯЗАТЬСЯ В TELEGRAM" end

            if id > 0 then
                sql.Query(string.format(
                    "UPDATE ironviphub_items_v2 SET title=%s, category=%s, badge=%s, price_text=%s, use_contact_instead=%d, btn_text=%s, custom_url=%s, accent=%s, perks=%s, enabled=%d, sort_order=%d WHERE id=%d",
                    sql.SQLStr(title), sql.SQLStr(category), sql.SQLStr(badge),
                    sql.SQLStr(price_text), use_c, sql.SQLStr(btn_text),
                    sql.SQLStr(custom_url), sql.SQLStr(accent), sql.SQLStr(perks), enabled, sort_order, id
                ))
                VIPNotify(ply, "Карточка обновлена: " .. title, false)
            else
                sql.Query(string.format(
                    "INSERT INTO ironviphub_items_v2 (title, category, badge, price_text, use_contact_instead, btn_text, custom_url, accent, perks, enabled, sort_order) VALUES (%s,%s,%s,%s,%d,%s,%s,%s,%s,%d,%d)",
                    sql.SQLStr(title), sql.SQLStr(category), sql.SQLStr(badge),
                    sql.SQLStr(price_text), use_c, sql.SQLStr(btn_text),
                    sql.SQLStr(custom_url), sql.SQLStr(accent), sql.SQLStr(perks), enabled, sort_order
                ))
                VIPNotify(ply, "Добавлена карточка VIP-Хаба: " .. title, false)
            end
            LoadVIPData()
            IronVIPHub.OpenForPlayer(ply, 2)
            return
        end

        if act == "delete_item" then
            local id = tonumber(data.id)
            if id then
                sql.Query("DELETE FROM ironviphub_items_v2 WHERE id=" .. id)
                LoadVIPData()
                VIPNotify(ply, "Карточка удалена.", false)
                IronVIPHub.OpenForPlayer(ply, 2)
            end
            return
        end

        if act == "add_button" then
            local label = string.sub(string.Trim(tostring(data.label or "")), 1, 36)
            local accent = string.lower(string.Trim(tostring(data.accent or "cyan")))
            local target_url = string.sub(string.Trim(tostring(data.target_url or "")), 1, 200)
            if label == "" then VIPNotify(ply, "Введите название кнопки!", true) return end
            sql.Query(string.format(
                "INSERT INTO ironviphub_buttons_v2 (label, accent, target_url, sort_order) VALUES (%s,%s,%s,10)",
                sql.SQLStr(label), sql.SQLStr(accent), sql.SQLStr(target_url)
            ))
            LoadVIPData()
            VIPNotify(ply, "Кнопка добавлена: " .. label, false)
            IronVIPHub.OpenForPlayer(ply, 3)
            return
        end

        if act == "delete_button" then
            local id = tonumber(data.id)
            if id then
                sql.Query("DELETE FROM ironviphub_buttons_v2 WHERE id=" .. id)
                LoadVIPData()
                VIPNotify(ply, "Кнопка удалена.", false)
                IronVIPHub.OpenForPlayer(ply, 3)
            end
            return
        end

        if act == "save_settings" then
            for k, _ in pairs(IronVIPHub.DefaultSettings) do
                if data[k] ~= nil then
                    local val = string.sub(string.Trim(tostring(data[k])), 1, 260)
                    sql.Query("REPLACE INTO ironviphub_settings_v2 (k, v) VALUES (" .. sql.SQLStr(k) .. ", " .. sql.SQLStr(val) .. ")")
                end
            end
            LoadVIPData()
            VIPNotify(ply, "Настройки VIP-Хаба и Telegram сохранены!", false)
            IronVIPHub.OpenForPlayer(ply, 3)
            return
        end
    end)

    hook.Add("PlayerSay", "IronVIPHub_ChatCmd", function(ply, text)
        local low = string.lower(string.Trim(text or ""))
        if low == "!vip" or low == "!вип" or low == "!viphub" or low == "!випхаб" or low == "!донат" or low == "/vip" then
            IronVIPHub.OpenForPlayer(ply, 1)
            return ""
        end
    end)

    concommand.Add("ironclad_vip_hub", function(ply)
        IronVIPHub.OpenForPlayer(ply, 1)
    end)
end

-- ============================================================================
-- CLIENT: ЯРКИЙ НЕОНОВЫЙ VIP-ХАБ + КОНСТРУКТОР ЦЕН И КНОПОК (0 АЛЛОКАЦИЙ В PAINT)
-- ============================================================================
if CLIENT then
    local function BuildVIPFonts(scale)
        local sc = math.Clamp(tonumber(scale) or (IronHub and IronHub.FontScale) or 1.0, 0.85, 1.35)
        local function mk(name, sz, wt)
            surface.CreateFont(name, {
                font = "Roboto",
                size = math.floor(sz * sc + 0.5),
                weight = wt or 600,
                extended = true,
                antialias = true
            })
        end
        mk("IVIP_Title", 28, 900)
        mk("IVIP_Sub",   16, 500)
        mk("IVIP_Cat",   17, 800)
        mk("IVIP_CardT", 21, 900)
        mk("IVIP_Price", 21, 900)
        mk("IVIP_Body",  16, 500)
        mk("IVIP_Btn",   16, 800)
        mk("IVIP_Badge", 13, 900)
    end
    BuildVIPFonts(1.0)
    IronVIPHub.RebuildFonts = BuildVIPFonts

    local COL_BG      = Color(8, 11, 22, 250)
    local COL_HDR     = Color(15, 20, 38, 255)
    local COL_CARD    = Color(18, 24, 46, 248)
    local COL_CARD_H  = Color(28, 38, 68, 252)
    local COL_INPUT   = Color(12, 16, 30, 255)
    local COL_PROMO   = Color(34, 22, 58, 248)
    local COL_GOLD    = Color(255, 198, 48, 255)
    local COL_CYAN    = Color(0, 220, 255, 255)
    local COL_MAGENTA = Color(215, 88, 255, 255)
    local COL_GREEN   = Color(42, 232, 138, 255)
    local COL_ORANGE  = Color(255, 138, 42, 255)
    local COL_RED     = Color(255, 72, 92, 255)
    local COL_TEXT    = Color(244, 248, 255, 255)
    local COL_MUTED   = Color(175, 194, 224, 255)
    local COL_DARK    = Color(10, 14, 26, 255)

    local ACCENT_COLORS = {
        gold    = COL_GOLD,
        cyan    = COL_CYAN,
        magenta = COL_MAGENTA,
        emerald = COL_GREEN,
        orange  = COL_ORANGE,
    }

    local function SendAction(tbl)
        local json = util.TableToJSON(tbl or {})
        local comp = json and util.Compress(json)
        if not comp then return end
        net.Start("IronVIP_Action")
            net.WriteUInt(#comp, 32)
            net.WriteData(comp, #comp)
        net.SendToServer()
    end

    local function OpenTargetLink(rawUrl, fallbackTg, itemTitle)
        local u = string.Trim(tostring(rawUrl or ""))
        if u == "" then u = string.Trim(tostring(fallbackTg or "")) end
        if string.StartWith(u, "cmd:") then
            local c = string.Trim(string.sub(u, 5))
            if string.StartWith(c, "!") or string.StartWith(c, "/") then
                RunConsoleCommand("say", c)
            else
                RunConsoleCommand(c)
            end
            return
        end
        if u == "" or u == "https://t.me/" then
            chat.AddText(COL_GOLD, "[VIP-ХАБ] ", COL_TEXT, "Дедушка еще не указал ссылку Telegram в редакторе VIP-Хаба (вкладка Настройки и Кнопки).")
            return
        end
        SetClipboardText(u)
        gui.OpenURL(u)
        chat.AddText(COL_GOLD, "[VIP-ХАБ] ", COL_GREEN, "Открыт Telegram / ссылка" .. (itemTitle and (" (" .. itemTitle .. ")") or "") .. "! Ссылка также скопирована в буфер обмена: ", COL_CYAN, u)
        surface.PlaySound("buttons/button14.wav")
    end

    net.Receive("IronVIP_Notify", function()
        local msg = net.ReadString()
        local isErr = net.ReadBool()
        chat.AddText(COL_GOLD, "[VIP-ХАБ] ", isErr and COL_RED or COL_GREEN, msg)
        surface.PlaySound(isErr and "buttons/button10.wav" or "buttons/button14.wav")
    end)

    local vipFrame = nil

    net.Receive("IronVIP_Open", function()
        local len = net.ReadUInt(32)
        if not len or len == 0 then return end
        local json = util.Decompress(net.ReadData(len))
        local st = json and util.JSONToTable(json)
        if not istable(st) then return end

        BuildVIPFonts((IronHub and IronHub.FontScale) or 1.0)
        if IsValid(vipFrame) then vipFrame:Remove() end

        local sw, sh = ScrW(), ScrH()
        local fw = math.min(1160, sw - 36)
        local fh = math.min(780, sh - 36)

        local fr = vgui.Create("DFrame")
        vipFrame = fr
        fr:SetSize(fw, fh)
        fr:Center()
        fr:SetTitle("")
        fr:ShowCloseButton(false)
        fr:MakePopup()
        fr:DockPadding(16, 82, 16, 16)

        local headline = (st.settings and st.settings.headline) or "VIP-ХАБ"
        local subtitle = (st.settings and st.settings.subtitle) or ""
        local tgUrl    = (st.settings and st.settings.telegram_url) or "https://t.me/virtual_friend_pro_bot"
        local grpText  = "Твой статус: " .. string.upper(tostring(st.group or "user"))

        fr.Paint = function(s, w, h)
            draw.RoundedBox(14, 0, 0, w, h, COL_BG)
            draw.RoundedBoxEx(14, 0, 0, w, 74, COL_HDR, true, true, false, false)
            surface.SetDrawColor(COL_GOLD)
            surface.DrawRect(0, 72, w, 3)
            draw.SimpleText(headline, "IVIP_Title", 22, 24, COL_GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(subtitle, "IVIP_Sub", 22, 52, COL_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(grpText, "IVIP_Cat", w - 240, 38, COL_CYAN, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        -- Кнопка возврата в Главное Меню [F7]
        local btnBack = vgui.Create("DButton", fr)
        btnBack:SetSize(166, 38)
        btnBack:SetPos(fw - 226, 18)
        btnBack:SetText("")
        btnBack.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and COL_CYAN or COL_CARD)
            surface.SetDrawColor(COL_CYAN)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText("<- В ХАБ [F7]", "IVIP_Btn", w / 2, h / 2, s:IsHovered() and COL_DARK or COL_CYAN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        btnBack.DoClick = function()
            fr:Close()
            RunConsoleCommand("ironclad_hub")
        end

        local btnClose = vgui.Create("DButton", fr)
        btnClose:SetSize(40, 38)
        btnClose:SetPos(fw - 52, 18)
        btnClose:SetText("X")
        btnClose:SetFont("IVIP_Cat")
        btnClose:SetTextColor(COL_TEXT)
        btnClose.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and COL_RED or COL_CARD)
        end
        btnClose.DoClick = function() fr:Close() end

        local nav = vgui.Create("DPanel", fr)
        nav:Dock(TOP)
        nav:SetTall(44)
        nav:DockMargin(0, 4, 0, 10)
        nav.Paint = function() end

        local body = vgui.Create("DPanel", fr)
        body:Dock(FILL)
        body.Paint = function() end

        local activeTab = st.tab or 1
        local selectedCat = "Все"
        local editingItem = nil
        local BuildContent

        local function AddNavTab(label, idx, col)
            local b = vgui.Create("DButton", nav)
            b:Dock(LEFT)
            b:SetWide(240)
            b:DockMargin(0, 0, 10, 0)
            b:SetText("")
            b.Paint = function(s, w, h)
                local act = (activeTab == idx)
                draw.RoundedBox(10, 0, 0, w, h, act and COL_CARD_H or COL_CARD)
                surface.SetDrawColor(act and col or COL_MUTED)
                surface.DrawRect(10, h - 3, w - 20, act and 3 or 1)
                draw.SimpleText(label, "IVIP_Cat", w / 2, h / 2, act and col or COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                activeTab = idx
                BuildContent()
            end
        end

        AddNavTab("ВИТРИНА VIP-ХАБА", 1, COL_GOLD)
        if st.isDed then
            AddNavTab("РЕДАКТОР КАРТОЧЕК И ЦЕН", 2, COL_MAGENTA)
            AddNavTab("TELEGRAM И СВОИ КНОПКИ", 3, COL_CYAN)
        end

        BuildContent = function()
            body:Clear()

            -- ================================================================
            -- ВКЛАДКА 1: ЯРКАЯ ВИТРИНА VIP-ХАБА
            -- ================================================================
            if activeTab == 1 then
                local promo = (st.settings and st.settings.promo_text) or ""
                if promo ~= "" then
                    local pBar = vgui.Create("DPanel", body)
                    pBar:Dock(TOP)
                    pBar:SetTall(42)
                    pBar:DockMargin(0, 0, 0, 10)
                    pBar.Paint = function(s, w, h)
                        draw.RoundedBox(10, 0, 0, w, h, COL_PROMO)
                        surface.SetDrawColor(COL_GOLD)
                        surface.DrawRect(0, 0, 5, h)
                        draw.SimpleText(promo, "IVIP_Sub", 16, h / 2, COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    end
                end

                -- Панель быстрых кнопок Дедушки (Telegram, Discord и любые добавленные)
                if #(st.buttons or {}) > 0 then
                    local qBar = vgui.Create("DPanel", body)
                    qBar:Dock(TOP)
                    qBar:SetTall(40)
                    qBar:DockMargin(0, 0, 0, 10)
                    qBar.Paint = function() end
                    for _, bt in ipairs(st.buttons or {}) do
                        local acc = ACCENT_COLORS[tostring(bt.accent or "cyan")] or COL_CYAN
                        local qb = vgui.Create("DButton", qBar)
                        qb:Dock(LEFT)
                        qb:SetWide(210)
                        qb:DockMargin(0, 0, 10, 0)
                        qb:SetText("")
                        qb.Paint = function(s, w, h)
                            draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and acc or COL_CARD)
                            surface.SetDrawColor(acc)
                            surface.DrawOutlinedRect(0, 0, w, h, 1)
                            draw.SimpleText(tostring(bt.label or "КНОПКА"), "IVIP_Btn", w / 2, h / 2, s:IsHovered() and COL_DARK or acc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        end
                        qb.DoClick = function()
                            OpenTargetLink(bt.target_url, tgUrl, bt.label)
                        end
                    end
                end

                -- Фильтр категорий
                local catBar = vgui.Create("DPanel", body)
                catBar:Dock(TOP)
                catBar:SetTall(36)
                catBar:DockMargin(0, 0, 0, 10)
                catBar.Paint = function() end
                for _, catName in ipairs(IronVIPHub.Categories) do
                    local cb = vgui.Create("DButton", catBar)
                    cb:Dock(LEFT)
                    cb:SetWide(165)
                    cb:DockMargin(0, 0, 8, 0)
                    cb:SetText("")
                    cb.Paint = function(s, w, h)
                        local act = (selectedCat == catName)
                        draw.RoundedBox(8, 0, 0, w, h, act and COL_GOLD or COL_CARD)
                        draw.SimpleText(catName, "IVIP_Btn", w / 2, h / 2, act and COL_DARK or COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end
                    cb.DoClick = function()
                        selectedCat = catName
                        BuildContent()
                    end
                end

                local scroll = vgui.Create("DScrollPanel", body)
                scroll:Dock(FILL)

                local filtered = {}
                for _, it in ipairs(st.items or {}) do
                    if (tonumber(it.enabled) == 1 or st.isDed) and (selectedCat == "Все" or it.category == selectedCat) then
                        filtered[#filtered + 1] = it
                    end
                end

                local rowPnl = nil
                local cardW = math.floor((fw - 58) / 2)
                for i, it in ipairs(filtered) do
                    if i % 2 == 1 then
                        rowPnl = vgui.Create("DPanel", scroll)
                        rowPnl:Dock(TOP)
                        rowPnl:SetTall(235)
                        rowPnl:DockMargin(0, 0, 6, 12)
                        rowPnl.Paint = function() end
                    end

                    local accCol = ACCENT_COLORS[tostring(it.accent or "gold")] or COL_GOLD
                    local isHidden = (tonumber(it.enabled) ~= 1)
                    local useContact = (tonumber(it.use_contact_instead) == 1)
                    local perkLines = string.Explode("\n", tostring(it.perks or ""))

                    local card = vgui.Create("DPanel", rowPnl)
                    card:Dock(LEFT)
                    card:SetWide(cardW)
                    card:DockMargin(0, 0, (i % 2 == 1) and 12 or 0, 0)
                    card.Paint = function(s, w, h)
                        draw.RoundedBox(12, 0, 0, w, h, s:IsHovered() and COL_CARD_H or COL_CARD)
                        surface.SetDrawColor(accCol)
                        surface.DrawRect(0, 0, w, 4)
                        surface.DrawOutlinedRect(0, 0, w, h, 1)

                        local bTxt = isHidden and "СКРЫТО" or tostring(it.badge or "VIP")
                        draw.RoundedBox(6, w - 108, 14, 94, 24, isHidden and COL_RED or accCol)
                        draw.SimpleText(bTxt, "IVIP_Badge", w - 61, 26, COL_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                        draw.SimpleText(tostring(it.title or ""), "IVIP_CardT", 18, 28, accCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        draw.SimpleText(tostring(it.category or ""), "IVIP_Sub", 18, 52, COL_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                        local y = 78
                        for pIdx = 1, math.min(4, #perkLines) do
                            local pl = string.Trim(perkLines[pIdx] or "")
                            if pl ~= "" then
                                draw.SimpleText("+ " .. pl, "IVIP_Body", 20, y, COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                                y = y + 24
                            end
                        end

                        if not useContact then
                            draw.SimpleText(tostring(it.price_text or ""), "IVIP_Price", 18, h - 28, COL_GREEN, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        end
                    end

                    local btnAct = vgui.Create("DButton", card)
                    if useContact then
                        btnAct:SetSize(st.isDed and (cardW - 110) or (cardW - 36), 40)
                        btnAct:SetPos(18, 184)
                    else
                        btnAct:SetSize(225, 40)
                        btnAct:SetPos(cardW - 243, 184)
                    end
                    btnAct:SetText("")
                    local btnLabel = tostring(it.btn_text or "СВЯЗАТЬСЯ В TELEGRAM")
                    btnAct.Paint = function(s, w, h)
                        draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and COL_TEXT or accCol)
                        draw.SimpleText(btnLabel, "IVIP_Btn", w / 2, h / 2, COL_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end
                    btnAct.DoClick = function()
                        OpenTargetLink(it.custom_url, tgUrl, it.title)
                    end

                    if st.isDed then
                        local btnEd = vgui.Create("DButton", card)
                        btnEd:SetSize(74, 40)
                        btnEd:SetPos(useContact and (cardW - 86) or (cardW - 324), 184)
                        btnEd:SetText("")
                        btnEd.Paint = function(s, w, h)
                            draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and COL_MAGENTA or COL_INPUT)
                            draw.SimpleText("РЕД.", "IVIP_Btn", w / 2, h / 2, COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        end
                        btnEd.DoClick = function()
                            editingItem = table.Copy(it)
                            activeTab = 2
                            BuildContent()
                        end
                    end
                end

            -- ================================================================
            -- ВКЛАДКА 2: РЕДАКТОР КАРТОЧЕК И ЦЕН (ТОЛЬКО ДЕДУШКА)
            -- ================================================================
            elseif activeTab == 2 and st.isDed then
                local split = vgui.Create("DPanel", body)
                split:Dock(FILL)
                split.Paint = function() end

                local left = vgui.Create("DScrollPanel", split)
                left:Dock(LEFT)
                left:SetWide(math.floor(fw * 0.40))
                left:DockMargin(0, 0, 12, 0)

                local btnNew = vgui.Create("DButton", left)
                btnNew:Dock(TOP); btnNew:SetTall(44); btnNew:DockMargin(0, 0, 6, 10); btnNew:SetText("")
                btnNew.Paint = function(s, w, h)
                    draw.RoundedBox(10, 0, 0, w, h, s:IsHovered() and COL_GREEN or COL_CARD_H)
                    draw.SimpleText("+ ДОБАВИТЬ КАРТОЧКУ VIP-ХАБА", "IVIP_Btn", w / 2, h / 2, s:IsHovered() and COL_DARK or COL_GREEN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                btnNew.DoClick = function()
                    editingItem = {
                        id = 0, title = "", category = "Привилегии", badge = "VIP",
                        price_text = "199 руб", use_contact_instead = 0,
                        btn_text = "ОФОРМИТЬ В TELEGRAM", custom_url = "",
                        accent = "gold", perks = "Плюс 1\nПлюс 2\nПлюс 3", enabled = 1, sort_order = 10
                    }
                    BuildContent()
                end

                for _, it in ipairs(st.items or {}) do
                    local accCol = ACCENT_COLORS[tostring(it.accent or "gold")] or COL_GOLD
                    local isSel = editingItem and tonumber(editingItem.id) == tonumber(it.id)
                    local row = vgui.Create("DPanel", left)
                    row:Dock(TOP); row:SetTall(70); row:DockMargin(0, 0, 6, 8)
                    row.Paint = function(s, w, h)
                        draw.RoundedBox(10, 0, 0, w, h, isSel and COL_CARD_H or COL_CARD)
                        surface.SetDrawColor(accCol); surface.DrawRect(0, 0, 4, h)
                        draw.SimpleText(tostring(it.title), "IVIP_Btn", 14, 22, accCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        local sub = (tonumber(it.use_contact_instead) == 1) and "[Кнопка связи]" or tostring(it.price_text)
                        draw.SimpleText(sub .. " | " .. tostring(it.category), "IVIP_Sub", 14, 48, COL_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    end

                    local bSel = vgui.Create("DButton", row)
                    bSel:Dock(RIGHT); bSel:SetWide(72); bSel:DockMargin(4, 16, 8, 16); bSel:SetText("РЕД."); bSel:SetFont("IVIP_Badge"); bSel:SetTextColor(COL_TEXT)
                    bSel.Paint = function(s, w, h) draw.RoundedBox(6, 0, 0, w, h, COL_MAGENTA) end
                    bSel.DoClick = function() editingItem = table.Copy(it); BuildContent() end

                    local bDel = vgui.Create("DButton", row)
                    bDel:Dock(RIGHT); bDel:SetWide(42); bDel:DockMargin(4, 16, 0, 16); bDel:SetText("X"); bDel:SetFont("IVIP_Badge"); bDel:SetTextColor(COL_TEXT)
                    bDel.Paint = function(s, w, h) draw.RoundedBox(6, 0, 0, w, h, COL_RED) end
                    bDel.DoClick = function()
                        Derma_Query("Удалить карточку '" .. tostring(it.title) .. "'?", "Удаление", "Да", function()
                            editingItem = nil
                            SendAction({ act = "delete_item", id = tonumber(it.id) })
                        end, "Нет", function() end)
                    end
                end

                local right = vgui.Create("DScrollPanel", split)
                right:Dock(FILL)

                local ed = editingItem or {
                    id = 0, title = "", category = "Привилегии", badge = "VIP",
                    price_text = "199 руб", use_contact_instead = 0,
                    btn_text = "ОФОРМИТЬ В TELEGRAM", custom_url = "",
                    accent = "gold", perks = "Плюс 1\nПлюс 2", enabled = 1, sort_order = 10
                }

                local form = vgui.Create("DPanel", right)
                form:Dock(TOP); form:SetTall(760); form:DockPadding(14, 44, 14, 14); form:DockMargin(0, 0, 6, 12)
                form.Paint = function(s, w, h)
                    draw.RoundedBox(12, 0, 0, w, h, COL_CARD)
                    draw.SimpleText((tonumber(ed.id) or 0) > 0 and ("РЕДАКТИРОВАНИЕ КАРТОЧКИ #" .. ed.id) or "НОВАЯ КАРТОЧКА VIP-ХАБА", "IVIP_CardT", 14, 22, COL_MAGENTA, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end

                local function AddField(lbl, val, multi)
                    local l = vgui.Create("DLabel", form)
                    l:Dock(TOP); l:SetTall(22); l:SetFont("IVIP_Sub"); l:SetTextColor(COL_MUTED); l:SetText(lbl)
                    local te = vgui.Create("DTextEntry", form)
                    te:Dock(TOP); te:SetTall(multi and 84 or 34); te:DockMargin(0, 0, 0, 8); te:SetFont("IVIP_Body"); te:SetMultiline(multi or false)
                    te:SetText(tostring(val or ""))
                    return te
                end

                local fTitle = AddField("Название (напр. VIP-СТАТУС):", ed.title)
                local fCat   = AddField("Категория (Привилегии / Зоны и Бизнес / Услуги и Связь):", ed.category)
                local fBadge = AddField("Бейдж (ХИТ / VIP / ЛЕГЕНДА / БИЗНЕС / TELEGRAM):", ed.badge)
                local fPrice = AddField("Цена (любой текст: 199 руб, 399 руб / навсегда и т.д.):", ed.price_text)
                local fBtnT  = AddField("Текст на кнопке (напр. ОФОРМИТЬ В TELEGRAM / НАПИСАТЬ ДЕДУШКЕ):", ed.btn_text)
                local fUrl   = AddField("Своя ссылка или команда (оставь ПУСТЫМ = автоматически Telegram Дедушки!):", ed.custom_url)
                local fAcc   = AddField("Цвет неона (gold / cyan / magenta / emerald / orange):", ed.accent)
                local fPerks = AddField("Описание и плюшки (каждая с новой строки, до 4 строк):", ed.perks, true)

                local cbContact = vgui.Create("DCheckBoxLabel", form)
                cbContact:Dock(TOP); cbContact:DockMargin(0, 4, 0, 6); cbContact:SetFont("IVIP_Body"); cbContact:SetTextColor(COL_GOLD)
                cbContact:SetText("Вместо цены показать широкую кнопку связи (Telegram)")
                cbContact:SetValue(tonumber(ed.use_contact_instead) == 1)

                local cbEn = vgui.Create("DCheckBoxLabel", form)
                cbEn:Dock(TOP); cbEn:DockMargin(0, 2, 0, 12); cbEn:SetFont("IVIP_Body"); cbEn:SetTextColor(COL_TEXT)
                cbEn:SetText("Показывать карточку игрокам")
                cbEn:SetValue(tonumber(ed.enabled) ~= 0)

                local btnSave = vgui.Create("DButton", form)
                btnSave:Dock(TOP); btnSave:SetTall(44); btnSave:SetText("")
                btnSave.Paint = function(s, w, h)
                    draw.RoundedBox(10, 0, 0, w, h, s:IsHovered() and COL_TEXT or COL_GREEN)
                    draw.SimpleText("СОХРАНИТЬ КАРТОЧКУ В SQLITE", "IVIP_Cat", w / 2, h / 2, COL_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                btnSave.DoClick = function()
                    SendAction({
                        act = "save_item",
                        id = tonumber(ed.id) or 0,
                        title = fTitle:GetText(),
                        category = fCat:GetText(),
                        badge = fBadge:GetText(),
                        price_text = fPrice:GetText(),
                        use_contact_instead = cbContact:GetChecked(),
                        btn_text = fBtnT:GetText(),
                        custom_url = fUrl:GetText(),
                        accent = fAcc:GetText(),
                        perks = fPerks:GetText(),
                        enabled = cbEn:GetChecked(),
                        sort_order = tonumber(ed.sort_order) or 10
                    })
                    editingItem = nil
                end

            -- ================================================================
            -- ВКЛАДКА 3: TELEGRAM ДЕДУШКИ + КОНСТРУКТОР КНОПОК
            -- ================================================================
            elseif activeTab == 3 and st.isDed then
                local scroll = vgui.Create("DScrollPanel", body)
                scroll:Dock(FILL)

                local sCard = vgui.Create("DPanel", scroll)
                sCard:Dock(TOP); sCard:SetTall(350); sCard:DockPadding(16, 46, 16, 14); sCard:DockMargin(0, 0, 6, 12)
                sCard.Paint = function(s, w, h)
                    draw.RoundedBox(12, 0, 0, w, h, COL_CARD)
                    draw.SimpleText("ОБЩИЕ НАСТРОЙКИ И АВТО-ССЫЛКА TELEGRAM ДЕДУШКИ", "IVIP_CardT", 16, 22, COL_GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end

                local function AddSet(lbl, val)
                    local l = vgui.Create("DLabel", sCard)
                    l:Dock(TOP); l:SetTall(22); l:SetFont("IVIP_Sub"); l:SetTextColor(COL_MUTED); l:SetText(lbl)
                    local te = vgui.Create("DTextEntry", sCard)
                    te:Dock(TOP); te:SetTall(34); te:DockMargin(0, 0, 0, 8); te:SetFont("IVIP_Body"); te:SetText(tostring(val or ""))
                    return te
                end

                local fTg    = AddSet("Твой Telegram (сюда автоматически ведут ВСЕ кнопки VIP-Хаба!):", st.settings and st.settings.telegram_url)
                local fHead  = AddSet("Заголовок VIP-Хаба:", st.settings and st.settings.headline)
                local fSub   = AddSet("Подзаголовок:", st.settings and st.settings.subtitle)
                local fPromo = AddSet("Промо-текст сверху:", st.settings and st.settings.promo_text)

                local bSaveSet = vgui.Create("DButton", sCard)
                bSaveSet:Dock(TOP); bSaveSet:SetTall(42); bSaveSet:SetText("")
                bSaveSet.Paint = function(s, w, h)
                    draw.RoundedBox(10, 0, 0, w, h, s:IsHovered() and COL_TEXT or COL_GOLD)
                    draw.SimpleText("СОХРАНИТЬ TELEGRAM И НАСТРОЙКИ", "IVIP_Cat", w / 2, h / 2, COL_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                bSaveSet.DoClick = function()
                    SendAction({
                        act = "save_settings",
                        telegram_url = fTg:GetText(),
                        headline = fHead:GetText(),
                        subtitle = fSub:GetText(),
                        promo_text = fPromo:GetText()
                    })
                end

                -- Конструктор верхних кнопок VIP-Хаба
                local bCard = vgui.Create("DPanel", scroll)
                local btns = st.buttons or {}
                bCard:Dock(TOP); bCard:SetTall(250 + #btns * 48); bCard:DockPadding(16, 46, 16, 14); bCard:DockMargin(0, 0, 6, 12)
                bCard.Paint = function(s, w, h)
                    draw.RoundedBox(12, 0, 0, w, h, COL_CARD)
                    draw.SimpleText("КОНСТРУКТОР БЫСТРЫХ КНОПОК VIP-ХАБА", "IVIP_CardT", 16, 22, COL_CYAN, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end

                local function AddBF(lbl, val)
                    local l = vgui.Create("DLabel", bCard)
                    l:Dock(TOP); l:SetTall(20); l:SetFont("IVIP_Sub"); l:SetTextColor(COL_MUTED); l:SetText(lbl)
                    local te = vgui.Create("DTextEntry", bCard)
                    te:Dock(TOP); te:SetTall(32); te:DockMargin(0, 0, 0, 6); te:SetFont("IVIP_Body"); te:SetText(tostring(val or ""))
                    return te
                end

                local bLbl = AddBF("Текст новой кнопки (напр. КУПИТЬ В TELEGRAM / НАШ КАНАЛ):", "")
                local bUrl = AddBF("Ссылка или cmd:!команда (пусто = автоматически твой Telegram!):", "")
                local bAcc = AddBF("Цвет (cyan / gold / magenta / emerald / orange):", "cyan")

                local bAdd = vgui.Create("DButton", bCard)
                bAdd:Dock(TOP); bAdd:SetTall(38); bAdd:DockMargin(0, 4, 0, 12); bAdd:SetText("")
                bAdd.Paint = function(s, w, h)
                    draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and COL_TEXT or COL_GREEN)
                    draw.SimpleText("+ ДОБАВИТЬ КНОПКУ", "IVIP_Btn", w / 2, h / 2, COL_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                bAdd.DoClick = function()
                    SendAction({ act = "add_button", label = bLbl:GetText(), target_url = bUrl:GetText(), accent = bAcc:GetText() })
                end

                for _, bt in ipairs(btns) do
                    local r = vgui.Create("DPanel", bCard)
                    r:Dock(TOP); r:SetTall(42); r:DockMargin(0, 0, 0, 6)
                    r.Paint = function(s, w, h)
                        draw.RoundedBox(8, 0, 0, w, h, COL_INPUT)
                        draw.SimpleText(tostring(bt.label) .. "  ->  " .. (bt.target_url ~= "" and tostring(bt.target_url) or "[Telegram Дедушки]"), "IVIP_Body", 12, h / 2, COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    end
                    local bd = vgui.Create("DButton", r)
                    bd:Dock(RIGHT); bd:SetWide(42); bd:DockMargin(4, 6, 6, 6); bd:SetText("X"); bd:SetFont("IVIP_Badge"); bd:SetTextColor(COL_TEXT)
                    bd.Paint = function(s, w, h) draw.RoundedBox(6, 0, 0, w, h, COL_RED) end
                    bd.DoClick = function() SendAction({ act = "delete_button", id = tonumber(bt.id) }) end
                end
            end
        end

        BuildContent()
    end)
end

