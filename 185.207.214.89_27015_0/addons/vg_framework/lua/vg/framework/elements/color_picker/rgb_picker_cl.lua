-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/color_picker/rgb_picker_cl.lua
local RNDX = vg.RNDX
local material = vg.material('framework/colors')

local PANEL = {}

vg.accessor.simple(PANEL, 'RGB', color_white)

function PANEL:Init()
    self.knobX = 0
    self.targetX = 0
    self.dragging = false
    self.speed = 10

    self:AddKnob()
end

local screenScale = vg.screenScale

function PANEL:AddKnob()
    local frame = self

    local knob = self:Add('vg.button')
    knob:SetSize(screenScale(10), screenScale(10))
    knob:NoClipping(true)
    
    function knob:Paint(w, h)
        local radius = h / 2

        RNDX().Circle(radius, radius + 2, h)
            :Outline(2)
            :Shadow(2, 5)
            :Color(vg.color('000000', 75))
        :Draw()

        RNDX().Circle(radius, radius, h)
            :Outline(2)
            :Color(vg.color('D9D9D9'))
        :Draw()
    end

    function knob:OnMousePressed(mouse)
        if mouse ~= MOUSE_LEFT then return end

        self.dragging = true
        self:MouseCapture(true)

        frame.speed = 12
        frame:UpdateDrag()
    end

    function knob:OnMouseReleased(mouse)
        if mouse ~= MOUSE_LEFT then return end

        self.dragging = false
        self:MouseCapture(false)

        do
            local color = frame:GetRGB()
            frame:OnChangeComplete(color)
        end

        frame.speed = 10
    end

    function knob:OnCursorMoved(x, y)
        if not self.dragging then return end

        frame:UpdateDrag()
    end
    
    self.knob = knob
end

function PANEL:PerformLayout()
    self.knob:CenterVertical()
end

function PANEL:UpdateDrag()
    local x = self:CursorPos()

    local newX = x / self:GetWide()
    self:SetTargetValue(newX)

    local color = self:GetPosColor(newX)
    self:OnChange(color)
end

do
    local clamp = math.Clamp
    function PANEL:SetTargetValue(x)
        self.targetX = clamp(x, 0, 1)
    end
end

do
    local Lerp = Lerp
    function PANEL:Think()
        local speed = FrameTime() * self.speed
        self.knobX = Lerp(speed, self.knobX, self.targetX)

        local knob = self.knob
        local x = self.knobX * self:GetWide()

        knob:SetX(x - knob:GetWide() / 2)
    end
end

function PANEL:GetPosColor(x)
    local h = math.Clamp(x, 0, 1) * 360

    return HSVToColor(h, 1, 1)
end

function PANEL:GetPosByColor(color)
    local h = ColorToHSV(color)
    local x = h / 360

    self.targetX = x
end

function PANEL:OnMousePressed(key)
    if key ~= MOUSE_LEFT then return end

    local x = self:CursorPos()
    local w = self:GetWide()

    x = x / w

    local color = self:GetPosColor(x)
    self:SetTargetValue(x)

    if color then
        color.a = 255

        self:SetRGB(color)
        self:OnChange(color)
    end

    self:OnChangeComplete(color)
end

function PANEL:OnChange()
end

function PANEL:OnChangeComplete() 
end

do
    local drawTexture = RNDX.DrawTexture
    local texture = vg.texture

    function PANEL:Paint(w, h)
        drawTexture(5, 0, 0, w, h, color_white, texture(material))
    end
end

vgui.Register('vg.rgbPicker', PANEL)

