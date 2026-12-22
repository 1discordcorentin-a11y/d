-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/scoreboard/vgui/player_cl.lua
local sh = vg.screenScale
local rowHeight = 36

local commands = {
    {'Невидимка', 'J', function()
        RunConsoleCommand('ba', 'cloak')
    end},
    {'Выдать оружие', 'i', function()
        OpenGiveWeapon()
    end},
    {'Следить', 'p', function(ply)
        RunConsoleCommand('ba', 'spectate', ply:SteamID())
    end},
    {'Тп к себе', 'M', function(ply)
        RunConsoleCommand('ba', 'tp', ply:SteamID())
    end},
    {'Тп к игроку', 'M', function(ply)
        RunConsoleCommand('ba', 'goto', ply:SteamID())
    end},
    {'Выдать бан', 'p', function(ply)
        local steamID = ply:SteamID()

        ui.StringRequest('Бан', 'По какой причине вы хотите выдать блокировку ' .. ply:Name() .. '?', '', function(reason)
            ui.StringRequest('Время блокировки', 'Используйте единицы: mi (минуты), h (часы), d (дни), w (недели), mo (месяца)', '', function(time)
                RunConsoleCommand('ba', 'ban', steamID, time, reason)
            end)
        end)
    end},
}

local function icon(name, color)
    return {vg.material('icon16/' .. name), vg.color(color)}
end

local user = icon('fa7-solid_user', 'D1D5DB')
local moderator = icon('bitcoin-icons_shield-filled', '60A5FA')
local admin = icon('majesticons_shield-plus', 'A78BFA')

local badges = {
    ['user'] = user,
    ['qqvx'] = user,
    ['superadmin'] = icon('mingcute_linux-fill', 'FF5C5C'),
    ['vip'] = icon('ant-design_star-filled', 'FFD43B'),
    ['qmenu'] = icon('props-ca-1', '7DD3FC'),
    ['qmenu+'] = icon('props-ca-2', 'FFFFFF'),
    ['dmoderator'] = moderator,
    ['dadmin'] = moderator,
    ['helper'] = moderator,
    ['dsadmin'] = moderator,
    ['moder'] = moderator,
    ['curator'] = admin,
    ['sponsor'] = admin,
    ['admin'] = admin,
    ['sadmin'] = icon('bi_award-fill', 'F472B6'),
    ['stadmin'] = icon('fa7-solid_medal', 'FB923C'),
    ['operator'] = icon('reicon_medal-star-duotone', 'FDA4AF'),
    ['support'] = icon('griddy-icons_support-filled', '2DD4BF'),
    ['gladmin'] = icon('mdi_medal', 'E879F9'),
    ['stcurator'] = icon('bi_lightning-charge-fill', '67E8F9'),
    ['gl.curator'] = icon('fluent_flash-add-20-filled', '22D3EE'),
    ['spectator'] = icon('fa-solid_asterisk', 'FBBF24'),
    ['sudoroot'] = icon('basil_diamond-solid', 'F43F5E'),
    ['root'] = icon('griddy-icons_console-filled', 'EF4444'),
    ['superadmin-d'] = icon('bxs_dollar-circle', '4ADE80'),
    ['globalelite'] = icon('bx_world', '818CF8'),
    ['thenotorious'] = icon('fa7-solid_money-check-alt', '86EFAC'),
}

local function getNameColor(ply)
    local playTime = ply:GetPlayTime()

    if playTime > 3600 * 1000 then
        return vg.color('FF6666')
    end

    if playTime > 3600 * 300 then
        return vg.color('FFE319')
    end

    return color_white
end

