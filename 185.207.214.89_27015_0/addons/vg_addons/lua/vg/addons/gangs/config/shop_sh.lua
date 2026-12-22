-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/config/shop_sh.lua
local gangs = vg.addons.gangs
local config = gangs.config

local DAY = 24 * 3600

config.shop = {
    enabled = true,

    featured = 2,

    GMODRP = 1,
    SKIN = 2,
    PROPS = 3,
    MARKET = 4,
    COLOR = 5,

    gmodrpDays = 1,
    propsPerBuy = 100,

    items = {
        {
            id = 1,
            title = 'В разработке',
            desc = 'Подписка временно недоступна.',
            icon = 'gangs/gmodrpplus-gold',
            color = 'FFE396',
            cost = 25000,
            locked = true,
            limit = { scope = 'player', cooldown = 7 * DAY },
        },
        {
            id = 2,
            title = 'Уникальный скин',
            desc = 'Лимитированный эксклюзивный скин для участников банды. Покупается один раз на банду.',
            icon = 'gangs/streamline_body-armor',
            model = 'models/player/male_1950_3new.mdl',
            color = 'B531E7',
            cost = 50000,
            limit = { scope = 'gang', max = 1 },
        },
        {
            id = 3,
            title = '+100 пропов',
            desc = 'Увеличивает личный лимит пропов на 100. Каждый участник может купить до 5 раз.',
            icon = 'gangs/props-ca',
            color = '31E763',
            cost = 15000,
            limit = { scope = 'player', max = 5 },
        },
        {
            id = 4,
            title = 'Чёрный рынок',
            desc = 'Открывает всей банде чёрный рынок в радиальном меню: патроны для гранат, мин и РПГ за игровую валюту.',
            icon = 'gangs/black market-ca',
            color = 'E7310D',
            cost = 40000,
            locked = true,
            limit = { scope = 'gang', max = 1 },
        },
        {
            id = 5,
            title = 'Смена цвета',
            desc = 'Меняет цвет банды на любой выбранный. Каждая смена оплачивается отдельно.',
            icon = 'gangs/material-symbols_image-rounded',
            color = '34AAFF',
            cost = 10000,
            label = 'Оплата за каждую смену',
        },
    },
}

local lookup = {}

for i = 1, #config.shop.items do
    local item = config.shop.items[i]

    lookup[item.id] = item
end

function config.getShopItem(id)
    return lookup[id]
end

function config.formatDuration(seconds)
    seconds = math.max(0, math.ceil(seconds))

    local days = math.floor(seconds / DAY)
    if days > 0 then
        return days .. ' дн. ' .. math.floor(seconds % DAY / 3600) .. ' ч.'
    end

    local hours = math.floor(seconds / 3600)
    if hours > 0 then
        return hours .. ' ч. ' .. math.floor(seconds % 3600 / 60) .. ' мин.'
    end

    return math.max(1, math.floor(seconds / 60)) .. ' мин.'
end

