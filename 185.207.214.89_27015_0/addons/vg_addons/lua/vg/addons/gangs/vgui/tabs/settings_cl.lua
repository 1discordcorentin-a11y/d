-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/vgui/tabs/settings_cl.lua
local gangs = vg.addons.gangs
local config = gangs.config

local sh = vg.screenScale

local roundedBox = vg.roundedBox

local PERMS = {
    invite = 'Приглашение игроков',
    kick = 'Исключение игроков',
    setRank = 'Выдача рангов',
    withdraw = 'Снятие из казны',
    manageRanks = 'Редактирование рангов',
    editGang = 'Изменение названия',
    open = 'Открытие / закрытие',
    upgrades = 'Покупка улучшений',
    shop = 'Покупка в магазине',
}

local PANEL = {}

function PANEL:Init()
    self.me = LocalPlayer():SteamID64()

    self:AddToolbar()
    self:AddPersonal()

    local panel = self:Add('Panel')
    panel:Dock(FILL)
    panel:Margin(0, sh(12))

    self.ranks = panel:Add('vg.scrollPanel')
    self.ranks:Dock(LEFT)
    self.ranks:SetWide(sh(644))
    self.ranks:Margin(0, 0, sh(10))
    self.ranks:SetGap(sh(10))

    self.editor = panel:Add('Panel')
    self.editor:Dock(FILL)
    function self.editor:Paint(w, h)
        roundedBox(10, 0, 0, w, h, vg.color('FFFFFF', 3))
    end

    self:SelectRank(self:DefaultRankID())
end

function PANEL:OnRefresh()
    if IsValid(self.toggle) then
        self.toggle:Refresh()
    end

    self:RefreshPersonal()
    self:RefreshToolbar()

    local gang = gangs.getMyGang()
    if not gang then return end

    if not gang:GetRank(self.currentRank) then
        self.currentRank = self:DefaultRankID()
        self.rankState = nil
    end

    if self:RankState() == self.rankState then return end

    if IsValid(self.rankEntry) and self.rankEntry:HasHierarchicalFocus() then
        self:PopulateRanks()

        return
    end

    self:SelectRank(self.currentRank)
end

