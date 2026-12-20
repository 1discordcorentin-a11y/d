-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_00_01_ironclad_config.lua
-- ============================================================================
-- IRONCLAD OMEGA V135 EMPEROR - CORE CONFIGURATION, ECONOMY & BRANDING
-- 1. Приоритетные данные Дедушки (Master Owner)
-- 2. 6 цветовых тем + 3 типа меню (глобальное переключение на весь сервер)
-- 3. 4 модели экономики (поинты имеют вес, защита от инфляции)
-- 4. Динамическое имя магазина (DedShop) и валюты (применяется везде)
-- 5. Каталог 27 модулей конструктора + универсальный мост экономики
-- ============================================================================

AddCSLuaFile()

_G.Ironclad = _G.Ironclad or {}
Ironclad.Version = "135.0 EMPEROR EDITION"
Ironclad.BuildDate = "2026"

-- ============================================================================
-- 1. ПРИОРИТЕТНЫЕ ДАННЫЕ ВЛАДЕЛЬЦА (ДЕДУШКА - MASTER OWNER)
-- ============================================================================
Ironclad.MasterOwners = {
    ["STEAM_0:1:381031819"] = true,
    ["STEAM_0:0:538740715"] = true,
}

Ironclad.AdminGroups = {
    ["superadmin"] = true,
    ["owner"]      = true,
    ["founder"]    = true,
    ["ga"]         = true,
    ["admin"]      = true,
    ["operator"]   = true,
}

-- Настройки по умолчанию (100% редактируются Дедушкой прямо в игре!)
Ironclad.DefaultSettings = {
    server_name        = "ДЕДУШКА | ПЕСОЧНИЦА",
    server_tagline     = "Уютный дом в Garry's Mod | DedShop & Ironclad V135",
    discord_url        = "https://discord.gg/f5JR7ssZu8",
    shop_name          = "DedShop",
    currency_name      = "поинтов",
    active_theme       = "cyber_neon",
    menu_style         = "neon_glass",
    f7_mode            = "v135",       -- v135 = Новый Центр/Навигатор | classic = Старый Хаб V123 -- neon_glass | cyber_sharp | royal_soft
    economy_model      = "balanced",   -- balanced | hardcore | event_boost | sandbox_free
    reward_mult        = 1.0,
    auth_enabled       = false,
    auth_always_ask    = false,
    turbo_enabled      = true,
    turbo_level        = 2,
    psyche_enabled     = true,
    chat_ads_enabled   = true,
    chat_ads_interval  = 600,          -- раз в 10 минут (не частит и не мозолит глаза)
    mika_exclusive_skin= "",           -- путь к .mdl модели, доступной ТОЛЬКО для Мики
    -- Настройки VIP-питомцев (DedShop + dedjo)
    pet_hp             = 200,          -- ХП питомцев (могут убить другие игроки)
    pet_dmg_player     = 2,            -- Мягкий урон по игрокам за попадание
    pet_dmg_npc        = 12,           -- Урон по NPC за попадание
    pet_rocket_dmg     = 2,            -- Мягкий урон ракеты вертушки
    pet_tp_dist        = 1000,         -- Дистанция телепортации к владельцу (юниты)
    pet_respawn_sec    = 60,           -- Возрождение после гибели (сек)
    pet_target_sec     = 12,           -- Сколько секунд питомец атакует цель владельца
    pet_defend_only    = true,         -- Атаковать только цель владельца / ответный огонь
    pet_allow_rockets  = true,         -- Разрешить ракеты у вертушки (с мягким уроном)
    -- Глобальная экономика (Грэк, NPC, игроки, кланы)
    economy_custom_pct  = 100,         -- Общий % множитель наград экономики (10..500)
    clan_xp_pct         = 100,         -- % множитель скорости прокачки кланов (10..500)
    grek_pts_per_player = 25,          -- Грэк: база поинтов за 1 убитого игрока в контракте
    grek_pts_per_npc    = 8,           -- Грэк: поинтов за 1 убитого NPC (меньше чем за игрока!)
    grek_pts_props      = 120,         -- Грэк: награда за 40 пропов
    grek_pts_online     = 180,         -- Грэк: награда за 20 минут онлайна
    welcome_delay      = 2.0,
}

