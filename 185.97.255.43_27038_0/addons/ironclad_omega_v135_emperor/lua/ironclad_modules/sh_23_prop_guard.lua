-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_23_prop_guard.lua
-- ============================================================================
-- IRONCLAD NEON PROP GUARD (!блок - ТОЛЬКО SUPERADMIN)
-- 100% сохранение базы propguard_blocks + мгновенное обновление списка!
-- ============================================================================
AddCSLuaFile()

local function IsAllowed(ply)
    return IsValid(ply) and ply:IsSuperAdmin()
end

local function NormalizePath(path)
    if not path or path == "" then return "" end
    return string.lower(string.Trim(tostring(path))):gsub("\\", "/")
end

if SERVER then
    util.AddNetworkString("PropGuard_OpenMenu")
    util.AddNetworkString("PropGuard_Action")
    util.AddNetworkString("PropGuard_Notify")

    sql.Query("CREATE TABLE IF NOT EXISTS propguard_blocks (id INTEGER PRIMARY KEY AUTOINCREMENT, pattern TEXT, type TEXT)")
    local BlockCache = { props = {}, folders = {}, entities = {} }

    local function RefreshCache()
        BlockCache = { props = {}, folders = {}, entities = {} }
        local data = sql.Query("SELECT * FROM propguard_blocks")
        if istable(data) then
            for _, v in ipairs(data) do
                local val = NormalizePath(v.pattern)
                if v.type == "prop" then BlockCache.props[val] = true
                elseif v.type == "entity" then BlockCache.entities[val] = true
                else table.insert(BlockCache.folders, val) end
            end
        end
    end
    hook.Add("Initialize", "PropGuard_LoadCache", RefreshCache)
    RefreshCache()

    local function SendBlockMenu(ply)
        local data = sql.Query("SELECT pattern, type FROM propguard_blocks ORDER BY id DESC") or {}
        net.Start("PropGuard_OpenMenu")
            net.WriteTable(data)
        net.Send(ply)
    end

    hook.Add("PlayerSpawnProp", "PropGuard_Check", function(ply, model)
        if IsAllowed(ply) then return end
        local lowModel = NormalizePath(model)
        if BlockCache.props[lowModel] then ply:ChatPrint("[PropGuard] Этот проп запрещён на сервере!") return false end
        for _, folder in ipairs(BlockCache.folders) do
            if string.find(lowModel, folder, 1, true) then ply:ChatPrint("[PropGuard] Пропы из этой категории запрещены!") return false end
        end
    end)

    hook.Add("PlayerSpawnEffect", "PropGuard_CheckEffect", function(ply, model)
        if IsAllowed(ply) then return end
        local lowModel = NormalizePath(model)
        if BlockCache.props[lowModel] then ply:ChatPrint("[PropGuard] Этот эффект запрещён на сервере!") return false end
        for _, folder in ipairs(BlockCache.folders) do
            if string.find(lowModel, folder, 1, true) then ply:ChatPrint("[PropGuard] Эффекты из этой категории запрещены!") return false end
        end
    end)

    hook.Add("PlayerSpawnSENT", "PropGuard_CheckEntity", function(ply, class)
        if IsAllowed(ply) then return end
        local lowClass = NormalizePath(class)
        if BlockCache.entities[lowClass] then ply:ChatPrint("[PropGuard] Эта энтити запрещена на сервере!") return false end
        for _, folder in ipairs(BlockCache.folders) do
            if string.find(lowClass, folder, 1, true) then ply:ChatPrint("[PropGuard] Энтити из этой категории запрещены!") return false end
        end
    end)

    net.Receive("PropGuard_Action", function(_, ply)
        if not IsAllowed(ply) then return end
        local action = net.ReadString()
        local value  = NormalizePath(net.ReadString())
        local bType  = net.ReadString()
        if value == "" then return end

        if action == "add" then
            local check = sql.Query("SELECT id FROM propguard_blocks WHERE pattern = " .. sql.SQLStr(value))
            if check then
                net.Start("PropGuard_Notify") net.WriteString("Уже есть в базе: " .. value) net.WriteBool(false) net.Send(ply)
                return
            end
            sql.Query("INSERT INTO propguard_blocks (pattern, type) VALUES (" .. sql.SQLStr(value) .. ", " .. sql.SQLStr(bType) .. ")")
            net.Start("PropGuard_Notify") net.WriteString("Заблокировано: " .. value) net.WriteBool(true) net.Send(ply)
        elseif action == "remove" then
            sql.Query("DELETE FROM propguard_blocks WHERE pattern = " .. sql.SQLStr(value))
            net.Start("PropGuard_Notify") net.WriteString("Удалено из блока: " .. value) net.WriteBool(true) net.Send(ply)
        end

        RefreshCache()
        SendBlockMenu(ply)
    end)

    hook.Add("PlayerSay", "PropGuard_ChatCommand", function(ply, text)
        local _lpg = string.lower(string.Trim(text or ""))
        
        if not IsValid(ply) then return end
        local cmd = string.lower(string.Trim(text or ""))
        if cmd == "!pg" or cmd == "/pg" or cmd == "!propguard" or cmd == "/propguard" or cmd == "!блок" or cmd == "/блок" then
            if IsAllowed(ply) then SendBlockMenu(ply) else ply:ChatPrint("[PropGuard] Доступ только для SuperAdmin.") end
            return ""
        end
    end)
