-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/fishing_mod/cl_shop_menu.lua
-- ============================================================================
-- IRONCLAD FISHING MOD V2.0 — НЕОНОВОЕ РУССКОЕ МЕНЮ РЫБАЛКИ (!рыбалка / [B])
-- ============================================================================
surface.CreateFont("FM_UI_Title", { font = "Roboto", size = 22, weight = 900, extended = true })
surface.CreateFont("FM_UI_Sub",   { font = "Roboto", size = 17, weight = 700, extended = true })
surface.CreateFont("FM_UI_Body",  { font = "Roboto", size = 15, weight = 500, extended = true })
surface.CreateFont("FM_UI_Small", { font = "Roboto", size = 13, weight = 500, extended = true })

local C = {
    bg      = Color(11, 15, 26, 250),
    hdr     = Color(16, 22, 38, 255),
    card    = Color(18, 25, 42, 242),
    input   = Color(24, 33, 56, 245),
    border  = Color(45, 62, 98, 210),
    cyan    = Color(0, 214, 255),
    gold    = Color(255, 198, 48),
    green   = Color(64, 232, 140),
    purple  = Color(180, 102, 255),
    red     = Color(255, 72, 92),
    text    = Color(242, 246, 255),
    muted   = Color(152, 168, 198),
}

local function MakeBtn(parent, txt, col, onClick)
    local b = vgui.Create("DButton", parent)
    b:SetText(""); b:SetCursor("hand")
    b.Paint = function(s, w, h)
        local bg = s:IsHovered() and Color(col.r, col.g, col.b, 65) or Color(col.r, col.g, col.b, 30)
        draw.RoundedBox(8, 0, 0, w, h, bg)
        surface.SetDrawColor(col)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText(txt, "FM_UI_Body", w * 0.5, h * 0.5, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    b.DoClick = function()
        surface.PlaySound("UI/buttonclick.wav")
        if onClick then onClick() end
    end
    return b
end

function fishingmod.UpdateSales() end

function fishingmod.OpenMenu()
    if IsValid(fishingmod.UpgradeMenu) then fishingmod.UpgradeMenu:Remove() end

    local lp = LocalPlayer()
    local fm = (IsValid(lp) and lp.fishingmod) or {}
    local lvl = fm.level or 0
    local titleStr = fishingmod.GetFisherTitle(lvl)
    local pts = (IsValid(lp) and lp.PS_GetPoints and lp:PS_GetPoints()) or fm.money or 0

    local f = vgui.Create("DFrame")
    fishingmod.UpgradeMenu = f
    f:SetSize(math.min(920, ScrW() - 40), math.min(640, ScrH() - 40))
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:MakePopup()
    f:DockPadding(14, 72, 14, 14)

    f.Paint = function(self, w, h)
        Derma_DrawBackgroundBlur(self, self.m_fCreateTime)
        draw.RoundedBox(14, 0, 0, w, h, C.bg)
        draw.RoundedBoxEx(14, 0, 0, w, 62, C.hdr, true, true, false, false)
        surface.SetDrawColor(C.cyan)
        surface.DrawRect(0, 60, w, 2)
        surface.SetDrawColor(C.border)
        surface.DrawOutlinedRect(0, 0, w, h, 1)

        draw.SimpleText("РЫБАЛКА IRONCLAD  |  ДЕДУШКА ПЕСОЧНИЦА", "FM_UI_Title", 18, 22, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local curPts = (IsValid(lp) and lp.PS_GetPoints and lp:PS_GetPoints()) or fm.money or 0
        draw.SimpleText(string.format("Титул: %s (Ур. %d)  |  Уловов: %d  |  Баланс: %s PTS", titleStr, lvl, fm.catches or 0, string.Comma(curPts, " ")), "FM_UI_Small", 18, 45, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local closeBtn = MakeBtn(f, "X", C.red, function() f:Close() end)
    closeBtn:SetSize(36, 34); closeBtn:SetPos(f:GetWide() - 48, 14)

    local rodBtn = MakeBtn(f, "ВЗЯТЬ УДОЧКУ", C.green, function()
        RunConsoleCommand("fishing_mod_give_rod")
        f:Close()
    end)
    rodBtn:SetSize(148, 34); rodBtn:SetPos(f:GetWide() - 206, 14)

    -- Панель вкладок
    local tabBar = vgui.Create("DPanel", f)
    tabBar:Dock(TOP); tabBar:SetTall(38); tabBar:DockMargin(0, 0, 0, 10); tabBar.Paint = function() end

    local content = vgui.Create("DPanel", f)
    content:Dock(FILL); content.Paint = function() end

    local activeTab = 1
    local SwitchTab

    local tabDefs = {
        { id = 1, name = "СНАСТИ И ПРОГРЕСС", col = C.cyan },
        { id = 2, name = "МАГАЗИН НАЖИВОК",   col = C.gold },
        { id = 3, name = "КАТАЛОГ УЛОВОВ",    col = C.purple },
        { id = 4, name = "КАК РЫБАЧИТЬ",      col = C.green },
    }

    SwitchTab = function(id)
        activeTab = id
        content:Clear()
        local sc = vgui.Create("DScrollPanel", content)
        sc:Dock(FILL)

        if id == 1 then
            -- Карточка прогресса и комбо
            local pCard = vgui.Create("DPanel", sc)
            pCard:Dock(TOP); pCard:SetTall(106); pCard:DockMargin(0, 0, 6, 10)
            pCard.Paint = function(_, w, h)
                draw.RoundedBox(10, 0, 0, w, h, C.card)
                surface.SetDrawColor(fishingmod.GoldenBiteActive and C.gold or C.cyan)
                surface.DrawRect(0, 0, w, 3)
                local curFM = (IsValid(lp) and lp.fishingmod) or fm
                local pct = math.Clamp(curFM.percent or 0, 0, 100)
                draw.SimpleText("ПРОГРЕСС РЫБАКА: УР. " .. (curFM.level or 0) .. " / 50  (" .. fishingmod.GetFisherTitle(curFM.level or 0) .. ")", "FM_UI_Sub", 16, 22, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local statusStr = fishingmod.GoldenBiteActive and "ЗОЛОТОЙ КЛЁВ (+35% PTS!)" or ("Серия комбо: x" .. string.format("%.1f", 1 + math.max(0, (curFM.combo or 1) - 1) * 0.1))
                draw.SimpleText(statusStr, "FM_UI_Small", w - 16, 22, C.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

                draw.RoundedBox(8, 16, 44, w - 32, 24, C.input)
                draw.RoundedBox(8, 16, 44, math.floor((w - 32) * (pct / 100)), 24, C.cyan)
                draw.SimpleText(string.format("До следующего уровня: %d XP (%d%%)", curFM.expleft or 0, pct), "FM_UI_Small", w * 0.5, 56, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText("Чем выше уровень рыбака, тем круче и дороже уловы клюют на вашу удочку!", "FM_UI_Small", 16, 86, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            -- 4 апгрейда снастей за поинты DedShop
            local upgs = {
                { name = "Длина удочки",     cur = function(x) return x.length or 0 end,        max = fishingmod.MaxRodLength,    price = fishingmod.RodLengthPrice,    cmd = "fishingmod_upgrade_rod_length",    desc = "Увеличивает дальность заброса и удобство вываживания." },
                { name = "Длина лески",      cur = function(x) return x.string_length or 0 end, max = fishingmod.MaxStringLength, price = fishingmod.StringLengthPrice, cmd = "fishingmod_upgrade_string_length", desc = "Позволяет опускать крючок глубже — там водятся редкие трофеи!" },
                { name = "Скорость катушки", cur = function(x) return x.reel_speed or 0 end,    max = fishingmod.MaxReelSpeed,    price = fishingmod.ReelSpeedPrice,    cmd = "fishingmod_upgrade_reel_speed",    desc = "Быстрее вытаскивай тяжёлую рыбу и сундуки при удержании Shift." },
                { name = "Сила подсечки",    cur = function(x) return x.force or 0 end,         max = fishingmod.MaxHookForce,    price = fishingmod.HookForcePrice,    cmd = "fishingmod_upgrade_hook_force",    desc = "Усиливает рывок крючка, помогая доставать крупных боссов глубин." },
            }
            for _, u in ipairs(upgs) do
                local card = vgui.Create("DPanel", sc)
                card:Dock(TOP); card:SetTall(74); card:DockMargin(0, 0, 6, 8)
                card.Paint = function(_, w, h)
                    local curFM = (IsValid(lp) and lp.fishingmod) or fm
                    local cv = u.cur(curFM)
                    draw.RoundedBox(10, 0, 0, w, h, C.card)
                    surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)
                    draw.SimpleText(string.format("%s  [%d / %d]", u.name, cv, u.max), "FM_UI_Sub", 16, 22, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(u.desc, "FM_UI_Small", 16, 48, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                local bBuy = MakeBtn(card, "+1 (" .. u.price .. " PTS)", C.green, function()
                    RunConsoleCommand(u.cmd, "1")
                end)
                bBuy:Dock(RIGHT); bBuy:SetWide(165); bBuy:DockMargin(8, 16, 14, 16)
            end

        elseif id == 2 then
            -- Магазин наживок
            local list = {}
            for k, v in pairs(fishingmod.BaitTable or {}) do
                list[#list + 1] = { name = k, price = math.max(10, math.Round((v.price or 25) * (v.multiplier or 1))), rarity = v.rarity or "common" }
            end
            table.sort(list, function(a, b) return a.price < b.price end)

            for _, b in ipairs(list) do
                local rInfo = (fishingmod.Rarities and fishingmod.Rarities[b.rarity]) or fishingmod.Rarities.common
                local card = vgui.Create("DPanel", sc)
                card:Dock(TOP); card:SetTall(62); card:DockMargin(0, 0, 6, 7)
                card.Paint = function(_, w, h)
                    draw.RoundedBox(9, 0, 0, w, h, C.card)
                    surface.SetDrawColor(rInfo.col); surface.DrawRect(0, 0, 4, h)
                    draw.SimpleText("Наживка на: " .. b.name, "FM_UI_Sub", 16, 20, rInfo.col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText("Редкость цели: " .. rInfo.name .. "  |  Требуется удочка в руках (крючок вне воды)", "FM_UI_Small", 16, 44, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                local btn = MakeBtn(card, "КУПИТЬ (" .. b.price .. " PTS)", C.gold, function()
                    RunConsoleCommand("fishing_mod_buy_bait", b.name)
                end)
                btn:Dock(RIGHT); btn:SetWide(175); btn:DockMargin(8, 12, 12, 12)
            end

        elseif id == 3 then
            -- Каталог всех 15 уловов с цветовой редкостью и наградами
            local list = {}
            for _, c in pairs(fishingmod.CatchTable or {}) do list[#list + 1] = c end
            table.sort(list, function(a, b) return (a.value or 0) < (b.value or 0) end)

            local eMult = fishingmod.GetEconMult()
            for _, c in ipairs(list) do
                local rInfo = (fishingmod.Rarities and fishingmod.Rarities[c.rarity or "common"]) or fishingmod.Rarities.common
                local ptsEst = math.max(10, math.floor((c.value or 15) * eMult))
                local baitStr = (c.bait == "none") and "Клюёт без наживки!" or ("Нужна спец. наживка из магазина")
                local card = vgui.Create("DPanel", sc)
                card:Dock(TOP); card:SetTall(60); card:DockMargin(0, 0, 6, 6)
                card.Paint = function(_, w, h)
                    draw.RoundedBox(9, 0, 0, w, h, C.card)
                    surface.SetDrawColor(rInfo.col); surface.DrawRect(0, 0, 4, h)
                    draw.SimpleText("[" .. rInfo.name .. "]  " .. tostring(c.friendly), "FM_UI_Sub", 16, 19, rInfo.col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(string.format("Требуется ур. %d  |  +%d XP  |  %s", c.levelrequired or 0, c.expgain or 10, baitStr), "FM_UI_Small", 16, 42, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText("~" .. ptsEst .. " PTS", "FM_UI_Title", w - 16, h * 0.5, C.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
            end

        elseif id == 4 then
            -- Понятный гид по рыбалке
            local tips = {
                { t = "1. КАК НАЧАТЬ РЫБАЧИТЬ", b = "Нажми зелёную кнопку «ВЗЯТЬ УДОЧКУ» вверху (или найди «Удочка (Рыбалка)» в меню оружия Q -> Оружие -> Рыбалка Мод). Подойди к любому водоёму на карте!" },
                { t = "2. УПРАВЛЕНИЕ УДОЧКОЙ", b = "Удерживай ЛКМ — опустить леску в воду. Удерживай ПКМ — подмотать леску и вытащить улов. Удерживай Shift — быстрая подмотка, Alt — медленная. Клавиша [B] или [N] (или чат !рыбалка) — открыть это меню." },
                { t = "3. КАК ПОЛУЧИТЬ ПОИНТЫ DEDSHOP", b = "Вытащи улов на берег, наведи на него прицел и нажми [R] — улов мгновенно продастся, а настоящие поинты DedShop сразу зачислятся на твой счёт! Чем быстрее ловишь подряд, тем выше Серия Комбо (до x1.5 поинтов!)." },
                { t = "4. СЕКРЕТЫ БОЛЬШОГО ЗАРАБОТКА", b = "1) Следи за событием «ЗОЛОТОЙ КЛЁВ» (+35% к поинтам на 90 секунд). 2) Качай длину лески и уровень рыбака — на глубине клюют Сундук Дедушки (950 PTS) и Королевский Ихтиозавр (1 500 PTS)! 3) Поймай Походную плиту и поджарь на ней улов — получишь ещё +30% к цене!" },
            }
            for _, tp in ipairs(tips) do
                local card = vgui.Create("DPanel", sc)
                card:Dock(TOP); card:SetTall(94); card:DockMargin(0, 0, 6, 8); card:DockPadding(14, 10, 14, 10)
                card.Paint = function(_, w, h)
                    draw.RoundedBox(10, 0, 0, w, h, C.card)
                    surface.SetDrawColor(C.green); surface.DrawRect(0, 0, 4, h)
                end
                local tl = vgui.Create("DLabel", card); tl:Dock(TOP); tl:SetTall(22); tl:SetFont("FM_UI_Sub"); tl:SetTextColor(C.green); tl:SetText(tp.t)
                local bl = vgui.Create("DLabel", card); bl:Dock(FILL); bl:SetWrap(true); bl:SetFont("FM_UI_Body"); bl:SetTextColor(C.text); bl:SetText(tp.b)
            end
        end
    end

    -- Кнопки вкладок
    local btnW = math.floor((f:GetWide() - 28 - 18) / #tabDefs)
    for i, td in ipairs(tabDefs) do
        local tb = vgui.Create("DButton", tabBar)
        tb:SetText(""); tb:SetCursor("hand")
        tb:SetPos((i - 1) * (btnW + 6), 0); tb:SetSize(btnW, 36)
        tb.Paint = function(s, w, h)
            local act = (activeTab == td.id)
            draw.RoundedBox(8, 0, 0, w, h, act and Color(td.col.r, td.col.g, td.col.b, 55) or (s:IsHovered() and C.input or C.card))
            if act then surface.SetDrawColor(td.col); surface.DrawRect(0, h - 3, w, 3) end
            draw.SimpleText(td.name, "FM_UI_Small", w * 0.5, h * 0.5, act and C.text or C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        tb.DoClick = function() surface.PlaySound("UI/buttonclick.wav"); SwitchTab(td.id) end
    end

    SwitchTab(1)
end

-- Обратная совместимость со старым vgui.Create("Fishingmod:ShopMenu")
vgui.Register("Fishingmod:ShopMenu", { Init = function(self) self:Remove(); fishingmod.OpenMenu() end }, "DPanel")

