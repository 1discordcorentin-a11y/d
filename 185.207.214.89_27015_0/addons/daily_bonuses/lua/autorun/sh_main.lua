-- oink.industries
-- lua source: addons/daily_bonuses/lua/autorun/sh_main.lua
local PLAYER = FindMetaTable('Player')

function PLAYER:GetDailyBonuses(day)
    return {
        day = 1,
        time = os.date('%d.%m.%y'),

    } 
    -- return self:GetNetVar('daily.bonus')
end

DAILY_BONUSES = DAILY_BONUSES or {}
DAILY_BONUSES.awards = {}

local bonus = DAILY_BONUSES

function bonus:Create(name, icon, func, requiresIGS)
    local path = 'daily_bonus/'
    self.awards[#self.awards + 1] = {
        name = name,
        icon = path..icon,
        func = func,
        requiresIGS = requiresIGS,
    }
    return self
end

function bonus:GetAwards()
    return self.awards
end

bonus
    :Create({'25.000', '$'}, 'malo_deneg.png', function(pl)
        if pl.AddMoney then
            DarkRP.notify(pl, 0, 4, "Вы получили 25.000$ с ежедневного бонуса!")
            pl:AddMoney(25000)
        end
    end)
    :Create({'100', 'Рублей'}, 'rubles.png', function(pl)
        DarkRP.notify(pl, 0, 4, "Вы получили 100 Рублей с ежедневного бонуса!")
        pl:AddIGSFunds(100, "Ежедневная")
    end, true)
    :Create({'10', 'Топлива УДАЧИ'}, 'luckyfuel.png', function(pl)
        DarkRP.notify(pl, 0, 4, "Вы получили 10 Топлива Удачи с ежедневного бонуса!")
        pl:AddLuckyFuel(10)
    end)
    :Create({'50.000', '$'},'sredne_deneg.png', function(pl)
        DarkRP.notify(pl, 0, 4, "Вы получили 50.000$ с ежедневного бонуса!")
        pl:AddMoney(50000)
    end)
    :Create({'75.000', '$'}, 'sredne_deneg.png', function(pl)
        if pl.AddMoney then
            DarkRP.notify(pl, 0, 4, "Вы получили 75.000$ с ежедневного бонуса!")
            pl:AddMoney(75000)
        end
    end)
    :Create({'100.000', '$'}, 'mnogo_deneg.png', function(pl)
        if pl.AddMoney then
            DarkRP.notify(pl, 0, 4, "Вы получили 100.000$ с ежедневного бонуса!")
            pl:AddMoney(100000)
        end
    end)
    :Create({'Случайный', 'Скин/Оружие'}, 'prize.png', function(pl)
        --pl:ChatPrint('поздравляю!')
        DarkRP.notify(pl, 0, 4, "Ожидайте... подбираем для вас приз!")

        local sid = pl:SteamID()
        local timerName = "daily_give7_day_" .. sid

        timer.Simple(10, function()
            timer.Create(timerName, 2, 0, function()
                local playe = player.GetBySteamID(sid)
                if not IsValid(playe) then return end

                local inventory = playe:GetNetVar("PlayerCraftsInventory")
                if not inventory then return end

                local pool = {"dumbbell","shadow_set","jason","anim_set","rio","ryuko_matoi","bunny_girl","walter_white","blonde_girl","adam","snoop_dogg","spacesuit","big_baby_tape"}

                local available = {}
                for _, uid in ipairs(pool) do
                    if not playe:HasMCraftsItem(uid) then
                        available[#available + 1] = uid
                    end
                end

                if #available > 0 then
                    local rewardUID = available[math.random(#available)]
                    local rewardData = MCrafts.GetById(rewardUID)

                    if rewardData then
                        DarkRP.notify(playe, 0, 4, "Вы получили " .. rewardData.name .. " с ежедневного бонуса!")
                        playe:GiveMCraftsItem(rewardUID)
                    else
                        DarkRP.notify(playe, 1, 4, "Ошибка при получении награды.")
                    end
                else
                    DarkRP.notify(playe, 0, 4, "Вы получили 500 Рублей вместо предмета (у вас уже все есть)!")
                    playe:AddIGSFunds(500)
                end

                timer.Remove(timerName)
            end)
        end)
        --[[
        9. Гантелька
        11. Набор организации Тень
        22. Джейсон
        23. Набор анимаций
        24. Рио
        25. Рюко Матой
        27. Девочка зайка
        30. Уолтер Вайт
        31. Сочная Блондинка
        45. Адам
        47. Snoop Dogg
        57. Spacesuit
        58. BigBabyTape
        ]]
    end, true)
