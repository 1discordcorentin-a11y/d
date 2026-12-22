-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/vgui/tabs/logs_cl.lua
local gangs = vg.addons.gangs

local sh = vg.screenScale

local roundedBox = vg.roundedBox

local CATEGORIES = { 'balance', 'members', 'ranks', 'tasks', 'upgrades', 'shop', 'territory' }

local CATEGORY_NAMES = {
    balance = 'Пополнение банды',
    members = 'Участники',
    ranks = 'Редактирование ранга',
    tasks = 'Задания',
    upgrades = 'Улучшения',
    shop = 'Магазин',
    territory = 'Территории',
}

local LOG_FORMATS = {
    deposit = function(name, target, value)
        return name .. ' пополнил казну банды на $ ' .. value
    end,

    withdraw = function(name, target, value)
        return name .. ' снял из казны банды $ ' .. value
    end,

    income = function(name, target, value)
        return 'Доход с территорий: +$ ' .. value
    end,

    join = function(name)
        return name .. ' вступил в банду'
    end,

    leave = function(name)
        return name .. ' покинул банду'
    end,

    kick = function(name, target)
        return name .. ' исключил игрока ' .. target .. ' из банды'
    end,

    setRank = function(name, target, value)
        return name .. ' выдал игроку ' .. target .. ' ранг "' .. value .. '"'
    end,

    edit = function(name, target)
        return name .. ' отредактировал ранг "' .. target .. '"'
    end,

    create = function(name, target)
        return name .. ' создал ранг "' .. target .. '"'
    end,

    delete = function(name, target)
        return name .. ' удалил ранг "' .. target .. '"'
    end,

    task = function(name, target, value)
        return 'Выполнено задание "' .. target .. '" (+' .. value .. ' очков)'
    end,

    upgrade = function(name, target, value)
        return name .. ' повысил улучшение "' .. target .. '" до ' .. value .. ' ур.'
    end,

    buy = function(name, target, value)
        return name .. ' купил "' .. target .. '" за ' .. value .. ' очков банды'
    end,

    capture = function(name, target)
        return name .. ' начал захват территории "' .. target .. '"'
    end,

    captured = function(name, target)
        return 'Банда захватила территорию "' .. target .. '"'
    end,
}

local COMMA_KEYS = {
    deposit = true,
    withdraw = true,
    income = true,
    buy = true,
}

local function person(name, sid)
    if not sid then return name end

    return name .. ' (' .. sid .. ')'
end

local function formatLog(entry)
    local cback = LOG_FORMATS[entry.key]
    if not cback then return entry.key end

    local value = entry.value
    if COMMA_KEYS[entry.key] then
        value = string.Comma(value or 0, ' ')
    end

    return cback(person(entry.name, entry.sid), person(entry.target, entry.targetSid), value)
end

local PANEL = {}

function PANEL:Init()
    self.category = nil
    self.filter = ''

    self:AddToolbar()
    self:AddList()

    hook.Add('vg.gangs.logsRefresh', self, function()
        self:Populate()
    end)
end

function PANEL:OnRemove()
    hook.Remove('vg.gangs.logsRefresh', self)
end

function PANEL:OnRefresh()
    self:Populate()
end

