-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/scroll_cl.lua
local PANEL = {}

vg.accessor.simple(PANEL, 'noSizing', false)
vg.accessor.simple(PANEL, 'noAnim', false)
vg.accessor.simple(PANEL, 'gap', 0)

function PANEL:Init()
    self:SetMouseInputEnabled(true)
    self:SetPaintBackgroundEnabled(false)
    self:SetPaintBorderEnabled(false)
    self:SetPaintBackground(false)

    local frame = self

    local canvas = vgui.Create('Panel', self)

    function canvas:OnMousePressed(code)
        frame:OnMousePressed(code)
    end

    function canvas:PerformLayout()
        frame:PerformLayout()
        frame:InvalidateLayout()
    end

    self.canvas = canvas

    local scrollBar = vgui.Create('vg.scrollBar', self)
    scrollBar:Dock(RIGHT)
    scrollBar:SetWide(2)

    self.scrollBar = scrollBar
end

function PANEL:AddItem(item)
    item:SetParent(self.canvas)
end

function PANEL:OnChildAdded(item)
    self:AddItem(item)
end

function PANEL:Rebuild()
    local canvas = self.canvas

    canvas:SizeToChildren(false, true)

    local noSizing = self:GetNoSizing()
    if noSizing and canvas:GetTall() < self:GetTall() then
        canvas:SetPos(0, (self:GetTall() - canvas:GetTall()) * 0.5)
    end
end

function PANEL:PerformLayout()
    local canvas = self.canvas
    local scrollBar = self.scrollBar

    local oldCanvasTall = canvas:GetTall()
    local w, h = self:GetWide(), self:GetTall()
    local yPos = 0

    self:Rebuild()

    local barWide = scrollBar:GetWide()
    scrollBar:Setup(h, oldCanvasTall)

    local yOffset = scrollBar:GetOffset()

    if scrollBar.enabled then
        w = w - barWide
    end

    canvas:SetPos(0, yOffset)
    canvas:SetWide(w - self:GetGap() * (scrollBar.enabled and 1 or 0))

    self:Rebuild()

    scrollBar:SetNoAnim(self:GetNoAnim())

    if oldCanvasTall ~= canvas:GetTall() then
        scrollBar:SetScroll(scrollBar:GetScroll())
    end
end

do
    local Lerp = Lerp
    local FrameTime = FrameTime

    function PANEL:Think()
        local canvas = self.canvas
        local scrollBar = self.scrollBar
        local scroll = scrollBar:GetScroll()

        if scrollBar.enabled then
            canvas:SetY(-scroll)

            return
        end

        local frameTime = FrameTime() * 8
        canvas.y = Lerp(frameTime, canvas.y, -scroll)
    end
end

function PANEL:OnScroll()
    for _, v in ipairs(vg.comboMenus) do
        local combo = v.combo
        if not IsValid(combo) then continue end

        if IsValid(combo) then
            combo:OnClose()
            combo:SetState(false)
        end
    end
end

function PANEL:OnMouseWheeled(delta)
    self.scrollBar:OnMouseWheeled(delta)
end

vgui.Register('vg.scrollPanel', PANEL, 'DPanel')

