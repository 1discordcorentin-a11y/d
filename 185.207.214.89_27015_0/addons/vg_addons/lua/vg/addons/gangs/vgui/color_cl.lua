-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/vgui/color_cl.lua
local gangs = vg.addons.gangs

local sh = vg.screenScale

local drawCircle = vg.drawCircle
local drawCircleOutline = vg.paint.circles.drawOutline

local current

local function closePicker()
    if IsValid(current) then
        current:Remove()
    end

    current = nil
end

local PANEL = {}

function PANEL:SetColor(color)
    self:SetLerped({
        default = color,
    })

    self.color = color
end

function PANEL:Paint(w, h)
    local color = self.general

    local radW, radH = w / 2, h / 2

    vg.paint.startPanel(self)
        drawCircle(radW, radH, radW, radH, color)
        drawCircleOutline(radW, radH, radW, radH, vg.color('000000', 25), 3)
    vg.paint.endPanel()
end

function PANEL:OpenColorPicker()
    closePicker()

    local button = self
    local x, y = self:LocalToScreen(0, 0)

    local picker = vgui.Create('vg.colorPicker')
    picker:SetPos(x + sh(5), y + sh(5))
    picker:SetWide(sh(208))
    picker:SetDrawOnTop(true)
    picker:MakePopup()
    picker:SetAlpha(0)
    picker:AlphaTo(255, 0.2)
    picker:SetColor(self.color)
    picker:SetZPos(1000)
    picker.colorPicker = true

    function picker:Think()
        self:MakePopup()
        self:MoveToFront()
    end

    function picker:OnChange(color)
        button:SetColor(color)
        button:OnChange(color)
    end

    function picker:OnRemove()
        if current == self then
            current = nil
        end
    end

    vg.updatePanelValue(picker, 'colorPicker', true)

    current = picker
end

function PANEL:OnChange()
end

function PANEL:DoClick()
    self:SetSelected(true)
    self:OpenColorPicker()
end

vgui.Register('vg.gangs.buttonColor', PANEL, 'vg.button')

gangs:Hook('VGUIMousePressed', function()
    local hovered = vgui.GetHoveredPanel()
    if hovered and hovered.colorPicker then return end

    closePicker()
end)

local roundedBox = vg.roundedBox

function gangs.openColor()
    local gang = gangs.getMyGang()
    if not gang then return end

    local config = gangs.config
    local item = config.getShopItem(config.shop.COLOR)
    local selected = gang:GetColor()

    local mainFrame = vgui.Create('EditablePanel')
    mainFrame:SetSize(ScrW(), ScrH())
    mainFrame:SetAlpha(0)
    mainFrame:AlphaTo(255, 0.2)
    mainFrame:MakePopup()

    function mainFrame:Paint(w, h)
        roundedBox(0, 0, 0, w, h, vg.color('000000', 30))
    end

    function mainFrame:Think()
        self:MakePopup()
        self:MoveToFront()
    end

    function mainFrame:OnKeyCodeReleased(key)
        if key == KEY_ESCAPE then
            self:Close()
        end
    end

    function mainFrame:Close()
        closePicker()

        self:AlphaTo(0, 0.2, 0, function(_, self)
            self:Remove()
        end)
    end

    local frame = mainFrame:Add('vg.frame')
    frame:SetSize(sh(506), sh(318))
    frame:SetRounded(26)
    frame:SetBlur(true)
    frame:SetOutlineWidth(1)
    frame:SetColors({
        default = vg.color('202020', 60),
        outline = vg.color('FFFFFF', 5)
    })
    frame:RunAnimation()
    frame:Padding(sh(38))

    function frame:Close()
        mainFrame:Close()
        self:MoveTo(self:GetX(), ScrH(), 0.2)
        self:AlphaTo(0, 0.2)
    end

    local header = frame:Add('Panel')
    header:Dock(TOP)
    header:SetTall(sh(40))
    header:SetGap(sh(18))

    local title = header:Add('vg.label')
    title:Dock(LEFT)
    title:SetInfo(item.title, vg.font('Actay Wide', 'Bd', 22))

    local close = header:Add('vg.button')
    close:Dock(RIGHT)
    close:SetWide(sh(40))
    close:SetRounded(sh(20))
    close:SetAlignment(vg.ALIGN_PANEL_CENTER)
    close:SetInfo('✕', vg.font('Actay Wide', 'Bd', 18))
    close:SetLerped({
        default = vg.color('FFFFFF', 6),
        hovered = vg.color('FFFFFF', 12)
    })
    close:SetLerped({
        default = vg.color('FFFFFF', 48),
        hovered = vg.color('FFFFFF')
    }, 'info')
    close:HandleAppearance(false)

    function close:DoClick()
        frame:Close()
    end

    local font = vg.font('Actay', 'Light', 16)
    local lines = vg.wrap(font, 'Выбери новый цвет банды. Очки спишутся из банды за каждую смену.', sh(430))

    for i = 1, #lines do
        local line = frame:Add('vg.label')
        line:Dock(TOP)
        line:SetInfo(lines[i], font)
        line:SetColor(vg.color('FFFFFF', 50))

        if i == #lines then
            line:SetGap(sh(18))
        end
    end

    local panel = frame:Add('Panel')
    panel:Dock(TOP)
    panel:SetTall(sh(52))
    panel:Padding(sh(20), sh(10), sh(20), sh(10))
    function panel:Paint(w, h)
        roundedBox(8, 0, 0, w, h, vg.color('FFFFFF', 3))
    end

    local label = panel:Add('vg.label')
    label:Dock(LEFT)
    label:SetInfo('Цвет банды', font)
    label:SetColor(vg.color('FFFFFF', 50))

    local color = panel:Add('vg.gangs.buttonColor')
    color:Dock(RIGHT)
    color:SetWide(sh(32))
    color:SetColor(vg.color(selected))

    function color:OnChange(value)
        selected = vg.colorToHex(value)
    end

    local buy = frame:Add('vg.button')
    buy:Dock(BOTTOM)
    buy:SetTall(sh(56))
    buy:SetRounded(8)
    buy:SetAlignment(vg.ALIGN_PANEL_CENTER)
    buy:SetInfo(vg.font('Actay Wide', 'Bd', 14), 'Сменить за', sh(6), vg.material('gangs/mdi_star-four-points-circle'), sh(16), sh(6), vg.font('Actay Wide', 'Bd', 16), string.Comma(item.cost, ' '))
    buy:SetLerped({
        default = vg.color('FFFFFF', 3),
        hovered = vg.color('34AAFF')
    })
    buy:SetLerped({
        default = vg.color('FFFFFF', 50),
        hovered = vg.color('1E1E1E')
    }, 'info')
    buy:HandleAppearance(false)

    function buy:DoClick()
        net.Start('vg.gangs.shop.buy')
            net.WriteUInt(item.id, 5)
            net.WriteString(selected)
        net.SendToServer()

        frame:Close()
    end
end

