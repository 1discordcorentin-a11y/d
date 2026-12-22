-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/color_picker/color_picker_cl.lua
local PANEL = {}

vg.accessor.create(PANEL, 'color', color_white)

local screenScale = vg.screenScale
local values = { 'R', 'G', 'B' }

function PANEL:Init()
    self:Padding(screenScale(14))

    self:AddTitle()
    self:AddColorCube()
    self:AddRGBPicker()

    self:AddLine()

    self:AddHEXValue()
    self:AddRGBValue()

    self:InvalidateLayout(true)
    self:SizeToChildren(false, true)
end

function PANEL:AddTitle()
    local title = self:Add('vg.label')
    title:Dock(TOP)
    title:Margin(0, 0, 0, screenScale(14))
    title:SetInfo('Выбор цвета', vg.font('Roboto', 'Medium', 12))
    title:SetColor(vg.color('FFFFFF', 40))

    self.title = title
end

function PANEL:AddColorCube()
    local frame = self

    local colorCube = self:Add('vg.colorCube')
    colorCube:Dock(TOP)
    colorCube:Margin(0, 0, 0, screenScale(8))
    colorCube:SetTall(screenScale(160))
    function colorCube:OnChange(color)
        frame:UpdateColor(color)
    end

    function colorCube:OnChangeComplete(color)
        frame:OnChange(color)
    end

    self.colorCube = colorCube
end

function PANEL:AddRGBPicker()
    local frame = self

    local rgbPicker = self:Add('vg.rgbPicker')
    rgbPicker:Dock(TOP)
    rgbPicker:Margin(0, 0, 0, screenScale(8))
    rgbPicker:SetTall(screenScale(20))
    function rgbPicker:OnChange(color)
        local h = ColorToHSV(color)

        local cube = frame.colorCube
        local _, s, v = ColorToHSV(cube:GetRGB())

        local newColor = HSVToColor(h, s, v)

        cube:SetBaseRGB(HSVToColor(h, 1, 1))
        cube:SetRGB(newColor)

        frame:UpdateColor(newColor)
        frame:OnChange(newColor)
    end

    self.rgbPicker = rgbPicker
end

local roundedBox = vg.roundedBox

function PANEL:AddLine()
    local line = self:Add('Panel')
    line:Dock(TOP)
    line:SetTall(1)
    function line:Paint(w, h)
        roundedBox(0, 0, 0, w, h, vg.color('D9D9D9', 8))
    end
end

local drawBlur = vg.drawBlur
function PANEL:Paint(w, h)
    drawBlur(8, 0, 0, w, h, vg.color('D9D9D9', 6))
end

function PANEL:OnChange()
end

function PANEL:SetColor(color)
    self.colorCube:SetColor(color)
    self.rgbPicker:GetPosByColor(color)

    self:UpdateColor(color)
end

function PANEL:UpdateColor(color)
    local hex = vg.colorToHex(color)

    self.hexEntry:SetValue(hex)

    for _, v in ipairs(values) do
        local textEntry = self[v]

        local currentKey = string.lower(v)
        local colorKey = color[currentKey]

        if IsValid(textEntry) then
            textEntry:SetValue(colorKey)
        end
    end
end

function PANEL:SetBaseColor(color)
    self.colorCube:SetBaseRGB(color)
    self.colorCube:TranslateValues()
end

function PANEL:AddHEXValue()
    local frame = self

    local textEntry = self:Add('vg.textEntry')
    textEntry:Dock(TOP)
    textEntry:Margin(0, screenScale(8), 0, screenScale(8))
    textEntry:SetTall(screenScale(32))
    textEntry:SetInfo('FFFFFF', vg.font('Roboto', 'Medium', 12), screenScale(8), vg.color('FFFFFF', 40))

    textEntry:SetLerped({
        default = vg.color('D9D9D9', 6),
        hovered = vg.color('D9D9D9', 14),
        selected = vg.color('D9D9D9', 30),
    })

    textEntry:SetOutlineWidth(1)
    textEntry:SetLerped({
        default = vg.color('FFFFFF', 4),
        hovered = vg.color('D9D9D9', 8),
    }, 'outline')

    function textEntry.textEntry:AllowInput(char)
        if not string.find(char, "[0-9a-fA-F]") then
            return true
        end
    end

    function textEntry.textEntry:OnChange()
        local text = self:GetValue()

        if #text > 6 then
            text = string.sub(text, 1, 6)
        end

        self:SetText(text)
        self:SetCaretPos(#text)

        if #text == 6 then
            local color = vg.color(text)
            frame:SetColor(color)
            frame:OnChange(color)
        end
    end

    local info = textEntry:Add('vg.label')
    info:Dock(RIGHT)
    info:Margin(0, 0, screenScale(10))
    info:SetInfo('HEX', vg.font('Roboto', 'Medium', 12))
    info:SetColor(vg.color('D9D9D9', 20))

    self.hexEntry = textEntry
end

function PANEL:AddRGBValue()
    local frame = self

    local rgbPanel = self:Add('Panel')
    rgbPanel:Dock(TOP)
    rgbPanel:SetTall(screenScale(32))

    local color = Color(255, 255, 255)
    local font = vg.font('Roboto', 'Medium', 12)

    for _, v in ipairs(values) do
        local info = rgbPanel:Add('vg.label')
        info:Dock(LEFT)
        info:Margin(0, 0, screenScale(4))
        info:SetInfo(v, font)
        info:SetWide(vg.getTextSize(v, font) + 1)
        info:SetColor(vg.color('D9D9D9', 20))

        local textEntry = rgbPanel:Add('vg.textEntry')
        textEntry:Dock(LEFT)
        textEntry:Margin(0, 0, screenScale(8))
        textEntry:SetWide(vg.getTextSize('255', font) + screenScale(10))
        textEntry:SetInfo('255', font, screenScale(2), vg.color('FFFFFF', 40))
        textEntry:SetLerped({
            default = vg.color('D9D9D9', 6),
            hovered = vg.color('D9D9D9', 14),
            clicked = vg.color('D9D9D9', 22),
            selected = vg.color('D9D9D9', 30),
        })

        textEntry:SetOutlineWidth(1)
        textEntry:SetLerped({
            default = vg.color('FFFFFF', 4),
            hovered = vg.color('D9D9D9', 8),
        }, 'outline')

        function textEntry.textEntry:AllowInput(value)
            if not string.find(value, "%d") then
                return true
            end
        end

        function textEntry.textEntry:OnChange()
            local text = self:GetValue()

            local num = tonumber(text) or 0
            num = math.Clamp(num, 0, 255)

            self:SetText(num)
            self:SetCaretPos(string.len(num))

            local colorKey = string.lower(v)
            color[colorKey] = num

            frame:SetColor(color)
            frame:OnChange(color)
        end

        self[v] = textEntry
    end

    local textW = vg.getTextSize("RGB", font)
    local info = rgbPanel:Add('vg.label')
    info:Dock(RIGHT)
    info:Margin(0, 0, screenScale(10))
    info:SetInfo('RGB', font)
    info:SetWide(textW + 1)
    info:SetColor(vg.color('D9D9D9', 20))
end

vgui.Register('vg.colorPicker', PANEL, 'EditablePanel')

