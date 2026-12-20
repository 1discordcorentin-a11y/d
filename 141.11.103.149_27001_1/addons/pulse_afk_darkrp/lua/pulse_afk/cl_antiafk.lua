-- oink.industries
-- lua source: addons/pulse_afk_darkrp/lua/pulse_afk/cl_antiafk.lua
PulseAfk = PulseAfk or {}

local function S(n) return math.floor(n * ScrH() / 1080 + 0.5) end

local PINK = Color(255, 79, 139)
local W = { shownAt = 0, deadline = nil }

net.Receive("PulseAfk.Warn", function()
    local remain = net.ReadUInt(16)
    W.shownAt  = SysTime()
    W.deadline = SysTime() + remain
    surface.PlaySound("ambient/alarms/warningbell1.wav")
end)

-- Si le joueur bouge après l'alerte, on la retire
hook.Add("CreateMove", "PulseAfk.WarnDismiss", function(cmd)
    if W.deadline and SysTime() - W.shownAt > 0.7
       and (cmd:GetButtons() ~= 0 or cmd:GetMouseX() ~= 0 or cmd:GetMouseY() ~= 0) then
        W.deadline = nil
    end
end)

local function Fmt(s)
    s = math.max(0, math.ceil(s))
    return string.format("%02d:%02d", math.floor(s / 60), s % 60)
end

hook.Add("HUDPaint", "PulseAfk.WarnHUD", function()
    if not W.deadline then return end
    local now = SysTime()
    local age = now - W.shownAt
    if age > 12 or now > W.deadline then W.deadline = nil return end

    local a = math.Clamp(math.min(age / 0.3, (12 - age) / 0.5), 0, 1)
    local pulse = 0.75 + 0.25 * math.sin(now * 6)
    local w, h = S(760), S(130)
    local x, y = (ScrW() - w) / 2, S(70)

    draw.RoundedBox(S(18), x, y, w, h, Color(PINK.r, PINK.g, PINK.b, 255 * a * pulse))
    draw.RoundedBox(S(16), x + 3, y + 3, w - 6, h - 6, Color(18, 14, 43, 240 * a))

    draw.SimpleText("Tu es inactif : BOUGE !", "PulseAfk.Body", ScrW() / 2, y + S(34), Color(255, 255, 255, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("AFK automatique dans " .. Fmt(W.deadline - now), "PulseAfk.Body", ScrW() / 2, y + S(68), Color(PINK.r, PINK.g, PINK.b, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("Tous tes props et entités seront supprimés.", "PulseAfk.Small", ScrW() / 2, y + S(101), Color(169, 163, 214, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

