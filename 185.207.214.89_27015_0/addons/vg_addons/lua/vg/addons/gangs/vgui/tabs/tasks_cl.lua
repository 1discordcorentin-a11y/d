-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/vgui/tabs/tasks_cl.lua
local gangs = vg.addons.gangs
local config = gangs.config

local sh = vg.screenScale

local roundedBox = vg.roundedBox

local function formatTimer(seconds)
    seconds = math.max(0, math.floor(seconds))

    local h = math.floor(seconds / 3600)
    local m = math.floor((seconds % 3600) / 60)
    local s = seconds % 60

    return h .. ' ч. ' .. m .. ' мин. ' .. s .. ' сек.'
end

local function formatAmount(task, value)
    if task.type == 'crimeTime' or task.type == 'playtime' then
        return math.floor(value / 60) .. ' ч. ' .. (value % 60) .. ' мин.'
    end

    return string.Comma(value, ' ')
end

local function isOwner()
    local gang = gangs.getMyGang()

    return gang ~= nil and gang:IsOwner(LocalPlayer():SteamID64())
end

local function disableMouse(panel)
    for _, child in ipairs(panel:GetChildren()) do
        child:SetMouseInputEnabled(false)
        disableMouse(child)
    end
end

local stats

local function addMember(list, task, row, place)
    local gang = gangs.getMyGang()

    local panel = list:Add('Panel')
    panel:Dock(TOP)
    panel:SetTall(sh(48))
    panel:SetGap(sh(8))
    panel:Padding(sh(16), 0, sh(16), 0)
    function panel:Paint(w, h)
        roundedBox(8, 0, 0, w, h, vg.color('FFFFFF', 3))
    end

    local number = panel:Add('vg.label')
    number:Dock(LEFT)
    number:Margin(0, 0, sh(6))
    number:SetInfo(tostring(place), vg.font('Actay Wide', 'Bd', 14))
    number:SetColor(vg.color('34AAFF'))

    local name = panel:Add('vg.panel')
    name:Dock(LEFT)
    name:SetInfo(vg.font('Actay Wide', 'Bd', 14), row.name, vg.color('FFFFFF', 50), vg.font('Actay Wide', 'Bd', 14), ' (' .. util.SteamIDFrom64(row.sid) .. ')')
    name:SizeToContentsX()

    if gang and not gang:IsMember(row.sid) then
        local left = panel:Add('vg.label')
        left:Dock(LEFT)
        left:Margin(sh(8))
        left:SetInfo('покинул банду', vg.font('Actay', 'Light', 12))
        left:SetColor(vg.color('FFFFFF', 40))
    end

    local amount = panel:Add('vg.label')
    amount:Dock(RIGHT)
    amount:SetInfo('+' .. formatAmount(task, row.amount), vg.font('Actay', 'Light', 14))
    amount:SetColor(vg.color('FFFFFF', 60))
end

local function showMembers(rows)
    local list = stats.list
    list.canvas:Clear()

    if #rows == 0 then
        local empty = list:Add('vg.label')
        empty:Dock(TOP)
        empty:SetInfo('Пока никто не начал выполнять это задание', vg.font('Actay', 'Light', 14))
        empty:SetColor(vg.color('FFFFFF', 50))

        return
    end

    for i = 1, #rows do
        addMember(list, stats.task, rows[i], i)
    end
end

local function openStats(task)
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
    frame:SetSize(sh(560), sh(520))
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
    header:SetGap(sh(8))

    local title = header:Add('vg.label')
    title:Dock(LEFT)
    title:SetInfo(task.title, vg.font('Actay Wide', 'Bd', 22))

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

    local desc = frame:Add('vg.label')
    desc:Dock(TOP)
    desc:SetGap(sh(18))
    desc:SetInfo('Статистика: ' .. formatAmount(task, task.current) .. ' из ' .. formatAmount(task, task.goal), vg.font('Actay', 'Light', 16))
    desc:SetColor(vg.color('FFFFFF', 50))

    local list = frame:Add('vg.scrollPanel')
    list:Dock(FILL)

    local loading = list:Add('vg.label')
    loading:Dock(TOP)
    loading:SetInfo('Загрузка...', vg.font('Actay', 'Light', 14))
    loading:SetColor(vg.color('FFFFFF', 50))

    stats = { task = task, list = list }

    net.Start('vg.gangs.taskContrib')
        net.WriteUInt(task.id, 8)
    net.SendToServer()
