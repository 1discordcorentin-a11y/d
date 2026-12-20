-- oink.industries
-- lua source: lua/autorun/menutab.lua
-- =========================================
-- MENUON FULL STABLE VERSION (SV + CL)
-- =========================================

local DATA_FILE = "menuon_buttons.json"

-- =========================================
-- ============== SERVER ===================
-- =========================================
if SERVER then
    util.AddNetworkString("MenuOn_SendButtons")
    util.AddNetworkString("MenuOn_UpdateButtons")

    AddCSLuaFile()

    local buttons = {}

    if file.Exists(DATA_FILE, "DATA") then
        buttons = util.JSONToTable(file.Read(DATA_FILE, "DATA")) or {}
    end

    local function SaveButtons()
        file.Write(DATA_FILE, util.TableToJSON(buttons, true))
    end

    local function SendButtons(ply)
        net.Start("MenuOn_SendButtons")
            net.WriteTable(buttons)
        if ply then net.Send(ply) else net.Broadcast() end
    end

    hook.Add("PlayerInitialSpawn", "MenuOn_SendOnJoin", function(ply)
        timer.Simple(1, function()
            if IsValid(ply) then
                SendButtons(ply)
            end
        end)
    end)

    net.Receive("MenuOn_UpdateButtons", function(_, ply)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        buttons = net.ReadTable() or {}
        SaveButtons()
        SendButtons()
    end)

    return
end

-- =========================================
-- ============== CLIENT ===================
-- =========================================

local buttons = {}

surface.CreateFont("MenuOn_Title", {
    font = "Trebuchet MS",
    size = 26,
    weight = 800,
    antialias = true
})

surface.CreateFont("MenuOn_Text", {
    font = "Trebuchet MS",
    size = 18,
    weight = 500,
    antialias = true
})

surface.CreateFont("MenuOn_Category", {
    font = "Trebuchet MS",
    size = 20,
    weight = 700,
    antialias = true
})

local function IsSuperAdmin()
    return IsValid(LocalPlayer()) and LocalPlayer():IsSuperAdmin()
end

net.Receive("MenuOn_SendButtons", function()
    buttons = net.ReadTable() or {}
end)

local function ExecuteAction(cmd)
    if not cmd or cmd == "" then return end
    cmd = string.Trim(cmd)

    if string.StartWith(cmd, "http://") or string.StartWith(cmd, "https://") then
        gui.OpenURL(cmd)
        return
    end

    RunConsoleCommand(unpack(string.Explode(" ", cmd)))
end

-- =========================================
-- CATEGORIES + ROOT BUTTONS
-- =========================================
local function GetCategories()
    local cats = {}
    local rootButtons = {}

    for _, b in ipairs(buttons) do
        if not b.ownerOnly or IsSuperAdmin() then
            local cat = string.Trim(b.category or "")

            if cat == "" then
                table.insert(rootButtons, b)
            else
                local key = string.lower(cat)

                if not cats[key] then
                    cats[key] = { name = cat, list = {} }
                end

                table.insert(cats[key].list, b)
            end
        end
    end

    return cats, rootButtons
end

