-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/config/tasks_sh.lua
local gangs = vg.addons.gangs
local config = gangs.config

config.tasks = {
    enabled = true,

    cycle = 3 * 24 * 3600,
    activeCount = 6,

    pool = {
        {
            id = 1,
            title = 'Мет-барон',
            desc = 'Продайте мет 50 раз.',
            type = 'meth',
            goal = 50,
            reward = 1000
        },
        {
            id = 2,
            title = 'Кровавые деньги',
            desc = 'Заработайте 2 000 000 на денежных принтерах.',
            type = 'maniacMoney',
            goal = 2000000,
            reward = 2000
        },
        {
            id = 3,
            title = 'Криминальный стаж',
            desc = 'Проведите 90 часов за криминальными профессиями.',
            type = 'crimeTime',
            goal = 90 * 60,
            reward = 2500
        },
        {
            id = 5,
            title = 'Наёмный убийца',
            desc = 'Выполните 35 заказов на убийство.',
            type = 'hit',
            goal = 35,
            reward = 2000
        },
        {
            id = 6,
            title = 'Маньяк',
            desc = 'Убейте 70 человек на профессии маньяк.',
            type = 'maniacKill',
            goal = 70,
            reward = 1800
        },
        {
            id = 7,
            title = 'Старожил',
            desc = 'Проведите суммарно 120 часов на сервере.',
            type = 'playtime',
            goal = 120 * 60,
            reward = 3000
        },
        {
            id = 8,
            title = 'Медвежатник',
            desc = 'Взломайте 75 дверей отмычкой.',
            type = 'lockpick',
            goal = 75,
            reward = 900
        },
        {
            id = 9,
            title = 'Взломщик',
            desc = 'Взломайте 50 дверей кейпад-крякером.',
            type = 'keypad',
            goal = 50,
            reward = 1100
        },
        {
            id = 13,
            title = 'Меценат',
            desc = 'Задонатьте 900 рублей.',
            type = 'donate',
            goal = 900,
            reward = 2500
        },
    },
}

local lookup = {}

for i = 1, #config.tasks.pool do
    local task = config.tasks.pool[i]

    lookup[task.id] = task
end

function config.getTask(id)
    return lookup[id]
end

