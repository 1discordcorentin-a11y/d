-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/vgui/request_cl.lua
local gangs = vg.addons.gangs

local sh = vg.screenScale

function gangs.request(title, desc, callback)
    local mainFrame = vgui.Create('EditablePanel')
    mainFrame:SetSize(ScrW(), ScrH())
    mainFrame:SetAlpha(0)
    mainFrame:AlphaTo(255, 0.2)
    mainFrame:MakePopup()

    function mainFrame:Paint(w, h)
        vg.roundedBox(0, 0, 0, w, h, vg.color('000000', 30))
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
    frame:SetSize(sh(440), sh(236))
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

    local header = frame:Add('vg.label')
    header:Dock(TOP)
    header:SetInfo(title, vg.font('Actay Wide', 'Bd', 22))
    header:SetGap(sh(14))

    local font = vg.font('Actay', 'Light', 14)
    local lines = vg.wrap(font, desc, sh(384))

    for i = 1, #lines do
        local label = frame:Add('vg.label')
        label:Dock(TOP)
        label:SetInfo(lines[i], font)
        label:SetColor(vg.color('FFFFFF', 50))
    end

    local buttons = frame:Add('Panel')
    buttons:Dock(BOTTOM)
    buttons:SetTall(sh(48))

    local confirm = buttons:Add('vg.button')
    confirm:Dock(RIGHT)
    confirm:SetWide(sh(180))
    confirm:SetRounded(8)
    confirm:SetAlignment(vg.ALIGN_PANEL_CENTER)
    confirm:SetInfo(vg.font('Actay Wide', 'Bd', 14), 'Подтвердить')
    confirm:SetLerped({
        default = vg.color('34AAFF', 10),
        hovered = vg.color('34AAFF')
    })
    confirm:SetLerped({
        default = vg.color('34AAFF'),
        hovered = vg.color('1E1E1E')
    }, 'info')
    confirm:HandleAppearance(false)

    function confirm:DoClick()
        frame:Close()

        if callback then
            callback()
        end
    end

    local cancel = buttons:Add('vg.button')
    cancel:Dock(RIGHT)
    cancel:SetWide(sh(160))
    cancel:Margin(0, 0, sh(8))
    cancel:SetRounded(8)
    cancel:SetAlignment(vg.ALIGN_PANEL_CENTER)
    cancel:SetInfo(vg.font('Actay Wide', 'Bd', 14), 'Отклонить')
    cancel:SetLerped({
        default = vg.color('FFFFFF', 3),
        hovered = vg.color('FFFFFF', 6)
    })
    cancel:SetLerped({
        default = vg.color('FFFFFF', 40),
        hovered = vg.color('FFFFFF')
    }, 'info')
    cancel:HandleAppearance(false)

    function cancel:DoClick()
        frame:Close()
    end
end