-- =========================================
-- MAIN MENU
-- =========================================
local function OpenMainMenu()
    if IsValid(MenuOn_Main) then MenuOn_Main:Remove() end

    local cats, rootButtons = GetCategories()

    MenuOn_Main = vgui.Create("DFrame")
    MenuOn_Main:SetSize(560, 360)
    MenuOn_Main:Center()
    MenuOn_Main:SetTitle("")
    MenuOn_Main:MakePopup()
    MenuOn_Main:SetDraggable(false)
    MenuOn_Main:SetSizable(true)
    MenuOn_Main:SetMinWidth(500)
    MenuOn_Main:SetMinHeight(300)

    MenuOn_Main.Paint = function(self, w, h)
        draw.RoundedBox(18, 0, 0, w, h, Color(14,16,22))
        draw.SimpleText("Управление игрой", "MenuOn_Title", 20, 12, Color(120,180,255))
    end

    local scroll = vgui.Create("DScrollPanel", MenuOn_Main)
    scroll:SetPos(20, 60)
    scroll:SetSize(520, 260)

    MenuOn_Main.OnSizeChanged = function(self, w, h)
        scroll:SetSize(w - 40, h - 80)
    end

    local function CreateButton(parent, text, cmd)
        local btn = vgui.Create("DButton", parent)
        btn:SetTall(40)
        btn:Dock(TOP)
        btn:DockMargin(0, 0, 0, 6)
        btn:SetText("")

        btn.Paint = function(self, w, h)
            local col = self:IsHovered() and Color(90,140,255) or Color(50,55,65)
            draw.RoundedBox(10, 0, 0, w, h, col)
            draw.SimpleText(text, "MenuOn_Text", 16, h/2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        btn.DoClick = function()
            ExecuteAction(cmd)
            if IsValid(MenuOn_Main) then MenuOn_Main:Close() end
        end
    end

    local function AutoResizeMenu()
        timer.Simple(0, function()
            if not IsValid(MenuOn_Main) or not IsValid(scroll) then return end

            local contentHeight = 0
            for _, child in ipairs(scroll:GetCanvas():GetChildren()) do
                if IsValid(child) then
                    contentHeight = contentHeight + child:GetTall() + 4
                end
            end

            local maxH = ScrH() * 0.85
            local targetH = math.Clamp(contentHeight + 120, 300, maxH)

            MenuOn_Main:SetTall(targetH)
            scroll:SetTall(targetH - 80)
            MenuOn_Main:Center()
        end)
    end

    -- SORT CATEGORIES
    local keys = {}
    for k in pairs(cats) do table.insert(keys, k) end
    table.sort(keys)

    for _, key in ipairs(keys) do
        local data = cats[key]
        local catName = data.name
        local list = data.list
        local opened = false

        local header = vgui.Create("DButton", scroll)
        header:SetTall(32)
        header:Dock(TOP)
        header:DockMargin(0, 6, 0, 4)
        header:SetText("")

        header.Paint = function(self, w, h)
            local arrow = opened and "▼" or "▶"
            draw.SimpleText(arrow .. "  " .. catName, "MenuOn_Category", 6, h/2, Color(255,200,120), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local container = vgui.Create("DPanel", scroll)
        container:Dock(TOP)
        container.Paint = function() end

        local function Rebuild()
            container:Clear()

            if not opened then
                container:SetTall(0)
                AutoResizeMenu()
                return
            end

            for _, b in ipairs(list) do
                CreateButton(container, b.name, b.cmd)
            end

            container:InvalidateLayout(true)
            container:SizeToChildren(false, true)
            AutoResizeMenu()
        end

        header.DoClick = function()
            opened = not opened
            Rebuild()
        end

        Rebuild()
    end

    -- ROOT BUTTONS (БЕЗ ПАПКИ ВНИЗУ)
    if #rootButtons > 0 then
        local spacer = vgui.Create("DPanel", scroll)
        spacer:SetTall(10)
        spacer:Dock(TOP)
        spacer.Paint = function() end
    end

    for _, b in ipairs(rootButtons) do
        CreateButton(scroll, b.name, b.cmd)
    end

    -- ⚙ КНОПКА РЕДАКТОРА
    if IsSuperAdmin() then
        local edit = vgui.Create("DButton", MenuOn_Main)
        edit:SetSize(140, 34)
        edit:SetPos(MenuOn_Main:GetWide() - 160, 12)
        edit:SetText("⚙ Редактор")

        edit.Paint = function(self, w, h)
            local col = self:IsHovered() and Color(100,160,255) or Color(80,130,255)
            draw.RoundedBox(10, 0, 0, w, h, col)
        end

        edit.DoClick = function()
            OpenEditor()
        end
    end
end

-- =========================================
-- EDITOR
-- =========================================
function OpenEditor()
    if not IsSuperAdmin() then return end
    if IsValid(MenuOn_Editor) then MenuOn_Editor:Remove() end

    MenuOn_Editor = vgui.Create("DFrame")
    MenuOn_Editor:SetSize(640, 480)
    MenuOn_Editor:Center()
    MenuOn_Editor:SetTitle("MENUON • Редактор")
    MenuOn_Editor:MakePopup()

    local list = vgui.Create("DListView", MenuOn_Editor)
    list:SetPos(20, 40)
    list:SetSize(600, 260)
    list:AddColumn("Название")
    list:AddColumn("Команда / ссылка")
    list:AddColumn("Категория")
    list:AddColumn("SuperAdmin Only")

    local function Refresh()
        list:Clear()
        for k,b in ipairs(buttons) do
            list:AddLine(b.name, b.cmd, b.category or "", b.ownerOnly and "Да" or "Нет").id = k
        end
    end
    Refresh()

    local name = vgui.Create("DTextEntry", MenuOn_Editor)
    name:SetPos(20, 320)
    name:SetSize(180, 28)
    name:SetPlaceholderText("Название")

    local cmd = vgui.Create("DTextEntry", MenuOn_Editor)
    cmd:SetPos(210, 320)
    cmd:SetSize(210, 28)
    cmd:SetPlaceholderText("Команда / ссылка")

    local category = vgui.Create("DTextEntry", MenuOn_Editor)
    category:SetPos(430, 320)
    category:SetSize(190, 28)
    category:SetPlaceholderText("Категория (можно пусто)")

    local ownerOnly = vgui.Create("DCheckBoxLabel", MenuOn_Editor)
    ownerOnly:SetPos(20, 355)
    ownerOnly:SetText("Только для SuperAdmin")
    ownerOnly:SizeToContents()

    local add = vgui.Create("DButton", MenuOn_Editor)
    add:SetPos(210, 350)
    add:SetSize(410, 36)
    add:SetText("➕ Добавить")

    add.DoClick = function()
        local data = {
            name = name:GetValue(),
            cmd = cmd:GetValue(),
            category = category:GetValue(),
            ownerOnly = ownerOnly:GetChecked()
        }

        table.insert(buttons, data)

        net.Start("MenuOn_UpdateButtons")
            net.WriteTable(buttons)
        net.SendToServer()

        Refresh()
        OpenMainMenu()
    end

    local del = vgui.Create("DButton", MenuOn_Editor)
    del:SetPos(20, 400)
    del:SetSize(600, 36)
    del:SetText("🗑 Удалить")

    del.DoClick = function()
        local line = list:GetSelectedLine()
        if not line then return end

        table.remove(buttons, list:GetLine(line).id)

        net.Start("MenuOn_UpdateButtons")
            net.WriteTable(buttons)
        net.SendToServer()

        Refresh()
        OpenMainMenu()
    end
end

concommand.Add("menuon", function()
    OpenMainMenu()
end)

-- =========================================
-- VOICE MODE HUD (LIVE, WITHOUT RESTART)
-- =========================================
if CLIENT then
    hook.Add("HUDPaint", "VoiceModeHUD_LIVE", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local isGlobal = ply:GetNWBool("voicemode", true)

        local text = isGlobal and "ГОЛОС: ГЛОБАЛЬНЫЙ" or "ГОЛОС: ЛОКАЛЬНЫЙ"
        local textColor = isGlobal and Color(255, 60, 60) or Color(60, 255, 60)

        surface.SetFont("Trebuchet18")
        local textW, textH = surface.GetTextSize(text)

        local x, y = 15, 15
        local padding = 8

        -- Фон
        draw.RoundedBox(
            6,
            x - padding,
            y - padding,
            textW + padding * 2,
            textH + padding * 2,
            Color(0, 0, 0, 170)
        )

        -- Текст
        draw.SimpleText(
            text,
            "Trebuchet18",
            x,
            y,
            textColor,
            TEXT_ALIGN_LEFT,
            TEXT_ALIGN_TOP,
            Color(0, 0, 0, 220)
        )
    end)
end
