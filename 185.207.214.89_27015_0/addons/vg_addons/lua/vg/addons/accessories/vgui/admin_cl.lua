-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/accessories/vgui/admin_cl.lua
local a = vg.accessories
local gold = vg.color('FAC567')
local muted = vg.color('C9C2B7')
local danger = vg.color('FFC1B9')

local function label(parent, text, size)
    local p = parent:Add('DLabel')
    p:SetText(text)
    p:SetTextColor(muted)
    p:SetFont(vg.font('Montserrat', 'Medium', size or 16))
    p:SetContentAlignment(4)
    return p
end

local function button(parent, text, click, primary)
    local p = parent:Add('DButton')
    p:SetText(text)
    p:SetTextColor(primary and Color(34, 29, 23) or color_white)
    p:SetFont(vg.font('Montserrat', 'Bold', 16))
    p.DoClick = click
    function p:Paint(w, h)
        self.Hover = Lerp(math.min(1, RealFrameTime() * 14), self.Hover or 0, self:IsHovered() and 1 or 0)
        draw.RoundedBox(5, 0, 0, w, h, primary and gold or Color(75, 69, 61))
        draw.RoundedBox(5, 0, 0, w, h, Color(255, 255, 255, self.Hover * 23))
    end
    return p
end

local function side(p, direction, width)
    p:Dock(direction)
    p:SetWide(width)
    if direction == LEFT then p:DockMargin(0, 0, 6, 0) else p:DockMargin(6, 0, 0, 0) end
    return p
end

local function row(parent, height)
    local p = parent:Add('Panel')
    p:Dock(TOP)
    p:DockMargin(0, 0, 4, 5)
    p:SetTall(height or 30)
    return p
end

local function field(parent, title, class)
    local line = row(parent)
    side(label(line, title), LEFT, 108)
    local input = line:Add(class)
    input:Dock(FILL)
    input:SetFont(vg.font('Montserrat', 'Medium', 16))
    return input
end

local function number(input, value, min, max, decimals, change)
    input:SetDecimals(decimals)
    input:SetMinMax(min, max)
    input:SetValue(value)
    input.OnValueChanged = function(_, new) change(tonumber(new) or value) end
end

local function toggle(parent, title, value, change)
    local box = row(parent, 26):Add('DCheckBoxLabel')
    box:Dock(FILL)
    box:SetText(title)
    box:SetFont(vg.font('Montserrat', 'Medium', 16))
    box:SetValue(value and 1 or 0)
    box.OnChange = function(_, on) change(on) end
    return box
end

local PANEL = {}

function PANEL:Init()
    if not a.canManage(LocalPlayer()) then self:Remove() return end
    self:Dock(FILL)
    self:DockPadding(8, 3, 8, 4)
    self.Status = label(self, '', 16)
    self.Status:Dock(BOTTOM)
    self.Status:SetTall(24)
    self.Content = self:Add('Panel')
    self.Content:Dock(FILL)
    self:Browse(false)
    hook.Add('VGAccessoriesResult', self, self.Result)
    hook.Add('VGAccessoriesChanged', self, function(p)
        if IsValid(p.List) then
            p:RefreshList()
        elseif IsValid(p.NameInput) and p.Draft.legacy and not a.legacy.get(p.Editing) then
            p:Browse(false)
            p:Message('Аксессуар удалён из каталога.')
        end
    end)
end

function PANEL:Message(text, failed)
    self.Status:SetText(text or '')
    self.Status:SetTooltip(text)
    self.Status:SetTextColor(failed and danger or gold)
end

function PANEL:Request(action, id, data)
    if self.Pending then return end
    if not a.adminRequest(action, id, data) then
        self:Message('Сервер пока недоступен.', true)
        return
    end
    self.Pending = {action = action, id = id, untilTime = RealTime() + 8}
    self:Message('Ожидаем ответ сервера…')
end

function PANEL:Think()
    if not a.canManage(LocalPlayer()) then self:Remove() return end
    if self.Pending and RealTime() >= self.Pending.untilTime then
        self.Pending = nil
        self:Message('Ответ не получен. Проверьте состояние каталога.', true)
        a.refresh()
    end
end

function PANEL:Result(action, id, ok, text)
    if not self.Pending or self.Pending.action ~= action or self.Pending.id ~= id then return end
    self.Pending = nil
    if ok then self:Browse(false, self.Removed) end
    self:Message(text, not ok)
end

function PANEL:ResetPage()
    self.Content:Clear()
    self:Message('')
    local bar = row(self.Content, 34)
    return bar
end

