-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/vgui/tabs/shop_cl.lua
local gangs = vg.addons.gangs
local config = gangs.config

local sh = vg.screenScale

local roundedBox = vg.roundedBox

local function getStatus(gang, data)
    local limit = data.limit
    if not limit then
        return data.label or 'Товар'
    end

    local sid = LocalPlayer():SteamID64()

    if limit.scope ~= 'player' then
        return gang:HasShopItem(data.id) and 'Куплено бандой' or 'Не куплено'
    end

    if limit.max then
        return 'Куплено ' .. gang:GetPurchaseCount(data.id, sid) .. ' из ' .. limit.max
    end

    if limit.cooldown then
        local left = gang:GetPurchaseTime(data.id, sid) + limit.cooldown - os.time()

        if left > 0 then
            return 'Через ' .. config.formatDuration(left)
        end
    end

    return 'Доступно'
end

local function deniedLabel(gang, data, sid)
    local limit = data.limit
    if not limit then
        return 'Недоступно'
    end

    if limit.scope ~= 'player' then
        return gang:HasShopItem(data.id) and 'Куплено' or 'Недоступно'
    end

    if limit.max and gang:GetPurchaseCount(data.id, sid) >= limit.max then
        return 'Куплено'
    end

    if limit.cooldown then
        local left = gang:GetPurchaseTime(data.id, sid) + limit.cooldown - os.time()

        if left > 0 then
            return 'Через ' .. config.formatDuration(left)
        end
    end

    return 'Недоступно'
end

local function setupDisabled(buy, text)
    buy:SetInfo(vg.font('Actay Wide', 'Bd', 14), text)
    buy:SetLerped({
        default = vg.color('D9D9D9', 4),
        hovered = vg.color('D9D9D9', 4)
    })
    buy:SetLerped({
        default = vg.color('FFFFFF', 50),
        hovered = vg.color('FFFFFF', 50)
    }, 'info')
    buy:HandleAppearance(false)
end

local function setupSkin(buy, gang, sid)
    local enabled = gang:IsSkinEnabled(sid)

    buy:SetInfo(vg.font('Actay Wide', 'Bd', 14), enabled and 'Снять скин' or 'Надеть скин')
    buy:SetLerped({
        default = vg.color('D9D9D9', 6),
        hovered = vg.color('34AAFF')
    })

    function buy:DoClick()
        net.Start('vg.gangs.setSkin')
            net.WriteBool(not enabled)
        net.SendToServer()
    end
end

local function setupBuy(buy, gang, data)
    local sid = LocalPlayer():SteamID64()
    local allowed = gang:CanBuyShopItem(data.id, sid)

    if not allowed then
        if data.id == config.shop.SKIN and gang:HasShopItem(data.id) then
            setupSkin(buy, gang, sid)

            return
        end

        setupDisabled(buy, deniedLabel(gang, data, sid))

        return
    end

    if not gang:HasPermission(sid, 'shop') then
        setupDisabled(buy, 'Нет прав')

        return
    end

    buy:SetInfo(vg.font('Actay Wide', 'Bd', 12), 'Купить за', sh(6), vg.material('gangs/mdi_star-four-points-circle'), sh(16), sh(6), vg.font('Actay Wide', 'Bd', 14), string.Comma(data.cost, ' '))
    buy:SetLerped({
        default = vg.color('D9D9D9', 6),
        hovered = vg.color('34AAFF')
    })

    function buy:DoClick()
        if data.id == config.shop.COLOR then
            gangs.openColor()

            return
        end

        net.Start('vg.gangs.shop.buy')
            net.WriteUInt(data.id, 5)
        net.SendToServer()
    end
end

local PANEL = {}

function PANEL:Init()
    self.left = self:Add('Panel')
    self.left:Dock(LEFT)
    self.left:SetWide(sh(280))
    self.left:SetGap(sh(14))
    self.left:Padding(sh(24))

    self.scroll = self:Add('vg.scrollPanel')
    self.scroll:Dock(FILL)

    self:Populate()
end

function PANEL:OnRefresh()
    if not IsValid(self.scroll) then return end

    self:Populate()
end

function PANEL:Populate()
    if not gangs.getMyGang() then return end

    self:AddFeatured()

    self.scroll.canvas:Clear()

    local grid = self.scroll:Add('vg.grid')
    grid:Dock(TOP)
    grid:SetColumns(2)
    grid:SetSpace(sh(14), sh(14))

    for i = 1, #config.shop.items do
        local data = config.shop.items[i]
        if data.id == config.shop.featured then continue end

        local item = self:AddItem(grid, data)
        item:SetTall(sh(212))
    end
