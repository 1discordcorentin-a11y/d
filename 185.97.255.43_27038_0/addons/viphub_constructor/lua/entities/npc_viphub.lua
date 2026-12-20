-- oink.industries
-- lua source: addons/viphub_constructor/lua/entities/npc_viphub.lua
AddCSLuaFile()

ENT.Type = "ai"
ENT.Base = "base_ai"
ENT.PrintName = "VIP Информатор"
ENT.Category = "VIP System"
ENT.Spawnable = true
ENT.AdminOnly = true

-- ============================================================================
-- VIP HUB CONSTRUCTOR v2.0 (Ironclad Omega Standard)
-- Единый монолитный файл: NPC + Серверное JSON-хранилище + Неоновый VGUI
-- + Полный визуальный конструктор для SuperAdmin (вкладки, блоки, ссылки, футер)
-- ============================================================================

local IsValid = IsValid
local CurTime = CurTime
local pairs = pairs
local ipairs = ipairs
local tonumber = tonumber
local tostring = tostring
local type = type
local math_floor = math.floor
local math_clamp = math.Clamp
local math_abs = math.abs
local math_sin = math.sin
local math_min = math.min
local math_max = math.max
local math_random = math.random
local math_Rand = math.Rand
local string_sub = string.sub
local string_gsub = string.gsub
local string_trim = string.Trim
local string_lower = string.lower
local string_match = string.match
local string_gmatch = string.gmatch
local table_insert = table.insert
local table_remove = table.remove
local table_Copy = table.Copy

local VH = {}
VH.NET_OPEN = "VipHub_Open"
VH.NET_SYNC = "VipHub_Sync"
VH.NET_SAVE = "VipHub_SaveConfig"
VH.NET_RESET = "VipHub_ResetConfig"
VH.NET_REQ_OPEN = "VipHub_RequestOpen"

VH.MAX_NET_BYTES = 58000
VH.MAX_RAW_JSON = 262144
VH.MAX_TABS = 30
VH.MAX_ITEMS_PER_TAB = 60
VH.MAX_FOOTER_BTNS = 8

function VH.SafeNum(v, def, minV, maxV)
    local n = tonumber(v)
    if not n or n ~= n or n == math.huge or n == -math.huge then
        n = def or 0
    end
    if minV and n < minV then n = minV end
    if maxV and n > maxV then n = maxV end
    return n
end

function VH.SafeStr(v, def, maxLen)
    if type(v) ~= "string" then
        v = tostring(def or "")
    end
    v = string_gsub(v, "%z", "")
    if maxLen and #v > maxLen then
        v = string_sub(v, 1, maxLen)
    end
    return v
end

function VH.SafeIcon(v, def)
    local s = VH.SafeStr(v, def or "icon16/star.png", 96)
    s = string_trim(s)
    if s == "" or not string_match(s, "^[%w_/%.-]+$") then
        return def or "icon16/star.png"
    end
    return s
end

function VH.SafeColorTbl(c, defR, defG, defB)
    if type(c) ~= "table" then
        return { r = defR or 255, g = defG or 200, b = defB or 40 }
    end
    return {
        r = math_floor(VH.SafeNum(c.r, defR or 255, 0, 255)),
        g = math_floor(VH.SafeNum(c.g, defG or 200, 0, 255)),
        b = math_floor(VH.SafeNum(c.b, defB or 40, 0, 255))
    }
end

local VALID_ITEM_TYPES = {
    card = true,
    section = true,
    button = true,
    hero = true
}

local VALID_ACTIONS = {
    none = true,
    url = true,
    copy = true,
    chat_cmd = true,
    popup = true,
    switch_tab = true
}

function VH.SanitizeActionValue(action, val)
    local s = VH.SafeStr(val, "", 512)
    s = string_trim(s)
    if action == "url" then
        local low = string_lower(s)
        if not (string_sub(low, 1, 8) == "https://" or string_sub(low, 1, 7) == "http://") then
            return ""
        end
        return s
    elseif action == "chat_cmd" then
        s = string_gsub(s, "[\r\n;]", "")
        return string_sub(s, 1, 128)
    end
    return s
end