function PANEL:Browse(templates, removed)
    local bar = self:ResetPage()
    self.Templates, self.Removed = templates, removed
    self.Page = 1
    if templates then
        side(button(bar, 'Назад', function()
            if self.PickModel then self:Edit() else self:Browse(false) end
        end), LEFT, 76)
        label(bar, 'Выберите модель Workshop', 19):Dock(FILL)
    elseif removed then
        side(button(bar, 'Каталог', function() self:Browse(false) end), LEFT, 78)
        label(bar, 'Удалённые аксессуары', 20):Dock(FILL)
    else
        side(button(bar, 'Создать', function() self.PickModel = false self:Browse(true) end, true), RIGHT, 98)
        side(button(bar, 'Настройки', function() self:Settings() end), RIGHT, 112)
        side(button(bar, 'Удалённые', function() self:Browse(false, true) end), RIGHT, 112)
        label(bar, 'Редактор аксессуаров', 20):Dock(FILL)
    end
    self.Search = self.Content:Add('DTextEntry')
    self.Search:Dock(TOP)
    self.Search:DockMargin(0, 2, 4, 7)
    self.Search:SetTall(32)
    self.Search:SetFont(vg.font('Montserrat', 'Medium', 16))
    self.Search:SetPlaceholderText(templates and 'Найти по названию, модели или ID' or 'Найти по названию, коллекции, модели или ID')
    self.Search:SetUpdateOnType(true)
    local searchKey = templates and 'TemplateSearch' or removed and 'RemovedSearch' or 'CatalogSearch'
    self.Search:SetText(self[searchKey] or '')
    self.Search.OnValueChange = function(_, text)
        self[searchKey] = text
        self.Page = 1
        self:RefreshList()
    end
    local pages = self.Content:Add('Panel')
    pages:Dock(BOTTOM)
    pages:SetTall(30)
    self.Prev = side(button(pages, 'Назад', function() self.Page = self.Page - 1 self:RefreshList() end), LEFT, 84)
    self.Next = side(button(pages, 'Далее', function() self.Page = self.Page + 1 self:RefreshList() end), RIGHT, 84)
    self.Count = label(pages, '')
    self.Count:SetContentAlignment(5)
    self.Count:Dock(FILL)
    self.List = self.Content:Add('DScrollPanel')
    self.List:Dock(FILL)
    self:RefreshList()
end

