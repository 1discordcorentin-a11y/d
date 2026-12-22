-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/textentry_cl.lua
local PANEL = {}

function PANEL:SetInfo(text, font, x, color)
    local frame = self

    color = color or color_white
    local color2 = ColorAlpha(color, 40)
    local hex = vg.colorToHex(color)

    self:SetLerped({
        default = vg.color(hex, 50),
        hovered = vg.color(hex, 100),
        selected = vg.color(hex, 100),
    }, 'info')

    local textEntry = self:Add('DTextEntry')
    textEntry:Dock(FILL)
    textEntry:Margin(x)
    textEntry:SetDrawLanguageID()
    textEntry:SetFont(font)
    textEntry:SetValue(text)
    textEntry.startText = text

    function textEntry:Paint()
        self:DrawTextEntryText(frame.info, color2, color)
    end

    function textEntry:OnGetFocus()
        frame:SetSelected(true)
        
        local value = self:GetValue()
        if tostring(value) ~= tostring(self.startText) then return end

        self:SetValue('')
    end

    function textEntry:OnLoseFocus()
        frame:SetSelected(false)

        local value = self:GetValue()
        if value ~= '' then return end

        self:SetText(self.startText)
    end

    function textEntry:OnCursorEntered()
        frame:OnCursorEntered()
    end

    function textEntry:OnCursorExited()
        frame:OnCursorExited()
    end

    local oldMousePressed = textEntry.OnMousePressed
    function textEntry:OnMousePressed(key)
        oldMousePressed(self, key)

        frame:HandleAppearance(true, true)
    end

    self.textEntry = textEntry
end

function PANEL:GetValue()
    return self.textEntry:GetValue()
end

function PANEL:DoClick() end

function PANEL:SetValue(value)
    self.textEntry:SetValue(value)
end

vgui.Register('vg.textEntry', PANEL, 'vg.button')
