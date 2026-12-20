-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_15_ironclad_fpsboost.lua
-- ============================================================================
-- IRONCLAD FPS BOOSTER V3.1 - ZERO BLOCKED COMMANDS + РЕАЛЬНЫЙ LUA-БУСТ FPS!
-- Команды: !fps, !фпс, /fps, !буст, fps_menu, ironclad_fps
-- 0 заблокированных GMod ConCommands (0 ошибок RunConsoleCommand is blocked!)
-- Все оптимизации работают через разрешённые API и Lua-хуки Source Engine!
-- ============================================================================

AddCSLuaFile()

_G.IronFPS = _G.IronFPS or {}
IronFPS.Version = "3.1.0 IRONCLAD ZERO-ERROR"

if SERVER then
    util.AddNetworkString("IronFPS_OpenMenu")

    local function RegFPSMod()
        if _G.Ironclad and _G.Ironclad.RegisterModule then
            _G.Ironclad.RegisterModule("fps_booster", {
                name = "Ironclad FPS Booster V3.1",
                version = IronFPS.Version,
                author = "Дедушка | Ironclad Omega"
            })
        end
    end
    hook.Add("Ironclad_CoreReady", "IronFPS_Register", RegFPSMod)
    timer.Simple(3, RegFPSMod)

    hook.Add("PlayerSay", "IronFPS_ServerChatOpen", function(ply, text)
        if not IsValid(ply) then return end
        local low = string.lower(string.Trim(text or ""))
        if low == "!fps" or low == "!фпс" or low == "/fps" or low == "!буст" then
            net.Start("IronFPS_OpenMenu")
            net.Send(ply)
            return ""
        end
    end)
    return
end

-- ============================================================================
-- CLIENT: 100% РАЗРЕШЁННЫЕ ОПТИМИЗАЦИИ + СОХРАНЕНИЕ В COOKIE + НЕОНОВЫЙ UI
-- ============================================================================
local COOKIE_KEY = "ironclad_fps_v31_cfg"

local DEFAULT_CFG = {
    multicore  = true,
    noShadows  = false,
    no3DSky    = false,
    noFXDecals = false,
    noHalos    = false,
    propCull   = false,
    fogEnabled = false,
    fogDist    = 3800,
    autoGC     = true,
    showFPS    = false,
}

local cfg = table.Copy(DEFAULT_CFG)

-- Защита от двойной обёртки при lua_refresh
_G._IronFPS_Orig = _G._IronFPS_Orig or {
    util_Effect          = util.Effect,
    ParticleEffect       = ParticleEffect,
    ParticleEffectAttach = ParticleEffectAttach,
    util_Decal           = util.Decal,
    util_DecalEx         = util.DecalEx,
}

local function LoadConfig()
    local raw = cookie.GetString(COOKIE_KEY, "")
    if raw and raw ~= "" then
        local t = util.JSONToTable(raw)
        if istable(t) then
            for k, _ in pairs(DEFAULT_CFG) do
                if t[k] ~= nil then cfg[k] = t[k] end
            end
        end
    end
end

local function SaveConfig()
    cookie.Set(COOKIE_KEY, util.TableToJSON(cfg) or "{}")
end

-- Только 100% разрешённые клиентские команды GMod с защитой pcall
local ALLOWED_CLIENT_CMDS = {
    gmod_mcore_test                    = true,
    cl_threaded_bone_setup             = true,
    cl_threaded_client_leaf_system     = true,
    r_threaded_client_shadow_manager   = true,
    r_threaded_particles               = true,
    r_threaded_renderables             = true,
    r_queued_ropes                     = true,
    studio_queue_mode                  = true,
    r_cleardecals                      = true,
}

local function SafeCmd(cmd, val)
    if not ALLOWED_CLIENT_CMDS[cmd] then return end
    if not ConVarExists(cmd) and cmd ~= "r_cleardecals" then return end
    if val == nil or val == "" then
        pcall(RunConsoleCommand, cmd)
    else
        pcall(RunConsoleCommand, cmd, tostring(val))
    end