end

if CLIENT then
    local C_BG   = Color(9, 13, 24, 252)
    local C_HDR  = Color(15, 21, 38, 255)
    local C_CARD = Color(19, 27, 48, 248)
    local C_INP  = Color(11, 16, 28, 255)
    local C_BDR  = Color(48, 66, 108, 200)
    local C_RED  = Color(255, 72, 92, 255)
    local C_CYAN = Color(0, 218, 255, 255)
    local C_GRN  = Color(42, 232, 138, 255)
    local C_GOLD = Color(255, 198, 48, 255)
    local C_TXT  = Color(242, 246, 255, 255)
    local C_DARK = Color(10, 14, 26, 255)

    net.Receive("PropGuard_Notify", function()
        local msg = net.ReadString()
        local ok = net.ReadBool()
        chat.AddText(C_RED, "[PropGuard] ", ok and C_GRN or C_RED, msg)
        surface.PlaySound(ok and "buttons/button15.wav" or "buttons/button10.wav")
    end)

    local pgFrame = nil
    net.Receive("PropGuard_OpenMenu", function()
        local blockedData = net.ReadTable() or {}
        if IsValid(pgFrame) then pgFrame:Remove() end

        local f = vgui.Create("DFrame")
        timer.Simple(0.02, function() if IsValid(f) and _G.IronHub_AddBackButton then _G.IronHub_AddBackButton(f) end end)
        pgFrame = f
        f:SetSize(720, 620) f:Center() f:MakePopup() f:SetTitle("") f:ShowCloseButton(false)
        f:DockPadding(12, 56, 12, 12)
        f.Paint = function(_, w, h)
            draw.RoundedBox(12, 0, 0, w, h, C_BG)
            draw.RoundedBoxEx(12, 0, 0, w, 46, C_HDR, true, true, false, false)
            surface.SetDrawColor(C_RED) surface.DrawRect(0, 44, w, 2)
            surface.SetDrawColor(C_BDR) surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText("IRONCLAD | PROP GUARD (!блок)", "Trebuchet18", 16, 23, C_RED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local cls = vgui.Create("DButton", f)
        cls:SetSize(30, 26) cls:SetPos(f:GetWide() - 40, 10) cls:SetText("X") cls:SetFont("DermaDefaultBold") cls:SetTextColor(C_TXT) cls:SetCursor("hand")
        cls.Paint = function(s, w, h) draw.RoundedBox(6, 0, 0, w, h, s:IsHovered() and C_RED or C_CARD) end
        cls.DoClick = function() f:Close() end

        -- Верхний блок добавления (чёткие подписи: Проп / Папка / Энтити!)
        local addBox = vgui.Create("DPanel", f) addBox:Dock(TOP) addBox:SetTall(186) addBox:DockMargin(0, 0, 0, 10) addBox.Paint = function() end
        local function AddRow(titleLbl, ph, btnText, typeName, col)
            local wrap = vgui.Create("DPanel", addBox) wrap:Dock(TOP) wrap:SetTall(58) wrap:DockMargin(0, 0, 0, 4) wrap.Paint = function() end
            local lbl = vgui.Create("DLabel", wrap) lbl:Dock(TOP) lbl:SetTall(18) lbl:SetFont("DermaDefaultBold") lbl:SetTextColor(col) lbl:SetText(titleLbl)

            local r = vgui.Create("DPanel", wrap) r:Dock(FILL) r:DockMargin(0, 2, 0, 2) r.Paint = function() end
            local te = vgui.Create("DTextEntry", r) te:Dock(FILL) te:DockMargin(0, 0, 8, 0)
            te:SetTextColor(C_TXT) te:SetCursorColor(col)
            te.Paint = function(s, w, h)
                draw.RoundedBox(6, 0, 0, w, h, C_INP)
                surface.SetDrawColor(s:HasFocus() and col or C_BDR) surface.DrawOutlinedRect(0, 0, w, h, 1)
                if s:GetValue() == "" and not s:HasFocus() then
                    draw.SimpleText(ph, "DermaDefault", 8, h * 0.5, Color(130, 145, 175), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                s:DrawTextEntryText(C_TXT, col, col)
            end
            local b = vgui.Create("DButton", r) b:Dock(RIGHT) b:SetWide(154) b:SetText("") b:SetCursor("hand")
            b.Paint = function(s, w, h)
                draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C_TXT or col)
                draw.SimpleText(btnText, "DermaDefaultBold", w * 0.5, h * 0.5, C_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                local val = string.Trim(te:GetValue() or "")
                if val == "" then return end
                net.Start("PropGuard_Action") net.WriteString("add") net.WriteString(val) net.WriteString(typeName) net.SendToServer()
            end
        end
        AddRow("1. БЛОКИРОВКА ПРОПА (точная модель .mdl):", "Пример: models/props_c17/oildrum001_explosive.mdl", "БЛОК ПРОПА", "prop", C_RED)
        AddRow("2. БЛОКИРОВКА КАТЕГОРИИ / ПАПКИ (часть пути):", "Пример: massive_props или explosive", "БЛОК КАТЕГОРИИ", "folder", C_GOLD)
        AddRow("3. БЛОКИРОВКА ЭНТИТИ (класс entity):", "Пример: sent_ball или gmod_wire_explosive", "БЛОК ЭНТИТИ", "entity", C_CYAN)

        local sc = vgui.Create("DScrollPanel", f) sc:Dock(FILL)
        for _, v in ipairs(blockedData) do
            if v.pattern and v.type then
                local row = sc:Add("DPanel") row:Dock(TOP) row:SetTall(38) row:DockMargin(0, 0, 4, 5)
                local tag = (v.type == "prop") and "ПРОП" or ((v.type == "entity") and "ЭНТИТИ" or "ПАПКА")
                local col = (v.type == "prop") and C_RED or ((v.type == "entity") and C_CYAN or C_GOLD)
                row.Paint = function(_, w, h)
                    draw.RoundedBox(8, 0, 0, w, h, C_CARD)
                    surface.SetDrawColor(col) surface.DrawRect(0, 0, 3, h)
                    draw.SimpleText("[" .. tag .. "]  " .. tostring(v.pattern), "DermaDefaultBold", 12, h * 0.5, C_TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                local bd = vgui.Create("DButton", row) bd:Dock(RIGHT) bd:SetWide(90) bd:DockMargin(4, 5, 6, 5) bd:SetText("") bd:SetCursor("hand")
                bd.Paint = function(s, w, h)
                    draw.RoundedBox(6, 0, 0, w, h, s:IsHovered() and C_TXT or C_RED)
                    draw.SimpleText("УДАЛИТЬ", "DermaDefaultBold", w * 0.5, h * 0.5, C_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                bd.DoClick = function()
                    net.Start("PropGuard_Action") net.WriteString("remove") net.WriteString(v.pattern) net.WriteString("") net.SendToServer()
                end
            end
        end
    end)
end

