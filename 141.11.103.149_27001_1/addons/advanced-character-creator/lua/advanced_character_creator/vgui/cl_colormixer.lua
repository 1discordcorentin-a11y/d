-- oink.industries
-- lua source: addons/advanced-character-creator/lua/advanced_character_creator/vgui/cl_colormixer.lua
/*
    Addon id: 00690769-9ce4-49c1-bc5f-802f53225f58
    Version: v1.5.6 (stable)
*/

ACC2.ColorPaletteColors = {
    [1] = Color(255, 0, 0, 255),
    [2] = Color(255, 0, 97, 255),
    [3] = Color(255, 0, 192, 255),
    [4] = Color(128, 0, 255, 255),
    [5] = Color(23, 0, 255, 255),
    [6] = Color(0, 61, 255, 255),
    [7] = Color(0, 255, 255, 255),
    [8] = Color(0, 255, 158, 255),
    [9] = Color(0, 255, 61, 255),
    [10] = Color(27, 255, 0, 255),
    [11] = Color(0, 162, 255, 255),
    [12] = Color(128, 255, 0, 255),
    [13] = Color(226, 255, 0, 255),
    [14] = Color(255, 192, 0, 255),
    [15] = Color(255, 93, 0, 255),
    [16] = Color(128, 0, 0, 255),
    [17] = Color(128, 0, 95, 255),
    [18] = Color(61, 0, 128, 255),
    [19] = Color(0, 25, 128, 255),
    [20] = Color(0, 128, 128, 255),
    [21] = Color(0, 128, 25, 255),
    [22] = Color(61, 128, 0, 255),
    [23] = Color(128, 95, 0, 255),
    [24] = Color(128, 61, 61, 255),
    [25] = Color(128, 61, 111, 255),
    [26] = Color(95, 61, 128, 255),
    [27] = Color(61, 78, 128, 255),
    [28] = Color(61, 78, 128, 255),
    [29] = Color(61, 128,78, 255),
    [30] = Color(95, 128, 61, 255),
    [31] = Color(128, 111, 61, 255),
    [32] = Color(255, 128, 128, 255),
    [33] = Color(255, 128, 224, 255),
    [34] = Color(192, 128, 255, 255),
    [35] = Color(128, 160, 255, 255),
    [36] = Color(128, 255, 255, 255),
    [37] = Color(128, 255, 160, 255),
    [38] = Color(192, 255, 128, 255),
    [39] = Color(255, 224, 128, 255),
    [40] = Color(255, 255, 255, 255),
    [41] = Color(219, 219, 219, 255),
    [42] = Color(183, 183, 183, 255),
    [43] = Color(146, 146, 146, 255),
    [44] = Color(146, 146, 146, 255),
    [45] = Color(70, 70, 70, 255),
    [46] = Color(31, 31, 31, 255),
}

local PANEL = {}
  
local function slider()
    local slider = vgui.Create("Panel")
    slider.BarX = 0
    slider.Material = ACC2.Materials["colorsBar"]

    function slider:PrePaint(w, h)
        ACC2.RoundedTextureRect(4, 0, 0, w, h, self.Material, ACC2.Colors["white"])
    end

    function slider:Paint(w, h)
        self:PrePaint(w, h)
        
        ACC2.MaskStencil(function()
            ACC2.DrawCircle(self.BarX-h/2, h/2, h*0.3, h*0.3, 360, ACC2.Colors["white"])
        end, function()
            ACC2.DrawCircle(self.BarX-h/2, h/2, h*0.4, h*0.4, 360, ACC2.Colors["white"])
        end, true)
    end

    function slider:OnCursorMoved(x, y)
        if not input.IsMouseDown(MOUSE_LEFT) then return end

        local color = self:GetPosColor(x, y)
        if color then
            self.Color = color
            self:OnChange(color)
        end

        self.BarX = math.Clamp(x, 0, self:GetWide()-2)
    end

    function slider:GetBarX()
        return self.BarX/self:GetWide()
    end

    function slider:SetBarX(x)
        self.BarX = math.Clamp(self:GetWide()*x, 0, self:GetWide()-2)
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fbb654c7b91f67b0fb62a462b8464ead378de038c4567d3536e2f505d9065bd0

    function slider:OnMousePressed(code)
        self:MouseCapture(true)
        self:OnCursorMoved(self:CursorPos())
    end

    function slider:OnMouseReleased(code)
        self:MouseCapture(false)
        self:OnCursorMoved(self:CursorPos())
    end

    function slider:GetPosColor(x, y)
        local w = x/self:GetWide()*self.Material:Width()
        local h = y/self:GetTall()*self.Material:Height()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 37c6207f776dda736a617d005fb4a05fd79677f50fe191a0e646768de12a4f98
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f33e62aab323c658dae9ac391d5e9f9c8a1cf139043da4f3fe1a7cead7b727f9

        w = math.Clamp(w, 0, self.Material:Width()-1)
        h = math.Clamp(h, 0, self.Material:Height()-1)

        return self.Material:GetColor(w, h), w, h
    end

    return slider
end