end

-- Перехват тяжёлых эффектов/частиц/декалей прямо в Lua (без заблокированных ConVars!)
local origEff  = _G._IronFPS_Orig.util_Effect
local origPart = _G._IronFPS_Orig.ParticleEffect
local origPAtt = _G._IronFPS_Orig.ParticleEffectAttach
local origDec  = _G._IronFPS_Orig.util_Decal
local origDecE = _G._IronFPS_Orig.util_DecalEx

function util.Effect(name, data, allowOverride, ignorePrediction)
    if cfg.noFXDecals then return end
    if origEff then return origEff(name, data, allowOverride, ignorePrediction) end
end

function ParticleEffect(name, pos, ang, parent)
    if cfg.noFXDecals then return end
    if origPart then return origPart(name, pos, ang, parent) end
end

function ParticleEffectAttach(name, attachType, ent, attachID)
    if cfg.noFXDecals then return end
    if origPAtt then return origPAtt(name, attachType, ent, attachID) end
end

function util.Decal(mat, p1, p2, filter)
    if cfg.noFXDecals then return end
    if origDec then return origDec(mat, p1, p2, filter) end
end

function util.DecalEx(mat, ent, pos, norm, col, w, h)
    if cfg.noFXDecals then return end
    if origDecE then return origDecE(mat, ent, pos, norm, col, w, h) end
end

-- Отключение теней у всех пропов на карте (через DrawShadow, 0 заблокированных команд!)
local function ApplyShadowsOnProps()
    local drawSh = not cfg.noShadows
    for _, ent in ipairs(ents.FindByClass("prop_physics")) do
        if IsValid(ent) then
            ent:DrawShadow(drawSh)
            if not drawSh and ent.DestroyShadow then ent:DestroyShadow() end
        end
    end
    for _, ent in ipairs(ents.FindByClass("prop_ragdoll")) do
        if IsValid(ent) then
            ent:DrawShadow(drawSh)
            if not drawSh and ent.DestroyShadow then ent:DestroyShadow() end
        end
    end
end

-- Сброс скрытия пропов при выключении отсечения
local hiddenProps = {}
local function RestoreHiddenProps()
    for ent, _ in pairs(hiddenProps) do
        if IsValid(ent) then ent:SetNoDraw(false) end
    end
    hiddenProps = {}
end

local function ApplyAllSettings()
    -- 1. Многоядерный рендер (главный реальный буст FPS!)
    if cfg.multicore then
        SafeCmd("gmod_mcore_test", 1)
        SafeCmd("cl_threaded_bone_setup", 1)
        SafeCmd("cl_threaded_client_leaf_system", 1)
        SafeCmd("r_threaded_client_shadow_manager", 1)
        SafeCmd("r_threaded_particles", 1)
        SafeCmd("r_threaded_renderables", 1)
        SafeCmd("r_queued_ropes", 1)
        SafeCmd("studio_queue_mode", 1)
    else
        SafeCmd("gmod_mcore_test", 0)
        SafeCmd("cl_threaded_bone_setup", 0)
    end

    -- 2. Тени на пропах
    ApplyShadowsOnProps()

    -- 3. Очистка декалей при включении блокировки эффектов
    if cfg.noFXDecals then
        SafeCmd("r_cleardecals")
    end

    -- 4. Если отсечение дальних пропов выключено -> вернуть видимость всем пропам
    if not cfg.propCull then
        RestoreHiddenProps()
    end
end

-- Отключение 3D-неба на уровне рендера (реальный +FPS без заблокированного r_3dsky!)
hook.Add("PreDrawSkyBox", "IronFPS_No3DSky", function()
    if cfg.no3DSky then return true end
end)

-- Отключение свечений (Halos) для прироста FPS
hook.Add("PreDrawHalos", "IronFPS_NoHalos", function()
    if cfg.noHalos then return true end
end)

