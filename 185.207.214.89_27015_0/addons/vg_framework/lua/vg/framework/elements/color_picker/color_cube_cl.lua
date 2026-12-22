-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/color_picker/color_cube_cl.lua
local RNDX = vg.RNDX

local PANEL = {}

vg.accessor.create(PANEL, 'baseRGB', {
    set = function(self, color)
        if self.baseRGB == color then return end
        self.baseRGB = color

        self:UpdateColor(0, 0)
    end,

    default = vg.color('FF0000')
})

vg.accessor.simple(PANEL, 'RGB', vg.color('FF0000'))

function PANEL:UpdateColor(x, y)
    local saturation = x or self.targetX
    local value = 1 - (y or self.targetY)

    local baseRGB = self:GetBaseRGB()
    local colorSpace = ColorToHSV(baseRGB)
    local color = HSVToColor(colorSpace, saturation, value)

    if self:GetRGB() ~= color then
        self:SetRGB(color)
        self:OnChange(color)
    end
end

local screenScale = vg.screenScale
local drawCircle = vg.drawCircle

function PANEL:Init()
    self.knobX = 0
    self.knobY = 0
    self.targetX = 0
    self.targetY = 0
    self.draggig = false
    self.speed = 10

    self:AddKnob()
end

function PANEL:AddKnob()
    local frame = self

    local knob = self:Add('vg.button')
    knob:SetSize(screenScale(14), screenScale(14))
    knob:NoClipping(true)

    function knob:Paint(w, h)
        local radius = h / 2

        RNDX().Circle(radius, radius + 2, h)
            :Outline(3)
            :Shadow(2, 5)
            :Color(vg.color('000000', 75))
        :Draw()

        RNDX().Circle(radius, radius, h)
            :Outline(3)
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
        
        frame.speed = 10
        frame:TranslateValues()
        frame:OnChangeComplete(frame:GetRGB())
    end

    function knob:OnCursorMoved(x, y)
        if not self.dragging then return end

        frame:UpdateDrag()
    end
    
    self.knob = knob
end

local clamp = math.Clamp
function PANEL:UpdateDrag()
    local x, y = self:CursorPos()
    local w, h = self:GetSize()

    local newX = clamp(x / w, 0, 1)
    local newY = clamp(y / h, 0, 1)
    
    self:SetTargetValue(newX, newY)
end

function PANEL:SetColor(color)
    local h, s, v = ColorToHSV(color)
    local baseColor = HSVToColor(h, 1, 1)

    self:SetBaseRGB(baseColor)

    local newX = s
    local newY = 1 - v

    self:SetTargetValue(newX, newY)
    self:UpdateColor(newX, newY)
end

function PANEL:OnMousePressed(mouse)
    if mouse ~= MOUSE_LEFT then return end
    
    local x, y = self:CursorPos()
    local w, h = self:GetSize()

    local newX = x / w
    local newY = y / h

    self:SetTargetValue(newX, newY)
    self:TranslateValues()
    self:OnChangeComplete(self:GetRGB())
end

function PANEL:SetTargetValue(x, y)
    x = clamp(x, 0, 1)
    y = clamp(y, 0, 1)

    if x == self.targetX and y == self.targetY then return end
    self.targetX = x
    self.targetY = y
end

function PANEL:TranslateValues()
    self:UpdateColor()
    self:OnChange(self:GetRGB())
end

function PANEL:OnChange(color)
end

function PANEL:OnChangeComplete(color)
end

do
    local Lerp = Lerp
    local FrameTime = FrameTime

    function PANEL:Think()
        local speed = FrameTime() * self.speed
        local changed

        local newKnobX = Lerp(speed, self.knobX, self.targetX)
        local newKnobY = Lerp(speed, self.knobY, self.targetY)

        if newKnobX ~= self.knobX or newKnobY ~= self.knobY then
            changed = true

            self.knobX = newKnobX
            self.knobY = newKnobY
        end

        local knob = self.knob
        local w, h = knob:GetSize()

        local x = self.knobX * self:GetWide()
        local y = self.knobY * self:GetTall()

        knob:SetPos(x - w / 2, y - h / 2)

        if changed then
            self:UpdateColor(self.targetX, self.targetY)
        end
    end
end

do
    local roundedBox = vg.roundedBox
    local gradientBox = vg.drawGradient

    local white = vg.color('FFFFFF', 100)
    local black = vg.color('000000', 100)

    local color1 = vg.color('FFFFFF', 0)
    local color2 = vg.color('000000', 0)

    local colors1 = {white, color1, color1, white}
    local colors2 = {color2, color2, black, black}

    function PANEL:Paint(w, h)
        local baseRGB = self:GetBaseRGB()
        roundedBox(10, 0, 0, w, h, baseRGB)

        vg.paint.startPanel(self)
            roundedBox(8, 0, 0, w, h, colors1)
            roundedBox(6, 0, 0, w, h, colors2)
        vg.paint.endPanel()
    end
end

vgui.Register('vg.colorCube', PANEL)
