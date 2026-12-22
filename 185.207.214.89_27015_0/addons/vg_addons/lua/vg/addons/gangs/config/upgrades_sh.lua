-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/config/upgrades_sh.lua
local gangs = vg.addons.gangs
local config = gangs.config

config.upgrades = {
    enabled = true,

    baseMaxBalance = 100000,

    MEMBERS = 1,
    INCOME = 2,
    VAULT = 3,
    LOGO = 4,

    list = {
        {
            id = 1,
            title = 'Больше мест',
            desc = 'Увеличивает лимит участников банды на 5 за уровень.',
            icon = 'gangs/fa7-solid_users',
            color = '34AAFF',
            levels = {
                { cost = 60000, value = 5 },
                { cost = 150000, value = 10 },
                { cost = 300000, value = 15 },
                { cost = 550000, value = 20 },
            },
        },
        {
            id = 2,
            title = '% с территории',
            desc = 'Повышает доход в казну за удержание территорий на 10% за уровень.',
            icon = 'gangs/discount-ca',
            color = 'FFB444',
            levels = {
                { cost = 100000, value = 10 },
                { cost = 250000, value = 20 },
                { cost = 500000, value = 30 },
            },
        },
        {
            id = 3,
            title = 'Казна',
            desc = 'Увеличивает максимальный объём казны банды.',
            icon = 'gangs/boxicons_safe-filled',
            color = 'FFE396',
            levels = {
                { cost = 60000, value = 100000 },
                { cost = 150000, value = 250000 },
                { cost = 300000, value = 400000 },
                { cost = 450000, value = 650000 },
            },
        },
        {
            id = 4,
            title = 'Логотип',
            desc = 'Открывает возможность установить собственный логотип банды.',
            icon = 'gangs/2material-symbols_image-rounded',
            color = 'FFFFFF',
            levels = {
                { cost = 400000, value = 1 },
            },
        },
    },
}

local lookup = {}

for i = 1, #config.upgrades.list do
    local upgrade = config.upgrades.list[i]

    lookup[upgrade.id] = upgrade
end

function config.getUpgrade(id)
    return lookup[id]
end

