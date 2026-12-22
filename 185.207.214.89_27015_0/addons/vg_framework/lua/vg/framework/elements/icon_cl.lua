-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/icon_cl.lua
local PANEL = {}

vg.accessor.simple(PANEL, 'icon', Material('icon16/icon16.png'))
vg.accessor.simple(PANEL, 'color', color_white)
vg.accessor.simple(PANEL, 'iconSize', {})

local drawMaterial = vg.drawMaterial

function PANEL:Paint(w, h)
    local icon = self.icon
    if not icon then return end

    local iconSize = self.iconSize
    local sizeW, sizeH = iconSize.w or w, iconSize.h or h
    local posX, posY = w * 0.5 - sizeW * 0.5, h * 0.5 - sizeH * 0.5

    local color = self.color
    drawMaterial(icon, posX, posY, sizeW, sizeH, color)
end

vgui.Register('vg.icon', PANEL, 'Panel')