end

net.Receive('vg.gangs.taskContrib', function()
    local id = net.ReadUInt(8)
    local count = net.ReadUInt(8)

    local rows = {}

    for i = 1, count do
        rows[i] = {
            sid = net.ReadString(),
            name = net.ReadString(),
            amount = net.ReadUInt(32),
        }
    end

    if not stats or not IsValid(stats.list) or stats.task.id ~= id then return end

    showMembers(rows)
end)

local PANEL = {}

function PANEL:Init()
    self:AddHeader()
    self:AddList()
end

function PANEL:OnRefresh()
    if not IsValid(self.scroll) then return end

    self:Populate()
end

function PANEL:AddHeader()
    local header = self:Add('Panel')
    header:Dock(TOP)
    header:SetTall(sh(116))
    header:SetGap(sh(12))
    header:Padding(sh(24))
    function header:Paint(w, h)
        roundedBox(12, 0, 0, w, h, vg.color('FFFFFF', 3))
    end

    local left = header:Add('Panel')
    left:Dock(LEFT)
    left:SetWide(sh(420))

    local title = left:Add('vg.label')
    title:Dock(TOP)
    title:SetGap(sh(14))
    title:SetInfo('Задания банды', vg.font('Actay Wide', 'Bd', 20))

    local font = vg.font('Actay', 'Light', 14)
    local text = 'Выполняйте задания и получайте очки для развития банды.'
    if isOwner() then
        text = text .. ' Нажмите на задание, чтобы увидеть вклад участников.'
    end

    local lines = vg.wrap(font, text, sh(410))

    for i = 1, #lines do
        local line = left:Add('vg.label')
        line:Dock(TOP)
        line:SetInfo(lines[i], font)
        line:SetColor(vg.color('FFFFFF', 50))
    end

    local right = header:Add('Panel')
    right:Dock(FILL)

    local info = right:Add('vg.label')
    info:Dock(TOP)
    info:SetInfo('До обновления заданий', vg.font('Actay', 'Light', 16))
    info:SetColor(vg.color('FFFFFF', 50))
    info:SetContentAlignment(6)

    local panel = right:Add('Panel')
    panel:Dock(BOTTOM)
    panel:SetTall(sh(38))

    local timer = panel:Add('Panel')
    timer:Dock(RIGHT)
    timer:SetWide(sh(190))
    function timer:Paint(w, h)
        roundedBox(6, 0, 0, w, h, vg.color('D9D9D9', 4))
    end

    local time = timer:Add('vg.label')
    time:Dock(FILL)
    time:SetContentAlignment(5)
    time:SetColor(vg.color('FFFFFF', 50))
    time:SetInfo('', vg.font('Actay Wide', 'Bd', 14))
    local nextUpdate = 0

    function time:Think()
        if nextUpdate > CurTime() then return end

        nextUpdate = CurTime() + 1

        local gang = gangs.getMyGang()
        local reset = gang and gang.tasks.reset or os.time()

        self:SetText(formatTimer(reset - os.time()))
    end
end

function PANEL:CollectTasks()
    local out = {}

    local gang = gangs.getMyGang()
    local data = gang and gang.tasks
    if not data or not data.active then return out end

    for i = 1, #data.active do
        local task = config.getTask(data.active[i])
        if not task then continue end

        local done = data.done[task.id] == true

        out[#out + 1] = {
            id = task.id,
            title = task.title,
            desc = task.desc,
            reward = task.reward,
            type = task.type,
            goal = task.goal,
            current = math.min(data.progress[task.id] or 0, task.goal),
            done = done
        }
    end

    return out
end

function PANEL:AddList()
    self.scroll = self:Add('vg.scrollPanel')
    self.scroll:Dock(FILL)

    self:Populate()
end

function PANEL:Populate()
    self.scroll.canvas:Clear()

    local tasks = self:CollectTasks()

    for i = 1, #tasks, 3 do
        self:AddRow(tasks, i)
    end