Ironclad.Settings = Ironclad.Settings or table.Copy(Ironclad.DefaultSettings)

-- ============================================================================
-- 2. 4 МОДЕЛИ ЭКОНОМИКИ (ПОИНТЫ ИМЕЮТ РЕАЛЬНЫЙ ВЕС!)
-- ============================================================================
Ironclad.EconomyOrder = { "balanced", "hardcore", "event_boost", "sandbox_free" }

Ironclad.EconomyModels = {
    balanced = {
        id          = "balanced",
        name        = "Сбалансированная (По умолчанию)",
        desc        = "Поинты имеют реальный вес: адекватные награды, 5% налог рынка защищает от инфляции.",
        reward_mult = 1.0,
        market_tax  = 0.05,
        drek_mult   = 0.35, -- сбалансированные контракты Грэка, чтобы не ломать рынок
    },
    hardcore = {
        id          = "hardcore",
        name        = "Дефицитная (Высокая ценность)",
        desc        = "Каждая сотня на вес золота: награды x0.5, налог рынка 8%, редкие вещи ценятся максимально.",
        reward_mult = 0.5,
        market_tax  = 0.08,
        drek_mult   = 0.20,
    },
    event_boost = {
        id          = "event_boost",
        name        = "Ивент / Праздничный буст",
        desc        = "Отлично для выходных и мероприятий: награды x1.75, сниженный налог рынка 2%.",
        reward_mult = 1.75,
        market_tax  = 0.02,
        drek_mult   = 0.65,
    },
    sandbox_free = {
        id          = "sandbox_free",
        name        = "Свободная Песочница",
        desc        = "Щедрый режим без ограничений: награды x2.5, 0% налог на рынке игроков.",
        reward_mult = 2.5,
        market_tax  = 0.0,
        drek_mult   = 1.0,
    },
}

function Ironclad.GetEconomyModel()
    local id = Ironclad.Settings.economy_model or "balanced"
    return Ironclad.EconomyModels[id] or Ironclad.EconomyModels.balanced
end

function Ironclad.GetEconomyMultiplier()
    local m = Ironclad.GetEconomyModel()
    local custom = tonumber(Ironclad.Settings.reward_mult) or 1.0
    return math.Clamp((m.reward_mult or 1.0) * custom, 0.1, 10.0)
end

function Ironclad.GetMarketTax()
    local m = Ironclad.GetEconomyModel()
    return math.Clamp(tonumber(m.market_tax) or 0.05, 0, 0.25)
end

function Ironclad.GetShopName()
    local n = string.Trim(tostring(Ironclad.Settings.shop_name or ""))
    return n ~= "" and n or "DedShop"
end

function Ironclad.GetCurrencyName()
    local n = string.Trim(tostring(Ironclad.Settings.currency_name or ""))
    return n ~= "" and n or "поинтов"
end

-- ============================================================================
-- 3. 3 ГЛОБАЛЬНЫХ ТИПА МЕНЮ (МАКЕТЫ ИНТЕРФЕЙСА)
-- ============================================================================
Ironclad.MenuStyleOrder = { "neon_glass", "cyber_sharp", "royal_soft" }

Ironclad.MenuStyles = {
    neon_glass = {
        id        = "neon_glass",
        name      = "Неоновое Стекло",
        desc      = "Фирменный баланс: плавные скругления, тонкая неоновая рамка и мягкое свечение.",
        frameR    = 12,
        cardR     = 10,
        btnR      = 8,
        borderA   = 90,
        barW      = 3,
    },
    cyber_sharp = {
        id        = "cyber_sharp",
        name      = "Кибер-Грань",
        desc      = "Строгий технологичный интерфейс: чёткие грани, контрастные рамки и яркие акценты.",
        frameR    = 4,
        cardR     = 4,
        btnR      = 4,
        borderA   = 165,
        barW      = 4,
    },
    royal_soft = {
        id        = "royal_soft",
        name      = "Премиум-Плавность",
        desc      = "Воздушный стиль уровня AAA-игры: глубокие скругления, мягкие карточки без лишних линий.",
        frameR    = 16,
        cardR     = 14,
        btnR      = 12,
        borderA   = 45,
        barW      = 4,
    },
}

