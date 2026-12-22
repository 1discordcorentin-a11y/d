-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/vgui/frame_cl.lua
local gangs = vg.addons.gangs

local sh = vg.screenScale

local buttons = {
    {
        id = 'main',
        name = 'Главная',
        icon = vg.material('gangs/material-symbols_home-rounded'),
        class = 'vg.gangs.tab.main'
    },
    {
        id = 'tasks',
        name = 'Задания',
        icon = vg.material('gangs/tdesign_task-1-filled'),
        class = 'vg.gangs.tab.tasks'
    },
    {
        id = 'territories',
        name = 'Территории',
        icon = vg.material('gangs/solar_map-bold-duotone'),
        class = 'vg.gangs.tab.territories'
    },
    {
        id = 'upgrades',
        name = 'Улучшения',
        icon = vg.material('gangs/mdi_arrow-up-bold'),
        class = 'vg.gangs.tab.upgrades'
    },
    {
        id = 'shop',
        name = 'Магазин',
        icon = vg.material('gangs/mdi_shop'),
        class = 'vg.gangs.tab.shop'
    },
    {
        id = 'logs',
        name = 'Логи',
        icon = vg.material('gangs/tabler_list'),
        class = 'vg.gangs.tab.logs'
    },
    {
        id = 'settings',
        icon = vg.material('gangs/material-symbols_settings-rounded'),
        class = 'vg.gangs.tab.settings',
        iconOnly = true
    },
}

local PANEL = {}

function PANEL:Init()
    self:Padding(sh(42))

    hook.Add('vg.gangs.refresh', self, function()
        local hasGang = LocalPlayer():InGang()
        if hasGang ~= self.hasGang then
            self:Rebuild()
        else
            self:UpdateHeader()

            if IsValid(self.currentTab) and self.currentTab.OnRefresh then
                self.currentTab:OnRefresh()
            end
        end
    end)

    self:Rebuild()
end

function PANEL:OnRemove()
    hook.Remove('vg.gangs.refresh', self)
end

function PANEL:Rebuild()
    self:Clear()

    self.hasGang = LocalPlayer():InGang()
    self.headerStats = {}
    self.tabs = {}
    self.currentTab = nil
    self.currentIndex = nil

    if self.hasGang then
        self:SetSize(sh(1040), sh(700))
        self:Center()

        self:AddHeader()
        self:AddNav()
        self:AddContent()
        self:SwitchTab(1)
    else
        self:SetSize(sh(680), sh(692))
        self:Center()

        self:AddGangList()
    end
end