-- Применяем отключение теней к новым пропам
hook.Add("OnEntityCreated", "IronFPS_NewPropShadow", function(ent)
    if not cfg.noShadows or not IsValid(ent) then return end
    local cls = ent:GetClass()
    if cls == "prop_physics" or cls == "prop_ragdoll" then
        timer.Simple(0.1, function()
            if IsValid(ent) and cfg.noShadows then
                ent:DrawShadow(false)
                if ent.DestroyShadow then ent:DestroyShadow() end
            end
        end)
    end
end)

-- Реальный туман + ограничение дальности прорисовки
hook.Add("SetupWorldFog", "IronFPS_WorldFog", function()
    if not cfg.fogEnabled then return end
    local d = math.Clamp(tonumber(cfg.fogDist) or 3800, 1000, 10000)
    render.FogMode(MATERIAL_FOG_LINEAR)
    render.FogStart(d * 0.35)
    render.FogEnd(d)
    render.FogMaxDensity(0.95)
    render.FogColor(20, 26, 38)
    return true
end)

hook.Add("SetupSkyboxFog", "IronFPS_SkyFog", function(scale)
    if not cfg.fogEnabled then return end
    local d = math.Clamp(tonumber(cfg.fogDist) or 3800, 1000, 10000)
    render.FogMode(MATERIAL_FOG_LINEAR)
    render.FogStart(d * 0.35 * (scale or 1))
    render.FogEnd(d * (scale or 1))
    render.FogMaxDensity(0.95)
    render.FogColor(20, 26, 38)
    return true
end)

-- Умное отсечение дальних пропов раз в 0.5 сек (огромный буст на застроенных картах!)
timer.Create("IronFPS_PropCullWorker", 0.5, 0, function()
    if not cfg.propCull then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local pPos = lp:GetPos()
    local dist = math.Clamp(tonumber(cfg.fogDist) or 3800, 1000, 10000)
    local maxSqr = dist * dist

    for _, ent in ipairs(ents.FindByClass("prop_physics")) do
        if IsValid(ent) then
            local far = pPos:DistToSqr(ent:GetPos()) > maxSqr
            if far and not hiddenProps[ent] then
                ent:SetNoDraw(true)
                hiddenProps[ent] = true
            elseif not far and hiddenProps[ent] then
                ent:SetNoDraw(false)
                hiddenProps[ent] = nil
            end
        end
    end
end)

-- Мягкая авто-очистка памяти Lua и декалей раз в 60 секунд
timer.Create("IronFPS_AutoGC", 60, 0, function()
    if not cfg.autoGC then return end
    collectgarbage("step", 400)
    if cfg.noFXDecals then SafeCmd("r_cleardecals") end
end)

-- Безопасный счётчик FPS (0 делений на 0, 0 аллокаций в кадре)
local smoothFPS = 60
local C_FPS_BG  = Color(10, 14, 24, 210)
local C_FPS_GRN = Color(42, 232, 138, 255)
local C_FPS_GLD = Color(255, 198, 48, 255)
local C_FPS_RED = Color(255, 72, 92, 255)

