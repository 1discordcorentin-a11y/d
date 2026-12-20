-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_11_admin_cleaner.lua
-- ============================================================================
-- IRONCLAD OMEGA - ОЧИСТКА ПРОПОВ V2.0 NEON (!op / !оп / ironclad_open_cleaner)
-- Сервер: «Дедушка|Песочница» | Защита PermaProps + Zero Trust Rate-Limit
-- ============================================================================

AddCSLuaFile()

_G.IronCleaner = _G.IronCleaner or {}
IronCleaner.Version = "2.0.0 IRONCLAD NEON"

local OWNER_SIDS = {
    ["STEAM_0:1:381031819"] = true,
    ["STEAM_0:0:538740715"] = true,
}

local ADMIN_RANKS = {
    superadmin = true,
    ga         = true,
    admin      = true,
    operator   = true,
}

local function HasCleanerAccess(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if OWNER_SIDS[ply:SteamID()] or ply:IsSuperAdmin() or ply:IsAdmin() then return true end
    return ADMIN_RANKS[string.lower(tostring(ply:GetUserGroup() or ""))] == true
end

local function IsProtectedEntity(ent)
    if not IsValid(ent) then return true end
    if ent:IsPlayer() or ent:IsWorld() or ent:CreatedByMap() then return true end
    if ent:GetPersistent() then return true end
    if ent.PermaProps or ent.IsPermaProp or ent:GetNWBool("PermaProps") or ent:GetNWBool("Persist") then return true end
    local cls = ent:GetClass()
    if cls == "predicted_viewmodel" or cls == "gmod_hands" or cls == "func_door" or cls == "func_door_rotating"
        or cls == "prop_door_rotating" or cls == "func_button" or string.StartWith(cls, "env_")
        or string.StartWith(cls, "info_") or string.StartWith(cls, "light") then
        return true
    end
    return false
end

local function GetEntityOwnerSafe(ent)
    if not IsValid(ent) then return nil end
    if ent.CPPIGetOwner then
        local o = ent:CPPIGetOwner()
        if IsValid(o) and o:IsPlayer() then return o end
    end
    local nw = ent:GetNWEntity("Owner")
    if IsValid(nw) and nw:IsPlayer() then return nw end
    local own = ent:GetOwner()
    if IsValid(own) and own:IsPlayer() then return own end
    return nil
end

if SERVER then
    util.AddNetworkString("IronCleaner_Open")
    util.AddNetworkString("IronCleaner_Action")
    util.AddNetworkString("IronCleaner_Notify")

    local function Notify(ply, msg, isErr)
        if not IsValid(ply) then return end
        net.Start("IronCleaner_Notify")
            net.WriteString(tostring(msg or ""))
            net.WriteBool(tobool(isErr))
        net.Send(ply)
    end

    local function SendCleanerMenu(ply)
        if not IsValid(ply) or not HasCleanerAccess(ply) then
            Notify(ply, "Доступ к Очистке пропов только для Администрации!", true)
            return
        end

        local counts = {}
        local orphanCount = 0
        local totalProps = 0
        for _, ent in ipairs(ents.GetAll()) do
            if not IsProtectedEntity(ent) then
                local owner = GetEntityOwnerSafe(ent)
                if IsValid(owner) then
                    local sid = owner:SteamID()
                    counts[sid] = (counts[sid] or 0) + 1
                    totalProps = totalProps + 1
                elseif ent:GetClass() == "prop_physics" or ent:GetClass() == "prop_ragdoll" or ent:GetClass() == "prop_effect" then
                    orphanCount = orphanCount + 1
                end
            end
        end

        local players = {}
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) then
                local sid = p:SteamID()
                players[#players + 1] = {
                    sid   = sid,
                    nick  = p:Nick(),
                    group = p:GetUserGroup() or "user",
                    cnt   = counts[sid] or 0,
                }
            end
        end
        table.sort(players, function(a, b) return a.cnt > b.cnt end)

        local payload = {
            players = players,
            total   = totalProps,
            orphans = orphanCount,
        }
        local comp = util.Compress(util.TableToJSON(payload) or "{}")
        if not comp or #comp > 60000 then return end

        net.Start("IronCleaner_Open")
            net.WriteUInt(#comp, 16)
            net.WriteData(comp, #comp)
        net.Send(ply)
    end

    net.Receive("IronCleaner_Action", function(_, ply)
        if not IsValid(ply) or not HasCleanerAccess(ply) then return end

        local now = CurTime()
        ply._ironcladNetCD = ply._ironcladNetCD or {}
        if (ply._ironcladNetCD["IronCleaner_Action"] or 0) > now then return end
        ply._ironcladNetCD["IronCleaner_Action"] = now + 0.35

        local len = net.ReadUInt(16)
        if not len or len == 0 or len > 16384 then return end
        local raw = net.ReadData(len)
        local json = raw and util.Decompress(raw)
        local data = json and util.JSONToTable(json)
        if not istable(data) then return end

        local act = tostring(data.act or "")
        local reason = string.sub(string.Trim(tostring(data.reason or "")), 1, 120)

        if act == "refresh" then
            SendCleanerMenu(ply)
            return
        end

        if act == "clear_player" then
            local sid = tostring(data.sid or "")
            local target = nil
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) and p:SteamID() == sid then target = p; break end
            end
            if not IsValid(target) then
                Notify(ply, "Игрок не найден на сервере!", true)
                return
            end

            local removed = 0
            for _, ent in ipairs(ents.GetAll()) do
                if not IsProtectedEntity(ent) and GetEntityOwnerSafe(ent) == target then
                    SafeRemoveEntity(ent)
                    removed = removed + 1
                end
            end

            local suffix = (reason ~= "") and (" | Причина: " .. reason) or ""
            PrintMessage(HUD_PRINTTALK, string.format("[Очистка] %s удалил %d объектов игрока %s%s", ply:Nick(), removed, target:Nick(), suffix))
            Notify(ply, string.format("Удалено %d объектов игрока %s.", removed, target:Nick()), false)
            SendCleanerMenu(ply)
            return
        end

        if act == "clear_orphans" then
            local removed = 0
            for _, ent in ipairs(ents.GetAll()) do
                if not IsProtectedEntity(ent) and not IsValid(GetEntityOwnerSafe(ent)) then
                    local cls = ent:GetClass()
                    if cls == "prop_physics" or cls == "prop_ragdoll" or cls == "prop_effect" or cls == "gib" then
                        SafeRemoveEntity(ent)
                        removed = removed + 1
                    end
                end
            end
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) then p:ConCommand("r_cleardecals") end
            end
            PrintMessage(HUD_PRINTTALK, string.format("[Очистка] %s очистил %d бесхозных пропов и декали.", ply:Nick(), removed))
            Notify(ply, "Очищено бесхозных пропов: " .. removed, false)
            SendCleanerMenu(ply)
            return
        end

        if act == "clear_all" then
            local removed = 0
            for _, ent in ipairs(ents.GetAll()) do
                if not IsProtectedEntity(ent) and IsValid(GetEntityOwnerSafe(ent)) then
                    SafeRemoveEntity(ent)
                    removed = removed + 1
                end
            end
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) then p:ConCommand("r_cleardecals") end
            end
            local suffix = (reason ~= "") and (" | Причина: " .. reason) or ""
            PrintMessage(HUD_PRINTTALK, string.format("[Очистка] %s выполнил полную очистку карты (%d объектов, PermaProps сохранены)%s", ply:Nick(), removed, suffix))
            Notify(ply, "Полная очистка завершена! Удалено: " .. removed, false)
            SendCleanerMenu(ply)
            return
        end
    end)

    concommand.Add("ironclad_open_cleaner", function(ply) SendCleanerMenu(ply) end)
    concommand.Add("op_menu", function(ply) SendCleanerMenu(ply) end)

    hook.Add("PlayerSay", "IronCleaner_ChatCommands", function(ply, text)
        if not IsValid(ply) then return end
        local low = string.lower(string.Trim(text or ""))
        if low == "!op" or low == "/op" or low == "!оп" or low == "/оп" or low == "!очистка" or low == "!cleaner" then
            SendCleanerMenu(ply)
            return ""
        end
    end)

    local function RegCleaner()
        if _G.Ironclad and _G.Ironclad.RegisterModule then
            _G.Ironclad.RegisterModule("admin_cleaner", {
                name = "Очистка Пропов (!op) V2.0",
                version = IronCleaner.Version,
                author = "Дедушка | Ironclad Omega"
            })
        end
    end
    hook.Add("Ironclad_CoreReady", "IronCleaner_Reg", RegCleaner)
    timer.Simple(3, RegCleaner)
