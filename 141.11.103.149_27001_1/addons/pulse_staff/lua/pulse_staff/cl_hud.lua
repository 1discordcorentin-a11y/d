-- oink.industries
-- lua source: addons/pulse_staff/lua/pulse_staff/cl_hud.lua
if SERVER then return end

-- ============================================================
--  PULSE STAFF  |  Bandeau "MODE STAFF ACTIF" en haut de l'écran
-- ============================================================
local cfg = PulseStaff.Config
local accent = cfg.Accent

local alpha, fontH = 0, 0

local function EnsureFonts()
    if fontH == ScrH() then return end
    fontH = ScrH()
    local sc = math.Clamp(fontH / 1080, 0.6, 1.6)
    surface.CreateFont("PulseHUD.Title", { font = "Roboto", size = math.Round(22 * sc), weight = 900, extended = true })
    surface.CreateFont("PulseHUD.Count", { font = "Roboto", size = math.Round(13 * sc), weight = 800, extended = true })
    surface.CreateFont("PulseHUD.Sub",   { font = "Roboto", size = math.Round(15 * sc), weight = 600, extended = true })
end

local function Timer(sec)
    sec = math.max(math.floor(sec), 0)
    if sec >= 3600 then
        return string.format("%d:%02d:%02d", math.floor(sec / 3600), math.floor(sec / 60) % 60, sec % 60)
    end
    return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end

hook.Add("HUDPaint", "PulseStaff_HUD", function()
    local hcfg = cfg.HUD
    local me = LocalPlayer()
    if not IsValid(me) then return end

    local on = hcfg and hcfg.Enabled and me:GetNWBool("PulseStaffOn", false)
    alpha = math.Approach(alpha, on and 1 or 0, FrameTime() * 5)
    if alpha <= 0.01 then return end
    EnsureFonts()

    local sc = math.Clamp(ScrH() / 1080, 0.6, 1.6)
    local function S(n) return math.Round(n * sc) end

    local title = hcfg.Text or "MODE STAFF ACTIF"
    local parts = {}
    if hcfg.ShowTimer then
        local since = me:GetNWFloat("PulseStaffSince", 0)
        if since > 0 then parts[#parts + 1] = Timer(CurTime() - since) end
    end
    local sub = table.concat(parts, "  •  ")

    surface.SetFont("PulseHUD.Title")
    local tw = surface.GetTextSize(title)
    local w = tw + S(70)
    local h = sub ~= "" and S(58) or S(40)
    local x = ScrW() / 2 - w / 2
    local y = S(14) - (1 - alpha) * S(20)

    surface.SetAlphaMultiplier(alpha)

    draw.RoundedBox(S(10), x, y, w, h, Color(0, 0, 0, 175))
    draw.RoundedBoxEx(S(10), x, y, w, S(4), accent, true, true, false, false)

    -- point qui pulse
    local pulse = 0.55 + 0.45 * math.sin(CurTime() * 4)
    local dr = S(9)
    draw.RoundedBox(dr / 2, x + S(18), y + S(22) - dr / 2, dr, dr, Color(52, 199, 120, 255 * pulse))

    draw.SimpleText(title, "PulseHUD.Title", x + S(36) + (w - S(36) - S(10)) / 2, y + S(22), Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    if sub ~= "" then
        draw.SimpleText(sub, "PulseHUD.Sub", x + w / 2, y + S(44), Color(accent.r, accent.g, accent.b, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    surface.SetAlphaMultiplier(1)
end)

-- ------------------------------------------------------------
--  Compteur rouge (haut droite) : reports non pris en charge
--  Visible par tout le staff, en service ou non
-- ------------------------------------------------------------
hook.Add("HUDPaint", "PulseStaff_UnclaimedCounter", function()
    local hcfg = cfg.HUD
    if not (hcfg and hcfg.UnclaimedCounter) then return end
    local me = LocalPlayer()
    if not IsValid(me) or not me:GetNWBool("PulseStaffCan", false) then return end
    EnsureFonts()

    local sc = math.Clamp(ScrH() / 1080, 0.6, 1.6)
    draw.SimpleText(tostring(GetGlobalInt("PulseStaff_Unclaimed", 0)), "PulseHUD.Count",
        ScrW() - math.Round(8 * sc), math.Round(4 * sc), Color(255, 40, 40, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
end)

