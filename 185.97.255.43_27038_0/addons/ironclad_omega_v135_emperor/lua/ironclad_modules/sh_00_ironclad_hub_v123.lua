-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_00_ironclad_hub_v123.lua
AddCSLuaFile()
--[[
================================================================================
  IRONCLAD OMEGA V143 EMPEROR.0 - ULTIMATE MASTER HUB + CUSTOM BIND + ANNOUNCEMENTS
  Сервер: «Дедушка|Песочница» | Часть комплекса Ironclad Omega V143 EMPEROR.0
================================================================================
]]

IronHub = IronHub or {}
IronHub.Version = "123.0 EMPEROR ULTIMATE"

local OWNER_SIDS = { ["STEAM_0:1:381031819"] = true, ["STEAM_0:0:538740715"] = true }
local ADMIN_GRPS = { superadmin = true, ga = true, admin = true, operator = true }

function IronHub.IsDedushka(ply)
    if not IsValid(ply) then return false end
    if OWNER_SIDS[ply:SteamID()] or ply:IsSuperAdmin() then return true end
    return string.lower(tostring(ply:GetUserGroup() or "")) == "superadmin"
end

function IronHub.IsAdmin(ply)
    if not IsValid(ply) then return false end
    if IronHub.IsDedushka(ply) then return true end
    return ADMIN_GRPS[string.lower(tostring(ply:GetUserGroup() or ""))] == true
end

-- ============================================================================
-- 1. ГЛОБАЛЬНЫЙ ФИКС МОДАЛЬНЫХ ОКОН (ПАРОЛИ/ВВОД В КЛАНАХ НЕ ПРЯЧУТСЯ!)
-- ============================================================================
if CLIENT then
    if not _G._Ironclad_OrigStringRequest and isfunction(Derma_StringRequest) then
        _G._Ironclad_OrigStringRequest = Derma_StringRequest
        function Derma_StringRequest(strTitle, strText, strDefaultText, fnEnter, fnCancel, strButtonText, strButtonCancelText)
            local win = _G._Ironclad_OrigStringRequest(strTitle, strText, strDefaultText, fnEnter, fnCancel, strButtonText, strButtonCancelText)
            if IsValid(win) then
                win:SetZPos(32700)
                win:SetDrawOnTop(true)
                win:MakePopup()
                win:MoveToFront()
                win:RequestFocus()
                timer.Simple(0.02, function()
                    if not IsValid(win) then return end
                    win:MoveToFront()
                    win:RequestFocus()
                    for _, child in ipairs(win:GetChildren()) do
                        if IsValid(child) then
                            for _, sub in ipairs(child:GetChildren()) do
                                if IsValid(sub) and sub:GetClassName() == "TextEntry" then sub:RequestFocus() end
                            end
                        end
                    end
                end)
            end
            return win
        end
    end

    if not _G._Ironclad_OrigQuery and isfunction(Derma_Query) then
        _G._Ironclad_OrigQuery = Derma_Query
        function Derma_Query(strText, strTitle, ...)
            local win = _G._Ironclad_OrigQuery(strText, strTitle, ...)
            if IsValid(win) then
                win:SetZPos(32700); win:SetDrawOnTop(true); win:MakePopup(); win:MoveToFront(); win:RequestFocus()
            end
            return win
        end
    end
end

