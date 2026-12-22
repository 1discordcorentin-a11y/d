-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/frame_cl.lua
local scrW, scrH = ScrW(), ScrH()

hook.Add('OnScreenSizeChanged', 'vg.frameUpdating', function(_, _, newScrW, newScrH)
    scrW, scrH = newScrW, newScrH
end)

local PANEL = {}

vg.accessor.simple(PANEL, 'blur', false)
vg.accessor.simple(PANEL, 'outlineWidth', 0)
vg.accessor.simple(PANEL, 'rounded', 14)
vg.accessor.simple(PANEL, 'closeButton')

function PANEL:Init()
    self:SetColors({
        default = vg.color('04030A', 90),
        circle = {
            vg.color('E7310D', 26),
            vg.color('0D1119', 0)
        }
    })
end

function PANEL:SetColors(colors)
    self.colors = colors
end

local drawBlur = vg.drawBlur
local drawCircle = vg.drawCircle
local roundedBox = vg.roundedBox
local drawOutline = vg.drawOutline
local mask = vg.mask

function PANEL:Paint(w, h)
    local rounded = self.rounded
    local colors = self.colors

    local blur = self.blur
    if blur then
        drawBlur(rounded, 0, 0, w, h)
    end

    if colors.circle then
        mask(function()
            roundedBox(rounded, 0, 0, w, h, colors.default)
        end, function()
            vg.paint.startPanel(self)
            local colors = colors.circle

            drawCircle(0, 0, w * 0.24, h * 0.26, colors, h * 0.2)
            vg.paint.endPanel()
        end)
    else
        roundedBox(rounded, 0, 0, w, h, colors.default)
    end

    local outlineWidth = self.outlineWidth
    local outlineColor = colors.outline
    if outlineWidth > 0 and outlineColor then
        drawOutline(rounded, 0, 0, w, h, outlineColor, outlineWidth)
    end
end

function PANEL:RunAnimation()
    self:SetAlpha(0)
    self:AlphaTo(255, 0.2)

    local w, h = self:GetSize()

    self:SetPos(scrW / 2 - w / 2, scrH)
    self:MoveTo(self:GetX(), scrH / 2 - h / 2, 0.2, 0, -1, function()
        self.open = true
    end)
end

function PANEL:OnKeyCodeReleased(key)
    if not self.open then return end

    local closeButton = self.closeButton
    if not closeButton then return end

    if istable(closeButton) then
        for _, v in ipairs(closeButton) do
            if key ~= v then continue end

            self:Close()

            if v == KEY_ESCAPE then
                gui.HideGameUI()
            end
        end

        return
    end

    if key == closeButton then
        self:Close()
    end
end

function PANEL:Close()
    self:MoveTo(self:GetX(), scrH, 0.2)
    self:AlphaTo(0, 0.2, 0, function()
        self:Remove()
    end)
end

vgui.Register('vg.frame', PANEL, 'EditablePanel')
