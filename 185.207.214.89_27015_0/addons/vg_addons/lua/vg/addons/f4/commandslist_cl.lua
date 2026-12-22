-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/f4/commandslist_cl.lua
if not GAMEMODE then return end

local sh = vg.screenScale

local function playerReason(title, command)
    return function()
        ui.PlayerRequest(function(target)
            ui.StringRequest(title, 'Введите причину', '', function(reason)
                if not IsValid(target) then return end

                cmd.Run(command, target:SteamID(), reason)
            end)
        end)
    end
end

local function moneyRequest(title, command)
    return function()
        local money = LocalPlayer():GetMoney()

        ui.NumberRequest(title, 'Введите сумму\nУ вас ' .. rp.FormatMoney(money), 2, 1, money, function(amount)
            cmd.Run(command, tostring(amount))
        end)
    end
end

local actions = {
    {
        {'Передать деньги', moneyRequest('Передать деньги', 'give')},
        {'Выбросить деньги', moneyRequest('Выбросить пачку денег', 'dropmoney')},
    },
    {
        {'Продать все двери', 'sellall'},
        {'Выбросить текущее оружие', 'drop'},
        {'Уволить человека', playerReason('Уволить игрока', 'demote')},
    },
    {
        {'Установить название профессии', function()
            ui.StringRequest('Установить название профессии', 'Введите новое название профессии', '', function(name)
                cmd.Run('job', name)
            end)
        end},
        {'Сменить ролевое имя', function()
            ui.StringRequest('Сменить ролевое имя', 'Введите новое ролевое имя (на английском)', '', function(name)
                cmd.Run('rpname', name)
            end)
        end},
        {'Случайное число', 'roll'},
        {'Бросить кубик', 'dice'},
        {'Вытащить карту', 'cards'},
        {'Подбросить монетку', 'coins'},
        {'Заказать убийство', function()
            ui.PlayerRequest(function(target)
                ui.StringRequest('Заказать убийство', 'Укажите цену за убийство (' .. rp.FormatMoney(rp.cfg.HitMinCost) .. ' - ' .. rp.FormatMoney(rp.cfg.HitMaxCost) .. ')', '', function(price)
                    if not IsValid(target) then return end

                    cmd.Run('hit', target:SteamID(), price)
                end)
            end)
        end},
    },
    {
        check = function(ply)
            return ply:IsCP()
        end,
        {'Объявить в розыск', playerReason('Объявить в розыск', 'want')},
        {'Снять розыск', function()
            local wanted = table.Filter(player.GetAll(), function(ply)
                return ply:IsWanted()
            end)

            ui.PlayerRequest(wanted, function(target)
                cmd.Run('unwant', target:SteamID())
            end)
        end},
        {'Запросить ордер на обыск', playerReason('Запросить ордер на обыск', 'warrant')},
    },
}

local PANEL = {}

function PANEL:Init()
    self.scroll = self:Add('vg.scrollPanel')
    self.scroll:SetGap(sh(8))

    function self.scroll:Paint()
        vg.paint.startPanel(self, false, true)
    end

    function self.scroll:PaintOver()
        vg.paint.endPanel(false, true)
    end

    self:AddActions()
end

function PANEL:AddButton(parent, action)
    local button = parent:Add('vg.button')
    button:SetInfo(vg.font('Montserrat', 'Bold', 18), action[1])
    button:SetAlignment(vg.ALIGN_PANEL_CENTER)
    button:SetRounded(4)

    button:SetLerped({
        default = vg.color('D9D9D9', 4),
        hovered = vg.color('FAC567', 24)
    })

    local callback = action[2]

    function button:DoClick()
        if isstring(callback) then
            cmd.Run(callback)
            return
        end

        callback()
    end

    return button
end

function PANEL:AddActions()
    local ply = LocalPlayer()

    for _, group in ipairs(actions) do
        if group.check and not group.check(ply) then continue end

        local count = #group
        local row

        for k, action in ipairs(group) do
            local isLeft = k % 2 == 1

            if isLeft then
                row = self.scroll:Add('Panel')
                row:Dock(TOP)
                row:SetTall(sh(63))
                row:SetGap(sh(8))
            end

            local button = self:AddButton(row, action)

            if not isLeft or k == count then
                button:Dock(FILL)
                continue
            end

            button:Dock(LEFT)
            button:SetGap(sh(8))

            function row:PerformLayout(w)
                button:SetWide((w - sh(8)) / 2)
            end
        end

        row:SetGap(sh(30))
    end
end

function PANEL:PerformLayout(w, h)
    self.scroll:SetPos(5, 5)
    self.scroll:SetSize(w - 10, h - 10)
end

vgui.Register('rp_commandlist', PANEL, 'Panel')

