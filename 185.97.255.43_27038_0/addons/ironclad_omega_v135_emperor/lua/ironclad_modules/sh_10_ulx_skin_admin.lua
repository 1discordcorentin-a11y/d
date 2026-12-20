-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_10_ulx_skin_admin.lua
-- ============================================================================
-- IRONCLAD OMEGA - МЕНЕДЖЕР СКИНОВ И ЧЁРНЫЙ СПИСОК V3.0 NEON
-- Команды: !скины, !skins, ironclad_open_skins
-- Исправления V3.0:
--   1. Железная фиксация принудительного скина (SQLite ironskins_forced +
--      перехват PlayerSetModel/PlayerSpawn/2s контроль) - скин не слетает!
--   2. Полная поддержка Workshop-скинов: читает реальный скин с игрока
--      (GetModel + cl_playermodel) и показывает все установленные модели
--      сервера из player_manager.AllValidModels() с живым поиском и 3D-превью!
--   3. Занесение в ЧС именно реального скина Workshop, а не стоковой заглушки!
-- ============================================================================

AddCSLuaFile()

_G.IronSkins = _G.IronSkins or {}
IronSkins.Version = "3.0.0 IRONCLAD NEON"

IronSkins.OwnerSteamIDs = {
    ["STEAM_0:1:381031819"] = true,
    ["STEAM_0:0:538740715"] = true,
}

IronSkins.AdminRanks = {
    ["superadmin"] = true,
    ["ga"]         = true,
    ["admin"]      = true,
    ["operator"]   = true,
}

IronSkins.SafeFallbackModel = "models/player/kleiner.mdl"

IronSkins.Presets = {
    { name = "Кляйнер (Стандарт)",   mdl = "models/player/kleiner.mdl" },
    { name = "Аликс Вэнс",           mdl = "models/player/alyx.mdl" },
    { name = "Барни Калхаун",        mdl = "models/player/barney.mdl" },
    { name = "G-Man",                mdl = "models/player/gman_high.mdl" },
    { name = "Комбайн Солдат",       mdl = "models/player/combine_soldier.mdl" },
    { name = "Комбайн Элита",        mdl = "models/player/combine_super_soldier.mdl" },
    { name = "Метрокоп",             mdl = "models/player/police.mdl" },
    { name = "Повстанец (Медик)",    mdl = "models/player/group03m/male_07.mdl" },
    { name = "Повстанец (Девушка)",  mdl = "models/player/group03/female_01.mdl" },
    { name = "Одесса Кэббедж",       mdl = "models/player/odessa.mdl" },
}

