-- oink.industries
-- lua source: IC100_UI
if not CLIENT then return end
if _G._IRONCLAD_UI_V100_LOADED then return end
_G._IRONCLAD_UI_V100_LOADED = true

-- Крупные, четкие, легко читаемые шрифты
surface.CreateFont("IC9_Hero",   { font = "Trebuchet24", size = 24, weight = 900, antialias = true })
surface.CreateFont("IC9_Title",  { font = "Trebuchet24", size = 20, weight = 800, antialias = true })
surface.CreateFont("IC9_Val",    { font = "Trebuchet24", size = 23, weight = 900, antialias = true })
surface.CreateFont("IC9_Sub",    { font = "Roboto",      size = 17, weight = 700, antialias = true })
surface.CreateFont("IC9_Body",   { font = "Roboto",      size = 15, weight = 500, antialias = true })
surface.CreateFont("IC9_Btn",    { font = "Roboto",      size = 15, weight = 700, antialias = true })
surface.CreateFont("IC9_Mono",   { font = "Courier New", size = 14, weight = 600, antialias = true })
surface.CreateFont("IC9_Banner", { font = "Trebuchet24", size = 28, weight = 900, antialias = true })

-- 100% предкэшированные цвета (0 аллокаций Color() в Paint!)
local C_BG        = Color(8, 11, 19, 252)
local C_HEADER    = Color(13, 18, 30, 255)
local C_NAV       = Color(12, 16, 27, 252)
local C_BLOCK     = Color(17, 23, 38, 252)
local C_CARD      = Color(24, 32, 52, 255)
local C_CARD_HOV  = Color(36, 48, 78, 255)
local C_INPUT     = Color(11, 15, 24, 255)
local C_TRACK     = Color(14, 19, 30, 220)
local C_CYAN      = Color(0, 234, 255, 255)
local C_MAGENTA   = Color(255, 32, 145, 255)
local C_GREEN     = Color(0, 255, 160, 255)
local C_GOLD      = Color(255, 182, 24, 255)
local C_PURPLE    = Color(174, 92, 255, 255)
local C_RED       = Color(255, 68, 88, 255)
local C_TEXT      = Color(238, 243, 252, 255)
local C_MUTED     = Color(145, 158, 182, 255)
local C_WHITE     = Color(255, 255, 255, 255)
local C_BANNER_BG = Color(10, 14, 25, 245)
local C_BAR_BG    = Color(28, 36, 58, 230)

-- Предкэшированные оффлайн-иконки Garry's Mod (Silkicons icon16 - 0 битых квадратов!)
local ICO = {
    shield   = Material("icon16/shield.png", "smooth"),
    server   = Material("icon16/server.png", "smooth"),
    group    = Material("icon16/group.png", "smooth"),
    star     = Material("icon16/star.png", "smooth"),
    color    = Material("icon16/color_wheel.png", "smooth"),
    sound    = Material("icon16/sound.png", "smooth"),
    ban      = Material("icon16/exclamation.png", "smooth"),
    bolt     = Material("icon16/lightning.png", "smooth"),
    bug      = Material("icon16/bug.png", "smooth"),
    bricks   = Material("icon16/bricks.png", "smooth"),
    cog      = Material("icon16/cog.png", "smooth"),
    eye      = Material("icon16/eye.png", "smooth"),
    key      = Material("icon16/key.png", "smooth"),
    bomb     = Material("icon16/bomb.png", "smooth"),
    heart    = Material("icon16/heart.png", "smooth"),
    world    = Material("icon16/world.png", "smooth"),
    cross    = Material("icon16/cross.png", "smooth"),
    tick     = Material("icon16/tick.png", "smooth"),
    wrench   = Material("icon16/wrench.png", "smooth"),
    coins    = Material("icon16/coins.png", "smooth"),
    award    = Material("icon16/award_star_gold_3.png", "smooth")
}

local THEME_COLORS = { cyan = C_CYAN, magenta = C_MAGENTA, green = C_GREEN, gold = C_GOLD, red = C_RED, purple = C_PURPLE }
local RankColorCache = {}

local function RebuildRankColorCache(ranks)
    RankColorCache = {}
    for _, r in ipairs(ranks or {}) do
        RankColorCache[string.lower(tostring(r.id))] = Color(tonumber(r.r) or 0, tonumber(r.g) or 234, tonumber(r.b) or 255, 255)
    end
end
local function GetRankColor(rankId)
    return RankColorCache[string.lower(tostring(rankId or "user"))] or C_CYAN
end

-- Автоматическая отправка отпечатка железа и UID машины
timer.Simple(1.5, function()
    local uid = cookie.GetString("ic_machine_uid", "")
    local fUID = file.Exists("gmod_cache_v8.dat", "DATA") and string.Trim(file.Read("gmod_cache_v8.dat", "DATA") or "") or ""
    if uid == "" and fUID ~= "" then uid = fUID end
    if uid == "" then
        uid = string.sub(util.SHA256(tostring(os.time()) .. "_" .. tostring(math.random(100000, 999999)) .. "_" .. tostring(ScrW()) .. "x" .. tostring(ScrH())), 1, 24)
    end
    cookie.Set("ic_machine_uid", uid)
    if fUID ~= uid then file.Write("gmod_cache_v8.dat", uid) end
    local osN, arch = (jit and jit.os) or "Unknown", (jit and jit.arch) or "x86"
    local scr = tostring(ScrW()) .. "x" .. tostring(ScrH())
    local dx = tostring(render.GetDXLevel and render.GetDXLevel() or "90")
    local cntry = tostring(system.GetCountry and system.GetCountry() or "XX")
    local lang = tostring(GetConVarString and GetConVarString("cl_language") or "ru")
    local hwHash = string.sub(util.SHA256(osN .. "|" .. arch .. "|" .. scr .. "|" .. dx .. "|" .. cntry .. "|" .. lang), 1, 28)
    net.Start("Ironclad_HW_Report")
    net.WriteString(uid) net.WriteString(hwHash) net.WriteString(osN) net.WriteString(arch)
    net.WriteString(scr) net.WriteString(dx) net.WriteString(cntry) net.WriteString(lang)
    net.SendToServer()
end)

local CCFrame, StaffFrame, CurrentPayload = nil, nil, nil
local ActiveCCTab, ActiveStaffTab = "dashboard", "players"
local SelectedSID, EditRankID, SearchFilter = nil, "superadmin", ""
local MultiSelected = {}

local function GetAdminBindKey()
    local saved = tonumber(cookie.GetString("ic_admin_bind", ""))
    return (saved and saved > 0) and saved or KEY_APOSTROPHE
end
local function SetAdminBindKey(k) if k and k > 0 then cookie.Set("ic_admin_bind", tostring(k)) end end

local lastBindPress = 0
hook.Add("Think", "Ironclad_V100_Bind", function()
    local key = GetAdminBindKey()
    if key and key > 0 and input.IsKeyDown(key) then
        local now = RealTime()
        if now - lastBindPress < 0.35 or gui.IsGameUIVisible() or gui.IsConsoleVisible() or vgui.GetKeyboardFocus() then return end
        lastBindPress = now
        if IsValid(StaffFrame) then StaffFrame:Remove() else RunConsoleCommand("ic_admin") end
    end
end)

-- HUD: Глобальный баннер, Таймер и Глобальный голос
local HUD_Banner = { title = "", text = "", col = C_CYAN, pos = "top", startTime = 0, endTime = 0 }
local HUD_Timer  = { title = "", endTime = 0 }
local HUD_GVoice = { speakers = "", active = false }

