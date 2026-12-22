-- oink.industries
-- lua source: addons/donate_clicker/lua/mclickers_config.lua
--leak by matveicher
--vk group - https://vk.com/gmodffdev
--steam - https://steamcommunity.com/profiles/76561198968457747/
--ds server - https://discord.gg/V329W7Ce8g
--ds - matveicher


------------------------------------------------------------------------*/

------------------------------------------------------------------------
------------------------------------------------------------------------
--  __  __                           ____ _ _      _                  --
-- |  \/  | ___  _ __   ___ _   _   / ___| (_) ___| | _____ _ __ ___  --
-- | |\/| |/ _ \| '_ \ / _ \ | | | | |   | | |/ __| |/ / _ \ '__/ __| --
-- | |  | | (_) | | | |  __/ |_| | | |___| | | (__|   <  __/ |  \__ \ --
-- |_|  |_|\___/|_| |_|\___|\__, |  \____|_|_|\___|_|\_\___|_|  |___/ --
--                          |___/                                     --
--                     ____             __ _                          --
--                    / ___|___  _ __  / _(_) __ _                    --
--                   | |   / _ \| '_ \| |_| |/ _` |                   --
--                   | |__| (_) | | | |  _| | (_| |                   --
--                    \____\___/|_| |_|_| |_|\__, |                   --
--                                           |___/                    --
------------------------------------------------------------------------
------------------------------------------------------------------------

MCLICKERS.clickDelay = 0.1       -- 0.1 задержка секунд, прежде чем снова кликнуть. Это необходимо для предотвращения автоматического кликера.
MCLICKERS.clickRange = 80        -- Диапазон в единицах,по которым люди могут кликнуть .
MCLICKERS.wireUserEnabled = false -- Может ли Пользователь использовать wiremod для вывода денег?
MCLICKERS.antiAutoClick = true   -- Против авто кликера
MCLICKERS.useWorkshop = false    -- Использование воркшопа для загрузки контента 

MCLICKERS.SOUND_UI_HOVER = "garrysmod/ui_hover.wav"
MCLICKERS.SOUND_UI_CLICK = "garrysmod/ui_click.wav"
MCLICKERS.SOUND_CLICK    = "buttons/lightswitch2.wav"
MCLICKERS.SOUND_CYCLE    = "garrysmod/content_downloaded.wav"

MCLICKERS.MESSAGE_BREAK = "Твой принтер сломан, иди чини его."
MCLICKERS.MESSAGE_UPGRADE_INSUFFICIENT = "Недостаточно поинтов для улучшения!"
MCLICKERS.MESSAGE_REPAIR_INSUFFICIENT = "Недостаточно денег для починки!"
MCLICKERS.MESSAGE_WITHDRAW = "Ты собрал %s."
MCLICKERS.MESSAGE_DEFAULT_UPGRADE_ALLOWED = "Вы не можете купить это улучшение!"
MCLICKERS.MESSAGE_STOLEN = "Вы украли принтер!"
MCLICKERS.MESSAGE_NOT_OWNED = "Вы должны владеть им, чтобы сделать это!"


MCLICKERS.language = {
    unitAutoClick    = "Клик/s",
    unitClickPower   = "сила/клик",
    unitCooling      = "охлаждение/0.25s",
    unitStorage      = "ёмкость",

    textWithdraw     = "Забрать",
    textRepair       = "Починить",
    textRepairWait   = "Жди %is",
    textUpgrades     = "Улучшение",

    textUpgradeMaxed = "Максимум",
    textPointsAmount = "%i Поинтов",
    textMoney        = "Донат",
    textPoints       = "Поинты",
    textSteal        = "Украсть",
    textStealHold    = "Удерживай %is \nчто бы украть",
}
--[[

----------------------------------------
-- Как добавить маник в игру ? --
----------------------------------------

Идем по этому пути :
    darkrpmodification/lua/darkrp_customthings/entities.lua
Вставляем код который ниже 

ВСТАВЛЯТЬ НЕ ЭТОТ !!!!! НИЖЕ ЕСТЬ ПРИМЕР.ЭТО ОБЪЯСНЕНИЕ ФУНКЦИЙ!
DarkRP.createEntity("Money Clicker", { -- The name of the money clicker
    ent = "money_clicker", -- Do not change this class
    model = "models/props_c17/consolebox01a.mdl", -- Do not change this model
    price = 100,
    max = 3,
    cmd = "buymoneyclicker1", -- This has to be a unique command for each Money Clicker
    mClickerInfo = {
        pointsPerCycle = 10,     -- Сколько поинтов вы получите после цикла
        moneyPerCycle = 7,       -- Сколько денег получите после цикла
        maxPoints = 1000,        -- Вместимость поинтов (базовая)
)        maxMoney = 1500,         -- Вместимость денег (базовая)
        health = 100,            -- Сколько здоровья
        indestructible = false,  -- Может ли быть уничтожен?
        repairHealthCost = 100,  -- Цена на восстановление
        maxCycles = 100,         -- Максимум циклов до поломки
        repairBrokenCost = 1000, -- Стоимость восстановления после поломки

        -- The stats the clickers have per upgrade level, each starts at level 1
        -- For example, when you first spawn in a clicker, it will auto click at
        -- a rate of 0 clicks/s which means no auto clicking at all.
        -- With no upgrades to click power, it will increase the progress by 10
        -- each click.
        -- The first entry for the prices is for the second upgrade, as the first
        -- upgrade is the one you have when the clicker is spawned.
        upgrades = {
            autoClick = {
                name = "Professional Idler",     -- Название улучшения (можно поменять)
                stats = { 0, 1, 2, 3, 4 },       -- Уровни улучшений (кол-во)
                prices = { 200, 300, 400, 500 }, -- Цена на улучшения (с 1 уровнем)

                -- OPTIONAL: Lua function to check if a player is allowed to purchase the next upgrade
                --           Check examples below for job and group whitelist
                --           Remove if you want all upgrade levels to be available to everyone
                customCheck = function(ply, upgrade, data, current, max)
                    -- Custom check, return true to prevent purchasing upgrade
                    return true, "Optional custom message"
                end,
            },
            clickPower = {
                name = "Power Clicker",         -- Название улучшения (можно поменять)
                stats = { 10, 12, 14, 16 },     -- Уровни улучшений (кол-во)
                prices = { 200, 300, 400 },     -- Цена на улучшения (с 1 уровнем)
            },
            cooling = {
                name = "Cooler Master",         -- Название улучшения (можно поменять)
                stats = { 1.7, 2.2, 3.5, 5 },   -- Охлождение в период 0.25с.Максимальное охлаждение 100
                prices = { 200, 300, 400 },     -- Цена на улучшения (с 1 уровнем)
            },
            storage = {
                name = "Hardcore Hoarder",      -- Название улучшения (можно поменять)
                stats = { 1, 2, 3, 4 },         -- Улучшение хранилища
                prices = { 200, 300, 400 },     -- Цена на улучшения (с 1 уровнем)
            },
        },

        enableHeat = true, -- Включен ли нагрев ?
        heatPerClick = 20, -- Перегрев после цикла

    	colorPrimary = Color(139, 195, 74),  -- The primary color that is used for the entire model
    	colorSecondary = Color(255, 87, 34), -- The secondary color, AKA accent color, used for details
        colorText = Color(255, 255, 255),    -- The color of the text
        colorHealth = Color(255, 100, 100),  -- The color of the health icon
    },
})

Ты можешь добавить сколько угодно маников. Это только твоя фантазия!


--------------------------------
--       Пример установки        --
--------------------------------
-- Bronze, Silver, Gold Tiers --
--------------------------------

DarkRP.createEntity("Money Clicker Bronze", {
    ent = "money_clicker", -- Do not change this class
    model = "models/props_c17/consolebox01a.mdl", -- Не меняй модель!!!!
    price = 100,
    max = 3,
    cmd = "buymoneyclickerbronze",
    mClickerInfo = {
        pointsPerCycle = 10,
        moneyPerCycle = 7,
        maxPoints = 1000,
        maxMoney = 1500,
        health = 100,
        indestructible = false,
        repairHealthCost = 100,
        maxCycles = 100,
        repairBrokenCost = 1000,

        upgrades = {
            autoClick = {
                name = "Professional Idler",
                stats = { 0, 1, 2, 3, 4 },
                prices = { 200, 300, 400, 500 },
            },
            clickPower = {
                name = "Power Clicker",
                stats = { 10, 12, 14, 16 },
                prices = { 200, 300, 400 },
            },
            cooling = {
                name = "Cooler Master",
                stats = { 1.7, 2.2, 3.5, 5 },
                prices = { 200, 300, 400 },
            },
            storage = {
                name = "Hardcore Hoarder",
                stats = { 1, 2, 3, 4 },
                prices = { 200, 300, 400 },
            },
        },

        enableHeat = true,
        heatPerClick = 20,

    	colorPrimary = Color(139, 195, 74),
    	colorSecondary = Color(255, 87, 34),
        colorText = Color(255, 255, 255),
        colorHealth = Color(255, 100, 100),
    },
})

DarkRP.createEntity("Money Clicker Silver", {
    ent = "money_clicker", -- Do not change this class
    model = "models/props_c17/consolebox01a.mdl", -- Do not change this model
    price = 100,
    max = 3,
    cmd = "buymoneyclickersilver",
    mClickerInfo = {
        pointsPerCycle = 15,
        moneyPerCycle = 15,
        maxPoints = 2000,
        maxMoney = 3500,
        health = 2000,
        indestructible = false,
        repairHealthCost = 100,
        maxCycles = 100,
        repairBrokenCost = 1000,

        upgrades = {
            autoClick = {
                name = "Professional Idler",
                stats = { 1, 2, 3, 4, 5 },
                prices = { 250, 375, 525, 600 },
            },
            clickPower = {
                name = "Power Clicker",
                stats = { 15, 17, 19, 21 },
                prices = { 250, 375, 525 },
            },
            cooling = {
                name = "Cooler Master",
                stats = { 1.8, 2.3, 3.6, 5.2 },
                prices = { 250, 375, 525 },
            },
            storage = {
                name = "Hardcore Hoarder",
                stats = { 1, 2.5, 4, 6 },
                prices = { 250, 375, 525 },
            },
        },

        enableHeat = true,
        heatPerClick = 20,

    	colorPrimary = Color(139, 195, 74),
    	colorSecondary = Color(255, 87, 34),
        colorText = Color(255, 255, 255),
        colorHealth = Color(255, 100, 100),
    },
})

DarkRP.createEntity("Money Clicker Gold", {
    ent = "money_clicker", -- Do not change this class
    model = "models/props_c17/consolebox01a.mdl", -- Do not change this model
    price = 100,
    max = 3,
    cmd = "buymoneyclickergold",
    mClickerInfo = {
        pointsPerCycle = 20,
        moneyPerCycle = 30,
        maxPoints = 4000,
        maxMoney = 6000,
        health = 100,
        indestructible = true,
        repairHealthCost = 100,
        maxCycles = 100,
        repairBrokenCost = 1000,

        upgrades = {
            autoClick = {
                name = "Professional Idler",
                stats = { 2, 3, 4, 5, 6 },
                prices = { 300, 425, 675, 800 },
            },
            clickPower = {
                name = "Power Clicker",
                stats = { 20, 22, 24, 26 },
                prices = { 300, 425, 675 },
            },
            cooling = {
                name = "Cooler Master",
                stats = { 2, 2.5, 4, 6 },
                prices = { 300, 425, 675 },
            },
            storage = {
                name = "Hardcore Hoarder",
                stats = { 1, 3, 5, 8 },
                prices = { 300, 425, 675 },
            },
        },

        enableHeat = true,
        heatPerClick = 20,

    	colorPrimary = Color(139, 195, 74),
    	colorSecondary = Color(255, 87, 34),
        colorText = Color(255, 255, 255),
        colorHealth = Color(255, 100, 100),
    },
})

]]


--leak by matveicher
--vk group - https://vk.com/gmodffdev
--steam - https://steamcommunity.com/profiles/76561198968457747/
--ds server - https://discord.gg/V329W7Ce8g
--ds - matveicher