function IronSkins.IsAdmin(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if IronSkins.OwnerSteamIDs[ply:SteamID()] or ply:IsSuperAdmin() then return true end
    return IronSkins.AdminRanks[string.lower(tostring(ply:GetUserGroup() or ""))] == true
end

function IronSkins.NormalizeModel(mdl)
    local s = string.lower(string.Trim(tostring(mdl or "")))
    s = string.Replace(s, "\\", "/")
    return s
end

-- ============================================================================
-- SERVER: SQLITE ЧЁРНЫЙ СПИСОК + ПРИНУДИТЕЛЬНЫЕ СКИНЫ + WORKSHOP-ДЕТЕКТ
-- ============================================================================
if SERVER then
    util.AddNetworkString("IronSkins_Open")
    util.AddNetworkString("IronSkins_Action")
    util.AddNetworkString("IronSkins_Notify")

    sql.Query([[
        CREATE TABLE IF NOT EXISTS ironskins_blacklist (
            model TEXT PRIMARY KEY,
            reason TEXT NOT NULL DEFAULT 'Запрещено администрацией',
            added_by TEXT NOT NULL DEFAULT 'Admin',
            added_at INTEGER NOT NULL DEFAULT 0
        )
    ]])

    sql.Query([[
        CREATE TABLE IF NOT EXISTS ironskins_forced (
            sid TEXT PRIMARY KEY,
            model TEXT NOT NULL,
            set_by TEXT NOT NULL DEFAULT 'Admin',
            set_at INTEGER NOT NULL DEFAULT 0
        )
    ]])

    IronSkins.Blacklist = {}
    IronSkins.Forced    = {}

    local function LoadDB()
        IronSkins.Blacklist = {}
        local rows = sql.Query("SELECT * FROM ironskins_blacklist ORDER BY added_at DESC")
        if istable(rows) then
            for i = 1, #rows do
                local m = IronSkins.NormalizeModel(rows[i].model)
                if m ~= "" then
                    IronSkins.Blacklist[m] = {
                        model    = m,
                        reason   = tostring(rows[i].reason or "Запрещено"),
                        added_by = tostring(rows[i].added_by or "Admin"),
                        added_at = tonumber(rows[i].added_at) or 0
                    }
                end
            end
        end

        IronSkins.Forced = {}
        local frows = sql.Query("SELECT * FROM ironskins_forced")
        if istable(frows) then
            for i = 1, #frows do
                local sid = tostring(frows[i].sid or "")
                local m   = IronSkins.NormalizeModel(frows[i].model)
                if sid ~= "" and m ~= "" then
                    IronSkins.Forced[sid] = {
                        model  = m,
                        set_by = tostring(frows[i].set_by or "Admin"),
                        set_at = tonumber(frows[i].set_at) or 0
                    }
                end
            end
        end
    end
    LoadDB()

    local function Notify(ply, msg, isErr)
        if not IsValid(ply) then return end
        net.Start("IronSkins_Notify")
            net.WriteString(tostring(msg or ""))
            net.WriteBool(tobool(isErr))
        net.Send(ply)
    end

    -- Определяем реальный скин игрока (учитывает Workshop-модели из cl_playermodel / GetModel!)
    local function DetectRealPlayerModel(ply)
        if not IsValid(ply) then return IronSkins.SafeFallbackModel end
        local cur = IronSkins.NormalizeModel(ply:GetModel())
        local clName = string.Trim(tostring(ply:GetInfo("cl_playermodel") or ""))
        local clMdl = ""
        if clName ~= "" and player_manager and player_manager.TranslatePlayerModel then
            clMdl = IronSkins.NormalizeModel(player_manager.TranslatePlayerModel(clName))
        end

        -- Если на игроке видна реальная не-стоковая модель (вкл. Workshop) -> возвращаем её
        if cur ~= "" and cur ~= IronSkins.SafeFallbackModel and cur ~= "models/error.mdl" then
            return cur
        end
        -- Если GetModel вернул стоковую заглушку, но игрок выбрал Workshop-скин в cl_playermodel -> берём его!
        if clMdl ~= "" and clMdl ~= IronSkins.SafeFallbackModel and clMdl ~= "models/error.mdl" then
            return clMdl
        end
        return (cur ~= "" and cur) or IronSkins.SafeFallbackModel
    end

    local function ApplyModelHard(ply, mdl)
        if not IsValid(ply) or not mdl or mdl == "" then return end
        util.PrecacheModel(mdl)
        ply:SetModel(mdl)
        if ply.SetupHands then ply:SetupHands() end
    end

    local function EnforceSkinRules(ply, silent)
        if not IsValid(ply) or not ply:IsPlayer() then return false end
        local sid = ply:SteamID()

        -- 1. Принудительно выданный админом скин держится ЖЁСТКО!
        local forced = IronSkins.Forced[sid]
        if forced and forced.model ~= "" then
            local cur = IronSkins.NormalizeModel(ply:GetModel())
            if cur ~= forced.model then
                ApplyModelHard(ply, forced.model)
            end
            return true
        end

        -- 2. Чёрный список моделей (проверяем и GetModel, и cl_playermodel!)
        if IronSkins.OwnerSteamIDs[sid] then return false end
        local cur = IronSkins.NormalizeModel(ply:GetModel())
        local real = DetectRealPlayerModel(ply)
        local entry = IronSkins.Blacklist[cur] or IronSkins.Blacklist[real]
        if entry then
            if cur ~= IronSkins.SafeFallbackModel then
                ApplyModelHard(ply, IronSkins.SafeFallbackModel)
                if not silent then
                    Notify(ply, "Ваш скин в Чёрном списке (" .. entry.reason .. "). Установлена стандартная модель.", true)
                end
            end
            return true
        end
        return false
    end

    -- Перехват PlayerSetModel: возврат true блокирует перезапись скина стандартным Sandbox/Playermodel!
    hook.Add("PlayerSetModel", "IronSkins_EnforceOnSetModel", function(ply)
        if not IsValid(ply) then return end
        local sid = ply:SteamID()
        local forced = IronSkins.Forced[sid]
        if forced and forced.model ~= "" then
            ApplyModelHard(ply, forced.model)
            return true
        end
        timer.Simple(0.15, function() EnforceSkinRules(ply, false) end)
    end)

    hook.Add("PlayerSpawn", "IronSkins_EnforceOnSpawn", function(ply)
        timer.Simple(0.15, function() EnforceSkinRules(ply, true) end)
        timer.Simple(0.6,  function() EnforceSkinRules(ply, false) end)
    end)

    -- Контроль каждые 2 секунды (перебивает PointShop / Outfitter / Playermodel Selector!)
    timer.Create("IronSkins_PeriodicEnforce", 2, 0, function()
        if table.IsEmpty(IronSkins.Forced) and table.IsEmpty(IronSkins.Blacklist) then return end
        for _, ply in ipairs(player.GetHumans()) do
            EnforceSkinRules(ply, true)
        end
    end)

    function IronSkins.OpenMenu(ply)
        if not IsValid(ply) or not IronSkins.IsAdmin(ply) then
            Notify(ply, "Доступ к Менеджеру Скинов только для Администрации!", true)
            return
        end
        local plist = {}
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) then
                local sid = p:SteamID()
                local realMdl = DetectRealPlayerModel(p)
                local forced = IronSkins.Forced[sid]
                plist[#plist + 1] = {
                    sid       = sid,
                    nick      = p:Nick(),
                    group     = p:GetUserGroup() or "user",
                    mdl       = realMdl,
                    curMdl    = IronSkins.NormalizeModel(p:GetModel()),
                    isForced  = forced ~= nil,
                    forcedMdl = forced and forced.model or "",
                }
            end
        end
        local bl = {}
        for _, v in pairs(IronSkins.Blacklist) do
            bl[#bl + 1] = v
        end
        local comp = util.Compress(util.TableToJSON({ players = plist, blacklist = bl }) or "{}")
        if not comp then return end
        net.Start("IronSkins_Open")
            net.WriteUInt(#comp, 32)
            net.WriteData(comp, #comp)
        net.Send(ply)
    end

    net.Receive("IronSkins_Action", function(_, ply)
        if not IsValid(ply) or not IronSkins.IsAdmin(ply) then return end

        local now = CurTime()
        ply._ironcladNetCD = ply._ironcladNetCD or {}
        if (ply._ironcladNetCD["IronSkins_Action"] or 0) > now then return end
        ply._ironcladNetCD["IronSkins_Action"] = now + 0.25

        local len = net.ReadUInt(32)
        if not len or len == 0 or len > 32768 then return end
        local json = util.Decompress(net.ReadData(len))
        local data = json and util.JSONToTable(json)
        if not istable(data) then return end
        local act = tostring(data.act or "")

        local function FindBySID(sid)
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) and p:SteamID() == sid then return p end
            end
            return nil
        end

        if act == "set_skin" then
            local target = FindBySID(tostring(data.sid or ""))
            local mdl = IronSkins.NormalizeModel(data.mdl)
            if not IsValid(target) then Notify(ply, "Игрок не найден!", true) return end
            if mdl == "" or not string.EndsWith(mdl, ".mdl") then
                Notify(ply, "Укажите корректный путь к .mdl модели!", true)
                return
            end
            if not util.IsValidModel(mdl) and not file.Exists(mdl, "GAME") then
                Notify(ply, "Модель не найдена на сервере: " .. mdl, true)
                return
            end
            if IronSkins.Blacklist[mdl] and not IronSkins.OwnerSteamIDs[ply:SteamID()] then
                Notify(ply, "Эта модель находится в Чёрном списке!", true)
                return
            end

            -- Сохраняем принудительный скин в SQLite, чтобы игрок не смог вернуть старый!
            sql.Query(string.format(
                "REPLACE INTO ironskins_forced (sid, model, set_by, set_at) VALUES (%s,%s,%s,%d)",
                sql.SQLStr(target:SteamID()), sql.SQLStr(mdl), sql.SQLStr(ply:Nick()), os.time()
            ))
            LoadDB()
            ApplyModelHard(target, mdl)
            Notify(ply, "Скин игрока " .. target:Nick() .. " ЖЁСТКО закреплён: " .. mdl, false)
            Notify(target, "Администратор " .. ply:Nick() .. " установил вам принудительный скин.", false)
            IronSkins.OpenMenu(ply)
            return
        end

        if act == "reset_skin" then
            local target = FindBySID(tostring(data.sid or ""))
            if not IsValid(target) then Notify(ply, "Игрок не найден!", true) return end
            sql.Query("DELETE FROM ironskins_forced WHERE sid=" .. sql.SQLStr(target:SteamID()))
            LoadDB()
            ApplyModelHard(target, IronSkins.SafeFallbackModel)
            Notify(ply, "Принудительный скин снят у " .. target:Nick() .. " (сброс на стандарт).", false)
            Notify(target, "Администратор " .. ply:Nick() .. " снял с вас ограничение скина.", false)
            IronSkins.OpenMenu(ply)
            return
        end

        if act == "ban_skin" then
            local mdl = IronSkins.NormalizeModel(data.mdl)
            local reason = string.sub(string.Trim(tostring(data.reason or "Запрещённый скин (лаги / хитбокс / неадекват)")), 1, 90)
            if mdl == "" or not string.EndsWith(mdl, ".mdl") then
                Notify(ply, "Укажите путь к .mdl модели для Чёрного списка!", true)
                return
            end
            if mdl == IronSkins.SafeFallbackModel then
                Notify(ply, "Нельзя запретить стандартную модель Кляйнера!", true)
                return
            end
            sql.Query(string.format(
                "REPLACE INTO ironskins_blacklist (model, reason, added_by, added_at) VALUES (%s,%s,%s,%d)",
                sql.SQLStr(mdl), sql.SQLStr(reason), sql.SQLStr(ply:Nick()), os.time()
            ))
            LoadDB()
            for _, p in ipairs(player.GetHumans()) do
                EnforceSkinRules(p, false)
            end
            Notify(ply, "Скин добавлен в Чёрный список: " .. mdl, false)
            IronSkins.OpenMenu(ply)
            return
        end

        if act == "unban_skin" then
            local mdl = IronSkins.NormalizeModel(data.mdl)
            if mdl ~= "" then
                sql.Query("DELETE FROM ironskins_blacklist WHERE model=" .. sql.SQLStr(mdl))
                LoadDB()
                Notify(ply, "Скин удалён из Чёрного списка: " .. mdl, false)
                IronSkins.OpenMenu(ply)
            end
            return
        end
    end)

    concommand.Add("ironclad_open_skins", function(ply) IronSkins.OpenMenu(ply) end)
    hook.Add("PlayerSay", "IronSkins_ChatOpen", function(ply, text)
        local low = string.lower(string.Trim(text or ""))
        if low == "!скины" or low == "!skins" or low == "!скин" or low == "/skins" then
            IronSkins.OpenMenu(ply)
            return ""
        end
    end)

    local function RegSkins()
        if _G.Ironclad and _G.Ironclad.RegisterModule then
            _G.Ironclad.RegisterModule("ulx_skins", {
                name = "Менеджер Скинов + Workshop + Блэклист V3.0",
                version = IronSkins.Version,
                author = "Ironclad"
            })
        end
    end
    hook.Add("Ironclad_CoreReady", "IronSkins_Register", RegSkins)
    timer.Simple(3, RegSkins)
end

-- ============================================================================
-- CLIENT: НЕОНОВОЕ МЕНЮ СКИНОВ + ВСЕ WORKSHOP-МОДЕЛИ + 3D-ПРЕВЬЮ + ЧС
-- ============================================================================
if CLIENT then
    surface.CreateFont("ISkin_Title", { font = "Roboto", size = 22, weight = 900, extended = true, antialias = true })
    surface.CreateFont("ISkin_Sec",   { font = "Roboto", size = 16, weight = 800, extended = true, antialias = true })
    surface.CreateFont("ISkin_Body",  { font = "Roboto", size = 14, weight = 500, extended = true, antialias = true })
    surface.CreateFont("ISkin_Btn",   { font = "Roboto", size = 14, weight = 800, extended = true, antialias = true })

    local C_BG   = Color(9, 13, 24, 248)
    local C_HDR  = Color(15, 21, 38, 255)
    local C_CARD = Color(19, 27, 48, 246)
    local C_HOV  = Color(29, 41, 70, 252)
    local C_INP  = Color(12, 17, 30, 255)
    local C_BDR  = Color(48, 66, 108, 200)
    local C_CYAN = Color(0, 218, 255, 255)
    local C_GOLD = Color(255, 198, 48, 255)
    local C_GRN  = Color(42, 232, 138, 255)
    local C_RED  = Color(255, 72, 92, 255)
    local C_PURP = Color(195, 95, 255, 255)
    local C_TXT  = Color(242, 246, 255, 255)
    local C_MUT  = Color(165, 185, 215, 255)
    local C_DRK  = Color(10, 14, 26, 255)

    local function SendAct(tbl)
        local comp = util.Compress(util.TableToJSON(tbl or {}) or "{}")
        if not comp then return end
        net.Start("IronSkins_Action")
            net.WriteUInt(#comp, 32)
            net.WriteData(comp, #comp)
        net.SendToServer()
    end

    net.Receive("IronSkins_Notify", function()
        local msg = net.ReadString()
        local isErr = net.ReadBool()
        chat.AddText(C_CYAN, "[СКИНЫ] ", isErr and C_RED or C_GRN, msg)
        surface.PlaySound(isErr and "buttons/button10.wav" or "buttons/button14.wav")
    end)

    local skinFrame = nil

    net.Receive("IronSkins_Open", function()
        local len = net.ReadUInt(32)
        if not len or len == 0 then return end
        local st = util.JSONToTable(util.Decompress(net.ReadData(len)) or "{}")
        if not istable(st) then return end

        if IsValid(skinFrame) then skinFrame:Remove() end
        local fw, fh = math.min(1080, ScrW() - 36), math.min(700, ScrH() - 36)
        local f = vgui.Create("DFrame")
        skinFrame = f
        f:SetSize(fw, fh); f:Center(); f:SetTitle(""); f:ShowCloseButton(false); f:MakePopup()
        f:DockPadding(14, 74, 14, 14)

        f.Paint = function(s, w, h)
            Derma_DrawBackgroundBlur(s, s.m_fCreateTime)
            draw.RoundedBox(14, 0, 0, w, h, C_BG)
            draw.RoundedBoxEx(14, 0, 0, w, 64, C_HDR, true, true, false, false)
            surface.SetDrawColor(C_CYAN); surface.DrawRect(0, 62, w, 2)
            draw.SimpleText("МЕНЕДЖЕР СКИНОВ + WORKSHOP + ЧЁРНЫЙ СПИСОК V3.0", "ISkin_Title", 18, 32, C_CYAN, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local bBack = vgui.Create("DButton", f)
        bBack:SetSize(152, 34); bBack:SetPos(fw - 208, 15); bBack:SetText(""); bBack:SetCursor("hand")
        bBack.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C_CYAN or C_CARD)
            surface.SetDrawColor(C_CYAN); surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText("<- В ХАБ [F7]", "ISkin_Btn", w / 2, h / 2, s:IsHovered() and C_DRK or C_CYAN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        bBack.DoClick = function() f:Close(); RunConsoleCommand("ironclad_hub") end

        local bX = vgui.Create("DButton", f)
        bX:SetSize(36, 34); bX:SetPos(fw - 48, 15); bX:SetText("X"); bX:SetFont("ISkin_Sec"); bX:SetTextColor(C_TXT)
        bX.Paint = function(s, w, h) draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C_RED or C_CARD) end
        bX.DoClick = function() f:Close() end

        local nav = vgui.Create("DPanel", f); nav:Dock(TOP); nav:SetTall(38); nav:DockMargin(0, 0, 0, 10); nav.Paint = function() end
        local body = vgui.Create("DPanel", f); body:Dock(FILL); body.Paint = function() end

        local tab = 1
        local selPly = (st.players and st.players[1]) or nil
        local Build

        local function MkTab(lbl, idx, col)
            local b = vgui.Create("DButton", nav)
            b:Dock(LEFT); b:SetWide(265); b:DockMargin(0, 0, 10, 0); b:SetText(""); b:SetCursor("hand")
            b.Paint = function(s, w, h)
                local act = (tab == idx)
                draw.RoundedBox(8, 0, 0, w, h, act and C_HOV or C_CARD)
                surface.SetDrawColor(act and col or C_MUT); surface.DrawRect(8, h - 3, w - 16, act and 3 or 1)
                draw.SimpleText(lbl, "ISkin_Btn", w / 2, h / 2, act and col or C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function() tab = idx; Build() end
        end

        MkTab("СМЕНА СКИНОВ + WORKSHOP", 1, C_CYAN)
        MkTab("ЧЁРНЫЙ СПИСОК (" .. #(st.blacklist or {}) .. ")", 2, C_RED)

        -- Собираем ВСЕ установленные модели сервера (включая Workshop!) один раз при открытии
        local allModels = {}
        local seen = {}
        for _, pr in ipairs(IronSkins.Presets) do
            local m = IronSkins.NormalizeModel(pr.mdl)
            seen[m] = true
            allModels[#allModels + 1] = { name = "[Стандарт] " .. pr.name, mdl = m }
        end
        if player_manager and player_manager.AllValidModels then
            local pmAll = player_manager.AllValidModels()
            local wsList = {}
            for mName, mPath in pairs(pmAll) do
                local m = IronSkins.NormalizeModel(mPath)
                if m ~= "" and not seen[m] then
                    seen[m] = true
                    wsList[#wsList + 1] = { name = tostring(mName), mdl = m }
                end
            end
            table.sort(wsList, function(a, b) return a.name < b.name end)
            for i = 1, #wsList do
                allModels[#allModels + 1] = wsList[i]
            end
        end

        Build = function()
            body:Clear()
            if tab == 1 then
                local left = vgui.Create("DScrollPanel", body)
                left:Dock(LEFT); left:SetWide(300); left:DockMargin(0, 0, 12, 0)

                local mid = vgui.Create("DPanel", body)
                mid:Dock(LEFT); mid:SetWide(240); mid:DockMargin(0, 0, 12, 0)
                mid.Paint = function(s, w, h)
                    draw.RoundedBox(10, 0, 0, w, h, C_CARD)
                    surface.SetDrawColor(C_BDR); surface.DrawOutlinedRect(0, 0, w, h, 1)
                end

                local mdlPreview = vgui.Create("DModelPanel", mid)
                mdlPreview:Dock(FILL)
                mdlPreview:SetFOV(42)
                mdlPreview:SetModel((selPly and selPly.mdl) or IronSkins.SafeFallbackModel)

                local right = vgui.Create("DPanel", body)
                right:Dock(FILL); right.Paint = function() end

                local lPath = vgui.Create("DLabel", right)
                lPath:Dock(TOP); lPath:SetTall(22); lPath:SetFont("ISkin_Sec"); lPath:SetTextColor(C_GOLD)
                lPath:SetText("Текущая / выбранная модель (.mdl):")

                local eMdl = vgui.Create("DTextEntry", right)
                eMdl:Dock(TOP); eMdl:SetTall(34); eMdl:DockMargin(0, 2, 0, 8); eMdl:SetFont("ISkin_Body")
                eMdl:SetText((selPly and selPly.mdl) or IronSkins.SafeFallbackModel)
                eMdl:SetTextColor(C_TXT); eMdl:SetCursorColor(C_CYAN)
                eMdl.Paint = function(s, w, h)
                    draw.RoundedBox(6, 0, 0, w, h, C_INP)
                    surface.SetDrawColor(s:HasFocus() and C_CYAN or C_BDR); surface.DrawOutlinedRect(0, 0, w, h, 1)
                    s:DrawTextEntryText(C_TXT, C_CYAN, C_CYAN)
                end
                eMdl.OnChange = function(s)
                    local v = string.Trim(s:GetValue() or "")
                    if v ~= "" and string.EndsWith(string.lower(v), ".mdl") then mdlPreview:SetModel(v) end
                end

                local function MkBtn(parent, txt, col, fn)
                    local b = vgui.Create("DButton", parent)
                    b:Dock(TOP); b:SetTall(36); b:DockMargin(0, 0, 0, 6); b:SetText(""); b:SetCursor("hand")
                    b.Paint = function(s, w, h)
                        draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C_TXT or col)
                        draw.SimpleText(txt, "ISkin_Btn", w / 2, h / 2, C_DRK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end
                    b.DoClick = fn
                    return b
                end

                MkBtn(right, "ЗАКРЕПИТЬ ЭТОТ СКИН ИГРОКУ (НЕ СЛЕТИТ!)", C_GRN, function()
                    if not selPly then return end
                    SendAct({ act = "set_skin", sid = selPly.sid, mdl = eMdl:GetValue() })
                end)

                MkBtn(right, "СНЯТЬ ПРИНУДИТЕЛЬНЫЙ СКИН / СБРОСИТЬ", C_CYAN, function()
                    if not selPly then return end
                    SendAct({ act = "reset_skin", sid = selPly.sid })
                end)

                MkBtn(right, "ЗАКИНУТЬ ТЕКУЩИЙ СКИН ИГРОКА В ЧЁРНЫЙ СПИСОК!", C_RED, function()
                    local m = string.Trim(eMdl:GetValue() or "")
                    if m == "" then return end
                    Derma_StringRequest("Блэклист скина", "Укажи причину блокировки модели:\n" .. m, "Сломанный хитбокс / лаги / запрещено", function(reason)
                        SendAct({ act = "ban_skin", mdl = m, reason = reason })
                    end)
                end)

                local lSearch = vgui.Create("DLabel", right)
                lSearch:Dock(TOP); lSearch:SetTall(22); lSearch:DockMargin(0, 6, 0, 2); lSearch:SetFont("ISkin_Sec"); lSearch:SetTextColor(C_PURP)
                lSearch:SetText("Все скины сервера и Workshop (" .. #allModels .. " шт.) - поиск:")

                local eSearch = vgui.Create("DTextEntry", right)
                eSearch:Dock(TOP); eSearch:SetTall(30); eSearch:DockMargin(0, 0, 0, 6); eSearch:SetFont("ISkin_Body")
                eSearch:SetPlaceholderText("Введите название модели или часть пути...")
                eSearch:SetTextColor(C_TXT); eSearch:SetCursorColor(C_PURP)
                eSearch.Paint = function(s, w, h)
                    draw.RoundedBox(6, 0, 0, w, h, C_INP)
                    surface.SetDrawColor(s:HasFocus() and C_PURP or C_BDR); surface.DrawOutlinedRect(0, 0, w, h, 1)
                    s:DrawTextEntryText(C_TXT, C_PURP, C_PURP)
                end

                local mdlScroll = vgui.Create("DScrollPanel", right)
                mdlScroll:Dock(FILL)

                local function RebuildModelList(filter)
                    mdlScroll:Clear()
                    local q = string.lower(string.Trim(filter or ""))
                    local shown = 0
                    for i = 1, #allModels do
                        local item = allModels[i]
                        if q == "" or string.find(string.lower(item.name), q, 1, true) or string.find(item.mdl, q, 1, true) then
                            shown = shown + 1
                            if shown > 80 then break end
                            local pb = vgui.Create("DButton", mdlScroll)
                            pb:Dock(TOP); pb:SetTall(32); pb:DockMargin(0, 0, 4, 4); pb:SetText(""); pb:SetCursor("hand")
                            pb.Paint = function(s, w, h)
                                draw.RoundedBox(6, 0, 0, w, h, s:IsHovered() and C_HOV or C_CARD)
                                draw.SimpleText(item.name, "ISkin_Body", 10, h / 2, C_TXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                            end
                            pb.DoClick = function()
                                eMdl:SetText(item.mdl)
                                mdlPreview:SetModel(item.mdl)
                                surface.PlaySound("UI/buttonclick.wav")
                            end
                        end
                    end
                end
                eSearch.OnChange = function(s) RebuildModelList(s:GetValue()) end
                RebuildModelList("")

                for _, p in ipairs(st.players or {}) do
                    local row = vgui.Create("DButton", left)
                    row:Dock(TOP); row:SetTall(62); row:DockMargin(0, 0, 6, 6); row:SetText(""); row:SetCursor("hand")
                    row.Paint = function(s, w, h)
                        local isS = (selPly and selPly.sid == p.sid)
                        draw.RoundedBox(8, 0, 0, w, h, isS and C_HOV or (s:IsHovered() and C_HOV or C_CARD))
                        if isS then surface.SetDrawColor(C_CYAN); surface.DrawOutlinedRect(0, 0, w, h, 2) end
                        local tag = p.isForced and " [ЗАКРЕПЛЁН]" or ""
                        draw.SimpleText(tostring(p.nick) .. " [" .. tostring(p.group) .. "]" .. tag, "ISkin_Btn", 10, 18, p.isForced and C_GOLD or (isS and C_CYAN or C_TXT), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        draw.SimpleText(string.GetFileFromFilename(tostring(p.mdl or "")), "ISkin_Body", 10, 42, C_MUT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    end
                    row.DoClick = function()
                        selPly = p
                        eMdl:SetText(p.mdl or "")
                        if p.mdl and p.mdl ~= "" then mdlPreview:SetModel(p.mdl) end
                        surface.PlaySound("UI/buttonclick.wav")
                    end
                end
            else
                local scroll = vgui.Create("DScrollPanel", body)
                scroll:Dock(FILL)
                local bl = st.blacklist or {}
                if #bl == 0 then
                    local emp = vgui.Create("DLabel", scroll)
                    emp:Dock(TOP); emp:SetTall(60); emp:SetFont("ISkin_Sec"); emp:SetTextColor(C_MUT); emp:SetContentAlignment(5)
                    emp:SetText("Чёрный список скинов пуст. Выбери игрока на первой вкладке и нажми «Закинуть в чёрный список».")
                    return
                end
                for _, item in ipairs(bl) do
                    local r = vgui.Create("DPanel", scroll)
                    r:Dock(TOP); r:SetTall(64); r:DockMargin(0, 0, 6, 8)
                    r.Paint = function(s, w, h)
                        draw.RoundedBox(8, 0, 0, w, h, C_CARD)
                        surface.SetDrawColor(C_RED); surface.DrawRect(0, 0, 4, h)
                        draw.SimpleText(tostring(item.model), "ISkin_Btn", 14, 20, C_RED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        draw.SimpleText("Причина: " .. tostring(item.reason) .. "  |  Добавил: " .. tostring(item.added_by), "ISkin_Body", 14, 44, C_MUT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    end
                    local bRem = vgui.Create("DButton", r)
                    bRem:Dock(RIGHT); bRem:SetWide(148); bRem:DockMargin(6, 12, 10, 12); bRem:SetText(""); bRem:SetCursor("hand")
                    bRem.Paint = function(s, w, h)
                        draw.RoundedBox(6, 0, 0, w, h, s:IsHovered() and C_TXT or C_GRN)
                        draw.SimpleText("РАЗБЛОКИРОВАТЬ", "ISkin_Btn", w / 2, h / 2, C_DRK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end
                    bRem.DoClick = function() SendAct({ act = "unban_skin", mdl = item.model }) end
                end
            end
        end

        Build()
    end)
end

