-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/checkbox_cl.lua
local screenScale = vg.screenScale

local PANEL = {}

vg.accessor.create(PANEL, 'value', {
    set = function(self, bool)
        self.value = bool

        self:OnToggled(bool, true)
    end
})

function PANEL:Init()
    self:SetLerped({
        default = vg.color('D9D9D9', 6),
        hovered = vg.color('D9D9D9', 8),
        selected = vg.color('E7310D', 20)
    })

    self:SetLerped({
        default = vg.color('FFFFFF', 8),
        hovered = vg.color('FFFFFF', 10),
        selected = vg.color('E7310D', 100)
    }, 'circle')

    self:AddButton()
end

do
    local drawCircle = vg.drawCircle

    function PANEL:AddButton()
        local frame = self

        local button = self:Add('Panel')
        button:SetMouseInputEnabled(false)
        
        function button:Paint(w, h)
            local radW, radH = w * 0.5, h * 0.5

            vg.paint.startPanel(self)
                drawCircle(radW, radH, radW, radH, frame.circle)
            vg.paint.endPanel()
        end
        
        self.button = button
    end
end

local function getCirclePos(panel, state)
    local w = panel:GetWide()

    local buttonW = panel.button:GetWide()
    local buttonY = panel.button:GetY()

    return state and w - buttonW - buttonY or buttonY
end

function PANEL:PerformLayout(w, h)
    local offset = screenScale(4)
    local circleSize = h - offset * 2

    local button = self.button
    button:SetSize(circleSize, circleSize)
    button:CenterVertical()

    if self.value == nil then
        self:SetValue(false)
    end

    if not self.initialize then
        local currentX = getCirclePos(self, self:GetValue())
        button:SetX(currentX)
        
        self.initialize = true
    end
end

function PANEL:OnToggled(bool, onChange)
    local button = self.button
    local xPos = getCirclePos(self, bool)

    if self.initialize then
        button:MoveTo(xPos, button:GetY(), 0.2)
    end
    
    if not onChange then
        self:OnChange(bool)
    end
    
    self:SetSelected(bool)
end

function PANEL:OnChange()
end

function PANEL:DoClick()
    self.value = not self.value

    self:OnToggled(self.value)
end

local roundedBox = vg.roundedBox
function PANEL:Paint(w, h)
    roundedBox(h / 2, 0, 0, w, h, self.general)    
end

vgui.Register('vg.checkBox', PANEL, 'vg.button')
