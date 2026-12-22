-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/f4/accessories_cl.lua
if not GAMEMODE then return end

local a = vg.accessories
local gold, ink = vg.color('FAC567'), vg.color('25221F')
local muted, green = vg.color('BCB8B2'), vg.color('A3E1B4')
local saleRed = vg.color('B91C1C')
local gradient = Material('vgui/gradient-d')
local categories = {
    {'all', 'Все'}, {'hats', 'Головные уборы'}, {'masks', 'Маски'}, {'glasses', 'Очки'},
    {'neck', 'На шею'}, {'spine', 'На спину'}, {'pets', 'Питомцы'}
}
local function size(n) return math.max(math.Round(n * 0.78), vg.screenScale(n)) end
local function font(n, weight)
    local scale = math.max(0.1, vg.screenScale(100) / 100)
    return vg.font('Montserrat', weight or 'Bold', math.max(n, math.ceil((n - 1) / scale)))
end
local function price(item, amount)
    amount = amount or item.price
    return item.isDonate and (string.Comma(amount, ' ') .. ' ₽') or rp.FormatMoney(amount)
end

local function owns(ply, item)
    if item.legacy then return a.legacy.owned(ply, item) end
    return a.hasItem(ply, item.id)
end

local function wearing(ply, item)
    if item.legacy then return a.legacy.equipped(ply, item) end
    return a.isEquipped(ply, item.id)
end

local function label(parent, value, points, color)
    local p = parent:Add('DLabel')
    p:SetText(value)
    p:SetTextColor(color or color_white)
    p:SetFont(font(points))
    p:SetContentAlignment(4)
    return p
end

