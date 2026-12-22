-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/slider_cl.lua
local roundedBox = vg.roundedBox
local drawCircle = vg.drawCircle

local PANEL = {} 

vg.accessor.simple(PANEL, 'color', color_white)
vg.accessor.simple(PANEL, 'font', vg.font('Roboto', 'Regular', 14))

function PANEL:Init()
    self.value = 0
    self.targetValue = 0
    self.draggig = false
    self.animation = 0

    self.min = 0
    self.max = 1

    self:AddContainer()
    self:AddButton()
end

function PANEL:SetMinMax(min, max)
    self.min = min or 0
    self.max = max or 1

    if self.max < self.min then
        self.min, self.max = self.max, self.min
    end

    self:SetValue(self:GetValue())
end

local CONTAINER_TALL = 2
function PANEL:AddContainer()
    local frame = self

    local container = self:Add('Panel')
    container:Dock(FILL)
    function container:Paint(w, h)
        local progress = frame.button:GetX()

        local y = h / 2 - CONTAINER_TALL / 2

        roundedBox(5, 0, y, w, CONTAINER_TALL, vg.color('D9D9D9', 8))
        roundedBox(5, 0, y, progress, CONTAINER_TALL, frame:GetColor())
    end

    function container:OnMousePressed(mouse)
        if mouse ~= MOUSE_LEFT then return end

        local x = self:CursorPos()
        local newVal = x / self:GetWide()

        frame:SetTargetValue(newVal)
        frame:OnChanged(frame:FractionToValue(newVal))
    end

    self.container = container
end

function PANEL:AddButton()
    local frame = self
    local button = self:Add('vg.button')
    
    function button:Paint(w, h)
        local radW, radH = w * 0.5, h * 0.5

        vg.paint.startPanel(self)
            drawCircle(radW, radH, radW, radH, color_white)
        vg.paint.endPanel()
    end
    
    function button:DoClick()
        frame:StartDrag()
    end

    self.button = button
end

local screenScale = vg.screenScale
local simpleText = draw.SimpleText

local round = math.Round
local clamp = math.Clamp

function PANEL:PerformLayout(_, h)
    local containerW = self.container:GetWide()
    local buttonW = self.button:GetWide()

	self.button:SetPos(self.value * (containerW - buttonW), 0)
    self.button:SetSize(h, h)
end 

function PANEL:Think()
    local frameTime = FrameTime() * 14
    
    if self.dragging then
        local mouseX = self:CursorPos()

        local container = self.container
        local containerW = container:GetWide()
        
        local button = self.button
        local buttonW = button:GetWide()

        mouseX = clamp(mouseX - self.offX, 0, containerW - buttonW)
        
        local newValue = mouseX / (containerW - buttonW)
        self:SetTargetValue(newValue, true)

        self:OnChange(self:FractionToValue(newValue))

        if not input.IsMouseDown(MOUSE_LEFT) then
            self:EndDrag()
        end
    end

    self.value = Lerp(frameTime, self.value, self.targetValue)

    local containerW = self.container:GetWide()
    local buttonW = self.button:GetWide()

    self.button:SetPos(self.value * (containerW - buttonW), 0)
end

function PANEL:StartDrag()
	self.dragging = true 	
	self.offX = self.button:CursorPos() 
end 

function PANEL:EndDrag() 	
	self.dragging = false

    self:SetTargetValue(self.value)
    self:OnChanged(self:FractionToValue(self.value))
end 

function PANEL:OnChanged(val) end 
function PANEL:OnChange(val) end 

function PANEL:ValueToFraction(val)
    return (val - self.min) / (self.max - self.min)
end

function PANEL:FractionToValue(frac)
    return self.min + frac * (self.max - self.min)
end

function PANEL:SetValue(val) 	
    local frac = clamp(self:ValueToFraction(val), 0, 1)

    self.value = frac
    self.targetValue = frac

    local containerW = self.container:GetWide()
    local buttonW = self.button:GetWide()

    self.button:SetPos(self.value * (containerW - buttonW), 0)
end 

function PANEL:SetTargetValue(val, instant)
    local clamped = math.Clamp(val, 0, 1)

    self.targetValue = clamped
end

function PANEL:GetValue() 	
	return self:FractionToValue(self.value)
end 

vgui.Register('vg.slider', PANEL)
