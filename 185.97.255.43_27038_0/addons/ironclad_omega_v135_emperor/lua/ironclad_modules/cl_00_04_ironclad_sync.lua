-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/cl_00_04_ironclad_sync.lua
-- ============================================================================
-- IRONCLAD OMEGA V130 ULTIMATE - OWNER 2FA AUTH UI & SYNC (CLIENT ONLY)
-- Приём глобального стиля/настроек + неоновое окно ввода ключа Владельца
-- Открывается автоматически при входе с нового устройства после приветствия
-- ============================================================================

if SERVER then return end

_G.Ironclad = _G.Ironclad or {}
Ironclad.Auth = Ironclad.Auth or {}

local IsValid = IsValid
local draw_RoundedBox = draw.RoundedBox
local draw_SimpleText = draw.SimpleText
local surface_SetDrawColor = surface.SetDrawColor
local surface_DrawOutlinedRect = surface.DrawOutlinedRect

-- ============================================================================
-- 1. ПРИЁМ ГЛОБАЛЬНОГО СОСТОЯНИЯ И УВЕДОМЛЕНИЙ ОТ СЕРВЕРА
-- ============================================================================
net.Receive("IC_Core_SyncState", function()
    local len = net.ReadUInt(16)
    if not len or len == 0 or len > 60000 then return end
    local comp = net.ReadData(len)
    local json = util.Decompress(comp)
    if not json then return end
    local data = util.JSONToTable(json)
    if not istable(data) then return end

    if istable(data.settings) then
        for k, v in pairs(data.settings) do
            Ironclad.Settings[k] = v
        end
        if Ironclad.UI and Ironclad.UI.ApplyTheme then
            Ironclad.UI.ApplyTheme(Ironclad.Settings.active_theme or "cyber_neon")
        end
    end
    if istable(data.modules) then
        for k, v in pairs(data.modules) do
            Ironclad.ModuleStates[k] = v
        end
    end
    hook.Run("Ironclad_GlobalStateUpdated")
end)

net.Receive("IC_Core_Notify", function()
    local text = net.ReadString()
    local kind = net.ReadString()
    local dur  = net.ReadFloat()
    if Ironclad.UI and Ironclad.UI.Notify then
        Ironclad.UI.Notify(text, kind, dur)
    end
end)

-- ============================================================================
-- 2. НЕОНОВОЕ ОКНО 2FA-ПОДТВЕРЖДЕНИЯ ВЛАДЕЛЬЦА
-- ============================================================================
local authFrame = nil
local authStatusLbl = nil

