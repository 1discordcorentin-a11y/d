-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/tooltip_cl.lua
local PANEL = {}

vg.accessor.simple(PANEL, "color", vg.color('04030A', 90))

function PANEL:Init()
    self:Padding(5)
    self:SetDrawOnTop(true)
end

function PANEL:SetInfo(text, font)
    local label = self:Add('vg.label')
    label:SetInfo(text, font)
    label:Dock(LEFT)
    
    local padding = self:GetDockPadding()
    self:SetWide(label:GetWide() + padding * 2)
end

local scrW, scrH = ScrW(), ScrH()
hook.Add('OnScreenSizeChanged', 'vg.tooltip:updateSize', function(_, _, w, h)
    scrW, scrH = w, h
end)

local clamp = math.Clamp

function PANEL:Position()
    local x, y = input.GetCursorPos()
    local w, h = self:GetSize()

    local currentX = clamp(x - w * 0.5, 0, scrW - w)
    local currentY = clamp(y + h * 0.5, 0, scrH - h)

    self:SetPos(currentX, currentY)
end

function PANEL:Paint(w, h)
    vg.roundedBox(0, 0, 0, w, h, self:GetColor())
end

function PANEL:Think()
    self:Position()
end

vgui.Register('vg.tooltip', PANEL, 'Panel')
