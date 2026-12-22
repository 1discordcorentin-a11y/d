-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/vgui/create_cl.lua
local gangs = vg.addons.gangs
local config = gangs.config

local sh = vg.screenScale

local roundedBox = vg.roundedBox

function gangs.openCreate()
    if IsValid(gangs.frame) then
        gangs.frame:SetVisible(false)
    end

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
        if IsValid(gangs.frame) then
            gangs.frame:SetVisible(true)
        end

        self:AlphaTo(0, 0.2, 0, function(_, self)
            self:Remove()
        end)
    end

    local frame = mainFrame:Add('vg.frame')
    frame:SetSize(sh(506), sh(398))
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

    local icon = header:Add('vg.icon')
    icon:Dock(LEFT)
    icon:SetWide(sh(30))
    icon:Margin(0, sh(5), sh(12), sh(5))
    icon:SetIcon(vg.material('gangs/heroicons_user-group-16-solid'))

    local title = header:Add('vg.label')
    title:Dock(LEFT)
    title:CenterVertical()
    title:SetInfo('Создание банды', vg.font('Actay Wide', 'Bd', 22))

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
    local lines = vg.wrap(font, 'Придумай название своей банды. Цвет можно сменить позже в магазине банды.', sh(430))

    for i = 1, #lines do
        local line = frame:Add('vg.label')
        line:Dock(TOP)
        line:SetInfo(lines[i], font)
        line:SetColor(vg.color('FFFFFF', 50))

        if i == #lines then
            line:SetGap(sh(18))
        end
    end

    local label = frame:Add('vg.label')
    label:Dock(TOP)
    label:SetGap(sh(12))
    label:SetInfo('Название банды (от ' .. config.minNameLen .. ' до ' .. config.maxNameLen .. ' символов)', font)
    label:SetColor(vg.color('FFFFFF', 50))

    local panel = frame:Add('Panel')
    panel:Dock(TOP)
    panel:SetTall(sh(52))
    panel:SetGap(sh(16))
    panel:Padding(sh(20), sh(16), sh(20), sh(16))
    function panel:Paint(w, h)
        roundedBox(8, 0, 0, w, h, vg.color('FFFFFF', 3))
    end

    local counterFont = vg.font('Actay', 'Light', 14)

    local counter = panel:Add('vg.label')
    counter:Dock(RIGHT)
    counter:SetContentAlignment(6)
    counter:SetInfo('0 / ' .. config.maxNameLen .. ' симв.', counterFont)
    counter:SetColor(vg.color('FFFFFF', 60))

    local name = panel:Add('vg.textEntry')
    name:Dock(FILL)
    name:SetInfo('Крутые парни', vg.font('Actay Wide', 'Bd', 16), 0, color_white)
    function name:Paint() end

    function name.textEntry:AllowInput()
        local ok, len = pcall(vg.utf8.len, self:GetValue())

        return ok and len >= config.maxNameLen
    end

    function name.textEntry:OnChange()
        local ok, len = pcall(vg.utf8.len, self:GetValue())

        counter:SetInfo((ok and len or 0) .. ' / ' .. config.maxNameLen .. ' симв.', counterFont)
    end

    local cost = frame:Add('Panel')
    cost:Dock(TOP)
    cost:SetTall(sh(41))
    cost:SetGap(sh(16))

    local info = cost:Add('vg.label')
    info:Dock(TOP)
    info:SetInfo('Стоимость создания', font)
    info:SetColor(vg.color('FFFFFF', 50))

    local price = cost:Add('vg.label')
    price:Dock(BOTTOM)
    price:SetInfo('$ ' .. string.Comma(config.price, ' '), vg.font('Actay Wide', 'Bd', 20))

    local create = frame:Add('vg.button')
    create:Dock(TOP)
    create:SetTall(sh(56))
    create:SetRounded(8)
    create:SetAlignment(vg.ALIGN_PANEL_CENTER)
    create:SetInfo(vg.font('Actay Wide', 'Bd', 16), 'Создать банду')
    create:SetLerped({
        default = vg.color('FFFFFF', 3),
        hovered = vg.color('34AAFF')
    })
    create:SetLerped({
        default = vg.color('FFFFFF', 50),
        hovered = vg.color('1E1E1E')
    }, 'info')
    create:HandleAppearance(false)

    function create:DoClick()
        net.Start('vg.gangs.create')
            net.WriteString(name:GetValue())
        net.SendToServer()

        frame:Close()
    end
end