function VH.IsVipHubAdmin(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if ply:IsSuperAdmin() then return true end
    if ULib and ULib.ucl and ULib.ucl.query then
        return ULib.ucl.query(ply, "viphub_admin") == true
    end
    return false
end

-- ============================================================================
-- ДЕФОЛТНАЯ КОНФИГУРАЦИЯ (100% ВСЕХ ФУНКЦИЙ + УСЛУГИ VIP+ + АКСЕССУАР + МИКА)
-- ============================================================================

function VH.GetDefaultConfig()
    return {
        version = 2,
        title = "VIP HUB | ПРИВИЛЕГИИ СЕРВЕРА",
        subtitle = "ВЫБЕРИ СВОЙ УРОВЕНЬ ДОМИНАЦИИ, КОМФОРТА И ЭКСКЛЮЗИВА",
        confetti = true,
        accent = { r = 255, g = 200, b = 40 },
        footer = {
            {
                id = "ft_tg",
                label = "КУПИТЬ (TELEGRAM)",
                sublabel = "@joremi_07",
                icon = "icon16/comment.png",
                color = { r = 0, g = 180, b = 255 },
                action = "popup",
                value = "@joremi_07",
                popupTitle = "ПРЯМАЯ СВЯЗЬ В TELEGRAM",
                popupDesc = "По вопросам приобретения VIP, услуг VIP+, зон и личных аксессуаров писать в Telegram:"
            },
            {
                id = "ft_dc",
                label = "КУПИТЬ (DISCORD)",
                sublabel = "Канал доната",
                icon = "icon16/group.png",
                color = { r = 105, g = 115, b = 255 },
                action = "url",
                value = "https://discord.com/channels/772876769426407454/1467123768630575104/1486004075123179551",
                popupTitle = "",
                popupDesc = ""
            },
            {
                id = "ft_mika",
                label = "БОТ МИКА",
                sublabel = "Telegram AI-Бот",
                icon = "icon16/heart.png",
                color = { r = 255, g = 65, b = 180 },
                action = "url",
                value = "https://t.me/virtual_friend_pro_bot",
                popupTitle = "",
                popupDesc = ""
            }
        },
        tabs = {
            -- ================================================================
            -- ВКЛАДКА 1: VIP (ВСЕ ФУНКЦИИ ИЗ ОРИГИНАЛА + НЕОН И МАРКЕРЫ)
            -- ================================================================
            {
                id = "tab_vip",
                title = "VIP",
                subtitle = "Пакет для комфортной игры и абсолютной доминации на сервере.",
                badge = "ХИТ",
                icon = "icon16/award_star_gold_2.png",
                color = { r = 255, g = 205, b = 45 },
                items = {
                    {
                        id = "vip_sec_1",
                        type = "section",
                        title = "ФУНКЦИОНАЛ ПРИВИЛЕГИИ VIP",
                        desc = "Полный арсенал возможностей для максимального удовольствия и преимущества",
                        badge = "17 ФУНКЦИЙ",
                        icon = "icon16/wrench_orange.png",
                        color = { r = 255, g = 205, b = 45 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_1",
                        type = "card",
                        title = "Rainbow Player",
                        desc = "Цикличная смена цвета вашей модели. Выделяйся в толпе с первой секунды!",
                        badge = "СТИЛЬ",
                        icon = "icon16/color_wheel.png",
                        color = { r = 255, g = 120, b = 220 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_2",
                        type = "card",
                        title = "Команда !сфера",
                        desc = "Уникальная защитная сфера вокруг персонажа — мгновенный личный барьер.",
                        badge = "ЗАЩИТА",
                        icon = "icon16/world.png",
                        color = { r = 0, g = 220, b = 255 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_3",
                        type = "card",
                        title = "Minigun",
                        desc = "Доступ к тяжелому VIP-вооружению для тотального превосходства в бою.",
                        badge = "МОЩЬ",
                        icon = "icon16/gun.png",
                        color = { r = 255, g = 90, b = 70 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_4",
                        type = "card",
                        title = "Firework Tool",
                        desc = "Позволяет создавать и настраивать собственные фейерверки на сервере.",
                        badge = "ШОУ",
                        icon = "icon16/rosette.png",
                        color = { r = 255, g = 180, b = 40 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_5",
                        type = "card",
                        title = "Закрытая VIP-зона",
                        desc = "Эксклюзивный доступ в закрытую VIP зону только для избранных игроков.",
                        badge = "ЭЛИТА",
                        icon = "icon16/door_in.png",
                        color = { r = 255, g = 205, b = 45 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_6",
                        type = "card",
                        title = "TP Tool",
                        desc = "Персональный инструмент для мгновенной телепортации в любую точку.",
                        badge = "СВОБОДА",
                        icon = "icon16/wand.png",
                        color = { r = 130, g = 140, b = 255 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_7",
                        type = "card",
                        title = "Телепортация через Tab",
                        desc = "Возможность телепортации к любому игроку напрямую через меню Tab.",
                        badge = "УДОБСТВО",
                        icon = "icon16/group_go.png",
                        color = { r = 70, g = 210, b = 255 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_8",
                        type = "card",
                        title = "Боевой дрон",
                        desc = "Ваш персональный боевой ассистент, всегда готовый поддержать с воздуха.",
                        badge = "ПОДДЕРЖКА",
                        icon = "icon16/cog.png",
                        color = { r = 0, g = 230, b = 175 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_9",
                        type = "card",
                        title = "Расширенное вооружение (TFA)",
                        desc = "Расширенный доступ к уникальному вооружению TFA.",
                        badge = "АРСЕНАЛ",
                        icon = "icon16/briefcase.png",
                        color = { r = 255, g = 145, b = 50 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_10",
                        type = "card",
                        title = "Эксклюзивные ножи",
                        desc = "Эксклюзивное и опасное оружие ближнего боя с уникальным стилем.",
                        badge = "БЛИЖНИЙ БОЙ",
                        icon = "icon16/cut.png",
                        color = { r = 255, g = 75, b = 115 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_11",
                        type = "card",
                        title = "Голосование на бан",
                        desc = "Выдвижение кандидатуры любого игрока на бан (Голосование).",
                        badge = "ВЛАСТЬ",
                        icon = "icon16/hammer.png",
                        color = { r = 255, g = 95, b = 75 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_12",
                        type = "card",
                        title = "Команда !следовать",
                        desc = "Заставь радио и манипринтеры летать за тобой повсюду — полный комфорт фарма.",
                        badge = "КОМФОРТ",
                        icon = "icon16/arrow_refresh.png",
                        color = { r = 65, g = 230, b = 160 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_13",
                        type = "card",
                        title = "Эксклюзивные боевые питомцы",
                        desc = "Доступ к эксклюзивным питомцам, защищающим в бою:\n• Питомец «Триггер»\n• Питомец «Коза Возмездия»",
                        badge = "ОХРАНА",
                        icon = "icon16/shield.png",
                        color = { r = 255, g = 175, b = 45 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_14",
                        type = "card",
                        title = "Аксессуар-питомец «Атакующая вертушка»",
                        desc = "Уникальный аксессуар-питомец «Атакующая вертушка», сопровождающий вас.",
                        badge = "УНИКАЛЬНО",
                        icon = "icon16/arrow_up.png",
                        color = { r = 0, g = 215, b = 255 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_15",
                        type = "card",
                        title = "Уникальный нимб: «Плазменная корона»",
                        desc = "Подчеркни свой божественный статус! Яркий эксклюзивный нимб, приковывающий взгляды всего сервера.",
                        badge = "ТОП-СТАТУС",
                        icon = "icon16/fire.png",
                        color = { r = 255, g = 140, b = 0 },
                        highlight = true,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_sec_2",
                        type = "section",
                        title = "МГНОВЕННЫЕ БОНУСЫ ПРИ ПОКУПКЕ",
                        desc = "Забирай стартовый капитал и элитный статус сразу после активации",
                        badge = "ПОДАРКИ",
                        icon = "icon16/star.png",
                        color = { r = 55, g = 235, b = 150 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_16",
                        type = "card",
                        title = "1 000 000 поинтов на баланс",
                        desc = "Мгновенное зачисление 1 000 000 поинтов сразу после покупки VIP-пакета.",
                        badge = "+1 000 000",
                        icon = "icon16/money_add.png",
                        color = { r = 55, g = 235, b = 150 },
                        highlight = true,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vip_17",
                        type = "card",
                        title = "Роль VIP в Discord и статус на сервере",
                        desc = "Уникальная роль VIP в Discord и престижный статус VIP на сервере.",
                        badge = "ПРЕСТИЖ",
                        icon = "icon16/medal_gold_1.png",
                        color = { r = 255, g = 210, b = 45 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    }
                }
            },

            -- ================================================================
            -- ВКЛАДКА 2: УСЛУГИ VIP+ (КАК ОТДЕЛЬНЫЕ УСЛУГИ)
            -- ================================================================
            {
                id = "tab_vip_plus",
                title = "УСЛУГИ VIP+",
                subtitle = "Отдельные элитные услуги VIP+ — подключай именно те усиления, которые нужны тебе!",
                badge = "VIP+",
                icon = "icon16/star.png",
                color = { r = 255, g = 120, b = 35 },
                items = {
                    {
                        id = "vp_sec_1",
                        type = "section",
                        title = "ОТДЕЛЬНЫЕ ЭКСКЛЮЗИВНЫЕ УСЛУГИ VIP+",
                        desc = "Каждую услугу можно приобрести отдельно — абсолютное преимущество на сервере",
                        badge = "ОТДЕЛЬНО",
                        icon = "icon16/lightning.png",
                        color = { r = 255, g = 120, b = 35 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "vp_1",
                        type = "card",
                        title = "One Shot Headshot",
                        desc = "Убийство любого игрока с одного выстрела в голову. Полный контроль в любой перестрелке.",
                        badge = "ИМБА",
                        icon = "icon16/gun.png",
                        color = { r = 255, g = 75, b = 85 },
                        highlight = true,
                        action = "popup",
                        btnText = "ЗАКАЗАТЬ",
                        value = "@joremi_07",
                        popupTitle = "ЗАКАЗ УСЛУГИ: ONE SHOT HEADSHOT",
                        popupDesc = "Для подключения отдельной услуги VIP+ напишите в Telegram:"
                    },
                    {
                        id = "vp_2",
                        type = "card",
                        title = "Гитара Возмездия",
                        desc = "Уникальное разрушительное оружие/аксессуар, взрывающее и поджигающее противника.",
                        badge = "ХИТ ПРОДАЖ",
                        icon = "icon16/music.png",
                        color = { r = 255, g = 135, b = 25 },
                        highlight = true,
                        action = "popup",
                        btnText = "ЗАКАЗАТЬ",
                        value = "@joremi_07",
                        popupTitle = "ЗАКАЗ УСЛУГИ: ГИТАРА ВОЗМЕЗДИЯ",
                        popupDesc = "Для подключения отдельной услуги VIP+ напишите в Telegram:"
                    },
                    {
                        id = "vp_3",
                        type = "card",
                        title = "Отражающий Щит",
                        desc = "Уникальное усиление, возвращающее полученный урон обратно противнику.",
                        badge = "ЗАЩИТА",
                        icon = "icon16/shield_add.png",
                        color = { r = 0, g = 215, b = 255 },
                        highlight = false,
                        action = "popup",
                        btnText = "ЗАКАЗАТЬ",
                        value = "@joremi_07",
                        popupTitle = "ЗАКАЗ УСЛУГИ: ОТРАЖАЮЩИЙ ЩИТ",
                        popupDesc = "Для подключения отдельной услуги VIP+ напишите в Telegram:"
                    },
                    {
                        id = "vp_4",
                        type = "card",
                        title = "Двойной Капитал",
                        desc = "Дополнительные поинты для стремительного роста вашего баланса и влияния.",
                        badge = "ВЫГОДА",
                        icon = "icon16/money.png",
                        color = { r = 55, g = 235, b = 145 },
                        highlight = false,
                        action = "popup",
                        btnText = "ЗАКАЗАТЬ",
                        value = "@joremi_07",
                        popupTitle = "ЗАКАЗ УСЛУГИ: ДВОЙНОЙ КАПИТАЛ",
                        popupDesc = "Для подключения отдельной услуги VIP+ напишите в Telegram:"
                    },
                    {
                        id = "vp_5",
                        type = "card",
                        title = "Максимальный Статус",
                        desc = "Уникальная роль VIP+ в Discord и максимальный приоритет на сервере.",
                        badge = "ТОП-ПРИОРИТЕТ",
                        icon = "icon16/award_star_gold_1.png",
                        color = { r = 255, g = 205, b = 45 },
                        highlight = false,
                        action = "popup",
                        btnText = "ЗАКАЗАТЬ",
                        value = "@joremi_07",
                        popupTitle = "ЗАКАЗ УСЛУГИ: МАКСИМАЛЬНЫЙ СТАТУС",
                        popupDesc = "Для подключения отдельной услуги VIP+ напишите в Telegram:"
                    },
                    {
                        id = "vp_6",
                        type = "button",
                        title = "СОЗДАНИЕ СВОЕГО ЛИЧНОГО АКСЕССУАРА",
                        desc = "Перейти в отдельный раздел заказа уникального аксессуара только для тебя",
                        badge = "1 НА СЕРВЕРЕ",
                        icon = "icon16/color_swatch.png",
                        color = { r = 255, g = 75, b = 175 },
                        highlight = true,
                        action = "switch_tab",
                        btnText = "ОТКРЫТЬ",
                        value = "tab_accessory"
                    }
                }
            },

            -- ================================================================
            -- ВКЛАДКА 3: СВОЙ АКСЕССУАР (ОТДЕЛЬНЫЙ ПУНКТ)
            -- ================================================================
            {
                id = "tab_accessory",
                title = "Свой аксессуар",
                subtitle = "Персональный аксессуар на заказ — абсолютный эксклюзив в единственном экземпляре!",
                badge = "1/1",
                icon = "icon16/color_swatch.png",
                color = { r = 255, g = 75, b = 175 },
                items = {
                    {
                        id = "acc_hero",
                        type = "hero",
                        title = "ЛИЧНЫЙ АКСЕССУАР (НА ЗАКАЗ)",
                        desc = "Возможность заказа и внедрения в игру уникального аксессуара ТОЛЬКО ДЛЯ ВАС. Никто другой на сервере не сможет его надеть или купить — твой неповторимый стиль навсегда.",
                        badge = "1 НА ВЕСЬ СЕРВЕР",
                        icon = "icon16/color_swatch.png",
                        color = { r = 255, g = 75, b = 175 },
                        highlight = true,
                        action = "popup",
                        btnText = "ЗАКАЗАТЬ СВОЙ АКСЕССУАР",
                        value = "@joremi_07",
                        popupTitle = "ЗАКАЗ ЛИЧНОГО АКСЕССУАРА",
                        popupDesc = "Опиши идею своего уникального аксессуара владельцу сервера в Telegram:"
                    },
                    {
                        id = "acc_sec_1",
                        type = "section",
                        title = "КАК ЭТО РАБОТАЕТ",
                        desc = "От твоей идеи до готового 3D-аксессуара прямо на твоем персонаже",
                        badge = "ПОД КЛЮЧ",
                        icon = "icon16/wand.png",
                        color = { r = 255, g = 75, b = 175 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "acc_1",
                        type = "card",
                        title = "1. Индивидуальный выбор модели и эффектов",
                        desc = "Подбираем внешний вид, размер, позицию крепления и эффекты строго под твои пожелания.",
                        badge = "ТВОЯ ИДЕЯ",
                        icon = "icon16/color_wheel.png",
                        color = { r = 255, g = 135, b = 210 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "acc_2",
                        type = "card",
                        title = "2. Эксклюзивная привязка только к тебе",
                        desc = "Аксессуар внедряется на сервер в единственном экземпляре — абсолютный статус без копий.",
                        badge = "УНИКАЛЬНОСТЬ",
                        icon = "icon16/lock.png",
                        color = { r = 255, g = 195, b = 45 },
                        highlight = true,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "acc_3",
                        type = "card",
                        title = "3. Связь напрямую с создателем",
                        desc = "Напиши в Telegram или Discord для обсуждения деталей и сроков внедрения.",
                        badge = "БЫСТРО",
                        icon = "icon16/comment.png",
                        color = { r = 0, g = 190, b = 255 },
                        highlight = false,
                        action = "popup",
                        btnText = "НАПИСАТЬ",
                        value = "@joremi_07",
                        popupTitle = "ОБСУДИТЬ ЛИЧНЫЙ АКСЕССУАР",
                        popupDesc = "Пишите напрямую в Telegram:"
                    }
                }
            },

            -- ================================================================
            -- ВКЛАДКА 4: КЛАН (ПОЛНОСТЬЮ СОХРАНЕНА КОМАНДА !кланинфо)
            -- ================================================================
            {
                id = "tab_clan",
                title = "КЛАН",
                subtitle = "Создай свое братство и забери вершину рейтинга сервера!",
                badge = "ТОП",
                icon = "icon16/shield.png",
                color = { r = 255, g = 185, b = 30 },
                items = {
                    {
                        id = "clan_hero",
                        type = "hero",
                        title = "КЛАНОВАЯ СИСТЕМА",
                        desc = "Объединяйтесь, зарабатывайте и доминируйте на сервере! Свои теги, командный прогресс, общая мощь и статус сильнейшего клана.",
                        badge = "ДОМИНАЦИЯ",
                        icon = "icon16/shield.png",
                        color = { r = 255, g = 185, b = 30 },
                        highlight = true,
                        action = "chat_cmd",
                        btnText = "УЗНАТЬ ПОДРОБНЕЕ",
                        value = "!кланинфо"
                    }
                }
            },

            -- ================================================================
            -- ВКЛАДКА 5: ЗОНЫ (ВСЕ ФУНКЦИИ И ВСЕ 3 ТАРИФА ИЗ ОРИГИНАЛА)
            -- ================================================================
            {
                id = "tab_zones",
                title = "ЗОНЫ",
                subtitle = "СОЗДАЙ СВОЮ ИМПЕРИЮ: Твоя Личная Приватная Зона под жестким контролем!",
                badge = "ТОП",
                icon = "icon16/world.png",
                color = { r = 0, g = 215, b = 255 },
                items = {
                    {
                        id = "zn_intro",
                        type = "card",
                        title = "СОЗДАЙ СВОЮ ИМПЕРИЮ: Твоя Личная Приватная Зона!",
                        desc = "Устал от того, что в твою игру постоянно вмешиваются? Надоели случайные пули, лишние уши в чате и незваные гости на базе? Пора взять всё под свой жесткий контроль.",
                        badge = "ЛИЧНАЯ ЗОНА",
                        icon = "icon16/world.png",
                        color = { r = 0, g = 215, b = 255 },
                        highlight = true,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "zn_sec_1",
                        type = "section",
                        title = "ФУНКЦИОНАЛ ЗОН",
                        desc = "Максимальный уровень приватности и безопасности вашей базы",
                        badge = "6 ФУНКЦИЙ",
                        icon = "icon16/wrench.png",
                        color = { r = 0, g = 215, b = 255 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "zn_1",
                        type = "card",
                        title = "Абсолютная неприкосновенность",
                        desc = "Любой незваный гость моментально телепортируется на спавн.",
                        badge = "ОХРАНА",
                        icon = "icon16/lock.png",
                        color = { r = 0, g = 215, b = 255 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "zn_2",
                        type = "card",
                        title = "Управление доступом на лету",
                        desc = "Выдавай и забирай доступ друзьям мгновенно командой !доступ <ник>.",
                        badge = "КОНТРОЛЬ",
                        icon = "icon16/group_key.png",
                        color = { r = 80, g = 230, b = 170 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "zn_3",
                        type = "card",
                        title = "Тотальная защита",
                        desc = "Чужие постройки мгновенно удаляются. Строить могут только свои.",
                        badge = "АНТИ-ГРИФ",
                        icon = "icon16/shield_add.png",
                        color = { r = 110, g = 145, b = 255 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "zn_4",
                        type = "card",
                        title = "Гибкая настройка PvP",
                        desc = "Полная изоляция урона (с улицы не прострелят) или отключение любого урона внутри.",
                        badge = "БЕЗОПАСНОСТЬ",
                        icon = "icon16/bomb.png",
                        color = { r = 255, g = 100, b = 80 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "zn_5",
                        type = "card",
                        title = "Тайная комната",
                        desc = "Изолированный локальный чат только для тех, кто находится внутри твоей зоны.",
                        badge = "ПРИВАТНОСТЬ",
                        icon = "icon16/comments.png",
                        color = { r = 200, g = 120, b = 255 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "zn_6",
                        type = "card",
                        title = "Уникальный статус",
                        desc = "Свое персональное название, цвет, местоположение и прозрачность границ.",
                        badge = "КАСТОМИЗАЦИЯ",
                        icon = "icon16/star.png",
                        color = { r = 255, g = 205, b = 45 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "zn_sec_2",
                        type = "section",
                        title = "ТАРИФНЫЕ ПЛАНЫ",
                        desc = "Выбери срок владения своей личной территорией",
                        badge = "3 ТАРИФА",
                        icon = "icon16/money.png",
                        color = { r = 255, g = 205, b = 45 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "zn_t1",
                        type = "card",
                        title = "1. Тайм-Пасс (На 1 день)",
                        desc = "Идеальное решение для проведения масштабного ивента, закрытой сделки или создания временного укрытия. Попробуй власть на вкус!",
                        badge = "1 ДЕНЬ",
                        icon = "icon16/clock.png",
                        color = { r = 100, g = 195, b = 255 },
                        highlight = false,
                        action = "popup",
                        btnText = "ВЫБРАТЬ",
                        value = "@joremi_07",
                        popupTitle = "ТАРИФ: ТАЙМ-ПАСС (1 ДЕНЬ)",
                        popupDesc = "Для оформления приватной зоны напишите в Telegram:"
                    },
                    {
                        id = "zn_t2",
                        type = "card",
                        title = "2. Резидент (На 1 неделю)",
                        desc = "Оптимальный выбор для активных игроков. Целая неделя спокойной игры, фарма и строительства без нервов и гриферов.",
                        badge = "ОПТИМАЛЬНО",
                        icon = "icon16/calendar.png",
                        color = { r = 55, g = 235, b = 155 },
                        highlight = false,
                        action = "popup",
                        btnText = "ВЫБРАТЬ",
                        value = "@joremi_07",
                        popupTitle = "ТАРИФ: РЕЗИДЕНТ (1 НЕДЕЛЯ)",
                        popupDesc = "Для оформления приватной зоны напишите в Telegram:"
                    },
                    {
                        id = "zn_t3",
                        type = "card",
                        title = "3. Монополист (НА МЕСЯЦ) — ХИТ!",
                        desc = "Максимальный статус. Ты покупаешь этот кусок сервера НА МЕСЯЦ. Территория переживет любые вайпы и изменения. Самое выгодное вложение для тех, кто планирует доминировать долго!",
                        badge = "ХИТ ПРОДАЖ",
                        icon = "icon16/award_star_gold_1.png",
                        color = { r = 255, g = 195, b = 30 },
                        highlight = true,
                        action = "popup",
                        btnText = "КУПИТЬ ХИТ",
                        value = "@joremi_07",
                        popupTitle = "ТАРИФ: МОНОПОЛИСТ (НА МЕСЯЦ)",
                        popupDesc = "Для оформления приватной зоны напишите в Telegram:"
                    },
                    {
                        id = "zn_sec_3",
                        type = "section",
                        title = "КАК ПРИОБРЕСТИ",
                        desc = "Мгновенная активация через администрацию",
                        badge = "СТАРТ",
                        icon = "icon16/cart.png",
                        color = { r = 255, g = 205, b = 45 },
                        highlight = false,
                        action = "none",
                        btnText = "",
                        value = ""
                    },
                    {
                        id = "zn_buy",
                        type = "card",
                        title = "Установи свои правила уже сегодня",
                        desc = "Хватит выживать по чужим правилам. Купи свою зону и устанавливай свои! Жми на кнопки Discord или Telegram в самом низу этого окна.",
                        badge = "24/7",
                        icon = "icon16/information.png",
                        color = { r = 0, g = 190, b = 255 },
                        highlight = false,
                        action = "popup",
                        btnText = "СВЯЗАТЬСЯ",
                        value = "@joremi_07",
                        popupTitle = "ПОКУПКА ПРИВАТНОЙ ЗОНЫ",
                        popupDesc = "Напишите в Telegram для моментального оформления:"
                    }
                }
            },

            -- ================================================================
            -- ВКЛАДКА 6: БОТ МИКА (ОТДЕЛЬНАЯ КОЛОНКА С ССЫЛКОЙ)
            -- ================================================================
            {
                id = "tab_mika",
                title = "Бот Мика",
                subtitle = "Твой личный AI-компаньон в Telegram — всегда рядом, всегда на связи!",
                badge = "AI",
                icon = "icon16/heart.png",
                color = { r = 255, g = 65, b = 180 },
                items = {
                    {
                        id = "mika_hero",
                        type = "hero",
                        title = "БОТ МИКА",
                        desc = "Официальный Telegram-бот «Мика» — умный AI-собеседник, развлечения, генерация контента и живое общение 24/7. Переходи прямо сейчас и познакомься!",
                        badge = "TELEGRAM BOT",
                        icon = "icon16/heart.png",
                        color = { r = 255, g = 65, b = 180 },
                        highlight = true,
                        action = "url",
                        btnText = "ОТКРЫТЬ БОТ МИКА",
                        value = "https://t.me/virtual_friend_pro_bot"
                    },
                    {
                        id = "mika_link_card",
                        type = "card",
                        title = "Прямая ссылка на Бота Мика",
                        desc = "https://t.me/virtual_friend_pro_bot\nНажми кнопку справа, чтобы скопировать ссылку в буфер обмена и открыть в Telegram.",
                        badge = "ССЫЛКА",
                        icon = "icon16/link.png",
                        color = { r = 0, g = 195, b = 255 },
                        highlight = false,
                        action = "copy",
                        btnText = "СКОПИРОВАТЬ",
                        value = "https://t.me/virtual_friend_pro_bot"
                    }
                }
            }
        }
    }
end

-- ============================================================================
-- САНИТИЗАЦИЯ КОНФИГА (ЗАЩИТА ОТ БИТЫХ ДАННЫХ И УЯЗВИМОСТЕЙ)
-- ============================================================================

function VH.SanitizeConfig(raw)
    if type(raw) ~= "table" then
        return VH.GetDefaultConfig()
    end

    local cfg = {
        version = 2,
        title = VH.SafeStr(raw.title, "VIP HUB | ПРИВИЛЕГИИ СЕРВЕРА", 96),
        subtitle = VH.SafeStr(raw.subtitle, "ВЫБЕРИ СВОЙ УРОВЕНЬ ДОМИНАЦИИ", 160),
        confetti = raw.confetti ~= false,
        accent = VH.SafeColorTbl(raw.accent, 255, 200, 40),
        footer = {},
        tabs = {}
    }

    if type(raw.footer) == "table" then
        for i = 1, math_min(#raw.footer, VH.MAX_FOOTER_BTNS) do
            local fb = raw.footer[i]
            if type(fb) == "table" then
                local act = VH.SafeStr(fb.action, "url", 24)
                if not VALID_ACTIONS[act] then act = "none" end
                table_insert(cfg.footer, {
                    id = VH.SafeStr(fb.id, "ft_" .. i, 48),
                    label = VH.SafeStr(fb.label, "КНОПКА", 48),
                    sublabel = VH.SafeStr(fb.sublabel, "", 48),
                    icon = VH.SafeIcon(fb.icon, "icon16/star.png"),
                    color = VH.SafeColorTbl(fb.color, 0, 180, 255),
                    action = act,
                    value = VH.SanitizeActionValue(act, fb.value),
                    popupTitle = VH.SafeStr(fb.popupTitle, "", 80),
                    popupDesc = VH.SafeStr(fb.popupDesc, "", 240)
                })
            end
        end
    end

    if type(raw.tabs) == "table" then
        for i = 1, math_min(#raw.tabs, VH.MAX_TABS) do
            local t = raw.tabs[i]
            if type(t) == "table" then
                local cleanTab = {
                    id = VH.SafeStr(t.id, "tab_" .. i, 48),
                    title = VH.SafeStr(t.title, "Вкладка " .. i, 40),
                    subtitle = VH.SafeStr(t.subtitle, "", 180),
                    badge = VH.SafeStr(t.badge, "", 24),
                    icon = VH.SafeIcon(t.icon, "icon16/star.png"),
                    color = VH.SafeColorTbl(t.color, 255, 205, 45),
                    items = {}
                }

                if type(t.items) == "table" then
                    for j = 1, math_min(#t.items, VH.MAX_ITEMS_PER_TAB) do
                        local it = t.items[j]
                        if type(it) == "table" then
                            local itype = VH.SafeStr(it.type, "card", 16)
                            if not VALID_ITEM_TYPES[itype] then itype = "card" end
                            local act = VH.SafeStr(it.action, "none", 24)
                            if not VALID_ACTIONS[act] then act = "none" end
                            table_insert(cleanTab.items, {
                                id = VH.SafeStr(it.id, "item_" .. i .. "_" .. j, 48),
                                type = itype,
                                title = VH.SafeStr(it.title, "Новый блок", 120),
                                desc = VH.SafeStr(it.desc, "", 600),
                                badge = VH.SafeStr(it.badge, "", 28),
                                icon = VH.SafeIcon(it.icon, "icon16/star.png"),
                                color = VH.SafeColorTbl(it.color, cleanTab.color.r, cleanTab.color.g, cleanTab.color.b),
                                highlight = it.highlight == true,
                                action = act,
                                btnText = VH.SafeStr(it.btnText, "", 40),
                                value = VH.SanitizeActionValue(act, it.value),
                                popupTitle = VH.SafeStr(it.popupTitle, "", 80),
                                popupDesc = VH.SafeStr(it.popupDesc, "", 240)
                            })
                        end
                    end
                end

                table_insert(cfg.tabs, cleanTab)
            end
        end
    end

    if #cfg.tabs == 0 then
        return VH.GetDefaultConfig()
    end

    return cfg
end

-- ============================================================================
-- СЕРВЕРНАЯ ЧАСТЬ (ХРАНЕНИЕ, СЖАТИЕ, СИНХРОНИЗАЦИЯ, ЗАЩИТА IRONCLAD OMEGA)
-- ============================================================================

if SERVER then
    util.AddNetworkString(VH.NET_OPEN)
    util.AddNetworkString(VH.NET_SYNC)
    util.AddNetworkString(VH.NET_SAVE)
    util.AddNetworkString(VH.NET_RESET)
    util.AddNetworkString(VH.NET_REQ_OPEN)

    local DATA_DIR = "viphub_constructor"
    local DATA_FILE = DATA_DIR .. "/config.json"
    local BACKUP_FILE = DATA_DIR .. "/config_backup.json"

    VipHubServer = VipHubServer or {
        Config = nil,
        Compressed = nil,
        Revision = 1
    }

    local function RebuildCompressedCache()
        local jsonStr = util.TableToJSON(VipHubServer.Config, false)
        if not jsonStr then
            VipHubServer.Config = VH.GetDefaultConfig()
            jsonStr = util.TableToJSON(VipHubServer.Config, false)
        end
        local comp = util.Compress(jsonStr or "{}")
        if not comp or #comp > VH.MAX_NET_BYTES then
            ErrorNoHalt("[VIP HUB] Ошибка: размер конфигурации превышает сетевой лимит!\n")
            return false
        end
        VipHubServer.Compressed = comp
        return true
    end

    local function SaveConfigToDisk()
        if not file.IsDir(DATA_DIR, "DATA") then
            file.CreateDir(DATA_DIR)
        end
        if file.Exists(DATA_FILE, "DATA") then
            local oldData = file.Read(DATA_FILE, "DATA")
            if oldData and #oldData > 2 then
                file.Write(BACKUP_FILE, oldData)
            end
        end
        local prettyJson = util.TableToJSON(VipHubServer.Config, true)
        if prettyJson then
            file.Write(DATA_FILE, prettyJson)
        end
    end

    local function LoadConfigFromDisk()
        if not file.IsDir(DATA_DIR, "DATA") then
            file.CreateDir(DATA_DIR)
        end
        if file.Exists(DATA_FILE, "DATA") then
            local raw = file.Read(DATA_FILE, "DATA")
            if raw and #raw > 2 then
                local parsed = util.JSONToTable(raw)
                if type(parsed) == "table" then
                    VipHubServer.Config = VH.SanitizeConfig(parsed)
                    RebuildCompressedCache()
                    return
                end
            end
        end
        VipHubServer.Config = VH.GetDefaultConfig()
        RebuildCompressedCache()
        SaveConfigToDisk()
    end

    LoadConfigFromDisk()

    local function CheckRateLimit(ply, key, delay)
        local now = CurTime()
        ply._viphubNetCD = ply._viphubNetCD or {}
        if (ply._viphubNetCD[key] or 0) > now then
            return false
        end
        ply._viphubNetCD[key] = now + (delay or 0.4)
        return true
    end

    local function SendOpenMenu(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        if not VipHubServer.Compressed then
            LoadConfigFromDisk()
        end
        local needSync = (ply._viphubSyncedRev ~= VipHubServer.Revision)
        net.Start(VH.NET_OPEN)
            net.WriteUInt(VipHubServer.Revision, 32)
            net.WriteBool(needSync)
            if needSync and VipHubServer.Compressed then
                local len = #VipHubServer.Compressed
                net.WriteUInt(len, 16)
                net.WriteData(VipHubServer.Compressed, len)
                ply._viphubSyncedRev = VipHubServer.Revision
            end
        net.Send(ply)
    end

    local function BroadcastConfigSync()
        if not VipHubServer.Compressed then return end
        local len = #VipHubServer.Compressed
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) then
                p._viphubSyncedRev = VipHubServer.Revision
            end
        end
        net.Start(VH.NET_SYNC)
            net.WriteUInt(VipHubServer.Revision, 32)
            net.WriteUInt(len, 16)
            net.WriteData(VipHubServer.Compressed, len)
        net.Broadcast()
    end

    -- NPC инициализация и взаимодействие
    function ENT:Initialize()
        self:SetModel("models/vortigaunt.mdl")
        self:SetHullType(HULL_HUMAN)
        self:SetHullSizeNormal()
        self:SetNPCState(NPC_STATE_IDLE)
        self:SetSolid(SOLID_BBOX)
        self:SetUseType(SIMPLE_USE)
        self:DropToFloor()
    end

    function ENT:AcceptInput(name, activator)
        if name ~= "Use" then return end
        if not IsValid(activator) or not activator:IsPlayer() then return end
        if activator:GetPos():DistToSqr(self:GetPos()) > 62500 then return end
        if not CheckRateLimit(activator, "use", 0.5) then return end
        SendOpenMenu(activator)
    end

    -- Сохранение конфигурации от SuperAdmin
    net.Receive(VH.NET_SAVE, function(_, ply)
        if not IsValid(ply) then return end
        if not CheckRateLimit(ply, "save", 0.5) then return end
        if not VH.IsVipHubAdmin(ply) then return end

        local len = net.ReadUInt(16)
        if len <= 0 or len > VH.MAX_NET_BYTES then return end
        local compressed = net.ReadData(len)
        if not compressed or #compressed ~= len then return end

        local rawJson = util.Decompress(compressed, VH.MAX_RAW_JSON)
        if not rawJson or #rawJson <= 2 or #rawJson > VH.MAX_RAW_JSON then return end

        local parsed = util.JSONToTable(rawJson)
        if type(parsed) ~= "table" then return end

        local prevCfg = VipHubServer.Config
        VipHubServer.Config = VH.SanitizeConfig(parsed)
        if not RebuildCompressedCache() then
            VipHubServer.Config = prevCfg
            RebuildCompressedCache()
            return
        end

        VipHubServer.Revision = VipHubServer.Revision + 1
        SaveConfigToDisk()
        BroadcastConfigSync()
    end)

    -- Сброс конфигурации к заводским настройкам (только SuperAdmin)
    net.Receive(VH.NET_RESET, function(_, ply)
        if not IsValid(ply) then return end
        if not CheckRateLimit(ply, "reset", 1.0) then return end
        if not VH.IsVipHubAdmin(ply) then return end

        VipHubServer.Config = VH.GetDefaultConfig()
        RebuildCompressedCache()
        VipHubServer.Revision = VipHubServer.Revision + 1
        SaveConfigToDisk()
        BroadcastConfigSync()
    end)

    -- Запрос открытия меню по команде
    net.Receive(VH.NET_REQ_OPEN, function(_, ply)
        if not IsValid(ply) then return end
        if not CheckRateLimit(ply, "req_open", 0.5) then return end
        SendOpenMenu(ply)
    end)

    hook.Add("PlayerSay", "VipHub_ChatOpenCommand", function(ply, text)
        if not IsValid(ply) then return end
        local low = string_lower(string_trim(text or ""))
        if low == "!viphub" or low == "/viphub" or low == "!випхаб" then
            if CheckRateLimit(ply, "chat_open", 0.6) then
                SendOpenMenu(ply)
            end
            return ""
        end
    end)
end

-- ============================================================================
-- КЛИЕНТСКАЯ ЧАСТЬ (3D2D + НЕОНОВЫЙ VGUI + ВИЗУАЛЬНЫЙ КОНСТРУКТОР)
-- ============================================================================

if CLIENT then
    local surface_SetFont = surface.SetFont
    local surface_GetTextSize = surface.GetTextSize
    local surface_SetDrawColor = surface.SetDrawColor
    local surface_SetMaterial = surface.SetMaterial
    local surface_DrawTexturedRect = surface.DrawTexturedRect
    local surface_DrawTexturedRectRotated = surface.DrawTexturedRectRotated
    local surface_PlaySound = surface.PlaySound
    local draw_RoundedBox = draw.RoundedBox
    local draw_RoundedBoxEx = draw.RoundedBoxEx
    local draw_SimpleText = draw.SimpleText
    local draw_SimpleTextOutlined = draw.SimpleTextOutlined
    local draw_NoTexture = draw.NoTexture
    local Lerp = Lerp
    local FrameTime = FrameTime

    -- Шрифты создаются 1 раз при загрузке файла
    surface.CreateFont("VipHub_Title", { font = "Roboto", size = 24, weight = 800, extended = true })
    surface.CreateFont("VipHub_Sub", { font = "Roboto", size = 14, weight = 500, extended = true })
    surface.CreateFont("VipHub_Tab", { font = "Roboto", size = 16, weight = 700, extended = true })
    surface.CreateFont("VipHub_SecHead", { font = "Roboto", size = 18, weight = 800, extended = true })
    surface.CreateFont("VipHub_CardTitle", { font = "Roboto", size = 19, weight = 700, extended = true })
    surface.CreateFont("VipHub_CardDesc", { font = "Roboto", size = 15, weight = 500, extended = true })
    surface.CreateFont("VipHub_HeroTitle", { font = "Roboto", size = 28, weight = 800, extended = true })
    surface.CreateFont("VipHub_HeroDesc", { font = "Roboto", size = 16, weight = 500, extended = true })
    surface.CreateFont("VipHub_Btn", { font = "Roboto", size = 16, weight = 800, extended = true })
    surface.CreateFont("VipHub_BtnSub", { font = "Roboto", size = 12, weight = 500, extended = true })
    surface.CreateFont("VipHub_Small", { font = "Roboto", size = 14, weight = 600, extended = true })
    surface.CreateFont("VipHub_Tiny", { font = "Roboto", size = 12, weight = 700, extended = true })

    -- Кэш материалов и цветов (ноль аллокаций в горячих хуках)
    local matCache = {}
    local UI = {}
    function UI.GetMat(path)
        local key = (type(path) == "string" and path ~= "") and path or "icon16/star.png"
        local m = matCache[key]
        if not m then
            m = Material(key, "smooth")
            matCache[key] = m
        end
        return m
    end

    local COL = {}
    COL.BG_MAIN = Color(11, 13, 21, 250)
    COL.BG_HEADER = Color(16, 19, 31, 255)
    COL.BG_SIDEBAR = Color(14, 17, 27, 245)
    COL.BG_CONTENT = Color(15, 18, 29, 240)
    COL.BG_CARD = Color(22, 26, 40, 245)
    COL.BG_CARD_HOV = Color(29, 34, 52, 252)
    COL.BG_INPUT = Color(18, 21, 33, 255)
    COL.TEXT_WHITE = Color(245, 248, 255)
    COL.TEXT_SOFT = Color(195, 205, 225)
    COL.TEXT_MUTED = Color(140, 152, 178)
    COL.BLACK_OUTLINE = Color(0, 0, 0, 220)
    COL.DARK_TXT = Color(14, 16, 24)
    COL.DANGER = Color(255, 70, 95)
    COL.SUCCESS = Color(45, 230, 145)
    COL.SEL_HL = Color(0, 180, 255, 110)
    COL.NPC_OFFSET = Vector(0, 0, 82)
    COL.NPC_GOLD = Color(255, 215, 0, 255)

    -- Раздельные scratch-цвета, чтобы DrawNeonBox никогда не перезаписывал bgCol!
    COL.SCRATCH = Color(255, 255, 255, 255)
    COL.BORDER_SCRATCH = Color(255, 255, 255, 255)
    COL.GLOW_SCRATCH = Color(255, 255, 255, 255)

    local NEON_PRESETS = {
        { name = "Золотой",    r = 255, g = 205, b = 45  },
        { name = "Неон-Циан",  r = 0,   g = 215, b = 255 },
        { name = "Маджента",   r = 255, g = 65,  b = 180 },
        { name = "Огонь",      r = 255, g = 120, b = 35  },
        { name = "Изумруд",    r = 50,  g = 235, b = 150 },
        { name = "Ультра",     r = 125, g = 115, b = 255 },
        { name = "Рубин",      r = 255, g = 70,  b = 95  },
        { name = "Небесный",   r = 65,  g = 165, b = 255 }
    }

    local ICON_PRESETS = {
        "icon16/award_star_gold_2.png",
        "icon16/award_star_gold_1.png",
        "icon16/star.png",
        "icon16/heart.png",
        "icon16/shield.png",
        "icon16/shield_add.png",
        "icon16/world.png",
        "icon16/fire.png",
        "icon16/lightning.png",
        "icon16/gun.png",
        "icon16/music.png",
        "icon16/money.png",
        "icon16/money_add.png",
        "icon16/color_swatch.png",
        "icon16/color_wheel.png",
        "icon16/wand.png",
        "icon16/cog.png",
        "icon16/lock.png",
        "icon16/key.png",
        "icon16/group.png",
        "icon16/group_key.png",
        "icon16/comment.png",
        "icon16/comments.png",
        "icon16/link.png",
        "icon16/cart.png",
        "icon16/clock.png",
        "icon16/calendar.png",
        "icon16/wrench.png",
        "icon16/wrench_orange.png",
        "icon16/rosette.png",
        "icon16/door_in.png",
        "icon16/cut.png",
        "icon16/hammer.png",
        "icon16/medal_gold_1.png",
        "icon16/information.png",
        "icon16/add.png"
    }

    function UI.TempCol(r, g, b, a)
        COL.SCRATCH.r = math_floor(r)
        COL.SCRATCH.g = math_floor(g)
        COL.SCRATCH.b = math_floor(b)
        COL.SCRATCH.a = math_floor(a or 255)
        return COL.SCRATCH
    end

    -- Отрисовка гладкой неоновой рамки (многослойное скругление без перезаписи bgCol)
    function UI.DrawNeonBox(radius, x, y, w, h, bgCol, r, g, b, borderAlpha, glowAlpha)
        if glowAlpha and glowAlpha > 0 then
            COL.GLOW_SCRATCH.r = r
            COL.GLOW_SCRATCH.g = g
            COL.GLOW_SCRATCH.b = b
            COL.GLOW_SCRATCH.a = math_floor(glowAlpha)
            draw_RoundedBox(radius + 2, x - 1, y - 1, w + 2, h + 2, COL.GLOW_SCRATCH)
        end
        COL.BORDER_SCRATCH.r = r
        COL.BORDER_SCRATCH.g = g
        COL.BORDER_SCRATCH.b = b
        COL.BORDER_SCRATCH.a = math_floor(borderAlpha or 160)
        draw_RoundedBox(radius, x, y, w, h, COL.BORDER_SCRATCH)
        draw_RoundedBox(math_max(2, radius - 1), x + 1, y + 1, w - 2, h - 2, bgCol)
    end

    -- Точный перенос строк (с поддержкой кириллицы и \n)
    function UI.WrapTextLines(text, font, maxW)
        local lines = {}
        if not text or text == "" then return lines end
        surface_SetFont(font)
        maxW = math_max(60, maxW)

        local paragraphs = string.Explode("\n", text, false)
        for _, para in ipairs(paragraphs) do
            if para == "" then
                table_insert(lines, "")
            else
                local current = ""
                for word in string_gmatch(para, "%S+") do
                    local test = (current == "") and word or (current .. " " .. word)
                    local tw = surface_GetTextSize(test)
                    if tw <= maxW then
                        current = test
                    else
                        if current ~= "" then
                            table_insert(lines, current)
                        end
                        current = word
                    end
                end
                if current ~= "" then
                    table_insert(lines, current)
                end
            end
        end
        return lines
    end

    -- Стилизация скроллбара в неоновом стиле
    function UI.StyleScrollBar(scroll, r, g, b)
        local vbar = scroll:GetVBar()
        if not IsValid(vbar) then return end
        vbar:SetWide(6)
        vbar:SetHideButtons(true)
        vbar.Paint = function(s, w, h)
            draw_RoundedBox(3, 0, 0, w, h, UI.TempCol(255, 255, 255, 14))
        end
        vbar.btnGrip.Paint = function(s, w, h)
            local a = s:IsHovered() and 220 or 125
            draw_RoundedBox(3, 0, 0, w, h, UI.TempCol(r or 255, g or 200, b or 40, a))
        end
    end

    -- 3D2D над головой NPC (оптимизировано, без аллокаций каждый кадр)
    function ENT:Draw()
        self:DrawModel()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        if lp:GetPos():DistToSqr(self:GetPos()) > 250000 then return end

        local ang = lp:EyeAngles()
        ang:RotateAroundAxis(ang:Forward(), 90)
        ang:RotateAroundAxis(ang:Right(), 90)

        local pulse = 0.55 + 0.45 * math_abs(math_sin(CurTime() * 3))
        COL.NPC_GOLD.a = math_floor(255 * pulse)

        cam.Start3D2D(self:GetPos() + COL.NPC_OFFSET, ang, 0.1)
            draw_SimpleTextOutlined("VIP HUB", "DermaLarge", 0, 0, COL.NPC_GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, COL.BLACK_OUTLINE)
            draw_SimpleTextOutlined("Нажми [E]", "Trebuchet24", 0, 34, COL.TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL.BLACK_OUTLINE)
        cam.End3D2D()
    end

    -- Состояние клиента
    VipHubClient = VipHubClient or {
        Config = VH.GetDefaultConfig(),
        Revision = 0,
        Frame = nil,
        ActiveTabId = nil,
        EditMode = false,
        ToastText = nil,
        ToastColor = COL.SUCCESS,
        ToastUntil = 0
    }

    function UI.ShowToast(msg, col)
        VipHubClient.ToastText = msg
        VipHubClient.ToastColor = col or COL.SUCCESS
        VipHubClient.ToastUntil = CurTime() + 3.0
    end

    function UI.SendConfigToServer(cfg)
        local jsonStr = util.TableToJSON(cfg, false)
        if not jsonStr then return end
        local comp = util.Compress(jsonStr)
        if not comp or #comp > VH.MAX_NET_BYTES then
            UI.ShowToast("Ошибка: конфиг слишком большой для сети!", COL.DANGER)
            return
        end
        net.Start(VH.NET_SAVE)
            net.WriteUInt(#comp, 16)
            net.WriteData(comp, #comp)
        net.SendToServer()
        UI.ShowToast("Изменения сохранены и применены!", COL.SUCCESS)
    end

    function UI.GenId(prefix)
        return (prefix or "id") .. "_" .. math_floor(CurTime() * 100) .. "_" .. math_random(1000, 9999)
    end

    -- ========================================================================
    -- НЕОНОВОЕ ОКНО ПРЯМОЙ СВЯЗИ (POPUP С КОПИРОВАНИЕМ)
    -- ========================================================================

    function UI.OpenContactPopup(title, desc, value, colTbl)
        local c = VH.SafeColorTbl(colTbl, 0, 180, 255)
        local pop = vgui.Create("DFrame")
        pop:SetSize(560, 290)
        pop:SetTitle("")
        pop:ShowCloseButton(false)
        pop:Center()
        pop:MakePopup()
        pop:SetAlpha(0)
        pop:AlphaTo(255, 0.14, 0)

        local descLines = UI.WrapTextLines(desc ~= "" and desc or "Свяжитесь напрямую по контакту ниже:", "VipHub_CardDesc", 490)

        pop.Paint = function(s, w, h)
            local pulse = math_abs(math_sin(CurTime() * 3))
            UI.DrawNeonBox(14, 0, 0, w, h, COL.BG_MAIN, c.r, c.g, c.b, 150 + pulse * 80, 35)
            draw_RoundedBox(0, 40, 68, w - 80, 2, UI.TempCol(c.r, c.g, c.b, 90))
            draw_SimpleTextOutlined(title ~= "" and title or "ПРЯМАЯ СВЯЗЬ", "VipHub_Title", w / 2, 36, UI.TempCol(c.r, c.g, c.b, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL.BLACK_OUTLINE)

            local y = 92
            for _, ln in ipairs(descLines) do
                draw_SimpleText(ln, "VipHub_CardDesc", w / 2, y, COL.TEXT_SOFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                y = y + 22
            end

            draw_RoundedBox(10, 80, 155, w - 160, 48, UI.TempCol(c.r, c.g, c.b, 22 + pulse * 18))
            draw_SimpleTextOutlined(value ~= "" and value or "@joremi_07", "VipHub_HeroTitle", w / 2, 179, COL.TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, COL.BLACK_OUTLINE)
        end

        local btnClose = vgui.Create("DButton", pop)
        btnClose:SetSize(32, 32)
        btnClose:SetPos(560 - 44, 14)
        btnClose:SetText("X")
        btnClose:SetFont("VipHub_Btn")
        btnClose:SetTextColor(COL.TEXT_SOFT)
        btnClose.Paint = function(s, w, h)
            draw_RoundedBox(8, 0, 0, w, h, s:IsHovered() and UI.TempCol(255, 70, 95, 190) or UI.TempCol(255, 255, 255, 18))
        end
        btnClose.DoClick = function()
            surface_PlaySound("UI/buttonclick.wav")
            pop:Close()
        end

        local btnCopy = vgui.Create("DButton", pop)
        btnCopy:SetSize(250, 44)
        btnCopy:SetPos((560 - 250) / 2, 224)
        btnCopy:SetText("СКОПИРОВАТЬ")
        btnCopy:SetFont("VipHub_Btn")
        btnCopy:SetTextColor(COL.DARK_TXT)
        btnCopy.Paint = function(s, w, h)
            local pulse = math_abs(math_sin(CurTime() * 4))
            local br = s:IsHovered() and 255 or (210 + pulse * 35)
            draw_RoundedBox(10, 0, 0, w, h, UI.TempCol(c.r, c.g, c.b, br))
        end
        btnCopy.DoClick = function()
            SetClipboardText(value ~= "" and value or "@joremi_07")
            btnCopy:SetText("СКОПИРОВАНО!")
            surface_PlaySound("buttons/blip1.wav")
        end
    end

    -- Выполнение действия кнопки/карточки
    function UI.ExecuteItemAction(action, value, popupTitle, popupDesc, colTbl, switchTabFn, closeMenuFn)
        surface_PlaySound("UI/buttonclick.wav")
        if action == "url" then
            local cleanUrl = VH.SanitizeActionValue("url", value)
            if cleanUrl ~= "" then
                gui.OpenURL(cleanUrl)
                UI.ShowToast("Открыта ссылка в браузере", COL.SUCCESS)
            end
        elseif action == "copy" then
            if value and value ~= "" then
                SetClipboardText(value)
                surface_PlaySound("buttons/blip1.wav")
                UI.ShowToast("Скопировано: " .. string_sub(value, 1, 42), COL.SUCCESS)
            end
        elseif action == "chat_cmd" then
            local cmd = VH.SanitizeActionValue("chat_cmd", value)
            if cmd ~= "" then
                LocalPlayer():ConCommand("say " .. cmd)
                if closeMenuFn then closeMenuFn() end
            end
        elseif action == "popup" then
            UI.OpenContactPopup(popupTitle, popupDesc, value, colTbl)
        elseif action == "switch_tab" then
            if switchTabFn and value and value ~= "" then
                switchTabFn(value)
            end
        end
    end

    -- ========================================================================
    -- ХЕЛПЕРЫ ДЛЯ МОДАЛЬНЫХ ОКОН КОНСТРУКТОРА (SUPERADMIN)
    -- ========================================================================

    function UI.CreateStyledInput(parent, labelText, initialVal, multiline, height)
        local wrap = vgui.Create("DPanel", parent)
        wrap:Dock(TOP)
        wrap:DockMargin(0, 0, 0, 10)
        wrap:SetTall((height or (multiline and 74 or 34)) + 20)
        wrap.Paint = function() end

        local lbl = vgui.Create("DLabel", wrap)
        lbl:Dock(TOP)
        lbl:SetTall(18)
        lbl:SetFont("VipHub_Small")
        lbl:SetTextColor(COL.TEXT_SOFT)
        lbl:SetText(labelText)

        local entry = vgui.Create("DTextEntry", wrap)
        entry:Dock(FILL)
        entry:DockMargin(0, 3, 0, 0)
        entry:SetFont("VipHub_CardDesc")
        entry:SetText(tostring(initialVal or ""))
        entry:SetMultiline(multiline == true)
        entry:SetTextColor(COL.TEXT_WHITE)
        entry:SetCursorColor(COL.TEXT_WHITE)
        entry:SetHighlightColor(COL.SEL_HL)
        entry.Paint = function(s, w, h)
            UI.DrawNeonBox(6, 0, 0, w, h, COL.BG_INPUT, 90, 110, 160, s:HasFocus() and 220 or 90, 0)
            s:DrawTextEntryText(COL.TEXT_WHITE, COL.SEL_HL, COL.TEXT_WHITE)
        end
        return entry
    end

    function UI.CreateColorPickerRow(parent, initialCol)
        local c = VH.SafeColorTbl(initialCol, 255, 205, 45)
        local wrap = vgui.Create("DPanel", parent)
        wrap:Dock(TOP)
        wrap:DockMargin(0, 0, 0, 10)
        wrap:SetTall(72)
        wrap.Paint = function() end

        local lbl = vgui.Create("DLabel", wrap)
        lbl:Dock(TOP)
        lbl:SetTall(18)
        lbl:SetFont("VipHub_Small")
        lbl:SetTextColor(COL.TEXT_SOFT)
        lbl:SetText("Неоновый цвет акцента (выбери пресет или введи R, G, B):")

        local presetsRow = vgui.Create("DPanel", wrap)
        presetsRow:Dock(TOP)
        presetsRow:SetTall(24)
        presetsRow:DockMargin(0, 3, 0, 4)
        presetsRow.Paint = function() end

        local rgbRow = vgui.Create("DPanel", wrap)
        rgbRow:Dock(TOP)
        rgbRow:SetTall(24)
        rgbRow.Paint = function() end

        local function MakeNumBox(val)
            local te = vgui.Create("DTextEntry", rgbRow)
            te:Dock(LEFT)
            te:SetWide(68)
            te:DockMargin(0, 0, 8, 0)
            te:SetNumeric(true)
            te:SetFont("VipHub_Small")
            te:SetText(tostring(val))
            te.Paint = function(s, w, h)
                UI.DrawNeonBox(5, 0, 0, w, h, COL.BG_INPUT, 90, 110, 160, 120, 0)
                s:DrawTextEntryText(COL.TEXT_WHITE, COL.SEL_HL, COL.TEXT_WHITE)
            end
            return te
        end

        local inR = MakeNumBox(c.r)
        local inG = MakeNumBox(c.g)
        local inB = MakeNumBox(c.b)

        local preview = vgui.Create("DPanel", rgbRow)
        preview:Dock(LEFT)
        preview:SetWide(110)
        preview.Paint = function(s, w, h)
            local rr = VH.SafeNum(inR:GetValue(), 255, 0, 255)
            local gg = VH.SafeNum(inG:GetValue(), 205, 0, 255)
            local bb = VH.SafeNum(inB:GetValue(), 45, 0, 255)
            draw_RoundedBox(6, 0, 0, w, h, UI.TempCol(rr, gg, bb, 255))
            draw_SimpleText("ПРЕВЬЮ", "VipHub_Tiny", w / 2, h / 2, COL.DARK_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        for _, p in ipairs(NEON_PRESETS) do
            local pb = vgui.Create("DButton", presetsRow)
            pb:Dock(LEFT)
            pb:SetWide(26)
            pb:DockMargin(0, 0, 6, 0)
            pb:SetText("")
            pb:SetTooltip(p.name)
            pb.Paint = function(s, w, h)
                draw_RoundedBox(6, 0, 0, w, h, UI.TempCol(p.r, p.g, p.b, 255))
                if s:IsHovered() then
                    draw_RoundedBox(6, 0, 0, w, h, UI.TempCol(255, 255, 255, 65))
                end
            end
            pb.DoClick = function()
                inR:SetText(tostring(p.r))
                inG:SetText(tostring(p.g))
                inB:SetText(tostring(p.b))
                surface_PlaySound("UI/buttonclick.wav")
            end
        end

        return function()
            return {
                r = math_floor(VH.SafeNum(inR:GetValue(), 255, 0, 255)),
                g = math_floor(VH.SafeNum(inG:GetValue(), 205, 0, 255)),
                b = math_floor(VH.SafeNum(inB:GetValue(), 45, 0, 255))
            }
        end
    end

    function UI.CreateIconPickerRow(parent, initialIcon)
        local wrap = vgui.Create("DPanel", parent)
        wrap:Dock(TOP)
        wrap:DockMargin(0, 0, 0, 10)
        wrap:SetTall(56)
        wrap.Paint = function() end

        local lbl = vgui.Create("DLabel", wrap)
        lbl:Dock(TOP)
        lbl:SetTall(18)
        lbl:SetFont("VipHub_Small")
        lbl:SetTextColor(COL.TEXT_SOFT)
        lbl:SetText("Иконка (путь icon16/... или выбор из списка):")

        local row = vgui.Create("DPanel", wrap)
        row:Dock(FILL)
        row:DockMargin(0, 3, 0, 0)
        row.Paint = function() end

        local entry = vgui.Create("DTextEntry", row)
        entry:Dock(FILL)
        entry:SetFont("VipHub_Small")
        entry:SetText(VH.SafeIcon(initialIcon, "icon16/star.png"))
        entry.Paint = function(s, w, h)
            UI.DrawNeonBox(6, 0, 0, w, h, COL.BG_INPUT, 90, 110, 160, 110, 0)
            s:DrawTextEntryText(COL.TEXT_WHITE, COL.SEL_HL, COL.TEXT_WHITE)
        end

        local combo = vgui.Create("DComboBox", row)
        combo:Dock(RIGHT)
        combo:SetWide(190)
        combo:DockMargin(8, 0, 0, 0)
        combo:SetValue("Выбрать иконку...")
        combo:SetFont("VipHub_Small")
        for _, ic in ipairs(ICON_PRESETS) do
            combo:AddChoice(string_gsub(ic, "^icon16/", ""), ic)
        end
        combo.OnSelect = function(_, _, _, data)
            if data then entry:SetText(data) end
        end

        local icoPrev = vgui.Create("DPanel", row)
        icoPrev:Dock(LEFT)
        icoPrev:SetWide(34)
        icoPrev:DockMargin(0, 0, 6, 0)
        icoPrev.Paint = function(s, w, h)
            draw_RoundedBox(6, 0, 0, w, h, COL.BG_CARD)
            surface_SetDrawColor(255, 255, 255, 255)
            surface_SetMaterial(UI.GetMat(entry:GetValue()))
            surface_DrawTexturedRect(w / 2 - 8, h / 2 - 8, 16, 16)
        end

        return entry
    end

    function UI.OpenConfirmDialog(title, msg, onConfirm)
        local d = vgui.Create("DFrame")
        d:SetSize(440, 180)
        d:SetTitle("")
        d:ShowCloseButton(false)
        d:Center()
        d:MakePopup()
        local lines = UI.WrapTextLines(msg, "VipHub_CardDesc", 390)
        d.Paint = function(s, w, h)
            UI.DrawNeonBox(12, 0, 0, w, h, COL.BG_MAIN, 255, 70, 95, 200, 30)
            draw_SimpleText(title, "VipHub_SecHead", w / 2, 28, COL.DANGER, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local y = 66
            for _, ln in ipairs(lines) do
                draw_SimpleText(ln, "VipHub_CardDesc", w / 2, y, COL.TEXT_SOFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                y = y + 20
            end
        end

        local btnYes = vgui.Create("DButton", d)
        btnYes:SetSize(160, 38)
        btnYes:SetPos(45, 126)
        btnYes:SetText("ПОДТВЕРДИТЬ")
        btnYes:SetFont("VipHub_Small")
        btnYes:SetTextColor(COL.TEXT_WHITE)
        btnYes.Paint = function(s, w, h)
            draw_RoundedBox(8, 0, 0, w, h, s:IsHovered() and UI.TempCol(255, 85, 105, 255) or UI.TempCol(215, 50, 75, 240))
        end
        btnYes.DoClick = function()
            surface_PlaySound("UI/buttonclick.wav")
            d:Close()
            if onConfirm then onConfirm() end
        end

        local btnNo = vgui.Create("DButton", d)
        btnNo:SetSize(160, 38)
        btnNo:SetPos(235, 126)
        btnNo:SetText("ОТМЕНА")
        btnNo:SetFont("VipHub_Small")
        btnNo:SetTextColor(COL.TEXT_SOFT)
        btnNo.Paint = function(s, w, h)
            draw_RoundedBox(8, 0, 0, w, h, s:IsHovered() and UI.TempCol(60, 68, 92, 240) or UI.TempCol(38, 44, 64, 240))
        end
        btnNo.DoClick = function()
            surface_PlaySound("UI/buttonclick.wav")
            d:Close()
        end
    end

    -- ========================================================================
    -- МОДАЛКИ РЕДАКТИРОВАНИЯ: ВКЛАДКА / ЭЛЕМЕНТ / ФУТЕР / ГЛОБАЛЬНЫЕ НАСТРОЙКИ
    -- ========================================================================

    function UI.OpenTabEditor(existingTab, onSave)
        local isNew = (existingTab == nil)
        local t = existingTab or {
            id = UI.GenId("tab"),
            title = "Новый раздел",
            subtitle = "Описание новой вкладки VIP Hub",
            badge = "NEW",
            icon = "icon16/star.png",
            color = { r = 0, g = 215, b = 255 },
            items = {}
        }

        local modal = vgui.Create("DFrame")
        modal:SetSize(520, 465)
        modal:SetTitle("")
        modal:ShowCloseButton(false)
        modal:DockPadding(0, 50, 0, 0)
        modal:Center()
        modal:MakePopup()
        modal.Paint = function(s, w, h)
            UI.DrawNeonBox(12, 0, 0, w, h, COL.BG_MAIN, 0, 215, 255, 190, 28)
            draw_SimpleText(isNew and "СОЗДАТЬ НОВУЮ ВКЛАДКУ" or "РЕДАКТИРОВАТЬ ВКЛАДКУ", "VipHub_SecHead", 20, 24, COL.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_RoundedBox(0, 16, 46, w - 32, 1, UI.TempCol(0, 215, 255, 80))
        end

        local body = vgui.Create("DScrollPanel", modal)
        body:Dock(FILL)
        body:DockMargin(14, 10, 14, 10)
        UI.StyleScrollBar(body, 0, 215, 255)

        local inTitle = UI.CreateStyledInput(body, "Название вкладки:", t.title, false)
        local inSub = UI.CreateStyledInput(body, "Подзаголовок сверху страницы:", t.subtitle, false)
        local inBadge = UI.CreateStyledInput(body, "Короткий маркер / бэйдж (например ХИТ, NEW, VIP+, AI):", t.badge, false)
        local inIcon = UI.CreateIconPickerRow(body, t.icon)
        local getCol = UI.CreateColorPickerRow(body, t.color)

        local foot = vgui.Create("DPanel", modal)
        foot:Dock(BOTTOM)
        foot:SetTall(44)
        foot:DockMargin(14, 0, 14, 12)
        foot.Paint = function() end

        local btnSave = vgui.Create("DButton", foot)
        btnSave:Dock(LEFT)
        btnSave:SetWide(235)
        btnSave:SetText("СОХРАНИТЬ ВКЛАДКУ")
        btnSave:SetFont("VipHub_Btn")
        btnSave:SetTextColor(COL.DARK_TXT)
        btnSave.Paint = function(s, w, h)
            draw_RoundedBox(8, 0, 0, w, h, s:IsHovered() and UI.TempCol(70, 245, 170, 255) or COL.SUCCESS)
        end
        btnSave.DoClick = function()
            local res = {
                id = t.id,
                title = VH.SafeStr(string_trim(inTitle:GetValue()), "Раздел", 40),
                subtitle = VH.SafeStr(string_trim(inSub:GetValue()), "", 180),
                badge = VH.SafeStr(string_trim(inBadge:GetValue()), "", 24),
                icon = VH.SafeIcon(inIcon:GetValue(), "icon16/star.png"),
                color = getCol(),
                items = t.items or {}
            }
            if res.title == "" then res.title = "Раздел" end
            surface_PlaySound("buttons/blip1.wav")
            modal:Close()
            if onSave then onSave(res) end
        end

        local btnCancel = vgui.Create("DButton", foot)
        btnCancel:Dock(RIGHT)
        btnCancel:SetWide(235)
        btnCancel:SetText("ОТМЕНА")
        btnCancel:SetFont("VipHub_Btn")
        btnCancel:SetTextColor(COL.TEXT_SOFT)
        btnCancel.Paint = function(s, w, h)
            draw_RoundedBox(8, 0, 0, w, h, s:IsHovered() and UI.TempCol(60, 68, 92, 240) or UI.TempCol(38, 44, 64, 240))
        end
        btnCancel.DoClick = function()
            surface_PlaySound("UI/buttonclick.wav")
            modal:Close()
        end
    end

    function UI.OpenItemEditor(existingItem, defaultType, defaultColor, onSave)
        local isNew = (existingItem == nil)
        local it = existingItem or {
            id = UI.GenId("item"),
            type = defaultType or "card",
            title = "Новый блок",
            desc = "Подробное описание функции, услуги или акции.",
            badge = "",
            icon = "icon16/star.png",
            color = table_Copy(defaultColor or { r = 255, g = 205, b = 45 }),
            highlight = false,
            action = (defaultType == "button") and "url" or "none",
            btnText = (defaultType == "button") and "ПЕРЕЙТИ" or "ОТКРЫТЬ",
            value = "",
            popupTitle = "",
            popupDesc = ""
        }

        local modal = vgui.Create("DFrame")
        modal:SetSize(580, math_min(ScrH() - 50, 690))
        modal:SetTitle("")
        modal:ShowCloseButton(false)
        modal:DockPadding(0, 50, 0, 0)
        modal:Center()
        modal:MakePopup()
        modal.Paint = function(s, w, h)
            UI.DrawNeonBox(12, 0, 0, w, h, COL.BG_MAIN, 255, 200, 40, 190, 28)
            draw_SimpleText(isNew and "ДОБАВИТЬ ЭЛЕМЕНТ" or "РЕДАКТИРОВАТЬ ЭЛЕМЕНТ", "VipHub_SecHead", 20, 24, COL.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_RoundedBox(0, 16, 46, w - 32, 1, UI.TempCol(255, 200, 40, 80))
        end

        local body = vgui.Create("DScrollPanel", modal)
        body:Dock(FILL)
        body:DockMargin(14, 10, 14, 10)
        UI.StyleScrollBar(body, 255, 200, 40)

        -- Тип блока
        local typeWrap = vgui.Create("DPanel", body)
        typeWrap:Dock(TOP)
        typeWrap:SetTall(52)
        typeWrap:DockMargin(0, 0, 0, 10)
        typeWrap.Paint = function() end
        local typeLbl = vgui.Create("DLabel", typeWrap)
        typeLbl:Dock(TOP)
        typeLbl:SetTall(18)
        typeLbl:SetFont("VipHub_Small")
        typeLbl:SetTextColor(COL.TEXT_SOFT)
        typeLbl:SetText("Тип блока:")

        local selectedType = it.type or "card"
        local typeCombo = vgui.Create("DComboBox", typeWrap)
        typeCombo:Dock(FILL)
        typeCombo:DockMargin(0, 3, 0, 0)
        typeCombo:SetFont("VipHub_Small")
        local typeNames = {
            card = "Карточка услуги / функции",
            section = "Неоновый заголовок раздела",
            button = "Крупная кликабельная кнопка",
            hero = "Главный баннер (Hero)"
        }
        for k, label in pairs(typeNames) do
            typeCombo:AddChoice(label, k, k == selectedType)
        end
        typeCombo.OnSelect = function(_, _, _, data)
            if data then selectedType = data end
        end

        local inTitle = UI.CreateStyledInput(body, "Заголовок:", it.title, false)
        local inDesc = UI.CreateStyledInput(body, "Описание (можно несколько строк):", it.desc, true, 76)
        local inBadge = UI.CreateStyledInput(body, "Психологический маркер / бэйдж (ХИТ, ЭКСКЛЮЗИВ, ТОП, +1 000 000):", it.badge, false)
        local inIcon = UI.CreateIconPickerRow(body, it.icon)
        local getCol = UI.CreateColorPickerRow(body, it.color)

        local chkWrap = vgui.Create("DPanel", body)
        chkWrap:Dock(TOP)
        chkWrap:SetTall(28)
        chkWrap:DockMargin(0, 0, 0, 10)
        chkWrap.Paint = function() end
        local chkHigh = vgui.Create("DCheckBoxLabel", chkWrap)
        chkHigh:Dock(LEFT)
        chkHigh:SetText("Усиленная неоновая подсветка (эффект ХИТ-карточки)")
        chkHigh:SetFont("VipHub_Small")
        chkHigh:SetTextColor(COL.TEXT_WHITE)
        chkHigh:SetValue(it.highlight == true)
        chkHigh:SizeToContents()

        -- Действие при нажатии
        local actWrap = vgui.Create("DPanel", body)
        actWrap:Dock(TOP)
        actWrap:SetTall(52)
        actWrap:DockMargin(0, 0, 0, 10)
        actWrap.Paint = function() end
        local actLbl = vgui.Create("DLabel", actWrap)
        actLbl:Dock(TOP)
        actLbl:SetTall(18)
        actLbl:SetFont("VipHub_Small")
        actLbl:SetTextColor(COL.TEXT_SOFT)
        actLbl:SetText("Действие кнопки (ссылка / копирование / команда / окно):")

        local selectedAct = it.action or "none"
        local actCombo = vgui.Create("DComboBox", actWrap)
        actCombo:Dock(FILL)
        actCombo:DockMargin(0, 3, 0, 0)
        actCombo:SetFont("VipHub_Small")
        local actNames = {
            none = "Без кнопки действия",
            url = "Открыть ссылку URL (https://...)",
            copy = "Скопировать текст/ссылку в буфер",
            chat_cmd = "Отправить команду в чат (например !кланинфо)",
            popup = "Показать неоновое окно связи (с копированием)",
            switch_tab = "Перейти на другую вкладку (по ID вкладки)"
        }
        for k, label in pairs(actNames) do
            actCombo:AddChoice(label, k, k == selectedAct)
        end
        actCombo.OnSelect = function(_, _, _, data)
            if data then selectedAct = data end
        end

        local inBtnText = UI.CreateStyledInput(body, "Текст на кнопке действия (например ПЕРЕЙТИ / КУПИТЬ):", it.btnText, false)
        local inValue = UI.CreateStyledInput(body, "Ссылка (https://...), команда чата, текст для копирования или ID вкладки:", it.value, false)
        local inPopTitle = UI.CreateStyledInput(body, "[Для окна связи] Заголовок окна (опционально):", it.popupTitle, false)
        local inPopDesc = UI.CreateStyledInput(body, "[Для окна связи] Текст внутри окна (опционально):", it.popupDesc, false)

        local foot = vgui.Create("DPanel", modal)
        foot:Dock(BOTTOM)
        foot:SetTall(44)
        foot:DockMargin(14, 0, 14, 12)
        foot.Paint = function() end

        local btnSave = vgui.Create("DButton", foot)
        btnSave:Dock(LEFT)
        btnSave:SetWide(265)
        btnSave:SetText("СОХРАНИТЬ ЭЛЕМЕНТ")
        btnSave:SetFont("VipHub_Btn")
        btnSave:SetTextColor(COL.DARK_TXT)
        btnSave.Paint = function(s, w, h)
            draw_RoundedBox(8, 0, 0, w, h, s:IsHovered() and UI.TempCol(70, 245, 170, 255) or COL.SUCCESS)
        end
        btnSave.DoClick = function()
            local res = {
                id = it.id,
                type = selectedType,
                title = VH.SafeStr(string_trim(inTitle:GetValue()), "Блок", 120),
                desc = VH.SafeStr(string_trim(inDesc:GetValue()), "", 600),
                badge = VH.SafeStr(string_trim(inBadge:GetValue()), "", 28),
                icon = VH.SafeIcon(inIcon:GetValue(), "icon16/star.png"),
                color = getCol(),
                highlight = chkHigh:GetChecked() == true,
                action = selectedAct,
                btnText = VH.SafeStr(string_trim(inBtnText:GetValue()), "ОТКРЫТЬ", 40),
                value = VH.SanitizeActionValue(selectedAct, inValue:GetValue()),
                popupTitle = VH.SafeStr(string_trim(inPopTitle:GetValue()), "", 80),
                popupDesc = VH.SafeStr(string_trim(inPopDesc:GetValue()), "", 240)
            }
            if res.title == "" then res.title = "Блок" end
            surface_PlaySound("buttons/blip1.wav")
            modal:Close()
            if onSave then onSave(res) end
        end

        local btnCancel = vgui.Create("DButton", foot)
        btnCancel:Dock(RIGHT)
        btnCancel:SetWide(265)
        btnCancel:SetText("ОТМЕНА")
        btnCancel:SetFont("VipHub_Btn")
        btnCancel:SetTextColor(COL.TEXT_SOFT)
        btnCancel.Paint = function(s, w, h)
            draw_RoundedBox(8, 0, 0, w, h, s:IsHovered() and UI.TempCol(60, 68, 92, 240) or UI.TempCol(38, 44, 64, 240))
        end
        btnCancel.DoClick = function()
            surface_PlaySound("UI/buttonclick.wav")
            modal:Close()
        end
    end

    function UI.OpenFooterBtnEditor(existingBtn, onSave)
        local isNew = (existingBtn == nil)
        local fb = existingBtn or {
            id = UI.GenId("ft"),
            label = "НОВАЯ КНОПКА",
            sublabel = "Ссылка / действие",
            icon = "icon16/link.png",
            color = { r = 0, g = 185, b = 255 },
            action = "url",
            value = "https://",
            popupTitle = "",
            popupDesc = ""
        }

        local modal = vgui.Create("DFrame")
        modal:SetSize(540, math_min(ScrH() - 50, 610))
        modal:SetTitle("")
        modal:ShowCloseButton(false)
        modal:DockPadding(0, 50, 0, 0)
        modal:Center()
        modal:MakePopup()
        modal.Paint = function(s, w, h)
            UI.DrawNeonBox(12, 0, 0, w, h, COL.BG_MAIN, 255, 65, 180, 190, 28)
            draw_SimpleText(isNew and "ДОБАВИТЬ КНОПКУ В НИЖНЮЮ ПАНЕЛЬ" or "РЕДАКТИРОВАТЬ НИЖНЮЮ КНОПКУ", "VipHub_SecHead", 20, 24, COL.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_RoundedBox(0, 16, 46, w - 32, 1, UI.TempCol(255, 65, 180, 80))
        end

        local body = vgui.Create("DScrollPanel", modal)
        body:Dock(FILL)
        body:DockMargin(14, 10, 14, 10)
        UI.StyleScrollBar(body, 255, 65, 180)

        local inLabel = UI.CreateStyledInput(body, "Текст кнопки:", fb.label, false)
        local inSub = UI.CreateStyledInput(body, "Маленькая подпись под текстом (опционально):", fb.sublabel, false)
        local inIcon = UI.CreateIconPickerRow(body, fb.icon)
        local getCol = UI.CreateColorPickerRow(body, fb.color)

        local actWrap = vgui.Create("DPanel", body)
        actWrap:Dock(TOP)
        actWrap:SetTall(52)
        actWrap:DockMargin(0, 0, 0, 10)
        actWrap.Paint = function() end
        local actLbl = vgui.Create("DLabel", actWrap)
        actLbl:Dock(TOP)
        actLbl:SetTall(18)
        actLbl:SetFont("VipHub_Small")
        actLbl:SetTextColor(COL.TEXT_SOFT)
        actLbl:SetText("Тип действия:")

        local selectedAct = fb.action or "url"
        local actCombo = vgui.Create("DComboBox", actWrap)
        actCombo:Dock(FILL)
        actCombo:DockMargin(0, 3, 0, 0)
        actCombo:SetFont("VipHub_Small")
        local actNames = {
            url = "Открыть ссылку URL (https://...)",
            popup = "Показать окно связи (с копированием)",
            copy = "Скопировать текст в буфер",
            chat_cmd = "Команда в чат",
            switch_tab = "Переключить на вкладку (по ID)"
        }
        for k, label in pairs(actNames) do
            actCombo:AddChoice(label, k, k == selectedAct)
        end
        actCombo.OnSelect = function(_, _, _, data)
            if data then selectedAct = data end
        end

        local inVal = UI.CreateStyledInput(body, "Ссылка (https://...) или значение действия:", fb.value, false)
        local inPopT = UI.CreateStyledInput(body, "[Для окна связи] Заголовок окна:", fb.popupTitle, false)
        local inPopD = UI.CreateStyledInput(body, "[Для окна связи] Описание окна:", fb.popupDesc, false)

        local foot = vgui.Create("DPanel", modal)
        foot:Dock(BOTTOM)
        foot:SetTall(44)
        foot:DockMargin(14, 0, 14, 12)
        foot.Paint = function() end

        local btnSave = vgui.Create("DButton", foot)
        btnSave:Dock(LEFT)
        btnSave:SetWide(245)
        btnSave:SetText("СОХРАНИТЬ КНОПКУ")
        btnSave:SetFont("VipHub_Btn")
        btnSave:SetTextColor(COL.DARK_TXT)
        btnSave.Paint = function(s, w, h)
            draw_RoundedBox(8, 0, 0, w, h, s:IsHovered() and UI.TempCol(70, 245, 170, 255) or COL.SUCCESS)
        end
        btnSave.DoClick = function()
            local res = {
                id = fb.id,
                label = VH.SafeStr(string_trim(inLabel:GetValue()), "КНОПКА", 48),
                sublabel = VH.SafeStr(string_trim(inSub:GetValue()), "", 48),
                icon = VH.SafeIcon(inIcon:GetValue(), "icon16/link.png"),
                color = getCol(),
                action = selectedAct,
                value = VH.SanitizeActionValue(selectedAct, inVal:GetValue()),
                popupTitle = VH.SafeStr(string_trim(inPopT:GetValue()), "", 80),
                popupDesc = VH.SafeStr(string_trim(inPopD:GetValue()), "", 240)
            }
            surface_PlaySound("buttons/blip1.wav")
            modal:Close()
            if onSave then onSave(res) end
        end

        local btnCancel = vgui.Create("DButton", foot)
        btnCancel:Dock(RIGHT)
        btnCancel:SetWide(245)
        btnCancel:SetText("ОТМЕНА")
        btnCancel:SetFont("VipHub_Btn")
        btnCancel:SetTextColor(COL.TEXT_SOFT)
        btnCancel.Paint = function(s, w, h)
            draw_RoundedBox(8, 0, 0, w, h, s:IsHovered() and UI.TempCol(60, 68, 92, 240) or UI.TempCol(38, 44, 64, 240))
        end
        btnCancel.DoClick = function()
            surface_PlaySound("UI/buttonclick.wav")
            modal:Close()
        end
    end

    function UI.OpenGlobalSettings(cfg, onSave, onReset)
        local modal = vgui.Create("DFrame")
        modal:SetSize(520, 430)
        modal:SetTitle("")
        modal:ShowCloseButton(false)
        modal:DockPadding(0, 50, 0, 0)
        modal:Center()
        modal:MakePopup()
        modal.Paint = function(s, w, h)
            UI.DrawNeonBox(12, 0, 0, w, h, COL.BG_MAIN, 255, 200, 40, 190, 28)
            draw_SimpleText("ГЛОБАЛЬНЫЕ НАСТРОЙКИ VIP HUB", "VipHub_SecHead", 20, 24, COL.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_RoundedBox(0, 16, 46, w - 32, 1, UI.TempCol(255, 200, 40, 80))
        end

        local body = vgui.Create("DScrollPanel", modal)
        body:Dock(FILL)
        body:DockMargin(14, 10, 14, 10)
        UI.StyleScrollBar(body, 255, 200, 40)

        local inTitle = UI.CreateStyledInput(body, "Заголовок окна VIP Hub:", cfg.title, false)
        local inSub = UI.CreateStyledInput(body, "Подзаголовок в шапке:", cfg.subtitle, false)
        local getCol = UI.CreateColorPickerRow(body, cfg.accent)

        local chkWrap = vgui.Create("DPanel", body)
        chkWrap:Dock(TOP)
        chkWrap:SetTall(30)
        chkWrap:DockMargin(0, 0, 0, 12)
        chkWrap.Paint = function() end
        local chkConf = vgui.Create("DCheckBoxLabel", chkWrap)
        chkConf:Dock(LEFT)
        chkConf:SetText("Праздничное конфетти при открытии меню (дофаминовый эффект)")
        chkConf:SetFont("VipHub_Small")
        chkConf:SetTextColor(COL.TEXT_WHITE)
        chkConf:SetValue(cfg.confetti ~= false)
        chkConf:SizeToContents()

        local btnReset = vgui.Create("DButton", body)
        btnReset:Dock(TOP)
        btnReset:SetTall(34)
        btnReset:SetText("СБРОСИТЬ ВЕСЬ VIP HUB К ЗАВОДСКИМ НАСТРОЙКАМ")
        btnReset:SetFont("VipHub_Small")
        btnReset:SetTextColor(COL.TEXT_WHITE)
        btnReset.Paint = function(s, w, h)
            UI.DrawNeonBox(8, 0, 0, w, h, UI.TempCol(60, 20, 30, 230), 255, 70, 95, s:IsHovered() and 240 or 140, 0)
        end
        btnReset.DoClick = function()
            UI.OpenConfirmDialog("СБРОС КОНФИГУРАЦИИ", "Все ваши правки вкладок и кнопок будут заменены стандартным шаблоном. Продолжить?", function()
                modal:Close()
                if onReset then onReset() end
            end)
        end

        local foot = vgui.Create("DPanel", modal)
        foot:Dock(BOTTOM)
        foot:SetTall(44)
        foot:DockMargin(14, 0, 14, 12)
        foot.Paint = function() end

        local btnSave = vgui.Create("DButton", foot)
        btnSave:Dock(LEFT)
        btnSave:SetWide(235)
        btnSave:SetText("СОХРАНИТЬ")
        btnSave:SetFont("VipHub_Btn")
        btnSave:SetTextColor(COL.DARK_TXT)
        btnSave.Paint = function(s, w, h)
            draw_RoundedBox(8, 0, 0, w, h, s:IsHovered() and UI.TempCol(70, 245, 170, 255) or COL.SUCCESS)
        end
        btnSave.DoClick = function()
            cfg.title = VH.SafeStr(string_trim(inTitle:GetValue()), "VIP HUB", 96)
            cfg.subtitle = VH.SafeStr(string_trim(inSub:GetValue()), "", 160)
            cfg.accent = getCol()
            cfg.confetti = chkConf:GetChecked() == true
            surface_PlaySound("buttons/blip1.wav")
            modal:Close()
            if onSave then onSave() end
        end

        local btnCancel = vgui.Create("DButton", foot)
        btnCancel:Dock(RIGHT)
        btnCancel:SetWide(235)
        btnCancel:SetText("ОТМЕНА")
        btnCancel:SetFont("VipHub_Btn")
        btnCancel:SetTextColor(COL.TEXT_SOFT)
        btnCancel.Paint = function(s, w, h)
            draw_RoundedBox(8, 0, 0, w, h, s:IsHovered() and UI.TempCol(60, 68, 92, 240) or UI.TempCol(38, 44, 64, 240))
        end
        btnCancel.DoClick = function()
            surface_PlaySound("UI/buttonclick.wav")
            modal:Close()
        end
    end

    -- ========================================================================
    -- ГЛАВНОЕ ОКНО VIP HUB (НЕОНОВЫЙ ИНТЕРФЕЙС + LIVE КОНСТРУКТОР)
    -- ========================================================================

    function UI.OpenVipHubUI(preserveTab)
        if IsValid(VipHubClient.Frame) then
            VipHubClient.Frame:Remove()
        end

        local cfg = VipHubClient.Config or VH.GetDefaultConfig()
        if not cfg.tabs or #cfg.tabs == 0 then
            cfg = VH.GetDefaultConfig()
            VipHubClient.Config = cfg
        end

        local isAdmin = VH.IsVipHubAdmin(LocalPlayer())
        if not isAdmin then
            VipHubClient.EditMode = false
        end

        local fw = math_min(ScrW() - 40, 1100)
        local fh = math_min(ScrH() - 40, 780)

        -- Конфетти при открытии (только при новом открытии, не при live-обновлении редактора)
        local confettiParticles = {}
        if cfg.confetti ~= false and not preserveTab then
            for i = 1, 95 do
                table_insert(confettiParticles, {
                    x = math_random(0, fw),
                    y = math_random(-600, -30),
                    size = math_random(6, 12),
                    color = HSVToColor(math_random(0, 360), math_Rand(0.75, 1), math_Rand(0.85, 1)),
                    speedY = math_random(170, 380),
                    speedX = math_random(-55, 55),
                    rot = math_random(0, 360),
                    rotSpeed = math_random(-200, 200)
                })
            end
        end

        local frame = vgui.Create("DFrame")
        VipHubClient.Frame = frame
        frame:SetSize(fw, fh)
        frame:SetTitle("")
        frame:ShowCloseButton(false)
        frame:SetDraggable(true)
        frame:DockPadding(0, 68, 0, 0)
        frame:Center()
        frame:MakePopup()
        if not preserveTab then
            frame:SetAlpha(0)
            frame:AlphaTo(255, 0.16, 0)
        end

        local accent = VH.SafeColorTbl(cfg.accent, 255, 200, 40)

        frame.Paint = function(s, w, h)
            local pulse = math_abs(math_sin(CurTime() * 2.2))
            UI.DrawNeonBox(16, 0, 0, w, h, COL.BG_MAIN, accent.r, accent.g, accent.b, 110 + pulse * 60, 24)
            draw_RoundedBoxEx(15, 1, 1, w - 2, 66, COL.BG_HEADER, true, true, false, false)
            draw_RoundedBox(0, 1, 66, w - 2, 2, UI.TempCol(accent.r, accent.g, accent.b, 100 + pulse * 55))

            draw_SimpleTextOutlined(cfg.title or "VIP HUB", "VipHub_Title", 22, 24, UI.TempCol(accent.r, accent.g, accent.b, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, COL.BLACK_OUTLINE)
            draw_SimpleText(cfg.subtitle or "", "VipHub_Sub", 22, 48, COL.TEXT_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        -- Конфетти и всплывающие уведомления поверх интерфейса
        frame.PaintOver = function(s, w, h)
            if #confettiParticles > 0 then
                local ft = math_clamp(FrameTime(), 0, 0.05)
                draw_NoTexture()
                for i = #confettiParticles, 1, -1 do
                    local p = confettiParticles[i]
                    p.y = p.y + p.speedY * ft
                    p.x = p.x + p.speedX * ft
                    p.rot = p.rot + p.rotSpeed * ft
                    surface_SetDrawColor(p.color)
                    surface_DrawTexturedRectRotated(p.x, p.y, p.size, p.size, p.rot)
                    if p.y > h + 24 then
                        table_remove(confettiParticles, i)
                    end
                end
            end

            if VipHubClient.ToastText and CurTime() < VipHubClient.ToastUntil then
                local tc = VipHubClient.ToastColor or COL.SUCCESS
                surface_SetFont("VipHub_Small")
                local tw = surface_GetTextSize(VipHubClient.ToastText)
                local bw = tw + 36
                local bx = (w - bw) / 2
                local by = 76
                UI.DrawNeonBox(10, bx, by, bw, 34, COL.BG_HEADER, tc.r, tc.g, tc.b, 220, 28)
                draw_SimpleText(VipHubClient.ToastText, "VipHub_Small", w / 2, by + 17, COL.TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        -- Кнопка закрытия
        local btnClose = vgui.Create("DButton", frame)
        btnClose:SetSize(36, 36)
        btnClose:SetPos(fw - 50, 15)
        btnClose:SetText("X")
        btnClose:SetFont("VipHub_Btn")
        btnClose:SetTextColor(COL.TEXT_SOFT)
        btnClose.Paint = function(s, w, h)
            local hov = s:IsHovered()
            draw_RoundedBox(10, 0, 0, w, h, hov and UI.TempCol(255, 70, 95, 220) or UI.TempCol(255, 255, 255, 16))
        end
        btnClose.DoClick = function()
            surface_PlaySound("UI/buttonclick.wav")
            frame:Close()
        end

        local RebuildUI

        -- Кнопки SuperAdmin-конструктора в шапке
        if isAdmin then
            local btnSettings = vgui.Create("DButton", frame)
            btnSettings:SetSize(124, 34)
            btnSettings:SetPos(fw - 182, 16)
            btnSettings:SetText("НАСТРОЙКИ")
            btnSettings:SetFont("VipHub_Tiny")
            btnSettings:SetTextColor(COL.TEXT_WHITE)
            btnSettings.Paint = function(s, w, h)
                UI.DrawNeonBox(9, 0, 0, w, h, s:IsHovered() and COL.BG_CARD_HOV or COL.BG_CARD, 130, 145, 255, s:IsHovered() and 230 or 120, 0)
            end
            btnSettings.DoClick = function()
                surface_PlaySound("UI/buttonclick.wav")
                UI.OpenGlobalSettings(cfg, function()
                    UI.SendConfigToServer(cfg)
                    RebuildUI()
                end, function()
                    net.Start(VH.NET_RESET)
                    net.SendToServer()
                    UI.ShowToast("Сброс к заводским настройкам...", COL.SUCCESS)
                end)
            end

            local btnEdit = vgui.Create("DButton", frame)
            btnEdit:SetSize(185, 34)
            btnEdit:SetPos(fw - 375, 16)
            btnEdit:SetText(VipHubClient.EditMode and "КОНСТРУКТОР: ВКЛ" or "КОНСТРУКТОР: ВЫКЛ")
            btnEdit:SetFont("VipHub_Tiny")
            btnEdit:SetTextColor(VipHubClient.EditMode and COL.DARK_TXT or COL.TEXT_WHITE)
            btnEdit.Paint = function(s, w, h)
                if VipHubClient.EditMode then
                    local pulse = math_abs(math_sin(CurTime() * 4))
                    draw_RoundedBox(9, 0, 0, w, h, UI.TempCol(50, 235, 150, 215 + pulse * 40))
                else
                    UI.DrawNeonBox(9, 0, 0, w, h, s:IsHovered() and COL.BG_CARD_HOV or COL.BG_CARD, 50, 235, 150, s:IsHovered() and 230 or 120, 0)
                end
            end
            btnEdit.DoClick = function()
                surface_PlaySound("UI/buttonclick.wav")
                VipHubClient.EditMode = not VipHubClient.EditMode
                btnEdit:SetText(VipHubClient.EditMode and "КОНСТРУКТОР: ВКЛ" or "КОНСТРУКТОР: ВЫКЛ")
                btnEdit:SetTextColor(VipHubClient.EditMode and COL.DARK_TXT or COL.TEXT_WHITE)
                RebuildUI()
            end
        end

        -- Проверка активной вкладки
        local function FindTabById(tabId)
            for idx, tb in ipairs(cfg.tabs) do
                if tb.id == tabId then return tb, idx end
            end
            return cfg.tabs[1], 1
        end

        if not preserveTab or not VipHubClient.ActiveTabId then
            VipHubClient.ActiveTabId = cfg.tabs[1].id
        end
        local activeTab, activeTabIdx = FindTabById(VipHubClient.ActiveTabId)
        VipHubClient.ActiveTabId = activeTab.id

        -- ====================================================================
        -- НИЖНЯЯ ПАНЕЛЬ БЫСТРЫХ КНОПОК (ФУТЕР — ПОЛНОСТЬЮ НАСТРАИВАЕМЫЙ)
        -- ====================================================================

        local footerH = VipHubClient.EditMode and 84 or 66
        local footerPanel = vgui.Create("DPanel", frame)
        footerPanel:Dock(BOTTOM)
        footerPanel:SetTall(footerH)
        footerPanel:DockMargin(14, 10, 14, 14)
        footerPanel.Paint = function() end

        local footerBtns = {}
        local function BuildFooter()
            footerPanel:Clear()
            footerBtns = {}
            local list = cfg.footer or {}

            for idx, fb in ipairs(list) do
                local col = VH.SafeColorTbl(fb.color, 0, 180, 255)
                local holder = vgui.Create("DPanel", footerPanel)
                holder.Paint = function() end
                table_insert(footerBtns, holder)

                local btn = vgui.Create("DButton", holder)
                btn:Dock(FILL)
                btn:SetText("")
                local hoverFrac = 0
                btn.Paint = function(s, w, h)
                    local ft = math_clamp(FrameTime(), 0, 0.05)
                    hoverFrac = Lerp(ft * 12, hoverFrac, s:IsHovered() and 1 or 0)
                    local pulse = math_abs(math_sin(CurTime() * 3.5 + idx))
                    local bgA = 35 + pulse * 18 + hoverFrac * 45
                    UI.DrawNeonBox(12, 0, 0, w, h, UI.TempCol(col.r * 0.2, col.g * 0.2, col.b * 0.2, 245), col.r, col.g, col.b, 140 + pulse * 55 + hoverFrac * 60, 20 + hoverFrac * 25)
                    draw_RoundedBox(11, 2, 2, w - 4, h - 4, UI.TempCol(col.r, col.g, col.b, bgA))

                    local hasSub = fb.sublabel and fb.sublabel ~= ""
                    local cy = hasSub and (h / 2 - 9) or (h / 2)
                    surface_SetFont("VipHub_Btn")
                    local tw = surface_GetTextSize(fb.label or "")
                    local totalW = tw + 24
                    local startX = math_max(12, (w - totalW) / 2)

                    surface_SetDrawColor(255, 255, 255, 255)
                    surface_SetMaterial(UI.GetMat(fb.icon))
                    surface_DrawTexturedRect(startX, cy - 8, 16, 16)

                    draw_SimpleTextOutlined(fb.label or "", "VipHub_Btn", startX + 24, cy, COL.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, COL.BLACK_OUTLINE)
                    if hasSub then
                        draw_SimpleText(fb.sublabel, "VipHub_BtnSub", w / 2, h / 2 + 12, UI.TempCol(col.r, col.g, col.b, 235), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end
                end
                btn.DoClick = function()
                    UI.ExecuteItemAction(fb.action, fb.value, fb.popupTitle, fb.popupDesc, col, function(targetId)
                        VipHubClient.ActiveTabId = targetId
                        RebuildUI()
                    end, function()
                        if IsValid(frame) then frame:Close() end
                    end)
                end

                if VipHubClient.EditMode then
                    local bar = vgui.Create("DPanel", holder)
                    bar:Dock(TOP)
                    bar:SetTall(20)
                    bar:DockMargin(0, 0, 0, 3)
                    bar.Paint = function() end

                    local bEdit = vgui.Create("DButton", bar)
                    bEdit:Dock(LEFT)
                    bEdit:SetWide(54)
                    bEdit:SetText("РЕД.")
                    bEdit:SetFont("VipHub_Tiny")
                    bEdit:SetTextColor(COL.TEXT_WHITE)
                    bEdit.Paint = function(s, w, h)
                        draw_RoundedBox(5, 0, 0, w, h, s:IsHovered() and UI.TempCol(70, 150, 255, 230) or UI.TempCol(45, 70, 130, 210))
                    end
                    bEdit.DoClick = function()
                        UI.OpenFooterBtnEditor(fb, function(updated)
                            cfg.footer[idx] = updated
                            UI.SendConfigToServer(cfg)
                            RebuildUI()
                        end)
                    end

                    local bDel = vgui.Create("DButton", bar)
                    bDel:Dock(RIGHT)
                    bDel:SetWide(48)
                    bDel:SetText("УДАЛ.")
                    bDel:SetFont("VipHub_Tiny")
                    bDel:SetTextColor(COL.TEXT_WHITE)
                    bDel.Paint = function(s, w, h)
                        draw_RoundedBox(5, 0, 0, w, h, s:IsHovered() and UI.TempCol(255, 70, 95, 240) or UI.TempCol(150, 40, 55, 210))
                    end
                    bDel.DoClick = function()
                        UI.OpenConfirmDialog("УДАЛИТЬ КНОПКУ?", "Удалить кнопку «" .. (fb.label or "") .. "» из нижней панели?", function()
                            table_remove(cfg.footer, idx)
                            UI.SendConfigToServer(cfg)
                            RebuildUI()
                        end)
                    end
                end
            end

            if VipHubClient.EditMode and #list < VH.MAX_FOOTER_BTNS then
                local addBtn = vgui.Create("DButton", footerPanel)
                addBtn:SetText("+ КНОПКА")
                addBtn:SetFont("VipHub_Small")
                addBtn:SetTextColor(COL.SUCCESS)
                addBtn.Paint = function(s, w, h)
                    UI.DrawNeonBox(12, 0, 0, w, h, s:IsHovered() and COL.BG_CARD_HOV or COL.BG_CARD, 50, 235, 150, 180, 15)
                end
                addBtn.DoClick = function()
                    UI.OpenFooterBtnEditor(nil, function(newBtn)
                        cfg.footer = cfg.footer or {}
                        table_insert(cfg.footer, newBtn)
                        UI.SendConfigToServer(cfg)
                        RebuildUI()
                    end)
                end
                table_insert(footerBtns, addBtn)
            end

            footerPanel.PerformLayout = function(s, w, h)
                local count = #footerBtns
                if count == 0 then return end
                local gap = 10
                local eachW = math_floor((w - gap * (count - 1)) / count)
                local x = 0
                for i, p in ipairs(footerBtns) do
                    if IsValid(p) then
                        local bw = (i == count) and (w - x) or eachW
                        p:SetPos(x, 0)
                        p:SetSize(bw, h)
                        x = x + bw + gap
                    end
                end
            end
            footerPanel:InvalidateLayout(true)
        end

        -- ====================================================================
        -- ОСНОВНАЯ РАБОЧАЯ ОБЛАСТЬ: СЛЕВА ВКЛАДКИ, СПРАВА КОНТЕНТ
        -- ====================================================================

        local bodyWrap = vgui.Create("DPanel", frame)
        bodyWrap:Dock(FILL)
        bodyWrap:DockMargin(14, 12, 14, 0)
        bodyWrap.Paint = function() end

        -- Левая колонка вкладок (не наезжает даже при 20+ вкладках!)
        local sidebar = vgui.Create("DPanel", bodyWrap)
        sidebar:Dock(LEFT)
        sidebar:SetWide(256)
        sidebar:DockMargin(0, 0, 12, 0)
        sidebar.Paint = function(s, w, h)
            UI.DrawNeonBox(12, 0, 0, w, h, COL.BG_SIDEBAR, 70, 82, 120, 90, 0)
        end

        local tabScroll = vgui.Create("DScrollPanel", sidebar)
        tabScroll:Dock(FILL)
        tabScroll:DockMargin(8, 8, 8, 8)
        UI.StyleScrollBar(tabScroll, accent.r, accent.g, accent.b)

        -- Правая область контента
        local contentWrap = vgui.Create("DPanel", bodyWrap)
        contentWrap:Dock(FILL)
        contentWrap.Paint = function(s, w, h)
            local tc = VH.SafeColorTbl(activeTab.color, 255, 205, 45)
            UI.DrawNeonBox(12, 0, 0, w, h, COL.BG_CONTENT, tc.r, tc.g, tc.b, 95, 0)
        end

        local function BuildSidebar()
            tabScroll:Clear()

            for idx, tab in ipairs(cfg.tabs) do
                local tc = VH.SafeColorTbl(tab.color, 255, 205, 45)
                local isActive = (tab.id == VipHubClient.ActiveTabId)

                local itemBox = vgui.Create("DPanel", tabScroll)
                itemBox:Dock(TOP)
                itemBox:SetTall(VipHubClient.EditMode and 74 or 52)
                itemBox:DockMargin(0, 0, 4, 8)
                itemBox.Paint = function() end

                local btn = vgui.Create("DButton", itemBox)
                btn:Dock(TOP)
                btn:SetTall(50)
                btn:SetText("")
                local hFrac = isActive and 1 or 0
                btn.Paint = function(s, w, h)
                    local ft = math_clamp(FrameTime(), 0, 0.05)
                    hFrac = Lerp(ft * 12, hFrac, (isActive or s:IsHovered()) and 1 or 0)
                    local pulse = isActive and math_abs(math_sin(CurTime() * 3.5)) or 0

                    local bg = isActive and UI.TempCol(tc.r * 0.2, tc.g * 0.2, tc.b * 0.2, 245) or (s:IsHovered() and COL.BG_CARD_HOV or COL.BG_CARD)
                    UI.DrawNeonBox(10, 0, 0, w, h, bg, tc.r, tc.g, tc.b, isActive and (175 + pulse * 65) or (40 + hFrac * 90), isActive and 22 or 0)

                    -- Левый неоновый маркер активности
                    if isActive then
                        draw_RoundedBox(4, 3, 8, 4, h - 16, UI.TempCol(tc.r, tc.g, tc.b, 255))
                    end

                    surface_SetDrawColor(255, 255, 255, 255)
                    surface_SetMaterial(UI.GetMat(tab.icon))
                    surface_DrawTexturedRect(14, h / 2 - 8, 16, 16)

                    local titleTxt = tab.title or "Вкладка"
                    local titleCol = isActive and COL.TEXT_WHITE or (s:IsHovered() and COL.TEXT_WHITE or COL.TEXT_SOFT)
                    draw_SimpleText(titleTxt, "VipHub_Tab", 38, h / 2, titleCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                    -- Психологический бэйдж справа (рисуется только если не наезжает на заголовок)
                    if tab.badge and tab.badge ~= "" then
                        surface_SetFont("VipHub_Tab")
                        local ttw = surface_GetTextSize(titleTxt)
                        surface_SetFont("VipHub_Tiny")
                        local bw = surface_GetTextSize(tab.badge) + 12
                        if 38 + ttw + 8 <= w - bw - 8 then
                            draw_RoundedBox(6, w - bw - 8, h / 2 - 9, bw, 18, UI.TempCol(tc.r, tc.g, tc.b, isActive and 235 or 55))
                            draw_SimpleText(tab.badge, "VipHub_Tiny", w - bw / 2 - 8, h / 2, isActive and COL.DARK_TXT or UI.TempCol(tc.r, tc.g, tc.b, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        end
                    end
                end
                btn.DoClick = function()
                    surface_PlaySound("UI/buttonclick.wav")
                    VipHubClient.ActiveTabId = tab.id
                    RebuildUI()
                end

                if VipHubClient.EditMode then
                    local ctrl = vgui.Create("DPanel", itemBox)
                    ctrl:Dock(TOP)
                    ctrl:SetTall(20)
                    ctrl:DockMargin(0, 3, 0, 0)
                    ctrl.Paint = function() end

                    local function MakeMiniBtn(lblTxt, wBtn, colR, colG, colB, fn)
                        local mb = vgui.Create("DButton", ctrl)
                        mb:Dock(LEFT)
                        mb:SetWide(wBtn)
                        mb:DockMargin(0, 0, 4, 0)
                        mb:SetText(lblTxt)
                        mb:SetFont("VipHub_Tiny")
                        mb:SetTextColor(COL.TEXT_WHITE)
                        mb.Paint = function(s, w, h)
                            draw_RoundedBox(5, 0, 0, w, h, UI.TempCol(colR, colG, colB, s:IsHovered() and 240 or 165))
                        end
                        mb.DoClick = fn
                    end

                    MakeMiniBtn("^", 24, 65, 80, 125, function()
                        if idx > 1 then
                            cfg.tabs[idx], cfg.tabs[idx - 1] = cfg.tabs[idx - 1], cfg.tabs[idx]
                            UI.SendConfigToServer(cfg)
                            RebuildUI()
                        end
                    end)
                    MakeMiniBtn("v", 24, 65, 80, 125, function()
                        if idx < #cfg.tabs then
                            cfg.tabs[idx], cfg.tabs[idx + 1] = cfg.tabs[idx + 1], cfg.tabs[idx]
                            UI.SendConfigToServer(cfg)
                            RebuildUI()
                        end
                    end)
                    MakeMiniBtn("РЕД.", 66, 50, 125, 220, function()
                        UI.OpenTabEditor(tab, function(updated)
                            cfg.tabs[idx] = updated
                            UI.SendConfigToServer(cfg)
                            RebuildUI()
                        end)
                    end)
                    MakeMiniBtn("УДАЛ.", 66, 200, 45, 70, function()
                        if #cfg.tabs <= 1 then
                            UI.ShowToast("Нельзя удалить последнюю вкладку!", COL.DANGER)
                            return
                        end
                        UI.OpenConfirmDialog("УДАЛИТЬ ВКЛАДКУ?", "Удалить вкладку «" .. (tab.title or "") .. "» и все её блоки?", function()
                            table_remove(cfg.tabs, idx)
                            if VipHubClient.ActiveTabId == tab.id then
                                VipHubClient.ActiveTabId = cfg.tabs[1].id
                            end
                            UI.SendConfigToServer(cfg)
                            RebuildUI()
                        end)
                    end)
                end
            end

            if VipHubClient.EditMode and #cfg.tabs < VH.MAX_TABS then
                local btnAddTab = vgui.Create("DButton", tabScroll)
                btnAddTab:Dock(TOP)
                btnAddTab:SetTall(42)
                btnAddTab:DockMargin(0, 4, 4, 4)
                btnAddTab:SetText("+ НОВАЯ ВКЛАДКА")
                btnAddTab:SetFont("VipHub_Small")
                btnAddTab:SetTextColor(COL.SUCCESS)
                btnAddTab.Paint = function(s, w, h)
                    UI.DrawNeonBox(10, 0, 0, w, h, s:IsHovered() and COL.BG_CARD_HOV or COL.BG_CARD, 50, 235, 150, 190, 16)
                end
                btnAddTab.DoClick = function()
                    UI.OpenTabEditor(nil, function(newTab)
                        table_insert(cfg.tabs, newTab)
                        VipHubClient.ActiveTabId = newTab.id
                        UI.SendConfigToServer(cfg)
                        RebuildUI()
                    end)
                end
            end
        end

        -- ====================================================================
        -- РЕНДЕРИНГ КОНТЕНТА АКТИВНОЙ ВКЛАДКИ (БЕЗ НАЛОЖЕНИЙ И ОБРЕЗАНИЙ)
        -- ====================================================================

        local function BuildContent()
            contentWrap:Clear()
            activeTab, activeTabIdx = FindTabById(VipHubClient.ActiveTabId)
            local tc = VH.SafeColorTbl(activeTab.color, 255, 205, 45)

            -- Верхняя шапка активной вкладки
            local tabHead = vgui.Create("DPanel", contentWrap)
            tabHead:Dock(TOP)
            tabHead:SetTall(58)
            tabHead:DockMargin(12, 10, 12, 4)
            tabHead.Paint = function(s, w, h)
                draw_RoundedBox(10, 0, 0, w, h, UI.TempCol(tc.r, tc.g, tc.b, 20))
                draw_RoundedBox(4, 0, 8, 4, h - 16, UI.TempCol(tc.r, tc.g, tc.b, 240))
                surface_SetDrawColor(255, 255, 255, 255)
                surface_SetMaterial(UI.GetMat(activeTab.icon))
                surface_DrawTexturedRect(16, 12, 18, 18)

                draw_SimpleText(activeTab.title or "", "VipHub_CardTitle", 42, 21, UI.TempCol(tc.r, tc.g, tc.b, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                if activeTab.subtitle and activeTab.subtitle ~= "" then
                    draw_SimpleText(activeTab.subtitle, "VipHub_Sub", 16, 44, COL.TEXT_SOFT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
                if VipHubClient.EditMode then
                    draw_SimpleText("ID: " .. (activeTab.id or ""), "VipHub_Tiny", w - 12, 16, COL.TEXT_MUTED, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
            end

            -- Панель быстрого добавления элементов в режиме конструктора
            if VipHubClient.EditMode then
                local addBar = vgui.Create("DPanel", contentWrap)
                addBar:Dock(TOP)
                addBar:SetTall(36)
                addBar:DockMargin(12, 2, 12, 6)
                addBar.Paint = function() end

                local addTypes = {
                    { label = "+ КАРТОЧКА",    t = "card",    r = 50,  g = 235, b = 150 },
                    { label = "+ РАЗДЕЛ",      t = "section", r = 255, g = 205, b = 45  },
                    { label = "+ КНОПКА",      t = "button",  r = 0,   g = 205, b = 255 },
                    { label = "+ БАННЕР HERO", t = "hero",    r = 255, g = 75,  b = 175 }
                }

                for _, at in ipairs(addTypes) do
                    local ab = vgui.Create("DButton", addBar)
                    ab:Dock(LEFT)
                    ab:SetWide(145)
                    ab:DockMargin(0, 0, 8, 0)
                    ab:SetText(at.label)
                    ab:SetFont("VipHub_Tiny")
                    ab:SetTextColor(COL.TEXT_WHITE)
                    ab.Paint = function(s, w, h)
                        UI.DrawNeonBox(8, 0, 0, w, h, s:IsHovered() and COL.BG_CARD_HOV or COL.BG_CARD, at.r, at.g, at.b, s:IsHovered() and 240 or 150, 0)
                    end
                    ab.DoClick = function()
                        if #(activeTab.items or {}) >= VH.MAX_ITEMS_PER_TAB then
                            UI.ShowToast("Достигнут лимит элементов на вкладке!", COL.DANGER)
                            return
                        end
                        UI.OpenItemEditor(nil, at.t, tc, function(newItem)
                            activeTab.items = activeTab.items or {}
                            table_insert(activeTab.items, newItem)
                            UI.SendConfigToServer(cfg)
                            RebuildUI()
                        end)
                    end
                end
            end

            local scroll = vgui.Create("DScrollPanel", contentWrap)
            scroll:Dock(FILL)
            scroll:DockMargin(10, 4, 10, 10)
            UI.StyleScrollBar(scroll, tc.r, tc.g, tc.b)

            local items = activeTab.items or {}

            -- Пустая вкладка
            if #items == 0 then
                local empty = vgui.Create("DPanel", scroll)
                empty:Dock(TOP)
                empty:SetTall(120)
                empty:DockMargin(6, 20, 6, 0)
                empty.Paint = function(s, w, h)
                    UI.DrawNeonBox(12, 0, 0, w, h, COL.BG_CARD, tc.r, tc.g, tc.b, 90, 0)
                    draw_SimpleText("В этой вкладке пока нет элементов", "VipHub_CardTitle", w / 2, h / 2 - 10, COL.TEXT_SOFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    draw_SimpleText(VipHubClient.EditMode and "Нажми кнопки «+ КАРТОЧКА» или «+ КНОПКА» сверху, чтобы наполнить раздел!" or "Скоро здесь появятся новые предложения.", "VipHub_Small", w / 2, h / 2 + 16, COL.TEXT_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                return
            end

            local function AttachAdminControls(parentPanel, idx, item)
                if not VipHubClient.EditMode then return end
                local bar = vgui.Create("DPanel", parentPanel)
                bar:SetSize(166, 22)
                bar.Paint = function() end

                local function Mini(txt, bw, r, g, b, fn)
                    local mb = vgui.Create("DButton", bar)
                    mb:Dock(LEFT)
                    mb:SetWide(bw)
                    mb:DockMargin(0, 0, 3, 0)
                    mb:SetText(txt)
                    mb:SetFont("VipHub_Tiny")
                    mb:SetTextColor(COL.TEXT_WHITE)
                    mb.Paint = function(s, w, h)
                        draw_RoundedBox(5, 0, 0, w, h, UI.TempCol(r, g, b, s:IsHovered() and 245 or 180))
                    end
                    mb.DoClick = fn
                end

                Mini("^", 22, 65, 80, 125, function()
                    if idx > 1 then
                        items[idx], items[idx - 1] = items[idx - 1], items[idx]
                        UI.SendConfigToServer(cfg)
                        RebuildUI()
                    end
                end)
                Mini("v", 22, 65, 80, 125, function()
                    if idx < #items then
                        items[idx], items[idx + 1] = items[idx + 1], items[idx]
                        UI.SendConfigToServer(cfg)
                        RebuildUI()
                    end
                end)
                Mini("РЕД.", 54, 45, 130, 230, function()
                    UI.OpenItemEditor(item, item.type, tc, function(updated)
                        items[idx] = updated
                        UI.SendConfigToServer(cfg)
                        RebuildUI()
                    end)
                end)
                Mini("УДАЛ.", 56, 210, 45, 70, function()
                    UI.OpenConfirmDialog("УДАЛИТЬ ЭЛЕМЕНТ?", "Удалить «" .. (item.title or "элемент") .. "»?", function()
                        table_remove(items, idx)
                        UI.SendConfigToServer(cfg)
                        RebuildUI()
                    end)
                end)

                parentPanel._adminBar = bar
            end

            local function SwitchTabFn(targetId)
                VipHubClient.ActiveTabId = targetId
                RebuildUI()
            end
            local function CloseMenuFn()
                if IsValid(frame) then frame:Close() end
            end

            for idx, item in ipairs(items) do
                local ic = VH.SafeColorTbl(item.color, tc.r, tc.g, tc.b)
                local itype = item.type or "card"

                if itype == "section" then
                    -- Неоновый разделитель раздела
                    local sec = vgui.Create("DPanel", scroll)
                    sec:Dock(TOP)
                    sec:SetTall(item.desc ~= "" and 54 or 38)
                    sec:DockMargin(4, 12, 8, 6)
                    AttachAdminControls(sec, idx, item)

                    sec.PerformLayout = function(s, w, h)
                        if IsValid(s._adminBar) then
                            s._adminBar:SetPos(w - s._adminBar:GetWide() - 4, 4)
                        end
                    end
                    sec.Paint = function(s, w, h)
                        draw_RoundedBox(8, 0, 0, w, h, UI.TempCol(ic.r, ic.g, ic.b, 18))
                        draw_RoundedBox(0, 0, h - 2, w, 2, UI.TempCol(ic.r, ic.g, ic.b, 135))
                        surface_SetDrawColor(255, 255, 255, 255)
                        surface_SetMaterial(UI.GetMat(item.icon))
                        surface_DrawTexturedRect(12, 10, 16, 16)

                        draw_SimpleText(item.title or "", "VipHub_SecHead", 36, 18, UI.TempCol(ic.r, ic.g, ic.b, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                        if item.badge and item.badge ~= "" and not VipHubClient.EditMode then
                            surface_SetFont("VipHub_Tiny")
                            local bw = surface_GetTextSize(item.badge) + 14
                            draw_RoundedBox(6, w - bw - 10, 9, bw, 18, UI.TempCol(ic.r, ic.g, ic.b, 45))
                            draw_SimpleText(item.badge, "VipHub_Tiny", w - bw / 2 - 10, 18, UI.TempCol(ic.r, ic.g, ic.b, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        end

                        if item.desc and item.desc ~= "" then
                            draw_SimpleText(item.desc, "VipHub_Sub", 12, 39, COL.TEXT_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        end
                    end

                elseif itype == "hero" then
                    -- Крупный центральный Hero-баннер с пульсирующим ореолом
                    local hero = vgui.Create("DPanel", scroll)
                    hero:Dock(TOP)
                    hero:DockMargin(4, 8, 8, 10)
                    AttachAdminControls(hero, idx, item)

                    local cachedLines = {}
                    local cachedW = 0
                    local hasBtn = (item.action and item.action ~= "none")

                    local ctaBtn
                    if hasBtn then
                        ctaBtn = vgui.Create("DButton", hero)
                        ctaBtn:SetSize(300, 46)
                        ctaBtn:SetText("")
                        ctaBtn.Paint = function(s, w, h)
                            local pulse = math_abs(math_sin(CurTime() * 4))
                            local hov = s:IsHovered()
                            UI.DrawNeonBox(12, 0, 0, w, h, UI.TempCol(ic.r, ic.g, ic.b, hov and 255 or (215 + pulse * 35)), 255, 255, 255, hov and 140 or 45, hov and 30 or 16)
                            draw_SimpleText(item.btnText ~= "" and item.btnText or "ПОДРОБНЕЕ", "VipHub_Btn", w / 2, h / 2, COL.DARK_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        end
                        ctaBtn.DoClick = function()
                            UI.ExecuteItemAction(item.action, item.value, item.popupTitle, item.popupDesc, ic, SwitchTabFn, CloseMenuFn)
                        end
                    end

                    hero.PerformLayout = function(s, w, h)
                        if IsValid(s._adminBar) then
                            s._adminBar:SetPos(w - s._adminBar:GetWide() - 10, 10)
                        end
                        local textW = math_max(200, w - 80)
                        if cachedW ~= textW then
                            cachedW = textW
                            cachedLines = UI.WrapTextLines(item.desc or "", "VipHub_HeroDesc", textW)
                        end
                        local descH = #cachedLines * 22
                        local neededH = 165 + descH + (hasBtn and 68 or 14)
                        if s:GetTall() ~= neededH then
                            s:SetTall(neededH)
                        end
                        if IsValid(ctaBtn) then
                            ctaBtn:SetPos((w - ctaBtn:GetWide()) / 2, neededH - 60)
                        end
                    end

                    hero.Paint = function(s, w, h)
                        local pulse = math_abs(math_sin(CurTime() * 2.5))
                        UI.DrawNeonBox(14, 0, 0, w, h, UI.TempCol(18 + ic.r * 0.06, 20 + ic.g * 0.06, 32 + ic.b * 0.06, 248), ic.r, ic.g, ic.b, 150 + pulse * 80, 26)

                        local cx, cy = w / 2, 66
                        local rad = 36 + pulse * 7
                        draw_RoundedBox(math_floor(rad), cx - rad, cy - rad, rad * 2, rad * 2, UI.TempCol(ic.r, ic.g, ic.b, 28 + pulse * 22))
                        draw_RoundedBox(24, cx - 24, cy - 24, 48, 48, UI.TempCol(ic.r, ic.g, ic.b, 55))

                        surface_SetDrawColor(255, 255, 255, 255)
                        surface_SetMaterial(UI.GetMat(item.icon))
                        surface_DrawTexturedRect(cx - 16, cy - 16, 32, 32)

                        if item.badge and item.badge ~= "" then
                            surface_SetFont("VipHub_Tiny")
                            local bw = surface_GetTextSize(item.badge) + 18
                            draw_RoundedBox(8, 14, 14, bw, 22, UI.TempCol(ic.r, ic.g, ic.b, 225))
                            draw_SimpleText(item.badge, "VipHub_Tiny", 14 + bw / 2, 25, COL.DARK_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        end

                        draw_SimpleTextOutlined(item.title or "", "VipHub_HeroTitle", cx, 126, UI.TempCol(ic.r, ic.g, ic.b, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, COL.BLACK_OUTLINE)

                        local y = 158
                        for _, ln in ipairs(cachedLines) do
                            draw_SimpleText(ln, "VipHub_HeroDesc", cx, y, COL.TEXT_SOFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                            y = y + 22
                        end
                    end

                elseif itype == "button" then
                    -- Крупная кликабельная неоновая CTA-кнопка
                    local bWrap = vgui.Create("DPanel", scroll)
                    bWrap:Dock(TOP)
                    bWrap:SetTall(VipHubClient.EditMode and 86 or 64)
                    bWrap:DockMargin(4, 6, 8, 6)
                    bWrap.Paint = function() end

                    local bigBtn = vgui.Create("DButton", bWrap)
                    bigBtn:Dock(FILL)
                    bigBtn:DockMargin(0, VipHubClient.EditMode and 24 or 0, 0, 0)
                    bigBtn:SetText("")
                    local hFrac = 0
                    bigBtn.Paint = function(s, w, h)
                        local ft = math_clamp(FrameTime(), 0, 0.05)
                        hFrac = Lerp(ft * 12, hFrac, s:IsHovered() and 1 or 0)
                        local pulse = math_abs(math_sin(CurTime() * 3.5))
                        UI.DrawNeonBox(12, 0, 0, w, h, UI.TempCol(ic.r * 0.2, ic.g * 0.2, ic.b * 0.2, 245), ic.r, ic.g, ic.b, 155 + pulse * 60 + hFrac * 40, 22)

                        surface_SetDrawColor(255, 255, 255, 255)
                        surface_SetMaterial(UI.GetMat(item.icon))
                        surface_DrawTexturedRect(18, h / 2 - 10, 20, 20)

                        local hasDesc = item.desc and item.desc ~= ""
                        draw_SimpleTextOutlined(item.title or "КНОПКА", "VipHub_CardTitle", 48, hasDesc and (h / 2 - 9) or (h / 2), COL.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, COL.BLACK_OUTLINE)
                        if hasDesc then
                            draw_SimpleText(item.desc, "VipHub_Sub", 48, h / 2 + 12, COL.TEXT_SOFT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        end

                        local rightTxt = (item.btnText ~= "" and item.btnText or "ПЕРЕЙТИ") .. " >>"
                        surface_SetFont("VipHub_Small")
                        local rtw = surface_GetTextSize(rightTxt) + 22
                        draw_RoundedBox(8, w - rtw - 14, h / 2 - 15, rtw, 30, UI.TempCol(ic.r, ic.g, ic.b, 210 + hFrac * 45))
                        draw_SimpleText(rightTxt, "VipHub_Small", w - rtw / 2 - 14, h / 2, COL.DARK_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end
                    bigBtn.DoClick = function()
                        UI.ExecuteItemAction(item.action, item.value, item.popupTitle, item.popupDesc, ic, SwitchTabFn, CloseMenuFn)
                    end

                    AttachAdminControls(bWrap, idx, item)
                    bWrap.PerformLayout = function(s, w, h)
                        if IsValid(s._adminBar) then
                            s._adminBar:SetPos(w - s._adminBar:GetWide() - 2, 0)
                        end
                    end

                else
                    -- Премиальная карточка услуги / функции (card)
                    local card = vgui.Create("DPanel", scroll)
                    card:Dock(TOP)
                    card:DockMargin(4, 4, 8, 6)
                    AttachAdminControls(card, idx, item)

                    local hasAction = (item.action and item.action ~= "none")
                    local actBtn
                    if hasAction then
                        actBtn = vgui.Create("DButton", card)
                        actBtn:SetSize(136, 36)
                        actBtn:SetText("")
                        actBtn.Paint = function(s, w, h)
                            local hov = s:IsHovered()
                            local pulse = math_abs(math_sin(CurTime() * 3.5))
                            UI.DrawNeonBox(9, 0, 0, w, h, UI.TempCol(ic.r, ic.g, ic.b, hov and 255 or (195 + pulse * 35)), 255, 255, 255, hov and 120 or 30, hov and 18 or 0)
                            draw_SimpleText(item.btnText ~= "" and item.btnText or "ОТКРЫТЬ", "VipHub_Tiny", w / 2, h / 2, COL.DARK_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        end
                        actBtn.DoClick = function()
                            UI.ExecuteItemAction(item.action, item.value, item.popupTitle, item.popupDesc, ic, SwitchTabFn, CloseMenuFn)
                        end
                    end

                    local cachedLines = {}
                    local cachedW = 0
                    local topPad = VipHubClient.EditMode and 28 or 12

                    card.PerformLayout = function(s, w, h)
                        if IsValid(s._adminBar) then
                            s._adminBar:SetPos(w - s._adminBar:GetWide() - 8, 4)
                        end
                        local rightReserve = hasAction and 158 or 18
                        local textW = math_max(160, w - 64 - rightReserve)
                        if cachedW ~= textW then
                            cachedW = textW
                            cachedLines = UI.WrapTextLines(item.desc or "", "VipHub_CardDesc", textW)
                        end
                        local descH = (#cachedLines > 0) and (#cachedLines * 19 + 4) or 0
                        local neededH = math_max(60, topPad + 26 + descH + 12)
                        if s:GetTall() ~= neededH then
                            s:SetTall(neededH)
                        end
                        if IsValid(actBtn) then
                            actBtn:SetPos(w - actBtn:GetWide() - 14, math_floor((neededH - actBtn:GetTall()) / 2) + (VipHubClient.EditMode and 8 or 0))
                        end
                    end

                    local hFrac = 0
                    card.Paint = function(s, w, h)
                        local ft = math_clamp(FrameTime(), 0, 0.05)
                        local hov = s:IsHovered() or (IsValid(actBtn) and actBtn:IsHovered())
                        hFrac = Lerp(ft * 12, hFrac, hov and 1 or 0)
                        local pulse = item.highlight and math_abs(math_sin(CurTime() * 3.2)) or 0

                        local bgCol = item.highlight and UI.TempCol(24 + ic.r * 0.1, 24 + ic.g * 0.08, 34 + ic.b * 0.08, 248) or (hov and COL.BG_CARD_HOV or COL.BG_CARD)
                        local borderA = item.highlight and (145 + pulse * 95) or (50 + hFrac * 135)
                        UI.DrawNeonBox(11, 0, 0, w, h, bgCol, ic.r, ic.g, ic.b, borderA, item.highlight and (20 + pulse * 16) or (hFrac * 14))

                        -- Левая неоновая полоса
                        draw_RoundedBox(4, 3, 10, 4, h - 20, UI.TempCol(ic.r, ic.g, ic.b, item.highlight and 255 or (155 + hFrac * 100)))

                        -- Круглая подложка под иконку
                        local iconY = math_floor(h / 2) + (VipHubClient.EditMode and 6 or 0)
                        draw_RoundedBox(16, 16, iconY - 16, 32, 32, UI.TempCol(ic.r, ic.g, ic.b, item.highlight and (50 + pulse * 30) or (28 + hFrac * 25)))
                        surface_SetDrawColor(255, 255, 255, 255)
                        surface_SetMaterial(UI.GetMat(item.icon))
                        surface_DrawTexturedRect(24, iconY - 8, 16, 16)

                        -- Заголовок + психологический бэйдж рядом
                        local titleY = topPad + 10
                        local titleColor = item.highlight and UI.TempCol(ic.r, ic.g, ic.b, 255) or COL.TEXT_WHITE
                        draw_SimpleText(item.title or "", "VipHub_CardTitle", 58, titleY, titleColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                        if item.badge and item.badge ~= "" then
                            surface_SetFont("VipHub_CardTitle")
                            local tw = surface_GetTextSize(item.title or "")
                            surface_SetFont("VipHub_Tiny")
                            local bw = surface_GetTextSize(item.badge) + 14
                            local bx = 58 + tw + 10
                            local maxBx = w - (hasAction and 160 or 16) - bw
                            if bx <= maxBx then
                                draw_RoundedBox(6, bx, titleY - 9, bw, 18, UI.TempCol(ic.r, ic.g, ic.b, item.highlight and 235 or 55))
                                draw_SimpleText(item.badge, "VipHub_Tiny", bx + bw / 2, titleY, item.highlight and COL.DARK_TXT or UI.TempCol(ic.r, ic.g, ic.b, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                            end
                        end

                        -- Многострочное описание
                        local dy = topPad + 28
                        for _, ln in ipairs(cachedLines) do
                            draw_SimpleText(ln, "VipHub_CardDesc", 58, dy, COL.TEXT_SOFT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                            dy = dy + 19
                        end
                    end
                end
            end

            local bottomSpace = vgui.Create("DPanel", scroll)
            bottomSpace:Dock(TOP)
            bottomSpace:SetTall(18)
            bottomSpace.Paint = function() end
        end

        RebuildUI = function()
            if not IsValid(frame) then return end
            accent = VH.SafeColorTbl(cfg.accent, 255, 200, 40)
            footerPanel:SetTall(VipHubClient.EditMode and 84 or 66)
            BuildSidebar()
            BuildContent()
            BuildFooter()
            frame:InvalidateLayout(true)
        end

        RebuildUI()
    end

    -- ========================================================================
    -- ПРИЕМ ДАННЫХ ОТ СЕРВЕРА (ОТКРЫТИЕ И LIVE-СИНХРОНИЗАЦИЯ)
    -- ========================================================================

    function UI.ReadCompressedConfig()
        local len = net.ReadUInt(16)
        if len <= 0 or len > VH.MAX_NET_BYTES then return nil end
        local comp = net.ReadData(len)
        if not comp or #comp ~= len then return nil end
        local raw = util.Decompress(comp, VH.MAX_RAW_JSON)
        if not raw or #raw <= 2 then return nil end
        local parsed = util.JSONToTable(raw)
        if type(parsed) ~= "table" then return nil end
        return VH.SanitizeConfig(parsed)
    end

    net.Receive(VH.NET_OPEN, function()
        local rev = net.ReadUInt(32)
        local hasData = net.ReadBool()
        if hasData then
            local parsed = UI.ReadCompressedConfig()
            if parsed then
                VipHubClient.Config = parsed
                VipHubClient.Revision = rev
            end
        end
        UI.OpenVipHubUI(false)
    end)

    net.Receive(VH.NET_SYNC, function()
        local rev = net.ReadUInt(32)
        local parsed = UI.ReadCompressedConfig()
        if parsed then
            VipHubClient.Config = parsed
            VipHubClient.Revision = rev
            if IsValid(VipHubClient.Frame) then
                UI.OpenVipHubUI(true)
            end
        end
    end)

    concommand.Add("viphub_open", function()
        net.Start(VH.NET_REQ_OPEN)
        net.SendToServer()
    end)
end

