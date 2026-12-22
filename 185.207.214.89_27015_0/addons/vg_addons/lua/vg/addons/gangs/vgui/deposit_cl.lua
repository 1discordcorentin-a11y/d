-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/vgui/deposit_cl.lua
local gangs = vg.addons.gangs

local sh = vg.screenScale

local roundedBox = vg.roundedBox

function gangs.openWithdraw()
    local gang = gangs.getMyGang()
    if not gang or not gang:HasPermission(LocalPlayer():SteamID64(), 'withdraw') then return end

    local mainFrame = vgui.Create('EditablePanel')
    mainFrame:SetSize(ScrW(), ScrH())
    mainFrame:SetAlpha(0)
    mainFrame:AlphaTo(255, 0.2)
    mainFrame:MakePopup()

    function mainFrame:Paint(w, h)
        roundedBox(0, 0, 0, w, h, vg.color('000000', 30))
    end

    function mainFrame:Think()
        self:MoveToFront()
    end

    function mainFrame:OnKeyCodeReleased(key)
        if key == KEY_ESCAPE then
            self:Close()
        end
    end

    function mainFrame:Close()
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
    title:CenterVertical()
    title:SetInfo('Казна банды', vg.font('Actay Wide', 'Bd', 22))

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
    local lines = vg.wrap(font, 'Введи сумму, чтобы снять деньги из казны банды.', sh(430))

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
    panel:SetTall(sh(62))
    panel:Padding(sh(20), sh(10), sh(20), sh(12))
    function panel:Paint(w, h)
        roundedBox(8, 0, 0, w, h, vg.color('FFFFFF', 3))
    end

    local balance = panel:Add('vg.label')
    balance:Dock(RIGHT)
    balance:SetContentAlignment(6)
    balance:SetInfo('В казне: $ ' .. string.Comma(gang:GetBalance() or 0, ' '), vg.font('Actay', 'Light', 14))
    balance:SetColor(vg.color('FFFFFF', 60))

    local info = panel:Add('vg.label')
    info:Dock(TOP)
    info:Margin(3)
    info:SetInfo('Сумма', vg.font('Actay', 'Light', 12))
    info:SetColor(vg.color('FFFFFF', 50))

    local amount = panel:Add('vg.textEntry')
    amount:Dock(FILL)
    amount:SetInfo('0', vg.font('Actay Wide', 'Bd', 16), 0, color_white)
    function amount:Paint() end

    amount.textEntry:SetNumeric(true)

    local buttons = frame:Add('Panel')
    buttons:Dock(BOTTOM)
    buttons:SetTall(sh(56))

    local withdraw = buttons:Add('vg.button')
    withdraw:Dock(FILL)
    withdraw:SetRounded(8)
    withdraw:SetAlignment(vg.ALIGN_PANEL_CENTER)
    withdraw:SetInfo(vg.font('Actay Wide', 'Bd', 16), 'Снять из казны')
    withdraw:SetLerped({
        default = vg.color('FFFFFF', 3),
        hovered = vg.color('34AAFF')
    })
    withdraw:SetLerped({
        default = vg.color('FFFFFF', 50),
        hovered = vg.color('1E1E1E')
    }, 'info')
    withdraw:HandleAppearance(false)

    function withdraw:DoClick()
        local value = math.floor(tonumber(amount:GetValue()) or 0)
        if value <= 0 then return end

        net.Start('vg.gangs.withdraw')
        net.WriteUInt(math.min(value, 2 ^ 30 - 1), 30)
        net.SendToServer()

        frame:Close()
    end
end

function gangs.openDescription()
    local gang = gangs.getMyGang()
    if not gang then return end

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
        self:AlphaTo(0, 0.2, 0, function(_, self)
            self:Remove()
        end)
    end

    local frame = mainFrame:Add('vg.frame')
    frame:SetSize(sh(500), sh(360))
    frame:SetRounded(14)
    frame:SetBlur(true)
    frame:SetOutlineWidth(1)
    frame:SetColors({
        default = vg.color('202020', 94),
        circle = { vg.color('34AAFF', 18), vg.color('202020', 0) },
        outline = vg.color('FFFFFF', 6)
    })
    frame:RunAnimation()
    frame:Padding(sh(28))

    function frame:Close()
        mainFrame:Close()
        self:MoveTo(self:GetX(), ScrH(), 0.2)
        self:AlphaTo(0, 0.2)
    end

    local title = frame:Add('vg.label')
    title:Dock(TOP)
    title:SetInfo('Изменить описание', vg.font('Actay Wide', 'Bd', 22))
    title:SetGap(sh(16))

    local holder = frame:Add('Panel')
    holder:Dock(FILL)
    holder:Padding(sh(16))
    function holder:Paint(w, h)
        roundedBox(8, 0, 0, w, h, vg.color('FFFFFF', 3))
    end

    local entry = holder:Add('vg.textEntry')
    entry:Dock(FILL)
    entry:SetInfo(gang:GetDescription() or '', vg.font('Actay', 'Light', 14), 0, color_white)
    function entry:Paint() end

    entry.textEntry:SetMultiline(true)
    entry.textEntry:SetVerticalScrollbarEnabled(true)

    local save = frame:Add('vg.button')
    save:Dock(BOTTOM)
    save:SetTall(sh(48))
    save:SetGap(sh(16))
    save:SetRounded(8)
    save:SetAlignment(vg.ALIGN_PANEL_CENTER)
    save:SetInfo(vg.font('Actay Wide', 'Bd', 14), 'Сохранить')
    save:SetLerped({
        default = vg.color('34AAFF', 10),
        hovered = vg.color('34AAFF')
    })
    save:SetLerped({
        default = vg.color('34AAFF'),
        hovered = vg.color('1E1E1E')
    }, 'info')
    save:HandleAppearance(false)

    function save:DoClick()
        net.Start('vg.gangs.setDescription')
        net.WriteString(vg.utf8.sub(entry:GetValue(), 1, 512))
        net.SendToServer()

        frame:Close()
    end
end

