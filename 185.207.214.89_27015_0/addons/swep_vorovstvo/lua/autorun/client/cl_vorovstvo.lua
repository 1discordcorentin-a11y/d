-- oink.industries
-- lua source: addons/swep_vorovstvo/lua/autorun/client/cl_vorovstvo.lua
local RNDX = RNDX
local cfg = VOROVSTVO.Config
local FLAGS = RNDX.SHAPE_FIGMA

local COL_BACK   = Color(32, 32, 32, 61)
local COL_WHITE  = Color(255, 255, 255)
local COL_GREEN  = Color(170, 234, 89)
local COL_RED    = Color(255, 94, 85)
local COL_YELLOW = Color(230, 213, 117)
local COL_SHADOW = Color(0, 0, 0, 102)

local SND_HIT  = 'garrysmod/ui_click.wav'
local SND_WIN  = 'buttons/button17.wav'
local SND_FAIL = 'buttons/button11.wav'

local STATE_HIT  = 1
local STATE_MISS = 2

local FADE_HOLD = 0.45
local FADE_OUT  = 0.35

local function ww(v) return v / 1920 * ScrW() end
local function hh(v) return v / 1080 * ScrH() end

local function LoadFonts()
    surface.CreateFont('vorovstvo.text', {
        font = 'Actay Light',
        size = hh(18),
        weight = 400,
        antialias = true,
        extended = true
    })

    surface.CreateFont('vorovstvo.key', {
        font = 'Actay Wide Bd',
        size = hh(20),
        weight = 700,
        antialias = true,
        extended = true
    })
end

LoadFonts()
hook.Add('OnScreenSizeChanged', 'vorovstvo.fonts', LoadFonts)

local KEY_IDS = {}
for id, data in ipairs(VOROVSTVO.Keys) do
    KEY_IDS[data.key] = id
end

local PRESS_GUARD = 0.04

local down = {}
local guard = {}
local mg

local function Remaining()
    return math.Clamp((mg.endTime - CurTime()) / mg.length, 0, 1)
end

local function Seconds(n)
    local ten, hundred = n % 10, n % 100

    if ten == 1 and hundred ~= 11 then
        return n .. ' секунда осталась'
    end

    if ten >= 2 and ten <= 4 and (hundred < 12 or hundred > 14) then
        return n .. ' секунды осталось'
    end

    return n .. ' секунд осталось'
end

local function Panel(x, y, w, h, rad, fade)
    if fade > 0.05 then
        RNDX().Rect(x, y, w, h)
            :Rad(rad)
            :Shape(RNDX.SHAPE_FIGMA)
            :Blur(fade)
            :Draw()
    end

    RNDX.Draw(rad, x, y, w, h, ColorAlpha(COL_BACK, COL_BACK.a * fade), FLAGS)
end