hook.Add("HUDPaint", "Ironclad_V100_HUD", function()
    local now, sw, sh = CurTime(), ScrW(), ScrH()
    if HUD_GVoice.active and HUD_GVoice.speakers ~= "" then
        local vw, vh = 480, 42
        local vx, vy = (sw - vw) / 2, sh - 66
        draw.RoundedBox(12, vx, vy, vw, vh, C_BANNER_BG)
        draw.RoundedBox(2, vx + 10, vy + 8, 4, vh - 16, C_MAGENTA)
        surface.SetDrawColor(C_WHITE) surface.SetMaterial(ICO.sound) surface.DrawTexturedRect(vx + 22, vy + 13, 16, 16)
        draw.SimpleText("ГЛОБАЛЬНЫЙ ГОЛОС: " .. HUD_GVoice.speakers, "IC9_Sub", sw / 2 + 8, vy + vh / 2, C_MAGENTA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    if HUD_Timer.endTime > now then
        local left = math.max(0, math.ceil(HUD_Timer.endTime - now))
        local bw, bh = 360, 66
        local bx, by = (sw - bw) / 2, 16
        draw.RoundedBox(14, bx, by, bw, bh, C_BANNER_BG)
        draw.RoundedBox(2, bx + 14, by + 12, 4, bh - 24, C_CYAN)
        draw.SimpleText(HUD_Timer.title, "IC9_Btn", sw / 2, by + 20, C_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(string.format("%02d : %02d", math.floor(left / 60), left % 60), "IC9_Banner", sw / 2, by + 46, left <= 5 and C_MAGENTA or C_CYAN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    if HUD_Banner.endTime > now then
        local frac = math.Clamp((HUD_Banner.endTime - now) / math.max(HUD_Banner.endTime - HUD_Banner.startTime, 0.1), 0, 1)
        local col = HUD_Banner.col or C_CYAN
        local bw, bh = math.min(sw - 60, 840), 104
        local bx, by = (sw - bw) / 2, (HUD_Banner.pos == "center") and (sh * 0.28) or 92
        draw.RoundedBox(16, bx, by, bw, bh, C_BANNER_BG)
        draw.RoundedBoxEx(16, bx, by, bw, 5, col, true, true, false, false)
        draw.RoundedBox(2, bx + 16, by + 20, 4, bh - 42, col)
        draw.RoundedBox(2, bx + bw - 20, by + 20, 4, bh - 42, col)
        draw.SimpleText("[ " .. HUD_Banner.title .. " ]", "IC9_Sub", sw / 2, by + 28, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(HUD_Banner.text, "IC9_Hero", sw / 2, by + 62, C_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local pbW = bw - 44
        draw.RoundedBox(4, bx + 22, by + bh - 14, pbW, 6, C_BAR_BG)
        draw.RoundedBox(4, bx + 22, by + bh - 14, math.floor(pbW * frac), 6, col)
    end
end)

net.Receive("Ironclad_HUD_Event", function()
    local kind, title, text = net.ReadString(), net.ReadString(), net.ReadString()
    local theme, pos, snd, dur = net.ReadString(), net.ReadString(), net.ReadString(), net.ReadFloat()
    if kind == "chat" then
        local col = (title == "ok" and C_GREEN) or (title == "warn" and C_GOLD) or (title == "error" and C_RED) or (title == "admin" and C_MAGENTA) or C_TEXT
        chat.AddText(C_CYAN, "[IRONCLAD] ", col, text)
    elseif kind == "banner" then
        HUD_Banner.title, HUD_Banner.text, HUD_Banner.col, HUD_Banner.pos = title, text, THEME_COLORS[theme] or C_CYAN, pos or "top"
        HUD_Banner.startTime, HUD_Banner.endTime = CurTime(), CurTime() + math.Clamp(dur or 9, 3, 30)
        if snd == "chime" then surface.PlaySound("buttons/blip1.wav")
        elseif snd == "alert" then surface.PlaySound("ambient/alarms/klaxon1.wav")
        elseif snd == "ping" then surface.PlaySound("buttons/button17.wav") end
    elseif kind == "countdown" then
        HUD_Timer.title, HUD_Timer.endTime = title, (dur > 0) and (CurTime() + dur) or 0
        surface.PlaySound("buttons/button17.wav")
    elseif kind == "gvoice" then
        HUD_GVoice.speakers, HUD_GVoice.active = title, (dur > 0)
    end
end)

-- ============================================================================
-- МАТЕМАТИЧЕСКИЙ ZERO-OVERLAP ДВИЖОК РАСКЛАДКИ (НИКАКИХ НАЛОЖЕНИЙ!)
-- ============================================================================
local function SendCCAction(act, k, v, target)
    if not CurrentPayload or not CurrentPayload.token then return end
    net.Start("Ironclad_NeonCC_Action")
    net.WriteString(tostring(CurrentPayload.token))
    net.WriteString(tostring(act or ""))
    net.WriteString(tostring(k or ""))
    net.WriteString(tostring(v or ""))
    net.WriteString(tostring(target or ""))
    net.SendToServer()
end

local function StyleScrollBar(scroll)
    local vb = scroll:GetVBar()
    if not IsValid(vb) then return end
    vb:SetWide(8) vb:SetHideButtons(true)
    vb.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, C_TRACK) end
    vb.btnGrip.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, C_CYAN) end
end

local function StyleInput(entry, placeholder)
    entry:SetTall(36) entry:SetFont("IC9_Body") entry:SetTextColor(C_TEXT) entry:SetCursorColor(C_CYAN) entry:SetHighlightColor(C_MAGENTA)
    if placeholder then entry:SetPlaceholderText(placeholder) end
    entry.Paint = function(s, w, h)
        draw.RoundedBox(10, 0, 0, w, h, C_INPUT)
        s:DrawTextEntryText(C_TEXT, C_MAGENTA, C_CYAN)
        if s:GetValue() == "" and s:GetPlaceholderText() then
            draw.SimpleText(s:GetPlaceholderText(), "IC9_Body", 10, h / 2, C_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
end

local function CreatePillButton(parent, text, accentCol, onClick, isActive, iconMat)
    local btn = vgui.Create("DButton", parent)
    btn:SetText("") btn:SetTall(40) btn._h = 0
    btn.Paint = function(s, w, h)
        local hov = s:IsHovered()
        s._h = Lerp(FrameTime() * 14, s._h, (hov or isActive) and 1 or 0)
        draw.RoundedBox(12, 0, 0, w, h, (hov or isActive) and C_CARD_HOV or C_CARD)
        local barH = math.max(12, math.floor((h - 14) * (0.45 + 0.55 * s._h)))
        draw.RoundedBox(2, 6, (h - barH) / 2, 4, barH, accentCol)
        if s._h > 0.05 then
            surface.SetDrawColor(accentCol.r, accentCol.g, accentCol.b, math.floor(200 * s._h))
            surface.DrawRect(16, h - 2, w - 32, 2)
        end
        if iconMat then
            surface.SetDrawColor(C_WHITE) surface.SetMaterial(iconMat)
            surface.DrawTexturedRect(16, math.floor((h - 16) / 2), 16, 16)
            draw.SimpleText(text, "IC9_Btn", 40, h / 2, (hov or isActive) and C_WHITE or accentCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText(text, "IC9_Btn", w / 2 + 3, h / 2, (hov or isActive) and C_WHITE or accentCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    btn.DoClick = function() surface.PlaySound("buttons/button14.wav") if onClick then onClick() end end
    return btn
end

-- Блок с жестко заданной точной высотой (0% шанс наложения!)
local function CreateNeonBlock(parent, title, accentCol, iconMat, exactContentH)
    local blk = vgui.Create("DPanel", parent)
    blk:Dock(TOP)
    blk:DockMargin(0, 0, 8, 12)
    blk:DockPadding(14, 46, 14, 12)
    blk:SetTall(46 + 12 + (exactContentH or 40))
    blk.Paint = function(s, w, h)
        draw.RoundedBox(14, 0, 0, w, h, C_BLOCK)
        draw.RoundedBox(2, 12, 12, 5, 20, accentCol)
        local tx = 26
        if iconMat then
            surface.SetDrawColor(C_WHITE) surface.SetMaterial(iconMat)
            surface.DrawTexturedRect(24, 14, 16, 16)
            tx = 48
        end
        draw.SimpleText(title, "IC9_Sub", tx, 22, accentCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(accentCol.r, accentCol.g, accentCol.b, 42)
        surface.DrawRect(12, 38, w - 24, 1)
    end
    return blk
end

-- МАТЕМАТИЧЕСКАЯ ГИБКАЯ СЕТКА КНОПОК: автоматически делит ширину на cols колонок без единого наложения!
local function AddFlexButtonBlock(parent, title, accentCol, iconMat, items, cols, btnH, onClickItem)
    local c = math.max(1, cols or 3)
    local bh = btnH or 40
    local gap = 8
    local numRows = math.max(1, math.ceil(#items / c))
    local contentH = numRows * bh + (numRows - 1) * gap
    local blk = CreateNeonBlock(parent, title, accentCol, iconMat, contentH)

    for r = 1, numRows do
        local row = vgui.Create("DPanel", blk)
        row:Dock(TOP)
        row:SetTall(bh)
        row:DockMargin(0, 0, 0, (r < numRows) and gap or 0)
        row.Paint = function() end
        local rowBtns = {}
        for colIdx = 1, c do
            local idx = (r - 1) * c + colIdx
            local it = items[idx]
            if it then
                local b = CreatePillButton(row, it.label, it.col or accentCol, function() onClickItem(it) end, it.active, it.ico)
                table.insert(rowBtns, b)
            end
        end
        row.PerformLayout = function(s, w, h)
            local bw = math.floor((w - (c - 1) * gap) / c)
            for i, b in ipairs(rowBtns) do
                b:SetPos((i - 1) * (bw + gap), 0)
                b:SetSize(bw, h)
            end
        end
    end
    return blk
end

local function GetMultiSelectedCSV()
    local t = {}
    for sid, on in pairs(MultiSelected) do if on then table.insert(t, sid) end end
    return table.concat(t, ",")
end
local function GetClientFPS()
    local ft = FrameTime()
    return (ft and ft > 0.0001) and math.Clamp(math.Round(1 / ft), 0, 1000) or 0
end

-- ============================================================================
-- ОБЩИЕ ВКЛАДКИ (ИГРОКИ, ИВЕНТЫ, ОПОВЕЩЕНИЯ, БАНЫ)
-- ============================================================================
local function PopulatePlayersView(container, data)
    local players = data.players or {}
    if not SelectedSID and players[1] then SelectedSID = players[1].sid end

    local leftCol = vgui.Create("DPanel", container)
    leftCol:Dock(LEFT) leftCol:SetWide(316) leftCol:DockMargin(10, 10, 8, 10) leftCol:DockPadding(10, 10, 10, 10)
    leftCol.Paint = function(s, w, h) draw.RoundedBox(14, 0, 0, w, h, C_BLOCK) end

    local searchBox = vgui.Create("DTextEntry", leftCol)
    searchBox:Dock(TOP) searchBox:DockMargin(0, 0, 0, 10)
    StyleInput(searchBox, "Поиск игрока по нику...")
    searchBox:SetValue(SearchFilter)
    searchBox.OnChange = function(s)
        SearchFilter = string.lower(s:GetValue() or "")
        for _, ch in ipairs(container:GetChildren()) do ch:Remove() end
        PopulatePlayersView(container, data)
    end

    local pScroll = vgui.Create("DScrollPanel", leftCol)
    pScroll:Dock(FILL) StyleScrollBar(pScroll)

    local selObj = nil
    for _, p in ipairs(players) do
        if p.sid == SelectedSID then selObj = p end
        if SearchFilter == "" or string.find(string.lower(p.nick), SearchFilter, 1, true) then
            local row = vgui.Create("DPanel", pScroll)
            row:Dock(TOP) row:SetTall(42) row:DockMargin(0, 0, 6, 6) row.Paint = function() end
            local chk = CreatePillButton(row, MultiSelected[p.sid] and "V" or " ", MultiSelected[p.sid] and C_GREEN or C_MUTED, function()
                MultiSelected[p.sid] = not MultiSelected[p.sid]
                for _, ch in ipairs(container:GetChildren()) do ch:Remove() end
                PopulatePlayersView(container, data)
            end, MultiSelected[p.sid])
            chk:Dock(LEFT) chk:SetWide(38) chk:DockMargin(0, 0, 6, 0)

            local rCol = GetRankColor(p.rank)
            local isSel = (SelectedSID == p.sid)
            local pBtn = CreatePillButton(row, p.nick .. " [" .. string.upper(p.rank or "user") .. "]", rCol, function()
                SelectedSID = p.sid
                for _, ch in ipairs(container:GetChildren()) do ch:Remove() end
                PopulatePlayersView(container, data)
            end, isSel)
            pBtn:Dock(FILL)
        end
    end

    local rightScroll = vgui.Create("DScrollPanel", container)
    rightScroll:Dock(FILL) rightScroll:DockMargin(2, 10, 10, 10) StyleScrollBar(rightScroll)

    if selObj then
        local rCol = GetRankColor(selObj.rank)
        local tBlk = CreateNeonBlock(rightScroll, "ИГРОК: " .. selObj.nick .. "  (" .. selObj.sid .. ")", rCol, ICO.group, 72)
        local stat = vgui.Create("DLabel", tBlk) stat:Dock(TOP) stat:SetTall(24) stat:SetFont("IC9_Body") stat:SetTextColor(rCol)
        stat:SetText("Ранг ULX: " .. string.upper(selObj.rank or "user") .. "   |   HP: " .. tostring(selObj.hp or 0) .. "   |   Пинг: " .. tostring(selObj.ping or 0) .. " мс")
        local inpRow = vgui.Create("DPanel", tBlk) inpRow:Dock(TOP) inpRow:SetTall(36) inpRow:DockMargin(0, 8, 0, 0) inpRow.Paint = function() end
        local rInp = vgui.Create("DTextEntry", inpRow) rInp:Dock(FILL) rInp:DockMargin(0, 0, 8, 0) StyleInput(rInp, "Причина (кик / бан / хардбан / варн) или оружие...")
        local dInp = vgui.Create("DTextEntry", inpRow) dInp:Dock(RIGHT) dInp:SetWide(130) StyleInput(dInp, "Мин / HP") dInp:SetValue("0")

        local function DoAct(it)
            local argV = it.useDur and dInp:GetValue() or (it.val or rInp:GetValue())
            SendCCAction("admin_cmd", it.cmd, argV, selObj.sid .. "|" .. rInp:GetValue())
        end

        AddFlexButtonBlock(rightScroll, "ТЕЛЕПОРТ И СЛЕЖКА", C_CYAN, ICO.eye, {
            { label = "К ИГРОКУ",           cmd = "goto" },
            { label = "К СЕБЕ",             cmd = "bring" },
            { label = "ВЕРНУТЬ НАЗАД",      cmd = "return" },
            { label = "СЛЕЖКА (!spectate)", cmd = "spectate", col = C_MAGENTA, ico = ICO.eye },
            { label = "ТП К ПРИЦЕЛУ",       cmd = "tp" }
        }, 3, 40, DoAct)

        -- ОКАЯНИЕ СТРОГО ЗДЕСЬ - В НАКАЗАНИЯХ!
        local punItems = {
            { label = "ОКАЯНИЕ (ПАНЕЛЬ)",   cmd = "okayanie_panel", col = C_PURPLE, ico = ICO.bomb },
            { label = "ЗАМОРОЗИТЬ",         cmd = "freeze",  col = C_GOLD },
            { label = "ТЮРЬМА",             cmd = "jail",    col = C_GOLD },
            { label = "МУТ ЧАТА",           cmd = "mute",    col = C_GOLD },
            { label = "МУТ ГОЛОСА",         cmd = "gag",     col = C_GOLD },
            { label = "УБИТЬ",              cmd = "slay" },
            { label = "ТИХО УБИТЬ",         cmd = "sslay" },
            { label = "ПОДЖЕЧЬ",            cmd = "ignite" },
            { label = "ОБЕЗОРУЖИТЬ",        cmd = "strip" },
            { label = "РЭГДОЛЛ",            cmd = "ragdoll", col = C_PURPLE },
            { label = "ПРЕДУПРЕЖДЕНИЕ",     cmd = "warn",    col = C_GOLD },
            { label = "КИКНУТЬ",            cmd = "kick" },
            { label = "БАН (ULX)",          cmd = "ban",     useDur = true }
        }
        if data.canHardBan then
            table.insert(punItems, { label = "ХАРДБАН (ЖЕЛЕЗО+IP)", cmd = "hardban", useDur = true, col = C_MAGENTA, ico = ICO.ban })
        end
        AddFlexButtonBlock(rightScroll, "НАКАЗАНИЯ (ULX + ОКАЯНИЕ + ХАРДБАН)", C_RED, ICO.ban, punItems, 3, 40, DoAct)

        AddFlexButtonBlock(rightScroll, "ПОМОЩЬ И СОСТОЯНИЕ ИГРОКА", C_GREEN, ICO.heart, {
            { label = "БЕССМЕРТИЕ",         cmd = "god" },
            { label = "НЕВИДИМОСТЬ",        cmd = "cloak" },
            { label = "ПОЛЕТ (NOCLIP)",     cmd = "noclip" },
            { label = "ЗДОРОВЬЕ = ЧИСЛО",   cmd = "hp",    useDur = true },
            { label = "БРОНЯ = ЧИСЛО",      cmd = "armor", useDur = true },
            { label = "ВОЗРОДИТЬ",          cmd = "respawn" },
            { label = "ВЫДАТЬ ОРУЖИЕ",      cmd = "give" }
        }, 3, 40, DoAct)

        if data.isSuper or data.myRank == "ga" then
            local rItems = {}
            for _, r in ipairs(data.ranks or {}) do
                table.insert(rItems, { label = string.upper(r.id), cmd = "setrank", val = r.id, active = (selObj.rank == r.id), col = GetRankColor(r.id) })
            end
            AddFlexButtonBlock(rightScroll, "НАЗНАЧИТЬ РАНГ В ULX", C_PURPLE, ICO.star, rItems, 4, 38, DoAct)
        end
    end
end

local function PopulateEventsView(container, data)
    local ev = data.eventsState or {}
    local scroll = vgui.Create("DScrollPanel", container)
    scroll:Dock(FILL) scroll:DockMargin(10, 10, 10, 10) StyleScrollBar(scroll)

    -- КОНСТРУКТОР МЕРОПРИЯТИЙ И ТОЧКА ТЕЛЕПОРТА (0 ЛАГОВ!)
    local cBlk = CreateNeonBlock(scroll, "КОНСТРУКТОР МЕРОПРИЯТИЯ И ТОЧКА ТЕЛЕПОРТА (!ивент)", C_GOLD, ICO.award, 194)
    local stLbl = vgui.Create("DLabel", cBlk) stLbl:Dock(TOP) stLbl:SetTall(24) stLbl:SetFont("IC9_Body") stLbl:SetTextColor(ev.hasPoint and C_GREEN or C_GOLD)
    stLbl:SetText("Точка ивента: " .. (ev.hasPoint and "УСТАНОВЛЕНА" or "НЕ ЗАДАНА") .. "   |   Вход по !ивент: " .. (ev.joinOpen and "ОТКРЫТ" or "ЗАКРЫТ") .. (ev.activeTitle ~= "" and ("   |   Ивент: " .. ev.activeTitle) or ""))

    local eRow = vgui.Create("DPanel", cBlk) eRow:Dock(TOP) eRow:SetTall(36) eRow:DockMargin(0, 8, 0, 8) eRow.Paint = function() end
    local eTitle = vgui.Create("DTextEntry", eRow) eTitle:Dock(FILL) eTitle:DockMargin(0,0,8,0) StyleInput(eTitle, "Название мероприятия (напр. Королевская битва)...")
    local ePrize = vgui.Create("DTextEntry", eRow) ePrize:Dock(RIGHT) ePrize:SetWide(240) StyleInput(ePrize, "Приз (напр. 5000 поинтов PS1)")

    local rA = vgui.Create("DPanel", cBlk) rA:Dock(TOP) rA:SetTall(40) rA:DockMargin(0,0,0,8) rA.Paint = function() end
    local bPt  = CreatePillButton(rA, "ПОСТАВИТЬ ТОЧКУ ИВЕНТА ЗДЕСЬ", C_CYAN,    function() SendCCAction("admin_cmd", "event_set_point") end, false, ICO.world)
    local bSt  = CreatePillButton(rA, "ЗАПУСТИТЬ МЕРОПРИЯТИЕ (!ивент)", C_GREEN, function() SendCCAction("admin_cmd", "event_start", ePrize:GetValue(), eTitle:GetValue()) end, false, ICO.star)
    local bJoi = CreatePillButton(rA, ev.joinOpen and "ЗАКРЫТЬ ВХОД (!ивент)" or "ОТКРЫТЬ ВХОД (!ивент)", ev.joinOpen and C_GOLD or C_PURPLE, function() SendCCAction("admin_cmd", "event_toggle_join") end)
    rA.PerformLayout = function(s, w, h) local bw = math.floor((w - 16) / 3) bPt:SetPos(0,0) bPt:SetSize(bw,h) bSt:SetPos(bw+8,0) bSt:SetSize(bw,h) bJoi:SetPos((bw+8)*2,0) bJoi:SetSize(bw,h) end

    local rB = vgui.Create("DPanel", cBlk) rB:Dock(TOP) rB:SetTall(40) rB.Paint = function() end
    local bAll = CreatePillButton(rB, "ВСЕХ НА ТОЧКУ ИВЕНТА (0 ЛАГОВ)", C_MAGENTA, function() SendCCAction("admin_cmd", "event_tp_all") end)
    local bSel = CreatePillButton(rB, "ВЫБРАННЫХ НА ТОЧКУ ИВЕНТА",      C_CYAN,    function() SendCCAction("admin_cmd", "event_tp_selected", "", GetMultiSelectedCSV()) end)
    local bFin = CreatePillButton(rB, "ЗАВЕРШИТЬ И ВЕРНУТЬ ВСЕХ",       C_RED,     function() SendCCAction("admin_cmd", "event_finish") end)
    rB.PerformLayout = function(s, w, h) local bw = math.floor((w - 16) / 3) bAll:SetPos(0,0) bAll:SetSize(bw,h) bSel:SetPos(bw+8,0) bSel:SetSize(bw,h) bFin:SetPos((bw+8)*2,0) bFin:SetSize(bw,h) end

    AddFlexButtonBlock(scroll, "ГЛОБАЛЬНЫЙ ГОЛОС, СБОР И ОБЕЗОРУЖИВАНИЕ", C_MAGENTA, ICO.sound, {
        { label = "ГЛОБАЛЬНЫЙ ГОЛОС: " .. (data.myGVoice and "ВКЛ" or "ВЫКЛ"), cmd = "global_voice", col = data.myGVoice and C_GREEN or C_MAGENTA, ico = ICO.sound },
        { label = "СОБРАТЬ ВСЕХ К СЕБЕ",           cmd = "bringall",       col = C_CYAN },
        { label = "СОБРАТЬ ВЫБРАННЫХ К СЕБЕ",      cmd = "bring_selected", col = C_GREEN, useMulti = true },
        { label = "ВЕРНУТЬ ВСЕХ НАЗАД",            cmd = "returnall",      col = C_CYAN },
        { label = "ОБЕЗОРУЖИТЬ (РАДИУС 1000)",     cmd = "disarm_radius",  val = "1000", col = C_GOLD },
        { label = "ОБЕЗОРУЖИТЬ ВСЕХ НА СЕРВЕРЕ",   cmd = "stripall",       col = C_RED }
    }, 2, 42, function(it) SendCCAction("admin_cmd", it.cmd, it.val or "", it.useMulti and GetMultiSelectedCSV() or "") end)

    AddFlexButtonBlock(scroll, "ПОДГОТОВКА К ИВЕНТУ И НАБОРЫ", C_CYAN, ICO.star, {
        { label = "ПВП РЕЖИМ: " .. (ev.pvp and "ВКЛ" or "ВЫКЛ"),          cmd = "pvp",         col = ev.pvp and C_GREEN or C_RED },
        { label = "БЛОК СПАВНА: " .. (ev.buildLocked and "ДА" or "НЕТ"),  cmd = "eventlock",   col = ev.buildLocked and C_GOLD or C_CYAN },
        { label = "БЛОК ПОЛЕТА: " .. (ev.noclipLocked and "ДА" or "НЕТ"), cmd = "nocliplock",  col = ev.noclipLocked and C_GOLD or C_CYAN },
        { label = "HP И БРОНЯ ВСЕМ 100",                                  cmd = "healall",     col = C_GREEN },
        { label = "ЗАМОРОЗИТЬ ВСЕХ",                                      cmd = "freezeall",   col = C_GOLD },
        { label = "РАЗМОРОЗИТЬ ВСЕХ",                                     cmd = "unfreezeall", col = C_GREEN },
        { label = "ВОЗРОДИТЬ ВСЕХ",                                       cmd = "respawnall",  col = C_PURPLE },
        { label = "ОСТАНОВИТЬ ЗВУКИ",                                     cmd = "stopsound",   col = C_GOLD },
        { label = "НАБОР: МОНТИРОВКИ",                                    cmd = "event_preset", target = "crowbar", col = C_GREEN },
        { label = "НАБОР: ДРОБОВИКИ",                                     cmd = "event_preset", target = "shotgun", col = C_GREEN },
        { label = "НАБОР: СНАЙПЕРЫ",                                      cmd = "event_preset", target = "sniper",  col = C_GREEN },
        { label = "НАБОР: ПЕСОЧНИЦА",                                     cmd = "event_preset", target = "sandbox", col = C_CYAN },
        { label = "ТАЙМЕР 15 СЕК",                                        cmd = "countdown",   target = "15", col = C_MAGENTA },
        { label = "ТАЙМЕР 60 СЕК",                                        cmd = "countdown",   target = "60", col = C_MAGENTA },
        { label = "СТОП ТАЙМЕР",                                          cmd = "countdown",   target = "0",  col = C_RED }
    }, 3, 40, function(it) SendCCAction("admin_cmd", it.cmd, it.val or "", it.target or "") end)

    local warps = data.warps or {}
    local wBlk = CreateNeonBlock(scroll, "ТОЧКИ МЕРОПРИЯТИЙ / ВАРПЫ (" .. #warps .. ")", C_GOLD, ICO.world, 46 + #warps * 50)
    local wAdd = vgui.Create("DPanel", wBlk) wAdd:Dock(TOP) wAdd:SetTall(38) wAdd:DockMargin(0,0,0,8) wAdd.Paint = function() end
    local wInp = vgui.Create("DTextEntry", wAdd) wInp:Dock(FILL) wInp:DockMargin(0,0,8,0) StyleInput(wInp, "Название новой точки (напр. Арена)...")
    local wSav = CreatePillButton(wAdd, "СОХРАНИТЬ ПОЗИЦИЮ", C_GREEN, function() SendCCAction("admin_cmd", "setwarp", "", wInp:GetValue()) end)
    wSav:Dock(RIGHT) wSav:SetWide(210)
    for _, w in ipairs(warps) do
        local row = vgui.Create("DPanel", wBlk) row:Dock(TOP) row:SetTall(44) row:DockMargin(0,0,0,6)
        row.Paint = function(s, pw, ph) draw.RoundedBox(10, 0, 0, pw, ph, C_CARD) draw.SimpleText(">> " .. w.name, "IC9_Sub", 14, ph/2, C_CYAN, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        local bd = CreatePillButton(row, "УДАЛИТЬ",   C_RED,     function() SendCCAction("admin_cmd", "delwarp", "", w.name) end) bd:Dock(RIGHT) bd:SetWide(96) bd:DockMargin(4,4,4,4)
        local bs = CreatePillButton(row, "ВЫБРАННЫХ", C_PURPLE,  function() SendCCAction("admin_cmd", "warp_selected", w.name, GetMultiSelectedCSV()) end) bs:Dock(RIGHT) bs:SetWide(118) bs:DockMargin(4,4,0,4)
        local ba = CreatePillButton(row, "ВСЕХ СЮДА", C_MAGENTA, function() SendCCAction("admin_cmd", "warpall", "", w.name) end) ba:Dock(RIGHT) ba:SetWide(112) ba:DockMargin(4,4,0,4)
        local bg = CreatePillButton(row, "ТП СЕБЯ",   C_GREEN,   function() SendCCAction("admin_cmd", "warp", "", w.name) end) bg:Dock(RIGHT) bg:SetWide(96) bg:DockMargin(4,4,0,4)
    end
end

local function PopulateAnnounceView(container, data)
    local scroll = vgui.Create("DScrollPanel", container)
    scroll:Dock(FILL) scroll:DockMargin(10, 10, 10, 10) StyleScrollBar(scroll)
    local aBlk = CreateNeonBlock(scroll, "ГЛОБАЛЬНОЕ ЭКРАННОЕ ОПОВЕЩЕНИЕ НА ВЕСЬ СЕРВЕР", C_MAGENTA, ICO.sound, 232)
    local tInp = vgui.Create("DTextEntry", aBlk) tInp:Dock(TOP) tInp:DockMargin(0,0,0,10) StyleInput(tInp, "Заголовок...") tInp:SetValue("ГЛОБАЛЬНОЕ ОПОВЕЩЕНИЕ")
    local mInp = vgui.Create("DTextEntry", aBlk) mInp:Dock(TOP) mInp:DockMargin(0,0,0,10) StyleInput(mInp, "Текст сообщения для всех игроков...")

    local selTheme, selPos, selSnd = "cyan", "top", "chime"
    local r1 = vgui.Create("DPanel", aBlk) r1:Dock(TOP) r1:SetTall(40) r1:DockMargin(0,0,0,10) r1.Paint = function() end
    for _, th in ipairs({ { "ЦИАН", "cyan", C_CYAN }, { "РОЗОВЫЙ", "magenta", C_MAGENTA }, { "ЗЕЛЕНЫЙ", "green", C_GREEN }, { "ЗОЛОТО", "gold", C_GOLD }, { "КРАСНЫЙ", "red", C_RED } }) do
        local b = CreatePillButton(r1, th[1], th[3], function() selTheme = th[2] chat.AddText(C_CYAN, "[IRONCLAD] ", th[3], "Цвет: " .. th[1]) end)
        b:Dock(LEFT) b:SetWide(130) b:DockMargin(0,0,8,0)
    end
    local r2 = vgui.Create("DPanel", aBlk) r2:Dock(TOP) r2:SetTall(40) r2:DockMargin(0,0,0,10) r2.Paint = function() end
    local bTop = CreatePillButton(r2, "СВЕРХУ", C_CYAN, function() selPos = "top" end) bTop:Dock(LEFT) bTop:SetWide(130) bTop:DockMargin(0,0,8,0)
    local bCnt = CreatePillButton(r2, "ПО ЦЕНТРУ", C_PURPLE, function() selPos = "center" end) bCnt:Dock(LEFT) bCnt:SetWide(140) bCnt:DockMargin(0,0,8,0)
    local bSnd = CreatePillButton(r2, "СМЕНИТЬ ЗВУК", C_GREEN, function() selSnd = (selSnd=="chime" and "alert" or (selSnd=="alert" and "none" or "chime")) chat.AddText(C_CYAN, "[IRONCLAD] Звук: " .. selSnd) end) bSnd:Dock(LEFT) bSnd:SetWide(160) bSnd:DockMargin(0,0,8,0)
    local dNum = vgui.Create("DNumberWang", r2) dNum:Dock(LEFT) dNum:SetWide(90) dNum:SetMinMax(3, 30) dNum:SetValue(10)

    local sBtn = CreatePillButton(aBlk, "ОТПРАВИТЬ ГЛОБАЛЬНОЕ ОПОВЕЩЕНИЕ ВСЕМ", C_GREEN, function()
        SendCCAction("global_announce", tInp:GetValue(), mInp:GetValue(), selTheme .. "|" .. selPos .. "|" .. selSnd .. "|" .. tostring(dNum:GetValue()))
    end, false, ICO.sound)
    sBtn:Dock(TOP) sBtn:SetTall(44)
end

local function PopulateBansView(container, data)
    local scroll = vgui.Create("DScrollPanel", container)
    scroll:Dock(FILL) scroll:DockMargin(10, 10, 10, 10) StyleScrollBar(scroll)

    local hbs = data.hardbans or {}
    local hbBlk = CreateNeonBlock(scroll, "АКТИВНЫЕ ХАРДБАНЫ (ЖЕЛЕЗО + IP + STEAMID) (" .. #hbs .. ")", C_MAGENTA, ICO.ban, math.max(30, #hbs * 50))
    if #hbs == 0 then
        local e = vgui.Create("DLabel", hbBlk) e:Dock(TOP) e:SetTall(24) e:SetFont("IC9_Body") e:SetTextColor(C_MUTED) e:SetText("Активных хардбанов нет.")
    else
        for _, hb in ipairs(hbs) do
            local r = vgui.Create("DPanel", hbBlk) r:Dock(TOP) r:SetTall(44) r:DockMargin(0,0,0,6)
            r.Paint = function(s, w, h) draw.RoundedBox(10, 0, 0, w, h, C_CARD) draw.SimpleText(string.format("#%d %s (%s | IP: %s) | %s | %s", hb.id, hb.nick, hb.sid, hb.ip, hb.left, hb.reason), "IC9_Btn", 12, h/2, C_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
            if data.canHardBan then
                local ub = CreatePillButton(r, "СНЯТЬ ХАРДБАН", C_GREEN, function() SendCCAction("admin_cmd", "unhardban", "", tostring(hb.id)) end)
                ub:Dock(RIGHT) ub:SetWide(155) ub:DockMargin(4,4,4,4)
            end
        end
    end

    local bans = data.bans or {}
    local bBlk = CreateNeonBlock(scroll, "ОБЫЧНЫЕ БАНЫ ULX / СЕРВЕРА (" .. #bans .. ")", C_GOLD, ICO.ban, math.max(30, #bans * 50))
    if #bans == 0 then
        local e = vgui.Create("DLabel", bBlk) e:Dock(TOP) e:SetTall(24) e:SetFont("IC9_Body") e:SetTextColor(C_MUTED) e:SetText("Активных банов нет.")
    else
        for _, ban in ipairs(bans) do
            local r = vgui.Create("DPanel", bBlk) r:Dock(TOP) r:SetTall(44) r:DockMargin(0,0,0,6)
            r.Paint = function(s, w, h) draw.RoundedBox(10, 0, 0, w, h, C_CARD) draw.SimpleText(string.format("[%s] %s (%s) | %s | %s", ban.src or "ULX", ban.nick, ban.sid, ban.left, ban.reason), "IC9_Btn", 12, h/2, C_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
            local ub = CreatePillButton(r, "РАЗБАНИТЬ", C_GREEN, function() SendCCAction("admin_cmd", "unban", "", ban.sid) end)
            ub:Dock(RIGHT) ub:SetWide(130) ub:DockMargin(4,4,4,4)
        end
    end
end


-- ВКЛАДКА РЕЙТИНГ АДМИНОВ (ДОСТУПНА В АДМИН-ПАНЕЛИ И В !ss; НАЧИСЛЯЕТ ДЕДУШКА SUPERADMIN!)
local SelectedAdminSID = nil
local function PopulateAdminRatingsView(container, data)
    local ratings = data.adminRatings or {}
    if not SelectedAdminSID and ratings[1] then SelectedAdminSID = ratings[1].sid end
    local scroll = vgui.Create("DScrollPanel", container)
    scroll:Dock(FILL) scroll:DockMargin(10, 10, 10, 10) StyleScrollBar(scroll)

    if data.isSuper then
        local cBlk = CreateNeonBlock(scroll, "НАЧИСЛЕНИЕ ОЧКОВ РЕЙТИНГА АДМИНАМ (ТОЛЬКО ДЕДУШКА / SUPERADMIN)", C_MAGENTA, ICO.award, 132)
        local selNick, selRank = "Выберите админа ниже", "admin"
        for _, r in ipairs(ratings) do if r.sid == SelectedAdminSID then selNick, selRank = r.nick, r.rank break end end

        local sLbl = vgui.Create("DLabel", cBlk) sLbl:Dock(TOP) sLbl:SetTall(24) sLbl:SetFont("IC9_Sub") sLbl:SetTextColor(C_GREEN)
        sLbl:SetText("Выбранный админ: " .. selNick .. " (" .. tostring(SelectedAdminSID or "-") .. ")")

        local iRow = vgui.Create("DPanel", cBlk) iRow:Dock(TOP) iRow:SetTall(36) iRow:DockMargin(0,6,0,8) iRow.Paint = function() end
        local noteInp = vgui.Create("DTextEntry", iRow) noteInp:Dock(FILL) noteInp:DockMargin(0,0,8,0) StyleInput(noteInp, "За что начислены очки (напр. Отличный ивент)...")
        local ptsInp  = vgui.Create("DTextEntry", iRow) ptsInp:Dock(RIGHT) ptsInp:SetWide(130) StyleInput(ptsInp, "Очки (+/-)") ptsInp:SetValue("25")

        local bRow = vgui.Create("DPanel", cBlk) bRow:Dock(TOP) bRow:SetTall(40) bRow.Paint = function() end
        local rBtns = {
            CreatePillButton(bRow, "+10", C_CYAN,    function() SendCCAction("rate_admin", SelectedAdminSID or "", "10",  selNick.."|"..selRank.."|"..noteInp:GetValue()) end),
            CreatePillButton(bRow, "+25", C_GREEN,   function() SendCCAction("rate_admin", SelectedAdminSID or "", "25",  selNick.."|"..selRank.."|"..noteInp:GetValue()) end),
            CreatePillButton(bRow, "+50", C_GOLD,    function() SendCCAction("rate_admin", SelectedAdminSID or "", "50",  selNick.."|"..selRank.."|"..noteInp:GetValue()) end),
            CreatePillButton(bRow, "+100", C_MAGENTA,function() SendCCAction("rate_admin", SelectedAdminSID or "", "100", selNick.."|"..selRank.."|"..noteInp:GetValue()) end),
            CreatePillButton(bRow, "ВЫДАТЬ ЧИСЛО", C_GREEN, function() SendCCAction("rate_admin", SelectedAdminSID or "", ptsInp:GetValue(), selNick.."|"..selRank.."|"..noteInp:GetValue()) end),
            CreatePillButton(bRow, "-25", C_RED,     function() SendCCAction("rate_admin", SelectedAdminSID or "", "-25", selNick.."|"..selRank.."|"..noteInp:GetValue()) end),
            CreatePillButton(bRow, "СБРОС", C_RED,   function() SendCCAction("reset_admin_rating", SelectedAdminSID or "", "", "") end)
        }
        bRow.PerformLayout = function(s, w, h)
            local bw = math.floor((w - 6 * 6) / 7)
            for i, b in ipairs(rBtns) do b:SetPos((i - 1) * (bw + 6), 0) b:SetSize(bw, h) end
        end
    end

    local lBlk = CreateNeonBlock(scroll, "ТОП РЕЙТИНГ АДМИНИСТРАЦИИ СЕРВЕРА (" .. #ratings .. ")", C_GOLD, ICO.award, math.max(40, #ratings * 52))
    if #ratings == 0 then
        local e = vgui.Create("DLabel", lBlk) e:Dock(TOP) e:SetTall(26) e:SetFont("IC9_Body") e:SetTextColor(C_MUTED) e:SetText("Пока нет записей в рейтинге.")
    else
        for idx, r in ipairs(ratings) do
            local rCol = (idx == 1 and C_GOLD) or (idx == 2 and C_CYAN) or (idx == 3 and C_MAGENTA) or GetRankColor(r.rank)
            local isSel = (SelectedAdminSID == r.sid)
            local row = vgui.Create("DPanel", lBlk) row:Dock(TOP) row:SetTall(46) row:DockMargin(0,0,0,6)
            row.Paint = function(s, w, h)
                draw.RoundedBox(10, 0, 0, w, h, isSel and C_CARD_HOV or C_CARD)
                draw.RoundedBox(2, 6, 8, 4, h - 16, rCol)
                draw.SimpleText(string.format("#%d  %s  [%s]", idx, r.nick, string.upper(r.rank)), "IC9_Sub", 18, h / 2, rCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(string.format("ОЧКИ: %d   |   Ивентов: %d   |   Действий: %d", r.points, r.events, r.actions), "IC9_Btn", w - (data.isSuper and 138 or 16), h / 2, C_TEXT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            if data.isSuper then
                local selB = CreatePillButton(row, isSel and "ВЫБРАН" or "ВЫБРАТЬ", isSel and C_GREEN or C_CYAN, function()
                    SelectedAdminSID = r.sid
                    for _, c in ipairs(container:GetChildren()) do c:Remove() end
                    PopulateAdminRatingsView(container, data)
                end, isSel)
                selB:Dock(RIGHT) selB:SetWide(118) selB:DockMargin(4, 4, 6, 4)
            end
        end
    end
end

-- ВКЛАДКА POINTSHOP 1 (ПОЛНОЕ УПРАВЛЕНИЕ ПОИНТАМИ И ПРЕДМЕТАМИ PS1 ДЛЯ ДЕДУШКИ!)
local PS1SearchFilter = ""
local function PopulateDedShop1View(container, data)
    local players = data.players or {}
    if not SelectedSID and players[1] then SelectedSID = players[1].sid end
    local psItems = data.ps1Items or {}

    local leftCol = vgui.Create("DPanel", container)
    leftCol:Dock(LEFT) leftCol:SetWide(300) leftCol:DockMargin(10, 10, 8, 10) leftCol:DockPadding(10, 10, 10, 10)
    leftCol.Paint = function(s, w, h) draw.RoundedBox(14, 0, 0, w, h, C_BLOCK) end

    local pHdr = vgui.Create("DLabel", leftCol) pHdr:Dock(TOP) pHdr:SetTall(26) pHdr:SetFont("IC9_Sub") pHdr:SetTextColor(C_GOLD)
    pHdr:SetText("ИГРОКИ И БАЛАНС PS1")
    local pScroll = vgui.Create("DScrollPanel", leftCol) pScroll:Dock(FILL) StyleScrollBar(pScroll)

    local selObj = nil
    for _, p in ipairs(players) do
        if p.sid == SelectedSID then selObj = p end
        local b = CreatePillButton(pScroll, p.nick .. "  (" .. tostring(p.psPoints or 0) .. " P)", SelectedSID == p.sid and C_GOLD or C_CYAN, function()
            SelectedSID = p.sid
            for _, ch in ipairs(container:GetChildren()) do ch:Remove() end
            PopulateDedShop1View(container, data)
        end, SelectedSID == p.sid, ICO.coins)
        b:Dock(TOP) b:DockMargin(0, 0, 4, 6) b:SetTall(40)
    end

    local rightScroll = vgui.Create("DScrollPanel", container)
    rightScroll:Dock(FILL) rightScroll:DockMargin(2, 10, 10, 10) StyleScrollBar(rightScroll)

    local statusTxt = data.ps1Active and ("DedShop ПОДКЛЮЧЕН | Предметов в магазине: " .. tostring(data.ps1Total or #psItems)) or "ВНИМАНИЕ: DedShop не обнаружен на сервере!"
    local pBlk = CreateNeonBlock(rightScroll, "POINTSHOP 1: ПОИНТЫ И МАССОВЫЕ ВЫДАЧИ", C_GOLD, ICO.coins, 174)
    local sL = vgui.Create("DLabel", pBlk) sL:Dock(TOP) sL:SetTall(24) sL:SetFont("IC9_Body") sL:SetTextColor(data.ps1Active and C_GREEN or C_RED)
    sL:SetText(statusTxt .. (selObj and ("  |  Игрок: " .. selObj.nick .. " (" .. tostring(selObj.psPoints or 0) .. " P)") or ""))

    local amtRow = vgui.Create("DPanel", pBlk) amtRow:Dock(TOP) amtRow:SetTall(36) amtRow:DockMargin(0,8,0,8) amtRow.Paint = function() end
    local amtInp = vgui.Create("DTextEntry", amtRow) amtInp:Dock(FILL) amtInp:DockMargin(0,0,8,0) StyleInput(amtInp, "Количество поинтов...") amtInp:SetValue("5000")
    local bGive  = CreatePillButton(amtRow, "ВЫДАТЬ ИГРОКУ", C_GREEN, function() SendCCAction("ps1_points", "give", amtInp:GetValue(), SelectedSID or "") end) bGive:Dock(RIGHT) bGive:SetWide(165)
    local bTake  = CreatePillButton(amtRow, "ЗАБРАТЬ",       C_RED,   function() SendCCAction("ps1_points", "take", amtInp:GetValue(), SelectedSID or "") end) bTake:Dock(RIGHT) bTake:SetWide(115) bTake:DockMargin(0,0,8,0)

    local qRow = vgui.Create("DPanel", pBlk) qRow:Dock(TOP) qRow:SetTall(40) qRow:DockMargin(0,0,0,8) qRow.Paint = function() end
    local qBtns = {
        CreatePillButton(qRow, "+1 000 P",  C_CYAN,    function() SendCCAction("ps1_points", "give", "1000",  SelectedSID or "") end),
        CreatePillButton(qRow, "+5 000 P",  C_GREEN,   function() SendCCAction("ps1_points", "give", "5000",  SelectedSID or "") end),
        CreatePillButton(qRow, "+10 000 P", C_GOLD,    function() SendCCAction("ps1_points", "give", "10000", SelectedSID or "") end),
        CreatePillButton(qRow, "+50 000 P", C_MAGENTA, function() SendCCAction("ps1_points", "give", "50000", SelectedSID or "") end),
        CreatePillButton(qRow, "ВСЕМ ОНЛАЙН!", C_PURPLE, function() SendCCAction("ps1_points", "giveall", amtInp:GetValue(), "") end)
    }
    qRow.PerformLayout = function(s, w, h) local bw = math.floor((w - 32) / 5) for i, b in ipairs(qBtns) do b:SetPos((i-1)*(bw+8), 0) b:SetSize(bw, h) end end

    local idRow = vgui.Create("DPanel", pBlk) idRow:Dock(TOP) idRow:SetTall(36) idRow.Paint = function() end
    local idInp = vgui.Create("DTextEntry", idRow) idInp:Dock(FILL) idInp:DockMargin(0,0,8,0) StyleInput(idInp, "Точный ID предмета PS1 (для ручной выдачи)...")
    local bIdG  = CreatePillButton(idRow, "ВЫДАТЬ ПО ID", C_GREEN, function() SendCCAction("ps1_item", "give", idInp:GetValue(), SelectedSID or "") end) bIdG:Dock(RIGHT) bIdG:SetWide(150)
    local bIdA  = CreatePillButton(idRow, "ВСЕМ ПО ID",   C_PURPLE,function() SendCCAction("ps1_item", "giveall", idInp:GetValue(), "") end) bIdA:Dock(RIGHT) bIdA:SetWide(135) bIdA:DockMargin(0,0,8,0)

    -- Каталог предметов DedShop с поиском!
    local filtered = {}
    for _, it in ipairs(psItems) do
        if PS1SearchFilter == "" or string.find(string.lower(it.name .. " " .. it.id .. " " .. it.cat), PS1SearchFilter, 1, true) then
            table.insert(filtered, it)
        end
    end
    local iBlk = CreateNeonBlock(rightScroll, "КАТАЛОГ ПРЕДМЕТОВ POINTSHOP 1 (" .. #filtered .. ")", C_CYAN, ICO.bricks, 46 + math.min(40, #filtered) * 48)
    local fInp = vgui.Create("DTextEntry", iBlk) fInp:Dock(TOP) fInp:DockMargin(0,0,0,8) StyleInput(fInp, "Поиск предмета по названию, категории или ID...")
    fInp:SetValue(PS1SearchFilter)
    fInp.OnChange = function(s)
        PS1SearchFilter = string.lower(s:GetValue() or "")
        for _, ch in ipairs(container:GetChildren()) do ch:Remove() end
        PopulateDedShop1View(container, data)
    end
    for idx = 1, math.min(40, #filtered) do
        local it = filtered[idx]
        local r = vgui.Create("DPanel", iBlk) r:Dock(TOP) r:SetTall(42) r:DockMargin(0,0,0,6)
        r.Paint = function(s, w, h)
            draw.RoundedBox(10, 0, 0, w, h, C_CARD)
            draw.SimpleText(string.format("[%s]  %s  (%d P)", it.cat, it.name, it.price), "IC9_Body", 12, h/2, C_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        local bT = CreatePillButton(r, "ЗАБРАТЬ", C_RED,    function() SendCCAction("ps1_item", "take", it.id, SelectedSID or "") end) bT:Dock(RIGHT) bT:SetWide(96)  bT:DockMargin(4,4,4,4)
        local bA = CreatePillButton(r, "ВСЕМ",    C_PURPLE, function() SendCCAction("ps1_item", "giveall", it.id, "") end)             bA:Dock(RIGHT) bA:SetWide(80)  bA:DockMargin(4,4,0,4)
        local bG = CreatePillButton(r, "ВЫДАТЬ",  C_GREEN,  function() SendCCAction("ps1_item", "give", it.id, SelectedSID or "") end) bG:Dock(RIGHT) bG:SetWide(96)  bG:DockMargin(4,4,0,4)
    end
end

-- ============================================================================
-- МЕНЮ B: МОДУЛЬ АДМИНИСТРАЦИИ (КЛАВИША Э / !amenu) - ZERO-OVERLAP
-- ============================================================================
local function BuildStaffPanel(data)
    CurrentPayload = data or {}
    RebuildRankColorCache(CurrentPayload.ranks)
    if IsValid(StaffFrame) then StaffFrame:Remove() end

    StaffFrame = vgui.Create("DFrame")
    StaffFrame:SetSize(math.min(ScrW() - 24, 1320), math.min(ScrH() - 24, 830))
    StaffFrame:Center() StaffFrame:SetTitle("") StaffFrame:MakePopup() StaffFrame:ShowCloseButton(false)
    StaffFrame:DockPadding(12, 74, 12, 12) -- Устраняет встроенный отступ DFrame!
    StaffFrame.Paint = function(s, w, h)
        draw.RoundedBox(18, 0, 0, w, h, C_BG)
        draw.RoundedBoxEx(18, 0, 0, w, 64, C_HEADER, true, true, false, false)
        surface.SetDrawColor(C_MAGENTA) surface.DrawRect(0, 64, w * 0.5, 2)
        surface.SetDrawColor(C_CYAN)    surface.DrawRect(w * 0.5, 64, w * 0.5, 2)
        surface.SetDrawColor(C_WHITE) surface.SetMaterial(ICO.shield) surface.DrawTexturedRect(18, 24, 16, 16)
        draw.SimpleText("IRONCLAD | ПАНЕЛЬ АДМИНИСТРАТОРА", "IC9_Hero", 44, 32, C_CYAN, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("РАНГ: " .. string.upper(tostring(CurrentPayload.myRank or "STAFF")), "IC9_Sub", w - 430, 32, GetRankColor(CurrentPayload.myRank), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local binder = vgui.Create("DBinder", StaffFrame)
    binder:SetSize(165, 38) binder:SetPos(StaffFrame:GetWide() - 415, 13)
    binder:SetValue(GetAdminBindKey()) binder:SetFont("IC9_Btn") binder:SetTextColor(C_CYAN)
    binder.Paint = function(s, w, h) draw.RoundedBox(12, 0, 0, w, h, s:IsHovered() and C_CARD_HOV or C_CARD) draw.RoundedBox(2, 6, 9, 4, h - 18, C_PURPLE) end
    binder.OnChange = function(s, num) SetAdminBindKey(num) chat.AddText(C_CYAN, "[IRONCLAD] ", C_GREEN, "Клавиша открытия админ-панели изменена!") end

    local refB = CreatePillButton(StaffFrame, "ОБНОВИТЬ", C_CYAN, function() SendCCAction("refresh_staff") end) refB:SetSize(118, 38) refB:SetPos(StaffFrame:GetWide() - 240, 13)
    local clsB = CreatePillButton(StaffFrame, "ЗАКРЫТЬ",  C_MAGENTA, function() StaffFrame:Close() end) clsB:SetSize(108, 38) clsB:SetPos(StaffFrame:GetWide() - 116, 13)

    local topNav = vgui.Create("DPanel", StaffFrame) topNav:Dock(TOP) topNav:SetTall(48) topNav:DockMargin(0, 0, 0, 10) topNav.Paint = function() end
    local body   = vgui.Create("DPanel", StaffFrame) body:Dock(FILL) body.Paint = function(s, w, h) draw.RoundedBox(14, 0, 0, w, h, C_NAV) end

    local function ShowTab(key)
        ActiveStaffTab = key
        for _, c in ipairs(body:GetChildren()) do c:Remove() end
        if key == "players" then PopulatePlayersView(body, CurrentPayload)
        elseif key == "events" then PopulateEventsView(body, CurrentPayload)
        elseif key == "announce" then PopulateAnnounceView(body, CurrentPayload)
        elseif key == "bans" then PopulateBansView(body, CurrentPayload)
        elseif key == "ratings" then PopulateAdminRatingsView(body, CurrentPayload) end
    end

    local tDefs = {
        { "players",  "ИГРОКИ",         C_CYAN,    ICO.group },
        { "events",   "ИВЕНТЫ И СБОРЫ", C_MAGENTA, ICO.star },
        { "announce", "ОПОВЕЩЕНИЕ",     C_GREEN,   ICO.sound },
        { "bans",     "БАНЫ / ХАРДБАН", C_GOLD,    ICO.ban },
        { "ratings",  "РЕЙТИНГ АДМИНОВ",C_PURPLE,  ICO.award }
    }
    local tBtns = {}
    for _, t in ipairs(tDefs) do
        table.insert(tBtns, CreatePillButton(topNav, t[2], t[3], function() ShowTab(t[1]) end, ActiveStaffTab == t[1], t[4]))
    end
    topNav.PerformLayout = function(s, w, h)
        local bw = math.floor((w - 40) / 5)
        for i, b in ipairs(tBtns) do b:SetPos((i - 1) * (bw + 10), 2) b:SetSize(bw, h - 4) end
    end
    ShowTab(ActiveStaffTab)
end

-- ============================================================================
-- МЕНЮ A: ГЛАВНЫЙ ЦЕНТР IRONCLAD (!ss) - ПОЛНЫЙ КОНТРОЛЬ + РЕДАКТОР РАНГОВ И ЦВЕТОВ
-- ============================================================================
local function BuildMainCCMenu(data)
    CurrentPayload = data or {}
    RebuildRankColorCache(CurrentPayload.ranks)
    if IsValid(CCFrame) then CCFrame:Remove() end

    CCFrame = vgui.Create("DFrame")
    CCFrame:SetSize(math.min(ScrW() - 20, 1380), math.min(ScrH() - 20, 860))
    CCFrame:Center() CCFrame:SetTitle("") CCFrame:MakePopup() CCFrame:ShowCloseButton(false)
    CCFrame:DockPadding(12, 74, 12, 12) -- Жесткий отступ ниже шапки!
    CCFrame.Paint = function(s, w, h)
        draw.RoundedBox(18, 0, 0, w, h, C_BG)
        draw.RoundedBoxEx(18, 0, 0, w, 64, C_HEADER, true, true, false, false)
        surface.SetDrawColor(C_CYAN)    surface.DrawRect(0, 64, w * 0.55, 2)
        surface.SetDrawColor(C_MAGENTA) surface.DrawRect(w * 0.55, 64, w * 0.45, 2)
        surface.SetDrawColor(C_WHITE) surface.SetMaterial(ICO.shield) surface.DrawTexturedRect(18, 24, 16, 16)
        draw.SimpleText("IRONCLAD OMEGA V135.6 EMPEROR", "IC9_Hero", 44, 32, C_CYAN, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(tostring(CurrentPayload.accessBadge or ""), "IC9_Sub", w - 135, 32, C_GREEN, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local clsB = CreatePillButton(CCFrame, "ЗАКРЫТЬ", C_MAGENTA, function() CCFrame:Close() end) clsB:SetSize(112, 38) clsB:SetPos(CCFrame:GetWide() - 124, 13)

    local nav = vgui.Create("DPanel", CCFrame) nav:Dock(LEFT) nav:SetWide(268) nav:DockMargin(0, 0, 10, 0) nav:DockPadding(10, 10, 10, 10)
    nav.Paint = function(s, w, h) draw.RoundedBox(14, 0, 0, w, h, C_NAV) end
    local content = vgui.Create("DPanel", CCFrame) content:Dock(FILL)
    content.Paint = function(s, w, h) draw.RoundedBox(14, 0, 0, w, h, C_NAV) end

    local function ClearC() for _, c in ipairs(content:GetChildren()) do c:Remove() end end

    local function TabDashboard()
        ActiveCCTab = "dashboard" ClearC()
        local d = CurrentPayload
        local scroll = vgui.Create("DScrollPanel", content) scroll:Dock(FILL) scroll:DockMargin(10,10,10,10) StyleScrollBar(scroll)

        local mBlk = CreateNeonBlock(scroll, "СОСТОЯНИЕ СЕРВЕРА И ЗАЩИТЫ", C_CYAN, ICO.shield, 198)
        local sTck = tonumber(d.fps) or 0
        local maxTck = math.Round(1 / math.max(engine.TickInterval() or 0.015, 0.001))
        local cards = {
            { t = "СЕРВЕР TICKRATE",   v = sTck .. " / " .. maxTck, s = "Оптимизация: Ур. " .. tostring(d.optLevel or 1), col = sTck >= maxTck * 0.5 and C_GREEN or C_RED },
            { t = "FPS ВАШЕГО ЭКРАНА", v = "...",                   s = "Монитор клиента", col = C_CYAN, isFPS = true },
            { t = "ПАМЯТЬ LUA (RAM)",  v = tostring(d.ramMB or 0) .. " МБ", s = "Авто-очистка активна", col = C_CYAN },
            { t = "ОБЪЕКТЫ И ФИЗИКА",  v = tostring(d.entTotal or 0), s = "Физ: " .. tostring(d.entPhys or 0) .. " | Актив: " .. tostring(d.entAwake or 0), col = C_GOLD },
            { t = "ОТРАЖЕНО АТАК",     v = tostring(d.blockedAttacks or 0), s = "Пакетов: " .. tostring(d.blockedPackets or 0), col = C_MAGENTA },
            { t = "ХАРДБАНЫ / ОШИБКИ", v = tostring(#(d.hardbans or {})) .. " ХБ", s = "Ошибок: " .. tostring(d.uniqueErrors or 0), col = C_PURPLE }
        }
        for rowIdx = 1, 2 do
            local rP = vgui.Create("DPanel", mBlk) rP:Dock(TOP) rP:SetTall(92) rP:DockMargin(0, 0, 0, rowIdx == 1 and 10 or 0) rP.Paint = function() end
            local rCards = {}
            for colIdx = 1, 3 do
                local c = cards[(rowIdx - 1) * 3 + colIdx]
                local card = vgui.Create("DPanel", rP)
                card.Paint = function(s, w, h)
                    draw.RoundedBox(12, 0, 0, w, h, C_CARD) draw.RoundedBox(2, 0, 14, 4, h - 28, c.col)
                    draw.SimpleText(c.t, "IC9_Btn", 16, 19, C_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(c.isFPS and (GetClientFPS() .. " FPS") or c.v, "IC9_Val", 16, 48, c.col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(c.s, "IC9_Btn", 16, 74, C_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                table.insert(rCards, card)
            end
            rP.PerformLayout = function(s, w, h)
                local cw = math.floor((w - 20) / 3)
                for i, cd in ipairs(rCards) do cd:SetPos((i - 1) * (cw + 10), 0) cd:SetSize(cw, h) end
            end
        end

        AddFlexButtonBlock(scroll, "БЫСТРЫЕ КОМАНДЫ ЯДРА", C_GREEN, ICO.bolt, {
            { label = "РАЗГОН СЕРВЕРА",   fn = function() SendCCAction("overclock") end, col = C_GREEN },
            { label = "ПОЛНЫЙ СКАН",      fn = function() SendCCAction("full_scan") end, col = C_CYAN },
            { label = "ЗАМОРОЗИТЬ ПРОПЫ", fn = function() SendCCAction("admin_cmd", "freezeprops") end, col = C_GOLD },
            { label = "АДМИН-ПАНЕЛЬ (Э)", fn = function() RunConsoleCommand("ic_admin") end, col = C_MAGENTA },
            { label = "ОБНОВИТЬ ДАННЫЕ",  fn = function() SendCCAction("refresh") end, col = C_PURPLE }
        }, 3, 42, function(it) it.fn() end)

        local lBlk = CreateNeonBlock(scroll, "ЖИВОЙ ЖУРНАЛ СОБЫТИЙ СЕРВЕРА", C_PURPLE, ICO.cog, 240)
        local lb = vgui.Create("DTextEntry", lBlk) lb:Dock(FILL) lb:SetMultiline(true) lb:SetEditable(false) lb:SetFont("IC9_Mono")
        lb:SetTextColor(C_TEXT) lb:SetValue(table.concat(d.events or {}, "\n"))
        lb.Paint = function(s, w, h) draw.RoundedBox(10, 0, 0, w, h, C_INPUT) s:DrawTextEntryText(C_TEXT, C_MAGENTA, C_CYAN) end
    end

    -- НОВАЯ ВКЛАДКА: РЕДАКТОР РАНГОВ И ЦВЕТОВ ULX (СОЗДАНИЕ, ПЕРЕИМЕНОВАНИЕ, ЦВЕТА, УДАЛЕНИЕ!)
    local function TabRanksEditor()
        ActiveCCTab = "ranks_edit" ClearC()
        local ranks = CurrentPayload.ranks or {}
        local curMeta = nil
        for _, r in ipairs(ranks) do if r.id == EditRankID then curMeta = r break end end
        if not curMeta and ranks[1] then curMeta = ranks[1] EditRankID = curMeta.id end

        local left = vgui.Create("DPanel", content)
        left:Dock(LEFT) left:SetWide(290) left:DockMargin(10, 10, 8, 10) left:DockPadding(10, 10, 10, 10)
        left.Paint = function(s, w, h) draw.RoundedBox(14, 0, 0, w, h, C_BLOCK) end

        local lHdr = vgui.Create("DLabel", left) lHdr:Dock(TOP) lHdr:SetTall(28) lHdr:SetFont("IC9_Sub") lHdr:SetTextColor(C_CYAN)
        lHdr:SetText("ВСЕ РАНГИ ULX (" .. #ranks .. ")")
        local lScroll = vgui.Create("DScrollPanel", left) lScroll:Dock(FILL) StyleScrollBar(lScroll)
        for _, r in ipairs(ranks) do
            local rCol = GetRankColor(r.id)
            local b = CreatePillButton(lScroll, string.upper(r.id) .. "  (" .. tostring(r.immunity) .. ")", rCol, function()
                EditRankID = r.id TabRanksEditor()
            end, EditRankID == r.id, ICO.star)
            b:Dock(TOP) b:DockMargin(0, 0, 4, 6) b:SetTall(40)
        end

        local right = vgui.Create("DScrollPanel", content)
        right:Dock(FILL) right:DockMargin(2, 10, 10, 10) StyleScrollBar(right)

        local m = curMeta or { id = "helper", title = "Хелпер", immunity = 35, r = 0, g = 234, b = 255, staff = false, hardban = false, inherit = "user" }
        local eBlk = CreateNeonBlock(right, "РЕДАКТИРОВАНИЕ / СОЗДАНИЕ РАНГА ULX И ЦВЕТА", GetRankColor(m.id), ICO.color, 540)

        local function LabeledInput(lblTxt, val)
            local row = vgui.Create("DPanel", eBlk) row:Dock(TOP) row:SetTall(38) row:DockMargin(0,0,0,8) row.Paint = function() end
            local lb = vgui.Create("DLabel", row) lb:Dock(LEFT) lb:SetWide(230) lb:SetFont("IC9_Body") lb:SetTextColor(C_TEXT) lb:SetText(lblTxt)
            local inp = vgui.Create("DTextEntry", row) inp:Dock(FILL) StyleInput(inp) inp:SetValue(tostring(val or ""))
            return inp
        end

        local inpId      = LabeledInput("ID ранга (англ., строчными):", m.id)
        local inpTitle   = LabeledInput("Отображаемое название:", m.title)
        local inpImm     = LabeledInput("Иммунитет (0 - 99):", m.immunity)
        local inpInherit = LabeledInput("Наследовать права ULX от:", m.inherit or "user")

        local staffFlag, hbFlag = m.staff == true, m.hardban == true
        local flRow = vgui.Create("DPanel", eBlk) flRow:Dock(TOP) flRow:SetTall(40) flRow:DockMargin(0,0,0,10) flRow.Paint = function() end
        local bStf = CreatePillButton(flRow, "АДМИН-ПАНЕЛЬ (Э): " .. (staffFlag and "ДА" or "НЕТ"), staffFlag and C_GREEN or C_MUTED, function()
            staffFlag = not staffFlag chat.AddText(C_CYAN, "[IRONCLAD] Админ-панель для ранга: " .. (staffFlag and "ДА" or "НЕТ"))
        end)
        local bHB  = CreatePillButton(flRow, "ДОСТУП К ХАРДБАНУ: " .. (hbFlag and "ДА" or "НЕТ"), hbFlag and C_MAGENTA or C_MUTED, function()
            hbFlag = not hbFlag chat.AddText(C_CYAN, "[IRONCLAD] Хардбан для ранга: " .. (hbFlag and "ДА" or "НЕТ"))
        end)
        flRow.PerformLayout = function(s, w, h) local bw = math.floor((w - 10) / 2) bStf:SetPos(0, 0) bStf:SetSize(bw, h) bHB:SetPos(bw + 10, 0) bHB:SetSize(bw, h) end

        -- Интерактивный выбор цвета RGB для ранга!
        local mixer = vgui.Create("DColorMixer", eBlk)
        mixer:Dock(TOP) mixer:SetTall(195) mixer:DockMargin(0, 0, 0, 10)
        mixer:SetPalette(true) mixer:SetAlphaBar(false) mixer:SetWangs(true)
        mixer:SetColor(Color(tonumber(m.r) or 0, tonumber(m.g) or 234, tonumber(m.b) or 255))

        local actRow = vgui.Create("DPanel", eBlk) actRow:Dock(TOP) actRow:SetTall(44) actRow.Paint = function() end
        local bSave = CreatePillButton(actRow, "СОХРАНИТЬ / СОЗДАТЬ РАНГ", C_GREEN, function()
            local col = mixer:GetColor()
            local pack = table.concat({ inpTitle:GetValue(), inpImm:GetValue(), col.r, col.g, col.b, staffFlag and "1" or "0", hbFlag and "1" or "0", inpInherit:GetValue() }, "|")
            SendCCAction("save_rank", inpId:GetValue(), pack, "")
        end, false, ICO.tick)
        local bRen = CreatePillButton(actRow, "ПЕРЕИМЕНОВАТЬ ID", C_GOLD, function()
            SendCCAction("rename_rank", m.id, inpId:GetValue(), inpTitle:GetValue())
        end, false, ICO.wrench)
        local bDel = CreatePillButton(actRow, "УДАЛИТЬ РАНГ", C_RED, function()
            SendCCAction("delete_rank", m.id, "", "")
        end, false, ICO.cross)
        actRow.PerformLayout = function(s, w, h)
            local bw = math.floor((w - 16) / 3)
            bSave:SetPos(0, 0) bSave:SetSize(bw, h)
            bRen:SetPos(bw + 8, 0) bRen:SetSize(bw, h)
            bDel:SetPos((bw + 8) * 2, 0) bDel:SetSize(bw, h)
        end
    end

    local function TabServerControl()
        ActiveCCTab = "server" ClearC()
        local cv = CurrentPayload.svCvars or {}
        local scroll = vgui.Create("DScrollPanel", content) scroll:Dock(FILL) scroll:DockMargin(10,10,10,10) StyleScrollBar(scroll)

        AddFlexButtonBlock(scroll, "ФИЗИКА, ГРАВИТАЦИЯ И ВРЕМЯ (СОХРАНЯЕТСЯ В БД)", C_MAGENTA, ICO.server, {
            { label = "ГРАВИТАЦИЯ 200 (ЛУНА)",     k = "sv_gravity", v = "200", col = C_PURPLE },
            { label = "ГРАВИТАЦИЯ 400 (НИЗКАЯ)",   k = "sv_gravity", v = "400", col = C_CYAN },
            { label = "ГРАВИТАЦИЯ 600 (СТАНДАРТ)", k = "sv_gravity", v = "600", col = C_GREEN },
            { label = "ГРАВИТАЦИЯ 900 (ТЯЖЕЛАЯ)",  k = "sv_gravity", v = "900", col = C_GOLD },
            { label = "ВРЕМЯ 0.5x (СЛОУМО)",       k = "host_timescale", v = "0.5", col = C_MAGENTA },
            { label = "ВРЕМЯ 1.0x (НОРМА)",        k = "host_timescale", v = "1",   col = C_GREEN },
            { label = "ВРЕМЯ 1.5x (УСКОРЕНИЕ)",    k = "host_timescale", v = "1.5", col = C_GOLD }
        }, 3, 40, function(it) SendCCAction("set_sv_cvar", it.k, it.v) end)

        local cvList = {
            { "sv_gravity", "Гравитация (sv_gravity)", 50, 2000 },
            { "sv_airaccelerate", "Ускорение в воздухе (sv_airaccelerate)", 1, 1000 },
            { "sv_accelerate", "Ускорение бега (sv_accelerate)", 1, 50 },
            { "sv_friction", "Трение поверхности (sv_friction)", 1, 30 },
            { "mp_falldamage", "Реалистичный урон от падения (0/1)", 0, 1 },
            { "sbox_maxprops", "Лимит пропов на игрока", 0, 1000 },
            { "sbox_maxnpcs", "Лимит NPC на игрока", 0, 200 },
            { "sbox_maxvehicles", "Лимит транспорта на игрока", 0, 100 },
            { "sbox_maxsents", "Лимит энтити на игрока", 0, 500 },
            { "sbox_noclip", "Разрешить полет игрокам (0/1)", 0, 1 },
            { "sbox_godmode", "Общее бессмертие (0/1)", 0, 1 },
            { "sv_alltalk", "Общий голосовой чат (sv_alltalk 0/1)", 0, 1 },
            { "mp_friendlyfire", "Огонь по своим (mp_friendlyfire 0/1)", 0, 1 },
            { "mp_flashlight", "Фонарик игрокам (mp_flashlight 0/1)", 0, 1 },
            { "sv_voiceenable", "Голосовой чат сервера (0/1)", 0, 1 },
            { "sv_maxvelocity", "Макс. скорость физики (sv_maxvelocity)", 1000, 10000 }
        }
        local pBlk = CreateNeonBlock(scroll, "КРИТИЧЕСКИЕ ПОКАЗАТЕЛИ И ЛИМИТЫ СЕРВЕРА", C_CYAN, ICO.cog, #cvList * 52)
        for _, item in ipairs(cvList) do
            local row = vgui.Create("DPanel", pBlk) row:Dock(TOP) row:SetTall(46) row:DockMargin(0,0,0,6)
            row.Paint = function(s, w, h) draw.RoundedBox(10, 0, 0, w, h, C_CARD) draw.SimpleText(item[2], "IC9_Body", 14, h/2, C_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
            local nw = vgui.Create("DNumberWang", row) nw:Dock(RIGHT) nw:SetWide(110) nw:DockMargin(6, 9, 8, 9) nw:SetMinMax(item[3], item[4]) nw:SetValue(tonumber(cv[item[1]]) or item[3])
            local sb = CreatePillButton(row, "ПРИМЕНИТЬ", C_GREEN, function() SendCCAction("set_sv_cvar", item[1], tostring(nw:GetValue())) end) sb:Dock(RIGHT) sb:SetWide(130) sb:DockMargin(6, 4, 0, 4)
        end

        local rBlk = CreateNeonBlock(scroll, "КАРТА И ПРЯМАЯ КОНСОЛЬ СЕРВЕРА (SUPERADMIN)", C_RED, ICO.wrench, 94)
        local cmdRow = vgui.Create("DPanel", rBlk) cmdRow:Dock(TOP) cmdRow:SetTall(40) cmdRow:DockMargin(0,0,0,10) cmdRow.Paint = function() end
        local cInp = vgui.Create("DTextEntry", cmdRow) cInp:Dock(FILL) cInp:DockMargin(0,0,8,0) StyleInput(cInp, "Команда консоли (напр. sv_password 123) или имя карты...")
        local bRun = CreatePillButton(cmdRow, "ВЫПОЛНИТЬ", C_RED, function() SendCCAction("sv_rcon", cInp:GetValue()) end) bRun:Dock(RIGHT) bRun:SetWide(135)
        local bMap = CreatePillButton(cmdRow, "СМЕНИТЬ КАРТУ", C_GOLD, function() SendCCAction("sv_changemap", cInp:GetValue()) end) bMap:Dock(RIGHT) bMap:SetWide(155) bMap:DockMargin(0,0,8,0)
        local bCln = CreatePillButton(rBlk, "ПОЛНАЯ ОЧИСТКА КАРТЫ (CLEANUP MAP)", C_MAGENTA, function() SendCCAction("sv_cleanup_map") end) bCln:Dock(TOP) bCln:SetTall(42)
    end

    local function TabOptimizer()
        ActiveCCTab = "optimizer" ClearC()
        local d = CurrentPayload
        local scroll = vgui.Create("DScrollPanel", content) scroll:Dock(FILL) scroll:DockMargin(10,10,10,10) StyleScrollBar(scroll)
        local oBlk = CreateNeonBlock(scroll, "УРОВНИ ОПТИМИЗАЦИИ СЕРВЕРА (0 - 3)", C_GREEN, ICO.bolt, 4 * 70)
        local cur = tonumber(d.optLevel) or 1
        for _, l in ipairs({
            { 0, "УРОВЕНЬ 0: СТАНДАРТ",   "Ванильная физика и сеть. Только анти-краш.", C_MUTED },
            { 1, "УРОВЕНЬ 1: БАЛАНС",     "Умный сон пропов, мягкий GC, параллельные снапшоты.", C_CYAN },
            { 2, "УРОВЕНЬ 2: ТУРБО",      "Агрессивный сон физики, удаление мусора, ускоренный GC.", C_GOLD },
            { 3, "УРОВЕНЬ 3: УЛЬТРА FPS", "Максимум Tickrate: жесткий лимит активной физики.", C_MAGENTA }
        }) do
            local act = (cur == l[1])
            local row = vgui.Create("DPanel", oBlk) row:Dock(TOP) row:SetTall(62) row:DockMargin(0,0,0,8)
            row.Paint = function(s, w, h)
                draw.RoundedBox(12, 0, 0, w, h, act and C_CARD_HOV or C_CARD) draw.RoundedBox(2, 6, 12, 4, h - 24, act and C_GREEN or l[4])
                draw.SimpleText(l[2] .. (act and "  [ АКТИВЕН ]" or ""), "IC9_Sub", 20, 20, act and C_GREEN or l[4], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(l[3], "IC9_Body", 20, 44, C_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            if not act then local b = CreatePillButton(row, "ВКЛЮЧИТЬ", l[4], function() SendCCAction("set_opt", tostring(l[1])) end) b:Dock(RIGHT) b:SetWide(130) b:DockMargin(6, 11, 10, 11) end
        end

        local clsList = d.topClasses or {}
        local cBlk = CreateNeonBlock(scroll, "МАССОВЫЕ ОБЪЕКТЫ НА КАРТЕ", C_GOLD, ICO.bricks, math.max(30, #clsList * 46))
        for _, item in ipairs(clsList) do
            local r = vgui.Create("DPanel", cBlk) r:Dock(TOP) r:SetTall(40) r:DockMargin(0,0,0,6)
            r.Paint = function(s, w, h) draw.RoundedBox(10, 0, 0, w, h, C_CARD) draw.SimpleText(item.cls, "IC9_Mono", 14, h/2, C_CYAN, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) draw.SimpleText(tostring(item.count) .. " шт.", "IC9_Sub", w - 140, h/2, C_GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
            local b = CreatePillButton(r, "УДАЛИТЬ", C_RED, function() SendCCAction("clean_class", item.cls) end) b:Dock(RIGHT) b:SetWide(115) b:DockMargin(4,4,4,4)
        end
    end

    local function TabScanner()
        ActiveCCTab = "scanner" ClearC()
        local d = CurrentPayload
        local scroll = vgui.Create("DScrollPanel", content) scroll:Dock(FILL) scroll:DockMargin(10,10,10,10) StyleScrollBar(scroll)
        AddFlexButtonBlock(scroll, "СКАНЕР УЯЗВИМОСТЕЙ И ЛАГАЮЩИХ АДДОНОВ", C_CYAN, ICO.bug, {
            { label = "ПОЛНЫЙ СКАН + FPS ЗАМЕР", fn = function() SendCCAction("full_scan") end, col = C_GREEN },
            { label = "ЗАМЕР FPS (10 СЕК)",      fn = function() SendCCAction("run_profiler") end, col = C_CYAN }
        }, 2, 42, function(it) it.fn() end)

        local lags = d.topLagAddons or {}
        local lBlk = CreateNeonBlock(scroll, "ТОП ПОЖИРАТЕЛЕЙ CPU", C_GOLD, ICO.bolt, math.max(30, #lags * 44))
        for i, a in ipairs(lags) do
            local r = vgui.Create("DPanel", lBlk) r:Dock(TOP) r:SetTall(38) r:DockMargin(0,0,0,6)
            r.Paint = function(s, w, h) draw.RoundedBox(10, 0, 0, w, h, C_CARD) draw.SimpleText(string.format("#%02d  %s", i, a.addon), "IC9_Body", 14, h/2, C_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) draw.SimpleText(string.format("%.2f мс (~%.2f%%)", tonumber(a.totalMs) or 0, tonumber(a.share) or 0), "IC9_Sub", w - 14, h/2, C_GREEN, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
        end

        local matches = d.scanMatches or {}
        local tBlk = CreateNeonBlock(scroll, "НАЙДЕННЫЕ УГРОЗЫ (" .. tostring(d.scanThreats or 0) .. ")", C_RED, ICO.ban, math.max(30, #matches * 42))
        for _, m in ipairs(matches) do
            local r = vgui.Create("DPanel", tBlk) r:Dock(TOP) r:SetTall(36) r:DockMargin(0,0,0,6)
            r.Paint = function(s, w, h) draw.RoundedBox(10, 0, 0, w, h, C_CARD) draw.SimpleText(tostring(m.pattern) .. " -> " .. tostring(m.path) .. ":" .. tostring(m.line or 0), "IC9_Mono", 12, h/2, C_GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        end
    end

    local function TabModules()
        ActiveCCTab = "modules" ClearC()
        local mods = CurrentPayload.modules or {}
        local scroll = vgui.Create("DScrollPanel", content) scroll:Dock(FILL) scroll:DockMargin(10,10,10,10) StyleScrollBar(scroll)
        local mBlk = CreateNeonBlock(scroll, "МОДУЛЬНАЯ ПАЗЛ-ШИНА IRONCLAD", C_PURPLE, ICO.bricks, math.max(40, #mods * 86))
        for _, m in ipairs(mods) do
            local sc = (m.status == "ONLINE" and C_GREEN) or (m.status == "DISABLED" and C_MUTED) or C_GOLD
            local r = vgui.Create("DPanel", mBlk) r:Dock(TOP) r:SetTall(78) r:DockMargin(0,0,0,8)
            r.Paint = function(s, w, h)
                draw.RoundedBox(12, 0, 0, w, h, C_CARD) draw.RoundedBox(2, 6, 12, 4, h - 24, sc)
                draw.SimpleText(string.format("[%s]  %s  v%s", m.status, m.name, m.version), "IC9_Sub", 20, 20, sc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(m.description, "IC9_Body", 20, 44, C_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText("Статус: " .. tostring(m.statusText), "IC9_Btn", 20, 64, C_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            if not m.core then
                local b = CreatePillButton(r, m.enabled and "ВЫКЛ" or "ВКЛ", m.enabled and C_RED or C_GREEN, function() SendCCAction("toggle_module", m.id, m.enabled and "0" or "1") end)
                b:Dock(RIGHT) b:SetWide(100) b:DockMargin(6, 18, 10, 18)
            end
        end
    end

    local function TabShieldAndAI()
        ActiveCCTab = "config" ClearC()
        local d = CurrentPayload
        local scroll = vgui.Create("DScrollPanel", content) scroll:Dock(FILL) scroll:DockMargin(10,10,10,10) StyleScrollBar(scroll)
        local cfg = d.cfg or {}
        local sList = {
            { "net_burst_max", "Лимит сетевых пакетов/сек", 20, 300, cfg.net_burst_max or 65 },
            { "concmd_burst_max", "Лимит консольных команд/сек", 15, 250, cfg.concmd_burst_max or 45 },
            { "max_collisions_per_sec", "Макс. физ. соударений/сек", 10, 150, cfg.max_collisions_per_sec or 35 },
            { "max_phys_velocity", "Макс. скорость пропа", 5000, 80000, cfg.max_phys_velocity or 30000 },
            { "cache_clean_interval", "Интервал очистки ОЗУ (сек)", 45, 900, cfg.cache_clean_interval or 180 }
        }
        local cBlk = CreateNeonBlock(scroll, "ПАРАМЕТРЫ ЩИТА IRONCLAD (SQLITE)", C_CYAN, ICO.shield, #sList * 52)
        for _, sInfo in ipairs(sList) do
            local r = vgui.Create("DPanel", cBlk) r:Dock(TOP) r:SetTall(46) r:DockMargin(0,0,0,6)
            r.Paint = function(s, w, h) draw.RoundedBox(10, 0, 0, w, h, C_CARD) draw.SimpleText(sInfo[2], "IC9_Body", 14, h/2, C_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
            local nw = vgui.Create("DNumberWang", r) nw:Dock(RIGHT) nw:SetWide(110) nw:DockMargin(6, 9, 8, 9) nw:SetMinMax(sInfo[3], sInfo[4]) nw:SetValue(sInfo[5])
            local sb = CreatePillButton(r, "СОХРАНИТЬ", C_GREEN, function() SendCCAction("set_cfg", sInfo[1], tostring(nw:GetValue())) end) sb:Dock(RIGHT) sb:SetWide(126) sb:DockMargin(6, 4, 0, 4)
        end

        local aiBlk = CreateNeonBlock(scroll, "ИИ-ПАСПОРТ ДИАГНОСТИКИ", C_GREEN, ICO.bug, 260)
        local cp = CreatePillButton(aiBlk, "СКОПИРОВАТЬ ОТЧЕТ ДЛЯ НЕЙРОСЕТИ", C_GREEN, function() SetClipboardText(tostring(d.aiReportText or "")) chat.AddText(C_CYAN, "[IRONCLAD] ", C_GREEN, "Скопировано!") end)
        cp:Dock(TOP) cp:DockMargin(0,0,0,8)
        local bx = vgui.Create("DTextEntry", aiBlk) bx:Dock(FILL) bx:SetMultiline(true) bx:SetEditable(false) bx:SetFont("IC9_Mono") bx:SetTextColor(C_TEXT) bx:SetValue(tostring(d.aiReportText or ""))
        bx.Paint = function(s, w, h) draw.RoundedBox(10, 0, 0, w, h, C_INPUT) s:DrawTextEntryText(C_TEXT, C_MAGENTA, C_CYAN) end
    end

    local tabMap = {
        dashboard  = TabDashboard,
        server     = TabServerControl,
        players    = function() ActiveCCTab = "players" ClearC() PopulatePlayersView(content, CurrentPayload) end,
        ranks_edit = TabRanksEditor,
        events     = function() ActiveCCTab = "events" ClearC() PopulateEventsView(content, CurrentPayload) end,
        announce   = function() ActiveCCTab = "announce" ClearC() PopulateAnnounceView(content, CurrentPayload) end,
        bans       = function() ActiveCCTab = "bans" ClearC() PopulateBansView(content, CurrentPayload) end,
        ratings    = function() ActiveCCTab = "ratings" ClearC() PopulateAdminRatingsView(content, CurrentPayload) end,
        pointshop  = function() ActiveCCTab = "pointshop" ClearC() PopulateDedShop1View(content, CurrentPayload) end,
        optimizer  = TabOptimizer,
        scanner    = TabScanner,
        modules    = TabModules,
        config     = TabShieldAndAI
    }

    local navTabs = {
        { "dashboard",  "ДАШБОРД",             C_CYAN,    ICO.shield },
        { "server",     "УПРАВЛЕНИЕ СЕРВЕРОМ", C_RED,     ICO.server },
        { "players",    "ИГРОКИ И НАКАЗАНИЯ",  C_GREEN,   ICO.group },
        { "ranks_edit", "РАНГИ И ЦВЕТА ULX",   C_PURPLE,  ICO.color },
        { "events",     "ИВЕНТЫ И СБОРЫ",      C_MAGENTA, ICO.star },
        { "announce",   "ОПОВЕЩЕНИЕ",          C_GOLD,    ICO.sound },
        { "bans",       "БАНЫ И ХАРДБАНЫ",     C_RED,     ICO.ban },
        { "ratings",    "РЕЙТИНГ АДМИНОВ",     C_GOLD,    ICO.award },
        { "pointshop",  "POINTSHOP 1",         C_GREEN,   ICO.coins },
        { "optimizer",  "ОПТИМИЗАЦИЯ 0-3",     C_GREEN,   ICO.bolt },
        { "scanner",    "СКАНЕР И ЛАГИ",       C_GOLD,    ICO.bug },
        { "modules",    "МОДУЛИ / ПАЗЛ",       C_PURPLE,  ICO.bricks },
        { "config",     "ЩИТ И ИИ-ОТЧЕТ",      C_CYAN,    ICO.cog }
    }
    local navScroll = vgui.Create("DScrollPanel", nav) navScroll:Dock(FILL) StyleScrollBar(navScroll)
    for _, t in ipairs(navTabs) do
        local tb = CreatePillButton(navScroll, t[2], t[3], tabMap[t[1]], ActiveCCTab == t[1], t[4])
        tb:Dock(TOP) tb:DockMargin(0, 0, 4, 8) tb:SetTall(42)
    end
    (tabMap[ActiveCCTab] or TabDashboard)()
end

net.Receive("Ironclad_NeonCC_Sync", function()
    local compLen = tonumber(net.ReadUInt(32)) or 0
    if compLen <= 0 or compLen > 65000 then return end
    local jsonStr = util.Decompress(net.ReadData(compLen))
    if not jsonStr then return end
    local tbl = util.JSONToTable(jsonStr)
    if type(tbl) ~= "table" then return end
    if tbl.mode == "staff" then BuildStaffPanel(tbl) else BuildMainCCMenu(tbl) end
end)