function PANEL:RankState()
    local gang = gangs.getMyGang()
    if not gang then return '' end

    local ranks = gang:GetRanks()
    local parts = { self.currentRank or '' }

    for i = 1, #ranks do
        local rank = ranks[i]

        parts[#parts + 1] = table.concat({ rank.id, gang:GetRankName(rank), rank.order, rank.permissions }, '\2')
    end

    return table.concat(parts, '\1')
end

function PANEL:DefaultRankID()
    local gang = gangs.getMyGang()
    local ranks = gang:GetRanks()

    for i = 1, #ranks do
        if ranks[i].id ~= config.getOwnerRank().id then
            return ranks[i].id
        end
    end

    return ranks[1] and ranks[1].id
end

function PANEL:ToolbarState()
    local gang = gangs.getMyGang()
    if not gang then return '' end

    local me = self.me

    return table.concat({
        gang:GetName(),
        gang:HasPermission(me, 'editGang') and 1 or 0,
        gang:HasPermission(me, 'open') and 1 or 0,
        gang:IsOwner(me) and 1 or 0,
        gang:GetUpgradeLevel(config.upgrades.LOGO),
    }, '\1')
end

function PANEL:RefreshToolbar()
    if IsValid(self.nameEntry) and self.nameEntry:HasHierarchicalFocus() then return end

    local state = self:ToolbarState()
    if state == self.toolbarState then return end

    self:AddToolbar()
end

function PANEL:AddToolbar()
    local gang = gangs.getMyGang()
    local me = self.me
    local tab = self

    self.toolbarState = self:ToolbarState()
    self.toggle = nil
    self.nameEntry = nil

    local bar = self.bar
    if IsValid(bar) then
        bar:Clear()
    else
        bar = self:Add('Panel')
        bar:Dock(TOP)
        bar:SetTall(sh(64))

        self.bar = bar
    end

    if gang:HasPermission(me, 'editGang') then
        local panel = bar:Add('Panel')
        panel:Dock(LEFT)
        panel:SetWide(sh(233))
        panel:SetGap(sh(12))
        panel:Padding(sh(16))
        function panel:Paint(w, h)
            roundedBox(12, 0, 0, w, h, vg.color('FFFFFF', 3))
        end

        local info = panel:Add('Panel')
        info:Dock(FILL)

        local title = info:Add('vg.label')
        title:Dock(TOP)
        title:Margin(4)
        title:SetInfo('Название банды (от ' .. config.minNameLen .. ' до ' .. config.maxNameLen .. ' символов)', vg.font('Actay', 'Light', 12))
        title:SetColor(vg.color('FFFFFF', 50))

        local entry = info:Add('vg.textEntry')
        entry:Dock(FILL)
        entry:SetInfo(gang:GetName(), vg.font('Actay Wide', 'Bd', 16), 0, color_white)
        function entry:Paint() end

        tab.nameEntry = entry

        local confirm = panel:Add('vg.button')
        confirm:Dock(RIGHT)
        confirm:SetWide(sh(30))
        confirm:SetInfo(vg.color('34AAFF'), vg.material('gangs/material-symbols_check-rounded'), sh(16))
        confirm:SetAlignment(vg.ALIGN_PANEL_CENTER)

        confirm:SetLerped({
            default = vg.color('34AAFF', 8),
            hovered = vg.color('34AAFF', 16)
        })

        function confirm:DoClick()
            net.Start('vg.gangs.rename')
                net.WriteString(string.Trim(entry:GetValue()))
            net.SendToServer()
        end
    end

    if gang:HasPermission(me, 'editGang') and gang:GetUpgradeLevel(config.upgrades.LOGO) > 0 then
        local avatar = bar:Add('vg.button')
        avatar:Dock(LEFT)
        avatar:SetWide(sh(275))
        avatar:SetGap(sh(12))
        avatar:SetRounded(12)
        avatar:SetInfo(vg.material('gangs/material-symbols_image-rounded'), sh(20), sh(12), vg.font('Actay Wide', 'Bd', 18), 'Изменить аватарку')
        avatar:SetAlignment(vg.ALIGN_PANEL_CENTER)

        avatar:SetLerped({
            default = vg.color('FFFFFF', 3),
            hovered = vg.color('FFFFFF', 6)
        })

        avatar:SetLerped({
            default = vg.color('FFFFFF', 50),
            hovered = vg.color('FFFFFF')
        }, 'info')
        avatar:HandleAppearance(false)

        function avatar:DoClick()
            ui.StringRequest('Аватарка банды', 'Вставьте прямую ссылку на PNG/JPG или ссылку на выбранное изображение Imgur:', gangs.getMyGang():GetAvatar() or '', function(text)
                local url, reason = gangs.normalizeAvatarURL(text)
                if not url then
                    notification.AddLegacy(reason, NOTIFY_ERROR, 5)
                    return
                end

                local function save()
                    net.Start('vg.gangs.setAvatar')
                        net.WriteString(url)
                    net.SendToServer()
                end

                if url == '' then
                    save()
                    return
                end

                http.Fetch(url, function(body, _, _, code)
                    if code ~= 200 or not gangs.isAvatarImage(body) then
                        notification.AddLegacy('По ссылке не удалось получить PNG/JPG изображение.', NOTIFY_ERROR, 5)
                        return
                    end
                    save()
                end, function()
                    notification.AddLegacy('Не удалось загрузить изображение по ссылке.', NOTIFY_ERROR, 5)
                end)
            end)
        end
    end

    if gang:IsOwner(me) then
        local delete = bar:Add('vg.button')
        delete:Dock(RIGHT)
        delete:SetWide(sh(64))
        delete:SetGap(sh(12))
        delete:SetRounded(12)
        delete:SetInfo(vg.material('gangs/tabler_trash-filled'), sh(24))
        delete:SetAlignment(vg.ALIGN_PANEL_CENTER)

        delete:SetLerped({
            default = vg.color('8F0000', 8),
            hovered = vg.color('8F0000', 24)
        })

        function delete:DoClick()
            ui.BoolRequest('Распустить банду', 'Банда будет удалена навсегда. ' .. config.cooldownText(), function(b)
                if not b then return end

                net.Start('vg.gangs.disband')
                net.SendToServer()
            end)
        end
    end

    if gang:HasPermission(me, 'open') then
        local toggle = bar:Add('vg.button')
        toggle:Dock(RIGHT)
        toggle:SetWide(sh(64))
        toggle:SetRounded(12)
        toggle:SetAlignment(vg.ALIGN_PANEL_CENTER)

        function toggle:Refresh()
            local open = gangs.getMyGang():GetOpen()

            self:ClearInfo()
            self:SetInfo(open and vg.material('gangs/uim_unlock') or vg.material('gangs/uim_lock'), sh(24))

            local hex = open and '1B620D' or '8F0000'
            self:SetLerped({
                default = vg.color(hex, 8),
                hovered = vg.color(hex, 24)
            })
        end

        function toggle:DoClick()
            net.Start('vg.gangs.setOpen')
            net.SendToServer()
        end

        toggle:Refresh()
        self.toggle = toggle
    end
end

function PANEL:AddPersonal()
    local panel = self:Add('Panel')
    panel:Dock(TOP)
    function panel:Paint(w, h)
        roundedBox(12, 0, 0, w, h, vg.color('FFFFFF', 3))
    end

    function panel:PerformLayout(w, h)
        if not IsValid(self.toggle) then return end

        self.toggle:SetPos(w - sh(22) - self.toggle:GetWide(), h * 0.5 - self.toggle:GetTall() * 0.5)
    end

    self.personal = panel

    self:RefreshPersonal()
end

function PANEL:RefreshPersonal()
    local panel = self.personal
    if not IsValid(panel) then return end

    panel:Clear()
    panel.toggle = nil

    local gang = gangs.getMyGang()
    if not gang or not gang:HasShopItem(config.shop.SKIN) then
        panel:SetVisible(false)

        return
    end

    panel:SetVisible(true)
    panel:SetTall(sh(52))
    panel:Margin(0, sh(12), 0, 0)
    panel:Padding(sh(22), sh(16), sh(22), sh(16))

    local label = panel:Add('vg.label')
    label:Dock(LEFT)
    label:SetGap(sh(10))
    label:SetInfo('Скин банды', vg.font('Actay Wide', 'Bd', 16))

    local hint = panel:Add('vg.label')
    hint:Dock(LEFT)
    hint:SetInfo('Заменяет вашу модель на скин банды', vg.font('Actay', 'Light', 14))
    hint:SetColor(vg.color('FFFFFF', 50))

    local toggle = panel:Add('vg.checkBox')
    toggle:SetSize(sh(32), sh(18))

    toggle:SetLerped({
        default = vg.color('D9D9D9', 6),
        hovered = vg.color('D9D9D9', 10),
        selected = vg.color('34AAFF')
    })

    toggle:SetLerped({
        default = vg.color('FFFFFF', 20),
        hovered = vg.color('FFFFFF', 30),
        selected = vg.color('FFFFFF')
    }, 'circle')

    toggle:SetValue(gang:IsSkinEnabled(self.me))

    function toggle:OnChange(value)
        net.Start('vg.gangs.setSkin')
            net.WriteBool(value)
        net.SendToServer()
    end

    panel.toggle = toggle
end

function PANEL:PopulateRanks()
    self.ranks.canvas:Clear()

    local gang = gangs.getMyGang()
    local ranks = table.Copy(gang:GetRanks())

    table.sort(ranks, function(a, b)
        return a.order > b.order
    end)

    local counts = {}
    for _, member in pairs(gang:GetMembers()) do
        counts[member.rank] = (counts[member.rank] or 0) + 1
    end

    for i = 1, #ranks do
        self:AddRank(gang, ranks[i], counts[ranks[i].id] or 0)
    end

    if gang:HasPermission(self.me, 'manageRanks') then
        self:AddCreateRank(gang)
    end
end

function PANEL:AddCreateRank(gang)
    local panel = self.ranks:Add('vg.button')
    panel:Dock(TOP)
    panel:SetTall(sh(52))
    panel:SetRounded(10)
    panel:SetAlignment(vg.ALIGN_PANEL_CENTER)
    panel:SetInfo(vg.material('gangs/ic_baseline-plus'), sh(18), sh(10), vg.font('Actay Wide', 'Bd', 16), 'Создать ранг')
    panel:SetLerped({
        default = vg.color('FFFFFF', 3),
        hovered = vg.color('34AAFF', 10)
    })
    panel:SetLerped({
        default = vg.color('FFFFFF', 50),
        hovered = vg.color('34AAFF')
    }, 'info')
    panel:HandleAppearance(false)

    function panel:DoClick()
        net.Start('vg.gangs.createRank')
        net.SendToServer()
    end
end

function PANEL:AddRankAction(parent, icon, onClick)
    local button = parent:Add('vg.button')
    button:Dock(RIGHT)
    button:SetWide(sh(28))
    button:Margin(sh(6))
    button:SetRounded(6)
    button:SetInfo(icon, sh(16))
    button:SetAlignment(vg.ALIGN_PANEL_CENTER)
    button:SetLerped({
        default = vg.color('FFFFFF', 50),
        hovered = vg.color('FFFFFF')
    }, 'info')
    button:HandleAppearance(false)

    button.Paint = nil
    button.DoClick = onClick
end

function PANEL:AddRank(gang, rank, count)
    local panel = self.ranks:Add('vg.button')
    panel:Dock(TOP)
    panel:SetTall(sh(64))
    panel:SetGap(sh(10))
    panel:SetRounded(10)
    panel:Padding(sh(22))
    panel:SetLerped({
        default = vg.color('FFFFFF', 3),
        hovered = vg.color('FFFFFF', 5),
        selected = vg.color('34AAFF', 10)
    })

    panel:SetSelected(self.currentRank == rank.id)

    local name = panel:Add('vg.label')
    name:Dock(LEFT)
    name:SetGap(sh(10))
    name:SetInfo(gang:GetRankName(rank), vg.font('Actay Wide', 'Bd', 18))
    name:SetMouseInputEnabled(false)

    local members = panel:Add('vg.label')
    members:Dock(LEFT)
    members:SetInfo('( ' .. count .. ' чел. )', vg.font('Actay', 'Light', 14))
    members:SetColor(vg.color('FFFFFF', 50))
    members:SetMouseInputEnabled(false)

    local me = self.me
    local isOwnerRank = rank.id == config.getOwnerRank().id
    local isDefaultRank = rank.id == config.getDefaultRank().id
    local canManage = gang:HasPermission(me, 'manageRanks') and gang:CanAssignRank(me, rank)

    if canManage and not isOwnerRank then
        local actions = panel:Add('Panel')
        actions:Dock(RIGHT)
        actions:SetWide(sh(28) * 3 + sh(6) * 2)

        self:AddRankAction(actions, vg.material('gangs/grmdi_arrow-up-bold'), function()
            net.Start('vg.gangs.moveRank')
                net.WriteString(rank.id)
                net.WriteBool(true)
            net.SendToServer()
        end)

        self:AddRankAction(actions, vg.material('gangs/grmdi_arrow-down-bold'), function()
            net.Start('vg.gangs.moveRank')
                net.WriteString(rank.id)
                net.WriteBool(false)
            net.SendToServer()
        end)

        if not isDefaultRank then
            self:AddRankAction(actions, vg.material('gangs/tabler_trash-filled'), function()
                ui.BoolRequest('Удалить ранг', 'Удалить ранг "' .. gang:GetRankName(rank) .. '"? Участники получат базовый ранг.', function(b)
                    if not b then return end

                    net.Start('vg.gangs.removeRank')
                        net.WriteString(rank.id)
                    net.SendToServer()
                end)
            end)
        end
    end

    local tab = self
    function panel:DoClick()
        tab:SelectRank(rank.id)
    end
end

function PANEL:SelectRank(id)
    self.currentRank = id

    self:PopulateRanks()
    self:AddEditor()

    self.rankState = self:RankState()
end

function PANEL:AddEditor()
    local editor = self.editor
    editor:Clear()
    editor:Padding(sh(28))

    self.rankEntry = nil

    local gang = gangs.getMyGang()
    local rank = gang:GetRank(self.currentRank)
    if not rank then return end

    local canManage = gang:HasPermission(self.me, 'manageRanks') and gang:CanAssignRank(self.me, rank)
    local isOwnerRank = rank.id == config.getOwnerRank().id

    local title = editor:Add('vg.label')
    title:Dock(TOP)
    title:SetGap(sh(18))
    title:SetInfo('Редактирование ранга', vg.font('Actay', 'Light', 16))
    title:SetColor(vg.color('FFFFFF', 50))

    if canManage then
        local panel = editor:Add('Panel')
        panel:Dock(TOP)
        panel:SetTall(sh(43))
        panel:SetGap(sh(18))
        panel:Padding(sh(10))
        function panel:Paint(w, h)
            roundedBox(10, 0, 0, w, h, vg.color('FFFFFF', 3))
        end

        local entry = panel:Add('vg.textEntry')
        entry:Dock(FILL)
        entry:Margin(0, 0, sh(8))
        entry:SetInfo(gang:GetRankName(rank), vg.font('Actay Wide', 'Bd', 14), 0, color_white)
        function entry:Paint() end

        self.rankEntry = entry

        local check = panel:Add('vg.button')
        check:Dock(RIGHT)
        check:SetWide(sh(22))
        check:SetRounded(4)
        check:SetInfo(vg.color('34AAFF'), vg.material('gangs/material-symbols_check-rounded'), sh(16))
        check:SetAlignment(vg.ALIGN_PANEL_CENTER)

        check:SetLerped({
            default = vg.color('34AAFF', 8),
            hovered = vg.color('34AAFF', 16)
        })

        function check:DoClick()
            net.Start('vg.gangs.editRank')
                net.WriteString(rank.id)
                net.WriteBool(false)
                net.WriteString(string.Trim(entry:GetValue()))
            net.SendToServer()
        end
    else
        local title = editor:Add('vg.label')
        title:Dock(TOP)
        title:SetGap(sh(18))
        title:SetInfo(gang:GetRankName(rank), vg.font('Actay Wide', 'Bd', 24))
    end

    local scroll = editor:Add('vg.scrollPanel')
    scroll:Dock(FILL)
    scroll:SetGap(sh(4))

    for _, perm in ipairs(config.permissions) do
        if not PERMS[perm] then continue end

        local panel = scroll:Add('Panel')
        panel:Dock(TOP)
        panel:SetTall(sh(33))
        panel:SetGap(sh(12))

        local info = panel:Add('Panel')
        info:Dock(TOP)
        info:SetTall(sh(20))

        local label = info:Add('vg.label')
        label:Dock(LEFT)
        label:SetInfo(PERMS[perm], vg.font('Actay', 'Light', 14))
        label:SetColor(vg.color('FFFFFF', 50))

        local toggle = info:Add('vg.checkBox')
        toggle:Dock(RIGHT)
        toggle:SetWide(sh(32))

        toggle:SetLerped({
            default = vg.color('D9D9D9', 6),
            hovered = vg.color('D9D9D9', 10),
            selected = vg.color('34AAFF')
        })

        toggle:SetLerped({
            default = vg.color('FFFFFF', 20),
            hovered = vg.color('FFFFFF', 30),
            selected = vg.color('FFFFFF')
        }, 'circle')

        local canManage = canManage and not isOwnerRank and gang:HasPermission(self.me, perm)

        toggle:SetValue(isOwnerRank or bit.band(rank.permissions, config.permissionBits[perm]) ~= 0)
        toggle:SetEnabled(canManage)

        function panel:PerformLayout(w, h)
            toggle:SetPos(w - toggle:GetWide(), h * 0.5 - toggle:GetTall() * 0.5)
        end

        function toggle:OnChange(value)
            if not canManage then
                self:SetValue(not value)
                return
            end

            local flag = config.permissionBits[perm]
            local mask = value and bit.bor(rank.permissions, flag) or bit.band(rank.permissions, bit.bnot(flag))

            net.Start('vg.gangs.editRank')
                net.WriteString(rank.id)
                net.WriteBool(true)
                net.WriteUInt(mask, #config.permissions)
            net.SendToServer()
        end

        local line = panel:Add('Panel')
        line:Dock(BOTTOM)
        line:Margin(sh(36), 0, sh(36))
        line:SetTall(1)
        function line:Paint(w, h)
            vg.roundedBox(0, 0, 0, w, h, vg.color('D9D9D9', 3))
        end
    end
end

function PANEL:SetTabID(id)
    self.tabID = id
end

vgui.Register('vg.gangs.tab.settings', PANEL, 'Panel')