-- ============================================================================
-- 2. СЕРВЕРНАЯ ЧАСТЬ ХАБА (SQLITE КАСТОМНЫЕ КНОПКИ, ОБЪЯВЛЕНИЯ, НАПОМИНАНИЯ)
-- ============================================================================
if SERVER then
    local NET_CH = { "IronHub_OpenState", "IronHub_Action", "IronHub_GlobalBanner", "IronHub_F6Reminder" }
    for i = 1, #NET_CH do util.AddNetworkString(NET_CH[i]) end

    local function SendComp(ch, tbl, target)
        local json = util.TableToJSON(tbl or {})
        if not json then return end
        local comp = util.Compress(json)
        if not comp or #comp > 60000 then return end
        net.Start(ch); net.WriteUInt(#comp, 16); net.WriteData(comp, #comp)
        if target then net.Send(target) else net.Broadcast() end
    end

    local function ReadComp()
        local len = net.ReadUInt(16)
        if not len or len <= 0 or len > 60000 then return nil end
        local raw = net.ReadData(len)
        if not raw then return nil end
        local json = util.Decompress(raw)
        return json and util.JSONToTable(json) or nil
    end

    sql.Query([[
        CREATE TABLE IF NOT EXISTS ironhub_custom_cards (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            descr TEXT NOT NULL DEFAULT '',
            cmd TEXT NOT NULL,
            accent TEXT NOT NULL DEFAULT 'cyan'
        )
    ]])

    IronHub.CustomCards = {}
    local function LoadCards()
        IronHub.CustomCards = sql.Query("SELECT * FROM ironhub_custom_cards") or {}
    end
    LoadCards()

    local function OpenHubFor(ply, tabIdx)
        if not IsValid(ply) then return end
        local isDed = IronHub.IsDedushka(ply)
        SendComp("IronHub_OpenState", {
            openTab     = tabIdx or 1,
            isDedushka  = isDed,
            isAdmin     = IronHub.IsAdmin(ply),
            nick        = ply:Nick(),
            group       = ply:GetUserGroup() or "user",
            online      = #player.GetHumans(),
            maxPlys     = game.MaxPlayers(),
            mapName     = game.GetMap(),
            customCards = IronHub.CustomCards,
            loadedMods  = _G.IRONCLAD_LOADED_MODULES or {},
            dupes       = isDed and (_G.IRONCLAD_FOUND_DUPES or {}) or {},
        }, ply)
    end

    -- Напоминания всему серверу про Главное Меню [F6]
    timer.Create("IronHub_F6ChatReminder", 180, 0, function()
        if #player.GetHumans() == 0 then return end
        net.Start("IronHub_F6Reminder"); net.WriteBool(false); net.Broadcast()
    end)

    timer.Create("IronHub_F6GlobalBanner", 420, 0, function()
        if #player.GetHumans() == 0 then return end
        net.Start("IronHub_F6Reminder"); net.WriteBool(true); net.Broadcast()
    end)

    hook.Add("PlayerInitialSpawn", "IronHub_JoinF6Hint", function(ply)
        timer.Simple(12, function()
            if not IsValid(ply) then return end
            net.Start("IronHub_F6Reminder"); net.WriteBool(true); net.Send(ply)
            if IronHub.IsDedushka(ply) and _G.IRONCLAD_FOUND_DUPES and #_G.IRONCLAD_FOUND_DUPES > 0 then
                ply:ChatPrint("[IRONCLAD V143 EMPEROR] Внимание, Дедушка! Обнаружены старые дубли в lua/autorun (" .. #_G.IRONCLAD_FOUND_DUPES .. " шт.) - посмотри список в F6 -> Пульт Дедушки.")
            end
        end)
    end)

    hook.Add("PlayerSay", "IronHub_ChatOpen", function(ply, text)
        if not IsValid(ply) then return end
        local low = string.lower(string.Trim(text or ""))
        if low == "!меню" or low == "/меню" or low == "!menu" or low == "/menu" or low == "!hub" or low == "!хаб" or low == "!f7" or low == "!f6" then
            OpenHubFor(ply, 1); return ""
        end
    end)

    concommand.Add("ironclad_hub", function(ply, _, args)
        if IsValid(ply) then OpenHubFor(ply, tonumber(args and args[1]) or 1) end
    end)

    net.Receive("IronHub_Action", function(_, ply)
        if not IsValid(ply) then return end
        local d = ReadComp()
        if not istable(d) or not isstring(d.act) then return end
        local act = d.act

        if act == "open" then OpenHubFor(ply, tonumber(d.tab) or 1); return end

        if string.sub(act, 1, 4) == "ded_" then
            if not IronHub.IsDedushka(ply) then return end
            if act == "ded_announce" then
                local title = string.sub(string.Trim(tostring(d.title or "ОБЪЯВЛЕНИЕ ДЕДУШКИ")), 1, 80)
                local msg   = string.sub(string.Trim(tostring(d.msg or "")), 1, 240)
                local acc   = tostring(d.accent or "gold")
                if msg == "" then return end
                SendComp("IronHub_GlobalBanner", { title = title, msg = msg, accent = acc, dur = 8 }, nil)
                return
            elseif act == "ded_add_card" then
                local name = string.sub(string.Trim(tostring(d.name or "")), 1, 32)
                local desc = string.sub(string.Trim(tostring(d.desc or "")), 1, 70)
                local cmd  = string.sub(string.Trim(tostring(d.cmd or "")), 1, 180)
                local acc  = tostring(d.accent or "cyan")
                if name == "" or cmd == "" then return end
                local id = "card_" .. os.time() .. "_" .. math.random(100, 999)
                sql.Query(string.format("REPLACE INTO ironhub_custom_cards (id, name, descr, cmd, accent) VALUES (%s,%s,%s,%s,%s)",
                    sql.SQLStr(id), sql.SQLStr(name), sql.SQLStr(desc), sql.SQLStr(cmd), sql.SQLStr(acc)))
                LoadCards()
                OpenHubFor(ply, 4)
                return
            elseif act == "ded_del_card" then
                local id = string.Trim(tostring(d.id or ""))
                if id ~= "" then
                    sql.Query("DELETE FROM ironhub_custom_cards WHERE id = " .. sql.SQLStr(id))
                    LoadCards()
                    OpenHubFor(ply, 4)
                end
                return
            end
        end
    end)
end

-- ============================================================================
-- 3. КЛИЕНТСКАЯ ЧАСТЬ: ПЛАВАЮЩАЯ КНОПКА [F6] + ИНДИВИДУАЛЬНЫЙ БИНД + ХАБ
-- ============================================================================
if CLIENT then
    IronHub.FontScale = math.Clamp(tonumber(cookie.GetString("ironhub_font_scale", "1.0")) or 1.0, 0.85, 1.35)
    local function MakeHubFont(name, sz, wt)
        local sc = IronHub.FontScale or 1.0
        surface.CreateFont(name, { font = "Roboto", size = math.floor(sz * sc + 0.5), weight = wt or 600, extended = true, antialias = true })
    end
    function IronHub.RebuildFonts(newScale)
        if newScale then
            IronHub.FontScale = math.Clamp(tonumber(newScale) or 1.0, 0.85, 1.35)
            cookie.Set("ironhub_font_scale", tostring(IronHub.FontScale))
        end
        MakeHubFont("IHub_Title",   28, 900)
        MakeHubFont("IHub_Sec",     19, 800)
        MakeHubFont("IHub_Tab",     17, 700)
        MakeHubFont("IHub_CardT",   19, 800)
        MakeHubFont("IHub_CardD",   16, 500)
        MakeHubFont("IHub_Text",    17, 500)
        MakeHubFont("IHub_Btn",     16, 800)
        MakeHubFont("IHub_BannerT", 27, 900)
        MakeHubFont("IHub_BannerS", 18, 600)
        if _G.IronVIPHub and _G.IronVIPHub.RebuildFonts then
            _G.IronVIPHub.RebuildFonts(IronHub.FontScale)
        end
    end
    IronHub.RebuildFonts()

    local C = {
        bg      = Color(8, 12, 22, 248),
        hdr     = Color(14, 19, 34, 255),
        card    = Color(18, 25, 44, 244),
        cardH   = Color(27, 37, 64, 252),
        inp     = Color(11, 16, 28, 255),
        tabBar  = Color(13, 18, 30, 255),
        border  = Color(50, 68, 112, 195),
        text    = Color(240, 245, 255, 255),
        muted   = Color(152, 170, 204, 255),
        white   = Color(255, 255, 255, 255),
        cyan    = Color(0, 218, 255, 255),
        cyanS   = Color(0, 218, 255, 40),
        green   = Color(40, 228, 132, 255),
        gold    = Color(255, 198, 48, 255),
        purple  = Color(188, 102, 255, 255),
        crimson = Color(255, 64, 96, 255),
        floatBg = Color(12, 18, 34, 236),
        floatH  = Color(20, 32, 58, 250),
        bgInput = Color(11, 16, 28, 255),
        header  = Color(14, 19, 34, 255),
        panel   = Color(12, 17, 30, 248),
        red     = Color(255, 64, 96, 255),
        shadow  = Color(0, 0, 0, 65),
    }

    local ACCENTS = { cyan = C.cyan, green = C.green, gold = C.gold, purple = C.purple, crimson = C.crimson }

    local ICO = {
        home   = Material("icon16/house.png", "smooth"),
        sword  = Material("icon16/sport_raquet.png", "smooth"),
        users  = Material("icon16/group.png", "smooth"),
        trophy = Material("icon16/award_star_gold_3.png", "smooth"),
        map    = Material("icon16/map.png", "smooth"),
        star   = Material("icon16/star.png", "smooth"),
        shield = Material("icon16/shield.png", "smooth"),
        eye    = Material("icon16/eye.png", "smooth"),
        fire   = Material("icon16/lightning.png", "smooth"),
        user   = Material("icon16/user_suit.png", "smooth"),
        bin    = Material("icon16/bin.png", "smooth"),
        cog    = Material("icon16/cog.png", "smooth"),
        chat   = Material("icon16/comments.png", "smooth"),
        key    = Material("icon16/key.png", "smooth"),
        add    = Material("icon16/add.png", "smooth"),
        cancel = Material("icon16/cross.png", "smooth"),
    }

    local CL = {
        frame       = nil,
        floatBtn    = nil,
        activeTab   = 1,
        waitingBind = false,
        lastKey     = 0,
        banner      = nil,
        mikaChatLbl = nil,
    }

    local function GetBindKey()
        local k = tonumber(cookie.GetString("IronHub_CustomBindKeyV2", "")) or KEY_F7
        if k <= 0 then k = KEY_F7 end
        return k
    end

    local function GetBindName()
        return string.upper(input.GetKeyName(GetBindKey()) or "F7")
    end

    local function SendAction(tbl)
        local json = util.TableToJSON(tbl or {})
        if not json then return end
        local comp = util.Compress(json)
        if not comp or #comp > 60000 then return end
        net.Start("IronHub_Action"); net.WriteUInt(#comp, 16); net.WriteData(comp, #comp); net.SendToServer()
    end

    local function ReadComp()
        local len = net.ReadUInt(16)
        if not len or len <= 0 or len > 60000 then return nil end
        local raw = net.ReadData(len)
        if not raw then return nil end
        local json = util.Decompress(raw)
        return json and util.JSONToTable(json) or nil
    end

    local function DrawIcon(mat, x, y, sz)
        if not mat then return end
        surface.SetDrawColor(255, 255, 255, 255); surface.SetMaterial(mat); surface.DrawTexturedRect(x, y, sz, sz)
    end

    -- Перетаскиваемая яркая кнопка МЕНЮ [F6] прямо под кнопкой РЕЙТИНГ (справа вверху!)
    
    -- V135.5: Мгновенная синхронизация цветов F7-Хаба с Глобальной Темой Ironclad!
    local function SyncV143HubColors()
        if not (_G.Ironclad and _G.Ironclad.UI and _G.Ironclad.UI.C) then return end
        local T = _G.Ironclad.UI.C
        if T.bg then C.bg = T.bg end
        if T.bg2 then C.panel = T.bg2 end
        if T.card then C.card = T.card end
        if T.header then C.header = T.header end
        if T.accent then C.cyan = T.accent; C.border = Color(T.accent.r, T.accent.g, T.accent.b, 85) end
        if T.accent2 then C.purple = T.accent2 end
        if T.gold then C.gold = T.gold end
        if T.green then C.green = T.green end
        if T.red then C.red = T.red end
        if T.text then C.text = T.text end
        if T.muted then C.muted = T.muted end
    end
    hook.Add("Ironclad_ThemeChanged", "IronHubV143_GlobalThemeSync", SyncV143HubColors)
    timer.Simple(2.5, SyncV143HubColors)

    local function CreateMenuFloatButton()
        if IsValid(CL.floatBtn) then return end
        local bw, bh = 152, 44
        local defX = ScrW() - bw - 18
        local defY = 18 -- главная кнопка МЕНЮ [F7] сверху справа!
        local sx = math.Clamp(tonumber(cookie.GetString("IronHub_BtnX", "")) or defX, 6, math.max(6, ScrW() - bw - 6))
        local sy = math.Clamp(tonumber(cookie.GetString("IronHub_BtnY", "")) or defY, 6, math.max(6, ScrH() - bh - 6))

        local btn = vgui.Create("DButton")
        btn:SetSize(bw, bh); btn:SetPos(sx, sy); btn:SetText(""); btn:SetCursor("hand")
        btn:SetTooltip("Главное Меню Сервера - зажми ЛКМ чтобы перетащить")
        CL.floatBtn = btn

        btn._drag = false; btn._moved = false
        btn.OnMousePressed = function(self, mc)
            if mc ~= MOUSE_LEFT then return end
            self._drag = true; self._moved = false
            local mx, my = gui.MousePos(); local px, py = self:GetPos()
            self._smx, self._smy, self._ox, self._oy = mx, my, mx - px, my - py
            self:MouseCapture(true)
        end
        btn.OnCursorMoved = function(self)
            if not self._drag then return end
            local mx, my = gui.MousePos()
            if not self._moved and (math.abs(mx - self._smx) > 6 or math.abs(my - self._smy) > 6) then self._moved = true end
            if self._moved then
                self:SetPos(math.Clamp(mx - self._ox, 6, ScrW() - self:GetWide() - 6), math.Clamp(my - self._oy, 6, ScrH() - self:GetTall() - 6))
            end
        end
        btn.OnMouseReleased = function(self, mc)
            if mc ~= MOUSE_LEFT then return end
            self._drag = false; self:MouseCapture(false)
            if self._moved then
                local px, py = self:GetPos()
                cookie.Set("IronHub_BtnX", tostring(math.floor(px)))
                cookie.Set("IronHub_BtnY", tostring(math.floor(py)))
            else
                surface.PlaySound("UI/buttonclick.wav")
                SendAction({ act = "open", tab = 1 })
            end
        end
        btn.Paint = function(self, w, h)
            local hov = self:IsHovered() or self._drag
            local pulse = math.floor(175 + math.sin(CurTime() * 4) * 75)
            draw.RoundedBox(11, 0, 0, w, h, hov and C.floatH or C.floatBg)
            draw.RoundedBoxEx(11, 0, h - 3, w, 3, C.cyan, false, false, true, true)
            surface.SetDrawColor(0, 218, 255, hov and 255 or pulse)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            DrawIcon(ICO.shield, 12, math.floor((h - 16) * 0.5) - 1, 16)
            draw.SimpleText("МЕНЮ [" .. GetBindName() .. "]", "IHub_Btn", 36, h * 0.5 - 6, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Главный Хаб", "IHub_CardD", 36, h * 0.5 + 8, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    hook.Add("InitPostEntity", "IronHub_InitFloatBtn", function()
        timer.Simple(3.2, CreateMenuFloatButton)
    end)

    -- Обработка индивидуальной горячей клавиши (по умолчанию F6)
    hook.Add("PlayerButtonDown", "IronHub_CustomHotkey", function(_, btn)
        if CL.waitingBind then
            if btn == KEY_ESCAPE then CL.waitingBind = false; return end
            if btn >= KEY_FIRST and btn <= KEY_LAST then
                cookie.Set("IronHub_CustomBindKeyV2", tostring(btn))
                CL.waitingBind = false
                surface.PlaySound("buttons/button14.wav")
                chat.AddText(C.cyan, "[Ironclad Хаб] ", C.white, "Новая личная клавиша меню: ", C.gold, GetBindName())
                if IsValid(CL.frame) then SendAction({ act = "open", tab = CL.activeTab }) end
            end
            return
        end

        if btn ~= GetBindKey() then return end
        if gui.IsGameUIVisible() or gui.IsConsoleVisible() then return end
        local now = CurTime()
        if now - CL.lastKey < 0.35 then return end
        CL.lastKey = now
        if IsValid(CL.frame) then CL.frame:Close() else SendAction({ act = "open", tab = 1 }) end
    end)

    -- Вспомогательные UI-элементы
    local function NeonBtn(parent, label, col, ico, onClick)
        local b = vgui.Create("DButton", parent)
        b:SetText(""); b:SetCursor("hand")
        local ac = col or C.cyan
        b.Paint = function(self, w, h)
            local hov = self:IsHovered()
            draw.RoundedBox(9, 0, 0, w, h, hov and C.cardH or C.card)
            draw.RoundedBoxEx(9, 0, h - 3, w, 3, ac, false, false, true, true)
            surface.SetDrawColor(hov and ac or C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)
            if ico then
                surface.SetFont("IHub_Tab"); local tw = surface.GetTextSize(label)
                local sx = math.floor((w - (tw + 22)) * 0.5)
                DrawIcon(ico, sx, math.floor((h - 16) * 0.5) - 1, 16)
                draw.SimpleText(label, "IHub_Tab", sx + 22, h * 0.5 - 1, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText(label, "IHub_Tab", w * 0.5, h * 0.5 - 1, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        b.DoClick = function() surface.PlaySound("UI/buttonclick.wav"); if onClick then onClick() end end
        return b
    end

    local function FlexRow(parent, h, gap)
        local r = vgui.Create("DPanel", parent)
        r:Dock(TOP); r:SetTall(h); r:DockMargin(0, 0, 6, 8); r.Paint = function() end
        r._it = {}; r._g = gap or 8
        function r:AddItem(p, w) p:SetParent(self); self._it[#self._it + 1] = { p = p, w = w or 1 }; self:InvalidateLayout(true); return p end
        r.PerformLayout = function(self, w, hh)
            local n = #self._it; if n == 0 then return end
            local tw = 0; for i = 1, n do tw = tw + self._it[i].w end
            local aw = w - self._g * (n - 1); local x = 0
            for i = 1, n do
                local it = self._it[i]
                local iw = (i == n) and (w - x) or math.floor(aw * (it.w / tw))
                if IsValid(it.p) then it.p:SetPos(x, 0); it.p:SetSize(iw, hh) end
                x = x + iw + self._g
            end
        end
        return r
    end

    local function LaunchCommand(rawCmd)
        if rawCmd == "CMD_FSPECTATE_PICKER" then
            local dm = DermaMenu()
            dm:AddOption("[X] Выйти из наблюдения (!spectate)", function()
                if IsValid(CL.frame) then CL.frame:Close() end
                RunConsoleCommand("say", "!spectate")
            end)
            dm:AddSpacer()
            local plys = player.GetAll()
            table.sort(plys, function(a, b) return string.lower(a:Nick()) < string.lower(b:Nick()) end)
            for _, tp in ipairs(plys) do
                if IsValid(tp) and tp ~= LocalPlayer() then
                    dm:AddOption("Следить за: " .. tp:Nick() .. "  [" .. tostring(tp:GetUserGroup() or "user") .. "]", function()
                        if IsValid(CL.frame) then CL.frame:Close() end
                        RunConsoleCommand("say", "!spectate " .. tp:Nick())
                    end)
                end
            end
            dm:Open()
            return
        end
        local cmd = string.Trim(tostring(rawCmd or ""))
        if cmd == "" then return end
        local low = string.lower(cmd)
        if string.sub(low, 1, 4) == "http" then gui.OpenURL(cmd); return end
        if IsValid(CL.frame) then CL.frame:Close() end
        surface.PlaySound("UI/buttonclick.wav")
        timer.Simple(0.06, function()
            if string.sub(cmd, 1, 1) == "!" or string.sub(cmd, 1, 1) == "/" then RunConsoleCommand("say", cmd)
            else RunConsoleCommand(cmd) end
        end)
    end

    local function CreateGrid(scroll, title, col, items)
        local lbl = vgui.Create("DLabel", scroll)
        lbl:Dock(TOP); lbl:SetTall(24); lbl:DockMargin(4, 8, 4, 6); lbl:SetFont("IHub_Sec"); lbl:SetTextColor(col); lbl:SetText(title)

        for i = 1, #items, 3 do
            local row = FlexRow(scroll, 76, 8)
            for j = 0, 2 do
                local it = items[i + j]
                if it then
                    local btn = vgui.Create("DButton", row); btn:SetText(""); btn:SetCursor("hand")
                    local ac, mat = it.col or col, it.ico
                    btn.Paint = function(self, w, h)
                        local hov = self:IsHovered()
                        local _r = (_G.Ironclad and _G.Ironclad.UI and _G.Ironclad.UI.S and _G.Ironclad.UI.S.cardR) or 10
                        draw.RoundedBox(_r, 0, 0, w, h, hov and C.cardH or C.card)
                        draw.RoundedBoxEx(_r, 0, h - 3, w, 3, ac, false, false, true, true)
                        surface.SetDrawColor(hov and ac or C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)
                        if mat then DrawIcon(mat, 12, 14, 18) end
                        draw.SimpleText(it.name, "IHub_CardT", 38, 22, ac, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        draw.SimpleText(it.desc, "IHub_CardD", 12, 50, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    end
                    btn.DoClick = function() LaunchCommand(it.cmd) end
                    row:AddItem(btn, 1)
                else
                    local sp = vgui.Create("DPanel", row); sp.Paint = function() end; row:AddItem(sp, 1)
                end
            end
        end
    end

    -- ------------------------------------------------------------------------
    -- 3.1. Главное Окно Хаба V143 EMPEROR.0 (3 Вкладки: Хаб / Чат с Микой / Пульт Дедушки)
    -- ------------------------------------------------------------------------
    function IronHub.Open(tabIdx)
        SendAction({ act = "open", tab = tonumber(tabIdx) or 1 })
    end
    concommand.Add("ironclad_hub", function(_, _, args)
        IronHub.Open(tonumber(args and args[1]) or 1)
    end)

    local function SectionCard(parent, title, col, ico, h)
        local p = vgui.Create("DPanel", parent)
        p:Dock(TOP); p:SetTall(h or 120); p:DockMargin(0, 0, 6, 10)
        p:DockPadding(14, 42, 14, 12)
        local ac = col or C.cyan
        p.Paint = function(_, w, ph)
            local mode = (_G.Ironclad and _G.Ironclad.Settings and _G.Ironclad.Settings.menu_style) or "neon_glass"
            local rad = (mode == "cyber_sharp" and 2) or (mode == "royal_soft" and 16) or 10
            if mode == "royal_soft" then
                draw.RoundedBox(rad, 2, 3, w, ph, C.shadow)
            end
            draw.RoundedBox(rad, 0, 0, w, ph, C.card)
            draw.RoundedBoxEx(rad, 0, 0, w, 34, C.header or C.hdr, true, true, false, false)
            surface.SetDrawColor(ac.r, ac.g, ac.b, mode == "cyber_sharp" and 220 or 150)
            surface.DrawRect(0, 33, w, mode == "cyber_sharp" and 2 or 1)
            if mode == "cyber_sharp" then
                surface.DrawOutlinedRect(0, 0, w, ph, 1)
            else
                surface.SetDrawColor(C.border)
                surface.DrawOutlinedRect(0, 0, w, ph, 1)
            end
            if ico then DrawIcon(ico, 12, 9, 16) end
            draw.SimpleText(title, "IHub_CardT", ico and 34 or 12, 17, ac, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        return p
    end

    local function OpenHubWindow(st)
        if IsValid(CL.frame) then CL.frame:Remove() end
        CL.activeTab = st.openTab or 1

        local fw = math.Clamp(math.floor(ScrW() * 0.80), 940, 1240)
        local fh = math.Clamp(math.floor(ScrH() * 0.84), 620, 820)

        local f = vgui.Create("DFrame")
        f:SetSize(fw, fh); f:Center(); f:SetTitle(""); f:SetDraggable(true); f:ShowCloseButton(false); f:MakePopup()
        f:DockPadding(14, 78, 14, 14)
        CL.frame = f


        f.Paint = function(self, w, h)
            Derma_DrawBackgroundBlur(self, self.m_fCreateTime)
            draw.RoundedBox(14, 0, 0, w, h, C.bg)
            draw.RoundedBoxEx(14, 0, 0, w, 66, C.hdr, true, true, false, false)
            surface.SetDrawColor(C.cyan); surface.DrawRect(0, 64, w, 2)
            surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)

            DrawIcon(ICO.shield, 18, 17, 24)
            draw.SimpleText("IRONCLAD OMEGA - ГЛАВНЫЙ ХАБ СЕРВЕРА", "IHub_Title", 52, 24, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(string.format("Привет, %s!  |  Онлайн: %d/%d  |  Карта: %s  |  v%s", st.nick or "Игрок", st.online or 1, st.maxPlys or 32, st.mapName or "", IronHub.Version), "IHub_CardD", 52, 47, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local closeX = NeonBtn(f, "X", C.crimson, nil, function() f:Close() end)
        closeX:SetSize(38, 36); closeX:SetPos(fw - 52, 15)

        local bindBtn = NeonBtn(f, CL.waitingBind and "НАЖМИ КЛАВИШУ..." or ("КЛАВИША: [" .. GetBindName() .. "]"), C.gold, ICO.key, function()
            CL.waitingBind = true
            chat.AddText(C.gold, "[Ironclad Хаб] ", C.white, "Нажми любую клавишу на клавиатуре, чтобы назначить её на открытие Главного Меню (ESC - отмена).")
        end)
        bindBtn:SetSize(168, 36); bindBtn:SetPos(fw - 228, 15)

        local scalePct = math.floor((IronHub.FontScale or 1.0) * 100 + 0.5)
        local scaleBtn = NeonBtn(f, "ТЕКСТ: " .. scalePct .. "%", C.cyan, ICO.cog, function()
            local cur = IronHub.FontScale or 1.0
            local nxt = 1.0
            if cur < 0.95 then nxt = 1.0
            elseif cur < 1.10 then nxt = 1.15
            elseif cur < 1.25 then nxt = 1.30
            else nxt = 0.85 end
            IronHub.RebuildFonts(nxt)
            chat.AddText(C.cyan, "[Ironclad Хаб] ", C.white, "Размер текста изменен на " .. math.floor(nxt * 100 + 0.5) .. "%!")
            f:Close()
            SendAction({ act = "open", tab = CL.activeTab or 1 })
        end)
        scaleBtn:SetSize(136, 36); scaleBtn:SetPos(fw - 372, 15)

        local tabs = {
            { id = 1, name = "ГЛАВНЫЙ ХАБ",    col = C.cyan,   ico = ICO.home },
            { id = 2, name = "ЧАТ С МИКОЙ", col = C.purple, ico = ICO.star },
        }
        if st.isAdmin then
            tabs[#tabs + 1] = { id = 3, name = "АДМИН-ПАНЕЛЬ", col = C.gold, ico = ICO.shield }
        end
        if st.isDedushka then
            tabs[#tabs + 1] = { id = 4, name = "ПАНЕЛЬ ДЕДУШКИ", col = C.crimson, ico = ICO.cog }
        end

        local tabBar = FlexRow(f, 42, 8); tabBar:DockMargin(0, 0, 0, 8)
        local content = vgui.Create("DPanel", f); content:Dock(FILL); content.Paint = function() end

        local function SwitchTab(id)
            CL.activeTab = id; content:Clear()
            local scroll = vgui.Create("DScrollPanel", content); scroll:Dock(FILL)
            local vb = scroll:GetVBar()
            if IsValid(vb) then
                vb:SetWide(8); vb:SetHideButtons(true)
                vb.Paint = function(_, w, h) draw.RoundedBox(4, 1, 0, w - 2, h, C.inp) end
                vb.btnGrip.Paint = function(_, w, h) draw.RoundedBox(4, 1, 0, w - 2, h, C.border) end
            end

            if id == 1 then
                local mainItems = {
                    { name = "ТЕЛЕПОРТ-МЕНЮ",   desc = "Быстрые перемещения по карте",               ico = ICO.map,  col = C.cyan,    cmd = "!tp" },
                    { name = "О КЛАНАХ (/claninfo)", desc = "Полная инструкция по кланам и союзам",  ico = ICO.chat,   col = C.purple,  cmd = "/claninfo" },
                    { name = "ПРОГРЕСС И КВЕСТЫ", desc = "Серия 7 дней, титулы и цели дня", ico = ICO.star, col = C.gold, cmd = "!прогресс" },
        { name = "VIP-ХАБ",         desc = "Привилегии, цены, зоны и Telegram Дедушки",   ico = ICO.star,   col = C.gold,    cmd = "!vip" },
                    { name = "О СЕРВЕРЕ И ПРАВИЛА", desc = "Приветствие, правила, Discord и бот Мика",     ico = ICO.home,   col = C.cyan,    cmd = "!правила" },
                    { name = "АРЕНА ДУЭЛЕЙ",        desc = "Вызов 1 на 1, 7 режимов, Тотализатор и ELO",  ico = ICO.sword,  col = C.crimson, cmd = "!дуэль" },
                    { name = "КЛАНЫ ELITE",         desc = "Свой клан, ранги, базы, альянсы и войны",     ico = ICO.users,  col = C.green,   cmd = "!клан" },
                    { name = "ЗАЛ СЛАВЫ (ТОП)",     desc = "Глобальный рейтинг всех сфер сервера",        ico = ICO.trophy, col = C.gold,    cmd = "!топ" },
                    { name = "ЗОНЫ И ИВЕНТЫ",       desc = "VIP-приваты, бизнес-зоны, Лазерная Нарезка",  ico = ICO.map,    col = C.purple,  cmd = "!зоны" },
                    { name = "AI-АДМИН МИКА",       desc = "Свежие новости, ИИ-чат, жалобы и Суд (90%)",  ico = ICO.star,   col = C.purple,  cmd = "!мика" },
                }
                for _, cc in ipairs(st.customCards or {}) do
                    mainItems[#mainItems + 1] = { name = cc.name, desc = cc.descr or "", ico = ICO.fire, col = ACCENTS[cc.accent] or C.cyan, cmd = cc.cmd }
                end
                CreateGrid(scroll, "СЕРВЕР, ИГРОВЫЕ СИСТЕМЫ И РАЗВЛЕЧЕНИЯ", C.cyan, mainItems)



            elseif id == 2 then
                local mCard = vgui.Create("DPanel", scroll)
                mCard:Dock(TOP); mCard:SetTall(310); mCard:DockMargin(0, 0, 6, 10); mCard:DockPadding(16, 46, 16, 14)
                mCard.Paint = function(_, w, h)
                    draw.RoundedBox(12, 0, 0, w, h, C.card)
                    draw.RoundedBoxEx(12, 0, 0, w, 36, C.hdr, true, true, false, false)
                    surface.SetDrawColor(C.purple); surface.DrawRect(0, 34, w, 2)
                    DrawIcon(ICO.star, 14, 10, 16)
                    draw.SimpleText("ПРЯМОЙ ДИАЛОГ С AI-АДМИНИСТРАТОРОМ МИКОЙ", "IHub_Sec", 38, 18, C.purple, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end

                local ans = vgui.Create("DLabel", mCard)
                ans:Dock(TOP); ans:SetTall(76); ans:SetWrap(true); ans:DockMargin(0, 0, 0, 10); ans:SetFont("IHub_Text"); ans:SetTextColor(C.text)
                ans:SetText("Привет! Я Мика - живой AI-администратор сервера. Спроси меня о чем угодно прямо здесь, или открой мое полное меню (Новости, Народный Суд 90%, Жалобы)!")
                CL.mikaChatLbl = ans

                local qRow = FlexRow(mCard, 38, 8)
                local qIn = vgui.Create("DTextEntry", qRow)
                qIn:SetFont("IHub_Text"); qIn:SetPlaceholderText("Задай вопрос Мике (Gemini AI + база знаний сервера)..."); qIn:SetTextColor(C.text); qIn:SetCursorColor(C.purple)
                qIn.Paint = function(self, w, h) draw.RoundedBox(8, 0, 0, w, h, C.inp); surface.SetDrawColor(self:HasFocus() and C.purple or C.border); surface.DrawOutlinedRect(0, 0, w, h, 1); self:DrawTextEntryText(C.text, C.cyanS, C.purple) end
                qRow:AddItem(qIn, 2.2)
                qRow:AddItem(NeonBtn(qRow, "СПРОСИТЬ МИКУ", C.purple, ICO.chat, function()
                    local q = string.Trim(qIn:GetValue() or "")
                    if q ~= "" then
                        ans:SetText("Мика отвечает в чат...")
                        RunConsoleCommand("say", "!мика " .. q)
                        qIn:SetText("")
                    end
                end), 0.9)

                local navRow = FlexRow(mCard, 42, 8)
                navRow:AddItem(NeonBtn(navRow, "ОТКРЫТЬ НОВОСТИ И НАРОДНЫЙ СУД", C.cyan, ICO.star, function() LaunchCommand("!мика") end), 1.3)
                if st.isDedushka then
                    navRow:AddItem(NeonBtn(navRow, "НАСТРОЙКА МИКИ (СКИН / API / ШАБЛОНЫ)", C.gold, ICO.cog, function() LaunchCommand("!микадед") end), 1.3)
                end

            elseif id == 3 and st.isAdmin then
                CreateGrid(scroll, "ИНСТРУМЕНТЫ АДМИНИСТРАЦИИ (OPERATOR / ADMIN / GA / SUPERADMIN)", C.gold, {
                    { name = "АДМИН-ПАНЕЛЬ IRONCLAD", desc = "Наказания, слежка, ивенты и рейтинг админов", ico = ICO.shield, col = C.gold,    cmd = "!amenu" },
                    { name = "УМНЫЙ АНТИЧИТ",         desc = "Радар угроз, логи детектов и контроль",       ico = ICO.eye,    col = C.crimson, cmd = "!античит" },
                    { name = "ДЕДОВО ОКАЯНИЕ V5.0",   desc = "Неоновое воспитательное наказание",           ico = ICO.fire,   col = C.gold,    cmd = "ironclad_open_okayan" },
                    { name = "МЕНЕДЖЕР СКИНОВ ULX",   desc = "Смена моделей и черный список скинов",        ico = ICO.user,   col = C.cyan,    cmd = "ironclad_open_skins" },
                    { name = "ОЧИСТКА ПРОПОВ (!оп)",  desc = "Удаление пропов игрока (защита PermaProps)",  ico = ICO.bin,    col = C.crimson, cmd = "ironclad_open_cleaner" },
                    { name = "ПУЛЬТ ИВЕНТОВ",         desc = "Лазерная Нарезка, Царь Горы и Сборы",         ico = ICO.trophy, col = C.purple,  cmd = "!ивент" },
                })

            elseif id == 4 and st.isDedushka then
                -- Блок 1: Глобальные неоновые объявления всему серверу
                local anCard = vgui.Create("DPanel", scroll)
                anCard:Dock(TOP); anCard:SetTall(188); anCard:DockMargin(0, 0, 6, 10); anCard:DockPadding(14, 42, 14, 12)
                anCard.Paint = function(_, w, h)
                    draw.RoundedBox(10, 0, 0, w, h, C.card); draw.RoundedBoxEx(10, 0, 0, w, 34, C.hdr, true, true, false, false)
                    surface.SetDrawColor(C.gold); surface.DrawRect(0, 32, w, 2)
                    draw.SimpleText("1. ГЛОБАЛЬНОЕ НЕОНОВОЕ ОБЪЯВЛЕНИЕ ВСЕМУ СЕРВЕРУ", "IHub_Sec", 14, 17, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                local eT = vgui.Create("DTextEntry", anCard); eT:Dock(TOP); eT:SetTall(32); eT:DockMargin(0, 0, 0, 6); eT:SetFont("IHub_Text"); eT:SetText("ВНИМАНИЕ, СЕРВЕР!"); eT:SetTextColor(C.text)
                eT.Paint = function(self, w, h) draw.RoundedBox(8, 0, 0, w, h, C.inp); surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1); self:DrawTextEntryText(C.text, C.cyanS, C.gold) end
                local eM = vgui.Create("DTextEntry", anCard); eM:Dock(TOP); eM:SetTall(34); eM:DockMargin(0, 0, 0, 8); eM:SetFont("IHub_Text"); eM:SetPlaceholderText("Текст глобального объявления для всего сервера..."); eM:SetTextColor(C.text)
                eM.Paint = function(self, w, h) draw.RoundedBox(8, 0, 0, w, h, C.inp); surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1); self:DrawTextEntryText(C.text, C.cyanS, C.gold) end
                local aRow = FlexRow(anCard, 38, 8)
                aRow:AddItem(NeonBtn(aRow, "ОТПРАВИТЬ ЗОЛОТОЙ БАННЕР", C.gold, ICO.fire, function() SendAction({ act = "ded_announce", title = eT:GetValue(), msg = eM:GetValue(), accent = "gold" }); eM:SetText("") end), 1)
                aRow:AddItem(NeonBtn(aRow, "КРАСНАЯ ТРЕВОГА / ИВЕНТ", C.crimson, ICO.fire, function() SendAction({ act = "ded_announce", title = eT:GetValue(), msg = eM:GetValue(), accent = "crimson" }); eM:SetText("") end), 1)

                -- Блок 2: Быстрые переходы во ВСЕ панели Дедушки
                CreateGrid(scroll, "2. ВСЕ ПАНЕЛИ УПРАВЛЕНИЯ ДЕДУШКИ", C.crimson, {
                    { name = "ЯДРО IRONCLAD (!ss)", desc = "Защита, ранги ULX, HardBan, FPS-оптимизатор", ico = ICO.shield, col = C.crimson, cmd = "!ss" },
                    { name = "МОНИТОР И ЗОНЫ",      desc = "Создатель зон, бизнес, продажи, таймеры",     ico = ICO.map,    col = C.gold,    cmd = "!зоныдед" },
                    { name = "УПРАВЛЕНИЕ МИКОЙ",    desc = "Скин, Gemini API, новости и шаблоны",         ico = ICO.star,   col = C.purple,  cmd = "!микадед" },
                    { name = "НАСТРОЙКИ ДУЭЛЕЙ",    desc = "Арена, комиссия, лимиты, активные бои",       ico = ICO.sword,  col = C.cyan,    cmd = "!дуэльдед" },
                    { name = "ЗАЛ СЛАВЫ (ДЕД)",     desc = "Новые категории рейтинга, очки, призы",       ico = ICO.trophy, col = C.gold,    cmd = "!топдед" },
                    { name = "ПРИВЕТСТВИЕ (MOTD)",  desc = "Редактор правил, окон, кнопок и Мики",        ico = ICO.home,   col = C.green,   cmd = "!мотддед" },
                    { name = "КВЕСТЫ АДМИНОВ (3ч)", desc = "Норма 3ч/день, рейтинг и !спасибо",      ico = ICO.star,   col = C.green,   cmd = "!staff" },
                    { name = "FSPECTATE",       desc = "Выбор игрока для наблюдения",                ico = ICO.eye,    col = C.purple,  cmd = "CMD_FSPECTATE_PICKER" },
                    { name = "ОПРОСЫ СЕРВЕРА",  desc = "Создать голосование для игроков",            ico = ICO.chat,   col = C.cyan,    cmd = "!опрос" },
                    { name = "ЗАЩИТА ПРОПОВ (!pg)", desc = "Блок пропов, категорий и энтити",        ico = ICO.shield, col = C.crimson, cmd = "!pg" },
                    { name = "VIP-ХАБ (РЕД.)",  desc = "Добавлять/менять товары, цены и привилегии",  ico = ICO.star,   col = C.gold,    cmd = "!vip" },
                    { name = "ПРИЗВАТЬ ГРЭКА ИИ",   desc = "Поставить Грэка (квесты и ИИ) на точку взгляда", ico = ICO.user, col = C.gold,   cmd = "ironclad_drek_spawn" },
                })

                local mRow = FlexRow(scroll, 40, 8); mRow:DockMargin(0, 0, 6, 8)
                mRow:AddItem(NeonBtn(mRow, "ПОСТАВИТЬ МИКУ НА ТОЧКУ ВЗГЛЯДА", C.purple, ICO.star, function() RunConsoleCommand("ironclad_mika_spawn") end), 1)
                mRow:AddItem(NeonBtn(mRow, "НАСТРОЙКА ЖЁСТКОСТИ И ИИ МИКИ", C.gold, ICO.cog, function() LaunchCommand("!микадед") end), 1)
                local dRow = FlexRow(scroll, 40, 8); dRow:DockMargin(0, 0, 6, 10)
                dRow:AddItem(NeonBtn(dRow, "ГРЭК: ВКЛ ХОДЬБУ", C.green, ICO.user, function() RunConsoleCommand("ironclad_drek_walk", "1") end), 1)
                dRow:AddItem(NeonBtn(dRow, "ГРЭК: СТОЯТЬ НА МЕСТЕ", C.cyan, ICO.user, function() RunConsoleCommand("ironclad_drek_walk", "0") end), 1)
                dRow:AddItem(NeonBtn(dRow, "УДАЛИТЬ ВСЕХ ГРЭКОВ", C.crimson, ICO.bin, function() RunConsoleCommand("ironclad_drek_remove") end), 1)

                -- Блок 3: Добавить кастомную кнопку/модуль прямо в Главный Хаб
                local cCard = vgui.Create("DPanel", scroll)
                local cCards = st.customCards or {}
                cCard:Dock(TOP); cCard:SetTall(190 + #cCards * 36); cCard:DockMargin(0, 6, 6, 10); cCard:DockPadding(14, 42, 14, 12)
                cCard.Paint = function(_, w, h)
                    draw.RoundedBox(10, 0, 0, w, h, C.card); draw.RoundedBoxEx(10, 0, 0, w, 34, C.hdr, true, true, false, false)
                    surface.SetDrawColor(C.cyan); surface.DrawRect(0, 32, w, 2)
                    draw.SimpleText("3. ДОБАВИТЬ СВОЮ КНОПКУ / НОВЫЙ МОДУЛЬ В ГЛАВНЫЙ ХАБ", "IHub_Sec", 14, 17, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                local cr1 = FlexRow(cCard, 34, 8)
                local eCN = vgui.Create("DTextEntry", cr1); eCN:SetFont("IHub_Text"); eCN:SetPlaceholderText("Название карточки"); eCN:SetTextColor(C.text)
                eCN.Paint = function(self, w, h) draw.RoundedBox(8, 0, 0, w, h, C.inp); surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1); self:DrawTextEntryText(C.text, C.cyanS, C.cyan) end
                local eCD = vgui.Create("DTextEntry", cr1); eCD:SetFont("IHub_Text"); eCD:SetPlaceholderText("Короткое описание"); eCD:SetTextColor(C.text)
                eCD.Paint = function(self, w, h) draw.RoundedBox(8, 0, 0, w, h, C.inp); surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1); self:DrawTextEntryText(C.text, C.cyanS, C.cyan) end
                local eCC = vgui.Create("DTextEntry", cr1); eCC:SetFont("IHub_Text"); eCC:SetPlaceholderText("Команда (!команда или https://...)"); eCC:SetTextColor(C.text)
                eCC.Paint = function(self, w, h) draw.RoundedBox(8, 0, 0, w, h, C.inp); surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1); self:DrawTextEntryText(C.text, C.cyanS, C.cyan) end
                cr1:AddItem(eCN, 1); cr1:AddItem(eCD, 1.2); cr1:AddItem(eCC, 1.2)

                local addBtn = NeonBtn(cCard, "ДОБАВИТЬ КАРТОЧКУ В ГЛАВНЫЙ ХАБ", C.green, ICO.add, function()
                    SendAction({ act = "ded_add_card", name = eCN:GetValue(), desc = eCD:GetValue(), cmd = eCC:GetValue(), accent = "cyan" })
                end)
                addBtn:Dock(TOP); addBtn:SetTall(36); addBtn:DockMargin(0, 0, 0, 8)

                for _, cc in ipairs(cCards) do
                    local dr = FlexRow(cCard, 30, 8)
                    local dl = vgui.Create("DPanel", dr)
                    dl.Paint = function(_, w, h) draw.RoundedBox(8, 0, 0, w, h, C.inp); draw.SimpleText(cc.name .. " -> " .. cc.cmd, "IHub_CardD", 10, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
                    dr:AddItem(dl, 2.5)
                    dr:AddItem(NeonBtn(dr, "УДАЛИТЬ", C.crimson, ICO.cancel, function() SendAction({ act = "ded_del_card", id = cc.id }) end), 0.7)
                end

                -- Блок 4: Статус модулей и старых дублей
                local dupes = st.dupes or {}
                local mods = st.loadedMods or {}
                local diag = vgui.Create("DPanel", scroll)
                diag:Dock(TOP); diag:SetTall(92); diag:DockMargin(0, 0, 6, 10); diag:DockPadding(12, 10, 12, 10)
                diag.Paint = function(_, w, h)
                    draw.RoundedBox(10, 0, 0, w, h, C.inp)
                    draw.SimpleText("Загружено модулей комплекса V143 EMPEROR: " .. #mods .. " (Новые кидай в addons/ironclad_omega_v120/lua/ironclad_modules/)", "IHub_CardD", 12, 22, C.green, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    local dTxt = (#dupes > 0) and ("Найдены старые дубли (можно удалить): " .. table.concat(dupes, ", ")) or "Старых дублей в lua/autorun не обнаружено - установка чистая!"
                    draw.SimpleText(dTxt, "IHub_CardD", 12, 54, #dupes > 0 and C.gold or C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end

                local function SendICAdmin(act, a1, a2)
                    net.Start("IC_Admin_Action")
                        net.WriteString(tostring(act or ""))
                        net.WriteString(tostring(a1 or ""))
                        net.WriteString(tostring(a2 or ""))
                    net.SendToServer()
                end

                -- 1) 6 ГЛОБАЛЬНЫХ ЦВЕТОВЫХ ТЕМ + 3 ТИПА ОТОБРАЖЕНИЯ (НА ВЕСЬ СЕРВЕР!)
                local thCard = SectionCard(scroll, "СТИЛИ И ТИПЫ ОТОБРАЖЕНИЯ IRONCLAD (НА ВЕСЬ СЕРВЕР)", C.cyan, ICO.star, 152)
                local msRow = FlexRow(thCard, 34, 8); msRow:DockMargin(0, 4, 0, 8)
                local curMS = (_G.Ironclad and _G.Ironclad.Settings and _G.Ironclad.Settings.menu_style) or "neon_glass"
                for _, msid in ipairs(_G.Ironclad.MenuStyleOrder or {}) do
                    local ms = _G.Ironclad.MenuStyles[msid]
                    if ms then
                        local isCur = (msid == curMS)
                        msRow:AddItem(NeonBtn(msRow, (isCur and "[*] " or "") .. ms.name, isCur and C.gold or C.cyan, nil, function()
                            _G.Ironclad.Settings.menu_style = msid
                            SendICAdmin("set_menu_style", msid, "")
                            if _G.Ironclad.UI then _G.Ironclad.UI.ApplyTheme(_G.Ironclad.Settings.active_theme) end
                            SwitchTab(4)
                        end), 1)
                    end
                end
                local thRow = FlexRow(thCard, 34, 6); thRow:DockMargin(0, 0, 0, 0)
                local curTh = (_G.Ironclad and _G.Ironclad.Settings and _G.Ironclad.Settings.active_theme) or "cyber_neon"
                for _, tid in ipairs(_G.Ironclad.ThemeOrder or {}) do
                    local th = _G.Ironclad.Themes[tid]
                    if th then
                        local isAct = (tid == curTh)
                        thRow:AddItem(NeonBtn(thRow, (isAct and "[*] " or "") .. th.name, th.accent, nil, function()
                            _G.Ironclad.Settings.active_theme = tid
                            SendICAdmin("set_theme", tid, "")
                            if _G.Ironclad.UI then _G.Ironclad.UI.ApplyTheme(tid) end; SyncV143HubColors()
                            SwitchTab(4)
                        end), 1)
                    end
                end

                -- 2) 4 МОДЕЛИ ЭКОНОМИКИ + БРЕНДИНГ DEDSHOP / ВАЛЮТЫ / СКИНА МИКИ
                local ecCard = SectionCard(scroll, "ЭКОНОМИКА И НАСТРОЙКА IRONCLAD ПОД ЛЮБОЙ СЕРВЕР", C.gold, ICO.trophy, 198)
                local ecRow = FlexRow(ecCard, 34, 6); ecRow:DockMargin(0, 4, 0, 8)
                local curEc = (_G.Ironclad and _G.Ironclad.Settings and _G.Ironclad.Settings.economy_model) or "balanced"
                for _, eid in ipairs(_G.Ironclad.EconomyOrder or {}) do
                    local em = _G.Ironclad.EconomyModels[eid]
                    if em then
                        local isAct = (eid == curEc)
                        ecRow:AddItem(NeonBtn(ecRow, (isAct and "[*] " or "") .. string.match(em.name, "^[^%(]+"), isAct and C.gold or C.green, nil, function()
                            _G.Ironclad.Settings.economy_model = eid
                            SendICAdmin("set_economy_model", eid, "")
                            SwitchTab(4)
                        end), 1)
                    end
                end
                local brRow = FlexRow(ecCard, 34, 8); brRow:DockMargin(0, 0, 0, 0)
                brRow:AddItem(NeonBtn(brRow, "Магазин: " .. _G.Ironclad.GetShopName(), C.cyan, nil, function()
                    Derma_StringRequest("Название магазина", "Введите новое название (по умолчанию DedShop):", _G.Ironclad.GetShopName(), function(v)
                        SendICAdmin("set_setting", "shop_name", v)
                    end)
                end), 1)
                brRow:AddItem(NeonBtn(brRow, "Валюта: " .. _G.Ironclad.GetCurrencyName(), C.gold, nil, function()
                    Derma_StringRequest("Название валюты", "Введите название валюты (по умолчанию поинтов):", _G.Ironclad.GetCurrencyName(), function(v)
                        SendICAdmin("set_setting", "currency_name", v)
                    end)
                end), 1)
                brRow:AddItem(NeonBtn(brRow, "Скин Мики (.mdl)", C.purple, nil, function()
                    Derma_StringRequest("Эксклюзивный скин Мики", "Путь к .mdl (доступ закрыт для игроков):", tostring(_G.Ironclad.Settings.mika_exclusive_skin or ""), function(v)
                        SendICAdmin("set_mika_skin", v, "")
                    end)
                end), 1)

                local srvRow = FlexRow(ecCard, 34, 8); srvRow:DockMargin(0, 8, 0, 0)
                srvRow:AddItem(NeonBtn(srvRow, "Сервер: " .. tostring(_G.Ironclad.Settings.server_name or "ДЕДУШКА"), C.cyan, nil, function()
                    Derma_StringRequest("Название сервера", "Введите название вашего сервера:", tostring(_G.Ironclad.Settings.server_name or ""), function(v)
                        SendICAdmin("set_setting", "server_name", v)
                    end)
                end), 1)
                srvRow:AddItem(NeonBtn(srvRow, "Слоган сервера", C.purple, nil, function()
                    Derma_StringRequest("Слоган сервера", "Введите слоган (для приветствия и меню):", tostring(_G.Ironclad.Settings.server_tagline or ""), function(v)
                        SendICAdmin("set_setting", "server_tagline", v)
                    end)
                end), 1)
                srvRow:AddItem(NeonBtn(srvRow, "Ссылка Discord", C.green, nil, function()
                    Derma_StringRequest("Ссылка на Discord", "Введите URL вашего Discord:", tostring(_G.Ironclad.Settings.discord_url or ""), function(v)
                        SendICAdmin("set_setting", "discord_url", v)
                    end)
                end), 1)

                -- 3) РАЗГОН СЕРВЕРА, УДАЛЕНИЕ ПРОПОВ КАРТЫ (PERMAPROPS ЦЕЛЫ) И АУДИТ
                local tbCard = SectionCard(scroll, "РАЗГОН СЕРВЕРА (TURBO), ЧИСТКА ПРОПОВ КАРТЫ И АУДИТ", C.green, ICO.fire, 108)
                local tbRow = FlexRow(tbCard, 38, 8); tbRow:DockMargin(0, 4, 0, 0)
                tbRow:AddItem(NeonBtn(tbRow, "Удалить пропы карты (PermaProps целы)", C.crimson, nil, function()
                    SendICAdmin("remove_map_props", "", "")
                end), 1.3)
                tbRow:AddItem(NeonBtn(tbRow, "Заморозить пропы", C.gold, nil, function()
                    SendICAdmin("freeze_all_props", "", "")
                end), 0.9)
                tbRow:AddItem(NeonBtn(tbRow, "Очистить RAM", C.green, nil, function()
                    SendICAdmin("emergency_cleanup", "", "")
                end), 0.8)
                tbRow:AddItem(NeonBtn(tbRow, "Полный Аудит", C.cyan, nil, function()
                    SendICAdmin("run_audit", "", "")
                end), 0.8)

                -- 4) КОНСТРУКТОР МОДУЛЕЙ (ВКЛ / ВЫКЛ ЛЮБОГО МОДУЛЯ)
                local catList = _G.Ironclad.ModuleCatalog or {}
                -- БЛОК: ГЛОБАЛЬНАЯ ЭКОНОМИКА (ГРЭК, NPC, ИГРОКИ, КЛАНЫ)
                local SE = (_G.Ironclad and _G.Ironclad.Settings) or {}
                local geCard = SectionCard(scroll, "ГЛОБАЛЬНАЯ ЭКОНОМИКА: ГРЭК, NPC, ИГРОКИ И ОПЫТ КЛАНОВ", C.gold, ICO.trophy, 152)
                local gRow1 = FlexRow(geCard, 36, 6)
                gRow1:AddItem(NeonBtn(gRow1, "Грэк (Игрок): " .. tostring(SE.grek_pts_per_player or 25), C.crimson, nil, function()
                    Derma_StringRequest("Грэк: награда за 1 игрока", "База поинтов за 1 убитого игрока в контракте (1 - 500):", tostring(SE.grek_pts_per_player or 25), function(v)
                        if tonumber(v) then SendICAdmin("set_econ_setting", "grek_pts_per_player", tostring(v)) end
                    end)
                end, "IHub_Btn"), 1)
                gRow1:AddItem(NeonBtn(gRow1, "Грэк (NPC): " .. tostring(SE.grek_pts_per_npc or 8), C.cyan, nil, function()
                    Derma_StringRequest("Грэк: награда за 1 NPC", "Поинтов за 1 убитого NPC (меньше чем за игрока, 1 - 100):", tostring(SE.grek_pts_per_npc or 8), function(v)
                        if tonumber(v) then SendICAdmin("set_econ_setting", "grek_pts_per_npc", tostring(v)) end
                    end)
                end, "IHub_Btn"), 1)
                gRow1:AddItem(NeonBtn(gRow1, "Грэк (Пропы): " .. tostring(SE.grek_pts_props or 120), C.green, nil, function()
                    Derma_StringRequest("Грэк: 40 пропов", "Награда за контракт строителя (10 - 5000):", tostring(SE.grek_pts_props or 120), function(v)
                        if tonumber(v) then SendICAdmin("set_econ_setting", "grek_pts_props", tostring(v)) end
                    end)
                end, "IHub_Btn"), 1)

                local gRow2 = FlexRow(geCard, 36, 6)
                gRow2:AddItem(NeonBtn(gRow2, "Грэк (Онлайн): " .. tostring(SE.grek_pts_online or 180), C.green, nil, function()
                    Derma_StringRequest("Грэк: 20 мин онлайна", "Награда за контракт ветерана (10 - 5000):", tostring(SE.grek_pts_online or 180), function(v)
                        if tonumber(v) then SendICAdmin("set_econ_setting", "grek_pts_online", tostring(v)) end
                    end)
                end, "IHub_Btn"), 1)
                gRow2:AddItem(NeonBtn(gRow2, "Множ. экономики: " .. tostring(SE.economy_custom_pct or 100) .. "%", C.gold, nil, function()
                    Derma_StringRequest("Общий множитель экономики (%)", "Процент наград на сервере (10 - 500%, 100 = стандарт):", tostring(SE.economy_custom_pct or 100), function(v)
                        if tonumber(v) then SendICAdmin("set_econ_setting", "economy_custom_pct", tostring(v)) end
                    end)
                end, "IHub_Btn"), 1)
                gRow2:AddItem(NeonBtn(gRow2, "Опыт кланов: " .. tostring(SE.clan_xp_pct or 100) .. "%", C.purple, nil, function()
                    Derma_StringRequest("Множитель XP кланов (%)", "Скорость прокачки кланов до 100 ур. (10 - 500%):", tostring(SE.clan_xp_pct or 100), function(v)
                        if tonumber(v) then SendICAdmin("set_econ_setting", "clan_xp_pct", tostring(v)) end
                    end)
                end, "IHub_Btn"), 1)

                -- БЛОК: НАСТРОЙКА VIP-ПИТОМЦЕВ (ХП, УРОН, ТЕЛЕПОРТ 1000 ЮН., РЕСПАВН)
                local S = (_G.Ironclad and _G.Ironclad.Settings) or {}
                local petCard = SectionCard(scroll, "НАСТРОЙКА VIP-ПИТОМЦЕВ (ХП, УРОН, ЗАЩИТА, ТЕЛЕПОРТ)", C.green, ICO.shield, 152)
                local pRow1 = FlexRow(petCard, 36, 6)
                pRow1:AddItem(NeonBtn(pRow1, "ХП: " .. tostring(S.pet_hp or 200), C.green, nil, function()
                    Derma_StringRequest("HP VIP-питомцев", "Сколько ХП у питомцев (50 - 5000):", tostring(S.pet_hp or 200), function(v)
                        if tonumber(v) then SendICAdmin("set_pet_setting", "pet_hp", tostring(v)) end
                    end)
                end, "IHub_Btn"), 1)
                pRow1:AddItem(NeonBtn(pRow1, "Урон (Игроки): " .. tostring(S.pet_dmg_player or 4), C.crimson, nil, function()
                    Derma_StringRequest("Урон по игрокам", "Мягкий урон за попадание по игроку (1 - 100):", tostring(S.pet_dmg_player or 4), function(v)
                        if tonumber(v) then SendICAdmin("set_pet_setting", "pet_dmg_player", tostring(v)) end
                    end)
                end, "IHub_Btn"), 1)
                pRow1:AddItem(NeonBtn(pRow1, "Урон (NPC): " .. tostring(S.pet_dmg_npc or 12), C.gold, nil, function()
                    Derma_StringRequest("Урон по NPC", "Урон за попадание по NPC (1 - 200):", tostring(S.pet_dmg_npc or 12), function(v)
                        if tonumber(v) then SendICAdmin("set_pet_setting", "pet_dmg_npc", tostring(v)) end
                    end)
                end, "IHub_Btn"), 1)
                pRow1:AddItem(NeonBtn(pRow1, "Урон ракеты: " .. tostring(S.pet_rocket_dmg or 8), C.crimson, nil, function()
                    Derma_StringRequest("Урон ракеты вертушки", "Мягкий урон ракеты (1 - 150):", tostring(S.pet_rocket_dmg or 8), function(v)
                        if tonumber(v) then SendICAdmin("set_pet_setting", "pet_rocket_dmg", tostring(v)) end
                    end)
                end, "IHub_Btn"), 1)

                local pRow2 = FlexRow(petCard, 36, 6)
                pRow2:AddItem(NeonBtn(pRow2, "ТП дист: " .. tostring(S.pet_tp_dist or 1000), C.cyan, nil, function()
                    Derma_StringRequest("Дистанция телепортации", "При какой дистанции питомец ТП к владельцу (300 - 5000):", tostring(S.pet_tp_dist or 1000), function(v)
                        if tonumber(v) then SendICAdmin("set_pet_setting", "pet_tp_dist", tostring(v)) end
                    end)
                end, "IHub_Btn"), 1)
                pRow2:AddItem(NeonBtn(pRow2, "Респавн: " .. tostring(S.pet_respawn_sec or 60) .. "с", C.purple, nil, function()
                    Derma_StringRequest("Возрождение после гибели", "Через сколько секунд питомец вернётся (5 - 600):", tostring(S.pet_respawn_sec or 60), function(v)
                        if tonumber(v) then SendICAdmin("set_pet_setting", "pet_respawn_sec", tostring(v)) end
                    end)
                end, "IHub_Btn"), 1)
                local defOn = (S.pet_defend_only ~= false)
                pRow2:AddItem(NeonBtn(pRow2, "Только защита: " .. (defOn and "ВКЛ" or "ВЫКЛ"), defOn and C.green or C.crimson, nil, function()
                    SendICAdmin("set_pet_setting", "pet_defend_only", defOn and "0" or "1")
                end, "IHub_Btn"), 1)
                local rokOn = (S.pet_allow_rockets ~= false)
                pRow2:AddItem(NeonBtn(pRow2, "Ракеты верт.: " .. (rokOn and "ВКЛ" or "ВЫКЛ"), rokOn and C.gold or C.crimson, nil, function()
                    SendICAdmin("set_pet_setting", "pet_allow_rockets", rokOn and "0" or "1")
                end, "IHub_Btn"), 1)

                -- БЛОК: ЖИВОЙ РЕДАКТОР КАРТОЧЕК ТОВАРОВ DEDSHOP [F3]
                local dsCard = SectionCard(scroll, "РЕДАКТОР КАРТОЧЕК ТОВАРОВ DEDSHOP [F3] (НАЗВАНИЕ, ЦЕНА, ОПИСАНИЕ, ДОСТУП)", C.gold, ICO.star, 118)
                local dsRow = FlexRow(dsCard, 38, 8)
                local dsCombo = vgui.Create("DComboBox", dsRow)
                dsCombo:SetFont("IHub_Text"); dsCombo:SetTextColor(C.text); dsCombo:SetSortItems(false)
                dsCombo.Paint = function(_, w, h)
                    draw.RoundedBox(8, 0, 0, w, h, C.bgInput or C.inp)
                    surface.SetDrawColor(C.gold); surface.DrawOutlinedRect(0, 0, w, h, 1)
                end
                local selItemId = nil
                local dsItems = {}
                if PS and PS.Items then
                    for iid, it in pairs(PS.Items) do
                        dsItems[#dsItems + 1] = { id = iid, name = tostring(it.Name or iid), cat = tostring(it.Category or ""), price = tonumber(it.Price) or 0 }
                    end
                    table.sort(dsItems, function(a, b) return a.cat .. a.name < b.cat .. b.name end)
                end
                for i = 1, #dsItems do
                    local di = dsItems[i]
                    dsCombo:AddChoice("[" .. di.cat .. "] " .. di.name .. " (" .. di.price .. ")", di.id, i == 1)
                    if i == 1 then selItemId = di.id end
                end
                dsCombo.OnSelect = function(_, _, _, v) selItemId = v end
                dsRow:AddItem(dsCombo, 2.2)

                dsRow:AddItem(NeonBtn(dsRow, "РЕДАКТИРОВАТЬ КАРТОЧКУ", C.gold, ICO.cog, function()
                    if not selItemId or not PS or not PS.Items or not PS.Items[selItemId] then return end
                    local it = PS.Items[selItemId]
                    local ef = vgui.Create("DFrame")
                    ef:SetSize(480, 320); ef:Center(); ef:SetTitle("Редактор товара: " .. tostring(it.Name or selItemId)); ef:MakePopup()
                    local function AddFld(lbl, val, y)
                        local l = vgui.Create("DLabel", ef); l:SetPos(16, y); l:SetSize(448, 18); l:SetText(lbl)
                        local e = vgui.Create("DTextEntry", ef); e:SetPos(16, y + 20); e:SetSize(448, 28); e:SetText(tostring(val or ""))
                        return e
                    end
                    local eN = AddFld("Название товара:", it.Name or selItemId, 36)
                    local eP = AddFld("Цена (поинты):", tonumber(it.Price) or 0, 92)
                    local eD = AddFld("Описание карточки:", it.Description or "", 148)
                    local cbAdm = vgui.Create("DCheckBoxLabel", ef)
                    cbAdm:SetPos(16, 208); cbAdm:SetText("Только выдача Суперадмином (запретить покупку в магазине)")
                    cbAdm:SetValue(it._IC_AdminOnlyBuy == true or (it.Price == 0 and string.find(string.lower(tostring(it.Category or "")), "vip", 1, true) ~= nil))
                    cbAdm:SizeToContents()
                    local bSv = vgui.Create("DButton", ef)
                    bSv:SetPos(16, 250); bSv:SetSize(448, 42); bSv:SetText("СОХРАНИТЬ И ПРИМЕНИТЬ НА ВСЁМ СЕРВЕРЕ")
                    bSv.DoClick = function()
                        local payload = util.TableToJSON({
                            id = selItemId,
                            name = eN:GetValue(),
                            price = tonumber(eP:GetValue()) or 0,
                            desc = eD:GetValue(),
                            admin_only = cbAdm:GetChecked(),
                        })
                        SendICAdmin("dedshop_edit_item", selItemId, payload)
                        ef:Close()
                    end
                end, "IHub_Btn"), 1.1)

                local modCard = SectionCard(scroll, "КОНСТРУКТОР МОДУЛЕЙ (ВКЛ / ВЫКЛ - СОХРАНЯЕТСЯ В SQLITE)", C.purple, ICO.cog, 66 + math.ceil(#catList / 2) * 38)
                for mi = 1, #catList, 2 do
                    local mr = FlexRow(modCard, 32, 8); mr:DockMargin(0, 0, 0, 6)
                    for mj = 0, 1 do
                        local m = catList[mi + mj]
                        if m then
                            local isOn = (_G.Ironclad.ModuleStates and _G.Ironclad.ModuleStates[m.id] ~= false)
                            local lbl = (m.locked and "[ЯДРО] " or (isOn and "[ВКЛ] " or "[ВЫКЛ] ")) .. m.name
                            mr:AddItem(NeonBtn(mr, lbl, m.locked and C.gold or (isOn and C.green or C.crimson), nil, function()
                                if m.locked then return end
                                local ns = not isOn
                                _G.Ironclad.ModuleStates[m.id] = ns
                                SendICAdmin("toggle_module", m.id, ns and "1" or "0")
                                SwitchTab(4)
                            end), 1)
                        else
                            local sp = vgui.Create("DPanel", mr); sp.Paint = function() end; mr:AddItem(sp, 1)
                        end
                    end
                end
            end
        end

        for i = 1, #tabs do
            local t = tabs[i]
            local tb = vgui.Create("DButton", tabBar); tb:SetText(""); tb:SetCursor("hand")
            tb.Paint = function(self, w, h)
                local act = (CL.activeTab == t.id)
                draw.RoundedBox(10, 0, 0, w, h, act and C.cardH or (self:IsHovered() and C.card or C.tabBar))
                if act then
                    draw.RoundedBoxEx(10, 0, h - 3, w, 3, t.col, false, false, true, true)
                    surface.SetDrawColor(t.col.r, t.col.g, t.col.b, 185); surface.DrawOutlinedRect(0, 0, w, h, 1)
                end
                surface.SetFont("IHub_Tab"); local tw = surface.GetTextSize(t.name)
                local sx = math.floor((w - (tw + 22)) * 0.5)
                DrawIcon(t.ico, sx, math.floor((h - 16) * 0.5) - 1, 16)
                draw.SimpleText(t.name, "IHub_Tab", sx + 22, h * 0.5 - 1, act and C.white or C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            tb.DoClick = function() surface.PlaySound("UI/buttonclick.wav"); SwitchTab(t.id) end
            tabBar:AddItem(tb, 1)
        end

        SwitchTab(CL.activeTab)
    end

    -- Приемники сети и Глобальный HUD-баннер напоминаний / объявлений
    net.Receive("IronHub_OpenState", function() local st = ReadComp(); if istable(st) then OpenHubWindow(st) end end)

    net.Receive("IronHub_GlobalBanner", function()
        local b = ReadComp()
        if not istable(b) then return end
        local now = CurTime()
        CL.banner = { title = tostring(b.title), msg = tostring(b.msg), accent = ACCENTS[b.accent] or C.gold, s = now, e = now + (tonumber(b.dur) or 8) }
        chat.AddText(CL.banner.accent, "[" .. CL.banner.title .. "] ", C.white, CL.banner.msg)
        surface.PlaySound("buttons/bell1.wav")
    end)

    net.Receive("IronHub_F6Reminder", function()
        local showBanner = net.ReadBool()
        local kn = GetBindName()
        chat.AddText(C.cyan, "[" .. kn .. " - МЕНЮ СЕРВЕРА] ", C.white, "Нажми ", C.gold, kn, C.white, ", чтобы открыть Главное Меню: Дуэли, Кланы, Зоны, Ивенты, Зал Славы, AI-Мика и Правила!")
        if showBanner then
            local now = CurTime()
            CL.banner = { title = "НАЖМИ [" .. kn .. "] - ГЛАВНОЕ МЕНЮ СЕРВЕРА!", msg = "Дуэли | Кланы | Зоны и Лазерная Нарезка | Зал Славы | AI-Мика | Правила", accent = C.cyan, s = now, e = now + 6.5 }
            surface.PlaySound("buttons/blip1.wav")
        end
    end)

    net.Receive("Ironclad_DedShopOverrides", function()
        local len = net.ReadUInt(16)
        if not len or len <= 0 or len > 58000 then return end
        local raw = net.ReadData(len)
        local json = raw and util.Decompress(raw)
        if not json then return end
        local ok, tbl = pcall(util.JSONToTable, json)
        if not ok or not istable(tbl) or not PS or not PS.Items then return end
        for id, ovr in pairs(tbl) do
            local it = PS.Items[id]
            if it and istable(ovr) then
                if isstring(ovr.name) and ovr.name ~= "" then it.Name = ovr.name end
                if ovr.price ~= nil then it.Price = math.max(0, math.floor(tonumber(ovr.price) or it.Price or 0)) end
                if isstring(ovr.desc) then it.Description = ovr.desc end
                if ovr.admin_only ~= nil then it._IC_AdminOnlyBuy = (ovr.admin_only == true) end
            end
        end
    end)

    hook.Add("HUDPaint", "IronHub_GlobalBannerHUD", function()
        local b = CL.banner
        if not b then return end
        local now = CurTime()
        if now >= b.e then CL.banner = nil; return end
        local alpha = 255
        if now - b.s < 0.3 then alpha = math.floor(255 * ((now - b.s) / 0.3))
        elseif b.e - now < 0.5 then alpha = math.floor(255 * ((b.e - now) / 0.5)) end
        alpha = math.Clamp(alpha, 0, 255)

        local sw = ScrW()
        local bw, bh = 580, 70
        local bx, by = math.floor((sw - bw) * 0.5), 22
        surface.SetDrawColor(10, 14, 26, math.floor(alpha * 0.92)); surface.DrawRect(bx, by, bw, bh)
        surface.SetDrawColor(b.accent.r, b.accent.g, b.accent.b, alpha); surface.DrawRect(bx, by, bw, 3); surface.DrawRect(bx, by + bh - 2, bw, 2)
        draw.SimpleText(b.title, "IHub_BannerT", bx + bw * 0.5, by + 23, b.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(b.msg, "IHub_BannerS", bx + bw * 0.5, by + 49, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end)
end