function PANEL:Init()
    self:SetSize(ACC2.ScrW*0.2, ACC2.ScrH*0.35)

    self.colorCube = vgui.Create("DColorCube", self)
    self.colorCube:Dock(FILL)
    self.colorCube.PaintOver = nil
    self.colorCube.Knob:SetSize(10, 10)
    self.colorCube.Knob.Paint = function(panel, w, h)
        ACC2.MaskStencil(function()
            ACC2.DrawCircle(w/2, h/2, w/2.5, 0, 360, ACC2.Colors["white"])
        end, function()
            ACC2.DrawCircle(w/2, h/2, w/2, 0, 360, ACC2.Colors["white"])
        end, true)
    end

    local colorCube = self.colorCube
    
    function colorCube.BGValue:Paint(w, h)
        ACC2.MaskStencil(function()
            ACC2.DrawRoundedRect(4, 0, 0, w, h)
        end, function()
            self:PaintAt(0, 0, w, h)
        end)
    end

    function colorCube.BGSaturation:Paint(w, h)
        ACC2.MaskStencil(function()
            ACC2.DrawRoundedRect(4, 0, 0, w, h)
        end, function()
            self:PaintAt(0, 0, w, h)
        end)
    end
    
    function colorCube:Paint(w, h)
        ACC2.MaskStencil(function()
            ACC2.DrawRoundedRect(4, 0, 0, w, h)
        end, function()
            surface.SetDrawColor(self.m_BaseRGB.r, self.m_BaseRGB.g, self.m_BaseRGB.b, 255)
            self:DrawFilledRect()
        end)
    end
    
    local barsContainer = vgui.Create("Panel", self)
    barsContainer:Dock(BOTTOM)
    barsContainer:DockMargin(0, 0, 0, -ACC2.ScrH*0.004)
    barsContainer:SetZPos(1)
    barsContainer:InvalidateParent(true)
    barsContainer:SetTall(ACC2.ScrH*0.026)

    local colorBar = slider()
    colorBar:SetParent(barsContainer)
    colorBar:Dock(TOP)
    colorBar:InvalidateParent(true)
    colorBar:DockMargin(0, ACC2.ScrH*0.004, 0, -ACC2.ScrH*0.004)
    colorBar:SetTall(barsContainer:GetTall()*0.4)

    function colorBar:OnChange(color)
        local sX, sY = colorCube:GetSlideX(), colorCube:GetSlideY()
        colorCube:SetColor(color)

        colorCube:SetSlideX(sX)
        colorCube:SetSlideY(sY)
    end

    local saturationBar = slider()
    saturationBar:SetParent(barsContainer)
    saturationBar:Dock(BOTTOM)
    saturationBar:InvalidateParent(true)
    saturationBar:SetTall(barsContainer:GetTall()*0.3)
    saturationBar.Material = ACC2.Materials["gratientBar"]
    
    function colorCube:GetColorAt(x, y)
        x = x or self:GetSlideX()
        y = y or self:GetSlideY()
        return HSVToColor(ColorToHSV(self.m_BaseRGB), 1-x, 1-y)
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 538024c2ef634a9d302ee4910f02603e319a6bc3d9f45676c94c6dc26dcd75f3

    function saturationBar:PrePaint(w, h)
        ACC2.DrawRoundedRect(4, 0, 0, w, h, ACC2.Colors["white"])
        ACC2.RoundedTextureRect(4, 0, 0, w, h, self.Material, colorCube:GetColorAt(0))
    end
    
    function saturationBar:OnChange(color)
        colorCube:SetSlideX(1-saturationBar:GetBarX())
    end

    function colorCube:OnUserChanged(color)
        saturationBar:SetBarX(1-self:GetSlideX())
    end
    
    function colorCube:SetColorG(color)
        self:SetColor(color)
        saturationBar:SetBarX(1-self:GetSlideX())
    end
    
    local colorsContainer = vgui.Create("Panel", self)
    colorsContainer:Dock(BOTTOM)
    colorsContainer:DockMargin(0, ACC2.ScrW*0.007, 0, ACC2.ScrW*0.004)
    colorsContainer:SetTall(ACC2.ScrH*0.1225)
    colorsContainer:InvalidateParent(true)  

    local layout = vgui.Create("DIconLayout", colorsContainer)
    layout:Dock(FILL)
    layout:InvalidateParent(true)
    layout:SetSpaceX(ACC2.ScrW*0.0024)
    layout:SetSpaceY(ACC2.ScrH*0.004)
    layout.Items = {}

    local cols = 10
    local rows = math.ceil(#ACC2.ColorPaletteColors/cols)

    for i, v in ipairs(ACC2.ColorPaletteColors) do
        local item = vgui.Create("DButton", layout)
        item:SetSize(ACC2.ScrH*0.021, ACC2.ScrH*0.021)
        item:SetText("")
        function item:DoClick()
            colorCube:SetColorG(v)
            colorCube.OnUserChanged(colorCube, v)
        end

        function item:Paint(w, h)
            ACC2.DrawCircle(w/2, h/2, h*0.5, 0, 360, v)
        end
        layout.Items[#layout.Items + 1] = item
    end

    self:SetColor(ACC2.Colors["white"])

    return frame
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 37c6207f776dda736a617d005fb4a05fd79677f50fe191a0e646768de12a4f98

function PANEL:GetColor()
    return (self.colorCube:GetRGB() or ACC2.Colors["white"])
end

function PANEL:SetColor(color)
    self.colorCube:SetRGB(color or ACC2.Colors["white"])
    self.colorCube:SetColor(color or ACC2.Colors["white"])
    self.colorCube.OnUserChanged(self.colorCube)
end

function PANEL:Paint() end

derma.DefineControl("ACC2:ColorPicker", "ACC2 ColorPicker", PANEL, "DPanel")