function PANEL:RefreshList()
    local query = vg.utf8.lower(string.Trim(self.Search:GetValue()))
    local matches = {}
    local sources = self.Templates and {a.workshop} or {a.getStored(), a.legacy and a.legacy.list()}
    if self.Removed then
        local workshop, legacy = {}, {}
        for id, override in pairs(a.catalogOverrides or {}) do
            if override == false then workshop[id] = a.workshop[id] end
        end
        if rp and rp.hats and rp.hats.GetWardrobeItem then
            for id, override in pairs(a.legacyOverrides or {}) do
                if override == false then legacy[id] = rp.hats.GetWardrobeItem(id, true) end
            end
        end
        sources = {workshop, legacy}
    end
    for _, source in ipairs(sources) do
        for id, item in pairs(source) do
            local fields = item.name .. ' ' .. id .. ' ' .. item.model .. ' ' .. (item.collection or '')
            if (self.Removed or a.isAvailable(item)) and (query == '' or vg.utf8.lower(fields):find(query, 1, true)) then
                matches[#matches + 1] = item
            end
        end
    end
    table.sort(matches, function(x, y) return x.name == y.name and x.id < y.id or x.name < y.name end)
    local last = math.max(1, math.ceil(#matches / 24))
    self.Page = math.Clamp(self.Page, 1, last)
    self.Prev:SetVisible(self.Page > 1)
    self.Next:SetVisible(self.Page < last)
    local empty = self.Removed and query == '' and 'Удалённых аксессуаров нет' or 'Ничего не найдено'
    self.Count:SetText(#matches == 0 and empty or string.format('Страница %s из %s  •  Найдено %s', self.Page, last, #matches))
    self.List:Clear()
    self.List:GetVBar():SetScroll(0)
    for i = (self.Page - 1) * 24 + 1, math.min(self.Page * 24, #matches) do
        local item = matches[i]
        local p = self.List:Add('DButton')
        p:Dock(TOP)
        p:DockMargin(0, 0, 4, 3)
        p:SetTall(33)
        p:SetText('')
        p:SetTooltip(item.model)
        p.Paint = function(btn, w, h)
            draw.RoundedBox(4, 0, 0, w, h, btn:IsHovered() and Color(71, 64, 54) or Color(48, 45, 42))
            local rarity = a.rarities[item.rarity]
            draw.RoundedBox(2, 0, 4, 3, h - 8, rarity and rarity.color or muted)
        end
        if self.Removed then
            side(button(p, 'Вернуть', function()
                self:Request(item.legacy and 'restoreLegacy' or 'restoreItem', item.id)
            end), RIGHT, 90)
        else
            p.DoClick = function() self:Select(item) end
        end
        local id = label(p, item.id, 13)
        side(id, RIGHT, math.min(180, math.max(90, self:GetWide() * 0.26)))
        id:SetMouseInputEnabled(false)
        local name = label(p, item.name)
        name:Dock(FILL)
        name:DockMargin(12, 0, 4, 0)
        name:SetTextColor(color_white)
        name:SetMouseInputEnabled(false)
    end
end

function PANEL:Select(item)
    local copy = a.unpackItem(a.packItem(item))
    if self.Templates and self.PickModel then
        for _, key in ipairs({'model', 'bone', 'bonemerge', 'materials', 'materialsBySkin', 'pos', 'ang', 'scale', 'shape', 'eyeFit', 'skin', 'maxSkin'}) do
            self.Draft[key] = copy[key]
        end
    else
        self.Draft = copy
        self.Editing = self.Templates and '' or item.id
        if self.Templates then
            local prefix = string.sub(item.id, 1, 54)
            local n = 1
            while a.get(prefix .. '_' .. n) or a.workshop[prefix .. '_' .. n] do n = n + 1 end
            self.Draft.id = prefix .. '_' .. n
        end
    end
    self:Edit()
end

function PANEL:Confirm(p, warning, send)
    local original = p:GetText()
    p:SetText('Подтвердить')
    self:Message(warning, true)
    local click = p.DoClick
    p.DoClick = function() p:SetText(original) p.DoClick = click send() end
    timer.Simple(5, function()
        if IsValid(p) and p:GetText() == 'Подтвердить' then
            p:SetText(original)
            p.DoClick = click
            self:Message('')
        end
    end)
end

function PANEL:Edit()
    local bar = self:ResetPage()
    local item = self.Draft
    self.PickModel = false
    side(button(bar, 'Каталог', function() self:Browse(false) end), LEFT, 78)
    side(button(bar, 'Сохранить', function()
        if not item.id:match('^[a-z0-9_%-]+$') or #item.id > 64 then
            self:Message('ID может содержать до 64 латинских строчных букв, цифры, дефис и подчёркивание.', true)
            self.IdInput:RequestFocus()
        elseif not string.Trim(item.name):match('%S') or #item.name > 128 then
            self:Message('Введите название до 128 байт.', true)
            self.NameInput:RequestFocus()
        else self:Request(item.legacy and 'saveLegacy' or 'save', self.Editing, item) end
    end, true), RIGHT, 104)
    if self.Editing ~= '' then
        side(button(bar, 'Удалить', function(p)
            local warning = item.legacy and ('Аксессуар «' .. item.name .. '» исчезнет из каталога и будет снят с игроков.')
                or 'Аксессуар будет удалён из каталога и инвентарей игроков.'
            self:Confirm(p, warning, function() self:Request(item.legacy and 'deleteLegacy' or 'delete', self.Editing) end)
        end), RIGHT, 116)
    end
    label(bar, self.Editing == '' and 'Новый аксессуар' or 'Редактирование', 19):Dock(FILL)
    local preview = self.Content:Add('vg.f4.wardrobepreview')
    preview.Item, preview.CloseUp = item, true
    preview.EditingLegacy = item.legacy
    side(preview, LEFT, math.Clamp(self:GetWide() * 0.31, 140, 320))
    local scroll = self.Content:Add('DScrollPanel')
    scroll:Dock(FILL)
    local name = field(scroll, 'Название', 'DTextEntry')
    self.NameInput = name
    name:SetText(item.name)
    name:SetUpdateOnType(true)
    name.OnValueChange = function(_, text) item.name = text end
    local id = field(scroll, 'ID', 'DTextEntry')
    self.IdInput = id
    id:SetText(item.id)
    id:SetEditable(not item.legacy)
    id:SetUpdateOnType(true)
    id.OnValueChange = function(_, text) item.id = text end
    if item.legacy then
        local model = field(scroll, 'Модель', 'DTextEntry')
        model:SetText(item.model)
        model:SetTooltip(item.model)
        model:SetEditable(false)
        field(scroll, 'Слот', 'DLabel'):SetText(a.categories[item.category].name)
    else
        local model = button(row(scroll), 'Выбрать модель Workshop', function()
            self.PickModel = true
            self:Browse(true)
        end)
        model:Dock(FILL)
        model:SetTooltip(item.model)
        local category = field(scroll, 'Слот', 'DComboBox')
        for key, value in SortedPairsByMemberValue(a.categories, 'name') do
            category:AddChoice(value.name, key, key == item.category)
        end
        category.OnSelect = function(_, _, _, choice) item.category = choice end
    end
    local rarity = field(scroll, 'Редкость', 'DComboBox')
    rarity:SetSortItems(false)
    for key, value in ipairs(a.rarities) do rarity:AddChoice(value.name, key, key == item.rarity) end
    rarity.OnSelect = function(_, _, _, choice) item.rarity = choice end
    number(field(scroll, 'Цена', 'DNumberWang'), item.price, 0, 1000000000, 0, function(v) item.price = v end)
    if not item.legacy then
        local resale
        toggle(scroll, 'Покупка за донат', item.isDonate, function(v)
            item.isDonate = v
            resale:SetVisible(not v)
        end)
        resale = toggle(scroll, 'Можно продать обратно', item.canSell, function(v) item.canSell = v end):GetParent()
        resale:SetVisible(not item.isDonate)
    end
    number(field(scroll, 'Масштаб', 'DNumberWang'), item.scale or 1, 0.01, 10, 2, function(v) item.scale = v end)
    if (item.maxSkin or 0) > 0 then
        number(field(scroll, 'Скин', 'DNumberWang'), item.skin or 0, 0, item.maxSkin, 0, function(v) item.skin = v end)
    end
    for _, group in ipairs({{'Смещение', 'pos', {'x', 'y', 'z'}, 256}, {'Вращение', 'ang', {'p', 'y', 'r'}, 720}}) do
        local line = row(scroll)
        side(label(line, group[1]), LEFT, 108)
        local values = item[group[2]]
        local entries = {}
        local fields = line:Add('Panel')
        fields:Dock(FILL)
        for i, axis in ipairs(group[3]) do
            local p = fields:Add('DNumberWang')
            p:SetTooltip(axis:upper())
            entries[i] = p
            number(p, values[axis], -group[4], group[4], 2, function(v) values[axis] = v end)
        end
        fields.PerformLayout = function(_, w, h)
            local width = math.floor(w / 3)
            for i, p in ipairs(entries) do p:SetPos((i - 1) * width, 0) p:SetSize(width - 3, h) end
        end
    end
    label(row(scroll, 20), 'Цвет модели'):Dock(FILL)
    local color = row(scroll, 118):Add('DColorMixer')
    color:Dock(FILL)
    color:SetPalette(false)
    color:SetAlphaBar(false)
    color:SetColor(item.color or color_white)
    color.ValueChanged = function(_, v) item.color = Color(v.r, v.g, v.b) end
end

function PANEL:Settings()
    local bar = self:ResetPage()
    local draft = table.Copy(a.settings)
    side(button(bar, 'Каталог', function() self:Browse(false) end), LEFT, 78)
    side(button(bar, 'Сохранить', function() self:Request('settings', '', draft) end, true), RIGHT, 110)
    label(bar, 'Настройки магазина', 19):Dock(FILL)
    local scroll = self.Content:Add('DScrollPanel')
    scroll:Dock(FILL)
    number(field(scroll, 'Возврат, %', 'DNumberWang'), draft.sell_multiplier * 100, 0, 100, 2, function(v) draft.sell_multiplier = v / 100 end)
    number(field(scroll, 'Дальность', 'DNumberWang'), draft.draw_distance, 0, 10000, 0, function(v) draft.draw_distance = v end)
    toggle(scroll, 'Показывать набор Workshop в каталоге', draft.workshop, function(v) draft.workshop = v end)
    for _, action in ipairs({
        {'restore', 'Восстановить исходный каталог Workshop', 'Правки предметов Workshop и созданные предметы будут удалены. Эти аксессуары будут сняты.'},
        {'clear', 'Очистить Workshop и созданные предметы', 'Предметы Workshop и созданные предметы будут убраны из каталога и сняты с игроков.'}
    }) do
        button(row(scroll, 34), action[2], function(p)
            self:Confirm(p, action[3], function() self:Request(action[1], '') end)
        end):Dock(FILL)
    end
end

vgui.Register('vg.accessories.admin', PANEL, 'Panel')

function a.openAdmin(parent)
    if not a.canManage(LocalPlayer()) then return end
    return parent:Add('vg.accessories.admin')
end

