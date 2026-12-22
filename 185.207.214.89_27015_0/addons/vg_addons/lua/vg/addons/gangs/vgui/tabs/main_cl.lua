-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/vgui/tabs/main_cl.lua
local gangs = vg.addons.gangs
local config = gangs.config

local sh = vg.screenScale

local roundedBox = vg.roundedBox

local function getRanks(gang, id, dir)
    local ranks = table.Copy(gang:GetRanks())
    table.sort(ranks, function(a, b)
        return a.order < b.order
    end)

    local owner = config.getOwnerRank()

    local current = gang:GetRank(id)
    if not current then return end

    local best
    for i = 1, #ranks do
        local rank = ranks[i]
        if rank.id == owner.id then continue end

        if dir > 0 and rank.order > current.order then
            return rank
        end

        if dir < 0 and rank.order < current.order then
            best = rank
        end
    end

    return best
end

local PANEL = {}

function PANEL:Init()
    self:Padding(sh(10))
end

function PANEL:SetMember(gang, sid)
    self.sid = sid

    local me = LocalPlayer():SteamID64()
    local ply = player.GetBySteamID64(sid)
    local member = gang:GetMember(sid)
    local rank = gang:GetMemberRank(sid)

    local online = IsValid(ply)
    local name = online and ply:Name() or member.name or '-'

    local avatar = self:Add('vg.avatar')
    avatar:Dock(LEFT)
    avatar:SetWide(sh(36))
    avatar:SetGap(sh(10))
    avatar:SetRounded(sh(18))

    if online then
        avatar:SetPlayer(ply, 64)
    else
        avatar.avatar:SetSteamID(sid)
    end

    local panel = self:Add('Panel')
    panel:Dock(LEFT)
    panel:SetWide(sh(280))

    local info = panel:Add('vg.label')
    info:Dock(TOP)
    info:SetInfo(rank and gang:GetRankName(rank) or 'Игрок', vg.font('Actay', 'Light', 12))
    info:SetColor(vg.color('FFFFFF', 50))

    local label = panel:Add('vg.label')
    label:Dock(TOP)
    label:SetInfo(name, vg.font('Actay Wide', 'Bd', 16))

    local lastSeen = tonumber(member.lastSeen) or 0
    local status = online and 'В сети' or (lastSeen > 0 and 'Был: ' .. os.date('%d.%m.%Y %H:%M', lastSeen) or 'Последний онлайн неизвестен')

    local activity = panel:Add('vg.label')
    activity:Dock(BOTTOM)
    activity:SetInfo(status, vg.font('Actay', 'Light', 12))
    activity:SetColor(online and vg.color('B4E880') or vg.color('FFFFFF', 50))

    if online then
        local nameW = vg.getTextSize(name, vg.font('Actay Wide', 'Bd', 16))
        function panel:Paint(w, h)
            roundedBox(sh(3), label:GetX() + nameW + sh(5), label:GetY() + label:GetTall() / 2 - sh(3), sh(6), sh(6), vg.color('B4E880'))
        end
    end

    local actions = self:Add('Panel')
    actions:Dock(RIGHT)
    actions:SetWide(sh(72))

    self:AddActions(gang, sid, me, rank, actions)
end

function PANEL:AddAction(parent, icon, color, onClick)
    local button = parent:Add('vg.button')
    button:Dock(RIGHT)
    button:SetWide(sh(24))
    button:SetInfo(icon, sh(16))
    button:SetAlignment(vg.ALIGN_PANEL_CENTER)
    button:SetLerped({
        default = vg.color('FFFFFF', 60),
        hovered = vg.color('FFFFFF')
    }, 'info')
    button:HandleAppearance(false)

    button.Paint = nil
    button.DoClick = onClick
end

