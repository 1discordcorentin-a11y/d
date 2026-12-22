-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/scrollbar_cl.lua
local PANEL = {}

local FrameTime = FrameTime

local DEFAULT_SCROLL_SPEED = 3

vg.accessor.simple(PANEL, 'noAnim', false)

function PANEL:Init()
    self.enabled = true

    self.offset = 0
    self.scroll = 0
    self.canvasSize = 1
    self.barSize = 1
    
    self.holdPos = 0
    self.scrollSpeed = 1.5
    self.scrollTarget = 0
    self.speed = DEFAULT_SCROLL_SPEED
    
    self.grip = vgui.Create('DScrollBarGrip', self)
end

function PANEL:GetOffset()
    if not self.enabled then return 0 end

    return self.scroll * -1
end

function PANEL:BarScale()
    if self.barSize == 0 then return 1 end

    return self.barSize / (self.canvasSize + self.barSize)
end

function PANEL:SetEnabled(enabled)
    if not enabled then
        self.offset = 0

        self:SetScroll(0)
    end

    self:SetMouseInputEnabled(enabled)
    self:SetVisible(enabled)

    if self.enabled ~= enabled then
        local frame = self:GetParent()
        
        frame:InvalidateLayout()
    end

    self.enabled = enabled
end

local max = math.max
function PANEL:Setup(barSize, canvasSize)
    self.barSize = barSize
    self.canvasSize = max(canvasSize - barSize, 1)

    self:SetEnabled(canvasSize > barSize)
    self:InvalidateLayout()
end

function PANEL:OnMouseWheeled(delta)
    if not self.enabled then return false end

    self:GetParent():OnScroll()
    
    self.speed = self.speed + (8 * FrameTime())
    return self:AddScroll(delta * -self.speed)
end

local clamp = math.Clamp
function PANEL:SetScrollSpeed(scrollSpeed)
    self.scrollSpeed = clamp(scrollSpeed, 0.1, 100)
end

function PANEL:GetScrollSpeed()
    return self.scrollSpeed
end

function PANEL:AddScroll(delta)
    delta = delta * 25 * self.scrollSpeed

    local scroll = self:GetScroll()
    self:SetScroll(scroll + delta)

    return scroll ~= self:GetScroll()
end

function PANEL:SetScroll(scroll)
    if not self.enabled then 
        self.scroll = 0 
        
        return 
    end

    self.scrollTarget = scroll
    self:InvalidateLayout()
end

function PANEL:GetScroll()
    if not self.enabled then 
        self.scroll = 0 
    end

    return self.scroll
end

function PANEL:Grip()
    if not self.enabled then return end
    if (self.barSize == 0) then return end

    self:MouseCapture(true)
    self.dragging = true
    
    local mouseY = gui.MouseY()
    local grip = self.grip
    local _, y = grip:ScreenToLocal(0, mouseY)

    self.holdPos = y
    grip.Depressed = true
end

function PANEL:OnMousePressed()
    local _, y = self:CursorPos()

    local grip = self.grip
    local barSize = self.barSize
    local scroll = self:GetScroll()

    self:SetScroll(scroll + barSize * (y > grip:GetY() and 1 or -1))
end

function PANEL:OnMouseReleased()
    self.dragging = false
    self:MouseCapture(false)
    
    self.grip.Depressed = false
end

function PANEL:OnCursorMoved()
    if not self.enabled then return end
    if not self.dragging then return end

    local mouseY = gui.MouseY()

    local grip = self.grip
    local gripW, gripH = grip:GetSize()
    
    local _, y = self:ScreenToLocal(0, mouseY)
    y = y - self.holdPos

    local trackSize = self:GetTall() - self:GetWide() * 2 - gripH
    y = y / trackSize

    self:SetScroll(y * self.canvasSize)
end

function PANEL:PerformLayout(w, h)
    local scroll = self:GetScroll()
    scroll = scroll / self.canvasSize

    local barSize = max(self:BarScale() * (h - w * 2), 10)

    local track = h - barSize
    track = track + 1

    scroll = scroll * track

    local grip = self.grip
    grip:SetY(scroll)
    grip:SetSize(w, barSize)
end

local Lerp = Lerp

function PANEL:Think()
    local frameTime = RealFrameTime() * 8
    local scrollToTarget = self.scrollTarget

    local canvasSize = self.canvasSize
    local space = self.noAnim and 0 or 30

    scrollToTarget = clamp(scrollToTarget, -space, canvasSize + space)

    self.scroll = Lerp(frameTime, self.scroll, scrollToTarget)

    if not self.dragging then
        local toValue = clamp(scrollToTarget, 0, self.canvasSize)

        self.scrollTarget = Lerp(frameTime, self.scrollTarget, toValue)
    end

    self.speed = Lerp(frameTime, self.speed, DEFAULT_SCROLL_SPEED)
end

vgui.Register('vg.scrollBar', PANEL)
