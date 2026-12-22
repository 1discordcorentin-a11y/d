-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/avatar_cl.lua
local PANEL = {}

vg.accessor.simple(PANEL, 'rounded')

function PANEL:Init()
    local avatar = self:Add('AvatarImage')
    avatar:Dock(FILL)
    avatar:SetPaintedManually(true)

    self.avatar = avatar
end

function PANEL:SetPlayer(...)
    self.avatar:SetPlayer(...)
end

do
    local roundedBox = vg.paint.roundedBoxes.roundedBox
    local mask = vg.mask

    function PANEL:Paint(w, h)
        local rounded = self:GetRounded() -- It is assumed that rounding will always be greater than 0.
        local avatar = self.avatar

        local alpha = surface.GetAlphaMultiplier()

        mask(function()
            vg.paint.startPanel(self)
                roundedBox(rounded, 0, 0, w, h, vg.color('FFFFFF', 100 * alpha))
            vg.paint.endPanel()
        end, function()
            avatar:PaintManual()
        end)
    end
end

vgui.Register('vg.avatar', PANEL)