function PANEL:AddToolbar()
    local bar = self:Add('Panel')
    bar:Dock(TOP)
    bar:SetTall(sh(48))
    bar:SetGap(sh(10))

    self.buttons = {}

    local search = bar:Add('Panel')
    search:Dock(RIGHT)
    search:SetWide(sh(220))
    search:Margin(sh(10))
    function search:Paint(w, h)
        roundedBox(10, 0, 0, w, h, vg.color('FFFFFF', 3))
    end

    local icon = search:Add('vg.icon')
    icon:Dock(LEFT)
    icon:SetWide(sh(20))
    icon:Margin(sh(16), sh(16), sh(10), sh(16))
    icon:SetIcon(vg.material('gangs/ic_outline-search'))
    icon:SetColor(vg.color('FFFFFF', 50))

    local entry = search:Add('vg.textEntry')
    entry:Dock(FILL)
    entry:Margin(0, 0, sh(16))
    entry:SetInfo('Поиск...', vg.font('Actay', 'Light', 16), 0, color_white)
    function entry:Paint() end

    local tab = self
    local startText = entry.textEntry.startText

    entry.textEntry:SetUpdateOnType(true)

    function entry.textEntry:OnValueChange(value)
        if value == startText then value = '' end

        tab.filter = vg.utf8.lower(value)
        tab:Populate()
    end

    local scroller = bar:Add('DHorizontalScroller')
    scroller:Dock(FILL)
    scroller:SetOverlap(-sh(10))
    scroller.Paint = nil

    for _, arrow in ipairs({ scroller.btnLeft, scroller.btnRight }) do
        arrow:SetMouseInputEnabled(false)
        arrow.Paint = nil
    end

    local function addCategory(id, label)
        local button = vgui.Create('vg.button', scroller)
        button:SetTall(sh(48))
        button:SetRounded(10)
        button:SetAlignment(vg.ALIGN_PANEL_CENTER)
        button:SetPadding(sh(18))
        button:SetInfo(vg.font('Actay Wide', 'Bd', 16), label)
        button:SizeToContentsX()
        button:SetLerped({
            default = vg.color('FFFFFF', 3),
            hovered = vg.color('FFFFFF', 6),
            selected = vg.color('34AAFF')
        })
        button:SetLerped({
            default = vg.color('FFFFFF', 50),
            hovered = vg.color('FFFFFF', 80),
            selected = color_white
        }, 'info')
        button:HandleAppearance(false)

        function button:DoClick()
            tab.category = id

            for _, other in ipairs(tab.buttons) do
                other:SetSelected(other == self)
            end

            tab:Populate()
        end

        scroller:AddPanel(button)

        self.buttons[#self.buttons + 1] = button

        return button
    end

    addCategory(nil, 'Все')

    for i = 1, #CATEGORIES do
        addCategory(CATEGORIES[i], CATEGORY_NAMES[CATEGORIES[i]])
    end

    self.buttons[1]:SetSelected(true)
    self.category = nil
end

function PANEL:AddList()
    self.scroll = self:Add('vg.scrollPanel')
    self.scroll:Dock(FILL)
    self.scroll:SetGap(sh(8))

    self:Populate()
end

function PANEL:Populate()
    if not IsValid(self.scroll) then return end
    self.scroll.canvas:Clear()

    local logs = gangs.logs
    local shown = 0

    for i = 1, #logs do
        local entry = logs[i]
        if self.category and entry.category ~= self.category then continue end

        local text = formatLog(entry)
        if self.filter ~= '' and not string.find(vg.utf8.lower(text), self.filter, 1, true) then
            continue
        end

        shown = shown + 1
        self:AddRow(entry, text)
    end

    if shown == 0 then
        local empty = self.scroll:Add('vg.label')
        empty:Dock(TOP)
        empty:SetInfo('Логи пусты.', vg.font('Actay', 'Light', 16))
        empty:SetColor(vg.color('FFFFFF', 40))
        empty:Margin(sh(4), sh(16))
    end
end

function PANEL:AddRow(entry, text)
    local panel = self.scroll:Add('Panel')
    panel:Dock(TOP)
    panel:SetTall(sh(56))
    panel:Padding(sh(20), 0, sh(20), 0)
    panel:SetGap(sh(8))

    function panel:Paint(w, h)
        roundedBox(12, 0, 0, w, h, vg.color('FFFFFF', 3))
    end

    function panel:OnMousePressed(key)
        if key ~= MOUSE_RIGHT then return end

        local menu = ba.ui.DermaMenu()

        menu:AddOption('Скопировать строку', function()
            SetClipboardText(text)
        end)

        if entry.name then
            menu:AddOption('Скопировать имя: ' .. entry.name, function()
                SetClipboardText(entry.name)
            end)
        end

        if entry.sid then
            menu:AddOption('Скопировать SteamID: ' .. entry.name, function()
                SetClipboardText(entry.sid)
            end)
        end

        if entry.targetSid then
            menu:AddOption('Скопировать имя: ' .. entry.target, function()
                SetClipboardText(entry.target)
            end)

            menu:AddOption('Скопировать SteamID: ' .. entry.target, function()
                SetClipboardText(entry.targetSid)
            end)
        end

        menu:Open()
    end

    local time = os.date('%d.%m.%Y, %H:%M:%S', entry.time)

    local date = panel:Add('vg.label')
    date:Dock(RIGHT)
    date:CenterVertical()
    date:SetInfo(time, vg.font('Actay', 'Light', 14))
    date:SetColor(vg.color('FFFFFF', 50))

    local message = panel:Add('vg.label')
    message:Dock(LEFT)
    message:CenterVertical()
    message:SetInfo(text, vg.font('Actay', 'Light', 16))
end

function PANEL:SetTabID(id)
    self.tabID = id
end

vgui.Register('vg.gangs.tab.logs', PANEL, 'Panel')
