-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/combo_box/menu_cl.lua
local PANEL = {}

vg.accessor.simple(PANEL, "font", vg.font("Roboto", "Medium", 12))

local screenScale = vg.screenScale

local menus = {}
function PANEL:Init()
    self:Padding(0, screenScale(9), 0, screenScale(6))
    self:SetDrawOnTop(true)
    self:MakePopup()

    self.buttons = {}

    menus[#menus + 1] = self
end

function PANEL:SetCombo(panel)
    self.combo = panel

    local x, y = panel:LocalToScreen()
    local w, h = panel:GetSize()

    self:SetPos(x, y + h + 1)
    self:SetWide(w)
    self:SetZPos(10000)
end

function PANEL:AddOption(info)
    local parent = self.combo
    local frame = self

    local content = self:Add('Panel')
    content:Dock(TOP)
    content:SetTall(screenScale(30))

    local button = content:Add('vg.button')
    button.menuButton = true
    button:Dock(RIGHT)
    button:SetWide(0)
    button:SetRounded(0)

    button:SetPadding(screenScale(8))

    local font = self:GetFont()
    if info.icon then
        button:SetInfo(info.icon, info.iconSize, font, 7, info.text)
    else
        button:SetInfo(font, info.text)
    end

    button:SetLerped({
        default = vg.color('D9D9D9', 0),
        hovered = vg.color('D9D9D9', 8),
    })

    function button:DoClick()
        parent:SetChoice(info.index)
        frame:Close()
    end

    self.buttons[#self.buttons + 1] = button
end

function PANEL:Open()
    local buttons = self.buttons

    local _, padding, _, padding2 = self:GetDockPadding()
    local size = #buttons * screenScale(30) + padding + padding2

    self:SizeTo(self:GetWide(), size, 0.3)

    for i, button in ipairs(buttons) do
        button:SizeTo(self:GetWide(), screenScale(30), 0.35, 0.1 * (i - 1))
    end
end

function PANEL:OnRemove()
    for i = #menus, 1, -1 do
        if menus[i] == self then
            table.remove(menus, i)
        end
    end
end

function PANEL:OnChildAdded(panel)
    panel.menuButton = true
end

function PANEL:Think()
    self:MakePopup()
    self:MoveToFront()
end

function PANEL:Close()
    local buttons = self.buttons
    buttons = table.Reverse(buttons)

    for i, button in ipairs(buttons) do
        if not IsValid(button) then continue end

        button:SizeTo(0, button:GetTall(), 0.25, 0.05 * (i - 1), -1, function(_, self)
            self:Remove()
        end)
    end

    self:SizeTo(self:GetWide(), 0, 0.3, 0, -1, function()
        self:Remove()
    end)
end

local roundedBoxEx = vg.roundedBoxEx
local drawOutlineEx = vg.drawOutlineEx
local drawBlur = vg.drawBlur

function PANEL:Paint(w, h)
    local combo = self.combo
    local rounded = self.combo:GetRounded()

    drawBlur(rounded, 0, 0, w, h)
    roundedBoxEx(rounded, 0, 0, w, h, combo.general, false, false, true, true)
    drawOutlineEx(rounded, 0, 0, w, h, combo.outline, combo:GetOutlineWidth(), false, false, true, true)
end

vgui.Register('vg.menu', PANEL, 'EditablePanel')

hook.Add('VGUIMousePressed', 'vg.framework:Menu', function()
    local hovered = vgui.GetHoveredPanel()
    if IsValid(hovered) and hovered.menuButton then return end

    for i = #menus, 1, -1 do
        local v = menus[i]

        if not IsValid(v) then
            table.remove(menus, i)
            continue
        end

        local combo = v.combo

        if IsValid(combo) then
            combo:OnClose()
            combo:SetState(false)
        end

        v:Remove()
    end
end)

vg.comboMenus = menus