function PANEL:AddActions(gang, sid, me, rank, actions)
    if sid == me then return end

    local canTarget = gang:CanTarget(me, sid)

    if gang:HasPermission(me, 'kick') and canTarget then
        self:AddAction(actions, vg.material('gangs/ooui_block'), vg.color('FF8484'), function()
            ui.BoolRequest('Исключить игрока', 'Исключить ' .. gang:GetMember(sid).name .. ' из банды?', function(b)
                if not b then return end

                net.Start('vg.gangs.kick')
                    net.WriteString(sid)
                net.SendToServer()
            end)
        end)
    end

    if gang:HasPermission(me, 'setRank') and canTarget and rank then
        local down = getRanks(gang, rank.id, -1)
        if down and gang:CanAssignRank(me, down, true) then
            self:AddAction(actions, vg.material('gangs/grmdi_arrow-down-bold'), vg.color('FF8484'), function()
                net.Start('vg.gangs.setRank')
                    net.WriteString(sid)
                    net.WriteString(down.id)
                net.SendToServer()
            end)
        end

        local up = getRanks(gang, rank.id, 1)
        if up and gang:CanAssignRank(me, up, true) then
            self:AddAction(actions, vg.material('gangs/grmdi_arrow-up-bold'), vg.color('9DF474'), function()
                net.Start('vg.gangs.setRank')
                    net.WriteString(sid)
                    net.WriteString(up.id)
                net.SendToServer()
            end)
        end
    end
end

function PANEL:Paint(w, h)
    roundedBox(12, 0, 0, w, h, vg.color('FFFFFF', 3))
end

vgui.Register('vg.gangs.member', PANEL, 'Panel')

local PANEL = {}

function PANEL:Init()
    self.filter = ''

    self.left = self:Add('Panel')
    self.left:Dock(FILL)
    self.left:Margin(0, 0, sh(12))

    self:AddInfo()
    self:AddToolbar()
    self:AddMembers()
    self:AddDescription()
end

function PANEL:OnRefresh()
    if self.UpdateInfo then
        self:UpdateInfo()
    end

    if self.UpdateToolbar then
        self:UpdateToolbar()
    end

    if IsValid(self.scroll) then
        self:PopulateMembers()
    end

    if IsValid(self.content) then
        self:UpdateDescription()
    end
end

function PANEL:AddInfo()
    local gang = gangs.getMyGang()

    local info = self.left:Add('Panel')
    info:Dock(TOP)
    info:SetTall(sh(98))
    info:Padding(sh(14))
    function info:Paint(w, h)
        roundedBox(12, 0, 0, w, h, vg.color('FFFFFF', 3))
    end

    local avatar = info:Add('Panel')
    avatar:Dock(LEFT)
    avatar:SetWide(sh(70))
    avatar:SetGap(sh(14))

    local mat
    local url
    local members

    function avatar:Paint(w, h)
        vg.mask(function()
            roundedBox(6, 0, 0, w, h, vg.color('FFFFFF', 6))
        end, function()
            if not mat then return end

            surface.SetMaterial(mat)
            surface.SetDrawColor(255, 255, 255)
            surface.DrawTexturedRect(0, 0, w, h)
        end)
    end

    local left = info:Add('Panel')
    left:Dock(LEFT)
    left:SetWide(sh(200))

    local title = left:Add('vg.label')
    title:Dock(TOP)
    title:SetInfo('Название банды', vg.font('Actay', 'Light', 14))
    title:SetColor(vg.color('FFFFFF', 50))

    local name = left:Add('vg.label')
    name:Dock(TOP)
    name:Margin(0, sh(6))

    local count = left:Add('vg.panel')
    count:Dock(BOTTOM)
    count:SetTall(sh(14))

    local right = info:Add('Panel')
    right:Dock(FILL)

    local ownerTitle = right:Add('vg.label')
    ownerTitle:Dock(TOP)
    ownerTitle:SetGap(sh(6))
    ownerTitle:SetInfo('Создатель', vg.font('Actay', 'Light', 14))
    ownerTitle:SetColor(vg.color('FFFFFF', 50))
    ownerTitle:SetContentAlignment(6)

    local ownerName = right:Add('vg.label')
    ownerName:Dock(TOP)
    ownerName:SetContentAlignment(6)

    local date = os.date('%d.%m.%Y', gang:GetCreated())

    local created = right:Add('vg.label')
    created:Dock(BOTTOM)
    created:SetInfo('Банда создана ' .. date, vg.font('Actay', 'Light', 12))
    created:SetColor(vg.color('FFFFFF', 50))
    created:SetContentAlignment(6)

    function self:UpdateInfo()
        local gang = gangs.getMyGang()
        if not gang then return end

        local current = gangs.normalizeAvatarURL(gang:GetAvatar()) or ''
        if current ~= url then
            url = current
            mat = nil

            if url ~= '' then
                vg.PIXEL.GetImage(url, function(loaded)
                    if url == current and loaded and not loaded:IsError() then mat = loaded end
                end, nil, gangs.isAvatarImage)
            end
        end

        name:SetInfo(gang:GetName(), vg.font('Actay Wide', 'Bd', 18))

        local text = gang:GetMemberCount() .. ' из ' .. gang:GetLimit() .. ' чел.'
        if text ~= members then
            members = text

            count:ClearInfo()
            count:SetInfo(
                vg.color('FFFFFF', 50), vg.material('gangs/heroicons_user-group-16-solid'), sh(14), sh(6),
                vg.font('Actay Wide', 'Bd', 12), text
            )
        end

        local owner = gang:GetMember(gang:GetOwner())
        ownerName:SetInfo(owner and owner.name or '-', vg.font('Actay Wide', 'Bd', 18))
    end

    self:UpdateInfo()