local function drawDiscount(x, y)
    local w, h = size(46), size(18)
    draw.RoundedBox(4, x, y, w, h, saleRed)
    draw.SimpleText('-50%', font(12), x + w / 2, y + h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function comparisonPrice(parent, withBadge)
    local p = parent:Add('Panel')
    p:SetMouseInputEnabled(false)
    local typeface = font(12)
    function p:Paint(w, h)
        if not self.Amount then return end
        local y = math.floor(h / 2)
        local tw = draw.SimpleText(self.Amount, typeface, 0, y, muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(muted)
        surface.DrawRect(0, y, tw, 1)
        if withBadge then drawDiscount(tw + size(8), math.floor((h - size(18)) / 2)) end
    end
    return p
end

local function button(parent, text, click)
    local p = parent:Add('DButton')
    p:SetText(text)
    p:SetFont(font(14))
    p:SetTextColor(color_white)
    p:SetCursor('hand')
    p.DoClick = click
    function p:Paint(w, h)
        local active = self.Accent or self.Selected
        local disabled = not self:IsEnabled()
        self.Hover = Lerp(math.min(1, RealFrameTime() * 14), self.Hover or 0, self:IsHovered() and 1 or 0)
        local bg = self.Accent and (disabled and muted or gold) or active and vg.color('FAC567', 18) or vg.color('FFFFFF', disabled and 2 or 6)
        draw.RoundedBox(5, 0, 0, w, h, bg)
        if not disabled and self.Hover > 0.01 then
            draw.RoundedBox(5, 0, 0, w, h, ColorAlpha(color_white, self.Hover * (self:IsDown() and 35 or 19)))
        end
        if self.CategoryTab and self.Selected then
            draw.RoundedBox(1, size(8), h - 2, w - size(16), 2, gold)
        end
        self:SetTextColor(self.Accent and ink or disabled and muted or active and gold or color_white)
        return false
    end
    return p
end

local function dock(p, where, width, gap)
    p:Dock(where)
    p:SetWide(size(width))
    if where == LEFT then p:DockMargin(0, 0, size(gap or 6), 0)
    else p:DockMargin(size(gap or 6), 0, 0, 0) end
    return p
end

local function thumbnail(parent, item)
    if not file.Exists(item.model, 'GAME') then
        local missing = label(parent, 'Нет модели', 13, muted)
        missing:SetContentAlignment(5)
        return missing
    end
    local view = parent:Add('DModelPanel')
    view:SetMouseInputEnabled(false)
    view:SetKeyboardInputEnabled(false)
    view:SetModel(item.model)
    view.LayoutEntity = function() end
    local ent = view:GetEntity()
    if not IsValid(ent) then return view end
    ent:SetAngles(angle_zero)
    a.applyAppearance(ent, item)
    view:SetColor(item.color or color_white)
    view:SetAmbientLight(Color(155, 155, 155))
    view:SetDirectionalLight(BOX_FRONT, Color(225, 218, 206))
    local mins, maxs = a.getSequenceBounds(ent)
    if not mins then mins, maxs = ent:GetRenderBounds() end
    local center = (mins + maxs) * 0.5
    local dir = Vector(item.category == 'spine' and -1 or 1, -0.46, 0.26):GetNormalized()
    local angle = (-dir):Angle()
    local right, up = angle:Right(), angle:Up()
    local distance = 6
    for _, x in ipairs({mins.x, maxs.x}) do
        for _, y in ipairs({mins.y, maxs.y}) do
            for _, z in ipairs({mins.z, maxs.z}) do
                local corner = Vector(x, y, z) - center
                local spread = math.max(math.abs(corner:Dot(right)), math.abs(corner:Dot(up)))
                distance = math.max(distance, corner:Dot(dir) + math.max(5.1, spread / 0.24))
            end
        end
    end
    view:SetFOV(34)
    view:SetLookAt(center)
    view:SetCamPos(center + dir * distance)
    return view
end

local PANEL = {}

function PANEL:Init()
    self.Mode, self.Page = 'catalog', 1
    self.Bar = self:Add('Panel')
    self.Bar:Dock(TOP)
    self.Bar:SetTall(size(36))
    self.Bar:DockMargin(0, 0, 0, size(10))
    self:DockPadding(size(10), size(8), size(10), size(8))
    self.CategoryTabs, self.Modes = {}, {}
    for _, opt in ipairs(categories) do
        local key = opt[1]
        self.CategoryTabs[key] = button(self.Bar, opt[2], function()
            self.Category = key ~= 'all' and key or nil
            self:SetMode(self.Mode == 'admin' and 'catalog' or self.Mode)
        end)
        self.CategoryTabs[key].CategoryTab = true
    end
    self.Modes.owned = button(self.Bar, 'Мои вещи', function()
        self:SetMode(self.Mode == 'owned' and 'catalog' or 'owned')
    end)
    self.Bar.PerformLayout = function(_, w) self:LayoutTabs(w) end
    self:UpdateStaffAccess()
    self.Body = self:Add('Panel')
    self.Body:Dock(FILL)
    self.Body.PerformLayout = function(_, w)
        if IsValid(self.Studio) then self.Studio:SetWide(math.floor(w * 0.38)) end
    end
    hook.Add('VGAccessoriesChanged', self, self.StateChanged)
    hook.Add('VGAccessoriesResult', self, self.ActionResult)
    self:SetMode('catalog')
end

function PANEL:UpdateStaffAccess()
    local allowed = a.canManage(LocalPlayer())
    if allowed == IsValid(self.Modes.admin) then return end
    if allowed then
        self.Modes.admin = button(self.Bar, 'Управление', function() self:SetMode('admin') end)
    else
        self.Modes.admin:Remove()
        self.Modes.admin = nil
        if self.Mode == 'admin' then self:SetMode('catalog') end
    end
    self.Bar:InvalidateLayout()
end

function PANEL:LayoutTabs(w)
    local gap, row = size(5), size(36)
    local right = w
    local function width(tab)
        surface.SetFont(tab:GetFont())
        local tw = surface.GetTextSize(tab:GetText())
        return tw + size(22)
    end
    for _, key in ipairs({'admin', 'owned'}) do
        local tab = self.Modes[key]
        if IsValid(tab) then
            local tw = width(tab)
            right = right - tw
            tab:SetPos(right, 0)
            tab:SetSize(tw, row)
            right = right - gap
        end
    end
    local x, y = 0, 0
    for _, opt in ipairs(categories) do
        local tab = self.CategoryTabs[opt[1]]
        local tw = width(tab)
        if x + tw > (y == 0 and right or w) then x, y = 0, y + row + gap end
        tab:SetPos(x, y)
        tab:SetSize(tw, row)
        x = x + tw + gap
    end
    self.Bar:SetTall(y + row)
end

function PANEL:SetMode(mode)
    if mode == 'admin' and not a.canManage(LocalPlayer()) then return end
    self.Mode, self.Page, self.Confirm, self.Fitting = mode, 1, nil, nil
    for k, p in pairs(self.Modes) do p.Selected = k == mode end
    for key, p in pairs(self.CategoryTabs) do p.Selected = mode ~= 'admin' and key == (self.Category or 'all') end
    if mode ~= 'admin' and IsValid(self.Grid) then
        self.Item = nil
        self.Search:SetValue('')
        self:RefreshList()
        return
    end
    self.Body:Clear()
    self.Grid, self.Action, self.Studio, self.Item = nil, nil, nil, nil
    if mode == 'admin' then
        a.openAdmin(self.Body)
        return
    end
    self.Per, self.Cards = nil, {}
    if not a.ready then a.refresh() end
    self:BuildStudio()
    self:BuildCollection()
    self:RefreshList()
end

function PANEL:BuildStudio()
    local studio = self.Body:Add('Panel')
    self.Studio = studio
    studio:Dock(LEFT)
    studio:SetWide(math.floor(self.Body:GetWide() * 0.38))
    studio:DockMargin(0, 0, size(10), 0)
    studio:DockPadding(size(12), size(11), size(12), size(12))
    function studio:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, vg.color('302C29'))
        surface.SetMaterial(gradient)
        surface.SetDrawColor(20, 18, 18, 205)
        surface.DrawTexturedRect(1, 1, w - 2, h - 2)
    end
    self.StudioTitle = label(studio, 'Ваш образ', 18)
    self.StudioTitle:Dock(TOP)
    self.StudioTitle:SetTall(size(25))
    self.Actions = studio:Add('Panel')
    self.Actions:Dock(BOTTOM)
    self.Actions:SetTall(size(36))
    self.Action = button(self.Actions, '', function() self:PrimaryAction() end)
    self.Action.Accent = true
    self.Secondary = dock(button(self.Actions, '', function() self:SecondaryAction() end), RIGHT, 88)
    self.Action:Dock(FILL)
    self.Comparison = comparisonPrice(studio, true)
    self.Comparison:Dock(BOTTOM)
    self.Comparison:SetTall(size(24))
    self.Comparison:Hide()
    self.Detail = label(studio, '', 20)
    self.Detail:Dock(BOTTOM)
    self.Detail:SetTall(size(33))
    self.Meta = label(studio, '', 13, muted)
    self.Meta:Dock(BOTTOM)
    self.Meta:SetTall(size(21))
    local controls = studio:Add('Panel')
    controls:Dock(BOTTOM)
    controls:SetTall(size(29))
    controls:DockMargin(0, 0, 0, size(10))
    self.TurnLeft = dock(button(controls, '‹', function() self.Model.TargetYaw = self.Model.TargetYaw - 45 end), LEFT, 34)
    self.TurnLeft:SetTooltip('Повернуть влево')
    self.TurnRight = dock(button(controls, '›', function() self.Model.TargetYaw = self.Model.TargetYaw + 45 end), RIGHT, 34)
    self.TurnRight:SetTooltip('Повернуть вправо')
    self.Zoom = button(controls, 'Крупный план', function()
        self.Model.CloseUp = not self.Model.CloseUp
        self.Model.ZoomScale = 1
        self.Zoom:SetText(self.Model.CloseUp and 'В полный рост' or 'Крупный план')
    end)
    self.Zoom:Dock(FILL)
    self.Model = studio:Add('vg.f4.wardrobepreview')
    self.Model:Dock(FILL)
end

function PANEL:BuildCollection()
    self.Collection = self.Body:Add('Panel')
    self.Collection:Dock(FILL)
    self.Filters = self.Collection:Add('Panel')
    self.Filters:Dock(TOP)
    self.Filters:SetTall(size(36))
    self.Filters:DockMargin(0, 0, 0, size(8))
    self.Search = self.Filters:Add('DTextEntry')
    self.Search:Dock(FILL)
    self.Search:SetFont(font(14, 'Medium'))
    self.Search:SetTextColor(color_white)
    self.Search:SetPlaceholderText('Поиск по названию')
    self.Search.Paint = function(entry, w, h)
        draw.RoundedBox(5, 0, 0, w, h, vg.color('FFFFFF', 7))
        if entry:HasFocus() then vg.drawOutline(5, 0, 0, w, h, gold, 1) end
        if entry:GetValue() == '' and not entry:HasFocus() then
            draw.SimpleText(entry:GetPlaceholderText(), entry:GetFont(), size(9), h / 2, muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
            entry:DrawTextEntryText(color_white, gold, color_white)
        end
    end
    self.Search:SetUpdateOnType(true)
    self.Search.OnValueChange = function()
        self.Page = 1
        self:RefreshList()
    end
    self.Pager = self.Collection:Add('Panel')
    self.Pager:Dock(BOTTOM)
    self.Pager:SetTall(size(32))
    self.Pager:DockMargin(0, size(7), 0, 0)
    self.Next = dock(button(self.Pager, '›', function() self:GoToPage(self.Page + 1) end), RIGHT, 36)
    self.Next:SetTooltip('Следующая страница')
    self.Prev = dock(button(self.Pager, '‹', function() self:GoToPage(self.Page - 1) end), RIGHT, 36)
    self.Prev:SetTooltip('Предыдущая страница')
    self.Count = label(self.Pager, '', 13, muted)
    self.Count:Dock(FILL)
    self.Grid = self.Collection:Add('Panel')
    self.Grid:Dock(FILL)
    self.Grid.OnSizeChanged = function() self:LayoutCards() end
    self.Grid.OnMouseWheeled = function(_, delta)
        self:GoToPage(self.Page - math.Clamp(delta, -1, 1))
        return true
    end
    self.Empty = label(self.Grid, '', 16, muted)
    self.Empty:Dock(FILL)
    self.Empty:SetContentAlignment(5)
    self.Retry = button(self.Grid, 'Повторить загрузку', function()
        a.refresh()
        self:RefreshList()
    end)
    self.Retry:SetSize(size(188), size(34))
    self.Retry:Hide()
end

function PANEL:RefreshList()
    if not IsValid(self.Grid) then return end
    local text = vg.utf8.lower(string.Trim(self.Search:GetValue()))
    local items = {}
    local selected, ply = nil, LocalPlayer()
    for _, source in ipairs({a.getStored(), a.legacy and a.legacy.list()}) do
        for _, item in pairs(source) do
            if (not self.Category or item.category == self.Category)
                and (self.Mode == 'owned' or not a.isClassicScarfCopy(item))
                and (self.Mode ~= 'owned' or owns(ply, item))
                and (text == '' or string.find(vg.utf8.lower(item.name), text, 1, true)
                    or item.collection and string.find(vg.utf8.lower(item.collection), text, 1, true)) then
                items[#items + 1] = item
                if self.Item and self.Item.id == item.id and self.Item.legacy == item.legacy then selected = item end
            end
        end
    end
    table.sort(items, function(x, y)
        if x.rarity ~= y.rarity then return x.rarity > y.rarity end
        if x.name ~= y.name then return x.name < y.name end
        return x.id < y.id
    end)
    self.Items = items
    if not selected then
        self:SelectItem(items[1])
    else
        self.Item = selected
        if self.Model.Item then self.Model.Item = selected end
        self:UpdateActions()
    end
    self:LayoutCards(true)
end

function PANEL:GoToPage(page)
    page = math.Clamp(page, 1, self.Pages or 1)
    if self.Page == page then return end
    self.Page = page
    self:LayoutCards(true)
end

function PANEL:LayoutCards(force)
    if not self.Items or not IsValid(self.Grid) or not IsValid(self.Retry) then return end
    local w, h = self.Grid:GetSize()
    if w < 30 or h < 30 then return end
    local gap = size(7)
    local cols = math.Clamp(math.floor((w + gap) / size(159)), 1, 6)
    local rows = math.Clamp(math.floor((h + gap) / size(158)), 1, 5)
    local per = cols * rows
    self.Pages = math.max(1, math.ceil(#self.Items / per))
    self.Page = math.Clamp(self.Page, 1, self.Pages)
    if force or self.Per ~= per then
        for _, p in ipairs(self.Cards) do p:Remove() end
        self.Cards = {}
        for i = (self.Page - 1) * per + 1, math.min(self.Page * per, #self.Items) do
            self.Cards[#self.Cards + 1] = self:MakeCard(self.Items[i])
        end
        self.Per = per
    end
    self.Prev:SetEnabled(self.Page > 1)
    self.Next:SetEnabled(self.Page < self.Pages)
    self.Count:SetText(('Предметов: %d     ·     %d / %d'):format(#self.Items, self.Page, self.Pages))
    self.Empty:SetVisible(#self.Items == 0)
    self.Empty:SetText(a.syncFailed and 'Гардероб не ответил' or not a.ready and 'Загрузка гардероба…' or self.Mode == 'owned' and not self.Category and self.Search:GetValue() == '' and 'Здесь появятся ваши покупки' or 'Ничего не найдено')
    self.Retry:SetVisible(#self.Items == 0 and a.syncFailed == true and not a.ready)
    self.Retry:SetPos((w - self.Retry:GetWide()) * 0.5, h * 0.5 + size(18))
    local cw, ch = math.floor((w - gap * (cols - 1)) / cols), math.floor((h - gap * (rows - 1)) / rows)
    for i, p in ipairs(self.Cards) do
        p:SetPos(((i - 1) % cols) * (cw + gap), math.floor((i - 1) / cols) * (ch + gap))
        p:SetSize(cw, ch)
    end
end

function PANEL:MakeCard(item)
    local p = self.Grid:Add('DButton')
    p:SetText('')
    p:SetCursor('hand')
    p:SetTooltip(item.collection and item.name .. '\n' .. item.collection or item.name)
    local tier = a.rarities[item.rarity]
    local owned, equipped = owns(LocalPlayer(), item), wearing(LocalPlayer(), item)
    local name = label(p, item.name, 14)
    local discounted = not owned and item.price > 0
    local cost = label(p, equipped and 'Надето' or owned and 'В гардеробе' or price(item), discounted and 14 or 12, owned and green or discounted and gold or muted)
    local comparison
    if discounted then
        comparison = comparisonPrice(p)
        comparison.Amount = price(item, item.price * 2)
        p.PaintOver = function(_, w) drawDiscount(w - size(9) - size(46), size(6)) end
    end
    local icon = thumbnail(p, item)
    p:SetAlpha(80)
    p:AlphaTo(255, 0.14, (#self.Cards % 4) * 0.018)
    p.PerformLayout = function(_, w, h)
        local inset, row = size(9), size(20)
        local comparisonHeight = comparison and size(16) or 0
        local footer = row * 2 + comparisonHeight
        local dim = math.max(4, math.min(w - inset * 2, h - footer - inset))
        icon:SetSize(dim, dim)
        icon:SetPos((w - dim) / 2, math.max(2, (h - footer - dim) / 2))
        name:SetPos(inset, h - footer - 3)
        name:SetSize(w - inset * 2, row)
        if comparison then
            comparison:SetPos(inset, h - row - comparisonHeight - 3)
            comparison:SetSize(w - inset * 2, comparisonHeight)
        end
        cost:SetPos(inset, h - row - 4)
        cost:SetSize(w - inset * 2, row)
    end
    p.Paint = function(card, w, h)
        local selected = self.Item and self.Item.id == item.id and self.Item.legacy == item.legacy
        card.Hover = Lerp(math.min(1, RealFrameTime() * 14), card.Hover or 0, (card:IsHovered() or selected) and 1 or 0)
        draw.RoundedBox(6, 0, 0, w, h, selected and gold or vg.color('47433F'))
        draw.RoundedBox(5, 1, 1, w - 2, h - 2, selected and vg.color('433A2C') or vg.color('302E2C'))
        if card.Hover > 0.01 then draw.RoundedBox(5, 1, 1, w - 2, h - 2, ColorAlpha(gold, 12 * card.Hover)) end
        draw.RoundedBox(2, size(9), size(8), size(20), 3, tier.color)
    end
    p.DoClick = function() self:SelectItem(item) end
    return p
end

function PANEL:SelectItem(item)
    self.Item, self.Confirm, self.Fitting = item, nil, nil
    if IsValid(self.FitPanel) then self.FitPanel:Remove() end
    self.Model.Item = item
    self.Model.Offset = item and not item.legacy and a.getOffset(LocalPlayer(), item.id) or nil
    if item then
        self.Model.TargetYaw = item.category == 'spine' and 155 or 12
        self.Model.CloseUp = true
        self.Model.ZoomScale = 1
        self.Zoom:SetText('В полный рост')
    end
    self:UpdateActions()
end

function PANEL:UpdateActions()
    local item, ply = self.Item, LocalPlayer()
    self.Detail:SetText(item and item.name or 'Комплект персонажа')
    self.Detail:SetTooltip(item and item.name or nil)
    self.Action:SetVisible(item ~= nil)
    self.Secondary:SetVisible(false)
    self.Meta:SetText('')
    self.StudioTitle:SetText('Ваш образ')
    if not item then
        self.Comparison:Hide()
        return
    end
    local owned, equipped = owns(ply, item), wearing(ply, item)
    local discounted = not owned and item.price > 0
    self.Comparison.Amount = discounted and price(item, item.price * 2) or nil
    self.Comparison:SetVisible(discounted)
    local refund = owned and not item.legacy and a.getRefund(ply, item)
    if self.Confirm then
        local amount = self.Confirm.action == 'sell' and refund or item.price
        if self.Confirm.amount ~= amount or self.Confirm.donate ~= (item.isDonate == true) or self.Confirm.action == 'sell' and not refund then
            self.Confirm = nil
        end
    end
    local tier = a.rarities[item.rarity]
    local categoryName = item.category == 'neck' and 'На шею' or a.categories[item.category].name
    local details = {categoryName}
    if item.collection and item.collection ~= categoryName then details[#details + 1] = item.collection end
    if not item.legacy or item.rarity ~= 1 then details[#details + 1] = tier.name end
    self.Meta:SetText(table.concat(details, '   ·   '))
    self.Meta:SetTextColor(tier.color)
    self.StudioTitle:SetText(self.Model.Item and not equipped and 'Примерка' or 'Ваш образ')
    local canPay = owned or (item.isDonate and ply:IGSFunds() >= item.price or not item.isDonate and ply:CanAfford(item.price))
    local ready = (item.legacy and a.legacy.ready()) or (not item.legacy and a.ready)
    self.Action:SetEnabled(ready and not self.Pending and canPay)
    self.Secondary:SetEnabled(not self.Pending)
    self.Secondary:SetVisible(self.Confirm ~= nil or (equipped and not item.legacy) or isnumber(refund))
    if self.Pending then
        self.Action:SetText('Сохранение…')
    elseif self.Confirm then
        local sell = self.Confirm.action == 'sell'
        self.Action:SetText((sell and 'Продать за ' or 'Купить за ') .. price(item, self.Confirm.amount) .. '?')
        self.Secondary:SetText('Отмена')
    elseif self.Fitting then
        self.Action:SetText('Сохранить посадку')
        self.Secondary:SetText('Отмена')
    elseif equipped then
        self.Action:SetText('Снять')
        self.Secondary:SetText('Посадка')
    elseif owned then
        self.Action:SetText('Надеть')
        self.Secondary:SetText('Продать')
    else
        self.Action:SetText((canPay and 'Купить · ' or 'Нужно ') .. price(item))
    end
end

function PANEL:Send(action)
    local item, sent = self.Item
    local id = item.id
    if item.legacy then
        sent = a.legacy.request(action, item, self.Confirm)
    else
        sent = a.request(action, id, self.Model.Offset, self.Confirm)
    end
    if sent then
        self.Pending = {action = action, id = id, legacy = item.legacy, expires = RealTime() + 8}
    else
        notification.AddLegacy('Нет связи с гардеробом', NOTIFY_ERROR, 4)
    end
    self.Confirm = nil
    self:UpdateActions()
end

function PANEL:PrimaryAction()
    local item = self.Item
    if not item or self.Pending then return end
    if self.Confirm then self:Send(self.Confirm.action)
    elseif self.Fitting then self:Send('position')
    elseif wearing(LocalPlayer(), item) then self:Send('unequip')
    elseif owns(LocalPlayer(), item) then self:Send('equip')
    else
        self.Confirm = {action = 'buy', amount = item.price, donate = item.isDonate == true}
        self:UpdateActions()
    end
end

function PANEL:SecondaryAction()
    local item = self.Item
    if not item or self.Pending then return end
    if self.Confirm then self.Confirm = nil
    elseif self.Fitting then self:SelectItem(item)
    elseif item.legacy then return
    elseif a.isEquipped(LocalPlayer(), item.id) then self:OpenFit()
    else
        local amount = a.getRefund(LocalPlayer(), item)
        if amount then self.Confirm = {action = 'sell', amount = amount, donate = false} end
    end
    self:UpdateActions()
end

function PANEL:OpenFit()
    self.Fitting = true
    local slot = a.getSlots(LocalPlayer())[self.Item.category]
    local offset = slot and slot.pos or vector_origin
    self.Model.Offset = Vector(offset.x, offset.y, offset.z)
    self.FitPanel = self.Collection:Add('Panel')
    self.FitPanel:Dock(FILL)
    self.Grid:Hide()
    self.Filters:Hide()
    self.Pager:Hide()
    local fit = self.FitPanel
    fit:DockPadding(size(14), size(12), size(14), 0)
    fit.Paint = function(_, w, h) draw.RoundedBox(8, 0, 0, w, h, vg.color('302E2C')) end
    local heading = label(fit, 'Посадка аксессуара', 21)
    heading:Dock(TOP)
    heading:SetTall(size(45))
    for _, axis in ipairs({'x', 'y', 'z'}) do
        local key = axis
        local slider = fit:Add('DNumSlider')
        slider:Dock(TOP)
        slider:SetTall(size(42))
        slider:SetText('Ось ' .. key:upper())
        slider.Label:SetFont(font(15))
        slider:SetMinMax(-5, 5)
        slider:SetDecimals(1)
        slider:SetValue(offset[key])
        slider.OnValueChanged = function(_, value) self.Model.Offset[key] = math.Clamp(value, -5, 5) end
    end
    fit.OnRemove = function()
        if not IsValid(self.Grid) then return end
        self.Grid:Show()
        self.Filters:Show()
        self.Pager:Show()
    end
    self.Collection:InvalidateLayout(true)
end

function PANEL:ActionResult(action, id, ok, message)
    if not self.Pending or self.Pending.id ~= id or self.Pending.action ~= action then return end
    local legacy = self.Pending.legacy
    self.Pending = nil
    if message and message ~= '' then notification.AddLegacy(message, ok and NOTIFY_GENERIC or NOTIFY_ERROR, 3) end
    if not IsValid(self.Grid) then return end
    if ok and self.Item and self.Item.id == id and self.Item.legacy == legacy then
        if action == 'position' then self:SelectItem(self.Item) end
        if action == 'sell' or action == 'unequip' then self.Model.Item = nil end
    end
    self:RefreshList()
end

function PANEL:StateChanged()
    self:RefreshList()
end

function PANEL:Think()
    if RealTime() > (self.NextStaffCheck or 0) then
        self.NextStaffCheck = RealTime() + 0.5
        self:UpdateStaffAccess()
    end
    if self.Pending and RealTime() >= self.Pending.expires then
        self:ActionResult(self.Pending.action, self.Pending.id, false, 'Сервер не подтвердил операцию')
    elseif IsValid(self.Action) and self.Item and RealTime() > (self.NextPrice or 0) then
        self.NextPrice = RealTime() + 0.5
        self:UpdateActions()
    end
end

vgui.Register('vg.f4.accessories', PANEL, 'Panel')

