-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_22_opros_poll.lua
-- ============================================================================
-- IRONCLAD NEON СИСТЕМА ОПРОСОВ (!опрос / !ответ)
-- 0 эмодзи-квадратиков, 0 GC в Paint, полная валидация, авто-перенос текста
-- ============================================================================
AddCSLuaFile()

local adminGroups = { ["superadmin"] = true, ["admin"] = true, ["operator"] = true }
local function CanCreateOpros(ply)
    if not IsValid(ply) then return false end
    return adminGroups[string.lower(ply:GetUserGroup() or "")] or ply:IsSuperAdmin() or ply:GetNWBool("OprosAccess", false)
end

if SERVER then
    util.AddNetworkString("OpenOprosCreator")
    util.AddNetworkString("StartOprosClient")
    util.AddNetworkString("SubmitOprosVote")
    util.AddNetworkString("ShowOprosReport")
    util.AddNetworkString("OpenOprosHistory")
    util.AddNetworkString("DeleteOprosHistory")

    local ActiveOpros = nil
    local VotedPlayers = {}
    local historyFile = "opros_history.json"
    local OprosHistory = file.Exists(historyFile, "DATA") and (util.JSONToTable(file.Read(historyFile, "DATA") or "") or {}) or {}

    local function SaveHistory()
        file.Write(historyFile, util.TableToJSON(OprosHistory, true))
    end

    hook.Add("PlayerSay", "OprosCommands", function(ply, text)
        if not IsValid(ply) then return end
        local txt = string.lower(string.Trim(text or ""))
        if txt == "!опрос" then
            if not CanCreateOpros(ply) then return "" end
            if ActiveOpros then ply:ChatPrint("[Опрос] Опрос уже запущен!") return "" end
            net.Start("OpenOprosCreator") net.Send(ply) return ""
        elseif txt == "!ответ" then
            if not ply:IsSuperAdmin() then return "" end
            net.Start("OpenOprosHistory") net.WriteTable(OprosHistory) net.Send(ply) return ""
        end
    end)

    net.Receive("DeleteOprosHistory", function(_, ply)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        local idx = net.ReadUInt(32)
        if OprosHistory[idx] then
            table.remove(OprosHistory, idx)
            SaveHistory()
            ply:ChatPrint("[Опрос] Запись опроса удалена.")
            net.Start("OpenOprosHistory") net.WriteTable(OprosHistory) net.Send(ply)
        end
    end)

    net.Receive("StartOprosClient", function(_, ply)
        if not IsValid(ply) or not CanCreateOpros(ply) or ActiveOpros then return end
        local q = string.sub(string.Trim(net.ReadString() or ""), 1, 180)
        local m = math.Clamp(net.ReadUInt(32) or 60, 1, 1440)
        local rawOpts = net.ReadTable()
        if q == "" or not istable(rawOpts) then return end

        local opts = {}
        for i = 1, math.min(#rawOpts, 15) do
            local s = string.sub(string.Trim(tostring(rawOpts[i] or "")), 1, 80)
            if s ~= "" then opts[#opts + 1] = s end
        end
        if #opts < 1 then return end

        VotedPlayers = {}
        ActiveOpros = { question = q, options = opts, votes = {}, log = {}, date = os.time() }
        for i = 1, #opts do ActiveOpros.votes[i] = 0 end

        net.Start("StartOprosClient") net.WriteString(q) net.WriteTable(opts) net.Broadcast()
        timer.Create("OprosTimer_Global", m * 60, 1, function()
            if not ActiveOpros then return end
            table.insert(OprosHistory, 1, { question = ActiveOpros.question, date = ActiveOpros.date, log = ActiveOpros.log })
            if #OprosHistory > 40 then table.remove(OprosHistory) end
            SaveHistory()
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) and p:IsSuperAdmin() then
                    net.Start("ShowOprosReport") net.WriteTable(OprosHistory[1]) net.Send(p)
                end
            end
            ActiveOpros = nil
        end)
    end)

    net.Receive("SubmitOprosVote", function(_, ply)
        if not IsValid(ply) or not ActiveOpros then return end
        local sid64 = ply:SteamID64()
        if VotedPlayers[sid64] then return end
        local idx = net.ReadUInt(8)
        local custom = string.sub(string.Trim(net.ReadString() or ""), 1, 250)
        if ActiveOpros.votes[idx] then
            ActiveOpros.votes[idx] = ActiveOpros.votes[idx] + 1
            VotedPlayers[sid64] = true
            local ans = ActiveOpros.options[idx]
            if ans == "Свой вариант" and custom ~= "" then ans = "Свой: " .. custom end
            table.insert(ActiveOpros.log, { n = ply:Nick(), c = ans })
            ply:ChatPrint("[Опрос] Голос учтён!")
        end
    end)
end

if CLIENT then
    surface.CreateFont("OprosTitle", { font = "Roboto", size = 19, weight = 800, extended = true, antialias = true })
    surface.CreateFont("OprosText",  { font = "Roboto", size = 15, weight = 500, extended = true, antialias = true })

    local C_BG   = Color(9, 13, 24, 252)
    local C_HDR  = Color(15, 21, 38, 255)
    local C_CARD = Color(19, 27, 48, 248)
    local C_HOV  = Color(28, 40, 68, 255)
    local C_INP  = Color(11, 16, 28, 255)
    local C_BDR  = Color(48, 66, 108, 200)
    local C_CYAN = Color(0, 218, 255, 255)
    local C_GOLD = Color(255, 198, 48, 255)
    local C_GRN  = Color(42, 232, 138, 255)
    local C_RED  = Color(255, 72, 92, 255)
    local C_TXT  = Color(242, 246, 255, 255)
    local C_MUT  = Color(155, 176, 210, 255)
    local C_DARK = Color(10, 14, 26, 255)

    local function StyleIn(te, acc)
        te:SetTextColor(C_TXT) te:SetCursorColor(acc or C_CYAN)
        te.Paint = function(s, w, h)
            draw.RoundedBox(6, 0, 0, w, h, C_INP)
            surface.SetDrawColor(s:HasFocus() and (acc or C_CYAN) or C_BDR) surface.DrawOutlinedRect(0, 0, w, h, 1)
            s:DrawTextEntryText(C_TXT, acc or C_CYAN, acc or C_CYAN)
        end
    end

    local function MakeBtn(parent, txt, col, fn)
        local b = vgui.Create("DButton", parent)
        b:SetText("") b:SetCursor("hand")
        b.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C_TXT or col)
            draw.SimpleText(txt, "DermaDefaultBold", w * 0.5, h * 0.5, C_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function() surface.PlaySound("UI/buttonclick.wav") if fn then fn() end end
        return b
    end

    local function MakeFrame(w, h, title, acc)
        local f = vgui.Create("DFrame")
        timer.Simple(0.02, function() if IsValid(f) and _G.IronHub_AddBackButton then _G.IronHub_AddBackButton(f) end end)
        f:SetSize(w, h) f:Center() f:MakePopup() f:SetTitle("") f:ShowCloseButton(false)
        f:DockPadding(12, 56, 12, 12)
        f.Paint = function(_, pw, ph)
            draw.RoundedBox(12, 0, 0, pw, ph, C_BG)
            draw.RoundedBoxEx(12, 0, 0, pw, 46, C_HDR, true, true, false, false)
            surface.SetDrawColor(acc) surface.DrawRect(0, 44, pw, 2)
            surface.SetDrawColor(C_BDR) surface.DrawOutlinedRect(0, 0, pw, ph, 1)
            draw.SimpleText(title, "OprosTitle", 14, 23, acc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        local cls = vgui.Create("DButton", f)
        cls:SetSize(30, 26) cls:SetPos(w - 40, 10) cls:SetText("X") cls:SetFont("DermaDefaultBold") cls:SetTextColor(C_TXT) cls:SetCursor("hand")
        cls.Paint = function(s, pw, ph) draw.RoundedBox(6, 0, 0, pw, ph, s:IsHovered() and C_RED or C_CARD) end
        cls.DoClick = function() f:Close() end
        return f
    end

    net.Receive("OpenOprosCreator", function()
        local f = MakeFrame(430, 560, "IRONCLAD | КОНСТРУКТОР ОПРОСА", C_GOLD)
        local qIn = vgui.Create("DTextEntry", f) qIn:Dock(TOP) qIn:SetTall(34) qIn:DockMargin(0, 0, 0, 8) qIn:SetPlaceholderText("Тема опроса...") StyleIn(qIn, C_GOLD)
        local tIn = vgui.Create("DTextEntry", f) tIn:Dock(TOP) tIn:SetTall(30) tIn:DockMargin(0, 0, 0, 10) tIn:SetNumeric(true) tIn:SetText("60") tIn:SetPlaceholderText("Минут (по умолчанию 60)") StyleIn(tIn, C_CYAN)

        local scroll = vgui.Create("DScrollPanel", f) scroll:Dock(FILL) scroll:DockMargin(0, 0, 0, 8)
        local optPanels = {}
        local function AddOpt(val)
            local p = scroll:Add("DPanel") p:Dock(TOP) p:SetTall(34) p:DockMargin(0, 0, 4, 6) p.Paint = function() end
            local t = vgui.Create("DTextEntry", p) t:Dock(FILL) t:SetText(val or "") StyleIn(t, C_CYAN)
            local d = MakeBtn(p, "X", C_RED, function() p:Remove() table.RemoveByValue(optPanels, p) end)
            d:Dock(RIGHT) d:SetWide(32) d:DockMargin(6, 0, 0, 0)
            p.Entry = t table.insert(optPanels, p)
        end
        AddOpt("Да") AddOpt("Нет")

        local bBot = vgui.Create("DPanel", f) bBot:Dock(BOTTOM) bBot:SetTall(86) bBot.Paint = function() end
        local rTop = vgui.Create("DPanel", bBot) rTop:Dock(TOP) rTop:SetTall(34) rTop:DockMargin(0, 0, 0, 8) rTop.Paint = function() end
        local bAdd = MakeBtn(rTop, "+ ВАРИАНТ", C_CYAN, function() AddOpt("") end)
        local bSelf = MakeBtn(rTop, "+ СВОЙ ВАРИАНТ", C_GOLD, function() AddOpt("Свой вариант") end)
        rTop.PerformLayout = function(_, w, h) local bw = math.floor((w - 8) / 2) bAdd:SetPos(0, 0) bAdd:SetSize(bw, h) bSelf:SetPos(bw + 8, 0) bSelf:SetSize(bw, h) end

        local bStart = MakeBtn(bBot, "ЗАПУСТИТЬ ОПРОС", C_GRN, function()
            local opts = {}
            for _, p in ipairs(optPanels) do
                if IsValid(p) and IsValid(p.Entry) then
                    local s = string.Trim(p.Entry:GetText() or "")
                    if s ~= "" then table.insert(opts, s) end
                end
            end
            if string.Trim(qIn:GetText() or "") == "" or #opts < 1 then return end
            net.Start("StartOprosClient")
                net.WriteString(qIn:GetText())
                net.WriteUInt(tonumber(tIn:GetText()) or 60, 32)
                net.WriteTable(opts)
            net.SendToServer()
            f:Close()
        end)
        bStart:Dock(FILL)
    end)

    net.Receive("StartOprosClient", function()
        local q, opts = net.ReadString(), net.ReadTable() or {}
        local wh = math.Clamp(160 + (#opts * 40), 220, ScrH() * 0.78)
        local pf = MakeFrame(390, wh, "IRONCLAD | ГОЛОСОВАНИЕ", C_GRN)

        local qL = vgui.Create("DLabel", pf)
        qL:SetText(q) qL:SetFont("OprosTitle") qL:SetTextColor(C_TXT)
        qL:Dock(TOP) qL:SetContentAlignment(5) qL:DockMargin(4, 0, 4, 12) qL:SetAutoStretchVertical(true) qL:SetWrap(true)

        local btnCanv = vgui.Create("DScrollPanel", pf) btnCanv:Dock(FILL)
        local function ShowCustom(index)
            btnCanv:Clear() pf:SetSize(390, 230) pf:Center()
            local te = vgui.Create("DTextEntry", btnCanv)
            te:Dock(TOP) te:SetTall(70) te:DockMargin(8, 6, 8, 10) te:SetMultiline(true) StyleIn(te, C_GRN) te:RequestFocus()
            local sb = MakeBtn(btnCanv, "ОТПРАВИТЬ ОТВЕТ", C_GRN, function()
                if string.Trim(te:GetText() or "") ~= "" then
                    net.Start("SubmitOprosVote") net.WriteUInt(index, 8) net.WriteString(te:GetText()) net.SendToServer()
                end
                pf:Close()
            end)
            sb:Dock(TOP) sb:SetTall(36) sb:DockMargin(8, 0, 8, 0)
        end

        for i, t in ipairs(opts) do
            local b = btnCanv:Add("DButton")
            b:Dock(TOP) b:SetTall(34) b:DockMargin(8, 0, 8, 6) b:SetText("") b:SetCursor("hand")
            b.Paint = function(s, w, h)
                draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C_HOV or C_CARD)
                surface.SetDrawColor(s:IsHovered() and C_GRN or C_BDR) surface.DrawOutlinedRect(0, 0, w, h, 1)
                draw.SimpleText(tostring(t), "OprosText", w * 0.5, h * 0.5, s:IsHovered() and C_GRN or C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                surface.PlaySound("UI/buttonclick.wav")
                if t == "Свой вариант" then ShowCustom(i)
                else net.Start("SubmitOprosVote") net.WriteUInt(i, 8) net.WriteString("") net.SendToServer() pf:Close() end
            end
        end
    end)

    net.Receive("OpenOprosHistory", function()
        local hist = net.ReadTable() or {}
        if IsValid(OprosHistoryFrame) then OprosHistoryFrame:Close() end
        local h = MakeFrame(860, 560, "IRONCLAD | ИСТОРИЯ ОПРОСОВ", C_CYAN)
        OprosHistoryFrame = h

        local leftScr = vgui.Create("DScrollPanel", h) leftScr:Dock(LEFT) leftScr:SetWide(270) leftScr:DockMargin(0, 0, 10, 0)
        local right = vgui.Create("DPanel", h) right:Dock(FILL) right.Paint = function() end
        local aScroll = vgui.Create("DScrollPanel", right) aScroll:Dock(FILL) aScroll:DockMargin(0, 0, 0, 8)
        aScroll.Paint = function(_, w, ph) draw.RoundedBox(8, 0, 0, w, ph, C_CARD) end

        local selected = nil
        local del = MakeBtn(right, "УДАЛИТЬ ВЫБРАННЫЙ ОПРОС", C_RED, function()
            if selected then net.Start("DeleteOprosHistory") net.WriteUInt(selected, 32) net.SendToServer() h:Close() end
        end)
        del:Dock(BOTTOM) del:SetTall(36)

        local function ShowLog(idx)
            selected = idx
            aScroll:Clear()
            local logs = (hist[idx] and hist[idx].log) or {}
            if #logs == 0 then
                local empty = aScroll:Add("DLabel") empty:SetText("Голосов пока нет") empty:SetFont("OprosText") empty:SetTextColor(C_MUT) empty:Dock(TOP) empty:SetTall(40) empty:SetContentAlignment(5)
                return
            end
            for _, v in ipairs(logs) do
                local item = aScroll:Add("DPanel") item:Dock(TOP) item:DockMargin(8, 6, 8, 0) item.Paint = function() end
                local name = vgui.Create("DLabel", item) name:SetText(tostring(v.n) .. ":") name:SetFont("DermaDefaultBold") name:SetTextColor(C_CYAN) name:Dock(TOP) name:SetTall(16)
                local val = vgui.Create("DLabel", item) val:SetText(tostring(v.c)) val:SetFont("OprosText") val:SetTextColor(C_TXT) val:SetWrap(true) val:SetAutoStretchVertical(true) val:Dock(TOP) val:DockMargin(8, 2, 4, 8)
                item.PerformLayout = function(s) s:SizeToChildren(false, true) end
            end
        end

        for i, p in ipairs(hist) do
            local row = leftScr:Add("DButton") row:Dock(TOP) row:SetTall(44) row:DockMargin(0, 0, 4, 5) row:SetText("") row:SetCursor("hand")
            row.Paint = function(s, w, ph)
                local sel = (selected == i)
                draw.RoundedBox(8, 0, 0, w, ph, sel and C_HOV or (s:IsHovered() and C_HOV or C_CARD))
                surface.SetDrawColor(sel and C_CYAN or C_BDR) surface.DrawRect(0, 0, 3, ph)
                draw.SimpleText(os.date("%d.%m %H:%M", tonumber(p.date) or 0), "DermaDefault", 10, 13, C_MUT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(string.sub(tostring(p.question or ""), 1, 30), "DermaDefaultBold", 10, 30, C_TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            row.DoClick = function() ShowLog(i) end
        end
    end)
end

