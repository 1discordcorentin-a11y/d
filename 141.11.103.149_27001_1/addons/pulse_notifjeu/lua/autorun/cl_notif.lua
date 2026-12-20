-- oink.industries
-- lua source: addons/pulse_notifjeu/lua/autorun/cl_notif.lua
if not CLIENT then return end

local function S(n) return math.ceil(n * ScrH() / 1080) end

surface.CreateFont("NotifTitle", { font = "Roboto", size = S(15), weight = 800, extended = true })
surface.CreateFont("NotifText",  { font = "Roboto", size = S(19), weight = 500, extended = true })
surface.CreateFont("NotifIcon",  { font = "Roboto", size = S(22), weight = 800, extended = true })

-- Un style par type de notif
local TYPES = {
    [NOTIFY_GENERIC] = { title = "INFORMATION", color = Color(52, 152, 219), icon = "i" },
    [NOTIFY_ERROR]   = { title = "ERREUR",      color = Color(231, 76, 60),  icon = "!" },
    [NOTIFY_UNDO]    = { title = "ANNULATION",  color = Color(241, 196, 15), icon = "<" },
    [NOTIFY_HINT]    = { title = "ASTUCE",      color = Color(46, 204, 113), icon = "?" },
    [NOTIFY_CLEANUP] = { title = "NETTOYAGE",   color = Color(155, 89, 182), icon = "*" },
}

local BG = Color(20, 20, 22, 235)

local function DrawCircle(x, y, r, col)
    local poly = {}
    for i = 0, 32 do
        local a = math.rad(i / 32 * 360)
        poly[#poly + 1] = { x = x + math.cos(a) * r, y = y + math.sin(a) * r }
    end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(poly)
end

local PANEL = {}

function PANEL:Init()
    self.Type = NOTIFY_GENERIC
    self.Txt = ""
end

function PANEL:SetText(txt)
    self.Txt = txt
    self:Rebuild()
end

function PANEL:SetLegacyType(t)
    self.Type = TYPES[t] and t or NOTIFY_GENERIC
    self:Rebuild()
end

function PANEL:SetProgress(frac)
    self.Progress = true
    self.ProgressFrac = frac
    self:Rebuild()
end

function PANEL:Rebuild()
    local style = TYPES[self.Type]
    local title = self.Progress and "CHARGEMENT" or style.title

    surface.SetFont("NotifTitle")
    local titleW, titleH = surface.GetTextSize(title)
    surface.SetFont("NotifText")
    local textW, textH = surface.GetTextSize(self.Txt)

    self.IconSize = S(34)
    self.Pad = S(12)

    local w = self.Pad * 2 + self.IconSize + S(10) + math.max(titleW, textW) + S(6)
    local h = self.Pad * 2 + math.max(self.IconSize, titleH + textH + S(2))
    if self.Progress then h = h + S(10) end

    self:SetSize(w, h)
end

function PANEL:Paint(w, h)
    -- Cache la notif quand on utilise la caméra
    local ply = LocalPlayer and LocalPlayer()
    if IsValid(ply) and IsValid(ply:GetActiveWeapon()) and ply:GetActiveWeapon():GetClass() == "gmod_camera" then return end

    local style = TYPES[self.Type]
    local title = self.Progress and "CHARGEMENT" or style.title
    local contentH = self.Progress and (h - S(10)) or h

    draw.RoundedBox(8, 0, 0, w, h, BG)

    -- Icône ronde
    local r = self.IconSize / 2
    local cx, cy = self.Pad + r, contentH / 2
    DrawCircle(cx, cy, r, ColorAlpha(style.color, 60))
    DrawCircle(cx, cy, r - S(4), style.color)
    draw.SimpleText(style.icon, "NotifIcon", cx, cy, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- Titre + texte
    local tx = self.Pad + self.IconSize + S(10)
    draw.SimpleText(title, "NotifTitle", tx, contentH / 2 - S(2), style.color, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    draw.SimpleText(self.Txt, "NotifText", tx, contentH / 2 - S(1), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    -- Barre de progression (si utilisée)
    if self.Progress then
        local bx, by, bw, bh = self.Pad, h - S(14), w - self.Pad * 2, S(5)
        draw.RoundedBox(3, bx, by, bw, bh, Color(255, 255, 255, 25))

        local pw, px = bw * 0.25, math.fmod(SysTime() * 200, bw + bw * 0.25) - bw * 0.25
        if self.ProgressFrac then px, pw = 0, bw * self.ProgressFrac end
        px = math.max(px, 0)
        pw = math.min(pw, bw - px)
        draw.RoundedBox(3, bx + px, by, pw, bh, style.color)
    end
end

function PANEL:KillSelf()
    if self.Length < 0 then return false end
    if self.StartTime + self.Length < SysTime() then
        self:Remove()
        return true
    end
    return false
end

vgui.Register("NoticePanel", PANEL, "DPanel")