end

function PANEL:AddToolbar()
    local gang = gangs.getMyGang()
    local me = LocalPlayer():SteamID64()

    local bar = self.left:Add('Panel')
    bar:Dock(TOP)
    bar:SetTall(sh(52))
    bar:Margin(0, sh(8), 0, sh(8))

    local invite = bar:Add('vg.button')
    invite:Dock(RIGHT)
    invite:SetWide(sh(290))
    invite:SetGap(sh(8))
    invite:SetRounded(10)
    invite:SetAlignment(vg.ALIGN_PANEL_CENTER)
    invite:SetInfo(vg.material('gangs/mdi_user-add'), sh(16), sh(10), vg.font('Actay', 'Light', 16), 'Пригласить игрока')
    invite:SetLerped({
        default = vg.color('FFFFFF', 3),
        hovered = vg.color('FFFFFF', 6)
    })
    invite:SetLerped({
        default = vg.color('FFFFFF', 50),
        hovered = vg.color('FFFFFF')
    }, 'info')
    invite:HandleAppearance(false)

    function invite:DoClick()
        gangs.openInviteList()
    end

    function self:UpdateToolbar()
        local gang = gangs.getMyGang()
        if not gang then return end

        invite:SetVisible(gang:HasPermission(LocalPlayer():SteamID64(), 'invite'))
    end

    self:UpdateToolbar()

    local search = bar:Add('Panel')
    search:Dock(FILL)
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
    entry:SetInfo('Поиск участников...', vg.font('Actay', 'Light', 16), 0, color_white)
    function entry:Paint() end

    local tab = self
    local startText = entry.textEntry.startText

    entry.textEntry:SetUpdateOnType(true)

    function entry.textEntry:OnValueChange(value)
        if value == startText then value = '' end

        tab.filter = vg.utf8.lower(value)
        tab:PopulateMembers()
    end
end

function PANEL:AddMembers()
    local scroll = self.left:Add('vg.scrollPanel')
    scroll:Dock(FILL)
    scroll:SetGap(sh(8))

    self.scroll = scroll
    self:PopulateMembers()
end

