-- oink.industries
-- lua source: addons/snejki2909076505/lua/autorun/sh_sbw_neon_config.lua
-- ============================================================================
-- IRONCLAD SNOWBALLS ULTIMATE - МЕНЮ !снег (ГЛОБАЛЬНО ВСЕМ + ЛИЧНО ДЕДУШКЕ)
-- Путь: addons/snejki2909076505/lua/autorun/sh_sbw_neon_config.lua
-- Команды: !снег, /снег, !snow, sbw_menu (только SuperAdmin / Дедушка)
-- ============================================================================

AddCSLuaFile()

_G.SBWNeon = _G.SBWNeon or {}
SBWNeon.Version = "2.0.0 IRONCLAD SNOW"

SBWNeon.OwnerSteamIDs = {
    ["STEAM_0:1:381031819"] = true,
    ["STEAM_0:0:538740715"] = true,
}

function SBWNeon.IsSuperOwner(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if SBWNeon.OwnerSteamIDs[ply:SteamID()] or ply:IsSuperAdmin() then return true end
    return string.lower(tostring(ply:GetUserGroup() or "")) == "superadmin"
end

SBWNeon.Effects = {
    { id = "none",      name = "Без доп. эффекта (обычный снег)" },
    { id = "neon",      name = "Неоновый шлейф за снежком" },
    { id = "neon_glow", name = "Неоновый шлейф + яркий свет в полёте" },
    { id = "fire",      name = "Огненный снежок (пламя + поджог)" },
    { id = "frost",     name = "Ледяной кристалл (морозные искры)" },
    { id = "rainbow",   name = "Киберпанк-RGB (радужный перелив)" },
    { id = "lightning", name = "Электрический заряд (искры молнии)" },
}

SBWNeon.DefaultGlobal = {
    snowDamage   = 35,
    iceDamage    = 55,
    cooldown     = 0.60,
    pushForce    = 250,
    speedMult    = 1.00,
    effect       = "neon_glow",
    colorR       = 0,
    colorG       = 190,
    colorB       = 255,
    explosive    = false,
    screenSplash = true,
    giveSound    = true,
}

SBWNeon.DefaultPersonal = {
    enabled      = false,
    snowDamage   = 45,
    iceDamage    = 75,
    cooldown     = 0.35,
    pushForce    = 320,
    speedMult    = 1.15,
    effect       = "neon_glow",
    colorR       = 190,
    colorG       = 60,
    colorB       = 255,
    explosive    = false,
}

local function SanitizeProfile(raw, def, isPersonal)
    local out = table.Copy(def)
    if not istable(raw) then return out end
    if isPersonal then out.enabled = tobool(raw.enabled) end
    out.snowDamage = math.Clamp(math.floor(tonumber(raw.snowDamage) or def.snowDamage), 0, 200)
    out.iceDamage  = math.Clamp(math.floor(tonumber(raw.iceDamage) or def.iceDamage), 0, 250)
    out.cooldown   = math.Clamp(math.Round(tonumber(raw.cooldown) or def.cooldown, 2), 0.25, 3.0)
    out.pushForce  = math.Clamp(math.floor(tonumber(raw.pushForce) or def.pushForce), 0, 800)
    out.speedMult  = math.Clamp(math.Round(tonumber(raw.speedMult) or def.speedMult, 2), 0.5, 2.0)
    out.colorR     = math.Clamp(math.floor(tonumber(raw.colorR) or def.colorR), 0, 255)
    out.colorG     = math.Clamp(math.floor(tonumber(raw.colorG) or def.colorG), 0, 255)
    out.colorB     = math.Clamp(math.floor(tonumber(raw.colorB) or def.colorB), 0, 255)
    out.explosive  = tobool(raw.explosive)
    if not isPersonal then
        out.screenSplash = (raw.screenSplash ~= nil) and tobool(raw.screenSplash) or def.screenSplash
        out.giveSound    = (raw.giveSound ~= nil) and tobool(raw.giveSound) or def.giveSound
    end
    local validFx = false
    local eff = tostring(raw.effect or def.effect)
    for i = 1, #SBWNeon.Effects do
        if SBWNeon.Effects[i].id == eff then validFx = true; break end
    end
    out.effect = validFx and eff or def.effect
    return out
end

if SERVER then
    util.AddNetworkString("SBWNeon_OpenMenu")
    util.AddNetworkString("SBWNeon_SaveConfig")
    util.AddNetworkString("SBWNeon_Notify")

    sql.Query([[
        CREATE TABLE IF NOT EXISTS sbw_neon_settings (
            cfg_key TEXT PRIMARY KEY,
            cfg_json TEXT NOT NULL
        )
    ]])

    SBWNeon.Global   = table.Copy(SBWNeon.DefaultGlobal)
    SBWNeon.Personal = {} -- [SteamID] = profile

    local function LoadAllSettings()
        local gJson = sql.QueryValue("SELECT cfg_json FROM sbw_neon_settings WHERE cfg_key = 'global'")
        if isstring(gJson) and gJson ~= "" then
            SBWNeon.Global = SanitizeProfile(util.JSONToTable(gJson), SBWNeon.DefaultGlobal, false)
        end

        SBWNeon.Personal = {}
        local rows = sql.Query("SELECT cfg_key, cfg_json FROM sbw_neon_settings WHERE cfg_key LIKE 'ply_%'")
        if istable(rows) then
            for i = 1, #rows do
                local sid = string.sub(tostring(rows[i].cfg_key or ""), 5)
                if sid ~= "" and isstring(rows[i].cfg_json) then
                    SBWNeon.Personal[sid] = SanitizeProfile(util.JSONToTable(rows[i].cfg_json), SBWNeon.DefaultPersonal, true)
                end
            end
        end
    end
    LoadAllSettings()

    -- Возвращает активный профиль для конкретного игрока (личный Дедушки, если включён, иначе глобальный!)
    function SBWNeon.GetProfileFor(ply)
        if IsValid(ply) and ply:IsPlayer() and SBWNeon.IsSuperOwner(ply) then
            local p = SBWNeon.Personal[ply:SteamID()]
            if istable(p) and p.enabled then
                return p
            end
        end
        return SBWNeon.Global
    end

    local function Notify(ply, msg, isErr)
        if not IsValid(ply) then return end
        net.Start("SBWNeon_Notify")
            net.WriteString(tostring(msg or ""))
            net.WriteBool(tobool(isErr))
        net.Send(ply)
    end

    function SBWNeon.OpenMenu(ply)
        if not IsValid(ply) or not SBWNeon.IsSuperOwner(ply) then
            Notify(ply, "Меню настройки снежков !снег доступно только SuperAdmin / Дедушке!", true)
            return
        end
        local sid = ply:SteamID()
        local pCfg = SBWNeon.Personal[sid] or table.Copy(SBWNeon.DefaultPersonal)
        local payload = { global = SBWNeon.Global, personal = pCfg }
        local comp = util.Compress(util.TableToJSON(payload) or "{}")
        if not comp or #comp > 32768 then return end
        net.Start("SBWNeon_OpenMenu")
            net.WriteUInt(#comp, 16)
            net.WriteData(comp, #comp)
        net.Send(ply)
    end

    net.Receive("SBWNeon_SaveConfig", function(_, ply)
        if not IsValid(ply) or not SBWNeon.IsSuperOwner(ply) then return end

        local now = CurTime()
        ply._sbwNetCD = ply._sbwNetCD or 0
        if ply._sbwNetCD > now then return end
        ply._sbwNetCD = now + 0.3

        local len = net.ReadUInt(16)
        if not len or len == 0 or len > 16384 then return end
        local json = util.Decompress(net.ReadData(len))
        local data = json and util.JSONToTable(json)
        if not istable(data) then return end

        local mode = tostring(data.mode or "global")
        if mode == "global" then
            SBWNeon.Global = SanitizeProfile(data.cfg, SBWNeon.DefaultGlobal, false)
            sql.Query(string.format(
                "REPLACE INTO sbw_neon_settings (cfg_key, cfg_json) VALUES ('global', %s)",
                sql.SQLStr(util.TableToJSON(SBWNeon.Global) or "{}")
            ))
            Notify(ply, "Глобальные настройки снежков сохранены для всего сервера!", false)
        elseif mode == "personal" then
            local sid = ply:SteamID()
            SBWNeon.Personal[sid] = SanitizeProfile(data.cfg, SBWNeon.DefaultPersonal, true)
            sql.Query(string.format(
                "REPLACE INTO sbw_neon_settings (cfg_key, cfg_json) VALUES (%s, %s)",
                sql.SQLStr("ply_" .. sid), sql.SQLStr(util.TableToJSON(SBWNeon.Personal[sid]) or "{}")
            ))
            Notify(ply, "Личные настройки твоих снежков сохранены!", false)
        end
    end)

    concommand.Add("sbw_menu", function(ply) SBWNeon.OpenMenu(ply) end)
    hook.Add("PlayerSay", "SBWNeon_ChatOpen", function(ply, text)
        if not IsValid(ply) then return end
        local low = string.lower(string.Trim(text or ""))
        if low == "!снег" or low == "/снег" or low == "!снежки" or low == "!snow" then
            SBWNeon.OpenMenu(ply)
            return ""
        end
    end)
end

-- ============================================================================
-- CLIENT: КРАСИВОЕ НЕОНОВОЕ МЕНЮ !снег (ГЛОБАЛЬНО ВСЕМ / ЛИЧНО МНЕ)
-- ============================================================================
if CLIENT then
    surface.CreateFont("SBW_Title", { font = "Roboto", size = 22, weight = 900, extended = true, antialias = true })
    surface.CreateFont("SBW_Sec",   { font = "Roboto", size = 15, weight = 800, extended = true, antialias = true })
    surface.CreateFont("SBW_Body",  { font = "Roboto", size = 14, weight = 500, extended = true, antialias = true })
    surface.CreateFont("SBW_Small", { font = "Roboto", size = 12, weight = 500, extended = true, antialias = true })

    local C = {
        bg      = Color(9, 13, 24, 250),
        hdr     = Color(15, 21, 38, 255),
        card    = Color(19, 27, 48, 246),
        cardH   = Color(28, 40, 68, 252),
        inp     = Color(12, 17, 30, 255),
        border  = Color(48, 66, 108, 200),
        cyan    = Color(0, 218, 255, 255),
        gold    = Color(255, 198, 48, 255),
        green   = Color(42, 232, 138, 255),
        red     = Color(255, 72, 92, 255),
        purple  = Color(195, 95, 255, 255),
        txt     = Color(242, 246, 255, 255),
        muted   = Color(155, 176, 210, 255),
        dark    = Color(10, 14, 26, 255),
    }

    local QUICK_COLS = {
        { "Синий Неон", 0,   140, 255 },
        { "Циан",       0,   230, 255 },
        { "Фиолет",     195, 70,  255 },
        { "Красный",    255, 50,  80  },
        { "Золотой",    255, 200, 40  },
        { "Зелёный",    40,  235, 130 },
        { "Белый",      255, 255, 255 },
    }

    net.Receive("SBWNeon_Notify", function()
        local msg = net.ReadString()
        local isErr = net.ReadBool()
        chat.AddText(C.cyan, "[СНЕЖКИ !снег] ", isErr and C.red or C.green, msg)
        surface.PlaySound(isErr and "buttons/button10.wav" or "buttons/button14.wav")
    end)

    local sbwFrame = nil

    local function SendSave(mode, cfgTbl)
        local comp = util.Compress(util.TableToJSON({ mode = mode, cfg = cfgTbl }) or "{}")
        if not comp or #comp > 16384 then return end
        net.Start("SBWNeon_SaveConfig")
            net.WriteUInt(#comp, 16)
            net.WriteData(comp, #comp)
        net.SendToServer()
    end

    net.Receive("SBWNeon_OpenMenu", function()
        local len = net.ReadUInt(16)
        if not len or len == 0 or len > 32768 then return end
        local st = util.JSONToTable(util.Decompress(net.ReadData(len)) or "{}")
        if not istable(st) then return end

        local gCfg = table.Copy(st.global or SBWNeon.DefaultGlobal)
        local pCfg = table.Copy(st.personal or SBWNeon.DefaultPersonal)

        if IsValid(sbwFrame) then sbwFrame:Remove() end
        local fw, fh = math.min(820, ScrW() - 36), math.min(700, ScrH() - 36)
        local f = vgui.Create("DFrame")
        sbwFrame = f
        f:SetSize(fw, fh); f:Center(); f:SetTitle(""); f:ShowCloseButton(false); f:MakePopup()
        f:DockPadding(14, 74, 14, 14)

        f.Paint = function(self, w, h)
            Derma_DrawBackgroundBlur(self, self.m_fCreateTime)
            draw.RoundedBox(14, 0, 0, w, h, C.bg)
            draw.RoundedBoxEx(14, 0, 0, w, 64, C.hdr, true, true, false, false)
            surface.SetDrawColor(C.cyan); surface.DrawRect(0, 62, w, 2)
            surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText("НАСТРОЙКА СНЕЖКОВ IRONCLAD (!снег)", "SBW_Title", 18, 24, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Бесконечные снежки | Урон | Анти-спам КД | Неоновые эффекты и RGB", "SBW_Small", 18, 46, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local bX = vgui.Create("DButton", f)
        bX:SetSize(36, 34); bX:SetPos(fw - 48, 15); bX:SetText("X"); bX:SetFont("SBW_Sec"); bX:SetTextColor(C.txt)
        bX.Paint = function(s, w, h) draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C.red or C.card) end
        bX.DoClick = function() f:Close() end

        local nav = vgui.Create("DPanel", f); nav:Dock(TOP); nav:SetTall(38); nav:DockMargin(0, 0, 0, 10); nav.Paint = function() end
        local body = vgui.Create("DPanel", f); body:Dock(FILL); body.Paint = function() end

        local curTab = 1
        local BuildBody

        local function MkTab(lbl, idx, col)
            local b = vgui.Create("DButton", nav)
            b:Dock(LEFT); b:SetWide(300); b:DockMargin(0, 0, 10, 0); b:SetText(""); b:SetCursor("hand")
            b.Paint = function(s, w, h)
                local act = (curTab == idx)
                draw.RoundedBox(8, 0, 0, w, h, act and C.cardH or C.card)
                surface.SetDrawColor(act and col or C.muted); surface.DrawRect(8, h - 3, w - 16, act and 3 or 1)
                draw.SimpleText(lbl, "SBW_Sec", w * 0.5, h * 0.5, act and col or C.txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function() curTab = idx; BuildBody(); surface.PlaySound("UI/buttonclick.wav") end
        end

        MkTab("ГЛОБАЛЬНО ВСЕМ НА СЕРВЕРЕ", 1, C.cyan)
        MkTab("ЛИЧНО МОИ СНЕЖКИ (SUPERADMIN)", 2, C.purple)

        BuildBody = function()
            body:Clear()
            local isPers = (curTab == 2)
            local cfg = isPers and pCfg or gCfg
            local acc = isPers and C.purple or C.cyan

            local scroll = vgui.Create("DScrollPanel", body)
            scroll:Dock(FILL)

            local function AddToggle(title, desc, key)
                local b = vgui.Create("DButton", scroll)
                b:Dock(TOP); b:SetTall(48); b:DockMargin(0, 0, 6, 6); b:SetText(""); b:SetCursor("hand")
                b.Paint = function(s, w, h)
                    local on = cfg[key] == true
                    draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C.cardH or C.card)
                    surface.SetDrawColor(on and C.green or C.border); surface.DrawRect(0, 0, 4, h)
                    draw.SimpleText(title, "SBW_Sec", 14, 16, on and C.green or C.txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(desc, "SBW_Small", 14, 34, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.RoundedBox(6, w - 78, 10, 64, 28, on and C.green or C.hdr)
                    draw.SimpleText(on and "ВКЛ" or "ВЫКЛ", "SBW_Sec", w - 46, 24, on and C.dark or C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                b.DoClick = function() cfg[key] = not cfg[key]; surface.PlaySound("UI/buttonclick.wav") end
            end

            local function AddSlider(title, key, minV, maxV, dec)
                local p = vgui.Create("DPanel", scroll)
                p:Dock(TOP); p:SetTall(56); p:DockMargin(0, 0, 6, 6); p:DockPadding(14, 22, 14, 4)
                p.Paint = function(_, w, h)
                    draw.RoundedBox(8, 0, 0, w, h, C.card)
                    draw.SimpleText(title .. ": " .. tostring(cfg[key]), "SBW_Small", 14, 11, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                local sl = vgui.Create("DNumSlider", p)
                sl:Dock(FILL); sl:SetText(""); sl:SetMin(minV); sl:SetMax(maxV); sl:SetDecimals(dec or 0)
                sl:SetValue(tonumber(cfg[key]) or minV)
                sl.Label:SetWide(0); sl.TextArea:SetTextColor(acc)
                sl.OnValueChanged = function(_, v)
                    cfg[key] = (dec and dec > 0) and math.Round(v, dec) or math.floor(v)
                end
            end

            if isPers then
                AddToggle("Активировать мои личные настройки снежков", "Твои снежки будут использовать отдельный цвет, эффект, урон и КД", "enabled")
            end

            -- Выбор визуального эффекта
            local fxCard = vgui.Create("DPanel", scroll)
            fxCard:Dock(TOP); fxCard:SetTall(66); fxCard:DockMargin(0, 0, 6, 6); fxCard:DockPadding(14, 26, 14, 8)
            fxCard.Paint = function(_, w, h)
                draw.RoundedBox(8, 0, 0, w, h, C.card)
                draw.SimpleText("Визуальный эффект летящего снежка:", "SBW_Sec", 14, 14, acc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            local cbFx = vgui.Create("DComboBox", fxCard)
            cbFx:Dock(FILL); cbFx:SetSortItems(false); cbFx:SetFont("SBW_Body"); cbFx:SetTextColor(C.txt)
            cbFx.Paint = function(_, w, h)
                draw.RoundedBox(6, 0, 0, w, h, C.inp)
                surface.SetDrawColor(acc); surface.DrawOutlinedRect(0, 0, w, h, 1)
            end
            for i = 1, #SBWNeon.Effects do
                local ef = SBWNeon.Effects[i]
                cbFx:AddChoice(ef.name, ef.id, ef.id == cfg.effect)
            end
            cbFx.OnSelect = function(_, _, _, val) cfg.effect = val or "neon_glow" end

            -- Выбор RGB цвета шлейфа и света
            local colCard = vgui.Create("DPanel", scroll)
            colCard:Dock(TOP); colCard:SetTall(235); colCard:DockMargin(0, 0, 6, 6); colCard:DockPadding(14, 28, 14, 10)
            colCard.Paint = function(_, w, h)
                draw.RoundedBox(8, 0, 0, w, h, C.card)
                draw.SimpleText("Цвет неонового шлейфа и света (RGB):", "SBW_Sec", 14, 14, acc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            local qRow = vgui.Create("DPanel", colCard)
            qRow:Dock(TOP); qRow:SetTall(28); qRow:DockMargin(0, 0, 0, 8); qRow.Paint = function() end

            local mixer = vgui.Create("DColorMixer", colCard)
            mixer:Dock(FILL); mixer:SetPalette(true); mixer:SetAlphaBar(false); mixer:SetWangs(true)
            mixer:SetColor(Color(cfg.colorR or 0, cfg.colorG or 190, cfg.colorB or 255))
            mixer.ValueChanged = function(_, c)
                if not c then return end
                cfg.colorR, cfg.colorG, cfg.colorB = math.floor(c.r), math.floor(c.g), math.floor(c.b)
            end

            local qBtns = {}
            for i = 1, #QUICK_COLS do
                local qc = QUICK_COLS[i]
                local qCol = Color(qc[2], qc[3], qc[4])
                local qb = vgui.Create("DButton", qRow)
                qb:SetText(""); qb:SetCursor("hand")
                qb.Paint = function(_, w, h)
                    draw.RoundedBox(5, 0, 0, w, h, qCol)
                    draw.SimpleText(qc[1], "SBW_Small", w * 0.5, h * 0.5, C.dark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                qb.DoClick = function()
                    cfg.colorR, cfg.colorG, cfg.colorB = qc[2], qc[3], qc[4]
                    mixer:SetColor(qCol)
                    surface.PlaySound("UI/buttonclick.wav")
                end
                qBtns[i] = qb
            end
            qRow.PerformLayout = function(_, w, h)
                local n = #qBtns
                local bw = math.floor((w - (n - 1) * 5) / n)
                for i = 1, n do
                    qBtns[i]:SetPos((i - 1) * (bw + 5), 0)
                    qBtns[i]:SetSize((i == n) and (w - (i - 1) * (bw + 5)) or bw, h)
                end
            end

            -- Параметры урона, КД, отдачи и скорости
            AddSlider("Урон обычного снежка (HP)", "snowDamage", 0, 200, 0)
            AddSlider("Урон ледяного шара (HP)", "iceDamage", 0, 250, 0)
            AddSlider("Кулдаун (КД) между бросками (сек, анти-спам)", "cooldown", 0.25, 3.0, 2)
            AddSlider("Сила отталкивания при попадании", "pushForce", 0, 800, 0)
            AddSlider("Множитель скорости / дальности полёта", "speedMult", 0.5, 2.0, 2)

            AddToggle("Взрывные снежки (взрыв при попадании)", "Создаёт небольшой взрыв при столкновении снежка", "explosive")
            if not isPers then
                AddToggle("Эффект снега на экране при попадании", "Показывает снежный брызг на экране цели", "screenSplash")
                AddToggle("Звук колокольчика при доставании", "Проигрывает зимний звук при выборе снежков", "giveSound")
            end

            -- Кнопка сохранения внизу
            local bSave = vgui.Create("DButton", body)
            bSave:Dock(BOTTOM); bSave:SetTall(44); bSave:DockMargin(0, 8, 0, 0); bSave:SetText(""); bSave:SetCursor("hand")
            bSave.Paint = function(s, w, h)
                draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and C.txt or C.green)
                draw.SimpleText(isPers and "СОХРАНИТЬ МОИ ЛИЧНЫЕ НАСТРОЙКИ СНЕЖКОВ" or "СОХРАНИТЬ И ПРИМЕНИТЬ ВСЕМ НА СЕРВЕРЕ",
                    "SBW_Sec", w * 0.5, h * 0.5, C.dark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            bSave.DoClick = function()
                SendSave(isPers and "personal" or "global", cfg)
                surface.PlaySound("buttons/button14.wav")
            end
        end

        BuildBody()
    end)
end

