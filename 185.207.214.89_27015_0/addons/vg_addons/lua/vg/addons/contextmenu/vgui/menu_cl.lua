-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/contextmenu/vgui/menu_cl.lua
local sh = vg.screenScale

local PANEL = {}

function PANEL:Init()
    self:Padding(sh(8))

    self.width = 0
    self.rows = self:Add('vg.scrollPanel')
    self.rows:Dock(FILL)
    self.rows:SetGap(sh(6))
    self.rows:SetNoAnim(true)

    local scrollBar = self.rows.scrollBar
    scrollBar:SetWide(sh(6))

    function scrollBar:Paint(w, h)
        vg.roundedBox(w / 2, 0, 0, w, h, vg.color('FFFFFF', 6))
    end

    function scrollBar.grip:Paint(w, h)
        local alpha = (self.Depressed or self:IsHovered()) and 90 or 55

        vg.roundedBox(w / 2, 0, 0, w, h, vg.color('FAC567', alpha))
    end

    local menu = self
    local onScroll = self.rows.OnScroll

    function self.rows:OnScroll()
        onScroll(self)

        if not IsValid(menu.subMenu) then return end

        menu.subMenu:Remove()
        menu.subMenu = nil
    end

    local grip = scrollBar.Grip

    function scrollBar:Grip()
        menu.rows:OnScroll()
        grip(self)
    end

    local onMousePressed = scrollBar.OnMousePressed

    function scrollBar:OnMousePressed()
        menu.rows:OnScroll()
        onMousePressed(self)
    end
end

function PANEL:AddRow(name, icon, color, build)
    local font = vg.font('Montserrat', 'Bold', 16)

    if self.spacer and self.lastRow then
        self.lastRow:SetGap(sh(8))
    end

    self.spacer = nil

    local button = self.rows:Add('vg.button')
    button:Dock(TOP)
    button:SetTall(sh(32))

    if icon then
        button:SetInfo(icon[2], icon[1], sh(24), sh(10), color or color_white, font, name)
    else
        button:SetInfo(color or color_white, font, name)
    end

    button:SetPadding(sh(10))
    button:SetRounded(4)

    button:SetLerped({
        default = vg.color('FAC567', 0),
        hovered = vg.color('FAC567', 24)
    })

    local width = vg.getTextSize(name, font) + sh(20) + (icon and sh(34) or 0) + (build and sh(20) or 0)
    self.width = math.max(self.width, width + sh(16))

    local menu = self

    function button:OnCursorEntered()
        self:HandleAppearance(true)

        menu:OpenSubMenu(self, build)
    end

    self.lastRow = button

    return button
end

function PANEL:AddOption(name, func, icon, color)
    local button = self:AddRow(name, icon, color)
    local menu = self

    function button:DoClick()
        func()

        if not menu.parentMenu then return end

        menu:Remove()
    end

    return button
end

function PANEL:AddSubMenu(name, icon, build)
    local button = self:AddRow(name, icon, nil, build)
    local font = vg.font('Montserrat', 'Bold', 16)

    function button:PaintOver(w, h)
        draw.SimpleText('›', font, w - sh(10), h / 2, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    return button
end

function PANEL:AddSpacer()
    self.spacer = true
end

function PANEL:OpenSubMenu(row, build)
    local subMenu = self.subMenu

    if IsValid(subMenu) then
        if subMenu.row == row then return end

        subMenu:Remove()
    end

    if not build then return end

    subMenu = vgui.Create('vg.contextmenu.menu')
    subMenu.parentMenu = self
    subMenu.row = row

    build(subMenu)

    if not subMenu.lastRow then
        subMenu:Remove()
        return
    end

    local _, y = row:LocalToScreen(0, 0)
    subMenu:Open(self.openX + self:GetWide() + sh(3), y - sh(8))

    self.subMenu = subMenu
end

function PANEL:Open(x, y)
    local height = sh(16)

    for _, child in ipairs(self.rows.canvas:GetChildren()) do
        local _, _, _, gap = child:GetDockMargin()

        height = height + child:GetTall() + gap
    end

    local maxHeight = math.floor(ScrH() * 0.75)
    local scrollWidth = height > maxHeight and (self.rows.scrollBar:GetWide() + self.rows:GetGap()) or 0
    local width = self.width + scrollWidth

    height = math.min(height, maxHeight)
    y = math.Clamp(y or ScrH() / 2 - height / 2, 0, ScrH() - height)
    x = math.Clamp(x, 0, ScrW() - width)

    self.openX = x

    self:SetSize(width, height)
    self:SetPos(x, y)
    self:MakePopup()
    self:SetKeyboardInputEnabled(false)
end

function PANEL:Paint(w, h)
    local x, y = self:LocalToScreen(0, 0)

    vg.mask(function()
        vg.roundedBox(8, 0, 0, w, h, vg.color('1D1C1A', 98))
    end, function()
        vg.drawCircle(x + sh(118), y - sh(220), sh(216), sh(309), {vg.color('FAC567', 24), vg.color('FAC567', 0)})
    end)

    vg.mask(function()
        vg.drawOutline(8, 0, 0, w, h, vg.color('1D1C1A', 1))
    end, function()
        vg.drawCircle(x + sh(100), y, sh(60), sh(177), {vg.color('FAC567', 60), vg.color('FAC567', 0)})
    end)
end

function PANEL:OnRemove()
    if not IsValid(self.subMenu) then return end

    self.subMenu:Remove()
end

vgui.Register('vg.contextmenu.menu', PANEL, 'EditablePanel')

