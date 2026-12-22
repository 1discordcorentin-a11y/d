-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/vgui/tabs/upgrades_cl.lua
local gangs = vg.addons.gangs
local config = gangs.config

local sh = vg.screenScale

local roundedBox = vg.roundedBox

local PANEL = {}

function PANEL:Init()
    self.scroll = self:Add('vg.scrollPanel')
    self.scroll:Dock(FILL)
    self.scroll:SetGap(sh(12))

    self:Populate()
end

function PANEL:OnRefresh()
    if not IsValid(self.scroll) then return end

    self:Populate()
end

function PANEL:Populate()
    self.scroll.canvas:Clear()

    local grid = self.scroll:Add('vg.grid')
    grid:Dock(TOP)
    grid:SetColumns(2)
    grid:SetSpace(sh(12), sh(12))

    local list = config.upgrades.list

    for i = 1, #list do
        local item = self:AddItem(grid, list[i])
        item:SetTall(sh(198))
    end
end

local function getStat(gang, upgrade)
    local id = upgrade.id
    local levels = upgrade.levels
    local max = levels[#levels].value
    local value = gang:GetUpgradeValue(id)

    if id == config.upgrades.MEMBERS then
        local base = config.getLimit(gang:GetLevel())

        return base + value, base + max
    end

    if id == config.upgrades.VAULT then
        local base = config.upgrades.baseMaxBalance

        return base + value, base + max
    end

    if id == config.upgrades.INCOME then
        return value, max
    end
end

function PANEL:AddItem(parent, upgrade)
    local gang = gangs.getMyGang()

    local level = gang:GetUpgradeLevel(upgrade.id)
    local maxed = level >= #upgrade.levels
    local nextLevel = upgrade.levels[level + 1]
    local accent = upgrade.color

    local item = parent:Add('Panel')
    item:Padding(sh(32), sh(28), sh(32), sh(32))
    function item:Paint(w, h)
        vg.mask(function()
            roundedBox(14, 0, 0, w, h, vg.color('FFFFFF', 3))
        end, function()
            vg.paint.startPanel(self)
                vg.drawCircle(0, h * 0.33, w * 0.42, h * 0.5, { vg.color(accent, 10), vg.color(accent, 0) })
            vg.paint.endPanel()
        end)
    end

    if maxed then
        item:SetAlpha(140)
    end

    local top = item:Add('Panel')
    top:Dock(TOP)
    top:SetTall(sh(74))

    local right = top:Add('Panel')
    right:Dock(RIGHT)

    local padding = sh(32)
    local levelFont = vg.font('Actay', 'Light', 16)
    local text = #upgrade.levels > 1 and level .. '/' .. #upgrade.levels .. ' уровень' or maxed and 'Куплено' or 'Не куплено'

    local up = right:Add('Panel')
    up:Dock(TOP)
    up:SetTall(sh(30))

    local levelPanel = up:Add('vg.panel')
    levelPanel:Dock(RIGHT)
    levelPanel:SetInfo(vg.color('FFFFFF', 50), levelFont, text)
    levelPanel:SetAlignment(1)
    levelPanel:SetPadding(padding)
    levelPanel:SizeToContentsX()
    function levelPanel:Paint(w, h)
        roundedBox(8, 0, 0, w, h, vg.color('D9D9D9', 4))
    end

    local width = vg.getTextSize(text, levelFont) + padding * 2
    local levelWidth = width

    local bottom = right:Add('Panel')
    bottom:Dock(BOTTOM)
    bottom:SetTall(sh(30))

    local value, max = getStat(gang, upgrade)
    if value then
        local statFont = vg.font('Actay Wide', 'Bd', 14)
        local text = string.Comma(value, ' ') .. ' из ' .. string.Comma(max, ' ')

        local stat = bottom:Add('vg.panel')
        stat:Dock(RIGHT)
        stat:SetInfo(vg.color(accent), statFont, text)
        stat:SetAlignment(1)
        stat:SetPadding(padding)
        stat:SizeToContentsX()
        function stat:Paint(w, h)
            roundedBox(8, 0, 0, w, h, vg.color(accent, 4))
        end

        width = math.max(width, vg.getTextSize(text, statFont) + padding * 2)
    end

    right:SetWide(width)

    local icon = top:Add('vg.icon')
    icon:Dock(LEFT)
    icon:SetWide(sh(66))
    icon:Margin(0, sh(4), sh(18), sh(4))
    icon:SetIcon(vg.material(upgrade.icon))
    icon:SetColor(vg.color(accent))

    local title = top:Add('vg.label')
    title:Dock(TOP)
    title:SetGap(sh(12))
    title:SetInfo(upgrade.title, vg.font('Actay Wide', 'Bd', 18))

    local info = top:Add('vg.scrollPanel')
    info:Dock(FILL)
    info:SetNoAnim(true)

    local font = vg.font('Actay', 'Light', 12)
    local lines = vg.wrap(font, upgrade.desc, sh(176) - (width - levelWidth))

    for i = 1, #lines do
        local line = info:Add('vg.label')
        line:Dock(TOP)
        line:SetInfo(lines[i], font)
        line:SetColor(vg.color('FFFFFF', 50))
    end

    local bottom = item:Add('Panel')
    bottom:Dock(BOTTOM)
    bottom:SetTall(sh(40))

    local buy = bottom:Add('vg.button')
    buy:Dock(LEFT)
    buy:SetRounded(8)
    buy:SetAlignment(vg.ALIGN_PANEL_CENTER)
    buy:SetPadding(sh(24))
    buy:SetInfo(vg.material('gangs/boxicons_cart-filled'), sh(16), sh(10), vg.font('Actay Wide', 'Bd', 14), maxed and 'Недоступно' or 'Купить')
    buy:SizeToContentsX()

    if maxed then
        buy:SetLerped({ default = vg.color('D9D9D9', 4), hovered = vg.color('D9D9D9', 4) })
        buy:SetLerped({ default = vg.color('FFFFFF', 50), hovered = vg.color('FFFFFF', 50) }, 'info')
        buy:HandleAppearance(false)

        return item
    end

    local allowed = gang:HasPermission(LocalPlayer():SteamID64(), 'upgrades')
    local fits = nextLevel.cost <= gang:GetMaxBalance()
    local canAfford = fits and gang:GetBalance() >= nextLevel.cost

    if not allowed or not fits then
        buy:ClearInfo()
        buy:SetInfo(vg.material('gangs/boxicons_cart-filled'), sh(16), sh(10), vg.font('Actay Wide', 'Bd', 14), allowed and 'Улучши казну' or 'Нет прав')
        buy:SizeToContentsX()
    end

    if allowed and canAfford then
        buy:SetLerped({ default = vg.color('FFFFFF'), hovered = vg.color('FFFFFF', 85) })
        buy:SetLerped({ default = vg.color('1E1E1E'), hovered = vg.color('1E1E1E') }, 'info')
    else
        buy:SetLerped({ default = vg.color('D9D9D9', 4), hovered = vg.color('D9D9D9', 6) })
        buy:SetLerped({ default = vg.color('FFFFFF', 50), hovered = vg.color('FFFFFF', 70) }, 'info')
    end

    buy:HandleAppearance(false)

    if allowed and canAfford then
        function buy:DoClick()
            net.Start('vg.gangs.upgrade.buy')
                net.WriteUInt(upgrade.id, 5)
            net.SendToServer()
        end
    end

    local price = bottom:Add('vg.panel')
    price:Dock(LEFT)
    price:Margin(sh(8))
    price:SetInfo(vg.color('CAFF81'), vg.material('gangs/wlsicon_amount-dollar-filled'), sh(16), sh(10), vg.font('Actay Wide', 'Bd', 16), string.Comma(nextLevel.cost, ' '))
    price:SetAlignment(1)
    price:SetPadding(sh(24))
    price:SizeToContents()
    function price:Paint(w, h)
        roundedBox(8, 0, 0, w, h, vg.color('CAFF81', 4))
    end

    return item
end

function PANEL:SetTabID(id)
    self.tabID = id
end

vgui.Register('vg.gangs.tab.upgrades', PANEL, 'Panel')

