-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/vgui/dpointshopmenu.lua

local function CreateSmartThumb(parent, it, sz, px, py)
    if not IsValid(parent) or not it then return end
    local matPath = nil
    if it.Material and it.Material ~= "" then
        matPath = it.Material
    elseif it.WeaponClass and it.WeaponClass ~= "" then
        local c1 = "vgui/entities/" .. it.WeaponClass
        if file.Exists("materials/" .. c1 .. ".vmt", "GAME") or file.Exists("materials/" .. c1 .. ".png", "GAME") then
            matPath = c1
        end
    end
    if matPath then
        local img = vgui.Create("DImage", parent)
        img:SetSize(sz, sz)
        img:SetPos(px, py)
        img:SetImage(matPath)
        img:SetMouseInputEnabled(false)
        return img
    end
    local ic = vgui.Create("SpawnIcon", parent)
    ic:SetSize(sz, sz)
    ic:SetPos(px, py)
    ic:SetModel(it.Model or "models/error.mdl", it.Skin or 0)
    ic:SetMouseInputEnabled(false)
    return ic
end

-- ============================================================================
-- IRONCLAD NEON DEDSHOP MENU V5.0 ULTIMATE
-- Психологический премиальный дизайн (0 GC в Paint, 0 наложений!):
--   - Живая подгонка аксессуаров (X/Y/Z/Yaw/Scale/Skin + RGB Цвет!) + Сохранение
--   - 3D-превью БЕЗ автокручения (ЛКМ вращение + Колёсико зум!)
--   - Выделенная большая кнопка РЫНОК ИГРОКОВ (лимит 3 лота, 0 дюпов)
--   - Красивая вкладка АДМИН И ЦЕНЫ (карточки игроков с аватарками + фильтр цен)
-- ============================================================================

surface.CreateFont("PS_Heading",              { font = "Roboto", size = 34, weight = 900, extended = true, antialias = true })
surface.CreateFont("PS_Heading2",             { font = "Roboto", size = 18, weight = 800, extended = true, antialias = true })
surface.CreateFont("PS_Heading3",             { font = "Roboto", size = 15, weight = 700, extended = true, antialias = true })
surface.CreateFont("PS_Default",              { font = "Roboto", size = 13, weight = 500, extended = true, antialias = true })
surface.CreateFont("PS_DefaultBold",          { font = "Roboto", size = 13, weight = 800, extended = true, antialias = true })
surface.CreateFont("PS_Heading1",             { font = "Roboto", size = 17, weight = 600, extended = true, antialias = true })
surface.CreateFont("PS_Heading1Bold",         { font = "Roboto", size = 17, weight = 800, extended = true, antialias = true })
surface.CreateFont("PS_ButtonText1",          { font = "Roboto", size = 15, weight = 800, extended = true, antialias = true })
surface.CreateFont("PS_ItemText",             { font = "Roboto", size = 12, weight = 800, extended = true, antialias = true })
surface.CreateFont("PS_LargeTitle",           { font = "Roboto", size = 24, weight = 900, extended = true, antialias = true })
surface.CreateFont("PS_MainCommunityHeading", { font = "Roboto", size = 20, weight = 900, extended = true, antialias = true })

MjPointshop = MjPointshop or {}
MjPointshop.UseInventory = true

local C = {
    bg      = Color(9, 13, 24, 252),
    hdr     = Color(14, 20, 36, 255),
    side    = Color(13, 18, 32, 250),
    card    = Color(19, 27, 48, 248),
    cardH   = Color(28, 40, 68, 255),
    inp     = Color(11, 16, 28, 255),
    border  = Color(48, 66, 108, 200),
    cyan    = Color(0, 218, 255, 255),
    gold    = Color(255, 198, 48, 255),
    goldBg  = Color(58, 42, 12, 245),
    goldBgH = Color(84, 60, 18, 255),
    green   = Color(42, 232, 138, 255),
    red     = Color(255, 72, 92, 255),
    purple  = Color(195, 95, 255, 255),
    txt     = Color(242, 246, 255, 255),
    muted   = Color(155, 176, 210, 255),
    dark    = Color(10, 14, 26, 255),
    white   = Color(255, 255, 255, 255),
}

local ALL_ITEMS = 1
local OWNED_ITEMS = 2
local UNOWNED_ITEMS = 3

