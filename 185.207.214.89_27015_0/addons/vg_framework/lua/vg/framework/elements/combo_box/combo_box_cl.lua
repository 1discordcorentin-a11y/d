-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/combo_box/combo_box_cl.lua
local screenScale = vg.screenScale

local PANEL = {}

vg.accessor.simple(PANEL, "font", vg.font("Roboto", "Medium", 12))
vg.accessor.simple(PANEL, 'state')

function PANEL:Init()
    self:Padding(screenScale(8), screenScale(5), screenScale(8), screenScale(5))
    self:SetOutlineWidth(1)
    self:SetBlur(true)

    self:SetLerped({
        default = vg.color('D9D9D9', 6),
        hovered = vg.color('D9D9D9', 8),
        clicked = vg.color('D9D9D9', 15),
    })

    self:SetLerped({
        default = vg.color('FFFFFF', 0),
        hovered = vg.color('FFFFFF', 8),
    }, 'outline')

    self:SetLerped({
        default = 0,
        selected = 180
    }, 'rotated')

    self.choices = {}
    self.current = 0
    self.menuButton = true
end

function PANEL:AddButton()
    local frame = self

    local button = self:Add('Panel')
    button:Dock(LEFT)
    button:Margin(screenScale(34), screenScale(4), 0, screenScale(4))
    button:SetWide(screenScale(12))
    button:SetMouseInputEnabled(false)

    function button:Paint(w, h)
        vg.drawMaterialRotated(vg.material('framework/arrow'), w / 2, h / 2, w, w, color_white, frame.rotated)
    end

    self.button = button
end

function PANEL:AddChoice(icon, iconSize, text, index)
    local index = #self.choices + 1

    local choice = {
        icon = icon,
        iconSize = iconSize,

        text = text,

        index = index
    }

    self.choices[index] = choice
end

function PANEL:SetChoice(index, noCallback)
    self.current = index

    local choice = self.choices[index]
    local info = self.info

    if IsValid(info) then
        info:ClearInfo()
    else
        info = self:Add('vg.panel')
        info:Dock(LEFT)
        info:SetMouseInputEnabled(false)

        self.info = info
    end

    if choice.icon then
        info:SetInfo(choice.icon, choice.iconSize, self:GetFont(), 7, choice.text)
    else
        info:SetInfo(self:GetFont(), choice.text)
    end

    info:SizeToContentsX()

    self.info = info

    self:InvalidateLayout(true)
    self:SetSelected(false)
    self:SetState(false)

    if not noCallback then
        self:OnSelected(index)
    end

    if not IsValid(self.button) then
        self:AddButton()
    end
end

function PANEL:OnSelected(index)
end

function PANEL:PerformLayout(w, h)
    if IsValid(self.menu) then
        self.menu:SetCombo(self)
    end

    self:SizeToChildren(true, false)
end

function PANEL:DoClick()
    self:SetExpanded()
end

function PANEL:OnChildAdded(panel)
    panel.menuButton = true
end

function PANEL:SetExpanded()
    local expanded = not self:GetState()
    self:SetState(expanded)

    if expanded then
        if IsValid(self.menu) then return end

        self:OnOpen()
        return
    end

    self:OnClose()
end

function PANEL:OnOpen()
    self:SetSelected(true)

    local menu = vgui.Create('vg.menu')
    menu:SetCombo(self)
    menu:SetFont(self:GetFont())

    for k, v in ipairs(self.choices) do
        if k == self.current then continue end

        menu:AddOption(v)
    end

    menu:Open()

    self.menu = menu
end

function PANEL:OnClose()
    self:SetSelected(false)

    if IsValid(self.menu) then
        self.menu:Close()
    end
end

do
    local roundedBox = vg.roundedBox
    local roundedBoxEx = vg.roundedBoxEx
    local drawOutlineEx = vg.drawOutlineEx
    local drawBlur = vg.drawBlur

    PANEL.roundeds = { true, true, false, false }

    function PANEL:Paint(w, h)
        local rounded = self.rounded
        local isSelected = self.selected
        local roundeds = self.roundeds

        roundeds[3] = not isSelected
        roundeds[4] = not isSelected

        drawBlur(rounded, 0, 0, w, h)
        roundedBoxEx(rounded, 0, 0, w, h, self.general, unpack(roundeds))

        local outlineWidth = self:GetOutlineWidth()
        drawOutlineEx(rounded, 0, 0, w, h, self.outline, outlineWidth, unpack(roundeds))
    end
end

vgui.Register('vg.comboBox', PANEL, 'vg.button')
