-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/f4/vgui/modelbutton_cl.lua
if not GAMEMODE then return end

local roundedBox = vg.roundedBox
local roundedBoxEx = vg.roundedBoxEx
local drawOutline = vg.drawOutline

local PANEL = {}

function PANEL:Paint(w, h)
    local color = self.Color or vg.color('D9D9D9', 6)
    local textColor = self.TextColor or color_white
    local font = vg.font('Montserrat', 'Bold', 14)

    roundedBox(8, 0, 0, w, h, vg.color('D9D9D9', 4))
    roundedBoxEx(8, 0, 0, w, 20, color, true, true)
    roundedBoxEx(8, 0, h - 20, w, 20, color, false, false, true, true)

    draw.SimpleText(self.TopText, font, w / 2, 10, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(self.BottomText, font, w / 2, h - 10, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    local hovered = self:IsHovered() or IsValid(self.Model) and self.Model:IsHovered()
    self.hover = Lerp(FrameTime() * 12, self.hover or 0, hovered and 1 or 0)

    roundedBox(8, 0, 0, w, h, ColorAlpha(vg.color('FAC567'), 61 * self.hover))

    if not self.Active then return end

    drawOutline(8, 0, 0, w, h, vg.color('FAC567'), 1)
end

function PANEL:DrawHoverText(text, w, h)
    local font = vg.font('Montserrat', 'Bold', 14)
    local textW, textH = vg.getTextSize(text, font)
    textW, textH = textW + 16, textH + 8

    roundedBox(8, w / 2 - textW / 2, h / 2 - textH / 2, textW, textH, vg.color('FAC567'))
    draw.SimpleText(text, font, w / 2, h / 2, vg.color('1D1C1A'), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

vgui.Register('vg.f4.modelbutton', PANEL, 'rp_modelbutton')

