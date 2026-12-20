-- oink.industries
-- lua source: addons/pulse_advanced_driver_license/lua/advanced_license/client/cl_notify.lua
--[[-------------------------------------------------------------------------
    Notifications « toast » animées (coin supérieur droit)
---------------------------------------------------------------------------]]

local UI = PulseDL.UI
local S = PulseDL.S

PulseDL.Toasts = PulseDL.Toasts or {}

local KINDS = {
    success = { col = "Success", icon = "check" },
    error   = { col = "Danger",  icon = "cross" },
    warning = { col = "Warning", icon = "warning" },
    info    = { col = "Accent",  icon = "info" },
}

function PulseDL.Notify(msg, kind)
    kind = KINDS[kind] and kind or "info"
    local t = { msg = tostring(msg or ""), kind = kind, born = RealTime(), life = 6, anim = 0, y = nil }
    table.insert(PulseDL.Toasts, 1, t)
    while #PulseDL.Toasts > 6 do table.remove(PulseDL.Toasts) end
    if kind == "error" then UI.Sound("error") elseif kind == "success" then UI.Sound("success") end
    MsgC(Color(80, 160, 255), "[Permis] ", color_white, t.msg .. "\n")
end

PulseDL.NetReceive("notify", function(d)
    PulseDL.Notify(d.msg, d.kind)
end)

hook.Add("HUDPaint", "PulseDL_Toasts", function()
    local toasts = PulseDL.Toasts
    if #toasts == 0 then return end
    local w = S(380)
    local x0 = ScrW() - w - S(20)
    local y = S(20)
    local font = "PulseDL.16"
    local now = RealTime()

    for i = #toasts, 1, -1 do
        if now - toasts[i].born > toasts[i].life + 0.5 then table.remove(toasts, i) end
    end

    for _, t in ipairs(toasts) do
        local age = now - t.born
        local target = age < t.life and 1 or 0
        t.anim = math.Approach(t.anim, target, FrameTime() * 4)
        local e = 1 - (1 - t.anim) ^ 3

        if not t.lines then t.lines = UI.Wrap(t.msg, font, w - S(76)) end
        local lh = UI.TextHeight(font)
        local h = math.max(S(56), #t.lines * lh + S(24))
        t.y = t.y and Lerp(FrameTime() * 10, t.y, y) or y

        local x = x0 + (1 - e) * (w + S(30))
        local k = KINDS[t.kind]
        local col = UI.Col(k.col)

        surface.SetAlphaMultiplier(e)
        UI.Shadow(S(10), x, t.y, w, h, 4)
        draw.RoundedBox(S(10), x, t.y, w, h, UI.Col("Background"))
        draw.RoundedBoxEx(S(10), x, t.y, S(5), h, col, true, false, true, false)
        local is = S(32)
        draw.RoundedBox(S(8), x + S(16), t.y + (h - is) / 2, is, is, UI.Alpha(col, 45))
        UI.DrawIcon(k.icon, x + S(16) + S(7), t.y + (h - is) / 2 + S(7), is - S(14), col)
        local ty = t.y + (h - #t.lines * lh) / 2
        for li, line in ipairs(t.lines) do
            draw.SimpleText(line, font, x + S(60), ty + (li - 1) * lh, UI.Col("Text"))
        end
        local frac = math.Clamp(1 - age / t.life, 0, 1)
        surface.SetDrawColor(col.r, col.g, col.b, 160)
        surface.DrawRect(x + S(5), t.y + h - S(2), (w - S(10)) * frac, S(2))
        surface.SetAlphaMultiplier(1)

        y = y + (h + S(10)) * e
    end
end)