end

function PANEL:AddFeatured()
    local panel = self.left
    panel:Clear()

    local data = config.shop.featured and config.getShopItem(config.shop.featured)
    local image = not (data and data.model) and vg.material('gangs/shop_top')

    function panel:Paint(w, h)
        vg.mask(function()
            roundedBox(14, 0, 0, w, h, vg.color('FFFFFF', 3))
        end, function()
            vg.paint.startPanel(self)
                vg.drawCircle(w * 0.08, 0, w * 0.95, h * 0.35, { vg.color('FF3939', 10), vg.color('FF3939', 0) })
            vg.paint.endPanel()

            if not image then return end

            surface.SetMaterial(image)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRectUV(sh(47), sh(103), sh(186), sh(367), 1, 0, 0, 1)
        end)
    end

    if not data then return end

    local top = panel:Add('Panel')
    top:Dock(TOP)
    top:SetTall(sh(45))

    local badge = top:Add('vg.panel')
    badge:Dock(TOP)
    badge:SetTall(sh(16))
    badge:SetInfo(vg.color('FF3939'), vg.material('gangs/solar_star-bold'), sh(16), sh(8), vg.color('FF3939'), vg.font('Actay Wide', 'Bd', 16), 'Топ продаж')

    local name = top:Add('vg.label')
    name:Dock(BOTTOM)
    name:SetInfo(data.title, vg.font('Actay Wide', 'Bd', 24))

    local buy = panel:Add('vg.button')
    buy:Dock(BOTTOM)
    buy:SetTall(sh(46))
    buy:SetAlignment(1)

    setupBuy(buy, gangs.getMyGang(), data)

    if not data.model then return end
    buy:SetBlur(true)

    local model = panel:Add('DModelPanel')
    -- model:Dock(FILL)
    model:SetMouseInputEnabled(false)
    model:SetModel(data.model)
    model:SetFOV(25)
    model:SetCamPos(Vector(75, 0, 50))
    model:SetLookAt(Vector(0, 0, 50))

    model:SetPos(sh(24), sh(69))
    model:SetSize(sh(232), sh(400))
    model:SetZPos(-10)
    model.Entity:ResetSequence('pose_standing_01')
    function model:LayoutEntity(ent)
        return
    end
end

function PANEL:AddItem(parent, data)
    local gang = gangs.getMyGang()

    local item = parent:Add('Panel')
    item:Padding(sh(26))
    function item:Paint(w, h)
        vg.mask(function()
            roundedBox(14, 0, 0, w, h, vg.color('FFFFFF', 3))
        end, function()
            vg.paint.startPanel(self)
                vg.drawCircle(w * 0.5, h, w * 0.75, h * 0.75, { vg.color('34AAFF', 8), vg.color('34AAFF', 0) })
            vg.paint.endPanel()
        end)
    end

    local head = item:Add('Panel')
    head:Dock(TOP)
    head:SetTall(sh(48))

    local icon = head:Add('vg.icon')
    icon:Dock(LEFT)
    icon:SetWide(sh(48))
    icon:SetGap(sh(12))
    icon:SetIcon(vg.material(data.icon))

    local info = head:Add('Panel')
    info:Dock(FILL)

    local label = info:Add('vg.label')
    label:Dock(TOP)
    label:SetInfo(getStatus(gang, data), vg.font('Actay', 'Light', 16))
    label:SetColor(vg.color('FFFFFF', 50))

    local name = info:Add('vg.label')
    name:Dock(BOTTOM)
    name:SetInfo(data.title, vg.font('Actay Wide', 'Bd', 20))

    local font = vg.font('Actay', 'Light', 12)
    local lines = vg.wrap(font, data.desc, sh(272))

    for i = 1, #lines do
        local line = item:Add('vg.label')
        line:Dock(TOP)
        line:SetInfo(lines[i], font)
        line:SetColor(vg.color('FFFFFF', 50))

        if i == 1 then
            line:Margin(0, sh(16))
        end
    end

    local buy = item:Add('vg.button')
    buy:Dock(BOTTOM)
    buy:SetTall(sh(46))
    buy:SetAlignment(1)
    buy:SetBlur(true)

    setupBuy(buy, gang, data)

    return item
end

function PANEL:SetTabID(id)
    self.tabID = id
end

vgui.Register('vg.gangs.tab.shop', PANEL, 'Panel')