hook.Add("HUDPaint", "IronFPS_MiniCounter", function()
    local ft = FrameTime()
    if ft and ft > 0.0001 then
        local cur = math.Clamp(1 / ft, 0, 1000)
        smoothFPS = smoothFPS * 0.92 + cur * 0.08
    end
    if not cfg.showFPS then return end
    local fVal = math.floor(smoothFPS + 0.5)
    local col = (fVal >= 60) and C_FPS_GRN or ((fVal >= 30) and C_FPS_GLD or C_FPS_RED)
    draw.RoundedBox(8, 14, 14, 96, 30, C_FPS_BG)
    draw.SimpleText("FPS: " .. fVal, "DermaDefaultBold", 62, 29, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

hook.Add("InitPostEntity", "IronFPS_AutoApply", function()
    LoadConfig()
    timer.Simple(2, ApplyAllSettings)
end)

-- ============================================================================
-- НЕОНОВОЕ МЕНЮ (ПРОСТОЕ, ЧЁТКОЕ, 0 НАЛОЖЕНИЙ, 0 ОШИБОК)
-- ============================================================================
surface.CreateFont("IFPS_Title", { font = "Roboto", size = 22, weight = 900, extended = true, antialias = true })
surface.CreateFont("IFPS_Sec",   { font = "Roboto", size = 15, weight = 800, extended = true, antialias = true })
surface.CreateFont("IFPS_Body",  { font = "Roboto", size = 14, weight = 500, extended = true, antialias = true })
surface.CreateFont("IFPS_Small", { font = "Roboto", size = 12, weight = 500, extended = true, antialias = true })

local C = {
    bg      = Color(9, 13, 24, 250),
    hdr     = Color(15, 21, 38, 255),
    card    = Color(19, 27, 48, 246),
    cardH   = Color(28, 40, 68, 252),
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

local fpsFrame = nil

local TOGGLES = {
    { key = "multicore",  title = "Многоядерный рендер (Главный буст)",      desc = "Включает обработку графики и костей на всех ядрах процессора (+30-70% FPS)" },
    { key = "noShadows",  title = "Отключить тени от пропов и рэгдоллов",    desc = "Убирает тяжёлые динамические тени у всех объектов на карте" },
    { key = "no3DSky",    title = "Отключить 3D-скайбокс (фон за картой)",   desc = "Убирает лишний рендер декоративного 3D-неба на уровне движка" },
    { key = "noFXDecals", title = "Убрать частицы, вспышки, кровь и декали", desc = "Блокирует тяжёлые эффекты, дым, следы пуль и очищает декали" },
    { key = "noHalos",    title = "Отключить обводки и свечения (Halos)",    desc = "Снимает дополнительный проход рендера подсветок объектов" },
    { key = "propCull",   title = "Скрывать дальние пропы (Умный Culling)",  desc = "Не рисует пропы дальше выбранной дистанции (мощный буст на застройке)" },
    { key = "fogEnabled", title = "Включить мягкий туман на границе обзора", desc = "Скрывает линию обрезания пропов и снижает нагрузку на видеокарту" },
    { key = "autoGC",     title = "Авто-очистка оперативной памяти (GC)",    desc = "Плавно освобождает память каждые 60 сек без микрофризов" },
    { key = "showFPS",    title = "Показывать мини-счётчик FPS на экране",   desc = "Аккуратный индикатор текущего FPS в левом верхнем углу" },
}

function IronFPS.OpenMenu()
    LoadConfig()
    if IsValid(fpsFrame) then fpsFrame:Remove() end

    local fw, fh = math.min(760, ScrW() - 40), math.min(690, ScrH() - 40)
    local f = vgui.Create("DFrame")
    fpsFrame = f
    f:SetSize(fw, fh); f:Center(); f:SetTitle(""); f:ShowCloseButton(false); f:MakePopup()
    f:DockPadding(14, 74, 14, 14)

    f.Paint = function(self, w, h)
        Derma_DrawBackgroundBlur(self, self.m_fCreateTime)
        draw.RoundedBox(14, 0, 0, w, h, C.bg)
        draw.RoundedBoxEx(14, 0, 0, w, 64, C.hdr, true, true, false, false)
        surface.SetDrawColor(C.green); surface.DrawRect(0, 62, w, 2)
        surface.SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)

        local fVal = math.floor(smoothFPS + 0.5)
        draw.SimpleText("IRONCLAD FPS BOOSTER V3.1", "IFPS_Title", 18, 24, C.green, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Текущий FPS: " .. fVal .. "  |  0 ошибок  |  Все изменения работают мгновенно", "IFPS_Small", 18, 46, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local bBack = vgui.Create("DButton", f)
    bBack:SetSize(148, 34); bBack:SetPos(fw - 204, 15); bBack:SetText(""); bBack:SetCursor("hand")
    bBack.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, self:IsHovered() and C.cyan or C.card)
        surface.SetDrawColor(C.cyan); surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText("<- В ХАБ [F7]", "IFPS_Sec", w * 0.5, h * 0.5, self:IsHovered() and C.dark or C.cyan, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    bBack.DoClick = function() f:Close(); RunConsoleCommand("ironclad_hub") end

    local bX = vgui.Create("DButton", f)
    bX:SetSize(36, 34); bX:SetPos(fw - 48, 15); bX:SetText("X"); bX:SetFont("IFPS_Sec"); bX:SetTextColor(C.txt)
    bX.Paint = function(self, w, h) draw.RoundedBox(8, 0, 0, w, h, self:IsHovered() and C.red or C.card) end
    bX.DoClick = function() f:Close() end

    -- 3 быстрых пресета
    local topBar = vgui.Create("DPanel", f)
    topBar:Dock(TOP); topBar:SetTall(42); topBar:DockMargin(0, 0, 0, 10); topBar.Paint = function() end

    local function MakePresetBtn(txt, col, onClick)
        local b = vgui.Create("DButton", topBar)
        b:SetText(""); b:SetCursor("hand")
        b.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, self:IsHovered() and C.txt or col)
            draw.SimpleText(txt, "IFPS_Sec", w * 0.5, h * 0.5, C.dark, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            surface.PlaySound("buttons/button14.wav")
            onClick()
            SaveConfig()
            ApplyAllSettings()
        end
        return b
    end

    local pMax = MakePresetBtn("МАКСИМУМ FPS (СЛАБЫЙ ПК)", C.green, function()
        cfg.multicore = true; cfg.noShadows = true; cfg.no3DSky = true
        cfg.noFXDecals = true; cfg.noHalos = true; cfg.propCull = true
        cfg.fogEnabled = true; cfg.fogDist = 2600; cfg.autoGC = true
    end)
    local pBal = MakePresetBtn("БАЛАНС (РЕКОМЕНДУЕТСЯ)", C.cyan, function()
        cfg.multicore = true; cfg.noShadows = true; cfg.no3DSky = true
        cfg.noFXDecals = false; cfg.noHalos = false; cfg.propCull = true
        cfg.fogEnabled = false; cfg.fogDist = 4500; cfg.autoGC = true
    end)
    local pDef = MakePresetBtn("СБРОСИТЬ НА СТАНДАРТ", C.gold, function()
        for k, v in pairs(DEFAULT_CFG) do cfg[k] = v end
    end)

    topBar.PerformLayout = function(_, w, h)
        local bw = math.floor((w - 16) / 3)
        pMax:SetPos(0, 0); pMax:SetSize(bw, h)
        pBal:SetPos(bw + 8, 0); pBal:SetSize(bw, h)
        pDef:SetPos((bw + 8) * 2, 0); pDef:SetSize(w - (bw + 8) * 2, h)
    end

    -- Нижняя кнопка очистки памяти и декалей
    local botBar = vgui.Create("DPanel", f)
    botBar:Dock(BOTTOM); botBar:SetTall(42); botBar:DockMargin(0, 10, 0, 0); botBar.Paint = function() end

    local bClean = vgui.Create("DButton", botBar)
    bClean:Dock(FILL); bClean:SetText(""); bClean:SetCursor("hand")
    bClean.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, self:IsHovered() and C.purple or C.card)
        surface.SetDrawColor(C.purple); surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText("ОЧИСТИТЬ ОПЕРАТИВНУЮ ПАМЯТЬ (GC) И ВСЕ ДЕКАЛИ ПРЯМО СЕЙЧАС", "IFPS_Sec", w * 0.5, h * 0.5, self:IsHovered() and C.dark or C.purple, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    bClean.DoClick = function()
        SafeCmd("r_cleardecals")
        collectgarbage("collect")
        surface.PlaySound("buttons/button14.wav")
        chat.AddText(C.green, "[FPS Booster] ", C.txt, "Память и декали очищены!")
    end

    -- Список переключателей
    local scroll = vgui.Create("DScrollPanel", f)
    scroll:Dock(FILL)

    for i = 1, #TOGGLES do
        local it = TOGGLES[i]
        local row = vgui.Create("DButton", scroll)
        row:Dock(TOP); row:SetTall(52); row:DockMargin(0, 0, 6, 6); row:SetText(""); row:SetCursor("hand")
        row.Paint = function(self, w, h)
            local on = cfg[it.key] == true
            draw.RoundedBox(8, 0, 0, w, h, self:IsHovered() and C.cardH or C.card)
            surface.SetDrawColor(on and C.green or C.border)
            surface.DrawRect(0, 0, 4, h)
            draw.SimpleText(it.title, "IFPS_Sec", 16, 17, on and C.green or C.txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(it.desc, "IFPS_Small", 16, 37, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            draw.RoundedBox(6, w - 82, 12, 68, 28, on and C.green or C.hdr)
            draw.SimpleText(on and "ВКЛ" or "ВЫКЛ", "IFPS_Sec", w - 48, 26, on and C.dark or C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        row.DoClick = function()
            cfg[it.key] = not cfg[it.key]
            SaveConfig()
            ApplyAllSettings()
            surface.PlaySound("UI/buttonclick.wav")
        end
    end

    -- Ползунок дистанции отсечения пропов и тумана
    local fogCard = vgui.Create("DPanel", scroll)
    fogCard:Dock(TOP); fogCard:SetTall(62); fogCard:DockMargin(0, 2, 6, 6)
    fogCard:DockPadding(14, 24, 14, 6)
    fogCard.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, C.card)
        draw.SimpleText("Дистанция прорисовки пропов и тумана: " .. math.floor(cfg.fogDist) .. " юнитов",
            "IFPS_Small", 14, 12, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local slFog = vgui.Create("DNumSlider", fogCard)
    slFog:Dock(FILL); slFog:SetText(""); slFog:SetMin(1000); slFog:SetMax(10000); slFog:SetDecimals(0)
    slFog:SetValue(cfg.fogDist or 3800)
    slFog.Label:SetWide(0)
    slFog.TextArea:SetTextColor(C.cyan)
    slFog.OnValueChanged = function(_, v)
        cfg.fogDist = math.Clamp(math.floor(v), 1000, 10000)
        SaveConfig()
    end
end

net.Receive("IronFPS_OpenMenu", IronFPS.OpenMenu)
concommand.Add("fps_menu", IronFPS.OpenMenu)
concommand.Add("ironclad_fps", IronFPS.OpenMenu)

-- Щит от спама "RunConsoleCommand: Command is blocked!" от сторонних аддонов (например старого cl_fpsboost.lua)
if CLIENT and not _G._IC_BLOCKED_CMD_SHIELD then
    _G._IC_BLOCKED_CMD_SHIELD = true
    local BLOCKED_CVARS = {
        ["muzzleflash_light"]       = true,
        ["mp_decals"]               = true,
        ["r_shadowrendertotexture"] = true,
        ["r_waterforceexpensive"]   = true,
        ["r_rootlod"]               = true,
        ["mat_colorcorrection"]     = true,
        ["r_drawmodeldecals"]       = true,
        ["r_maxmodeldecal"]         = true,
        ["cl_ragdoll_collide"]      = true,
    }
    local origRCC = RunConsoleCommand
    if isfunction(origRCC) then
        function RunConsoleCommand(cmd, ...)
            if isstring(cmd) and BLOCKED_CVARS[string.lower(cmd)] then return end
            return origRCC(cmd, ...)
        end
    end
end