local function BuildItemMenu(menu, ply, itemstype, callback)
    local plyitems = ply:PS_GetItems()
    local cats = {}
    for _, CATEGORY in pairs(PS.Categories) do cats[#cats + 1] = CATEGORY end
    table.sort(cats, function(a, b) return tostring(a.Name) < tostring(b.Name) end)
    for _, CATEGORY in ipairs(cats) do
        local catmenu = menu:AddSubMenu(CATEGORY.Name)
        local list = {}
        for item_id, ITEM in pairs(PS.Items) do
            if ITEM.Category == CATEGORY.Name then
                if itemstype == ALL_ITEMS or (itemstype == OWNED_ITEMS and plyitems[item_id]) or (itemstype == UNOWNED_ITEMS and not plyitems[item_id]) then
                    list[#list + 1] = ITEM
                end
            end
        end
        table.sort(list, function(a, b) return tostring(a.Name) < tostring(b.Name) end)
        for i = 1, #list do
            local it = list[i]
            catmenu:AddOption(it.Name, function() callback(it.ID) end)
        end
    end
end

local function StyleNeonInput(te, acc)
    te:SetTextColor(C.txt); te:SetCursorColor(acc or C.cyan)
    te:SetUpdateOnType(true)
    te.OnGetFocus = function()
        if IsValid(PS.ShopMenu) then
            PS.ShopMenu:SetKeyboardInputEnabled(true)
        end
    end
    te.Paint = function(s, w, h)
        draw.RoundedBox(6, 0, 0, w, h, C.inp)
        surface.SetDrawColor(s:HasFocus() and (acc or C.cyan) or C.border)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        s:DrawTextEntryText(C.txt, acc or C.cyan, acc or C.cyan)
    end
end

local function MakeNeonBtn(parent, txt, col, fn)
    local b = vgui.Create("DButton", parent)
    b:SetText(""); b:SetCursor("hand")
    b.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C.txt or col)
        draw.SimpleText(txt, "PS_DefaultBold", w * 0.5, h * 0.5, C.dark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    b.DoClick = function() surface.PlaySound("UI/buttonclick.wav"); if fn then fn() end end
    return b
end

local PANEL = {}

function PANEL:Init()
    local fw = math.Clamp(ScrW() - 36, 980, 1280)
    local fh = math.Clamp(ScrH() - 36, 680, 840)
    self:SetSize(fw, fh)
    self:Center()

    local lp = LocalPlayer()
    local isSA = PS.IronCore and PS.IronCore.IsSuperAdmin(lp)

    -- Кнопка закрытия
    local closeButton = vgui.Create("DButton", self)
    closeButton:SetSize(38, 34); closeButton:SetPos(fw - 48, 12); closeButton:SetText("X")
    closeButton:SetFont("PS_Heading2"); closeButton:SetTextColor(C.txt); closeButton:SetCursor("hand")
    closeButton.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C.red or C.card)
    end
    closeButton.DoClick = function()
        if PS.IronCore then PS.IronCore.LivePreviewMods = nil end
        PS:ToggleMenu()
    end

    -- Кнопка в Хаб [F7]
    local hubBtn = vgui.Create("DButton", self)
    hubBtn:SetSize(134, 34); hubBtn:SetPos(fw - 190, 12); hubBtn:SetText(""); hubBtn:SetCursor("hand")
    hubBtn.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C.cyan or C.card)
        surface.SetDrawColor(C.cyan); surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText("<- В ХАБ [F7]", "PS_DefaultBold", w * 0.5, h * 0.5, s:IsHovered() and C.dark or C.cyan, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    hubBtn.DoClick = function()
        if PS.IronCore then PS.IronCore.LivePreviewMods = nil end
        PS:ToggleMenu()
        RunConsoleCommand("ironclad_hub")
    end

    -- Тумблер плавающей перетаскиваемой кнопки «РЫНОК [F3]» (двигается через C-меню)
    local hudBtn = vgui.Create("DButton", self)
    hudBtn:SetSize(138, 34); hudBtn:SetPos(fw - 336, 12); hudBtn:SetText(""); hudBtn:SetCursor("hand")
    hudBtn.Paint = function(s, w, h)
        local on = (PS.IronShowFloatBtn ~= false)
        local col = on and C.green or C.muted
        draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and col or C.card)
        surface.SetDrawColor(col); surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText(on and "КНОПКА: ВКЛ" or "КНОПКА: ВЫКЛ", "PS_DefaultBold", w * 0.5, h * 0.5, s:IsHovered() and C.dark or col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    hudBtn.DoClick = function()
        surface.PlaySound("UI/buttonclick.wav")
        if PS.SetShowFloatBtn then PS:SetShowFloatBtn(not (PS.IronShowFloatBtn ~= false)) end
    end

    -- ЛЕВАЯ БОКОВАЯ ПАНЕЛЬ (РЫНОК + КАТЕГОРИИ + ИНВЕНТАРЬ + ПРОФИЛЬ)
    local SidePanel = vgui.Create("DPanel", self)
    SidePanel:SetWide(246)
    SidePanel:Dock(LEFT)
    SidePanel:DockMargin(10, 66, 0, 10)
    SidePanel.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, C.side)
        surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)
    end

    -- Профиль и баланс внизу левой панели
    local InfoPanel = vgui.Create("DPanel", SidePanel)
    InfoPanel:SetTall(68); InfoPanel:Dock(BOTTOM); InfoPanel:DockMargin(6, 6, 6, 6)
    InfoPanel.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, C.card)
        surface.SetDrawColor(C.cyan); surface.DrawRect(0, 0, 3, h)
        draw.SimpleText(lp:Nick(), "PS_Heading3", 68, 22, C.txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(PS.IronCore.FormatPoints(lp:PS_GetPoints()), "PS_DefaultBold", 68, 45, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    local avatr = vgui.Create("AvatarImage", InfoPanel)
    avatr:SetPlayer(lp, 64); avatr:SetSize(52, 52); avatr:SetPos(10, 8)

    -- ПРАВАЯ ПАНЕЛЬ: 3D-ПРЕВЬЮ (БЕЗ АВТОКРУЧЕНИЯ!) + ПОДГОНКА (X/Y/Z/YAW/SCALE/SKIN/ЦВЕТ)
    local rightPanel = vgui.Create("DPanel", self)
    rightPanel:SetWide(326)
    rightPanel:Dock(RIGHT)
    rightPanel:DockMargin(8, 66, 10, 10)
    rightPanel.Paint = function() end

    local previewPanel = vgui.Create("DPointShopPreview", rightPanel)
    previewPanel:Dock(FILL)

    local fitBox = vgui.Create("DPanel", rightPanel)
    fitBox:Dock(BOTTOM); fitBox:SetTall(274); fitBox:DockMargin(0, 8, 0, 0); fitBox:DockPadding(10, 28, 10, 8)
    fitBox.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, C.side)
        surface.SetDrawColor(C.cyan); surface.DrawRect(0, 0, w, 2)
        surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)
        local title = "ПОДГОНКА ПРИ ПРИМЕРКЕ"
        local live = PS.IronCore and PS.IronCore.LivePreviewMods
        if live and PS.Items[live.item_id] then
            title = "ПОДГОНКА: " .. string.sub(PS.Items[live.item_id].Name, 1, 22)
        end
        draw.SimpleText(title, "PS_DefaultBold", 10, 14, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local fitMods = { ox = 0, oy = 0, oz = 0, ay = 0, scale = 1.0, skin = 0, color = Color(255, 255, 255, 255) }
    local fitItemID = nil
    local loadingFitSliders = false

    local function PushLivePreview()
        if not fitItemID or not PS.IronCore then return end
        PS.IronCore.LivePreviewMods = {
            item_id = fitItemID,
            mods = {
                ox    = fitMods.ox,
                oy    = fitMods.oy,
                oz    = fitMods.oz,
                ay    = fitMods.ay,
                scale = fitMods.scale,
                skin  = fitMods.skin,
                color = Color(fitMods.color.r, fitMods.color.g, fitMods.color.b, 255),
            }
        }
    end

    local function MkFitSlider(lbl, key, mn, mx, dec)
        local sl = vgui.Create("DNumSlider", fitBox)
        sl:Dock(TOP); sl:SetTall(23); sl:SetText(lbl); sl:SetMin(mn); sl:SetMax(mx); sl:SetDecimals(dec)
        sl:SetValue(fitMods[key])
        sl.Label:SetTextColor(C.muted); sl.Label:SetFont("PS_Default")
        sl.TextArea:SetTextColor(C.cyan)
        sl.OnValueChanged = function(_, v)
            if loadingFitSliders then return end
            fitMods[key] = (dec > 0) and math.Round(v, dec) or math.floor(v)
            PushLivePreview()
        end
        return sl
    end

    local slOX = MkFitSlider("Вперёд/Назад (X)", "ox", -12, 12, 1)
    local slOY = MkFitSlider("Вправо/Влево (Y)", "oy", -10, 10, 1)
    local slOZ = MkFitSlider("Вверх/Вниз (Z)",   "oz", -35, 25, 1)
    local slAY = MkFitSlider("Поворот (Yaw)",    "ay", -180, 180, 0)
    local slSC = MkFitSlider("Масштаб (Scale)",  "scale", 0.5, 1.5, 2)
    local slSK = MkFitSlider("Скин модели",      "skin", 0, 16, 0)

    -- Строка выбора RGB-цвета окраски аксессуара
    local colRow = vgui.Create("DPanel", fitBox)
    colRow:Dock(TOP); colRow:SetTall(28); colRow:DockMargin(0, 4, 0, 4); colRow.Paint = function() end

    local bPickCol = vgui.Create("DButton", colRow)
    bPickCol:Dock(FILL); bPickCol:SetText(""); bPickCol:SetCursor("hand")
    bPickCol.Paint = function(s, w, h)
        draw.RoundedBox(6, 0, 0, w, h, s:IsHovered() and C.cardH or C.card)
        surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.RoundedBox(4, 6, 5, 22, h - 10, fitMods.color or C.white)
        draw.SimpleText("ЦВЕТ ОКРАСКИ АКСЕССУАРА", "PS_DefaultBold", 36, h * 0.5, C.txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    bPickCol.DoClick = function()
        surface.PlaySound("UI/buttonclick.wav")
        local fr = vgui.Create("DFrame")
        fr:SetSize(280, 270); fr:Center(); fr:SetTitle("Цвет аксессуара"); fr:MakePopup()
        local mix = vgui.Create("DColorMixer", fr)
        mix:Dock(FILL); mix:SetPalette(true); mix:SetAlphaBar(false); mix:SetWangs(true)
        mix:SetColor(fitMods.color or Color(255, 255, 255))
        mix.ValueChanged = function(_, col)
            fitMods.color = Color(col.r, col.g, col.b, 255)
            PushLivePreview()
        end
        local bOk = MakeNeonBtn(fr, "ПРИМЕНИТЬ ЦВЕТ", C.green, function()
            local col = mix:GetColor()
            fitMods.color = Color(col.r, col.g, col.b, 255)
            PushLivePreview()
            fr:Close()
        end)
        bOk:Dock(BOTTOM); bOk:SetTall(30); bOk:DockMargin(0, 6, 0, 0)
    end

    local bColRst = MakeNeonBtn(colRow, "БЕЛЫЙ", C.muted, function()
        fitMods.color = Color(255, 255, 255, 255)
        PushLivePreview()
    end)
    bColRst:Dock(RIGHT); bColRst:SetWide(68); bColRst:DockMargin(6, 0, 0, 0)

    -- Кнопки СОХРАНИТЬ ПОСАДКУ и СБРОС
    local fitBtns = vgui.Create("DPanel", fitBox); fitBtns:Dock(BOTTOM); fitBtns:SetTall(32); fitBtns:DockMargin(0, 4, 0, 0); fitBtns.Paint = function() end
    local bSaveFit = MakeNeonBtn(fitBtns, "СОХРАНИТЬ ПОСАДКУ", C.green, function()
        if not fitItemID then
            chat.AddText(C.cyan, "[PointShop] ", C.txt, "Сначала кликни по любому аксессуару, чтобы выбрать его для подгонки!")
            return
        end
        if not lp:PS_HasItem(fitItemID) then
            chat.AddText(C.gold, "[PointShop] ", C.txt, "Подгонка сохраняется после покупки предмета! Сейчас работает живая примерка.")
            return
        end
        local existingHidden = (lp.PS_Items and lp.PS_Items[fitItemID] and lp.PS_Items[fitItemID].Modifiers and lp.PS_Items[fitItemID].Modifiers.hidden == true) or false
        local payload = {
            ox     = fitMods.ox,
            oy     = fitMods.oy,
            oz     = fitMods.oz,
            ay     = fitMods.ay,
            scale  = fitMods.scale,
            skin   = fitMods.skin,
            color  = Color(fitMods.color.r, fitMods.color.g, fitMods.color.b, 255),
            hidden = existingHidden,
        }
        -- Мгновенно обновляем локальный кэш + отправляем на сервер (сохраняется в БД и синхронизируется всем!)
        if lp.PS_Items and lp.PS_Items[fitItemID] then
            lp.PS_Items[fitItemID].Modifiers = lp.PS_Items[fitItemID].Modifiers or {}
            for k, v in pairs(payload) do lp.PS_Items[fitItemID].Modifiers[k] = v end
        end
        PS:SendModifications(fitItemID, payload)
        chat.AddText(C.green, "[PointShop] ", C.txt, "Посадка, скин и цвет сохранены! Все игроки видят твой стиль.")
    end)
    local bResetFit = MakeNeonBtn(fitBtns, "СБРОС", C.gold, function()
        fitMods = { ox = 0, oy = 0, oz = 0, ay = 0, scale = 1.0, skin = 0, color = Color(255, 255, 255, 255) }
        slOX:SetValue(0); slOY:SetValue(0); slOZ:SetValue(0); slAY:SetValue(0); slSC:SetValue(1.0); slSK:SetValue(0)
        PushLivePreview()
        if fitItemID and lp:PS_HasItem(fitItemID) then
            PS:SendModifications(fitItemID, table.Copy(fitMods))
        end
    end)
    fitBtns.PerformLayout = function(_, w, h)
        local w1 = math.floor(w * 0.68)
        bSaveFit:SetPos(0, 0); bSaveFit:SetSize(w1, h)
        bResetFit:SetPos(w1 + 6, 0); bResetFit:SetSize(w - w1 - 6, h)
    end

    if PS.IronCore then
        PS.IronCore.SelectForFitting = function(item_id)
            if not item_id or not PS.Items[item_id] then return end
            fitItemID = item_id
            local existing = (lp.PS_Items and lp.PS_Items[item_id] and lp.PS_Items[item_id].Modifiers) or {}
            local ec = istable(existing.color) and Color(existing.color.r or 255, existing.color.g or 255, existing.color.b or 255, 255) or Color(255, 255, 255, 255)
            fitMods = {
                ox    = tonumber(existing.ox) or 0,
                oy    = tonumber(existing.oy) or 0,
                oz    = tonumber(existing.oz) or 0,
                ay    = tonumber(existing.ay) or 0,
                scale = tonumber(existing.scale) or 1.0,
                skin  = tonumber(existing.skin) or 0,
                color = ec,
            }
            loadingFitSliders = true
            slOX:SetValue(fitMods.ox); slOY:SetValue(fitMods.oy); slOZ:SetValue(fitMods.oz)
            slAY:SetValue(fitMods.ay); slSC:SetValue(fitMods.scale); slSK:SetValue(fitMods.skin)
            loadingFitSliders = false
            PushLivePreview()
        end

        -- Автовыбор первого уже надетого аксессуара при открытии меню (чтобы ползунки работали СРАЗУ!)
        if istable(lp.PS_Items) then
            for id, data in pairs(lp.PS_Items) do
                local it = PS.Items[id]
                if data and data.Equipped and it and (it.Attachment or it.Bone) then
                    PS.IronCore.SelectForFitting(id)
                    break
                end
            end
        end
    end

    if PS.Config.CanPlayersGivePoints then
        local giveBtn = MakeNeonBtn(rightPanel, "ПЕРЕДАТЬ ПОИНТЫ", C.cyan, function()
            vgui.Create("DPointShopGivePoints")
        end)
        giveBtn:Dock(BOTTOM); giveBtn:SetTall(34); giveBtn:DockMargin(0, 8, 0, 0)
    end

    -- ЦЕНТРАЛЬНЫЙ КОНТЕЙНЕР КАТЕГОРИЙ И ПОИСКА
    local centerWrap = vgui.Create("DPanel", self)
    centerWrap:Dock(FILL); centerWrap:DockMargin(8, 66, 0, 10); centerWrap.Paint = function() end

    local searchBar = vgui.Create("DTextEntry", centerWrap)
    searchBar:Dock(TOP); searchBar:SetTall(32); searchBar:DockMargin(0, 0, 0, 8); searchBar:SetFont("PS_Default")
    searchBar:SetPlaceholderText("Поиск предмета по названию...")
    StyleNeonInput(searchBar, C.cyan)

    local container = vgui.Create("DPanel", centerWrap)
    container:Dock(FILL)
    container.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, C.side)
        surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)
    end

    local activeSpecialPanel = nil
    local function ClearSpecial()
        if IsValid(activeSpecialPanel) then activeSpecialPanel:Remove() end
        activeSpecialPanel = nil
    end

    -- ВКЛАДКА ИНВЕНТАРЯ
    local function OpenInventoryTab()
        ClearSpecial()
        local p = vgui.Create("DPanel", container)
        activeSpecialPanel = p
        p:Dock(FILL); p:SetZPos(200)
        p.Paint = function(_, w, h)
            draw.RoundedBox(10, 0, 0, w, h, C.side)
            draw.SimpleText("МОЙ ИНВЕНТАРЬ (Кликни по аксессуару -> подгонка и цвет справа!)", "PS_Heading2", 16, 20, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        local sc = vgui.Create("DScrollPanel", p); sc:Dock(FILL); sc:DockMargin(10, 42, 10, 10)
        local lay = vgui.Create("DIconLayout", sc); lay:Dock(FILL); lay:SetSpaceX(8); lay:SetSpaceY(8)
        for _, item in pairs(PS.Items) do
            if lp:PS_HasItem(item.ID) then
                local card = vgui.Create("DPointShopItem")
                card:SetData(item); card:SetSize(124, 124)
                lay:Add(card)
            end
        end
    end

    -- ВКЛАДКА РЫНКА ИГРОКОВ (МАКСИМУМ 3 ЛОТА НА ИГРОКА, ОПИСАНИЯ, ПРОДАВЕЦ, ЦЕНА)
    local function OpenMarketTab()
        ClearSpecial()
        local p = vgui.Create("DPanel", container)
        activeSpecialPanel = p
        p:Dock(FILL); p:SetZPos(200); p:DockPadding(10, 10, 10, 10)
        p.Paint = function(_, w, h) draw.RoundedBox(10, 0, 0, w, h, C.side) end

        local top = vgui.Create("DPanel", p); top:Dock(TOP); top:SetTall(44); top:DockMargin(0, 0, 0, 8); top.Paint = function() end
        local listScroll = vgui.Create("DScrollPanel", p); listScroll:Dock(FILL)

        local function RebuildMarket()
            if not IsValid(listScroll) or not IsValid(top) then return end
            top:Clear(); listScroll:Clear()
            local mkt = (PS.IronCore and PS.IronCore.Market) or {}
            local mySid = lp:SteamID()
            local myCount = 0
            for i = 1, #mkt do if mkt[i].seller_sid == mySid then myCount = myCount + 1 end end

            local lbl = vgui.Create("DLabel", top)
            lbl:Dock(LEFT); lbl:SetWide(290); lbl:SetFont("PS_Heading2"); lbl:SetTextColor(C.gold)
            lbl:SetText("РЫНОК ИГРОКОВ (" .. #mkt .. " лотов)")

            local bSell = MakeNeonBtn(top, "+ ВЫСТАВИТЬ ТОВАР (" .. myCount .. "/3)", myCount >= 3 and C.muted or C.green, function()
                if myCount >= 3 then
                    chat.AddText(C.red, "[Рынок] ", C.txt, "Ты достиг лимита: максимум 3 активных товара одновременно!")
                    return
                end
                local owned = lp:PS_GetItems() or {}
                local m = DermaMenu()
                local any = false
                for item_id, _ in pairs(owned) do
                    local it = PS.Items[item_id]
                    if it then
                        any = true
                        m:AddOption(it.Name .. " (" .. tostring(it.Category) .. ")", function()
                            Derma_StringRequest("Выставить на Рынок", "Укажи цену (в поинтах) за «" .. it.Name .. "»:", tostring(math.max(100, it.Price or 1000)), function(s)
                                local v = tonumber(s)
                                if v and v >= 1 then
                                    PS.IronCore.SendMarketAction({ act = "list_item", item_id = item_id, price = math.floor(v) })
                                end
                            end)
                        end)
                    end
                end
                if not any then m:AddOption("В инвентаре нет предметов для продажи", function() end) end
                m:Open()
            end)
            bSell:Dock(RIGHT); bSell:SetWide(240)

            if #mkt == 0 then
                local emp = vgui.Create("DLabel", listScroll)
                emp:Dock(TOP); emp:SetTall(76); emp:SetFont("PS_Heading3"); emp:SetTextColor(C.muted); emp:SetContentAlignment(5)
                emp:SetText("На рынке пока пусто. Нажми «+ ВЫСТАВИТЬ ТОВАР», чтобы продать предмет другим игрокам!")
                return
            end

            for i = 1, #mkt do
                local lot = mkt[i]
                local it = PS.Items[lot.item_id]
                if it then
                    local desc = PS.IronCore.GetItemDescription(it)
                    local isMine = (lot.seller_sid == mySid)
                    local row = vgui.Create("DPanel", listScroll)
                    row:Dock(TOP); row:SetTall(78); row:DockMargin(0, 0, 6, 8)
                    row.Paint = function(_, w, h)
                        draw.RoundedBox(8, 0, 0, w, h, C.card)
                        surface.SetDrawColor(isMine and C.purple or C.gold); surface.DrawRect(0, 0, 4, h)
                        draw.SimpleText(it.Name .. "  [" .. tostring(it.Category) .. "]", "PS_Heading3", 74, 16, C.txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        draw.SimpleText(string.sub(desc, 1, 78), "PS_Default", 74, 38, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        draw.SimpleText("Продавец: " .. tostring(lot.seller_nick) .. "   |   Цена: " .. PS.IronCore.FormatPoints(lot.price), "PS_DefaultBold", 74, 60, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    end

                    if it.Model then
                        CreateSmartThumb(row, it, 60, 8, 9)
                    end

                    if isMine or isSA then
                        local bCan = MakeNeonBtn(row, "СНЯТЬ ЛОТ", C.red, function()
                            PS.IronCore.SendMarketAction({ act = "cancel_listing", lot_id = lot.id })
                        end)
                        bCan:Dock(RIGHT); bCan:SetWide(112); bCan:DockMargin(6, 18, 10, 18)
                    end

                    if not isMine then
                        local bBuy = MakeNeonBtn(row, "КУПИТЬ", C.green, function()
                            Derma_Query("Купить «" .. it.Name .. "» у " .. tostring(lot.seller_nick) .. " за " .. PS.IronCore.FormatPoints(lot.price) .. "?",
                                "Покупка на Рынке", "Да, купить", function()
                                    PS.IronCore.SendMarketAction({ act = "buy_listing", lot_id = lot.id })
                                end, "Отмена")
                        end)
                        bBuy:Dock(RIGHT); bBuy:SetWide(108); bBuy:DockMargin(6, 18, 10, 18)
                    end
                end
            end
        end

        hook.Add("PSIron_MarketUpdated", p, RebuildMarket)
        RebuildMarket()
    end
    self.OpenMarket = OpenMarketTab

    -- КРАСИВАЯ ВКЛАДКА АДМИНА + SUPERADMIN УПРАВЛЕНИЕ ЦЕНАМИ И ПРОДАЖЕЙ
    local function OpenAdminTab()
        ClearSpecial()
        local p = vgui.Create("DPanel", container)
        activeSpecialPanel = p
        p:Dock(FILL); p:SetZPos(200); p:DockPadding(10, 10, 10, 10)
        p.Paint = function(_, w, h) draw.RoundedBox(10, 0, 0, w, h, C.side) end

        local subNav = vgui.Create("DPanel", p); subNav:Dock(TOP); subNav:SetTall(36); subNav:DockMargin(0, 0, 0, 8); subNav.Paint = function() end
        local subBody = vgui.Create("DPanel", p); subBody:Dock(FILL); subBody.Paint = function() end

        -- ПОДКЛАДКА 1: КРАСИВЫЕ КАРТОЧКИ ИГРОКОВ С АВАТАРКАМИ, РАНГОМ, БАЛАНСОМ И КНОПКАМИ
        local function ShowPlayersAdmin()
            subBody:Clear()
            local pSearch = vgui.Create("DTextEntry", subBody)
            pSearch:Dock(TOP); pSearch:SetTall(30); pSearch:DockMargin(0, 0, 0, 8); pSearch:SetFont("PS_Default")
            pSearch:SetPlaceholderText("Поиск игрока по нику или SteamID...")
            StyleNeonInput(pSearch, C.cyan)

            local sc = vgui.Create("DScrollPanel", subBody); sc:Dock(FILL)

            local function RebuildPlayers(filter)
                if not IsValid(sc) then return end
                sc:Clear()
                local q = string.lower(string.Trim(filter or ""))
                local plys = player.GetAll()
                table.sort(plys, function(a, b) return tostring(a:Nick()) < tostring(b:Nick()) end)

                for i = 1, #plys do
                    local pl = plys[i]
                    if IsValid(pl) then
                        local nick = pl:Nick()
                        local sid  = pl:SteamID()
                        if q == "" or string.find(string.lower(nick), q, 1, true) or string.find(string.lower(sid), q, 1, true) then
                            local grp = string.upper(tostring(pl:GetUserGroup() or "user"))
                            local grpCol = (grp == "SUPERADMIN") and C.red or ((grp == "ADMIN") and C.gold or ((grp == "VIP") and C.purple or C.cyan))
                            local card = vgui.Create("DPanel", sc)
                            card:Dock(TOP); card:SetTall(72); card:DockMargin(0, 0, 6, 6)
                            card.Paint = function(_, w, h)
                                draw.RoundedBox(8, 0, 0, w, h, C.card)
                                surface.SetDrawColor(grpCol); surface.DrawRect(0, 0, 4, h)
                                if IsValid(pl) then
                                    draw.SimpleText(pl:Nick() .. "   [" .. grp .. "]", "PS_Heading3", 68, 18, C.txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                                    draw.SimpleText(sid, "PS_ItemText", 68, 37, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                                    draw.SimpleText(PS.IronCore.FormatPoints(pl:PS_GetPoints()) .. "   |   Предметов: " .. tostring(table.Count(pl:PS_GetItems())), "PS_DefaultBold", 68, 55, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                                end
                            end

                            local av = vgui.Create("AvatarImage", card)
                            av:SetPlayer(pl, 64); av:SetSize(52, 52); av:SetPos(10, 10)

                            local btnBox = vgui.Create("DPanel", card)
                            btnBox:Dock(RIGHT); btnBox:SetWide(264); btnBox:DockMargin(4, 8, 8, 8); btnBox.Paint = function() end

                            local rTop = vgui.Create("DPanel", btnBox); rTop:Dock(TOP); rTop:SetTall(25); rTop:DockMargin(0, 0, 0, 6); rTop.Paint = function() end
                            local rBot = vgui.Create("DPanel", btnBox); rBot:Dock(TOP); rBot:SetTall(25); rBot.Paint = function() end

                            local bGiveP = MakeNeonBtn(rTop, "+ ПОИНТЫ", C.green, function()
                                if not IsValid(pl) then return end
                                Derma_StringRequest("Выдать поинтов", "Сколько выдать " .. pl:Nick() .. ":", "1000", function(s)
                                    local v = tonumber(s); if v and v > 0 and IsValid(pl) then
                                        net.Start("PS_GivePoints"); net.WriteEntity(pl); net.WriteInt(math.floor(v), 32); net.SendToServer()
                                    end
                                end)
                            end)
                            bGiveP:Dock(LEFT); bGiveP:SetWide(84); bGiveP:DockMargin(0, 0, 4, 0)

                            local bTakeP = MakeNeonBtn(rTop, "- ПОИНТЫ", C.red, function()
                                if not IsValid(pl) then return end
                                Derma_StringRequest("Забрать поинтов", "Сколько забрать у " .. pl:Nick() .. ":", "1000", function(s)
                                    local v = tonumber(s); if v and v > 0 and IsValid(pl) then
                                        net.Start("PS_TakePoints"); net.WriteEntity(pl); net.WriteInt(math.floor(v), 32); net.SendToServer()
                                    end
                                end)
                            end)
                            bTakeP:Dock(LEFT); bTakeP:SetWide(84); bTakeP:DockMargin(0, 0, 4, 0)

                            local bSetP = MakeNeonBtn(rTop, "ЗАДАТЬ", C.gold, function()
                                if not IsValid(pl) then return end
                                Derma_StringRequest("Установить баланс (поинтов)", "Новый баланс для " .. pl:Nick() .. ":", tostring(pl:PS_GetPoints()), function(s)
                                    local v = tonumber(s); if v and v >= 0 and IsValid(pl) then
                                        net.Start("PS_SetPoints"); net.WriteEntity(pl); net.WriteInt(math.floor(v), 32); net.SendToServer()
                                    end
                                end)
                            end)
                            bSetP:Dock(FILL)

                            local bGiveI = MakeNeonBtn(rBot, "+ ВЫДАТЬ ПРЕДМЕТ", C.cyan, function()
                                if not IsValid(pl) then return end
                                local m = DermaMenu()
                                BuildItemMenu(m, pl, UNOWNED_ITEMS, function(id)
                                    if IsValid(pl) then net.Start("PS_GiveItem"); net.WriteEntity(pl); net.WriteString(id); net.SendToServer() end
                                end)
                                m:Open()
                            end)
                            bGiveI:Dock(LEFT); bGiveI:SetWide(132); bGiveI:DockMargin(0, 0, 4, 0)

                            local bTakeI = MakeNeonBtn(rBot, "- ЗАБРАТЬ ПРЕДМЕТ", C.purple, function()
                                if not IsValid(pl) then return end
                                local m = DermaMenu()
                                BuildItemMenu(m, pl, OWNED_ITEMS, function(id)
                                    if IsValid(pl) then net.Start("PS_TakeItem"); net.WriteEntity(pl); net.WriteString(id); net.SendToServer() end
                                end)
                                m:Open()
                            end)
                            bTakeI:Dock(FILL)
                        end
                    end
                end
            end

            pSearch.OnChange = function() RebuildPlayers(pSearch:GetValue()) end
            RebuildPlayers("")
        end

        -- ПОДКЛАДКА 2: УПРАВЛЕНИЕ ЦЕНАМИ, СКРЫТИЕМ И МОДУЛЬНЫМ ИМПОРТОМ ПАКОВ (НЕ СКИПАЕТ В НАЧАЛО!)
        local function ShowShopManager()
            subBody:Clear()
            -- Строка 1: Модульный импорт любого нового пака аксессуаров из addons/
            local top1 = vgui.Create("DPanel", subBody); top1:Dock(TOP); top1:SetTall(32); top1:DockMargin(0, 0, 0, 6); top1.Paint = function() end
            local eDir = vgui.Create("DTextEntry", top1); eDir:Dock(FILL); eDir:DockMargin(0, 0, 6, 0); eDir:SetFont("PS_Default")
            eDir:SetPlaceholderText("Папка нового пака в models/ (пусто = авто-скан GTA V)"); StyleNeonInput(eDir, C.purple)
            local bImp = MakeNeonBtn(top1, "ИМПОРТ ПАКА (МОДУЛЬ)", C.purple, function()
                PS.IronCore.SendAdminAction({ act = "import_gta", dir = eDir:GetValue() })
            end)
            bImp:Dock(RIGHT); bImp:SetWide(190)

            -- Строка 2: Массовая установка цены ДЛЯ ЛЮБОЙ КАТЕГОРИИ
            local top2 = vgui.Create("DPanel", subBody); top2:Dock(TOP); top2:SetTall(32); top2:DockMargin(0, 0, 0, 6); top2.Paint = function() end
            local bulkCat = vgui.Create("DComboBox", top2); bulkCat:Dock(LEFT); bulkCat:SetWide(185); bulkCat:DockMargin(0, 0, 6, 0)
            bulkCat:SetValue(PS.IronCore.GTACategoryName)
            bulkCat:AddChoice("Все категории")
            for _, cat in pairs(PS.Categories) do bulkCat:AddChoice(cat.Name) end

            local eBulk = vgui.Create("DTextEntry", top2); eBulk:Dock(LEFT); eBulk:SetWide(105); eBulk:DockMargin(0, 0, 6, 0); eBulk:SetFont("PS_Default")
            eBulk:SetText("50000"); eBulk:SetNumeric(true); StyleNeonInput(eBulk, C.gold)

            local bBulk = MakeNeonBtn(top2, "ЗАДАТЬ ЦЕНУ КАТЕГОРИИ", C.gold, function()
                local pr = tonumber(eBulk:GetValue())
                local selC = bulkCat:GetValue() or PS.IronCore.GTACategoryName
                if not pr or pr < 0 then
                    chat.AddText(C.red, "[PointShop] ", C.txt, "Введи корректную цену (число >= 0)!")
                    return
                end
                Derma_Query("Установить цену " .. PS.IronCore.FormatPoints(pr) .. " для ВСЕХ предметов категории «" .. selC .. "»?",
                    "Массовая смена цены", "Да, применить", function()
                        PS.IronCore.SendAdminAction({ act = "bulk_category_price", category = selC, price = math.floor(pr) })
                    end, "Отмена")
            end)
            bBulk:Dock(FILL)

            -- Строка 3: Поиск и фильтр списка
            local fRow = vgui.Create("DPanel", subBody); fRow:Dock(TOP); fRow:SetTall(30); fRow:DockMargin(0, 0, 0, 8); fRow.Paint = function() end
            local fSearch = vgui.Create("DTextEntry", fRow); fSearch:Dock(FILL); fSearch:DockMargin(0, 0, 6, 0); fSearch:SetFont("PS_Default")
            fSearch:SetPlaceholderText("Поиск предмета для смены цены..."); StyleNeonInput(fSearch, C.cyan)

            local fCat = vgui.Create("DComboBox", fRow); fCat:Dock(RIGHT); fCat:SetWide(185)
            fCat:SetValue("Все категории"); fCat:AddChoice("Все категории")
            for _, cat in pairs(PS.Categories) do fCat:AddChoice(cat.Name) end

            local sc = vgui.Create("DScrollPanel", subBody); sc:Dock(FILL)

            local function RebuildItems(keepScroll)
                if not IsValid(sc) then return end
                local vbar = sc:GetVBar()
                local savedScroll = (keepScroll and IsValid(vbar)) and vbar:GetScroll() or 0
                sc:Clear()
                local q = string.lower(string.Trim(fSearch:GetValue() or ""))
                local selCat = fCat:GetValue() or "Все категории"
                local all = {}
                for _, it in pairs(PS.Items) do
                    if (selCat == "Все категории" or it.Category == selCat) then
                        if q == "" or string.find(string.lower(tostring(it.Name or "")), q, 1, true) then
                            all[#all + 1] = it
                        end
                    end
                end
                table.sort(all, function(a, b) return tostring(a.Category) .. tostring(a.Name) < tostring(b.Category) .. tostring(b.Name) end)

                for i = 1, #all do
                    local it = all[i]
                    local pr = tonumber(it.Price) or 0
                    local row = vgui.Create("DPanel", sc); row:Dock(TOP); row:SetTall(48); row:DockMargin(0, 0, 6, 4)
                    row.Paint = function(_, w, h)
                        draw.RoundedBox(8, 0, 0, w, h, C.card)
                        local barC = it.IronDisabled and C.red or (pr <= 0 and C.purple or C.gold)
                        surface.SetDrawColor(barC); surface.DrawRect(0, 0, 3, h)
                        local tag = it.IronDisabled and " [СКРЫТ]" or (pr <= 0 and " [ТОЛЬКО ВЫДАЧА]" or "")
                        draw.SimpleText(it.Name .. "  (" .. tostring(it.Category) .. ")" .. tag, "PS_DefaultBold", 52, 16, it.IronDisabled and C.red or C.txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        local prTxt = (pr <= 0) and "Цена: 0 (Выдача SuperAdmin)" or ("Цена: " .. PS.IronCore.FormatPoints(pr))
                        draw.SimpleText(prTxt, "PS_Default", 52, 34, pr <= 0 and C.purple or C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    end
                    if it.Model then
                        CreateSmartThumb(row, it, 38, 8, 5)
                    end
                    local bTog = MakeNeonBtn(row, it.IronDisabled and "ВЕРНУТЬ" or "СКРЫТЬ", it.IronDisabled and C.green or C.red, function()
                        PS.IronCore.SendAdminAction({ act = "toggle_disabled", id = it.ID })
                    end)
                    bTog:Dock(RIGHT); bTog:SetWide(82); bTog:DockMargin(4, 9, 8, 9)

                    local bPr = MakeNeonBtn(row, "ЦЕНА", C.gold, function()
                        Derma_StringRequest("Новая цена", "Цена для «" .. it.Name .. "» (0 = только выдача SuperAdmin):", tostring(pr), function(s)
                            local v = tonumber(s); if v and v >= 0 then PS.IronCore.SendAdminAction({ act = "set_price", id = it.ID, price = math.floor(v) }) end
                        end)
                    end)
                    bPr:Dock(RIGHT); bPr:SetWide(68); bPr:DockMargin(4, 9, 0, 9)
                end

                if keepScroll and savedScroll > 0 then
                    timer.Simple(0.03, function()
                        if IsValid(sc) and IsValid(sc:GetVBar()) then
                            sc:GetVBar():SetScroll(savedScroll)
                        end
                    end)
                end
            end

            fSearch.OnChange = function() RebuildItems(false) end
            fCat.OnSelect = function() RebuildItems(false) end
            -- Обновляем цены на месте БЕЗ сброса скролла и вкладки!
            hook.Add("PSIron_StateUpdated", sc, function() RebuildItems(true) end)
            RebuildItems(false)
        end

        local bP = MakeNeonBtn(subNav, "ИГРОКИ И ПОИНТЫ", C.cyan, ShowPlayersAdmin)
        bP:Dock(LEFT); bP:SetWide(200); bP:DockMargin(0, 0, 8, 0)
        if isSA then
            local bM = MakeNeonBtn(subNav, "ЦЕНЫ / СКРЫТИЕ / GTA V", C.gold, ShowShopManager)
            bM:Dock(LEFT); bM:SetWide(240)
        end
        ShowPlayersAdmin()
    end

    -- БОЛЬШАЯ ЯРКАЯ ВЫДЕЛЕННАЯ КНОПКА «РЫНОК ИГРОКОВ» НАВЕРХУ ЛЕВОЙ ПАНЕЛИ!
    local bMkt = vgui.Create("DButton", SidePanel)
    bMkt:Dock(TOP); bMkt:SetTall(50); bMkt:DockMargin(6, 6, 6, 8); bMkt:SetText(""); bMkt:SetCursor("hand")
    bMkt.Paint = function(s, w, h)
        draw.RoundedBox(10, 0, 0, w, h, s:IsHovered() and C.goldBgH or C.goldBg)
        surface.SetDrawColor(C.gold)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
        local cnt = (PS.IronCore and istable(PS.IronCore.Market)) and #PS.IronCore.Market or 0
        draw.SimpleText("РЫНОК ИГРОКОВ", "PS_Heading2", w * 0.5, 18, C.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Лотов сейчас: " .. tostring(cnt) .. "  |  Торгуй с игроками!", "PS_ItemText", w * 0.5, 36, C.txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    bMkt.DoClick = function() surface.PlaySound("UI/buttonclick.wav"); OpenMarketTab() end

    -- Кнопки Админки и Инвентаря внизу левой панели
    if (PS.Config.AdminCanAccessAdminTab and lp:IsAdmin()) or (PS.Config.SuperAdminCanAccessAdminTab and lp:IsSuperAdmin()) then
        local bAdm = MakeNeonBtn(SidePanel, "АДМИН И ЦЕНЫ", C.red, OpenAdminTab)
        bAdm:Dock(BOTTOM); bAdm:SetTall(36); bAdm:DockMargin(6, 0, 6, 4)
    end

    local bInv = MakeNeonBtn(SidePanel, "МОЙ ИНВЕНТАРЬ", C.cyan, OpenInventoryTab)
    bInv:Dock(BOTTOM); bInv:SetTall(36); bInv:DockMargin(6, 4, 6, 4)

    -- СПИСОК КАТЕГОРИЙ СЛЕВА
    local catScroll = vgui.Create("DScrollPanel", SidePanel)
    catScroll:Dock(FILL); catScroll:DockMargin(6, 0, 6, 4)

    local categories = {}
    for _, cat in pairs(PS.Categories) do categories[#categories + 1] = cat end
    table.sort(categories, function(a, b)
        if a.Order == b.Order then return a.Name < b.Name else return a.Order < b.Order end
    end)

    local allItems = {}
    local function RebuildShopItemList()
        allItems = {}
        for _, item in pairs(PS.Items) do
            -- Скрытые предметы ПОЛНОСТЬЮ исчезают из витрины магазина для ВСЕХ!
            -- Вернуть их в продажу SuperAdmin всегда может во вкладке «АДМИН И ЦЕНЫ -> ЦЕНЫ / СКРЫТИЕ».
            if not item.IronDisabled then
                allItems[#allItems + 1] = item
            end
        end
        table.sort(allItems, function(a, b) return tostring(a.Name) < tostring(b.Name) end)
    end
    RebuildShopItemList()

    local catTabs = {}
    local activeCatName = nil

    local function PopulateCategory(tabPanel, catName, filterText)
        tabPanel:Clear()
        local sc = vgui.Create("DScrollPanel", tabPanel); sc:Dock(FILL); sc:DockMargin(8, 8, 8, 8)
        local lay = vgui.Create("DIconLayout", sc); lay:Dock(FILL); lay:SetSpaceX(8); lay:SetSpaceY(8)
        local q = string.lower(string.Trim(filterText or ""))
        for i = 1, #allItems do
            local it = allItems[i]
            if it.Category == catName then
                if q == "" or string.find(string.lower(tostring(it.Name or "")), q, 1, true) then
                    local card = vgui.Create("DPointShopItem")
                    card:SetData(it); card:SetSize(124, 124)
                    lay:Add(card)
                end
            end
        end
    end

    local function SelectCategory(catName)
        ClearSpecial()
        activeCatName = catName
        for name, pnl in pairs(catTabs) do
            local isAct = (name == catName)
            pnl:SetVisible(isAct)
            if isAct then PopulateCategory(pnl, name, searchBar:GetValue()) end
        end
    end

    searchBar.OnChange = function()
        if activeCatName and IsValid(catTabs[activeCatName]) then
            PopulateCategory(catTabs[activeCatName], activeCatName, searchBar:GetValue())
        end
    end

    -- Мгновенно скрываем/показываем предметы и обновляем цены в открытой категории при изменении!
    hook.Add("PSIron_StateUpdated", self, function()
        RebuildShopItemList()
        if activeCatName and IsValid(catTabs[activeCatName]) and not IsValid(activeSpecialPanel) then
            PopulateCategory(catTabs[activeCatName], activeCatName, searchBar:GetValue())
        end
    end)

    for _, CATEGORY in ipairs(categories) do
        if CATEGORY.AllowedUserGroups and #CATEGORY.AllowedUserGroups > 0 then
            if not table.HasValue(CATEGORY.AllowedUserGroups, lp:PS_GetUsergroup()) then continue end
        end
        if CATEGORY.CanPlayerSee and not CATEGORY:CanPlayerSee(lp) then continue end

        local tabPanel = vgui.Create("DPanel", container)
        tabPanel:Dock(FILL); tabPanel:SetVisible(false); tabPanel.Paint = function() end
        catTabs[CATEGORY.Name] = tabPanel

        local b = vgui.Create("DButton", catScroll)
        b:Dock(TOP); b:SetTall(40); b:DockMargin(0, 0, 2, 4); b:SetText(""); b:SetCursor("hand")
        b.Paint = function(s, w, h)
            local act = (activeCatName == CATEGORY.Name and not IsValid(activeSpecialPanel))
            draw.RoundedBox(8, 0, 0, w, h, act and C.cardH or (s:IsHovered() and C.cardH or C.card))
            if act then surface.SetDrawColor(C.cyan); surface.DrawRect(0, 0, 4, h) end
            draw.SimpleText(CATEGORY.Name, "PS_ButtonText1", 14, h * 0.5, act and C.cyan or C.txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            surface.PlaySound("UI/buttonclick.wav")
            SelectCategory(CATEGORY.Name)
        end

        if not activeCatName then SelectCategory(CATEGORY.Name) end
    end
end

function PANEL:Paint(w, h)
    Derma_DrawBackgroundBlur(self)
    draw.RoundedBox(14, 0, 0, w, h, C.bg)
    draw.RoundedBoxEx(14, 0, 0, w, 58, C.hdr, true, true, false, false)
    surface.SetDrawColor(C.cyan); surface.DrawRect(0, 56, w, 2)
    surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)
    local shopTitle = (PS.IronCore and PS.IronCore.GetShopName) and PS.IronCore.GetShopName() or "DedShop"
    local title = (PS.Config.CommunityName and PS.Config.CommunityName ~= "") and (PS.Config.CommunityName .. "  |  " .. string.upper(shopTitle) .. " V7.5") or (string.upper(shopTitle) .. " V7.5")
    draw.SimpleText(title, "PS_MainCommunityHeading", 18, 29, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

vgui.Register("DPointShopMenu", PANEL)