local function Pill(cx, y, text, alpha, fade)
    surface.SetFont('vorovstvo.text')

    local tw = surface.GetTextSize(text)
    local w, h = tw + ww(20) * 2, hh(44)
    local x = cx - w / 2

    Panel(x, y, w, h, hh(12), fade)
    draw.SimpleText(text, 'vorovstvo.text', cx, y + h / 2, ColorAlpha(COL_WHITE, alpha * fade),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function Key(x, y, size, label, state, current, fade)
    local rad = hh(12)

    RNDX.DrawShadows(rad, x, y, size, size, ColorAlpha(COL_SHADOW, COL_SHADOW.a * fade), hh(25), hh(70), FLAGS)
    Panel(x, y, size, size, rad, fade)

    local accent = state == STATE_HIT and COL_GREEN or state == STATE_MISS and COL_RED or nil

    if accent then
        RNDX.Draw(rad, x, y, size, size, ColorAlpha(accent, 15 * fade), FLAGS)
        RNDX.DrawGradient(nil, rad, x, y, size, size, {
            ColorAlpha(accent, 51 * fade),
            ColorAlpha(accent, 51 * fade),
            ColorAlpha(accent, 0),
            ColorAlpha(accent, 0)
        }, RNDX.SHAPE_FIGMA)
    elseif current then
        RNDX.Draw(rad, x, y, size, size, ColorAlpha(COL_WHITE, 15 * fade), FLAGS)
    end

    draw.SimpleText(label, 'vorovstvo.key', x + size / 2, y + size / 2,
        ColorAlpha(COL_WHITE, (accent or current) and 255 * fade or 128 * fade),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function Bar(cx, y, frac, fade)
    local w, h = ww(732), hh(14)
    local x, rad = cx - w / 2, hh(14) / 2

    Panel(x, y, w, h, rad, fade)

    local inset = ww(4)
    local fill = math.floor((w - inset * 2) * frac)
    if fill < 1 then return end

    RNDX.DrawGradient(nil, rad, x + inset, y, fill, h, {
        ColorAlpha(COL_RED, 255 * fade),
        ColorAlpha(COL_YELLOW, 255 * fade),
        ColorAlpha(COL_YELLOW, 255 * fade),
        ColorAlpha(COL_RED, 255 * fade)
    }, RNDX.SHAPE_FIGMA)
end

local function Close()
    mg = nil
end

net.Receive('vorovstvo.start', function()
    local target = net.ReadEntity()
    local duration = net.ReadFloat()
    local length = net.ReadUInt(4)

    local combo = {}
    for i = 1, length do
        combo[i] = net.ReadUInt(2) + 1
    end

    for id in pairs(down) do
        if not input.IsKeyDown(VOROVSTVO.Keys[id].key) then
            down[id] = nil
        end
    end

    mg = {
        name    = IsValid(target) and target:Name() or 'Неизвестный',
        combo   = combo,
        step    = 1,
        states  = {},
        endTime = CurTime() + duration,
        length  = duration
    }
end)

net.Receive('vorovstvo.finish', function()
    local success = net.ReadBool()
    local amount = net.ReadUInt(32)
    local reason = net.ReadUInt(3)

    if not mg or mg.done then return end

    mg.done = true
    mg.success = success
    mg.amount = amount
    mg.doneAt = CurTime()
    mg.frozen = mg.frozen or Remaining()

    if success then
        for i = 1, #mg.combo do
            mg.states[i] = STATE_HIT
        end
        surface.PlaySound(SND_WIN)
    else
        if not mg.missed then
            mg.states[mg.step] = STATE_MISS
            surface.PlaySound(SND_FAIL)
        end
    end
end)

hook.Add('PlayerButtonDown', 'vorovstvo.input', function(ply, button)
    if ply ~= LocalPlayer() then return end
    if not IsFirstTimePredicted() then return end

    local id = KEY_IDS[button]
    if not id or down[id] then return end

    down[id] = true

    local now = RealTime()
    if (guard[id] or 0) > now then return end
    guard[id] = now + PRESS_GUARD

    if not mg or mg.done or mg.locked then return end
    if gui.IsConsoleVisible() or vgui.CursorVisible() or ply:IsTyping() then return end

    local step = mg.step

    if id == mg.combo[step] then
        mg.states[step] = STATE_HIT
        mg.step = step + 1
        surface.PlaySound(SND_HIT)

        if mg.step > #mg.combo then
            mg.locked = true
            mg.frozen = Remaining()
        end
    else
        mg.states[step] = STATE_MISS
        mg.locked = true
        mg.missed = true
        mg.frozen = Remaining()
        surface.PlaySound(SND_FAIL)
    end

    net.Start 'vorovstvo.key'
        net.WriteUInt(step - 1, 4)
        net.WriteUInt(id - 1, 2)
    net.SendToServer()
end)

hook.Add('PlayerButtonUp', 'vorovstvo.release', function(ply, button)
    if ply ~= LocalPlayer() then return end
    if not IsFirstTimePredicted() then return end

    local id = KEY_IDS[button]
    if id and not input.IsKeyDown(VOROVSTVO.Keys[id].key) then
        down[id] = nil
    end
end)

hook.Add('Think', 'vorovstvo.tick', function()
    for id, data in ipairs(VOROVSTVO.Keys) do
        if down[id] and not input.IsKeyDown(data.key) then
            down[id] = nil
        end
    end

    if not mg or mg.done or mg.locked then return end
    if CurTime() < mg.endTime then return end

    mg.done = true
    mg.success = false
    mg.missed = true
    mg.doneAt = CurTime()
    mg.frozen = 0
    mg.states[mg.step] = STATE_MISS

    surface.PlaySound(SND_FAIL)
end)

hook.Add('HUDPaint', 'vorovstvo.hud', function()
    if not mg then return end

    local fade = 1

    if mg.done then
        local passed = CurTime() - mg.doneAt
        if passed > FADE_HOLD + FADE_OUT then return Close() end
        fade = math.Clamp(1 - (passed - FADE_HOLD) / FADE_OUT, 0, 1)
    elseif CurTime() > mg.endTime + cfg.Grace + 1 then
        return Close()
    end

    local cx = ScrW() / 2
    local frac = mg.frozen or Remaining()

    local title = Seconds(math.ceil(frac * mg.length))
    if mg.done then
        title = mg.success and ('Украдено ' .. rp.FormatMoney(mg.amount)) or 'Кража сорвалась'
    end

    Pill(cx, hh(405), title, 255, fade)
    Pill(cx, hh(470), 'Грабеж игрока ' .. mg.name, 128, fade)
    Bar(cx, hh(533), frac, fade)

    local size, gap = hh(58), ww(14)
    local total = #mg.combo * size + (#mg.combo - 1) * gap
    local x, y = cx - total / 2, hh(575)

    for i, id in ipairs(mg.combo) do
        Key(x, y, size, VOROVSTVO.Keys[id].label, mg.states[i], not mg.done and i == mg.step, fade)
        x = x + size + gap
    end
end)