function Ironclad.Auth.OpenWindow(mode, infoMsg)
    if IsValid(authFrame) then authFrame:Close() end

    local isSetup = (mode == "setup")
    local title = isSetup and "СОЗДАНИЕ КЛЮЧА ВЛАДЕЛЬЦА (2FA)" or "ПОДТВЕРЖДЕНИЕ ВЛАДЕЛЬЦА (2FA)"
    local sub   = isSetup and "Задайте секретный пароль один раз для защиты аккаунта Дедушки" or "Обнаружен вход с нового устройства - подтвердите личность"

    local fr = Ironclad.UI.CreateFrame(500, 340, title, sub)
    fr:SetZPos(32750)
    fr:SetDrawOnTop(true)
    fr:MakePopup()
    fr:SetKeyboardInputEnabled(true)
    authFrame = fr

    local info = vgui.Create("DPanel", fr)
    info:Dock(TOP)
    info:DockMargin(18, 72, 18, 10)
    info:SetTall(58)
    info.Paint = function(_, w, h)
        local C = Ironclad.UI.C
        draw_RoundedBox(8, 0, 0, w, h, C.card)
        draw_RoundedBox(2, 0, 8, 3, h - 16, isSetup and C.gold or C.accent)
        local line1 = isSetup and "Этот ключ хранится в зашифрованном виде только на сервере." or "До ввода верного ключа админ-права и команды временно заморожены."
        local line2 = (infoMsg and infoMsg ~= "") and infoMsg or (isSetup and "Никто не сможет управлять сервером с чужого ПК." or "После подтверждения это устройство можно запомнить на 30 дней.")
        draw_SimpleText(line1, "IC_UI_Small", 14, 12, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw_SimpleText(line2, "IC_UI_Small", 14, 32, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local entryWrap = vgui.Create("DPanel", fr)
    entryWrap:Dock(TOP)
    entryWrap:DockMargin(18, 4, 18, 8)
    entryWrap:SetTall(44)
    entryWrap.Paint = function(_, w, h)
        local C = Ironclad.UI.C
        draw_RoundedBox(8, 0, 0, w, h, C.panel)
        surface_SetDrawColor(C.border.r, C.border.g, C.border.b, 140)
        surface_DrawOutlinedRect(0, 0, w, h, 1)
    end

    local entry = vgui.Create("DTextEntry", entryWrap)
    entry:Dock(FILL)
    entry:DockMargin(12, 6, 12, 6)
    entry:SetFont("IC_UI_Sub")
    entry:SetPlaceholderText(isSetup and "Придумайте секретный ключ (от 4 символов)..." or "Введите секретный ключ Владельца...")
    entry:SetDrawBackground(false)
    entry:SetTextColor(Color(240, 246, 255))
    entry:SetCursorColor(Color(0, 220, 255))
    entry:SetPlaceholderColor(Color(135, 155, 185))
    entry:RequestFocus()

    local trustCheck = true
    local trustBtn = vgui.Create("DButton", fr)
    trustBtn:Dock(TOP)
    trustBtn:DockMargin(18, 2, 18, 8)
    trustBtn:SetTall(30)
    trustBtn:SetText("")
    trustBtn.Paint = function(_, w, h)
        local C = Ironclad.UI.C
        draw_RoundedBox(6, 0, 5, 20, 20, trustCheck and C.green or C.panel)
        if trustCheck then
            draw_SimpleText("V", "IC_UI_Small", 10, 15, C.bg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        draw_SimpleText("Запомнить это устройство на 30 дней (не спрашивать на своём ПК)", "IC_UI_Small", 30, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    trustBtn.DoClick = function()
        trustCheck = not trustCheck
        Ironclad.UI.PlayClick()
    end

    authStatusLbl = vgui.Create("DLabel", fr)
    authStatusLbl:Dock(TOP)
    authStatusLbl:DockMargin(20, 2, 20, 6)
    authStatusLbl:SetTall(22)
    authStatusLbl:SetFont("IC_UI_Small")
    authStatusLbl:SetText("")
    authStatusLbl:SetTextColor(Ironclad.UI.C.orange)

    local function SubmitKey()
        local val = string.Trim(entry:GetValue() or "")
        if #val < 4 then
            authStatusLbl:SetText("Введите минимум 4 символа.")
            authStatusLbl:SetTextColor(Ironclad.UI.C.red)
            Ironclad.UI.PlayError()
            return
        end
        net.Start("IC_Auth_Submit")
            net.WriteString(isSetup and "setup" or "verify")
            net.WriteString(val)
            net.WriteString("")
            net.WriteBool(trustCheck)
        net.SendToServer()
    end

    entry.OnEnter = SubmitKey

    local submitBtn = Ironclad.UI.CreateButton(fr, isSetup and "СОХРАНИТЬ КЛЮЧ И АКТИВИРОВАТЬ ЗАЩИТУ" or "ПОДТВЕРДИТЬ И РАЗБЛОКИРОВАТЬ ПРАВА", Ironclad.UI.C.green, SubmitKey)
    submitBtn:Dock(BOTTOM)
    submitBtn:DockMargin(18, 6, 18, 18)
    submitBtn:SetTall(44)
end

net.Receive("IC_Auth_Prompt", function()
    local mode = net.ReadString()
    local msg  = net.ReadString()
    Ironclad.Auth.OpenWindow(mode, msg)
end)

net.Receive("IC_Auth_Result", function()
    local ok  = net.ReadBool()
    local msg = net.ReadString()
    if ok then
        if IsValid(authFrame) then authFrame:Close() end
        Ironclad.UI.Notify(msg, "success", 6)
    else
        Ironclad.UI.PlayError()
        if IsValid(authStatusLbl) then
            authStatusLbl:SetText(msg)
            authStatusLbl:SetTextColor(Ironclad.UI.C.red)
        end
    end
end)

-- Автоматическая проверка 2FA сразу после приветствия (или через 4.5 сек после входа)
hook.Add("InitPostEntity", "Ironclad_V130_ClientAuthCheck", function()
    timer.Simple(4.5, function()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        if not Ironclad.IsMasterOwner(lp) then return end
        if not Ironclad.Settings.auth_enabled then return end
        if lp:GetNWBool("IC_OwnerVerified", false) then return end

        -- Если открыт экран приветствия MOTD, ждём его закрытия, чтобы 2FA появился сразу ПОСЛЕ приветствия
        timer.Create("Ironclad_V130_WaitMOTDForAuth", 0.6, 120, function()
            local p = LocalPlayer()
            if not IsValid(p) or p:GetNWBool("IC_OwnerVerified", false) then
                timer.Remove("Ironclad_V130_WaitMOTDForAuth")
                return
            end
            local motdOpen = _G.IronMOTD and IsValid(_G.IronMOTD.Frame)
            if not motdOpen then
                timer.Remove("Ironclad_V130_WaitMOTDForAuth")
                net.Start("IC_Auth_Submit")
                    net.WriteString("request_prompt")
                    net.WriteString("")
                    net.WriteString("")
                    net.WriteBool(true)
                net.SendToServer()
            end
        end)
    end)
end)

-- Ненавязчивая верхняя плашка, если аккаунт Дедушки заморожен до ввода ключа
hook.Add("HUDPaint", "Ironclad_V130_FrozenOwnerBanner", function()
    if true then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not Ironclad.IsMasterOwner(lp) then return end
    if not Ironclad.Settings.auth_enabled then return end
    if lp:GetNWBool("IC_OwnerVerified", false) then return end
    if IsValid(authFrame) then return end

    local C = Ironclad.UI.C
    local bw, bh = 470, 34
    local bx = math.floor((ScrW() - bw) * 0.5)
    draw_RoundedBox(8, bx, 12, bw, bh, C.bg)
    draw_RoundedBox(2, bx, 16, 4, bh - 8, C.orange)
    draw_SimpleText("ЗАЩИТА ВЛАДЕЛЬЦА: ПРАВА ЗАМОРОЖЕНЫ  |  ВВЕДИТЕ !ключ ИЛИ В КОНСОЛЬ ic_auth", "IC_UI_Small", bx + bw * 0.5, 12 + bh * 0.5, C.orange, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