local function CleanUTF8(text)
    if not text or text == "" then return "" end

    local result = {}
    local i = 1
    local len = #text

    while i <= len do
        local byte = string.byte(text, i)

        if byte < 128 then
            table.insert(result, string.char(byte))
            i = i + 1
        elseif byte >= 194 and byte <= 223 then
            if i + 1 <= len then
                local byte2 = string.byte(text, i + 1)
                if byte2 >= 128 and byte2 <= 191 then
                    table.insert(result, string.sub(text, i, i + 1))
                    i = i + 2
                else
                    i = i + 1
                end
            else
                i = i + 1
            end
        elseif byte >= 224 and byte <= 239 then
            if i + 2 <= len then
                local byte2 = string.byte(text, i + 1)
                local byte3 = string.byte(text, i + 2)
                if byte2 >= 128 and byte2 <= 191 and byte3 >= 128 and byte3 <= 191 then
                    table.insert(result, string.sub(text, i, i + 2))
                    i = i + 3
                else
                    i = i + 1
                end
            else
                i = i + 1
            end
        elseif byte >= 240 and byte <= 244 then
            if i + 3 <= len then
                local byte2 = string.byte(text, i + 1)
                local byte3 = string.byte(text, i + 2)
                local byte4 = string.byte(text, i + 3)
                if byte2 >= 128 and byte2 <= 191 and byte3 >= 128 and byte3 <= 191 and byte4 >= 128 and byte4 <= 191 then
                    table.insert(result, string.sub(text, i, i + 3))
                    i = i + 4
                else
                    i = i + 1
                end
            else
                i = i + 1
            end
        else
            i = i + 1
        end
    end

    return table.concat(result)
end

local function drawRainbowText(text, font, x, y)
    surface.SetFont(font)
    surface.SetTextPos(x, y)

    for i = 1, string.utf8len(text) do
        surface.SetTextColor(HSVToColor((CurTime() + i) * 40 % 360, 1, 1))
        surface.DrawText(string.utf8sub(text, i, i))
    end
end

local function addColumn(parent, x, text, font)
    local column = parent:Add('vg.label')
    column:SetInfo(text, font)
    column:SetX(sh(x) - column:GetWide() / 2)
    column:CenterVertical()

    return column
end

local function addButton(parent, text, func)
    local button = parent:Add('vg.button')
    button:Dock(LEFT)
    button:SetGap(sh(4))
    button:SetInfo(vg.font('GmodRP HUD', 'Bold', 12), text)
    button:SetAlignment(vg.ALIGN_PANEL_CENTER)
    button:SetPadding(sh(28))
    button:SizeToContentsX()
    button:SetRounded(2)

    button:SetLerped({
        default = vg.color('FFFFFF', 24),
        hovered = color_white
    })

    button:SetLerped({
        default = color_white,
        hovered = parent.color
    }, 'info')

    function button:DoClick()
        func()
    end
end

local PANEL = {}

function PANEL:Init()
    self:SetRounded(4)
    self:SetTall(sh(rowHeight))
end