function PANEL:PopulateMembers()
    local scroll = self.scroll
    scroll.canvas:Clear()

    local gang = gangs.getMyGang()
    if not gang then return end

    local list = {}
    for sid, member in pairs(gang:GetMembers()) do
        local name = vg.utf8.lower(member.name or '')

        if self.filter ~= '' and not string.find(name, self.filter, 1, true) then continue end

        local online = IsValid(player.GetBySteamID64(sid))
        list[#list + 1] = { sid = sid, member = member, online = online }
    end

    table.sort(list, function(a, b)
        local ra = gang:GetMemberRank(a.sid)
        local rb = gang:GetMemberRank(b.sid)

        local oa = ra and ra.order or 0
        local ob = rb and rb.order or 0

        if oa ~= ob then return oa > ob end
        if a.online ~= b.online then return a.online end

        return (a.member.name or '') < (b.member.name or '')
    end)

    for i = 1, #list do
        local panel = scroll:Add('vg.gangs.member')
        panel:Dock(TOP)
        panel:SetTall(sh(72))
        panel:SetGap(sh(8))
        panel:SetMember(gang, list[i].sid)
    end
end

local EMPTY = 'Описание ещё не заполнено.'

local function descriptionOf(entry)
    local value = entry:GetValue()

    return value == EMPTY and '' or value
end

function PANEL:AddDescription()
    local panel = self:Add('Panel')
    panel:Dock(RIGHT)
    panel:SetWide(sh(338))
    panel:Padding(sh(26), sh(30), sh(26), sh(26))
    function panel:Paint(w, h)
        roundedBox(14, 0, 0, w, h, vg.color('FFFFFF', 3))
    end

    local title = panel:Add('vg.label')
    title:Dock(TOP)
    title:SetInfo('Описание банды', vg.font('Actay Wide', 'Bd', 22))
    title:SetGap(sh(18))

    local tab = self
    local canEdit = gangs.getMyGang():HasPermission(LocalPlayer():SteamID64(), 'editGang')

    do
        local save = panel:Add('vg.button')
        save:Dock(BOTTOM)
        save:SetTall(sh(46))
        save:SetRounded(8)
        save:SetAlignment(vg.ALIGN_PANEL_CENTER)
        save:SetInfo(vg.font('Actay', 'Light', 14), 'Сохранить описание')
        save:SetLerped({
            default = vg.color('D9D9D9', 6),
            hovered = vg.color('D9D9D9', 10)
        })
        save:SetLerped({
            default = vg.color('FFFFFF', 50),
            hovered = vg.color('FFFFFF')
        }, 'info')
        save:HandleAppearance(false)

        function save:DoClick()
            local gang = gangs.getMyGang()
            if not gang or not gang:HasPermission(LocalPlayer():SteamID64(), 'editGang') then return end

            local text = vg.utf8.sub(descriptionOf(tab.content), 1, 512)

            tab.shownDescription = text

            net.Start('vg.gangs.setDescription')
                net.WriteString(text)
            net.SendToServer()
        end

        self.descriptionSave = save
    end

    local content = panel:Add('vg.textEntry')
    content:Dock(FILL)
    content:SetInfo(canEdit and EMPTY or '', vg.font('Actay', 'Light', 14), 0, color_white)
    function content:Paint() end

    content.textEntry:SetMultiline(true)
    content.textEntry:SetVerticalScrollbarEnabled(true)
    content.textEntry:SetEditable(canEdit)
    content.textEntry:SetKeyboardInputEnabled(canEdit)

    self.content = content

    self:UpdateDescription(true)
end

function PANEL:UpdateDescription(force)
    local entry = self.content
    local gang = gangs.getMyGang()
    local canEdit = gang and gang:HasPermission(LocalPlayer():SteamID64(), 'editGang') or false

    entry.textEntry:SetEditable(canEdit)
    entry.textEntry:SetKeyboardInputEnabled(canEdit)
    self.descriptionSave:SetVisible(canEdit)

    if self.canEditDescription ~= canEdit then
        self.canEditDescription = canEdit
        force = true
        if not canEdit then entry.textEntry:KillFocus() end
    end

    if canEdit and not force and (entry.textEntry:HasFocus() or descriptionOf(entry) ~= self.shownDescription) then return end

    local text = gang and gang:GetDescription() or ''

    if text == self.shownDescription and not force then return end

    self.shownDescription = text
    entry:SetValue(text == '' and EMPTY or text)
end

function PANEL:SetTabID(id)
    self.tabID = id
end

vgui.Register('vg.gangs.tab.main', PANEL, 'Panel')