end

if CLIENT then
    surface.CreateFont("ICln_Title", { font = "Roboto", size = 22, weight = 800, extended = true, antialias = true })
    surface.CreateFont("ICln_Sec",   { font = "Roboto", size = 16, weight = 700, extended = true, antialias = true })
    surface.CreateFont("ICln_Body",  { font = "Roboto", size = 15, weight = 500, extended = true, antialias = true })
    surface.CreateFont("ICln_Small", { font = "Roboto", size = 13, weight = 500, extended = true, antialias = true })

    local C = {
        bg      = Color(9, 13, 24, 248),
        hdr     = Color(15, 21, 38, 255),
        card    = Color(19, 27, 48, 246),
        cardH   = Color(28, 40, 68, 252),
        inp     = Color(12, 17, 30, 255),
        border  = Color(48, 66, 108, 210),
        cyan    = Color(0, 218, 255, 255),
        cyanS   = Color(0, 218, 255, 42),
        gold    = Color(255, 198, 48, 255),
        green   = Color(42, 232, 138, 255),
        red     = Color(255, 72, 92, 255),
        txt     = Color(242, 246, 255, 255),
        muted   = Color(155, 176, 210, 255),
        dark    = Color(10, 14, 26, 255),
    }

    local function SendAct(tbl)
        local comp = util.Compress(util.TableToJSON(tbl or {}) or "{}")
        if not comp or #comp > 16384 then return end
        net.Start("IronCleaner_Action")
            net.WriteUInt(#comp, 16)
            net.WriteData(comp, #comp)
        net.SendToServer()
    end

    net.Receive("IronCleaner_Notify", function()
        local msg = net.ReadString()
        local isErr = net.ReadBool()
        chat.AddText(C.cyan, "[Очистка !op] ", isErr and C.red or C.green, msg)
        surface.PlaySound(isErr and "buttons/button10.wav" or "buttons/button14.wav")
    end)

    local cleanerFrame = nil

    local function MakeBtn(parent, label, col, onClick)
        local b = vgui.Create("DButton", parent)
        b:SetText(""); b:SetCursor("hand")
        b.Paint = function(self, w, h)
            local hov = self:IsHovered()
            draw.RoundedBox(8, 0, 0, w, h, hov and C.txt or col)
            draw.SimpleText(label, "ICln_Sec", w * 0.5, h * 0.5, C.dark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            surface.PlaySound("UI/buttonclick.wav")
            if onClick then onClick() end
        end
        return b
    end

    net.Receive("IronCleaner_Open", function()
        local len = net.ReadUInt(16)
        if not len or len == 0 or len > 60000 then return end
        local json = util.Decompress(net.ReadData(len))
        local st = json and util.JSONToTable(json)
        if not istable(st) then return end

        if IsValid(cleanerFrame) then cleanerFrame:Remove() end
        local fw, fh = math.min(820, ScrW() - 40), math.min(580, ScrH() - 40)
        local f = vgui.Create("DFrame")
        cleanerFrame = f
        f:SetSize(fw, fh); f:Center(); f:SetTitle(""); f:ShowCloseButton(false); f:MakePopup()
        f:DockPadding(14, 76, 14, 14)

        f.Paint = function(self, w, h)
            Derma_DrawBackgroundBlur(self, self.m_fCreateTime)
            draw.RoundedBox(14, 0, 0, w, h, C.bg)
            draw.RoundedBoxEx(14, 0, 0, w, 64, C.hdr, true, true, false, false)
            surface.SetDrawColor(C.cyan); surface.DrawRect(0, 62, w, 2)
            surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText("ОЧИСТКА ПРОПОВ IRONCLAD (!op)", "ICln_Title", 18, 24, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(string.format("Пропов игроков: %d  |  Бесхозных: %d  |  PermaProps защищены", tonumber(st.total) or 0, tonumber(st.orphans) or 0),
                "ICln_Small", 18, 46, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local bBack = vgui.Create("DButton", f)
        bBack:SetSize(148, 34); bBack:SetPos(fw - 204, 15); bBack:SetText(""); bBack:SetCursor("hand")
        bBack.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, self:IsHovered() and C.cyan or C.card)
            surface.SetDrawColor(C.cyan); surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText("<- В ХАБ [F7]", "ICln_Sec", w * 0.5, h * 0.5, self:IsHovered() and C.dark or C.cyan, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        bBack.DoClick = function() f:Close(); RunConsoleCommand("ironclad_hub") end

        local bX = vgui.Create("DButton", f)
        bX:SetSize(36, 34); bX:SetPos(fw - 48, 15); bX:SetText("X"); bX:SetFont("ICln_Sec"); bX:SetTextColor(C.txt)
        bX.Paint = function(self, w, h) draw.RoundedBox(8, 0, 0, w, h, self:IsHovered() and C.red or C.card) end
        bX.DoClick = function() f:Close() end

        local split = vgui.Create("DPanel", f)
        split:Dock(FILL); split.Paint = function() end

        local left = vgui.Create("DScrollPanel", split)
        local right = vgui.Create("DPanel", split)
        right.Paint = function(_, w, h)
            draw.RoundedBox(10, 0, 0, w, h, C.card)
            surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)
        end
        right:DockPadding(14, 14, 14, 14)

        split.PerformLayout = function(_, w, h)
            local lw = math.floor(w * 0.54)
            left:SetPos(0, 0); left:SetSize(lw, h)
            right:SetPos(lw + 12, 0); right:SetSize(w - lw - 12, h)
        end

        local selPly = (st.players and st.players[1]) or nil

        local lblSel = vgui.Create("DLabel", right)
        lblSel:Dock(TOP); lblSel:SetTall(26); lblSel:SetFont("ICln_Sec"); lblSel:SetTextColor(C.gold)
        lblSel:SetText("Выбран: " .. (selPly and (selPly.nick .. " (" .. selPly.cnt .. " шт.)") or "Никто"))

        local lblR = vgui.Create("DLabel", right)
        lblR:Dock(TOP); lblR:SetTall(20); lblR:DockMargin(0, 10, 0, 2); lblR:SetFont("ICln_Small"); lblR:SetTextColor(C.muted)
        lblR:SetText("Причина очистки (необязательно):")

        local eReason = vgui.Create("DTextEntry", right)
        eReason:Dock(TOP); eReason:SetTall(36); eReason:DockMargin(0, 0, 0, 12); eReason:SetFont("ICln_Body")
        eReason:SetPlaceholderText("Например: проп-спам / лаги")
        eReason:SetTextColor(C.txt); eReason:SetCursorColor(C.cyan)
        eReason.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, C.inp)
            surface.SetDrawColor(self:HasFocus() and C.cyan or C.border)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            self:DrawTextEntryText(C.txt, C.cyanS, C.cyan)
        end

        local bDelOne = MakeBtn(right, "УДАЛИТЬ ПРОПЫ ВЫБРАННОГО ИГРОКА", C.red, function()
            if not selPly then return end
            SendAct({ act = "clear_player", sid = selPly.sid, reason = eReason:GetValue() })
        end)
        bDelOne:Dock(TOP); bDelOne:SetTall(44); bDelOne:DockMargin(0, 0, 0, 10)

        local bOrph = MakeBtn(right, "УДАЛИТЬ БЕСХОЗНЫЕ ПРОПЫ И ДЕКАЛИ", C.gold, function()
            SendAct({ act = "clear_orphans" })
        end)
        bOrph:Dock(TOP); bOrph:SetTall(42); bOrph:DockMargin(0, 0, 0, 10)

        local bAll = MakeBtn(right, "ОЧИСТИТЬ ВСЮ КАРТУ (БЕЗ PERMAPROPS)", C.cyan, function()
            Derma_Query("Удалить ВСЕ пропы игроков на карте? PermaProps останутся целыми.", "Подтверждение очистки",
                "Да, очистить", function() SendAct({ act = "clear_all", reason = eReason:GetValue() }) end,
                "Отмена")
        end)
        bAll:Dock(TOP); bAll:SetTall(42); bAll:DockMargin(0, 0, 0, 10)

        local bRef = MakeBtn(right, "ОБНОВИТЬ СПИСОК И СЧЁТЧИКИ", C.green, function()
            SendAct({ act = "refresh" })
        end)
        bRef:Dock(BOTTOM); bRef:SetTall(38)

        for _, p in ipairs(st.players or {}) do
            local row = vgui.Create("DButton", left)
            row:Dock(TOP); row:SetTall(52); row:DockMargin(0, 0, 6, 6); row:SetText(""); row:SetCursor("hand")
            row.Paint = function(self, w, h)
                local isS = (selPly and selPly.sid == p.sid)
                draw.RoundedBox(8, 0, 0, w, h, isS and C.cardH or (self:IsHovered() and C.cardH or C.card))
                if isS then surface.SetDrawColor(C.cyan); surface.DrawOutlinedRect(0, 0, w, h, 2) end
                draw.SimpleText(tostring(p.nick) .. " [" .. tostring(p.group) .. "]", "ICln_Sec", 12, 17, isS and C.cyan or C.txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText("Объектов на карте: " .. tostring(p.cnt), "ICln_Small", 12, 37, (p.cnt > 0) and C.gold or C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            row.DoClick = function()
                selPly = p
                lblSel:SetText("Выбран: " .. p.nick .. " (" .. p.cnt .. " шт.)")
                surface.PlaySound("UI/buttonclick.wav")
            end
        end
    end)
end