function PANEL:AddHeader()
    local gang = gangs.getMyGang()

    local header = self:Add('Panel')
    header:Dock(TOP)
    header:SetTall(sh(40))
    header:SetGap(sh(22))

    local icon = header:Add('vg.icon')
    icon:Dock(LEFT)
    icon:SetWide(sh(30))
    icon:Margin(0, sh(5), sh(12), sh(5))
    icon:SetIcon(vg.material('gangs/heroicons_user-group-16-solid'))

    local title = header:Add('vg.label')
    title:Dock(LEFT)
    title:CenterVertical()

    local function updateTitle()
        title:SetInfo('Банда "' .. gangs.getMyGang():GetName() .. '"', vg.font('Actay Wide', 'Bd', 22))
    end

    updateTitle()

    self.headerStats[#self.headerStats + 1] = updateTitle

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

    function close:DoClick()
        gangs.close()
    end

    local exit = header:Add('vg.button')
    exit:Dock(RIGHT)
    exit:SetWide(sh(40))
    exit:Margin(sh(8), 0, sh(8))
    exit:SetRounded(sh(20))
    exit:SetAlignment(vg.ALIGN_PANEL_CENTER)
    exit:SetInfo(vg.material('gangs/solar_exit-bold'), sh(16))
    exit:SetLerped({
        default = vg.color('8F0000', 12),
        hovered = vg.color('8F0000', 20)
    })

    function exit:DoClick()
        local isOwner = gang:IsOwner(LocalPlayer():SteamID64())
        local title = isOwner and 'Распустить банду' or 'Покинуть банду'
        local desc = (isOwner and 'Банда будет удалена навсегда. ' or 'Вы уверены, что хотите покинуть банду? ') .. gangs.config.cooldownText()

        ui.BoolRequest(title, desc, function(b)
            if not b then return end

            net.Start(isOwner and 'vg.gangs.disband' or 'vg.gangs.leave')
            net.SendToServer()
        end)
    end

    self:AddHeaderStat(header, vg.material('gangs/mdi_star-four-points-circle'), 'Очки банды', function()
        local gang = gangs.getMyGang()

        return string.Comma(gang:GetPoints() or 0, ' ')
    end)

    self:AddHeaderStat(header, vg.material('gangs/lsicon_amount-dollar-filled'), 'Казна банды', function()
        local gang = gangs.getMyGang()

        return '$ ' .. string.Comma(gang:GetBalance() or 0, ' ')
    end, gang:HasPermission(LocalPlayer():SteamID64(), 'withdraw') and gangs.openWithdraw or nil)
end

function PANEL:AddHeaderStat(header, mat, info, callback, onPlus)
    local panel = header:Add('Panel')
    panel:Dock(RIGHT)
    panel:SetGap(sh(12))

    local stat = panel:Add('Panel')
    stat:Dock(RIGHT)
    stat:SetGap(sh(12))

    local w1 = vg.getTextSize(info, vg.font('Actay', 'Light', 12))

    local text1 = stat:Add('vg.label')
    text1:Dock(TOP)
    text1:SetInfo(info, vg.font('Actay', 'Light', 12))
    text1:SetColor(vg.color('FFFFFF', 50))
    text1:SetContentAlignment(6)

    local button = stat:Add('Panel')
    button:Dock(BOTTOM)

    local text2 = button:Add('vg.label')
    text2:Dock(RIGHT)
    text2:SetContentAlignment(6)

    local icon = button:Add('vg.icon')
    icon:Dock(RIGHT)
    icon:SetZPos(-1)
    icon:Margin(sh(5), sh(4), 0, sh(4))
    icon:SetWide(sh(16))
    icon:SetIcon(mat)

    local function update()
        local value = callback()
        local font = vg.font('Actay Wide', 'Bd', 16)

        text2:SetInfo(value, font)

        stat:SetWide(math.max(w1, vg.getTextSize(value, font) + sh(21)))
        panel:SetWide(stat:GetWide() + sh(16) + (onPlus and sh(33) or 0))
    end

    update()

    self.headerStats[#self.headerStats + 1] = update

    if not onPlus then return end

    local plus = panel:Add('vg.button')
    plus:Dock(RIGHT)
    plus:SetWide(sh(21))
    plus:Margin(sh(12), sh(8), 0, sh(8))
    plus:SetAlignment(vg.ALIGN_PANEL_CENTER)
    plus:SetInfo('-', sh(12))
    plus:SetLerped({
        default = vg.color('34AAFF', 8),
        hovered = vg.color('34AAFF', 16)
    })
    plus:SetLerped({
        default = vg.color('34AAFF'),
        hovered = vg.color('34AAFF')
    }, 'info')
    plus:HandleAppearance(false)

    function plus:DoClick()
        onPlus()
    end
end

function PANEL:UpdateHeader()
    for i = 1, #self.headerStats do
        self.headerStats[i]()
    end
end

function PANEL:AddNav()
    local nav = self:Add('Panel')
    nav:Dock(TOP)
    nav:SetTall(sh(48))
    nav:SetGap(sh(12))

    for index = 1, #buttons do
        local data = buttons[index]

        local button = nav:Add('vg.button')
        button:SetRounded(10)
        button:SetAlignment(vg.ALIGN_PANEL_CENTER)
        button:SetLerped({
            default = vg.color('FFFFFF', 3),
            hovered = vg.color('FFFFFF', 6),
            selected = vg.color('34AAFF')
        })

        if data.iconOnly then
            button:Dock(RIGHT)
            button:SetWide(sh(48))
            button:SetInfo(data.icon, sh(20))
        else
            button:Dock(LEFT)
            button:SetGap(sh(8))
            button:SetPadding(sh(28))
            button:SetInfo(data.icon, sh(20), vg.font('Actay Wide', 'Bd', 16), sh(10), data.name)
            button:SizeToContentsX()
        end

        button:SetLerped({
            default = vg.color('FFFFFF', 50),
            hovered = vg.color('FFFFFF', 80),
            selected = color_white
        }, 'info')

        button:HandleAppearance(false)

        local frame = self
        function button:DoClick()
            frame:SwitchTab(index)
        end

        self.tabs[index] = button
    end
end

function PANEL:AddContent()
    local content = self:Add('Panel')
    content:Dock(FILL)

    self.content = content
end

function PANEL:SwitchTab(index)
    if self.currentIndex == index then return end

    local data = buttons[index]
    if not data then return end

    if IsValid(self.currentTab) then
        self.currentTab:Remove()
    end

    for i, button in ipairs(self.tabs) do
        button:SetSelected(i == index)
    end

    local tab = self.content:Add(data.class)
    tab:Dock(FILL)
    tab:SetAlpha(0)
    tab:AlphaTo(255, 0.18)

    if tab.SetTabID then
        tab:SetTabID(data.id)
    end

    self.currentTab = tab
    self.currentIndex = index
end

function PANEL:AddGangList()
    local header = self:Add('Panel')
    header:Dock(TOP)
    header:SetTall(sh(40))

    local icon = header:Add('vg.icon')
    icon:Dock(LEFT)
    icon:SetWide(sh(30))
    icon:Margin(0, sh(5), sh(12), sh(5))
    icon:SetIcon(vg.material('gangs/heroicons_user-group-16-solid'))

    local title = header:Add('vg.label')
    title:Dock(LEFT)
    title:CenterVertical()
    title:SetInfo('Все банды', vg.font('Actay Wide', 'Bd', 22))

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
        gangs.close()
    end

    local bottom = self:Add('Panel')
    bottom:Dock(BOTTOM)
    bottom:SetTall(sh(88))

    local hint = bottom:Add('vg.label')
    hint:Dock(BOTTOM)
    hint:Margin(0, 0, 0, sh(16))
    hint:SetZPos(10)
    hint:SetInfo('Хочешь взять весь город своими руками? Тогда создай свою банду!', vg.font('Actay', 'Light', 14))
    hint:SetColor(vg.color('FFFFFF', 50))
    hint:SetContentAlignment(5)

    local create = bottom:Add('vg.button')
    create:Dock(BOTTOM)
    create:SetTall(sh(48))
    create:SetRounded(8)
    create:SetAlignment(vg.ALIGN_PANEL_CENTER)
    create:SetInfo(vg.material('gangs/ic_baseline-plus'), sh(12), sh(10), vg.font('Actay Wide', 'Bd', 14), 'Создать банду')
    create:SetLerped({
        default = vg.color('34AAFF', 10),
        hovered = vg.color('34AAFF')
    })
    create:SetLerped({
        default = vg.color('34AAFF'),
        hovered = vg.color('1E1E1E')
    }, 'info')
    create:HandleAppearance(false)

    function create:DoClick()
        gangs.openCreate()
    end

    local list = self:Add('vg.gangs.join')
    list:Dock(FILL)
    list:Margin(0, sh(18), 0, sh(18))
end

function PANEL:RunAnimation()
    local x, y = self:GetPos()

    self:SetAlpha(0)
    self:AlphaTo(255, 0.2)

    self:SetPos(x, y + sh(60))
    self:MoveTo(x, y, 0.25, 0, -1)
end

function PANEL:Close()
    local x, y = self:GetPos()

    self:MoveTo(x, y + sh(60), 0.2)
    self:AlphaTo(0, 0.2, 0, function(_, panel)
        panel:Remove()
    end)
end

function PANEL:OnKeyCodeReleased(key)
    if key == KEY_ESCAPE then
        self:Close()
        gui.HideGameUI()
    end
end

function PANEL:Paint(w, h)
    vg.drawBlur(26, 0, 0, w, h)

    local x, y = self:LocalToScreen(0, 0)
    vg.mask(function()
        vg.roundedBox(26, 0, 0, w, h, vg.color('202020', 60))
    end, function()
        vg.drawCircle(x + w, y, w * 0.7, h * 0.75, { vg.color('34AAFF', 6), vg.color('34AAFF', 0) })
    end)

    vg.drawOutline(26, 0, 0, w, h, vg.color('FFFFFF', 5), 1)
end

vgui.Register('vg.gangs.frame', PANEL, 'EditablePanel')