function Ironclad.GetMenuStyle(styleId)
    local id = styleId or Ironclad.Settings.menu_style or "neon_glass"
    return Ironclad.MenuStyles[id] or Ironclad.MenuStyles.neon_glass
end

-- ============================================================================
-- 4. СИСТЕМА ПРАВ И 2FA-ВЕРИФИКАЦИИ ВЛАДЕЛЬЦА
-- ============================================================================
function Ironclad.IsMasterOwner(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    return Ironclad.MasterOwners[ply:SteamID()] == true
end

function Ironclad.IsOwnerVerified(ply)
    return IsValid(ply) and ply:IsPlayer()
end

function Ironclad.IsDedushka(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if Ironclad.IsMasterOwner(ply) then return true end
    if ply:IsSuperAdmin() then return true end
    local grp = string.lower(tostring(ply:GetUserGroup() or ""))
    return grp == "superadmin" or grp == "owner" or grp == "founder"
end

function Ironclad.CanUseOwnerPower(ply)
    if not Ironclad.IsDedushka(ply) then return false end
    if Ironclad.IsMasterOwner(ply) and Ironclad.Settings.auth_enabled then
        return Ironclad.IsOwnerVerified(ply)
    end
    return true
end

function Ironclad.IsAdmin(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if Ironclad.IsDedushka(ply) then
        return Ironclad.CanUseOwnerPower(ply)
    end
    local grp = string.lower(tostring(ply:GetUserGroup() or ""))
    return Ironclad.AdminGroups[grp] == true or ply:IsAdmin()
end

-- ============================================================================
-- 5. 6 ГЛОБАЛЬНЫХ ЦВЕТОВЫХ ТЕМ
-- ============================================================================
Ironclad.ThemeOrder = {
    "cyber_neon",
    "imperial_gold",
    "crimson_core",
    "amethyst_pulse",
    "emerald_matrix",
    "arctic_glass",
}

Ironclad.Themes = {
    cyber_neon = {
        id = "cyber_neon", name = "Кибер-Неон",
        desc = "Фирменный стиль Ironclad: глубокий космос, циан и фиолетовый неон.",
        bg = Color(10, 14, 24, 246), bg2 = Color(16, 22, 36, 242), panel = Color(20, 28, 46, 235),
        card = Color(24, 34, 54, 225), header = Color(12, 18, 30, 252),
        accent = Color(0, 220, 255, 255), accent2 = Color(140, 82, 255, 255),
        gold = Color(255, 210, 75, 255), green = Color(40, 230, 140, 255),
        red = Color(255, 70, 95, 255), orange = Color(255, 165, 50, 255),
        text = Color(238, 244, 255, 255), muted = Color(145, 165, 195, 255),
        border = Color(0, 220, 255, 65), glow = Color(0, 220, 255, 28),
    },
    imperial_gold = {
        id = "imperial_gold", name = "Имперское Золото",
        desc = "Премиальный обсидиан с королевским золотом и теплым янтарем.",
        bg = Color(14, 12, 10, 248), bg2 = Color(22, 19, 15, 244), panel = Color(30, 26, 20, 236),
        card = Color(36, 31, 24, 228), header = Color(18, 15, 11, 252),
        accent = Color(255, 208, 70, 255), accent2 = Color(255, 145, 40, 255),
        gold = Color(255, 224, 110, 255), green = Color(75, 225, 130, 255),
        red = Color(255, 78, 78, 255), orange = Color(255, 160, 50, 255),
        text = Color(252, 246, 232, 255), muted = Color(185, 170, 145, 255),
        border = Color(255, 208, 70, 70), glow = Color(255, 208, 70, 28),
    },
    crimson_core = {
        id = "crimson_core", name = "Алый Реактор",
        desc = "Энергичный темный графит с неоново-алым свечением и пламенем.",
        bg = Color(16, 10, 14, 248), bg2 = Color(24, 15, 20, 244), panel = Color(32, 20, 27, 236),
        card = Color(40, 24, 33, 228), header = Color(20, 12, 16, 252),
        accent = Color(255, 56, 92, 255), accent2 = Color(255, 115, 55, 255),
        gold = Color(255, 210, 80, 255), green = Color(55, 225, 145, 255),
        red = Color(255, 60, 85, 255), orange = Color(255, 145, 50, 255),
        text = Color(255, 240, 244, 255), muted = Color(190, 150, 165, 255),
        border = Color(255, 56, 92, 75), glow = Color(255, 56, 92, 28),
    },
    amethyst_pulse = {
        id = "amethyst_pulse", name = "Неон-Аметист",
        desc = "Синтвейв-атмосфера: глубокий ультрафиолет, аметист и розовый неон.",
        bg = Color(14, 10, 24, 248), bg2 = Color(22, 16, 38, 244), panel = Color(30, 22, 50, 236),
        card = Color(36, 27, 60, 228), header = Color(18, 12, 30, 252),
        accent = Color(192, 92, 255, 255), accent2 = Color(255, 78, 175, 255),
        gold = Color(255, 212, 85, 255), green = Color(55, 235, 160, 255),
        red = Color(255, 75, 110, 255), orange = Color(255, 160, 65, 255),
        text = Color(246, 240, 255, 255), muted = Color(172, 155, 205, 255),
        border = Color(192, 92, 255, 75), glow = Color(192, 92, 255, 30),
    },
    emerald_matrix = {
        id = "emerald_matrix", name = "Изумрудная Матрица",
        desc = "Чистый технологичный стиль: темный сланец, изумруд и бирюза.",
        bg = Color(9, 16, 15, 248), bg2 = Color(14, 25, 23, 244), panel = Color(19, 34, 31, 236),
        card = Color(24, 42, 38, 228), header = Color(11, 20, 18, 252),
        accent = Color(0, 230, 138, 255), accent2 = Color(0, 200, 255, 255),
        gold = Color(255, 215, 80, 255), green = Color(40, 240, 150, 255),
        red = Color(255, 75, 90, 255), orange = Color(255, 170, 55, 255),
        text = Color(235, 255, 246, 255), muted = Color(145, 188, 172, 255),
        border = Color(0, 230, 138, 70), glow = Color(0, 230, 138, 28),
    },
    arctic_glass = {
        id = "arctic_glass", name = "Арктический Титан",
        desc = "Минимализм нового поколения: темная сталь и ледяной голубой неон.",
        bg = Color(14, 18, 24, 246), bg2 = Color(20, 26, 34, 242), panel = Color(27, 35, 46, 235),
        card = Color(33, 43, 56, 225), header = Color(16, 21, 28, 252),
        accent = Color(124, 212, 255, 255), accent2 = Color(180, 225, 255, 255),
        gold = Color(255, 216, 95, 255), green = Color(65, 230, 155, 255),
        red = Color(255, 85, 100, 255), orange = Color(255, 175, 70, 255),
        text = Color(242, 248, 255, 255), muted = Color(158, 178, 200, 255),
        border = Color(124, 212, 255, 72), glow = Color(124, 212, 255, 26),
    },
}

function Ironclad.GetTheme(themeId)
    local id = themeId or Ironclad.Settings.active_theme or "cyber_neon"
    return Ironclad.Themes[id] or Ironclad.Themes.cyber_neon
end

-- ============================================================================
-- 6. КАТАЛОГ ВСЕХ 27 МОДУЛЕЙ КОНСТРУКТОРА
-- ============================================================================
Ironclad.ModuleCatalog = {
    { file = "sv_01_ironclad_omega.lua",       id = "core_omega",    name = "Защитное ядро Ironclad Omega",       cat = "Безопасность",     locked = true,  default = true, desc = "Главная броня сервера: анти-бэкдор, анти-DDoS, защита физики и хардбаны." },
    { file = "sh_00_ironclad_hub_v123.lua",    id = "core_hub",      name = "Командный Центр Дедушки (V135)",     cat = "Ядро",             locked = true,  default = true, desc = "Полный центр управления сервером, экономикой, стилями, 2FA и модулями." },
    { file = "sv_18_ironclad_turbo_engine.lua",id = "turbo_engine",  name = "Разгон Сервера (Turbo Engine)",      cat = "Ядро",             locked = false, default = true, desc = "Адаптивный контроль TPS, усыпление висящих пропов, мягкий GC без фризов." },
    { file = "sh_04_smart_anticheat.lua",      id = "anticheat",     name = "Умный Античит V6",                   cat = "Безопасность",     locked = false, default = true, desc = "Выявление читов, инспекция и защита честной игры без ложных банов." },
    { file = "sh_05_ironclad_motd.lua",        id = "motd",          name = "Энциклопедия Сервера (MOTD V7.5)",   cat = "Сообщество",       locked = false, default = true, desc = "Приветствие, редактируемые правила и интерактивный гайд по механикам." },
    { file = "sh_02_clans_elite.lua",          id = "clans",         name = "Кланы Elite V6 (Союзы/Войны/Топы)",  cat = "Сообщество",       locked = false, default = true, desc = "Кланы, казна, подтверждение союзов, уведомления, ally_damage и 4 топа." },
    { file = "sh_03_duel_system.lua",          id = "duels",         name = "Дуэльная Арена V5",                  cat = "Игровой процесс",  locked = false, default = true, desc = "Честные 1 на 1 дуэли со ставками, оружием и статистикой побед." },
    { file = "sh_06_ironclad_rating.lua",      id = "rating",        name = "Зал Славы (IronRating V6)",          cat = "Сообщество",       locked = false, default = true, desc = "Глобальные рейтинги лучших игроков и кланов по всем направлениям." },
    { file = "sh_07_ironclad_zones.lua",       id = "zones",         name = "Система Зон (Safe / PvP / Ивент)",   cat = "Игровой процесс",  locked = false, default = true, desc = "Безопасные зоны, PvP-арены и особые территории с визуальными границами." },
    { file = "sh_19_ironclad_progression.lua", id = "progression",   name = "Прогресс, Серия Дней и Квесты",      cat = "Сообщество",       locked = false, default = true, desc = "Ежедневная серия входов, ранги за игру и 3 квеста дня с весом валюты." },
    { file = "sh_26_ironclad_staff_motivation.lua", id = "staff_mot",name = "Квесты и Репутация Админов",         cat = "Администрирование",locked = false, default = true, desc = "Ежедневные цели помощи игрокам, ивенты и благодарности (!спасибо)." },
    { file = "sh_27_ironclad_smart_chat.lua",  id = "smart_chat",    name = "Умный Чат и Оповещения DedShop",     cat = "Сообщество",       locked = false, default = true, desc = "Редактируемые редкие подсказки в чат в стиле Ironclad без спама." },
    { file = "sh_30_ironclad_custom_chat.lua", id = "custom_chat",   name = "Ironclad Custom Chat PRO (!чат)",    cat = "Сообщество",       locked = false, default = true, desc = "Премиальный чат с 6 темами, красивыми рангами, кастомными тегами и авто-оповещениями." },
    { file = "sh_14_ironclad_hud.lua",         id = "hud",           name = "Редактируемый Неоновый HUD V2",      cat = "Интерфейс",        locked = false, default = true, desc = "Настраиваемый HUD с редактором виджетов и привязкой к глобальному стилю." },
    { file = "sh_15_ironclad_fpsboost.lua",    id = "fpsboost",      name = "Клиентский FPS-Бустер",              cat = "Интерфейс",        locked = false, default = true, desc = "Повышение FPS на слабых ПК игроков в один клик (!fps)." },
    { file = "sh_13_ironclad_viphub.lua",      id = "viphub",        name = "VIP-Хаб",               cat = "Сообщество",       locked = false, default = true, desc = "Эстетичный каталог привилегий и возможностей VIP и VIP+." },
    { file = "sh_17_vip_sphere.lua",           id = "vip_sphere",    name = "Неоновая VIP-Сфера (!сфера)",        cat = "Игровой процесс",  locked = false, default = true, desc = "Личная неоновая сфера с эффектами и режимом от первого лица." },
    { file = "sh_08_ironclad_mika_ai.lua",     id = "mika_ai",       name = "Администратор Сервера Мика V4",      cat = "Игровой процесс",  locked = false, default = true, desc = "Главный серверный администратор Мика, Народный Суд 65% и личный скин." },
    { file = "sh_09_okayan_master_v5.lua",     id = "okayan",        name = "Система Окаяние V5",                 cat = "Администрирование",locked = false, default = true, desc = "Особое наказание для нарушителей в фирменном стиле." },
    { file = "sh_10_ulx_skin_admin.lua",       id = "skin_admin",    name = "Менеджер Скинов и Моделей ULX",      cat = "Администрирование",locked = false, default = true, desc = "Удобная выдача и настройка моделей персонажей игрокам." },
    { file = "sh_11_admin_cleaner.lua",        id = "cleaner",       name = "Админ-Уборщик Карты",                cat = "Администрирование",locked = false, default = true, desc = "Быстрая очистка карты от мусора, пропов и рэгдоллов." },
    { file = "sh_16_tfa_base_fix.lua",         id = "tfa_fix",       name = "Оптимизация и Фикс TFA Base",        cat = "Утилиты",          locked = false, default = true, desc = "Устранение ошибок TFA-оружия и ускорение рендера гильз/дыма." },
    { file = "sh_20_teleport_menu.lua",        id = "teleport_menu", name = "Телепорт-Меню (Неон)",               cat = "Администрирование",locked = false, default = true, desc = "Быстрые телепорты по точкам карты и к игрокам в стиле Ironclad." },
    { file = "sh_22_opros_poll.lua",           id = "opros_poll",    name = "Голосования и Опросы (Неон)",        cat = "Сообщество",       locked = false, default = true, desc = "Интерактивные опросы всего сервера с подсчетом голосов." },
    { file = "sh_23_prop_guard.lua",           id = "prop_guard",    name = "Защита Пропов (Prop Guard)",         cat = "Безопасность",     locked = false, default = true, desc = "Контроль пропов, защита от проп-пуша и проп-спама." },
    { file = "sh_24_build_control.lua",        id = "build_control", name = "Режим Строителя / PvP Контроль",     cat = "Игровой процесс",  locked = false, default = true, desc = "Удобное переключение режимов Build и PvP без конфликтов." },
    { file = "sv_29_ironclad_printer_economy.lua", id = "printer_econ",  name = "Экономика Манипринтеров",            cat = "Игровой процесс",  locked = false, default = true, desc = "Баланс дохода ps_point_printer под активную модель экономики Ironclad." },
    { file = "sv_25_server_utilities.lua",     id = "srv_utils",     name = "Серверные Утилиты (Voice/Спавны)",   cat = "Утилиты",          locked = false, default = true, desc = "Оптимизированный голосовой чат, чистка дефолтных спавнов и фолловер." },
}

Ironclad.ModuleStates = Ironclad.ModuleStates or {}
for i = 1, #Ironclad.ModuleCatalog do
    local m = Ironclad.ModuleCatalog[i]
    if Ironclad.ModuleStates[m.id] == nil then
        Ironclad.ModuleStates[m.id] = m.default
    end
end

function Ironclad.IsModuleEnabled(idOrFile)
    for i = 1, #Ironclad.ModuleCatalog do
        local m = Ironclad.ModuleCatalog[i]
        if m.id == idOrFile or m.file == idOrFile then
            if m.locked then return true end
            return Ironclad.ModuleStates[m.id] ~= false
        end
    end
    return true
end

-- ============================================================================
-- 7. УНИВЕРСАЛЬНЫЙ МОСТ ЭКОНОМИКИ (DedShop / PointShop / DarkRP / SQLite)
-- ============================================================================
Ironclad.Money = Ironclad.Money or {}

function Ironclad.Money.GetCurrencyName()
    return Ironclad.GetCurrencyName()
end

function Ironclad.Money.Format(amount)
    local n = math.floor(tonumber(amount) or 0)
    local neg = n < 0
    local s = tostring(math.abs(n))
    local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
    return (neg and "-" or "") .. out
end

function Ironclad.Money.PluralWord(amount, one, two, five)
    local n = math.abs(math.floor(tonumber(amount) or 0))
    local mod100 = n % 100
    if mod100 >= 11 and mod100 <= 19 then return five end
    local mod10 = n % 10
    if mod10 == 1 then return one end
    if mod10 >= 2 and mod10 <= 4 then return two end
    return five
end

function Ironclad.Money.FormatWithName(amount)
    local cur = string.Trim(tostring(Ironclad.GetCurrencyName() or "поинтов"))
    local low = string.lower(cur)
    local word = cur
    if low == "поинт" or low == "поинта" or low == "поинтов" or cur == "поинтов" or cur == "поинт" then
        word = Ironclad.Money.PluralWord(amount, "поинт", "поинта", "поинтов")
    elseif string.find(cur, "коин", 1, true) or string.find(cur, "Коин", 1, true) then
        local base = string.gsub(cur, "ов$", "")
        base = string.gsub(base, "а$", "")
        word = Ironclad.Money.PluralWord(amount, base, base .. "а", base .. "ов")
    end
    return Ironclad.Money.Format(amount) .. " " .. word
end

function Ironclad.Money.Get(ply)
    if not IsValid(ply) then return 0 end
    if isfunction(ply.PS_GetPoints) then
        return tonumber(ply:PS_GetPoints()) or 0
    elseif isfunction(ply.getDarkRPVar) then
        return tonumber(ply:getDarkRPVar("money")) or 0
    end
    return tonumber(ply:GetNWInt("IC_FallbackPoints", 0)) or 0
end

if SERVER then
    function Ironclad.Money.Add(ply, amount, reason)
        if not IsValid(ply) then return false end
        local n = math.floor(tonumber(amount) or 0)
        if n <= 0 then return false end
        if isfunction(ply.PS_GivePoints) then
            ply:PS_GivePoints(n)
            return true
        elseif isfunction(ply.addMoney) then
            ply:addMoney(n)
            return true
        end
        local cur = tonumber(ply:GetNWInt("IC_FallbackPoints", 0)) or 0
        ply:SetNWInt("IC_FallbackPoints", cur + n)
        return true
    end

    function Ironclad.Money.Take(ply, amount)
        if not IsValid(ply) then return false end
        local n = math.floor(tonumber(amount) or 0)
        if n <= 0 then return false end
        if Ironclad.Money.Get(ply) < n then return false end
        if isfunction(ply.PS_TakePoints) then
            ply:PS_TakePoints(n)
            return true
        elseif isfunction(ply.addMoney) then
            ply:addMoney(-n)
            return true
        end
        local cur = tonumber(ply:GetNWInt("IC_FallbackPoints", 0)) or 0
        ply:SetNWInt("IC_FallbackPoints", math.max(0, cur - n))
        return true
    end
end

function Ironclad.SafeNum(v, minV, maxV, def)
    local n = tonumber(v)
    if not n or n ~= n or n == math.huge or n == -math.huge then
        return def or 0
    end
    if minV and n < minV then n = minV end
    if maxV and n > maxV then n = maxV end
    return n
end