function PANEL:SetPlayer(ply)
    self.player = ply

    local font = vg.font('GmodRP HUD', 'Bold', 16)

    local color = ply:GetJobColor()
    local hex = vg.colorToHex(color)

    self:SetLerped({
        default = vg.color(hex),
        hovered = vg.color(hex, 70)
    })

    local panel = self:Add('Panel')
    panel:Dock(TOP)
    panel:SetGap(sh(10))
    panel:SetTall(sh(rowHeight))
    panel:Padding(sh(4), sh(4), sh(12), sh(4))
    panel:SetMouseInputEnabled(false)

    local avatar = panel:Add('AvatarImage')
    avatar:Dock(LEFT)
    avatar:SetGap(sh(10))
    avatar:SetWide(sh(24))
    avatar:SetPlayer(ply, 64)

    local badge = panel:Add('vg.icon')
    badge:Dock(LEFT)
    badge:SetGap(sh(10))
    badge:SetWide(sh(24))

    local rank = badges[ply:GetUserGroup()] or badges.user

    badge:SetIcon(rank[1])
    badge:SetColor(rank[2])
    badge:SetIconSize({w = sh(24), h = sh(24)})

    local name = CleanUTF8(ply:Name())
    local nameColor = getNameColor(ply)
    local gmodrpPlus = false

    local nameW, nameH = vg.getTextSize(name, font)

    local namePanel = panel:Add('Panel')
    namePanel:Dock(LEFT)
    namePanel:SetWide(nameW)

    function namePanel:Paint(_, h)
        if gmodrpPlus then
            drawRainbowText(name, font, 0, h / 2 - nameH / 2)
            return
        end

        draw.SimpleText(name, font, 0, h / 2, nameColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    if gmodrpPlus then
        local gmodrp = panel:Add('Panel')
        gmodrp:SetPos(sh(198), 0)
        gmodrp:SetSize(vg.getTextSize('GmodRP+', font), sh(rowHeight))

        function gmodrp:Paint(_, h)
            draw.SimpleText('GmodRP+', font, 0, h / 2, HSVToColor(185, math.abs(math.sin(RealTime() * 6)), 1), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    addColumn(panel, 376, ply:GetJobName(), font)

    local gang = ply.GetGangName and ply:GetGangName()
    if gang then
        addColumn(panel, 565, gang, font):SetColor(ply:GetGangColor())
    end

    local time = panel:Add('vg.label')
    time:SetInfo(ba.str.FormatTime(ply:GetPlayTime()), font)
    time:SetX(sh(753))
    time:CenterVertical()

    if ply.GetLevel then
        local level = panel:Add('vg.label')
        level:Dock(RIGHT)
        level:SetInfo(ply:GetLevel(), font)
    end

    self:AddActions(ply)
end

function PANEL:AddActions(ply)
    local teamColor = ply:GetJobColor()

    local panel = self:Add('Panel')
    panel:Dock(TOP)
    panel:Margin(sh(4))
    panel:SetTall(sh(30))
    panel.color = teamColor

    local rank = ply:GetUserGroup()
    local products = ply:GetNetVar('mb_products') or {}
    local extensions = ply:GetNetVar('mb_extensions') or {}
    local rankText = rank

    if products['qmenu+'] or extensions['qmenu+'] then
        rankText = rank .. ' с qmenu+'
    elseif products['qmenu'] or extensions['qmenu'] then
        rankText = rank .. ' с qmenu'
    end

    addButton(panel, 'Ранг: ' .. rankText, function()
        SetClipboardText(rank)
    end)

    local ownStats = ply == LocalPlayer() and (ply:IsAdmin() or freports.config.WhoCanReceiveReports[rank] == true)
    addButton(panel, ownStats and 'Моя статистика' or 'Профиль', function()
        if ownStats then
            RunConsoleCommand('repstats', ply:SteamID64())
        else
            gui.OpenURL('https://steamcommunity.com/profiles/' .. ply:SteamID64())
        end
    end)

    local steamID = ply:SteamID()
    addButton(panel, steamID, function()
        SetClipboardText(steamID)
    end)

    local client = LocalPlayer()
    local qmenuPlus = (client:GetNetVar('mb_products') or {})['qmenu+'] or (client:GetNetVar('mb_extensions') or {})['qmenu+']

    for _, v in ipairs(commands) do
        if not client:HasFlag(v[2]) and not (v[2] == 'i' and qmenuPlus) then continue end

        addButton(panel, v[1], function()
            if not IsValid(ply) then return end

            v[3](ply)
        end)
    end
end

function PANEL:DoClick()
    self.opened = not self.opened

    self:SizeTo(self:GetWide(), sh(self.opened and rowHeight + 45 or rowHeight), 0.2)
end

function PANEL:Think()
    if IsValid(self.player) then return end

    self:Remove()
end

function PANEL:PaintOver(w)
    vg.roundedBox(0, 0, sh(rowHeight + 2), w, 1, vg.color('D9D9D9', 16))
end

vgui.Register('vg.scoreboard.player', PANEL, 'vg.button')