end

function PANEL:AddRow(tasks, offset)
    local panel = self.scroll:Add('Panel')
    panel:Dock(TOP)
    panel:SetTall(sh(165))
    panel:SetGap(sh(12))

    local items = {}
    for i = 1, 3 do
        local task = tasks[offset + i - 1]
        if not task then continue end

        items[i] = self:AddItem(panel, task)
    end

    function panel:PerformLayout(w, h)
        local gap = sh(13)
        local size = (w - gap * 2) / 3

        for i = 1, #items do
            items[i]:SetPos((i - 1) * (size + gap), 0)
            items[i]:SetSize(size, h)
        end
    end
end

function PANEL:AddItem(parent, task)
    local clickable = isOwner()

    local item = parent:Add('Panel')
    item:Padding(sh(26), sh(30), sh(26), sh(26))
    function item:Paint(w, h)
        local x, y = self:LocalToScreen(0, 0)

        vg.mask(function()
            roundedBox(12, 0, 0, w, h, vg.color('FFFFFF', 3))
        end, function()
            vg.drawCircle(x, y + h, w * 0.5, h * 0.52, { vg.color('34AAFF', 6), vg.color('34AAFF', 0) })
        end)

        if clickable and self:IsHovered() then
            roundedBox(12, 0, 0, w, h, vg.color('FFFFFF', 3))
        end
    end

    if clickable then
        item:SetCursor('hand')

        function item:OnMousePressed(code)
            if code ~= MOUSE_LEFT then return end

            openStats(task)
        end
    end

    if task.done then
        item:SetAlpha(128)
    end

    local bottom = item:Add('Panel')
    bottom:Dock(BOTTOM)
    bottom:SetTall(sh(23))

    if task.done then
        local status = bottom:Add('vg.label')
        status:Dock(RIGHT)
        status:CenterVertical()
        status:SetInfo('Выполнен', vg.font('Actay', 'Light', 14))
        status:SetColor(vg.color('FFFFFF', 50))
    else
        local status = bottom:Add('vg.label')
        status:Dock(RIGHT)
        status:CenterVertical()
        local progress = string.Comma(task.current, ' ') .. ' из ' .. string.Comma(task.goal, ' ')
        if task.type == 'crimeTime' or task.type == 'playtime' then
            progress = math.floor(task.current / 60) .. ' ч. ' .. (task.current % 60) .. ' мин. из ' .. (task.goal / 60) .. ' ч.'
        end
        status:SetInfo(progress, vg.font('Actay Wide', 'Bd', 18))
    end

    local plus = bottom:Add('vg.label')
    plus:Dock(LEFT)
    plus:CenterVertical()
    plus:SetGap(sh(6))
    plus:SetInfo('+', vg.font('Actay Wide', 'Bd', 14))
    plus:SetColor(vg.color('34AAFF'))

    local star = bottom:Add('vg.icon')
    star:Dock(LEFT)
    star:SetWide(sh(18))
    star:Margin(0, sh(2), sh(6), sh(3))
    star:SetIcon(vg.material('gangs/18mdi_star-four-points-circle'))

    local amount = bottom:Add('vg.label')
    amount:Dock(LEFT)
    amount:CenterVertical()
    amount:SetInfo(string.Comma(task.reward, ' '), vg.font('Actay Wide', 'Bd', 18))
    amount:SetColor(vg.color('34AAFF'))

    local title = item:Add('vg.label')
    title:Dock(TOP)
    title:SetGap(sh(16))
    title:SetInfo(task.title, vg.font('Actay Wide', 'Bd', 18))

    local font = vg.font('Actay', 'Light', 14)
    local lines = vg.wrap(font, task.desc, sh(258))

    for i = 1, #lines do
        local line = item:Add('vg.label')
        line:Dock(TOP)
        line:SetInfo(lines[i], font)
        line:SetColor(vg.color('FFFFFF', 50))
    end

    if clickable then
        disableMouse(item)
    end

    return item
end

function PANEL:SetTabID(id)
    self.tabID = id
end

vgui.Register('vg.gangs.tab.tasks', PANEL, 'Panel')

