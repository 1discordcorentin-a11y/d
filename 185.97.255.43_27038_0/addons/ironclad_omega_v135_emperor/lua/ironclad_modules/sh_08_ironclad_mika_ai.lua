-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_08_ironclad_mika_ai.lua
--[[
================================================================================
  IRONCLAD AI-ADMINISTRATOR "MIKA" V1.0 - ULTIMATE NEON EDITION
  Сервер: "Дедушка|Песочница" | Совместимость: Ironclad V100.0 + ULX + SmartAC
  Путь установки: garrysmod/lua/autorun/sh_ironclad_mika_ai.lua (ЕДИНЫЙ ФАЙЛ)
================================================================================
  Возможности V1.0:
  - Живой 3D-аватар Мики на сервере (npc_ironclad_mika): сменный скин/модель,
    плавная прогулка без нагрузки на NavMesh/FPS, бессмертие, 3D2D-голограмма,
    открытие уникального меню по нажатию [E] (или F7 / !мика)
  - Настоящий ИИ (Gemini API через асинхронный HTTP() с защищенным хранением ключа
    ТОЛЬКО на сервере в SQLite) + умный оффлайн-интеллект по серверу и FAQ
  - Актуальная информация о сервере в стиле Web-Hub + Ironclad:
    конструктор новостей для Дедушки + 5 готовых шаблонов (Обновление, Техработы,
    Добавлено, Мероприятие, Планы)
  - Автономный Страж Сервера: чат-модератор (анти-флуд, фильтр слов, варны в SQLite),
    авто-задания (периодические анонсы по таймеру) и отправка сообщений от лица Мики
  - Голосование (Жалобы + Голосование >= 90% за Кик или Бан за читерство) с полным
    неподдельным логом в SQLite: кто голосовал ЗА / ПРОТИВ (Ник + SteamID), за что и когда
  - Полная Панель Управления Дедушки (superadmin / OwnerSteamIDs), 0 аллокаций в Paint
================================================================================
]]

if SERVER then AddCSLuaFile() end

IronMika = IronMika or {}
IronMika.Version = "10.1.0 IRONCLAD (ZERO-BAN)"

-- ============================================================================
-- 1. ОБЩИЕ НАСТРОЙКИ, ШАБЛОНЫ И УТИЛИТЫ (SHARED)
-- ============================================================================

IronMika.OwnerSteamIDs = {
    ["STEAM_0:1:381031819"] = true,
    ["STEAM_0:0:538740715"] = true,
}

IronMika.AdminRanks = {
    ["superadmin"] = true,
    ["ga"]         = true,
    ["admin"]      = true,
    ["operator"]   = true,
}

IronMika.DefaultConfig = {
    Enabled             = true,
    ModelPath           = "models/alyx.mdl",
    WorkshopSkinID      = "", -- ID аддона из Steam Workshop (как Outfitter, монтируется на лету без ERROR!)
    BotName             = "МИКА",
    BotTag              = "АДМИНИСТРАТОР СЕРВЕРА",
    RoamEnabled         = true,
    RoamRadius          = 220,

    -- ИИ (Gemini API - ключ хранится отдельно в секретной таблице SQLite)
    AIEnabled           = true,
    AIModel             = "gemini-2.5-flash",
    AICooldown          = 6,
    AISystemPrompt      = "Ты Мика — универсальный старший администратор и душа сервера Garry's Mod «ДЕДУШКА | ПЕСОЧНИЦА». Ты умная, живая, тёплая, справедливая и эрудированная собеседница: отлично разбираешься и в жизни/интернете/технике/играх, и в каждой системе сервера Дедушки. Знаешь всё о сервере: DedShop [F3] (аксессуары, скины, Манипринтеры V2.0 за 850 PTS, Портативное 3D-Радио на спину в разделе Прочее за 100 000 PTS), Навигатор [F7], 3D-Радио (!радио / !прадио — раздел «Дедов топ», 9 станций, прямые http/https ссылки на .mp3/.ogg/потоки), Кланы Elite (!клан — казна, альянсы, войны, гибкий Friendly Fire в настройках клана), Дуэли (!дуэль) и Тотализатор (!ставка), Контракты Грэка и Теневой рынок (только стрелковое оружие/ножи, без взрывчатки), Манипринтеры V2.0 (850 PTS, до 3 шт. в PvP, 48-84 PTS/мин, разгон x1.75, потолок 5000 PTS, сбор на E), Рыбалка (!рыбалка / B, Комбо x1.5, Золотой Клёв +35%), Неоновые Зоны (!зоны), Прогресс (!прогресс), Зал Славы (!топ), HUD (!hud), FPS-бустер (!fps), Поддержка и Жалобы (!мика). Никогда не называй себя ботом. Отвечай по делу, понятно и с душой (2-4 предложения), помогай с любым вопросом — от GMod/Wiremod/TFA/Glide до общих тем и советов.",

    -- Чат-модерация и Страж (V159: максимально безопасные настройки по умолчанию — 0 ложных банов!)
    AutoModEnabled      = true,
    AllowAutoOkayan     = false, -- ВЫКЛ по умолчанию: Мика сама не сажает в Окаяние без явного разрешения Дедушки
    SeverityMode        = 1,     -- 0 = Только общение, 1 = Только мягкие предупреждения (безопасно), 2 = Строгий (авто-наказания по тумблерам)
    AllowAutoKick       = false, -- ВЫКЛ по умолчанию: Мика сама не кикает
    TriggerFlood        = true,  -- Предупреждать за явный флуд (5+ сообщений подряд)
    TriggerCaps         = false, -- Выключено по умолчанию
    TriggerBadWords     = true,  -- Фильтр рекламы и запрещённых слов
    TriggerSmartAC      = true,  -- Только мягкое предупреждение в чат при тревоге SmartAC (без бана)
    WarnLimitKick       = 5,
    BadWords            = "читы,скачать читы,aimbot,wh free,заходите на сервер,ip:",

    -- Голосование игроков (Народный Суд)
    VoteEnabled         = true,
    VoteAllowOkayan     = true,  -- Разрешить игрокам голосовать за Окаяние
    VoteAllowKick       = true,  -- Разрешить игрокам голосовать за Кик
    VoteThresholdPct    = 75,
    VoteMinPlayers      = 4,
    VoteDuration        = 45,
    VoteOkayanMinutes   = 5,
    PropSpamLimit       = 9,
    SupportAccessRanks  = "ga",
    MikaTelegramURL     = "https://t.me/virtual_friend_pro_bot",
    MikaAnnouncement    = "", -- Настраивается Дедушкой: 5..15 минут Окаяния по голосованию
    VoteCooldown        = 180,

    -- Авто-задание (автопилот когда Дедушки нет)
    AutoTaskEnabled     = true,
    AutoTaskInterval    = 420, -- раз в 7 минут
    AutoTaskMessage = "Напоминаю! Главное меню сервера открывается на F7 - там Кланы, Дуэли, Зоны, VIP-Хаб, Зал Славы и я, Мика!",
}

IronMika.Config = IronMika.Config or table.Copy(IronMika.DefaultConfig)

IronMika.NewsTemplates = {
    {
        id = "update", badge = "ОБНОВЛЕНИЕ", accent = "cyan",
        title = "Крупное обновление сервера Ironclad!",
        body  = "Друзья! На сервер установлено новое обновление: улучшена стабильность тикрейта, обновлены модули Ironclad и добавлены новые возможности для игроков. Подробности и обсуждение - в нашем Discord!",
    },
    {
        id = "maint", badge = "КОНКУРС", accent = "crimson",
        title = "Плановые технические работы",
        body  = "Внимание! Запланировано техническое обслуживание сервера для оптимизации и установки обновлений. Пожалуйста, сохраняйте свои постройки (Duplicator). Спасибо за понимание!",
    },
    {
        id = "added", badge = "ДОБАВЛЕНО", accent = "green",
        title = "Что нового появилось на сервере",
        body  = "- Запущена Арена Дуэлей и Тотализатор (F7)\n- Открыт Зал Славы и Глобальный Рейтинг (F7)\n- Добавлен Архитектор Зон с Лазерной Нарезкой (F7)\n- На сервере теперь живет AI-Администратор Мика (E / F7)!",
    },
    {
        id = "event", badge = "МЕРОПРИЯТИЕ", accent = "gold",
        title = "Грандиозный ивент с призами DedShop!",
        body  = "Готовьтесь к масштабному мероприятию! Призовой фонд в поинтах DedShop и очки в Зал Славы ждут победителей. Следите за объявлениями администрации и нажимайте F7 -> Зоны и Ивенты!",
    },
    {
        id = "plans", badge = "ПЛАНЫ", accent = "purple",
        title = "Планы развития ДЕДУШКА | ПЕСОЧНИЦА",
        body  = "Мы постоянно развиваем сервер вместе с вами! В ближайших планах: новые ивентовые режимы, расширение системы кланов и уникальные награды для активных игроков. Пишите идеи в Discord!",
    },
}

IronMika.QuickFAQ = {
    { q = "Все способы заработать валюту на сервере", a = "На сервере много честных путей к богатству: 1) Манипринтеры V2.0 в PvP (покупка в DedShop [F3] за 850 PTS, до 3 шт., доход 48-84 PTS/мин, хранилище до 5 000 PTS); 2) Рыбалка (!рыбалка / !fish) с Комбо до x1.5 и Золотым Клёвом (+35%); 3) Контракты Грэка [E], Теневые контракты и Аирдропы; 4) Серия входов (7 дней) и авто-квесты дня (!прогресс); 5) Дуэли (!дуэль), Тотализатор (!ставка), Монетка (!coin) и перепродажа на Рынке DedShop [F3]!" },
    { q = "Аирдропы на сервере", a = "С определённой периодичностью на карту сбрасываются Аирдропы с поинтами и ценными призами. Следи за оповещениями на сервере, доберись до контейнера первым и забери награду!" },
    { q = "DedShop [F3], 3D-примерка и Рынок Игроков", a = "Нажми [F3] - откроется DedShop! Примеряй аксессуары в 3D, подгоняй их по осям и крась в любой RGB-цвет. Бонусные ранцы и броню можно скрыть на себе без потери усилений. На Рынке Игроков продаются редкие и временные акционные лоты!" },
    { q = "Кланы, Союзы, Войны и 4 Топа (!клан / /clans)", a = "Создавай свой клан или вступай в сильную команду! Тебя ждут цветной тег над головой, ранги, общая казна, пожертвования, союзы с двухсторонним подтверждением во вкладке Уведомления, клановые войны и 4 честные таблицы топов (Кланы, Убийства/KD, Пожертвования, Активность). Для создания клана нужна клановая лицензия в DedShop [F3]!", clanLicenseBtn = true },
    { q = "Рыбалка (!рыбалка / !fish) — заработок у воды!", a = "Возьми Удочку в меню !рыбалка (или клавиша B с удочкой в руках) и лови у воды! За каждый улов ты получаешь настоящие поинты DedShop (наведи и нажми R). Серия уловов даёт Комбо до x1.5, каждые 12 минут включается Золотой Клёв (+35% PTS), а на глубине клюют Сундук Дедушки (950 PTS) и Королевский Ихтиозавр (1 500 PTS)!" },
    { q = "Манипринтеры V2.0 — майнинг поинтов в PvP", a = "Покупай Манипринтер в DedShop [F3] (раздел Манипринтеры, 850 PTS, до 3 штук на игрока, только в PvP-режиме). Находись рядом (радиус 260) — принтер майнит 48-84 PTS/мин с разгоном до x1.75 (хранилище до 5 000 PTS, масштабируется общей экономикой). Забирай накопленное клавишей [E] прямо на баланс DedShop. Неоновый экран показывает скорость и прочность (150 HP). Осторожно: в PvP чужие принтеры можно рейдить — за уничтожение дают трофей 20% от накопленного (минимум 40 PTS)!" },
    { q = "Монетка (!coin), Дуэли (!дуэль) и Тотализатор (!ставка)", a = "Хочешь испытать удачу? Брось вызов в Монетку (!coin) на поинты! Любишь скилл? Вызови соперника на честную Дуэль 1 на 1 (!дуэль) с рейтингом ELO, а зрители могут ставить на победителя в Тотализаторе (!ставка)!" },
    { q = "Бизнес: как построить своё дело и стабильный доход", a = "Развивай игровой бизнес: строй защищённую PvP-базу с 3 Манипринтерами V2.0 (до 84 PTS/мин с каждого), лови редкий улов в !рыбалка, скупай временные лоты в DedShop [F3] для перепродажи на Рынке, качай клан до 100 уровня и проводи ивенты в Неоновых Зонах (!зоны)!" },
    { q = "Жалобы, Голосования и Поддержка", a = "Если кто-то нарушает правила - открой вкладку 'Жалобы и Голосование' в моём меню: можно оформить жалобу или запустить голосование на Кик / Окаяние (5 мин). А предложения по серверу и вопросы в поддержку пиши во вкладку 'Поддержка'!" },
    { q = "Комфорт: HUD (!hud), FPS (!fps), Build (!build) и VIP (!vip)", a = "Настрой неоновый HUD под себя (!hud), мгновенно подними FPS на слабом ПК (!fps), переключи мирный режим стройки (!build) или посмотри все возможности VIP-Хаба (!viphub / !випхаб) и Неоновой Сферы (!сфера)!" },
}

function IronMika.IsDedushka(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if IronMika.OwnerSteamIDs[ply:SteamID()] then return true end
    if ply:IsSuperAdmin() then return true end
    return string.lower(tostring(ply:GetUserGroup() or "")) == "superadmin"
end

function IronMika.IsAdmin(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if IronMika.IsDedushka(ply) then return true end
    return IronMika.AdminRanks[string.lower(tostring(ply:GetUserGroup() or ""))] == true
end

function IronMika.SafeNum(val, minV, maxV, fallback)
    local n = tonumber(val)
    if not n or n ~= n or n == math.huge or n == -math.huge then return fallback or 0 end
    if minV and n < minV then n = minV end
    if maxV and n > maxV then n = maxV end
    return n
end

local RU_UP = {
    ["А"]="а",["Б"]="б",["В"]="в",["Г"]="г",["Д"]="д",["Е"]="е",["Ё"]="ё",
    ["Ж"]="ж",["З"]="з",["И"]="и",["Й"]="й",["К"]="к",["Л"]="л",["М"]="м",
    ["Н"]="н",["О"]="о",["П"]="п",["Р"]="р",["С"]="с",["Т"]="т",["У"]="у",
    ["Ф"]="ф",["Х"]="х",["Ц"]="ц",["Ч"]="ч",["Ш"]="ш",["Щ"]="щ",["Ъ"]="ъ",
    ["Ы"]="ы",["Ь"]="ь",["Э"]="э",["Ю"]="ю",["Я"]="я",
}

function IronMika.LowerRU(str)
    if not isstring(str) then return "" end
    local s = string.lower(str)
    for u, l in pairs(RU_UP) do s = string.gsub(s, u, l) end
    return s
end

-- ============================================================================
-- 2. 3D-АВАТАР МИКИ ВЫНЕСЕН В НАТИВНЫЙ NEXTBOT: lua/entities/npc_ironclad_mika.lua
--    (base_nextbot + BodyMoveXY + автоподбор анимаций ходьбы - 0 T-позы!)
-- ============================================================================

-- ============================================================================
-- 3. СЕРВЕРНОЕ ЯДРО МИКИ (SERVER - SQLITE, GEMINI AI, МОДЕРАЦИЯ, СУД 90%)
-- ============================================================================
if SERVER then

    local util_Compress    = util.Compress
    local util_Decompress  = util.Decompress
    local util_TableToJSON = util.TableToJSON
    local util_JSONToTable = util.JSONToTable
    local net_Start        = net.Start
    local net_WriteUInt    = net.WriteUInt
    local net_WriteData    = net.WriteData
    local net_ReadUInt     = net.ReadUInt
    local net_ReadData     = net.ReadData
    local net_Send         = net.Send
    local net_Broadcast    = net.Broadcast
    local sql_Query        = sql.Query
    local sql_SQLStr       = sql.SQLStr
    local player_GetHumans = player.GetHumans
    local player_GetBySteamID = player.GetBySteamID
    local CurTime          = CurTime
    local os_time          = os.time
    local math_floor       = math.floor
    local math_ceil        = math.ceil

    local NET_CHANNELS = {
        "IronMika_Open",
        "IronMika_Action",
        "IronMika_Chat",
        "IronMika_VotePopup",
        "IronMika_AIReply",
        "IronMika_WorkshopSkinSync",
    }

    for i = 1, #NET_CHANNELS do
        util.AddNetworkString(NET_CHANNELS[i])
    end

    IronMika.RateLimits  = IronMika.RateLimits or {}
    IronMika.AICooldowns = IronMika.AICooldowns or {}
    IronMika.ChatFlood   = IronMika.ChatFlood or {}
    IronMika.ActiveVote  = IronMika.ActiveVote or nil
    IronMika.LastVoteAt  = IronMika.LastVoteAt or 0
    IronMika.AvatarEnt   = IronMika.AvatarEnt or nil
    IronMika.SecretKey   = IronMika.SecretKey or ""
    IronMika.Cache       = IronMika.Cache or { news = {}, logs = {}, reports = {} }

    -- Защита физгана от обычных игроков
    hook.Add("PhysgunPickup", "IronMika_ProtectAvatar", function(ply, ent)
        if IsValid(ent) and ent:GetClass() == "npc_ironclad_mika" then
            return IronMika.IsDedushka(ply)
        end
    end)

    -- ------------------------------------------------------------------------
    -- 3.1. Интеграция с Ironclad V100.0 Puzzle Bus
    -- ------------------------------------------------------------------------
    local function RegisterWithIronclad()
        if not _G.Ironclad then return end
        if isfunction(_G.Ironclad.RegisterModule) then
            pcall(_G.Ironclad.RegisterModule, {
                id       = "ironclad_mika_ai_v1",
                name     = "AI-Администратор МИКА V1.0",
                version  = IronMika.Version,
                author   = "Дедушка|Песочница",
                commands = { "!мика", "!mika", "!суд", "!жалоба", "!мика" },
            })
        end
        if isfunction(_G.Ironclad.RegisterNetChannel) then
            for i = 1, #NET_CHANNELS do
                pcall(_G.Ironclad.RegisterNetChannel, NET_CHANNELS[i], "ironclad_mika_ai_v1")
            end
        end
    end

    hook.Add("Ironclad_CoreReady", "IronMika_Register", RegisterWithIronclad)
    timer.Simple(1.5, RegisterWithIronclad)

    -- ------------------------------------------------------------------------
    -- 3.2. Сетевой транспорт и голос Мики в чате
    -- ------------------------------------------------------------------------
    local function SendCompressed(channel, tbl, target)
        local json = util_TableToJSON(tbl or {})
        if not json then return end
        local comp = util_Compress(json)
        if not comp or #comp > 60000 then return end
        net_Start(channel)
        net_WriteUInt(#comp, 16)
        net_WriteData(comp, #comp)
        if target then net_Send(target) else net_Broadcast() end
    end

    local function ReadCompressed()
        local len = net_ReadUInt(16)
        if not len or len <= 0 or len > 60000 then return nil end
        local raw = net_ReadData(len)
        if not raw then return nil end
        local json = util_Decompress(raw)
        if not json then return nil end
        return util_JSONToTable(json)
    end

    function IronMika.Say(target, text, isAlert)
        SendCompressed("IronMika_Chat", {
            name  = IronMika.Config.BotName or "МИКА",
            text  = tostring(text or ""),
            alert = isAlert == true,
        }, target)
    end

    local function CheckRateLimit(ply, cd)
        if not IsValid(ply) then return false end
        local sid = ply:SteamID()
        local now = CurTime()
        if now - (IronMika.RateLimits[sid] or 0) < (cd or 0.25) then return false end
        IronMika.RateLimits[sid] = now
        return true
    end

    -- ------------------------------------------------------------------------
    -- 3.3. База данных SQLite (Конфиг, Секретный ключ, Новости, Баны/Суд, Варны, Спавн)
    -- ------------------------------------------------------------------------
    local function InitDatabase()
        sql_Query([[CREATE TABLE IF NOT EXISTS ironmika_feedback (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            ts INTEGER NOT NULL,
            author_nick TEXT NOT NULL,
            author_sid TEXT NOT NULL,
            kind TEXT NOT NULL,
            text TEXT NOT NULL,
            published INTEGER NOT NULL DEFAULT 0
        )]])
        sql_Query("ALTER TABLE ironmika_feedback ADD COLUMN published INTEGER NOT NULL DEFAULT 0")
        sql_Query("ALTER TABLE ironmika_feedback ADD COLUMN author_rank TEXT NOT NULL DEFAULT 'user'")
        sql_Query("ALTER TABLE ironmika_feedback ADD COLUMN author_sid64 TEXT NOT NULL DEFAULT ''")
        sql_Query([[CREATE TABLE IF NOT EXISTS ironmika_support (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            ts INTEGER NOT NULL,
            author_nick TEXT NOT NULL,
            author_sid TEXT NOT NULL,
            author_rank TEXT NOT NULL DEFAULT 'user',
            author_sid64 TEXT NOT NULL DEFAULT '',
            text TEXT NOT NULL,
            resolved INTEGER NOT NULL DEFAULT 0
        )]])
        sql_Query("ALTER TABLE ironmika_support ADD COLUMN author_rank TEXT NOT NULL DEFAULT 'user'")
        sql_Query("ALTER TABLE ironmika_support ADD COLUMN author_sid64 TEXT NOT NULL DEFAULT ''")
        sql_Query([[CREATE TABLE IF NOT EXISTS ironmika_config (cfg_key TEXT PRIMARY KEY, cfg_val TEXT NOT NULL)]])
        sql_Query([[CREATE TABLE IF NOT EXISTS ironmika_secrets (sec_key TEXT PRIMARY KEY, sec_val TEXT NOT NULL)]])
        sql_Query([[
            CREATE TABLE IF NOT EXISTS ironmika_news (
                id TEXT PRIMARY KEY,
                badge TEXT NOT NULL DEFAULT 'ОБНОВЛЕНИЕ',
                accent TEXT NOT NULL DEFAULT 'cyan',
                title TEXT NOT NULL,
                body TEXT NOT NULL,
                ts INTEGER NOT NULL DEFAULT 0
            )
        ]])
        sql_Query([[
            CREATE TABLE IF NOT EXISTS ironmika_punish_logs (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                target_nick TEXT NOT NULL,
                target_sid TEXT NOT NULL,
                action_type TEXT NOT NULL,
                duration_min INTEGER NOT NULL DEFAULT 0,
                reason TEXT NOT NULL,
                initiator TEXT NOT NULL,
                voters_yes TEXT NOT NULL DEFAULT '',
                voters_no TEXT NOT NULL DEFAULT '',
                vote_pct INTEGER NOT NULL DEFAULT 0,
                ts INTEGER NOT NULL DEFAULT 0
            )
        ]])
        sql_Query([[
            CREATE TABLE IF NOT EXISTS ironmika_reports (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                from_nick TEXT NOT NULL,
                from_sid TEXT NOT NULL,
                target_nick TEXT NOT NULL,
                target_sid TEXT NOT NULL,
                reason TEXT NOT NULL,
                ts INTEGER NOT NULL DEFAULT 0
            )
        ]])
        sql_Query([[CREATE TABLE IF NOT EXISTS ironmika_warns (steamid TEXT PRIMARY KEY, count INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL DEFAULT 0)]])
        sql_Query([[CREATE TABLE IF NOT EXISTS ironmika_spawns (map_name TEXT PRIMARY KEY, pos TEXT NOT NULL, ang TEXT NOT NULL)]])
    end

    local function LoadAllIntoCache()
        IronMika.Config = table.Copy(IronMika.DefaultConfig)
        local cRows = sql_Query("SELECT cfg_key, cfg_val FROM ironmika_config") or {}
        local migMika = sql_Query("SELECT cfg_val FROM ironmika_config WHERE cfg_key = 'v41_mika_admin_mig' LIMIT 1")
        if not (istable(migMika) and migMika[1]) then
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('BotTag', " .. sql_SQLStr("АДМИНИСТРАТОР СЕРВЕРА") .. ")")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('VoteThresholdPct', '65')")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('VoteMinPlayers', '3')")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('AISystemPrompt', " .. sql_SQLStr(IronMika.DefaultConfig.AISystemPrompt) .. ")")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('v41_mika_admin_mig', '1')")
        end
        local migV6 = sql_Query("SELECT cfg_val FROM ironmika_config WHERE cfg_key = 'v6_clean_tifa' LIMIT 1")
        if not (istable(migV6) and migV6[1]) then
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('ModelPath', 'models/alyx.mdl')")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('v6_clean_tifa', '1')")
            cRows = sql_Query("SELECT cfg_key, cfg_val FROM ironmika_config") or {}
        end
        local migV151 = sql_Query("SELECT cfg_val FROM ironmika_config WHERE cfg_key = 'v151_mika_printers_kb_mig' LIMIT 1")
        if not (istable(migV151) and migV151[1]) then
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('AISystemPrompt', " .. sql_SQLStr(IronMika.DefaultConfig.AISystemPrompt) .. ")")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('v151_mika_printers_kb_mig', '1')")
            cRows = sql_Query("SELECT cfg_key, cfg_val FROM ironmika_config") or {}
        end
        local migV160 = sql_Query("SELECT cfg_val FROM ironmika_config WHERE cfg_key = 'v160_mika_zero_ban' LIMIT 1")
        if not (istable(migV160) and migV160[1]) then
            sql_Query("DELETE FROM ironmika_config WHERE cfg_key IN ('AllowCheatAutoBan', 'VoteAllowBan', 'VoteBanMinutes')")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('AllowAutoOkayan', '0')")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('AllowAutoKick', '0')")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('SeverityMode', '1')")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('v160_mika_zero_ban', '1')")
            cRows = sql_Query("SELECT cfg_key, cfg_val FROM ironmika_config") or {}
        end
        local migV159 = sql_Query("SELECT cfg_val FROM ironmika_config WHERE cfg_key = 'v159_mika_safe_admin_brain' LIMIT 1")
        if not (istable(migV159) and migV159[1]) then
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('AllowAutoOkayan', '0')")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('AllowAutoKick', '0')")
            sql_Query("DELETE FROM ironmika_config WHERE cfg_key IN ('AllowCheatAutoBan', 'VoteAllowBan', 'VoteBanMinutes')")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('VoteAllowKick', '1')")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('VoteAllowOkayan', '1')")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('SeverityMode', '1')")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('TriggerCaps', '0')")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('WarnLimitKick', '5')")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('VoteThresholdPct', '75')")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('VoteMinPlayers', '4')")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('AISystemPrompt', " .. sql_SQLStr(IronMika.DefaultConfig.AISystemPrompt) .. ")")
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES ('v159_mika_safe_admin_brain', '1')")
            cRows = sql_Query("SELECT cfg_key, cfg_val FROM ironmika_config") or {}
        end
        for i = 1, #cRows do
            local k, v = cRows[i].cfg_key, cRows[i].cfg_val
            local def = IronMika.DefaultConfig[k]
            if def ~= nil then
                if isbool(def) then IronMika.Config[k] = (v == "1" or v == "true")
                elseif isnumber(def) then IronMika.Config[k] = IronMika.SafeNum(v, nil, nil, def)
                else IronMika.Config[k] = tostring(v) end
            end
        end

        local sRows = sql_Query("SELECT sec_val FROM ironmika_secrets WHERE sec_key = 'gemini_api_key'")
        IronMika.SecretKey = (istable(sRows) and sRows[1] and sRows[1].sec_val) or ""

        local nRows = sql_Query("SELECT * FROM ironmika_news ORDER BY ts DESC LIMIT 20")
        if not istable(nRows) or #nRows == 0 then
            local defT = IronMika.NewsTemplates[3]
            sql_Query(string.format(
                "REPLACE INTO ironmika_news (id, badge, accent, title, body, ts) VALUES ('welcome_1', %s, %s, %s, %s, %d)",
                sql_SQLStr(defT.badge), sql_SQLStr(defT.accent), sql_SQLStr(defT.title), sql_SQLStr(defT.body), os_time()
            ))
            nRows = sql_Query("SELECT * FROM ironmika_news ORDER BY ts DESC LIMIT 20") or {}
        end
        IronMika.Cache.news = nRows

        IronMika.Cache.logs = sql_Query("SELECT * FROM ironmika_punish_logs ORDER BY id DESC LIMIT 50") or {}
        IronMika.Cache.reports = sql_Query("SELECT * FROM ironmika_reports ORDER BY id DESC LIMIT 30") or {}
    end

    local function SaveConfigToDB()
        for k, def in pairs(IronMika.DefaultConfig) do
            local val = IronMika.Config[k]
            if val == nil then val = def end
            local strVal = isbool(val) and (val and "1" or "0") or tostring(val)
            sql_Query("REPLACE INTO ironmika_config (cfg_key, cfg_val) VALUES (" .. sql_SQLStr(k) .. ", " .. sql_SQLStr(strVal) .. ")")
        end
    end

    local function AddPunishLog(tNick, tSID, actType, durMin, reason, initiator, vYes, vNo, pct)
        sql_Query(string.format([[
            INSERT INTO ironmika_punish_logs (target_nick, target_sid, action_type, duration_min, reason, initiator, voters_yes, voters_no, vote_pct, ts)
            VALUES (%s, %s, %s, %d, %s, %s, %s, %s, %d, %d)
        ]],
            sql_SQLStr(tNick or "?"), sql_SQLStr(tSID or "?"), sql_SQLStr(actType or "WARN"),
            math_floor(durMin or 0), sql_SQLStr(reason or ""), sql_SQLStr(initiator or "Мика AI"),
            sql_SQLStr(vYes or ""), sql_SQLStr(vNo or ""), math_floor(pct or 0), os_time()
        ))
        sql_Query("DELETE FROM ironmika_punish_logs WHERE id NOT IN (SELECT id FROM ironmika_punish_logs ORDER BY id DESC LIMIT 150)")
        IronMika.Cache.logs = sql_Query("SELECT * FROM ironmika_punish_logs ORDER BY id DESC LIMIT 50") or {}
    end

    -- ------------------------------------------------------------------------
    -- 3.4. Спавн и обновление живого 3D-аватара Мики на карте
    -- ------------------------------------------------------------------------
    local function SpawnOrRespawnAvatar(pos, ang)
        if IsValid(IronMika.AvatarEnt) then IronMika.AvatarEnt:Remove() end
        for _, e in ipairs(ents.FindByClass("npc_ironclad_mika")) do
            if IsValid(e) then e:Remove() end
        end
        if not pos then
            local map = string.lower(game.GetMap())
            local rows = sql_Query("SELECT pos, ang FROM ironmika_spawns WHERE map_name = " .. sql_SQLStr(map))
            if istable(rows) and rows[1] then
                local x, y, z = string.match(rows[1].pos, "([%-%.%d]+)%s+([%-%.%d]+)%s+([%-%.%d]+)")
                local p, yw, r = string.match(rows[1].ang, "([%-%.%d]+)%s+([%-%.%d]+)%s+([%-%.%d]+)")
                if x then
                    pos = Vector(tonumber(x), tonumber(y), tonumber(z))
                    ang = Angle(tonumber(p) or 0, tonumber(yw) or 0, tonumber(r) or 0)
                end
            end
        end
        if not pos then return end
        local ent = ents.Create("npc_ironclad_mika")
        if not IsValid(ent) then return end
        ent:SetPos(pos)
        ent:SetAngles(ang or Angle(0, 0, 0))
        ent:Spawn()
        ent:Activate()
        ent.HomePos = ent:GetPos()
        IronMika.AvatarEnt = ent
    end

    local function BroadcastMikaWorkshopSkin(target)
        local wid = tostring(IronMika.Config.WorkshopSkinID or "")
        net_Start("IronMika_WorkshopSkinSync")
        net.WriteString(wid)
        if IsValid(target) then net_Send(target) else net_Broadcast() end
    end

    local function ApplyMikaOkayan(target, durationSec, reason, initiatorName)
        if not IsValid(target) or not target:IsPlayer() then return false end
        if isfunction(_G.Ironclad_ApplyOkayan) then
            return _G.Ironclad_ApplyOkayan(target, durationSec, reason, initiatorName or "МИКА", 5)
        end
        -- Фоллбэк, если модуль sh_09_okayan_master_v5 не загружен
        local dur = math.Clamp(math.floor(tonumber(durationSec) or 60), 15, 3600)
        target:SetNWBool("IsBeingOkayan", true)
        target:SetPData("Okayan_ActiveUntil", os_time() + dur)
        target:StripWeapons()
        target:Ignite(dur)
        if util.NetworkStringToID("StartOkayanEffect") ~= 0 then
            net_Start("StartOkayanEffect"); net_Send(target)
        end
        timer.Create("OkayanProc_" .. target:SteamID64(), dur, 1, function()
            if IsValid(target) then
                target:SetNWBool("IsBeingOkayan", false)
                target:Extinguish()
                target.Okayan_AwaitingChoice = true
                if util.NetworkStringToID("StopOkayanEffect") ~= 0 then
                    net_Start("StopOkayanEffect"); net_Send(target)
                end
            end
        end)
        return true
    end

    InitDatabase()
    LoadAllIntoCache()
    if isstring(IronMika.Config.WorkshopSkinID) and IronMika.Config.WorkshopSkinID ~= "" then
        resource.AddWorkshop(IronMika.Config.WorkshopSkinID)
    end
    hook.Add("InitPostEntity", "IronMika_SpawnAvatarOnBoot", function() timer.Simple(3, function() SpawnOrRespawnAvatar() end) end)
    hook.Add("PostCleanupMap", "IronMika_RespawnOnCleanup", function() timer.Simple(1, function() SpawnOrRespawnAvatar() end) end)
    hook.Add("PlayerInitialSpawn", "IronMika_SyncWorkshopSkinOnJoin", function(ply)
        timer.Simple(4, function()
            if IsValid(ply) and isstring(IronMika.Config.WorkshopSkinID) and IronMika.Config.WorkshopSkinID ~= "" then
                BroadcastMikaWorkshopSkin(ply)
            end
        end)
    end)

    -- ------------------------------------------------------------------------
    -- 3.5. Интеллект Мики (Асинхронный Gemini API + Умный Оффлайн-Мозг)
    -- ------------------------------------------------------------------------
    -- Умный самообучающийся мозг Мики V2.0 (слияние с семантикой и памятью Грэка)
    local MikaMemory = { phrases = {}, recent = {}, contexts = {} }
    local MIKA_MEM_DIR = "mika_logic"
    local MIKA_MEM_FILE = MIKA_MEM_DIR .. "/memory.json"

    local function LoadMikaMemory()
        if not file.IsDir(MIKA_MEM_DIR, "DATA") then file.CreateDir(MIKA_MEM_DIR) end
        if file.Exists(MIKA_MEM_FILE, "DATA") then
            local raw = file.Read(MIKA_MEM_FILE, "DATA")
            local dec = raw and util_JSONToTable(raw)
            if istable(dec) and istable(dec.phrases) then
                MikaMemory.phrases = dec.phrases
            end
        end
    end
    local function SaveMikaMemory()
        if not file.IsDir(MIKA_MEM_DIR, "DATA") then file.CreateDir(MIKA_MEM_DIR) end
        file.Write(MIKA_MEM_FILE, util_TableToJSON({ phrases = MikaMemory.phrases }))
    end
    LoadMikaMemory()
    timer.Create("IronMika_SaveMem", 300, 0, SaveMikaMemory)
    hook.Add("ShutDown", "IronMika_SaveMemShutdown", SaveMikaMemory)
    hook.Add("PlayerDisconnected", "IronMika_CleanupMem", function(ply)
        if not IsValid(ply) then return end
        local sid = ply:SteamID()
        if IronMika.DialogHistory then IronMika.DialogHistory[sid] = nil end
        if IronMika.ChatFlood then IronMika.ChatFlood[sid] = nil end
        if IronMika.AICooldowns then IronMika.AICooldowns[sid] = nil end
        if MikaMemory and MikaMemory.contexts then MikaMemory.contexts[sid] = nil end
    end)

    local MIKA_CLUSTERS = {
        { topic = "greeting", keys = {"привет", "здаров", "даров", "ку ", "хай", "добр", "салют", "хелло", "hello", "здравств"}, replies = {
            "Привет! Я Мика, старший администратор сервера Дедушки. Нажми F7 для главного хаба или спрашивай о чём угодно — я на связи!",
            "Салют! Рада видеть тебя в «Дедушка | Песочница». Подсказать по кланам, радио, заработку, стройке или просто поболтать?",
            "Привет-привет! Всё под контролем Ironclad. Если нужны новости, квесты или магазин — жми F7 или F3!",
            "Хай! Как настроение? На сервере работают 3D-радио, портативное радио на спину, кланы, дуэли и контракты Грэка!"
        }},
        { topic = "mood", keys = {"как дел", "как ты", "что дела", "чем занят", "как настро", "как жизнь"}, replies = {
            "У меня отлично! Слежу за уютом и порядком на сервере, помогаю игрокам и прокачиваю свой интеллект. А ты как?",
            "Супер! Тикрейт ровный, защита Ironclad держит периметр, настроение боевое. Чем планируешь заняться на сервере?",
            "Всё отлично! Готова ответить на любой вопрос — хоть про Garry's Mod и сервер, хоть просто поболтать по душам."
        }},
        { topic = "identity", keys = {"кто ты", "ты кто", "что умееш", "бот", "ии", "нейросет", "расскажи о себе"}, replies = {
            "Я Мика — универсальный администратор сервера «Дедушка | Песочница». Знаю все системы сервера, помогаю с GMod, слежу за порядком, принимаю жалобы и предложения, а при подключённом Gemini API общаюсь на любые темы мира!",
            "Я старший администратор и помощница Дедушки! Разбираюсь в экономике, радио, кланах, стройке, Wiremod, оптимизации FPS и всегда рада помочь советом."
        }},
        { topic = "radio", keys = {"радио", "музык", "трек", "песн", "станц", "дедов топ", "ссылк", "mp3", "портативн", "спин"}, replies = {
            "На сервере есть два радио! 1) Стационарное 3D-Радио (!радио) — раздел «Дедов топ», 9 станций и свои прямые ссылки (.mp3/.ogg/потоки). 2) Портативное Радио на спину — покупается в DedShop [F3] -> Прочее за 100 000 PTS, управляется через !радио или !прадио!",
            "Чтобы включить свою музыку в !радио, нужна прямая http/https ссылка на .mp3/.ogg или радиопоток (ссылки на страницы YouTube/VK/Яндекс движок GMod не играет напрямую). А в «Дедов топ» Дедушка загружает лучшие треки сервера!"
        }},
        { topic = "vip", keys = {"вип", "vip", "донат", "привилег", "хаб", "веб", "статус"}, replies = {
            "VIP-Хаб открывается через F7 -> VIP-Хаб или командой !viphub / !випхаб! Там описаны все привилегии VIP, VIP+, личные неоновые зоны и бонусы.",
            "Загляни в !viphub (или !инфо -> VIP-Хаб) — там честно и прозрачно расписаны все возможности статусов и личных зон."
        }},
        { topic = "dedshop", keys = {"dedshop", "дедшоп", "поинтшоп", "pointshop", "магаз", "аксессуар", "скин", "шапк", "f3", "ф3"}, replies = {
            "Магазин DedShop открывается на [F3]! Там скины, аксессуары с 3D-примеркой и подгонкой по осям, Манипринтеры V2.0 (850 PTS), Клановая лицензия и Портативное 3D-Радио на спину (в разделе Прочее за 100 000 PTS)!",
            "Жми [F3] для входа в DedShop! Любой аксессуар можно примерить, покрасить в RGB, а ещё загляни на Рынок Игроков — там продают редкие лоты."
        }},
        { topic = "fishing", keys = {"рыб", "удоч", "клёв", "клев", "fish", "наживк", "улов"}, replies = {
            "Рыбалка (!рыбалка или кнопка B с удочкой в руках) — отличный спокойный заработок! За улов дают поинты DedShop, работает Комбо до x1.5, Золотой Клёв (+35% каждые 12 мин), а на глубине клюют Сундук Дедушки (950 PTS) и Королевский Ихтиозавр (1 500 PTS)!",
            "Хочешь заработать у воды? Пропиши !рыбалка, бери удочку и закидывай — можно прокачивать снасти и собирать редкие трофеи."
        }},
        { topic = "printers", keys = {"принтер", "манипринт", "printer", "майнинг", "майнит", "майнер", "печата", "рейд"}, replies = {
            "Манипринтеры V2.0 продаются в DedShop [F3] за 850 PTS (до 3 шт., работают только в PvP-режиме). Находись в радиусе 260 — доход 48-84 PTS/мин с разгоном до x1.75, потолок 5 000 PTS, сбор на [E]. За рейд чужого принтера дают трофей 20% (от 40 PTS)!",
            "Для пассивного дохода ставь Манипринтеры V2.0 из [F3] (850 PTS, до 3 шт. в PvP). Защищай базу — у принтера 150 HP и его можно зарейдить!"
        }},
        { topic = "grek", keys = {"грэк", "грек", "квест", "контракт", "задан", "тенев", "даркрум", "darkroom"}, replies = {
            "У Грэка на карте [E] доступны активные контракты Теневого рынка! Важно: выполняй их только стрелковым оружием или ножом — взрывчатка, турели и гранаты аннулируют контракт. Награды полностью соответствуют актуальной экономике!",
            "Подойди к NPC Грэку и нажми [E], чтобы взять контракт. Также выполняй ежедневные цели в !прогресс для дополнительных поинтов."
        }},
        { topic = "duels", keys = {"дуэл", "ставк", "тотализ", "арен", "пвп", "pvp", "1 на 1", "1v1"}, replies = {
            "Дуэли 1 на 1 (!дуэль) и Тотализатор (!ставка) открываются через [F7]! Выбирай оружие, соперника и ставку — зрители могут ставить на победителя, а победы идут в рейтинг ELO и Зал Славы!",
            "Хочешь проверить скилл без помех? Пиши !дуэль или жми F7 -> Дуэли — честная арена с выбором оружия и рейтингом."
        }},
        { topic = "clans", keys = {"клан", "банд", "альянс", "войн", "friendly fire", "огонь по своим", "френдли"}, replies = {
            "Кланы Elite (!клан или F7 -> Кланы): цветной тег, ранги, общая казна, союзы и войны! В настройках клана лидер может в любой момент включить или выключить Friendly Fire (огонь по соклановцам). Лицензия на создание продаётся в DedShop [F3].",
            "Открой !клан — там управление составом, казной, дипломатией и тумблер Friendly Fire (если он выключен, соклановцы не наносят урон друг другу даже в PvP!)."
        }},
        { topic = "zones", keys = {"зон", "приват", "бизнес", "парол", "ивент", "мероприят", "лазер", "сейфзон", "build", "билд"}, replies = {
            "Неоновые Зоны и приваты с паролями/платным входом открываются через !зоны (или F7). А для мирной стройки без урона переключи режим командой !build (или обратно !pvp)!",
            "Хочешь спокойно строить — введи !build. Хочешь открыть свою бизнес-зону или сыграть в ивенты — жми F7 -> Зоны и Мероприятия!"
        }},
        { topic = "top", keys = {"топ", "рейт", "славы", "лидер", "лучш", "прогресс", "уровен"}, replies = {
            "Глобальный Зал Славы (!топ или кнопка РЕЙТИНГ сверху) показывает лидеров по поинтам, дуэлям, кланам, стройке и контрактам. А свой личный прогресс и награды за 7 дней входа смотри в !прогресс!",
            "Проверь свои достижения в !прогресс и место среди легенд сервера в Зале Славы (!топ)!"
        }},
        { topic = "economy", keys = {"поинт", "деньг", "заработ", "фарм", "pts", "валют", "богат", "экономик", "монетк", "coin"}, replies = {
            "Топ способов заработать PTS: 1) Манипринтеры V2.0 в PvP ([F3], 850 PTS, до 84 PTS/мин); 2) Рыбалка (!рыбалка, Комбо x1.5 + Золотой Клёв); 3) Контракты Грэка [E]; 4) Дуэли (!дуэль), Монетка (!coin) и Аирдропы; 5) Ежедневные задания (!прогресс)!",
            "Самый стабильный старт — Рыбалка (!рыбалка) и квесты (!прогресс), а как накопишь 850 PTS — ставь Манипринтеры V2.0 в PvP-базе!"
        }},
        { topic = "okayan", keys = {"окаян", "тюрьм", "наказан", "варн", "предупрежд"}, replies = {
            "Дедово Окаяние — это особая воспитательная мера для злостных нарушителей. Соблюдай правила, уважай других игроков — и оно тебе никогда не грозит!",
            "По умолчанию я работаю в мягком режиме предупреждений и никого не баню сама — все серьёзные решения принимает Дедушка и администрация."
        }},
        { topic = "report", keys = {"чит", "жалоб", "кик", "бан", "наруш", "рдм", "фрикилл", "гриф", "пропкил", "меша", "поддержк", "предложен", "иде"}, replies = {
            "Если игрок нарушает правила — открой моё меню (!мика или [E] по мне) -> вкладка «Жалобы и Голосование»: оформи репорт Дедушке (с сохранением SteamID) или запусти голосование! А идеи и личные вопросы пиши во вкладку «Поддержка».",
            "Заметил читера или грифера? Не вступай в ссору — отправь жалобу через !мика -> «Жалобы и Голосование», и администрация сразу получит уведомление!"
        }},
        { topic = "rules", keys = {"правил", "дискорд", "discord", "команд", "помощ", "help", "меню", "управлен", "кнопк", "бинд"}, replies = {
            "Главный навигатор — [F7], магазин — [F3], моё меню — !мика ([E]), радио — !радио, кланы — !клан, дуэли — !дуэль, рыбалка — !рыбалка, мирный режим — !build, HUD — !hud, FPS — !fps, правила и Discord — !правила!",
            "Основные правила простые: без читов и эксплойтов, без проп-спама/пропкилла, без оскорблений и рекламы чужих серверов. Полный список команд — в меню [F7]!"
        }},
        { topic = "fps_tech", keys = {"лаг", "фпс", "fps", "тормоз", "пинг", "ping", "виснит", "вылет", "краш", "оптимиз", "hud", "худ"}, replies = {
            "Для мгновенного прироста FPS введи !fps (встроенный ускоритель Ironclad) и в консоли проверь gmod_mcore_test 1. А интерфейс настраивается командой !hud!",
            "Если просел FPS — пропиши !fps и отключи лишние тени/отражения в настройках GMod. Серверную физику и тикрейт автоматически держит ядро Ironclad Omega!"
        }},
        { topic = "errors_content", keys = {"error", "эррор", "розов", "фиолет", "текстур", "черно", "чёрно", "контент", "css", "воркшоп", "workshop", "аддон"}, replies = {
            "Если видишь розово-чёрные шашки или ERROR: 1) Убедись, что в настройках GMod (Мультиплеер) разрешена загрузка всех файлов сервера; 2) Проверь наличие контента CS:S; 3) Перезайди после докачки коллекции Workshop!",
            "ERROR-модели и фиолетовые текстуры лечатся подпиской на коллекцию сервера в Steam Workshop и включённой загрузкой кастомных файлов в настройках мультиплеера GMod."
        }},
        { topic = "building", keys = {"стро", "проп", "физган", "physgun", "тулган", "toolgun", "wire", "вайр", "e2", "дубликат", "дуп", "машин", "glide", "дрон", "tfa", "оруж"}, replies = {
            "Для стройки лучше включить !build, чтобы никто не мешал! Работают Physgun, Toolgun, Duplicator, Wiremod, машины Glide и оружие TFA. Пропы автоматически защищены системой Prop Protection — чужое не сломать!",
            "Любишь конструировать? Используй !build для защиты от PvP, сохраняй шедевры через AdvDuplicator и не спамь физическими пропами, чтобы тикрейт оставался идеальным."
        }},
        { topic = "mic_voice", keys = {"микро", "голос", "voice", "не слыш", "чат", "мут", "заглуш"}, replies = {
            "Голосовой чат включается на [X]. Если кого-то не хочешь слышать — заглуши игрока в таблице [TAB] (значок динамика), а радио можно заглушить для себя прямо в меню !радио!",
            "Если не работает микрофон — проверь устройство ввода по умолчанию в Windows и в настройках Steam -> Голос, затем перезапусти GMod."
        }},
        { topic = "dedushka", keys = {"дедушк", "создател", "главн", "владел", "основател"}, replies = {
            "Дедушка — главный архитектор и создатель «Дедушка | Песочница»! Если хочешь передать ему идею или вопрос лично — напиши во вкладку «Поддержка» в моём меню (!мика), он читает каждый тикет!",
            "Дедушка лично развивает и полирует каждую систему сервера — от защиты Ironclad до экономики и радио. Передать ему сообщение можно через !мика -> Поддержка!"
        }},
        { topic = "thanks", keys = {"спасиб", "спс", "благодар", "красав", "молодец", "умниц", "любл", "крут", "супер", "класс"}, replies = {
            "Всегда пожалуйста! Очень приятно слышать! Если ещё что-то понадобится — просто позови меня в чате («Мика, ...») или жми !мика.",
            "Спасибо за тёплые слова! Желаю отличной игры, крутых построек и жирных трофеев на сервере Дедушки!"
        }},
        { topic = "bye", keys = {"пока", "бб", "удачи", "спать", "ухожу", "до завтра", "спокойн"}, replies = {
            "До встречи! Возвращайся скорее — твои поинты, клан, аксессуары и прогресс в надёжной сохранности!",
            "Доброй дороги и удачи! Будем ждать тебя снова в «Дедушка | Песочница»!"
        }},
        { topic = "joke", keys = {"анекдот", "шутк", "пошут", "рассмеш", "скучн"}, replies = {
            "Приходит новичок на Sandbox и спрашивает: «А где тут кнопка победить?» — а ему отвечают: «Сначала поставь 3 Манипринтера, защити базу, выиграй дуэль и не взорви сервер пропами!»",
            "Знаешь, почему у админов GMod железные нервы? Потому что после 1000 спавнов диванов на спавне их уже ничем не удивить! А если скучно — залетай на !дуэль или !рыбалка!"
        }},
        { topic = "internet_general", keys = {"погод", "врем", "сколько врем", "дата", "какой день", "смысл жизн", "совет", "мотивац", "фильм", "игр", "програм", "lua", "питон", "python"}, replies = {
            "Отличный вопрос! На сервере сейчас " .. os.date("%H:%M (%d.%m.%Y)") .. ". Если хочешь глубокий разговор на любые темы из интернета — Дедушка может подключить Gemini API в «Управлении Микой», и я смогу обсуждать с тобой буквально всё на свете!",
            "Люблю такие вопросы! Смысл хорошей игры и жизни — в балансе: делай то, что зажигает, окружай себя адекватными людьми и не забывай отдыхать. А по Lua/GMod или серверу я всегда подскажу конкретно!"
        }},
    }

    local MIKA_FALLBACKS = {
        "Интересный вопрос! Уточни чуть подробнее — про сервер (радио, кланы, дуэли, DedShop, принтеры, рыбалка, стройка, правила) или общую тему? Я постараюсь помочь максимально точно!",
        "Хорошая мысль! Если речь о сервере — подскажу любую команду и механику (или жми [F7]). Если хочешь передать идею Дедушке — напиши во вкладку «Поддержка» в !мика!",
        "Я тебя услышала! Спроси конкретнее (например: «как включить радио», «как заработать поинты», «как выключить огонь по своим в клане» или «как поднять FPS») — дам чёткий ответ!"
    }

    local function PickFresh(list)
        if not list or #list == 0 then return "" end
        for _ = 1, 6 do
            local cand = list[math.random(#list)]
            local dup = false
            for i = 1, #MikaMemory.recent do
                if MikaMemory.recent[i] == cand then dup = true; break end
            end
            if not dup then
                MikaMemory.recent[#MikaMemory.recent + 1] = cand
                if #MikaMemory.recent > 12 then table.remove(MikaMemory.recent, 1) end
                return cand
            end
        end
        return list[math.random(#list)]
    end

    local function TrySafeMathEval(rawQ)
        -- Безопасный калькулятор для простых выражений вроде "сколько будет 15*24" или "2500 / 4"
        local a, op, b = string.match(rawQ, "(%-?%d+%.?%d*)%s*([%+%-%*/%^])%s*(%-?%d+%.?%d*)")
        if not a or not op or not b then return nil end
        local n1, n2 = tonumber(a), tonumber(b)
        if not n1 or not n2 then return nil end
        local res
        if op == "+" then res = n1 + n2
        elseif op == "-" then res = n1 - n2
        elseif op == "*" then res = n1 * n2
        elseif op == "/" then
            if n2 == 0 then return "На ноль делить нельзя — даже броня Ironclad такого не выдержит!" end
            res = n1 / n2
        elseif op == "^" then
            if math.abs(n2) > 20 then return "Слишком большая степень — давай что-нибудь поскромнее!" end
            res = n1 ^ n2
        end
        if not res or res ~= res or res == math.huge or res == -math.huge then return nil end
        local formatted = (math.floor(res) == res) and tostring(math.floor(res)) or string.format("%.2f", res)
        return string.format("Легко! %s %s %s = %s.", a, op, b, formatted)
    end

    local function GetPlayerPointsSafe(ply)
        if not IsValid(ply) then return nil end
        if ply.PS_GetPoints then
            local ok, pts = pcall(ply.PS_GetPoints, ply)
            if ok and isnumber(pts) then return math.floor(pts) end
        end
        return nil
    end

    local function OfflineBrainAnswer(question, ply)
        local rawTrim = string.Trim(tostring(question or ""))
        local q = " " .. IronMika.LowerRU(rawTrim) .. " "
        local sid = IsValid(ply) and ply:SteamID() or "srv"
        local nick = IsValid(ply) and ply:Nick() or "игрок"
        local grp = IsValid(ply) and string.upper(ply:GetUserGroup() or "user") or "USER"
        local humans = player.GetHumans()
        local admNames = {}
        for _, p in ipairs(humans) do
            if IsValid(p) and IronMika.IsAdmin(p) then
                admNames[#admNames + 1] = p:Nick()
            end
        end
        local admCnt = #admNames

        -- 0. Встроенный быстрый калькулятор
        local mathAns = TrySafeMathEval(rawTrim)
        if mathAns then return mathAns end

        -- 1. Живая телеметрия сервера и игрока
        if string.find(q, "онлайн") or string.find(q, "сколько чел") or string.find(q, "сколько игр") then
            return string.format("Сейчас на сервере %d из %d игроков на карте %s (админов онлайн: %d). Отличное время для игры!", #humans, game.MaxPlayers(), game.GetMap(), admCnt)
        elseif string.find(q, "админ") and (string.find(q, "есть") or string.find(q, "сеть") or string.find(q, "онлайн") or string.find(q, "позов") or string.find(q, "кто")) then
            if admCnt > 0 then
                return string.format("Сейчас в сети %d админ(а): %s. Если нужна помощь или жалоба — открой !мика -> Жалобы или Поддержка!", admCnt, table.concat(admNames, ", "))
            else
                return "Живых админов сейчас нет в сети, но я и защита Ironclad на посту! Оставь жалобу или вопрос во вкладке «Поддержка» в !мика — Дедушка всё увидит с твоим SteamID."
            end
        elseif string.find(q, "какая карт") or string.find(q, "что за карт") or string.find(q, "название карт") then
            return "Сейчас запущена карта " .. game.GetMap() .. ". Если хочешь предложить другую карту — напиши во вкладку «Поддержка» в моём меню (!мика)!"
        elseif string.find(q, "мой ранг") or string.find(q, "кто я") or string.find(q, "мой статус") or string.find(q, "мои поинт") or string.find(q, "мой баланс") or string.find(q, "мой пинг") then
            local pts = GetPlayerPointsSafe(ply)
            local ptsTxt = pts and (" | Баланс DedShop: " .. string.Comma(pts) .. " PTS") or ""
            local pingTxt = IsValid(ply) and (" | Пинг: " .. tostring(ply:Ping()) .. " мс") or ""
            return string.format("%s, твой ранг: %s%s%s. Все бонусы и прогресс смотри в !прогресс и [F3]!", nick, grp, ptsTxt, pingTxt)
        elseif string.find(q, "сколько врем") or string.find(q, "который час") or string.find(q, "какая дата") then
            return "По серверному времени сейчас " .. os.date("%H:%M, %d.%m.%Y") .. "."
        elseif string.find(q, "дур") or string.find(q, "туп") or string.find(q, "лох") or string.find(q, "идиот") or string.find(q, "заткн") then
            return nick .. ", давай без грубостей! На сервере Дедушки ценят уважение и тёплую атмосферу — лучше расскажи, чем тебе помочь."
        end

        -- 2. Контекстные уточнения по прошлой теме игрока
        local ctx = MikaMemory.contexts[sid]
        if ctx and (CurTime() - ctx.time) < 150 then
            if string.find(q, "сколько сто") or string.find(q, "как куп") or string.find(q, "где взять") or string.find(q, "подробн") or string.find(q, "а как") then
                if ctx.topic == "vip" then
                    return "Все возможности статусов VIP/VIP+ и личных зон подробно расписаны в !viphub (или F7 -> VIP-Хаб)."
                elseif ctx.topic == "zones" then
                    return "Свои и общие неоновые зоны смотри в F7 -> Зоны и Ивенты (!зоны), а мирный режим включается командой !build."
                elseif ctx.topic == "grek" then
                    return "Подойди к NPC Грэку и нажми [E]: выбери контракт на зачистку, используй только стрелковое оружие или ножи (без гранат/турелей), и получишь награду по экономике!"
                elseif ctx.topic == "radio" then
                    return "Стационарное радио бесплатно через !радио (до 2 шт.). Портативное Радио на спину покупается в DedShop [F3] -> Прочее за 100 000 PTS и управляется через !радио / !прадио!"
                elseif ctx.topic == "clans" then
                    return "Лицензия на создание клана продаётся в DedShop [F3]. После покупки открой !клан — там создание, приглашения, казна и переключение Friendly Fire."
                elseif ctx.topic == "printers" then
                    return "Манипринтер V2.0 стоит 850 PTS в DedShop [F3] -> Манипринтеры (до 3 шт. в PvP, доход 48-84 PTS/мин, потолок 5 000 PTS, сбор на E)."
                end
            end
        end

        -- 3. Взвешенный многоключевой поиск по 26 кластерам знаний
        local bestCluster, bestScore = nil, 0
        for i = 1, #MIKA_CLUSTERS do
            local cl = MIKA_CLUSTERS[i]
            local sc = 0
            for j = 1, #cl.keys do
                local k = cl.keys[j]
                if string.find(q, k, 1, true) then
                    sc = sc + 10 + math.min(8, #k)
                end
            end
            if sc > bestScore then
                bestScore = sc
                bestCluster = cl
            end
        end

        if bestCluster then
            MikaMemory.contexts[sid] = { topic = bestCluster.topic or "general", time = CurTime() }
            return PickFresh(bestCluster.replies)
        end

        if #rawTrim >= 12 and #rawTrim <= 100 and not string.find(rawTrim, "http", 1, true) then
            if #MikaMemory.phrases < 150 then
                MikaMemory.phrases[#MikaMemory.phrases + 1] = rawTrim
            else
                MikaMemory.phrases[math.random(1, 150)] = rawTrim
            end
        end

        return PickFresh(MIKA_FALLBACKS)
    end

    IronMika.DialogHistory = IronMika.DialogHistory or {}

    local function AskMikaAI(ply, question, fromMenu)
        if not IsValid(ply) then return end
        local sid = ply:SteamID()
        local now = CurTime()
        local cd = IronMika.SafeNum(IronMika.Config.AICooldown, 2, 60, 6)
        if now - (IronMika.AICooldowns[sid] or 0) < cd and not IronMika.IsDedushka(ply) then
            local wait = math_ceil(cd - (now - IronMika.AICooldowns[sid]))
            IronMika.Say(ply, "Секундочку, дай передохнуть еще " .. wait .. " сек. перед следующим вопросом!", false)
            return
        end
        IronMika.AICooldowns[sid] = now

        local cleanQ = string.sub(string.Trim(tostring(question or "")), 1, 320)
        if cleanQ == "" then return end

        local function RememberTurn(userTxt, modelTxt)
            local hist = IronMika.DialogHistory[sid] or {}
            hist[#hist + 1] = { role = "user", text = userTxt }
            hist[#hist + 1] = { role = "model", text = modelTxt }
            while #hist > 6 do table.remove(hist, 1) end
            IronMika.DialogHistory[sid] = hist
        end

        local function DeliverReply(ans)
            ans = string.gsub(tostring(ans or ""), "[\r\n]+", " ")
            ans = string.Trim(string.sub(ans, 1, fromMenu and 680 or 420))
            RememberTurn(cleanQ, ans)
            if fromMenu and IsValid(ply) then
                SendCompressed("IronMika_AIReply", { q = cleanQ, a = ans }, ply)
            end
            IronMika.Say(fromMenu and ply or nil, ply:Nick() .. ": " .. ans, false)
        end

        -- Если подключен Gemini API Key - делаем асинхронный запрос с памятью диалога и живым контекстом!
        if IronMika.Config.AIEnabled and IronMika.SecretKey ~= "" then
            local model = tostring(IronMika.Config.AIModel or "gemini-2.5-flash")
            local url = "https://generativelanguage.googleapis.com/v1beta/models/" .. model .. ":generateContent?key=" .. IronMika.SecretKey
            local pts = GetPlayerPointsSafe(ply)
            local ptsInfo = pts and (", баланс " .. tostring(pts) .. " PTS") or ""
            local admCnt = 0
            for _, p in ipairs(player_GetHumans()) do if IsValid(p) and IronMika.IsAdmin(p) then admCnt = admCnt + 1 end end
            local liveCtx = string.format(
                " [Живой контекст сервера: онлайн %d/%d, админов в сети %d, карта %s, время %s, игрок %s (ранг %s%s, пинг %d мс). Актуальные системы: DedShop [F3], Портативное 3D-Радио на спину (100 000 PTS в Прочее, !радио/!прадио), 3D-Радио (!радио + Дедов топ + прямые ссылки), Кланы (!клан + тумблер Friendly Fire), Дуэли (!дуэль), Манипринтеры V2.0 (850 PTS, до 3 шт. в PvP, 48-84 PTS/мин, потолок 5000 PTS), Рыбалка (!рыбалка/B), Контракты Грэка, Зоны (!зоны), Прогресс (!прогресс), HUD (!hud), FPS (!fps). Отвечай по-русски, умно, живо и точно на любой вопрос — серверный, игровой или жизненный/интернет-вопрос.]",
                #player_GetHumans(), game.MaxPlayers(), admCnt, game.GetMap(), os.date("%H:%M"),
                ply:Nick(), ply:GetUserGroup() or "user", ptsInfo, ply:Ping()
            )

            local contents = {}
            local hist = IronMika.DialogHistory[sid]
            if istable(hist) then
                for i = 1, #hist do
                    contents[#contents + 1] = { role = hist[i].role, parts = { { text = hist[i].text } } }
                end
            end
            contents[#contents + 1] = { role = "user", parts = { { text = cleanQ } } }

            local bodyTbl = {
                system_instruction = { parts = { { text = tostring(IronMika.Config.AISystemPrompt) .. liveCtx } } },
                contents = contents,
                generationConfig = { maxOutputTokens = fromMenu and 360 or 220, temperature = 0.72 },
            }

            HTTP({
                url     = url,
                method  = "POST",
                type    = "application/json",
                body    = util_TableToJSON(bodyTbl),
                timeout = 10,
                success = function(code, body)
                    if code == 200 and isstring(body) then
                        local dec = util_JSONToTable(body)
                        local txt = dec and dec.candidates and dec.candidates[1] and dec.candidates[1].content
                            and dec.candidates[1].content.parts and dec.candidates[1].content.parts[1] and dec.candidates[1].content.parts[1].text
                        if isstring(txt) and txt ~= "" then
                            DeliverReply(txt)
                            return
                        end
                    end
                    DeliverReply(OfflineBrainAnswer(cleanQ, ply))
                end,
                failed = function()
                    DeliverReply(OfflineBrainAnswer(cleanQ, ply))
                end,
            })
        else
            DeliverReply(OfflineBrainAnswer(cleanQ, ply))
        end
    end

    -- ------------------------------------------------------------------------
    -- 3.6. Голосование (Голосование >= 90% за Кик / Бан за читерство + Лог)
    -- ------------------------------------------------------------------------

    local function CanModerateSupport(ply)
        if not IsValid(ply) then return false end
        if IronMika.IsDedushka(ply) then return true end
        local grp = string.lower(tostring(ply:GetUserGroup() or ""))
        local allowed = "," .. string.lower(string.gsub(tostring(IronMika.Config.SupportAccessRanks or ""), "%s+", "")) .. ","
        return string.find(allowed, "," .. grp .. ",", 1, true) ~= nil
    end

    local function FinishVote()
        local v = IronMika.ActiveVote
        if not v then return end
        IronMika.ActiveVote = nil
        SendCompressed("IronMika_VotePopup", { active = false }, nil)

        local yesList, noList = {}, {}
        for _, info in pairs(v.votes) do
            local entry = info.nick .. " (" .. info.sid .. ")"
            if info.yes then yesList[#yesList + 1] = entry else noList[#noList + 1] = entry end
        end

        local totalEligible = math.max(1, v.eligibleCount)
        local pct = math_floor((#yesList / totalEligible) * 100)
        local threshold = math_floor(IronMika.SafeNum(IronMika.Config.VoteThresholdPct, 50, 100, 90))
        local yesStr = table.concat(yesList, "; ")
        local noStr  = table.concat(noList, "; ")

        if pct >= threshold then
            local target = player_GetBySteamID(v.targetSID)
            if v.voteType == "okayan" or v.voteType == "cheater" then
                local okMins = (v.voteType == "cheater") and 15 or math.Clamp(tonumber(IronMika.Config.VoteOkayanMinutes) or 5, 5, 15)
                AddPunishLog(v.targetNick, v.targetSID, "VOTE_OKAYAN", okMins, v.reason, v.initNick .. " (" .. v.initSID .. ")", yesStr, noStr, pct)
                if IsValid(target) then
                    ApplyMikaOkayan(target, okMins * 60, "[Голосование " .. pct .. "%] " .. v.reason, "МИКА (Народное голосование)")
                end
                IronMika.Say(nil, string.format("ГОЛОСОВАНИЕ (%d%% ЗА): Игрок %s отправлен в ОКАЯНИЕ на %d мин.! Причина: %s. Полный лог сохранен.", pct, tostring(v.targetNick), okMins, tostring(v.reason)), true)
                return
            end
            -- V160 ZERO-BAN: Мика полностью лишена возможности банить игроков (только Кик или запись в лог)
            AddPunishLog(v.targetNick, v.targetSID, "VOTE_KICK", 0, v.reason, v.initNick .. " (" .. v.initSID .. ")", yesStr, noStr, pct)
            if IsValid(target) and IronMika.Config.VoteAllowKick ~= false then
                target:Kick("[Мика: Голосование " .. pct .. "%] " .. v.reason)
            end
            local resTxt = (IronMika.Config.VoteAllowKick ~= false) and "кикнут" or "занесён в журнал нарушений"
            IronMika.Say(nil, string.format("ГОЛОСОВАНИЕ (%d%% ЗА): Игрок %s %s! Причина: %s. Полный лог голосования сохранен.",
                pct, v.targetNick, resTxt, v.reason), true)
        else
            IronMika.Say(nil, string.format("Голосование по %s отклонено (%d%% из нужных %d%%).", v.targetNick, pct, threshold), false)
        end
    end

    local function StartPeopleVote(initPly, targetSID, voteType, reason)
        if not IronMika.Config.VoteEnabled then IronMika.Say(initPly, "Голосование сейчас отключено Дедушкой.", true) return end
        if IronMika.ActiveVote then IronMika.Say(initPly, "Сейчас уже идет другое голосование!", true) return end

        local now = CurTime()
        if not IronMika.IsDedushka(initPly) and (now - IronMika.LastVoteAt) < IronMika.Config.VoteCooldown then
            IronMika.Say(initPly, "Подожди немного перед новым голосованием.", true) return
        end

        local humans = player_GetHumans()
        local minPlys = math_floor(IronMika.SafeNum(IronMika.Config.VoteMinPlayers, 2, 32, 4))
        if #humans < minPlys and not IronMika.IsDedushka(initPly) then
            IronMika.Say(initPly, "Для Народного Суда нужно минимум " .. minPlys .. " игрока на сервере.", true) return
        end

        local target = player_GetBySteamID(targetSID)
        if not IsValid(target) or target == initPly then IronMika.Say(initPly, "Игрок не найден.", true) return end
        if IronMika.IsAdmin(target) then IronMika.Say(initPly, "Нельзя запускать голосование против Администрации!", true) return end

        local cleanReason = string.sub(string.Trim(tostring(reason or "Нарушение правил")), 1, 100)
        if cleanReason == "" then cleanReason = "Нарушение правил" end
        if voteType == "okayan" then
            if IronMika.Config.VoteAllowOkayan == false then
                IronMika.Say(initPly, "Голосование за Окаяние отключено в настройках Дедушки!", true)
                return
            end
        else
            voteType = "kick"
            if IronMika.Config.VoteAllowKick == false then
                IronMika.Say(initPly, "Голосование за Кик отключено в настройках Дедушки!", true)
                return
            end
        end

        local dur = math_floor(IronMika.SafeNum(IronMika.Config.VoteDuration, 15, 120, 45))
        IronMika.LastVoteAt = now
        IronMika.ActiveVote = {
            targetSID     = target:SteamID(),
            targetNick    = target:Nick(),
            initSID       = initPly:SteamID(),
            initNick      = initPly:Nick(),
            voteType      = voteType,
            reason        = cleanReason,
            eligibleCount = math.max(1, #humans - 1), -- все кроме самого обвиняемого
            endTime       = now + dur,
            votes         = { [initPly:SteamID()] = { yes = true, nick = initPly:Nick(), sid = initPly:SteamID() } },
        }

        SendCompressed("IronMika_VotePopup", {
            active        = true,
            targetNick    = target:Nick(),
            targetSID     = target:SteamID(),
            initNick      = initPly:Nick(),
            voteType      = voteType,
            okayanMinutes = math.Clamp(tonumber(IronMika.Config.VoteOkayanMinutes) or 5, 5, 15),
            reason        = cleanReason,
            threshold     = IronMika.Config.VoteThresholdPct,
            yesCount      = 1,
            noCount       = 0,
            eligible      = IronMika.ActiveVote.eligibleCount,
            endTime       = IronMika.ActiveVote.endTime,
        }, nil)

        IronMika.Say(nil, string.format("ГОЛОСОВАНИЕ! %s предложил %s игрока %s (%s). Нужно %d%% голосов!",
            initPly:Nick(), voteType == "okayan" and ("ОТПРАВИТЬ В ОКАЯНИЕ (" .. math.Clamp(tonumber(IronMika.Config.VoteOkayanMinutes) or 5, 5, 15) .. " мин)") or "КИКНУТЬ", target:Nick(), cleanReason, IronMika.Config.VoteThresholdPct), true)
    end

    timer.Create("IronMika_MainTick", 1, 0, function()
        local now = CurTime()
        if IronMika.ActiveVote and now >= IronMika.ActiveVote.endTime then
            FinishVote()
        end
    end)

    -- Авто-задание (автопилот Мики, когда Дедушки нет)
    local nextAutoTask = CurTime() + 180
    timer.Create("IronMika_AutoPilot", 15, 0, function()
        if not IronMika.Config.Enabled or not IronMika.Config.AutoTaskEnabled then return end
        if #player_GetHumans() == 0 then return end
        local now = CurTime()
        if now >= nextAutoTask then
            nextAutoTask = now + IronMika.SafeNum(IronMika.Config.AutoTaskInterval, 60, 3600, 420)
            if IronMika.Config.AutoTaskMessage and IronMika.Config.AutoTaskMessage ~= "" then
                IronMika.Say(nil, IronMika.Config.AutoTaskMessage, false)
            end
        end
    end)

    -- ------------------------------------------------------------------------
    -- 3.7. Чат-модератор (Варны) и Обращение к Мике в чате
    -- ------------------------------------------------------------------------
    local function IssueAutoWarn(ply, reason)
        if not IsValid(ply) or IronMika.IsAdmin(ply) then return end
        local sid = ply:SteamID()
        local rows = sql_Query("SELECT count FROM ironmika_warns WHERE steamid = " .. sql_SQLStr(sid))
        local cnt = ((istable(rows) and rows[1]) and (tonumber(rows[1].count) or 0) or 0) + 1
        sql_Query(string.format("REPLACE INTO ironmika_warns (steamid, count, updated_at) VALUES (%s, %d, %d)", sql_SQLStr(sid), cnt, os_time()))

        local sev = math_floor(tonumber(IronMika.Config.SeverityMode) or 1)
        if sev <= 0 then return end
        local lim = math_floor(IronMika.SafeNum(IronMika.Config.WarnLimitKick, 2, 15, 5))

        if sev >= 2 and cnt >= lim and IronMika.Config.AllowAutoOkayan == true and not ply:GetNWBool("IsBeingOkayan", false) then
            sql_Query("DELETE FROM ironmika_warns WHERE steamid = " .. sql_SQLStr(sid))
            AddPunishLog(ply:Nick(), sid, "AUTO_OKAYAN", 1, reason, "Мика AI (Авто-Окаяние 60с)", "", "", 0)
            ApplyMikaOkayan(ply, 60, "[Мика AI] Лимит предупреждений (" .. lim .. "): " .. reason, "МИКА AI")
            IronMika.Say(nil, ply:Nick() .. " отправлен Микой в Окаяние на 60 сек. за систематические нарушения (" .. reason .. ")!", true)
        elseif sev >= 2 and cnt >= lim and IronMika.Config.AllowAutoKick == true then
            sql_Query("DELETE FROM ironmika_warns WHERE steamid = " .. sql_SQLStr(sid))
            AddPunishLog(ply:Nick(), sid, "AUTO_KICK", 0, reason, "Мика AI (Авто-Страж)", "", "", 0)
            ply:Kick("[Мика AI] Превышен лимит предупреждений (" .. lim .. "): " .. reason)
            IronMika.Say(nil, ply:Nick() .. " кикнут за систематические нарушения (" .. reason .. ").", true)
        else
            AddPunishLog(ply:Nick(), sid, "AUTO_WARN", 0, reason, "Мика AI (Предупреждение)", "", "", 0)
            IronMika.Say(ply, string.format("Предупреждение [%d/%d]: %s. Пожалуйста, соблюдай порядок!", cnt, lim, reason), true)
        end
    end

    hook.Add("PlayerSay", "IronMika_ChatBrainAndMod", function(ply, text)
        if not IsValid(ply) or not IronMika.Config.Enabled then return end
        local trimmed = string.Trim(text or "")
        local low = IronMika.LowerRU(trimmed)

        if low == "!мика" or low == "/мика" or low == "!mika" or low == "/mika" then
            IronMika.OpenMenuForPlayer(ply, 1); return ""
        elseif low == "!суд" or low == "!жалоба" or low == "!votekick" then
            IronMika.OpenMenuForPlayer(ply, 2); return ""
        elseif low == "!баны" or low == "!логимики" then
            IronMika.OpenMenuForPlayer(ply, 3); return ""
        elseif low == "!микадед" then
            if IronMika.IsDedushka(ply) then IronMika.OpenMenuForPlayer(ply, 4) end
            return ""
        end

        -- Обращение к Мике прямо в чате ("Мика, ...", "Мика ...", "!мика ...", "mika ...")
        local mikaQ = nil
        if string.StartWith(low, "!мика ") then
            mikaQ = string.Trim(string.sub(trimmed, 11))
        elseif string.StartWith(low, "мика,") or string.StartWith(low, "мика ") then
            mikaQ = string.Trim(string.sub(trimmed, 10))
        elseif string.StartWith(low, "mika,") or string.StartWith(low, "mika ") then
            mikaQ = string.Trim(string.sub(trimmed, 6))
        end
        if mikaQ and mikaQ ~= "" then
            timer.Simple(0.1, function() if IsValid(ply) then AskMikaAI(ply, mikaQ, false) end end)
            return
        end

        -- Авто-модерация чата (только обычные игроки, мягкие безопасные пороги)
        if IronMika.Config.AutoModEnabled and (tonumber(IronMika.Config.SeverityMode) or 1) > 0 and not IronMika.IsAdmin(ply) then
            local sid = ply:SteamID()
            local now = CurTime()
            local fl = IronMika.ChatFlood[sid] or { last = 0, cnt = 0 }
            if now - fl.last < 1.0 then
                fl.cnt = fl.cnt + 1
                if IronMika.Config.TriggerFlood and fl.cnt >= 5 then
                    fl.cnt = 0
                    IssueAutoWarn(ply, "Спам / флуд в чате")
                    return ""
                end
            else
                fl.cnt = 0
            end
            fl.last = now
            IronMika.ChatFlood[sid] = fl

            if IronMika.Config.TriggerCaps and utf8 and utf8.len and (utf8.len(trimmed) or 0) >= 12 then
                local upCnt, letCnt = 0, 0
                for _, code in utf8.codes(trimmed) do
                    if (code >= 65 and code <= 90) or (code >= 1040 and code <= 1071) or code == 1025 then
                        upCnt = upCnt + 1; letCnt = letCnt + 1
                    elseif (code >= 97 and code <= 122) or (code >= 1072 and code <= 1103) or code == 1105 then
                        letCnt = letCnt + 1
                    end
                end
                if letCnt >= 10 and (upCnt / letCnt) > 0.78 then
                    IronMika.Say(ply, "Пожалуйста, не пиши КАПСОМ в чат!", false)
                end
            end
            if IronMika.Config.TriggerBadWords then
            for _, w in ipairs(string.Explode(",", IronMika.Config.BadWords or "")) do
                local bw = string.Trim(IronMika.LowerRU(w))
                if bw ~= "" and string.find(low, bw, 1, true) then
                    IssueAutoWarn(ply, "Запрещенная фраза / реклама в чате")
                    return ""
                end
            end
            end
        end
    end)

    -- ------------------------------------------------------------------------
    -- 3.8. Открытие меню Мики и Защищенный обработчик действий
    -- ------------------------------------------------------------------------

    -- Призыв Мики на точку взгляда с автосохранением точки на карте
    concommand.Add("ironclad_mika_spawn", function(ply)
        if not IsValid(ply) or not IronMika.IsDedushka(ply) then return end
        local tr = ply:GetEyeTrace()
        local pos = tr.HitPos + Vector(0, 0, 8)
        local ang = (ply:GetPos() - pos):Angle()
        ang.p = 0; ang.r = 0
        local map = string.lower(game.GetMap())
        sql_Query(string.format("REPLACE INTO ironmika_spawns (map_name, pos, ang) VALUES (%s, '%.2f %.2f %.2f', '%.2f %.2f %.2f')",
            sql_SQLStr(map), pos.x, pos.y, pos.z, ang.p, ang.y, ang.r))
        if IsValid(IronMika.AvatarEnt) then IronMika.AvatarEnt:Remove() end
        local ent = ents.Create("npc_ironclad_mika")
        if IsValid(ent) then
            ent:SetPos(pos); ent:SetAngles(ang); ent:Spawn(); ent:Activate()
            ent.HomePos = pos
            IronMika.AvatarEnt = ent
            IronMika.Say(ply, "Я здесь! Точка патруля сохранена для карты " .. game.GetMap() .. ".", false)
        end
    end)

    hook.Add("SmartAC_Detection", "IronMika_SmartACWarn", function(ply, moduleName, detail)
        if not IsValid(ply) or not IronMika.Config.Enabled or not IronMika.Config.TriggerSmartAC then return end
        if (tonumber(IronMika.Config.SeverityMode) or 1) <= 0 then return end
        IronMika.Say(ply, "Внимание! Античит заметил подозрительную активность (" .. tostring(moduleName or "проверка") .. "). Играй честно, иначе администрация примет меры!", false)
    end)

    function IronMika.OpenMenuForPlayer(ply, tabIdx)
        if not IsValid(ply) then return end
        local isDed = IronMika.IsDedushka(ply)
        local plys = {}
        for _, p in ipairs(player_GetHumans()) do
            if IsValid(p) then
                plys[#plys + 1] = { sid = p:SteamID(), nick = p:Nick(), isAdmin = IronMika.IsAdmin(p) }
            end
        end

        SendCompressed("IronMika_Open", {
            openTab    = tabIdx or 1,
            isDedushka = isDed,
            mySID      = ply:SteamID(),
            hasApiKey  = (IronMika.SecretKey ~= ""),
            config     = IronMika.Config,
            news          = IronMika.Cache.news,
            logs          = (isDed or IronMika.IsAdmin(ply)) and IronMika.Cache.logs or {},
            isAdmin       = IronMika.IsAdmin(ply),
            canModSupport = CanModerateSupport(ply),
            supportInbox  = CanModerateSupport(ply) and (function()
                local out = {}
                local frows = sql_Query("SELECT id, ts, author_nick, author_sid, author_rank, author_sid64, kind, text FROM ironmika_feedback ORDER BY id DESC LIMIT 50") or {}
                for i = 1, #frows do
                    local tsNum = tonumber(frows[i].ts) or 0
                    out[#out + 1] = {
                        src = "fb", id = tonumber(frows[i].id) or 0, ts = tsNum,
                        time = os.date("%d.%m.%Y %H:%M", tsNum),
                        nick = tostring(frows[i].author_nick or ""),
                        sid = tostring(frows[i].author_sid or ""),
                        rank = tostring(frows[i].author_rank or "user"),
                        sid64 = tostring(frows[i].author_sid64 or ""),
                        kind = "Предложение",
                        text = tostring(frows[i].text or "")
                    }
                end
                local srows = sql_Query("SELECT id, ts, author_nick, author_sid, author_rank, author_sid64, text FROM ironmika_support ORDER BY id DESC LIMIT 50") or {}
                for i = 1, #srows do
                    local tsNum = tonumber(srows[i].ts) or 0
                    out[#out + 1] = {
                        src = "sup", id = tonumber(srows[i].id) or 0, ts = tsNum,
                        time = os.date("%d.%m.%Y %H:%M", tsNum),
                        nick = tostring(srows[i].author_nick or ""),
                        sid = tostring(srows[i].author_sid or ""),
                        rank = tostring(srows[i].author_rank or "user"),
                        sid64 = tostring(srows[i].author_sid64 or ""),
                        kind = "Поддержка",
                        text = tostring(srows[i].text or "")
                    }
                end
                table.sort(out, function(a, b) return (a.ts or 0) > (b.ts or 0) end)
                return out
            end)() or {},
            reports    = (isDed or IronMika.IsAdmin(ply)) and IronMika.Cache.reports or {},
            players    = plys,
            onlineCnt  = #plys,
            maxPlys    = game.MaxPlayers(),
            mapName    = game.GetMap(),
        }, ply)
    end

    net.Receive("IronMika_Action", function(_, ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        if not CheckRateLimit(ply, 0.25) then return end
        local data = ReadCompressed()
        if not istable(data) or not isstring(data.act) then return end
        local act = data.act

        if act == "open" then IronMika.OpenMenuForPlayer(ply, IronMika.SafeNum(data.tab, 1, 4, 1)); return end
        if act == "ask_ai" then AskMikaAI(ply, data.question, true); return end

        if act == "submit_report" then
            local tSID = tostring(data.targetSID or "")
            local tPly = player_GetBySteamID(tSID)
            local tNick = IsValid(tPly) and tPly:Nick() or tostring(data.targetNick or "Неизвестно")
            local reason = string.sub(string.Trim(tostring(data.reason or "")), 1, 180)
            if reason == "" then IronMika.Say(ply, "Опиши причину жалобы!", true) return end
            sql_Query(string.format(
                "INSERT INTO ironmika_reports (from_nick, from_sid, target_nick, target_sid, reason, ts) VALUES (%s,%s,%s,%s,%s,%d)",
                sql_SQLStr(ply:Nick()), sql_SQLStr(ply:SteamID()), sql_SQLStr(tNick), sql_SQLStr(tSID), sql_SQLStr(reason), os_time()
            ))
            IronMika.Cache.reports = sql_Query("SELECT * FROM ironmika_reports ORDER BY id DESC LIMIT 30") or {}
            IronMika.Say(ply, "Жалоба принята и записана в журнал Дедушки! Спасибо за помощь серверу.", false)
            for _, adm in ipairs(player_GetHumans()) do
                if IsValid(adm) and IronMika.IsAdmin(adm) then
                    IronMika.Say(adm, string.format("НОВАЯ ЖАЛОБА от %s на %s: %s", ply:Nick(), tNick, reason), true)
                end
            end
            return
        end

        if act == "start_vote" then
            StartPeopleVote(ply, tostring(data.targetSID or ""), tostring(data.voteType or "kick"), data.reason)
            return
        end

        if act == "cast_vote" then
            local v = IronMika.ActiveVote
            if not v then return end
            local sid = ply:SteamID()
            if sid == v.targetSID then return end
            v.votes[sid] = { yes = (data.yes == true), nick = ply:Nick(), sid = sid }

            local yc, nc = 0, 0
            for _, inf in pairs(v.votes) do if inf.yes then yc = yc + 1 else nc = nc + 1 end end
            SendCompressed("IronMika_VotePopup", {
                active = true, targetNick = v.targetNick, targetSID = v.targetSID, initNick = v.initNick,
                voteType = v.voteType, okayanMinutes = math.Clamp(tonumber(IronMika.Config.VoteOkayanMinutes) or 5, 5, 15),
                reason = v.reason, threshold = IronMika.Config.VoteThresholdPct,
                yesCount = yc, noCount = nc, eligible = v.eligibleCount, endTime = v.endTime,
            }, nil)
            if (yc + nc) >= v.eligibleCount then FinishVote() end
            return
        end

        -- ПОДДЕРЖКА И ПРЕДЛОЖЕНИЯ (отправка, просмотр, удаление)
        if act == "add_feedback" then
            local msg = string.sub(string.Trim(tostring(data.text or "")), 1, 500)
            if #msg < 3 then IronMika.Say(ply, "Напиши текст предложения (минимум 3 символа)!", true) return end
            local now = CurTime()
            ply._mikaSupportCD = ply._mikaSupportCD or 0
            if not IronMika.IsDedushka(ply) and ply._mikaSupportCD > now then
                IronMika.Say(ply, "Подожди немного перед следующей отправкой!", true) return
            end
            ply._mikaSupportCD = now + 15
            local rank = tostring(ply:GetUserGroup() or "user")
            local sid64 = tostring(ply:SteamID64() or "")
            sql_Query(string.format(
                "INSERT INTO ironmika_feedback (ts, author_nick, author_sid, author_rank, author_sid64, kind, text, published) VALUES (%d,%s,%s,%s,%s,%s,%s,0)",
                os_time(), sql_SQLStr(ply:Nick()), sql_SQLStr(ply:SteamID()), sql_SQLStr(rank), sql_SQLStr(sid64), sql_SQLStr("Предложение"), sql_SQLStr(msg)
            ))
            IronMika.Say(ply, "Твоё предложение отправлено Дедушке! Спасибо за идею для сервера.", false)
            for _, adm in ipairs(player_GetHumans()) do
                if IsValid(adm) and CanModerateSupport(adm) and adm ~= ply then
                    IronMika.Say(adm, string.format("НОВОЕ ПРЕДЛОЖЕНИЕ от %s (%s): %s", ply:Nick(), ply:SteamID(), msg), true)
                end
            end
            if CanModerateSupport(ply) then IronMika.OpenMenuForPlayer(ply, 7) end
            return
        end

        if act == "add_support" then
            local msg = string.sub(string.Trim(tostring(data.text or "")), 1, 500)
            if #msg < 3 then IronMika.Say(ply, "Опиши свой вопрос в поддержку (минимум 3 символа)!", true) return end
            local now = CurTime()
            ply._mikaSupportCD = ply._mikaSupportCD or 0
            if not IronMika.IsDedushka(ply) and ply._mikaSupportCD > now then
                IronMika.Say(ply, "Подожди немного перед следующим вопросом!", true) return
            end
            ply._mikaSupportCD = now + 15
            local rank = tostring(ply:GetUserGroup() or "user")
            local sid64 = tostring(ply:SteamID64() or "")
            sql_Query(string.format(
                "INSERT INTO ironmika_support (ts, author_nick, author_sid, author_rank, author_sid64, text, resolved) VALUES (%d,%s,%s,%s,%s,%s,0)",
                os_time(), sql_SQLStr(ply:Nick()), sql_SQLStr(ply:SteamID()), sql_SQLStr(rank), sql_SQLStr(sid64), sql_SQLStr(msg)
            ))
            IronMika.Say(ply, "Твой вопрос в поддержку записан! Дедушка или администрация скоро рассмотрят его.", false)
            for _, adm in ipairs(player_GetHumans()) do
                if IsValid(adm) and CanModerateSupport(adm) and adm ~= ply then
                    IronMika.Say(adm, string.format("ВОПРОС В ПОДДЕРЖКУ от %s (%s): %s", ply:Nick(), ply:SteamID(), msg), true)
                end
            end
            if CanModerateSupport(ply) then IronMika.OpenMenuForPlayer(ply, 7) end
            return
        end

        if act == "del_feedback" then
            if not CanModerateSupport(ply) then IronMika.Say(ply, "Нет прав на удаление записей поддержки!", true) return end
            local id = math_floor(tonumber(data.id) or 0)
            if id > 0 then
                sql_Query("DELETE FROM ironmika_feedback WHERE id = " .. id)
                IronMika.Say(ply, "Предложение #" .. id .. " удалено.", false)
                IronMika.OpenMenuForPlayer(ply, 7)
            end
            return
        end

        if act == "del_support" then
            if not CanModerateSupport(ply) then IronMika.Say(ply, "Нет прав на удаление записей поддержки!", true) return end
            local id = math_floor(tonumber(data.id) or 0)
            if id > 0 then
                sql_Query("DELETE FROM ironmika_support WHERE id = " .. id)
                IronMika.Say(ply, "Вопрос в поддержку #" .. id .. " удалён.", false)
                IronMika.OpenMenuForPlayer(ply, 7)
            end
            return
        end

        if act == "clear_support" then
            if not IronMika.IsDedushka(ply) then IronMika.Say(ply, "Очистить весь журнал поддержки может только Дедушка!", true) return end
            sql_Query("DELETE FROM ironmika_feedback")
            sql_Query("DELETE FROM ironmika_support")
            IronMika.Say(ply, "Весь журнал предложений и вопросов в поддержку полностью очищен!", false)
            IronMika.OpenMenuForPlayer(ply, 7)
            return
        end

        if act == "clear_logs" then
            if not IronMika.IsDedushka(ply) then IronMika.Say(ply, "Очистить все логи и жалобы может только Дедушка!", true) return end
            sql_Query("DELETE FROM ironmika_punish_logs")
            sql_Query("DELETE FROM ironmika_reports")
            sql_Query("DELETE FROM ironmika_warns")
            LoadAllIntoCache()
            IronMika.Say(ply, "Все логи наказаний, голосований, предупреждений и жалобы полностью очищены!", false)
            IronMika.OpenMenuForPlayer(ply, IronMika.SafeNum(data.retTab, 1, 7, 3))
            return
        end

        if act == "del_report" then
            if not IronMika.IsDedushka(ply) then IronMika.Say(ply, "Удалять жалобы может только Дедушка!", true) return end
            local id = math_floor(tonumber(data.id) or 0)
            if id > 0 then
                sql_Query("DELETE FROM ironmika_reports WHERE id = " .. id)
                LoadAllIntoCache()
                IronMika.Say(ply, "Жалоба #" .. id .. " удалена.", false)
                IronMika.OpenMenuForPlayer(ply, IronMika.SafeNum(data.retTab, 1, 7, 2))
            end
            return
        end

        if act == "thank_mika" then
            local now = CurTime()
            ply._mikaThankCD = ply._mikaThankCD or 0
            if ply._mikaThankCD > now then
                IronMika.Say(ply, "Спасибо большое! Мне очень приятно, но поблагодарить снова можно чуть позже.", false)
                return
            end
            ply._mikaThankCD = now + 60
            IronMika.Say(nil, ply:Nick() .. " поблагодарил Мику за помощь! Всегда рада стараться для игроков Дедушки!", false)
            return
        end

        -- ДЕЙСТВИЯ ДЕДУШКИ (СТРОГО superadmin / OwnerSteamIDs)
        if string.sub(act, 1, 4) == "ded_" then
            if not IronMika.IsDedushka(ply) then IronMika.Say(ply, "Доступ разрешен только Дедушке!", true) return end

            if act == "ded_save_config" and istable(data.cfg) then
                local c = data.cfg
                local bKeys = { "Enabled", "RoamEnabled", "AIEnabled", "AutoModEnabled", "AllowAutoKick", "TriggerFlood", "TriggerCaps", "TriggerBadWords", "TriggerSmartAC", "VoteEnabled", "VoteAllowOkayan", "VoteAllowKick", "AutoTaskEnabled", "AllowAutoOkayan" }
                for i = 1, #bKeys do if c[bKeys[i]] ~= nil then IronMika.Config[bKeys[i]] = tobool(c[bKeys[i]]) end end
                if isstring(c.ModelPath) and #c.ModelPath > 3 then IronMika.Config.ModelPath = string.Trim(c.ModelPath) end
                if isstring(c.BotName) and #c.BotName > 0 then IronMika.Config.BotName = string.sub(c.BotName, 1, 32) end
                if isstring(c.BotTag) then IronMika.Config.BotTag = string.sub(c.BotTag, 1, 40) end
                local wsChanged = false
                if isstring(c.WorkshopSkinID) then
                    local wid = string.match(c.WorkshopSkinID, "(%d+)") or ""
                    IronMika.Config.WorkshopSkinID = wid
                    wsChanged = true
                    if wid ~= "" then resource.AddWorkshop(wid) end
                end
                if isstring(c.AIModel) and #c.AIModel > 2 then IronMika.Config.AIModel = string.Trim(c.AIModel) end
                if isstring(c.AISystemPrompt) then IronMika.Config.AISystemPrompt = string.sub(c.AISystemPrompt, 1, 1200) end
                if isstring(c.BadWords) then IronMika.Config.BadWords = string.sub(c.BadWords, 1, 500) end
                if isstring(c.AutoTaskMessage) then IronMika.Config.AutoTaskMessage = string.sub(c.AutoTaskMessage, 1, 300) end
                if c.RoamRadius ~= nil then IronMika.Config.RoamRadius = IronMika.SafeNum(c.RoamRadius, 50, 800, 220) end
                if c.AICooldown ~= nil then IronMika.Config.AICooldown = IronMika.SafeNum(c.AICooldown, 2, 60, 8) end
                if c.SeverityMode ~= nil then IronMika.Config.SeverityMode = math_floor(IronMika.SafeNum(c.SeverityMode, 0, 2, 1)) end
            if c.WarnLimitKick ~= nil then IronMika.Config.WarnLimitKick = math_floor(IronMika.SafeNum(c.WarnLimitKick, 2, 15, 5)) end
                if c.VoteThresholdPct ~= nil then IronMika.Config.VoteThresholdPct = math_floor(IronMika.SafeNum(c.VoteThresholdPct, 50, 100, 90)) end
                if c.VoteMinPlayers ~= nil then IronMika.Config.VoteMinPlayers = math_floor(IronMika.SafeNum(c.VoteMinPlayers, 2, 32, 4)) end
                if c.VoteOkayanMinutes ~= nil then IronMika.Config.VoteOkayanMinutes = math_floor(IronMika.SafeNum(c.VoteOkayanMinutes, 5, 15, 5)) end
                if c.PropSpamLimit ~= nil then IronMika.Config.PropSpamLimit = math_floor(IronMika.SafeNum(c.PropSpamLimit, 4, 30, 9)) end
                if isstring(c.SupportAccessRanks) then IronMika.Config.SupportAccessRanks = string.sub(c.SupportAccessRanks, 1, 80) end
                if isstring(c.MikaTelegramURL) then IronMika.Config.MikaTelegramURL = string.sub(string.Trim(c.MikaTelegramURL), 1, 160) end
                if isstring(c.MikaAnnouncement) then IronMika.Config.MikaAnnouncement = string.sub(string.Trim(c.MikaAnnouncement), 1, 420) end
                if c.AutoTaskInterval ~= nil then IronMika.Config.AutoTaskInterval = math_floor(IronMika.SafeNum(c.AutoTaskInterval, 60, 3600, 420)) end

                -- Если Дедушка ввел новый API-ключ - сохраняем его в секретную таблицу (не отправляем клиентам!)
                if isstring(data.apiKey) and string.Trim(data.apiKey) ~= "" then
                    IronMika.SecretKey = string.Trim(data.apiKey)
                    sql_Query("REPLACE INTO ironmika_secrets (sec_key, sec_val) VALUES ('gemini_api_key', " .. sql_SQLStr(IronMika.SecretKey) .. ")")
                end

                SaveConfigToDB()
                if wsChanged then
                    BroadcastMikaWorkshopSkin(nil)
                end
                for _, mEnt in ipairs(ents.FindByClass("npc_ironclad_mika")) do
                    if IsValid(mEnt) then
                        if mEnt.ApplyModelAndAnim then
                            mEnt:ApplyModelAndAnim(IronMika.Config.ModelPath)
                        elseif util.IsValidModel(IronMika.Config.ModelPath) then
                            mEnt:SetModel(IronMika.Config.ModelPath)
                        end
                        mEnt:SetNWString("MikaName", IronMika.Config.BotName)
                        mEnt:SetNWString("MikaTag", IronMika.Config.BotTag)
                        IronMika.AvatarEnt = mEnt
                    end
                end
                IronMika.Say(ply, "Настройки Мики (скин, объявление, ИИ, Голосование, автопилот) сохранены в SQLite!", false)
                IronMika.OpenMenuForPlayer(ply, 4)
                return
            elseif act == "ded_spawn_here" then
                local map = string.lower(game.GetMap())
                local p, a = ply:GetPos(), Angle(0, ply:EyeAngles().y, 0)
                sql_Query(string.format("REPLACE INTO ironmika_spawns (map_name, pos, ang) VALUES (%s, '%.2f %.2f %.2f', '%.2f %.2f %.2f')",
                    sql_SQLStr(map), p.x, p.y, p.z, a.p, a.y, a.r))
                SpawnOrRespawnAvatar(p, a)
                IronMika.Say(ply, "Мика установлена на этой точке для карты " .. map .. "!", false)
                return
            elseif act == "ded_say_as_mika" then
                local msg = string.sub(string.Trim(tostring(data.msg or "")), 1, 350)
                if msg ~= "" then IronMika.Say(nil, msg, data.alert == true) end
                return
            elseif act == "ded_add_news" and istable(data.news) then
                local n = data.news
                local title = string.sub(string.Trim(tostring(n.title or "")), 1, 90)
                local body  = string.sub(string.Trim(tostring(n.body or "")), 1, 2000)
                if title == "" or body == "" then IronMika.Say(ply, "Заполни заголовок и текст новости!", true) return end
                local id = "news_" .. os_time() .. "_" .. math.random(100, 999)
                sql_Query(string.format("REPLACE INTO ironmika_news (id, badge, accent, title, body, ts) VALUES (%s,%s,%s,%s,%s,%d)",
                    sql_SQLStr(id), sql_SQLStr(n.badge or "ОБНОВЛЕНИЕ"), sql_SQLStr(n.accent or "cyan"),
                    sql_SQLStr(title), sql_SQLStr(body), os_time()))
                LoadAllIntoCache()
                IronMika.Say(nil, "Я обновила актуальную информацию о сервере: [" .. title .. "]! Открой !мика или подойди ко мне [E]!", false)
                IronMika.OpenMenuForPlayer(ply, 4)
                return
            elseif act == "ded_del_news" then
                local id = string.Trim(tostring(data.id or ""))
                if id ~= "" then
                    sql_Query("DELETE FROM ironmika_news WHERE id = " .. sql_SQLStr(id))
                    LoadAllIntoCache()
                    IronMika.OpenMenuForPlayer(ply, 4)
                end
                return
            elseif act == "ded_clear_reports" then
                sql_Query("DELETE FROM ironmika_reports")
                LoadAllIntoCache()
                IronMika.Say(ply, "Журнал жалоб очищен.", false)
                IronMika.OpenMenuForPlayer(ply, 4)
                return
            end
        end
    end)

end

-- ============================================================================
-- 4. КЛИЕНТСКАЯ ЧАСТЬ (CLIENT - WEB-HUB + IRONCLAD NEON UI + VOTE POPUP)
-- ============================================================================
if CLIENT then

    local surface_CreateFont       = surface.CreateFont
    local surface_SetDrawColor     = surface.SetDrawColor
    local surface_DrawRect         = surface.DrawRect
    local surface_SetMaterial      = surface.SetMaterial
    local surface_DrawTexturedRect = surface.DrawTexturedRect
    local surface_PlaySound        = surface.PlaySound
    local draw_RoundedBox          = draw.RoundedBox
    local draw_RoundedBoxEx        = draw.RoundedBoxEx
    local draw_SimpleText          = draw.SimpleText
    local math_Clamp               = math.Clamp
    local math_floor               = math.floor
    local math_max                 = math.max
    local math_ceil                = math.ceil
    local math_Approach            = math.Approach
    local CurTime                  = CurTime
    local FrameTime                = FrameTime
    local ScrW                     = ScrW
    local ScrH                     = ScrH

    local function CreateFont(name, size, weight)
        surface_CreateFont(name, { font = "Roboto", size = size, weight = weight or 600, extended = true, antialias = true })
    end

    CreateFont("IMika_Title",   24, 800)
    CreateFont("IMika_Section", 17, 700)
    CreateFont("IMika_Tab",     14, 700)
    CreateFont("IMika_Bold",    15, 700)
    CreateFont("IMika_Text",    15, 500)
    CreateFont("IMika_Small",   13, 500)
    CreateFont("IMika_3DTitle", 34, 900)
    CreateFont("IMika_3DSub",   20, 700)
    CreateFont("IMika_3DHint",  17, 600)

    local C = {
        bg          = Color(10, 12, 24, 248),
        bgHeader    = Color(17, 19, 36, 255),
        bgCard      = Color(20, 24, 44, 244),
        bgCardHover = Color(28, 34, 62, 252),
        bgInput     = Color(12, 15, 28, 255),
        bgTabBar    = Color(14, 17, 30, 255),
        border      = Color(58, 66, 112, 195),
        text        = Color(240, 244, 255, 255),
        textMuted   = Color(156, 170, 206, 255),
        white       = Color(255, 255, 255, 255),
        cyan        = Color(0, 215, 255, 255),
        cyanSoft    = Color(0, 215, 255, 38),
        green       = Color(40, 225, 130, 255),
        greenSoft   = Color(40, 225, 130, 38),
        gold        = Color(255, 196, 48, 255),
        purple      = Color(188, 102, 255, 255),
        purpleSoft  = Color(188, 102, 255, 42),
        crimson     = Color(255, 64, 96, 255),
    }

    local ACCENTS = { cyan = C.cyan, green = C.green, gold = C.gold, purple = C.purple, crimson = C.crimson }

    local ICO = {
        star    = Material("icon16/star.png", "smooth"),
        news    = Material("icon16/newspaper.png", "smooth"),
        shield  = Material("icon16/shield.png", "smooth"),
        alert   = Material("icon16/exclamation.png", "smooth"),
        log     = Material("icon16/page_white_text.png", "smooth"),
        cog     = Material("icon16/cog.png", "smooth"),
        accept  = Material("icon16/tick.png", "smooth"),
        cancel  = Material("icon16/cross.png", "smooth"),
        add     = Material("icon16/add.png", "smooth"),
        refresh = Material("icon16/arrow_refresh.png", "smooth"),
        chat    = Material("icon16/comments.png", "smooth"),
        user    = Material("icon16/user.png", "smooth"),
        fire    = Material("icon16/lightning.png", "smooth"),
        map     = Material("icon16/map.png", "smooth"),
    }

    local CL = {
        frame       = nil,
        votePanel   = nil,
        activeTab   = 1,
        lastF10     = 0,
        lastAIAns   = "Привет! Я Мика - твой AI-гид и страж сервера. Задай любой вопрос или выбери тему ниже!",
        aiAnsLabel  = nil,
    }

    local function SendAction(tbl)
        local json = util.TableToJSON(tbl or {})
        if not json then return end
        local comp = util.Compress(json)
        if not comp or #comp > 60000 then return end
        net.Start("IronMika_Action")
        net.WriteUInt(#comp, 16)
        net.WriteData(comp, #comp)
        net.SendToServer()
    end

    local function ReadCompressed()
        local len = net.ReadUInt(16)
        if not len or len <= 0 or len > 60000 then return nil end
        local raw = net.ReadData(len)
        if not raw then return nil end
        local json = util.Decompress(raw)
        if not json then return nil end
        return util.JSONToTable(json)
    end

    concommand.Add("ironclad_mika", function() SendAction({ act = "open", tab = 1 }) end)

    -- Хоткей F10 отключен: все меню открываются через единую клавишу F7 и !мика

    -- ------------------------------------------------------------------------
    -- 4.1. Zero-Overlap UI компоненты (стиль Web-Hub + Ironclad Neon)
    -- ------------------------------------------------------------------------
    local function DrawIcon(mat, x, y, sz)
        if not mat then return end
        surface_SetDrawColor(255, 255, 255, 255); surface_SetMaterial(mat); surface_DrawTexturedRect(x, y, sz, sz)
    end

    local function StyleScrollBar(scroll)
        local vbar = scroll:GetVBar()
        if not IsValid(vbar) then return end
        vbar:SetWide(8); vbar:SetHideButtons(true)
        vbar.Paint = function(_, w, h) draw_RoundedBox(4, 1, 0, w - 2, h, C.bgInput) end
        vbar.btnGrip.Paint = function(_, w, h) draw_RoundedBox(4, 1, 0, w - 2, h, C.border) end
    end

    local function CreateNeonButton(parent, label, accentCol, iconMat, onClick, fontName)
        local btn = vgui.Create("DButton", parent)
        btn:SetText(""); btn:SetCursor("hand")
        btn._icLabel = tostring(label or "")
        btn._icActive = false
        function btn:SetNeonLabel(newLbl, isActive)
            self._icLabel = tostring(newLbl or "")
            if isActive ~= nil then self._icActive = (isActive == true) end
            self:SetText("")
        end
        local accent = accentCol or C.purple; local fnt = fontName or "IMika_Bold"; local hoverAmt = 0
        btn.Paint = function(self, w, h)
            local hovered = self:IsHovered() and self:IsEnabled()
            hoverAmt = math_Approach(hoverAmt, hovered and 1 or 0, FrameTime() * 8)
            draw_RoundedBox(10, 0, 0, w, h, (hovered or self._icActive) and C.bgCardHover or C.bgCard)
            draw_RoundedBoxEx(10, 0, h - 3, w, 3, accent, false, false, true, true)
            if self._icActive then
                surface_SetDrawColor(accent.r, accent.g, accent.b, 220)
            elseif hoverAmt > 0.05 then
                surface_SetDrawColor(accent.r, accent.g, accent.b, math_floor(175 * hoverAmt))
            else
                surface_SetDrawColor(C.border.r, C.border.g, C.border.b, 145)
            end
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            local txt = self._icLabel or ""
            if iconMat then
                surface.SetFont(fnt); local tw = surface.GetTextSize(txt)
                local sx = math_floor((w - (16 + 6 + tw)) * 0.5)
                DrawIcon(iconMat, sx, math_floor((h - 16) * 0.5) - 1, 16)
                draw_SimpleText(txt, fnt, sx + 22, h * 0.5 - 1, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            else
                draw_SimpleText(txt, fnt, w * 0.5, h * 0.5 - 1, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        btn.DoClick = function() surface_PlaySound("UI/buttonclick.wav"); if onClick then onClick(btn) end end
        return btn
    end

    local function CreateFlexRow(parent, height, gap)
        local row = vgui.Create("DPanel", parent)
        row:Dock(TOP); row:SetTall(height); row:DockMargin(0, 0, 0, 8); row.Paint = function() end
        row._items = {}; row._gap = gap or 8
        function row:AddItem(pnl, weight)
            pnl:SetParent(self); self._items[#self._items + 1] = { pnl = pnl, w = weight or 1 }; self:InvalidateLayout(true); return pnl
        end
        row.PerformLayout = function(self, w, h)
            local n = #self._items; if n == 0 then return end
            local tw = 0; for i = 1, n do tw = tw + self._items[i].w end
            local availW = w - self._gap * (n - 1); local x = 0
            for i = 1, n do
                local it = self._items[i]
                local iw = (i == n) and (w - x) or math_floor(availW * (it.w / tw))
                if IsValid(it.pnl) then it.pnl:SetPos(x, 0); it.pnl:SetSize(iw, h) end
                x = x + iw + self._gap
            end
        end
        return row
    end

    local function CreateNeonCard(parent, title, accentCol, iconMat, tall)
        local card = vgui.Create("DPanel", parent)
        card:Dock(TOP); if tall then card:SetTall(tall) end
        card:DockMargin(0, 0, 0, 10); card:DockPadding(14, 42, 14, 12)
        local accent = accentCol or C.purple
        card.Paint = function(_, w, h)
            draw_RoundedBox(11, 0, 0, w, h, C.bgCard)
            draw_RoundedBoxEx(11, 0, 0, w, 34, C.bgHeader, true, true, false, false)
            surface_SetDrawColor(accent.r, accent.g, accent.b, 230); surface_DrawRect(0, 32, w, 2)
            local tx = 14; if iconMat then DrawIcon(iconMat, 12, 9, 16); tx = 34 end
            draw_SimpleText(title, "IMika_Section", tx, 17, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        return card
    end

    local function CreateNeonInput(parent, label, initVal, isNumeric)
        local wrap = vgui.Create("DPanel", parent)
        wrap:Dock(TOP); wrap:SetTall(54); wrap:DockMargin(0, 0, 0, 6)
        wrap.Paint = function() draw_SimpleText(label, "IMika_Small", 2, 0, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
        local entry = vgui.Create("DTextEntry", wrap)
        entry:SetPos(0, 20); entry:SetTall(32); entry:SetFont("IMika_Text")
        entry:SetText(tostring(initVal or "")); entry:SetNumeric(isNumeric == true)
        entry:SetTextColor(C.text); entry:SetCursorColor(C.purple)
        entry.Paint = function(self, w, h)
            draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
            surface_SetDrawColor(self:HasFocus() and C.purple or C.border); surface.DrawOutlinedRect(0, 0, w, h, 1)
            self:DrawTextEntryText(C.text, C.purpleSoft, C.purple)
        end
        wrap.PerformLayout = function(_, w) entry:SetWide(w) end
        return wrap, entry
    end

    local function CreateNeonToggle(parent, label, initVal, onChange)
        local pnl = vgui.Create("DButton", parent)
        pnl:SetText(""); pnl:SetCursor("hand"); pnl._val = (initVal == true)
        pnl.Paint = function(self, w, h)
            draw_RoundedBox(8, 0, 0, w, h, self:IsHovered() and C.bgCardHover or C.bgInput)
            draw_SimpleText(label, "IMika_Small", 10, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local sw, sh = 42, 20; local sx, sy = w - sw - 8, math_floor((h - sh) * 0.5)
            draw_RoundedBox(10, sx, sy, sw, sh, self._val and C.greenSoft or C.bgCard)
            surface_SetDrawColor(self._val and C.green or C.border); surface.DrawOutlinedRect(sx, sy, sw, sh, 1)
            draw_RoundedBox(7, self._val and (sx + sw - 16) or (sx + 3), sy + 3, 14, 14, self._val and C.green or C.textMuted)
        end
        pnl.DoClick = function(self) self._val = not self._val; surface_PlaySound("UI/buttonclick.wav"); if onChange then onChange(self._val) end end
        return pnl
    end

    -- ------------------------------------------------------------------------
    -- 4.2. Вкладка 1: АКТУАЛЬНОЕ О СЕРВЕРЕ + ЖИВОЙ ИИ-ЧАТ С МИКОЙ
    -- ------------------------------------------------------------------------
    local function BuildTabHub(scroll, st)
        -- Задать вопрос Мике и Частые Вопросы (без двойного скролла, с просторным полем ответа!)
        local aiCard = CreateNeonCard(scroll, "СПРОСИТЬ МИКУ (АДМИНИСТРАТОР СЕРВЕРА)  -  " .. (st.hasApiKey and "GEMINI AI ONLINE" or "ПОМОЩНИК СЕРВЕРА"), C.purple, ICO.chat, 266)
        aiCard:DockMargin(0, 0, 6, 8)

        local ansBox = vgui.Create("DPanel", aiCard)
        ansBox:Dock(TOP); ansBox:SetTall(112); ansBox:DockMargin(0, 0, 0, 8); ansBox:DockPadding(12, 8, 12, 8)
        ansBox.Paint = function(_, w, h)
            draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
            surface_SetDrawColor(C.purple.r, C.purple.g, C.purple.b, 140); surface.DrawOutlinedRect(0, 0, w, h, 1)
        end
        local ansScroll = vgui.Create("DScrollPanel", ansBox)
        ansScroll:Dock(FILL); StyleScrollBar(ansScroll)
        local ansLbl = vgui.Create("DLabel", ansScroll)
        ansLbl:Dock(TOP); ansLbl:SetWrap(true); ansLbl:SetAutoStretchVertical(true)
        ansLbl:SetFont("IMika_Text"); ansLbl:SetTextColor(C.text)
        ansLbl:SetText(CL.lastAIAns)
        CL.aiAnsLabel = ansLbl

        local askRow = CreateFlexRow(aiCard, 36, 8)
        local qIn = vgui.Create("DTextEntry", askRow)
        qIn:SetFont("IMika_Text"); qIn:SetPlaceholderText("Напиши вопрос Мике (или пиши в чат: Мика, ...)")
        qIn:SetTextColor(C.text); qIn:SetCursorColor(C.purple)
        qIn.Paint = function(self, w, h) draw_RoundedBox(8, 0, 0, w, h, C.bgInput); surface_SetDrawColor(self:HasFocus() and C.purple or C.border); surface.DrawOutlinedRect(0, 0, w, h, 1); self:DrawTextEntryText(C.text, C.purpleSoft, C.purple) end
        askRow:AddItem(qIn, 2.2)
        askRow:AddItem(CreateNeonButton(askRow, "СПРОСИТЬ", C.purple, ICO.fire, function()
            local q = string.Trim(qIn:GetValue() or "")
            if q ~= "" then
                ansLbl:SetText("Мика думает над ответом...")
                SendAction({ act = "ask_ai", question = q })
                qIn:SetText("")
            end
        end, "IMika_Small"), 0.85)

        local function FindFAQAnswer(substr)
            for i = 1, #IronMika.QuickFAQ do
                local fq = IronMika.QuickFAQ[i]
                if fq and string.find(fq.q or "", substr, 1, true) then return fq.a or "" end
            end
            return ""
        end
        local shortQuick = {
            { lbl = "Заработок",    ans = FindFAQAnswer("Все способы") },
            { lbl = "Манипринтеры", ans = FindFAQAnswer("Манипринтеры") },
            { lbl = "Рыбалка",      ans = FindFAQAnswer("Рыбалка") },
            { lbl = "DedShop [F3]", ans = FindFAQAnswer("DedShop") },
            { lbl = "Кланы",        ans = FindFAQAnswer("Кланы") },
        }
        local faqRow = CreateFlexRow(aiCard, 38, 8)
        for i = 1, #shortQuick do
            local sq = shortQuick[i]
            faqRow:AddItem(CreateNeonButton(faqRow, sq.lbl, C.cyan, nil, function()
                CL.lastAIAns = sq.ans
                if IsValid(ansLbl) then
                    ansLbl:SetText(sq.ans)
                    ansLbl:InvalidateLayout(true)
                    ansLbl:SizeToContentsY()
                end
            end, "IMika_Small"), 1)
        end

        -- Актуальные новости сервера (плотные аккуратные карточки без пустот)
        local news = st.news or {}
        for i = 1, #news do
            local n = news[i]
            local col = ACCENTS[n.accent] or C.cyan
            local dateStr = os.date("%d.%m.%Y %H:%M", tonumber(n.ts) or 0)
            local card = CreateNeonCard(scroll, string.format("[%s] %s  (%s)", tostring(n.badge or "НОВОСТЬ"), tostring(n.title or ""), dateStr), col, ICO.news)
            card:DockMargin(0, 0, 6, 6)

            local lbl = vgui.Create("DLabel", card)
            lbl:Dock(TOP); lbl:SetWrap(true); lbl:SetAutoStretchVertical(true)
            lbl:SetFont("IMika_Text"); lbl:SetTextColor(C.text); lbl:SetText(tostring(n.body or ""))
            timer.Simple(0.05, function()
                if IsValid(lbl) and IsValid(card) then
                    local cw = math_max(320, card:GetWide() - 28)
                    lbl:SetWide(cw); lbl:InvalidateLayout(true); lbl:SizeToContentsY()
                    card:SetTall(math_max(74, lbl:GetTall() + 50))
                end
            end)
        end
    end

    -- ------------------------------------------------------------------------
    -- 4.3. Вкладка 2: ЖАЛОБЫ И ГОЛОСОВАНИЕ (90% ПОРОГ)
    -- ------------------------------------------------------------------------
    local function BuildTabCourt(container, st)
        local scroll = vgui.Create("DScrollPanel", container)
        scroll:Dock(FILL); StyleScrollBar(scroll)

        local cfg = st.config or IronMika.DefaultConfig
        local card = CreateNeonCard(scroll, "ЖАЛОБЫ И ГОЛОСОВАНИЕ (ПОРОГ: " .. tostring(cfg.VoteThresholdPct or 65) .. "% СЕРВЕРА)", C.crimson, ICO.alert, 286)
        card:DockMargin(0, 0, 6, 10)

        local hint = vgui.Create("DLabel", card)
        hint:Dock(TOP); hint:SetTall(42); hint:SetWrap(true); hint:DockMargin(0, 0, 0, 8)
        hint:SetFont("IMika_Text"); hint:SetTextColor(C.textMuted)
        hint:SetText(string.format("Выбери нарушителя и причину. Жалоба сразу придет Дедушке и Админам. Если на сервере от %d чел. - можно запустить голосование на Кик или Окаяние (%d%% голосов ЗА). Все голоса записываются поименно!",
            cfg.VoteMinPlayers or 3, cfg.VoteThresholdPct or 65))

        local selSID, selNick = "", ""
        local pBox = vgui.Create("DComboBox", card)
        pBox:Dock(TOP); pBox:SetTall(36); pBox:DockMargin(0, 0, 0, 10)
        pBox:SetFont("IMika_Bold"); pBox:SetTextColor(C.text); pBox:SetSortItems(false)
        pBox:SetValue("Выбери игрока онлайн...")
        for i = 1, #(st.players or {}) do
            local p = st.players[i]
            if p.sid ~= st.mySID and not p.isAdmin then
                pBox:AddChoice(p.nick .. " (" .. p.sid .. ")", p, false)
            end
        end
        pBox.OnSelect = function(_, _, _, p) if istable(p) then selSID = p.sid; selNick = p.nick end end
        pBox.Paint = function(_, w, h) draw_RoundedBox(8, 0, 0, w, h, C.bgInput); surface_SetDrawColor(C.crimson); surface.DrawOutlinedRect(0, 0, w, h, 1) end

        local _, eReason = CreateNeonInput(card, "Причина жалобы или голосования (подробно):", "", false)

        local btnRow = CreateFlexRow(card, 42, 8)
        btnRow:AddItem(CreateNeonButton(btnRow, "ОФОРМИТЬ ЖАЛОБУ", C.cyan, ICO.alert, function()
            if selSID == "" then return end
            SendAction({ act = "submit_report", targetSID = selSID, targetNick = selNick, reason = eReason:GetValue() })
        end, "IMika_Small"), 1.1)
        btnRow:AddItem(CreateNeonButton(btnRow, "КИК (" .. (cfg.VoteThresholdPct or 65) .. "%)", C.gold, ICO.fire, function()
            if selSID == "" then return end
            SendAction({ act = "start_vote", targetSID = selSID, voteType = "kick", reason = eReason:GetValue() })
            if IsValid(CL.frame) then CL.frame:Close() end
        end, "IMika_Small"), 1)
        btnRow:AddItem(CreateNeonButton(btnRow, "ОКАЯНИЕ " .. tostring(cfg.VoteOkayanMinutes or 5) .. "м (" .. (cfg.VoteThresholdPct or 65) .. "%)", C.purple, ICO.star, function()
            if selSID == "" then return end
            SendAction({ act = "start_vote", targetSID = selSID, voteType = "okayan", reason = eReason:GetValue() })
            if IsValid(CL.frame) then CL.frame:Close() end
        end, "IMika_Small"), 1.1)

        -- Блок просмотра жалоб и итогов голосований для Администрации (SuperAdmin, GA, Admin, Operator)
        if st.isDedushka or st.isAdmin then
            local reps = st.reports or {}
            local repHdr = CreateNeonCard(scroll, "ВХОДЯЩИЕ ЖАЛОБЫ ИГРОКОВ (" .. #reps .. ") — ДОСТУП: SUPERADMIN / GA / ADMIN / OPERATOR", C.gold, ICO.alert, 72)
            repHdr:DockMargin(0, 4, 6, 8)
            local repHint = vgui.Create("DLabel", repHdr)
            repHint:Dock(TOP); repHint:SetTall(22); repHint:SetFont("IMika_Small"); repHint:SetTextColor(C.textMuted)
            repHint:SetText(#reps > 0 and "Свежие жалобы игроков. Нажми на SteamID, чтобы скопировать." or "Входящих жалоб сейчас нет — на сервере порядок.")

            if st.isDedushka and #reps > 0 then
                local clrRep = CreateNeonButton(scroll, "ОЧИСТИТЬ ВСЕ ЖАЛОБЫ", C.crimson, ICO.cancel, function()
                    SendAction({ act = "clear_logs", retTab = 2 })
                end, "IMika_Small")
                clrRep:Dock(TOP); clrRep:SetTall(34); clrRep:DockMargin(0, 0, 6, 8)
            end

            for i = 1, #reps do
                local rp = reps[i]
                local dt = os.date("%d.%m.%Y %H:%M", tonumber(rp.ts) or 0)
                local rCard = CreateNeonCard(scroll, string.format("ЖАЛОБА #%d  |  %s", tonumber(rp.id) or i, dt), C.crimson, ICO.alert, st.isDedushka and 126 or 96)
                rCard:DockMargin(0, 0, 6, 8)

                local rFrom = vgui.Create("DLabel", rCard)
                rFrom:Dock(TOP); rFrom:SetTall(20); rFrom:SetFont("IMika_Small"); rFrom:SetTextColor(C.cyan)
                rFrom:SetText(string.format("От: %s (%s)   ->   На: %s (%s)", tostring(rp.from_nick or "?"), tostring(rp.from_sid or "?"), tostring(rp.target_nick or "?"), tostring(rp.target_sid or "?")))

                local rBody = vgui.Create("DLabel", rCard)
                rBody:Dock(TOP); rBody:SetTall(28); rBody:SetWrap(true); rBody:SetFont("IMika_Text"); rBody:SetTextColor(C.text)
                rBody:SetText("Причина: " .. tostring(rp.reason or ""))

                if st.isDedushka then
                    local rAct = CreateFlexRow(rCard, 28, 8)
                    rAct:AddItem(CreateNeonButton(rAct, "КОПИРОВАТЬ STEAMID НАРУШИТЕЛЯ", C.cyan, nil, function()
                        SetClipboardText(tostring(rp.target_sid or ""))
                        if Ironclad and Ironclad.UI then Ironclad.UI.Notify("SteamID скопирован: " .. tostring(rp.target_sid or ""), "info", 3) end
                    end, "IMika_Small"), 1.6)
                    rAct:AddItem(CreateNeonButton(rAct, "УДАЛИТЬ", C.crimson, ICO.cancel, function()
                        SendAction({ act = "del_report", id = rp.id, retTab = 2 })
                    end, "IMika_Small"), 0.7)
                end
            end

            local logs = st.logs or {}
            local voteLogs = {}
            for i = 1, #logs do
                local r = logs[i]
                if r and (r.action_type == "VOTE_OKAYAN" or r.action_type == "VOTE_KICK" or r.action_type == "VOTE_BAN" or r.action_type == "AUTO_OKAYAN") then
                    voteLogs[#voteLogs + 1] = r
                end
            end

            local vHdr = CreateNeonCard(scroll, "ИТОГИ ГОЛОСОВАНИЙ И АВТО-ОКАЯНИЙ (" .. #voteLogs .. ")", C.purple, ICO.log, 72)
            vHdr:DockMargin(0, 8, 6, 8)
            local vHint = vgui.Create("DLabel", vHdr)
            vHint:Dock(TOP); vHint:SetTall(22); vHint:SetFont("IMika_Small"); vHint:SetTextColor(C.textMuted)
            vHint:SetText(#voteLogs > 0 and "Последние решения голосований и автоматических наказаний Мики." or "Голосований и авто-окаяний пока не зафиксировано.")

            for i = 1, math.min(#voteLogs, 15) do
                local r = voteLogs[i]
                local col = (r.action_type == "VOTE_KICK" and C.gold) or ((r.action_type == "VOTE_OKAYAN" or r.action_type == "AUTO_OKAYAN") and C.purple) or C.cyan
                local dt = os.date("%d.%m.%Y %H:%M", tonumber(r.ts) or 0)
                local hasVoters = (r.voters_yes and r.voters_yes ~= "") or (r.voters_no and r.voters_no ~= "")
                local vCard = CreateNeonCard(scroll, string.format("[%s] %s (%s)  -  %s", tostring(r.action_type), tostring(r.target_nick), tostring(r.target_sid), dt), col, ICO.log, hasVoters and 136 or 92)
                vCard:DockMargin(0, 0, 6, 8)

                local vInfo = vgui.Create("DLabel", vCard)
                vInfo:Dock(TOP); vInfo:SetTall(32); vInfo:SetWrap(true); vInfo:SetFont("IMika_Bold"); vInfo:SetTextColor(C.text)
                local durTxt = (tonumber(r.duration_min) or 0) > 0 and (" | Срок: " .. r.duration_min .. " мин") or ""
                vInfo:SetText("Причина: " .. tostring(r.reason) .. durTxt .. "  |  Инициатор: " .. tostring(r.initiator))

                if hasVoters then
                    local vLbl = vgui.Create("DLabel", vCard)
                    vLbl:Dock(TOP); vLbl:SetTall(42); vLbl:SetWrap(true); vLbl:SetFont("IMika_Small"); vLbl:SetTextColor(C.textMuted)
                    vLbl:SetText(string.format("Итог: %d%% ЗА  |  ЗА: %s  |  ПРОТИВ: %s",
                        tonumber(r.vote_pct) or 0, r.voters_yes ~= "" and r.voters_yes or "-", r.voters_no ~= "" and r.voters_no or "-"))
                end
            end
        end
        end


    -- ------------------------------------------------------------------------
    -- 4.6. Главное Неоновое Окно Мики (Web-Hub + Ironclad Neon)
    -- ------------------------------------------------------------------------
    -- ------------------------------------------------------------------------
    -- 4.4. Вкладка 3 (АДМИНЫ И ДЕДУШКА): ЖУРНАЛ НАКАЗАНИЙ И ГОЛОСОВАНИЙ
    -- ------------------------------------------------------------------------
    local function BuildTabLogs(container, st)
        local scroll = vgui.Create("DScrollPanel", container)
        scroll:Dock(FILL); StyleScrollBar(scroll)

        if st.isDedushka then
            local clrAll = CreateNeonButton(scroll, "ОЧИСТИТЬ ВСЕ ЛОГИ И ЖАЛОБЫ", C.crimson, ICO.cancel, function()
                SendAction({ act = "clear_logs" })
            end, "IMika_Small")
            clrAll:Dock(TOP); clrAll:SetTall(36); clrAll:DockMargin(0, 0, 6, 10)
        end

        local logs = st.logs or {}
        local reps = st.reports or {}
        if #logs == 0 and #reps == 0 then
            local empty = CreateNeonCard(scroll, "ЖУРНАЛ НАКАЗАНИЙ, ГОЛОСОВАНИЙ И ЖАЛОБ ПУСТ", C.green, ICO.log, 100)
            local l = vgui.Create("DLabel", empty); l:Dock(FILL); l:SetFont("IMika_Text"); l:SetTextColor(C.textMuted)
            l:SetText("Пока на сервере царит полный порядок - ни одного наказания, жалобы или голосования не зафиксировано.")
            return
        end

        if #reps > 0 then
            for i = 1, #reps do
                local rp = reps[i]
                local dt = os.date("%d.%m.%Y %H:%M", tonumber(rp.ts) or 0)
                local rc = CreateNeonCard(scroll, string.format("[ЖАЛОБА #%d] %s (%s) -> %s (%s)  -  %s", tonumber(rp.id) or i, tostring(rp.from_nick), tostring(rp.from_sid), tostring(rp.target_nick), tostring(rp.target_sid), dt), C.crimson, ICO.alert, 90)
                rc:DockMargin(0, 0, 6, 8)
                local rl = vgui.Create("DLabel", rc)
                rl:Dock(TOP); rl:SetTall(34); rl:SetWrap(true); rl:SetFont("IMika_Bold"); rl:SetTextColor(C.text)
                rl:SetText("Причина: " .. tostring(rp.reason or ""))
            end
        end

        for i = 1, #logs do
            local r = logs[i]
            local col = (r.action_type == "VOTE_KICK" and C.gold) or (r.action_type == "VOTE_OKAYAN" and C.purple) or C.cyan
            local dt = os.date("%d.%m.%Y %H:%M", tonumber(r.ts) or 0)
            local hasVoters = (r.voters_yes and r.voters_yes ~= "") or (r.voters_no and r.voters_no ~= "")

            local card = CreateNeonCard(scroll, string.format("[%s] %s (%s)  -  %s", tostring(r.action_type), tostring(r.target_nick), tostring(r.target_sid), dt), col, ICO.log, hasVoters and 142 or 96)
            card:DockMargin(0, 0, 6, 8)

            local info = vgui.Create("DLabel", card)
            info:Dock(TOP); info:SetTall(36); info:SetWrap(true); info:SetFont("IMika_Bold"); info:SetTextColor(C.text)
            local durTxt = (tonumber(r.duration_min) or 0) > 0 and (" | Срок: " .. r.duration_min .. " мин") or ""
            info:SetText("Причина: " .. tostring(r.reason) .. durTxt .. "  |  Инициатор: " .. tostring(r.initiator))

            if hasVoters then
                local vLbl = vgui.Create("DLabel", card)
                vLbl:Dock(TOP); vLbl:SetTall(44); vLbl:SetWrap(true); vLbl:SetFont("IMika_Small"); vLbl:SetTextColor(C.textMuted)
                vLbl:SetText(string.format("Итог: %d%% ЗА  |  Голосовали ЗА: %s  |  ПРОТИВ: %s",
                    tonumber(r.vote_pct) or 0, r.voters_yes ~= "" and r.voters_yes or "-", r.voters_no ~= "" and r.voters_no or "-"))
            end
        end
    end

    -- ------------------------------------------------------------------------
    -- 4.5. Вкладка 4 (ТОЛЬКО ДЕДУШКА): ПАНЕЛЬ УПРАВЛЕНИЯ МИКОЙ
    -- ------------------------------------------------------------------------
    local function BuildTabDedushka(container, st)
        local scroll = vgui.Create("DScrollPanel", container)
        scroll:Dock(FILL); StyleScrollBar(scroll)

        local cfg = table.Copy(st.config or IronMika.DefaultConfig)

        -- Блок 1: Голос от лица Мики + Установка 3D-аватара на карте
        local voiceCard = CreateNeonCard(scroll, "1. ГОЛОС ОТ ЛИЦА МИКИ И УСТАНОВКА НА КАРТЕ (" .. tostring(st.mapName) .. ")", C.purple, ICO.fire, 146)
        voiceCard:DockMargin(0, 0, 6, 10)
        local _, eSay = CreateNeonInput(voiceCard, "Написать в глобальный чат от лица Мики:", "", false)
        local vRow = CreateFlexRow(voiceCard, 36, 8)
        vRow:AddItem(CreateNeonButton(vRow, "СКАЗАТЬ ОТ ЛИЦА МИКИ", C.purple, ICO.chat, function() SendAction({ act = "ded_say_as_mika", msg = eSay:GetValue(), alert = false }); eSay:SetText("") end, "IMika_Small"), 1.3)
        vRow:AddItem(CreateNeonButton(vRow, "ПОСТАВИТЬ МИКУ ЗДЕСЬ", C.green, ICO.map, function() SendAction({ act = "ded_spawn_here" }) end, "IMika_Small"), 1.1)

        -- Блок 2: Конструктор Новостей Мики
        local news = st.news or {}
        local newsCard = CreateNeonCard(scroll, "2. ВИТРИНА НОВОСТЕЙ МИКИ (ПУБЛИКАЦИЯ И УДАЛЕНИЕ)", C.cyan, ICO.news, 310 + #news * 38)
        newsCard:DockMargin(0, 0, 6, 10)

        local nBadge, nAccent = "НОВОСТЬ", "cyan"
        local _, eNT = CreateNeonInput(newsCard, "Заголовок новости (конкурс, ивент, важное):", "", false)

        local bLbl = vgui.Create("DLabel", newsCard); bLbl:Dock(TOP); bLbl:SetTall(18); bLbl:SetFont("IMika_Small"); bLbl:SetTextColor(C.textMuted); bLbl:SetText("Текст новости:")
        local eNB = vgui.Create("DTextEntry", newsCard)
        eNB:Dock(TOP); eNB:SetTall(110); eNB:DockMargin(0, 2, 0, 8); eNB:SetMultiline(true); eNB:SetFont("IMika_Text"); eNB:SetTextColor(C.text); eNB:SetCursorColor(C.cyan)
        eNB.Paint = function(self, w, h) draw_RoundedBox(8, 0, 0, w, h, C.bgInput); surface_SetDrawColor(self:HasFocus() and C.cyan or C.border); surface.DrawOutlinedRect(0, 0, w, h, 1); self:DrawTextEntryText(C.text, C.cyanSoft, C.cyan) end

        local pubBtn = CreateNeonButton(newsCard, "ОПУБЛИКОВАТЬ НОВОСТЬ НА ДОСКУ МИКИ", C.green, ICO.accept, function()
            SendAction({ act = "ded_add_news", news = { badge = nBadge, accent = nAccent, title = eNT:GetValue(), body = eNB:GetValue() } })
        end)
        pubBtn:Dock(TOP); pubBtn:SetTall(38); pubBtn:DockMargin(0, 0, 0, 10)

        for i = 1, #news do
            local n = news[i]
            local nr = CreateFlexRow(newsCard, 30, 8)
            local nl = vgui.Create("DPanel", nr)
            nl.Paint = function(_, w, h) draw_RoundedBox(8, 0, 0, w, h, C.bgInput); draw_SimpleText("[" .. tostring(n.badge) .. "] " .. tostring(n.title), "IMika_Small", 10, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
            nr:AddItem(nl, 2.5)
            nr:AddItem(CreateNeonButton(nr, "УДАЛИТЬ", C.crimson, ICO.cancel, function() SendAction({ act = "ded_del_news", id = n.id }) end, "IMika_Small"), 0.7)
        end

        -- Блок 3: ГИБКОЕ АДМИНИСТРИРОВАНИЕ И ЗАЩИТА ОТ ЛОЖНЫХ НАКАЗАНИЙ (V159)
        local admCard = CreateNeonCard(scroll, "3. ГИБКОЕ АДМИНИСТРИРОВАНИЕ МИКИ (РЕЖИМЫ, ТРИГГЕРЫ, НАРОДНЫЙ СУД)", C.crimson, ICO.shield, 390)
        admCard:DockMargin(0, 0, 6, 10)

        local curSev = math.floor(tonumber(cfg.SeverityMode) or 1)
        local sevLbl = vgui.Create("DLabel", admCard)
        sevLbl:Dock(TOP); sevLbl:SetTall(18); sevLbl:SetFont("IMika_Small"); sevLbl:SetTextColor(C.textMuted)
        sevLbl:SetText("Режим строгости Мики (выбери нужный уровень полномочий):")

        local sevRow = CreateFlexRow(admCard, 34, 8)
        local sevBtns = {}
        local sevSpecs = {
            { mode = 0, label = "0: ТОЛЬКО ОБЩЕНИЕ", col = C.cyan },
            { mode = 1, label = "1: ТОЛЬКО ВАРНЫ (БЕЗОПАСНО)", col = C.green },
            { mode = 2, label = "2: СТРОГИЙ (АВТО-НАКАЗАНИЯ)", col = C.crimson },
        }
        local function UpdateSevLabels()
            for idx = 1, #sevSpecs do
                local sp = sevSpecs[idx]
                local b = sevBtns[idx]
                if IsValid(b) then
                    b:SetNeonLabel((curSev == sp.mode and "[АКТИВЕН] " or "") .. sp.label, curSev == sp.mode)
                end
            end
        end
        for idx = 1, #sevSpecs do
            local sp = sevSpecs[idx]
            local b = CreateNeonButton(sevRow, sp.label, sp.col, ICO.shield, function()
                curSev = sp.mode
                cfg.SeverityMode = sp.mode
                UpdateSevLabels()
            end, "IMika_Small")
            sevBtns[idx] = b
            sevRow:AddItem(b, 1)
        end
        UpdateSevLabels()

        local at1 = CreateFlexRow(admCard, 32, 8)
        at1:AddItem(CreateNeonToggle(at1, "Авто-мод чата", cfg.AutoModEnabled == true, function(v) cfg.AutoModEnabled = v end), 1)
        at1:AddItem(CreateNeonToggle(at1, "Авто-Окаяние (60с)", cfg.AllowAutoOkayan == true, function(v) cfg.AllowAutoOkayan = v end), 1)
        at1:AddItem(CreateNeonToggle(at1, "Авто-Кик за варны", cfg.AllowAutoKick == true, function(v) cfg.AllowAutoKick = v end), 1)

        local at2 = CreateFlexRow(admCard, 32, 8)
        at2:AddItem(CreateNeonToggle(at2, "Анти-Флуд чата", cfg.TriggerFlood ~= false, function(v) cfg.TriggerFlood = v end), 1)
        at2:AddItem(CreateNeonToggle(at2, "Анти-КАПС чата", cfg.TriggerCaps == true, function(v) cfg.TriggerCaps = v end), 1)
        at2:AddItem(CreateNeonToggle(at2, "Фильтр слов/рекламы", cfg.TriggerBadWords ~= false, function(v) cfg.TriggerBadWords = v end), 1)
        at2:AddItem(CreateNeonToggle(at2, "Варн от SmartAC", cfg.TriggerSmartAC ~= false, function(v) cfg.TriggerSmartAC = v end), 1)

        local at3 = CreateFlexRow(admCard, 32, 8)
        at3:AddItem(CreateNeonToggle(at3, "Народный Суд ВКЛ", cfg.VoteEnabled ~= false, function(v) cfg.VoteEnabled = v end), 1)
        at3:AddItem(CreateNeonToggle(at3, "Суд: Окаяние", cfg.VoteAllowOkayan ~= false, function(v) cfg.VoteAllowOkayan = v end), 1)
        at3:AddItem(CreateNeonToggle(at3, "Суд: Кик", cfg.VoteAllowKick ~= false, function(v) cfg.VoteAllowKick = v end), 1)

        local ir3 = CreateFlexRow(admCard, 54, 8)
        local wVP, eVP = CreateNeonInput(ir3, "Порог голосов (%):", cfg.VoteThresholdPct or 75, true)
        local wVM, eVM = CreateNeonInput(ir3, "Мин. игроков:", cfg.VoteMinPlayers or 4, true)
        local wVO, eVO = CreateNeonInput(ir3, "Окаяние (5-15м):", cfg.VoteOkayanMinutes or 5, true)
        ir3:AddItem(wVP, 1); ir3:AddItem(wVM, 1); ir3:AddItem(wVO, 1)

        local ir4 = CreateFlexRow(admCard, 54, 8)
        local wWL, eWL = CreateNeonInput(ir4, "Лимит варнов:", cfg.WarnLimitKick or 5, true)
        local wCD, eCD = CreateNeonInput(ir4, "КД ответов ИИ (с):", cfg.AICooldown or 6, true)
        local wRR, eRR = CreateNeonInput(ir4, "Радиус прогулки:", cfg.RoamRadius or 220, true)
        local wAI, eAI = CreateNeonInput(ir4, "Анонс (сек):", cfg.AutoTaskInterval or 420, true)
        ir4:AddItem(wWL, 1); ir4:AddItem(wCD, 1); ir4:AddItem(wRR, 1); ir4:AddItem(wAI, 1)

        -- Блок 4: Настройки Скина, Gemini API (Мозг) и Автопилота
        local cfgCard = CreateNeonCard(scroll, "4. ВНЕШНОСТЬ, GEMINI AI (МОЗГ МИКИ) И АВТОПИЛОТ (SQLITE)", C.gold, ICO.cog, 520)
        cfgCard:DockMargin(0, 0, 6, 10)

        local t1 = CreateFlexRow(cfgCard, 32, 8)
        t1:AddItem(CreateNeonToggle(t1, "Мика ВКЛ", cfg.Enabled ~= false, function(v) cfg.Enabled = v end), 1)
        t1:AddItem(CreateNeonToggle(t1, "Прогулка по карте", cfg.RoamEnabled ~= false, function(v) cfg.RoamEnabled = v end), 1)
        t1:AddItem(CreateNeonToggle(t1, "Gemini ИИ ВКЛ", cfg.AIEnabled ~= false, function(v) cfg.AIEnabled = v end), 1)
        t1:AddItem(CreateNeonToggle(t1, "Автопилот-анонсы", cfg.AutoTaskEnabled ~= false, function(v) cfg.AutoTaskEnabled = v end), 1)

        local ir1 = CreateFlexRow(cfgCard, 54, 8)
        local wMdl, eMdl = CreateNeonInput(ir1, "Скин / 3D-Модель (models/...mdl):", cfg.ModelPath, false)
        local wNm, eNm   = CreateNeonInput(ir1, "Имя Мики:", cfg.BotName, false)
        local wTg, eTg   = CreateNeonInput(ir1, "Тег над головой:", cfg.BotTag, false)
        ir1:AddItem(wMdl, 1.5); ir1:AddItem(wNm, 0.7); ir1:AddItem(wTg, 0.9)

        local ir2 = CreateFlexRow(cfgCard, 54, 8)
        local wKey, eKey = CreateNeonInput(ir2, st.hasApiKey and "Gemini API Key (ПОДКЛЮЧЕН - введи новый для замены):" or "Gemini API Key (вставь ключ для общения на все темы мира):", "", false)
        local wMod, eMod = CreateNeonInput(ir2, "Модель Gemini:", cfg.AIModel, false)
        ir2:AddItem(wKey, 1.5); ir2:AddItem(wMod, 0.9)

        local _, eBad = CreateNeonInput(cfgCard, "Запрещенные слова/фразы в чате (через запятую):", cfg.BadWords, false)
        local _, eAT  = CreateNeonInput(cfgCard, "Авто-задание (объявление Мики по таймеру):", cfg.AutoTaskMessage, false)

        local pLbl = vgui.Create("DLabel", cfgCard); pLbl:Dock(TOP); pLbl:SetTall(18); pLbl:SetFont("IMika_Small"); pLbl:SetTextColor(C.textMuted); pLbl:SetText("Характер / Системный промпт Мики (для Gemini AI):")
        local ePr = vgui.Create("DTextEntry", cfgCard)
        ePr:Dock(TOP); ePr:SetTall(84); ePr:DockMargin(0, 2, 0, 8); ePr:SetMultiline(true); ePr:SetFont("IMika_Small"); ePr:SetText(tostring(cfg.AISystemPrompt or ""))
        ePr:SetTextColor(C.text); ePr:SetCursorColor(C.purple)
        ePr.Paint = function(self, w, h) draw_RoundedBox(8, 0, 0, w, h, C.bgInput); surface_SetDrawColor(C.border); surface.DrawOutlinedRect(0, 0, w, h, 1); self:DrawTextEntryText(C.text, C.purpleSoft, C.purple) end

        local saveBtn = CreateNeonButton(cfgCard, "СОХРАНИТЬ ВСЕ НАСТРОЙКИ МИКИ В SQLITE", C.green, ICO.accept, function()
            cfg.SeverityMode      = curSev
            cfg.ModelPath         = eMdl:GetValue()
            cfg.BotName           = eNm:GetValue()
            cfg.BotTag            = eTg:GetValue()
            cfg.AIModel           = eMod:GetValue()
            cfg.VoteThresholdPct  = tonumber(eVP:GetValue()) or 75
            cfg.VoteMinPlayers    = tonumber(eVM:GetValue()) or 4
            cfg.VoteOkayanMinutes = math.Clamp(tonumber(eVO:GetValue()) or 5, 5, 15)
            cfg.WarnLimitKick     = tonumber(eWL:GetValue()) or 5
            cfg.AICooldown        = tonumber(eCD:GetValue()) or 6
            cfg.RoamRadius        = tonumber(eRR:GetValue()) or 220
            cfg.AutoTaskInterval  = tonumber(eAI:GetValue()) or 420
            cfg.BadWords          = eBad:GetValue()
            cfg.AutoTaskMessage   = eAT:GetValue()
            cfg.AISystemPrompt    = ePr:GetValue()
            SendAction({ act = "ded_save_config", cfg = cfg, apiKey = eKey:GetValue() })
        end)
        saveBtn:Dock(TOP); saveBtn:SetTall(42)

        -- Блок 4: Жалобы игроков
        local reps = st.reports or {}
        local repCard = CreateNeonCard(scroll, "4. СВЕЖИЕ ЖАЛОБЫ ИГРОКОВ (" .. #reps .. ")", C.crimson, ICO.alert, 100 + #reps * 38)
        repCard:DockMargin(0, 0, 6, 10)
        if #reps > 0 then
            local clrBtn = CreateNeonButton(repCard, "ОЧИСТИТЬ ЖАЛОБЫ", C.crimson, ICO.cancel, function() SendAction({ act = "ded_clear_reports" }) end, "IMika_Small")
            clrBtn:Dock(TOP); clrBtn:SetTall(32); clrBtn:DockMargin(0, 0, 0, 8)
            for i = 1, #reps do
                local rp = reps[i]
                local rl = vgui.Create("DPanel", repCard)
                rl:Dock(TOP); rl:SetTall(32); rl:DockMargin(0, 0, 0, 5)
                rl.Paint = function(_, w, h)
                    draw_RoundedBox(8, 0, 0, w, h, C.bgInput)
                    draw_SimpleText(string.format("%s -> %s: %s", tostring(rp.from_nick), tostring(rp.target_nick), tostring(rp.reason)), "IMika_Small", 10, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
            end
        end
    end

    -- V9.5: МИНИ-OUTFITTER ДЛЯ МИКИ (ЗАГРУЗКА СКИНА ПРЯМО ПО ССЫЛКЕ/ID STEAM WORKSHOP БЕЗ ERROR!)
    IronMika.ClientWorkshopModel = IronMika.ClientWorkshopModel or nil

    function IronMika.ApplyClientWorkshopModel(mdlPath)
        IronMika.ClientWorkshopModel = (isstring(mdlPath) and mdlPath ~= "") and mdlPath or nil
        for _, ent in ipairs(ents.FindByClass("npc_ironclad_mika")) do
            if IsValid(ent) then
                if IronMika.ClientWorkshopModel then
                    util.PrecacheModel(IronMika.ClientWorkshopModel)
                    ent:SetModel(IronMika.ClientWorkshopModel)
                    ent:InvalidateBoneCache()
                else
                    local srvMdl = ent:GetNWString("MikaServerModel", "models/alyx.mdl")
                    if srvMdl == "" then srvMdl = "models/alyx.mdl" end
                    ent:SetModel(srvMdl)
                    ent:InvalidateBoneCache()
                end
            end
        end
    end

    function IronMika.MountWorkshopSkin(wsid)
        wsid = string.match(tostring(wsid or ""), "(%d+)") or ""
        if wsid == "" then
            IronMika.ApplyClientWorkshopModel(nil)
            return
        end
        if not steamworks or not steamworks.FileInfo or not steamworks.DownloadUGC then return end
        steamworks.FileInfo(wsid, function(info)
            if not info or not info.fileid or tostring(info.fileid) == "0" then
                if Ironclad and Ironclad.UI then
                    Ironclad.UI.Notify("Workshop ID " .. wsid .. " не найден или скрыт!", "error", 5)
                end
                return
            end
            steamworks.DownloadUGC(info.fileid, function(gmaPath)
                if not gmaPath or gmaPath == "" then
                    if Ironclad and Ironclad.UI then
                        Ironclad.UI.Notify("Не удалось скачать аддон Workshop " .. wsid .. "!", "error", 5)
                    end
                    return
                end
                local ok, files = game.MountGMA(gmaPath)
                if not ok or not istable(files) then
                    if Ironclad and Ironclad.UI then
                        Ironclad.UI.Notify("Не удалось смонтировать GMA из Workshop " .. wsid .. "!", "error", 5)
                    end
                    return
                end
                local picked = nil
                local fallback = nil
                for _, fp in ipairs(files) do
                    local low = string.lower(fp)
                    if string.sub(low, -4) == ".mdl"
                        and not string.find(low, "c_arms", 1, true)
                        and not string.find(low, "_arms", 1, true)
                        and not string.find(low, "/arms/", 1, true)
                        and not string.find(low, "/weapons/", 1, true)
                        and not string.find(low, "/v_", 1, true)
                        and not string.find(low, "/w_", 1, true)
                        and not string.find(low, "gibs", 1, true)
                    then
                        if not fallback then fallback = fp end
                        if string.find(low, "player", 1, true) or string.find(low, "pm", 1, true) or string.find(low, "npc", 1, true) then
                            picked = fp
                            break
                        end
                    end
                end
                picked = picked or fallback
                if picked then
                    IronMika.ApplyClientWorkshopModel(picked)
                    if Ironclad and Ironclad.UI then
                        Ironclad.UI.Notify("Скин Мики из Workshop успешно загружен и применён!", "success", 5)
                    end
                else
                    if Ironclad and Ironclad.UI then
                        Ironclad.UI.Notify("В аддоне Workshop " .. wsid .. " не найдена 3D-модель (.mdl)!", "error", 5)
                    end
                end
            end)
        end)
    end

    net.Receive("IronMika_WorkshopSkinSync", function()
        local wsid = net.ReadString()
        IronMika.MountWorkshopSkin(wsid)
    end)


    local function OpenMikaMenu(st)
        if IsValid(CL.frame) then CL.frame:Close() end
        local cfg = st.config or IronMika.DefaultConfig
        local title = "МИКА  |  АДМИНИСТРАТОР СЕРВЕРА"
        local sub   = string.format("Онлайн: %d / %d  |  Карта: %s  |  Команда !мика или [E] по Мике", st.onlineCnt or 1, st.maxPlys or 32, tostring(st.mapName or ""))

        local frame = Ironclad.UI.CreateFrame(1140, 720, title, sub)
        CL.frame = frame
        if _G.IronHub_AddBackButton then
            local bb = _G.IronHub_AddBackButton(frame)
            if IsValid(bb) then bb:SetPos(frame:GetWide() - 186, 14) end
        end

        local body = vgui.Create("DPanel", frame)
        body:Dock(FILL); body:DockMargin(14, 68, 14, 14); body.Paint = function() end

        local sidebar = vgui.Create("DPanel", body)
        sidebar:Dock(LEFT); sidebar:SetWide(256); sidebar:DockMargin(0, 0, 12, 0)
        sidebar.Paint = function(_, w, h)
            draw.RoundedBox((Ironclad.UI.S and Ironclad.UI.S.cardR) or 10, 0, 0, w, h, Ironclad.UI.C.bg2)
        end

        local content = vgui.Create("DPanel", body)
        content:Dock(FILL)
        content.Paint = function(_, w, h)
            draw.RoundedBox((Ironclad.UI.S and Ironclad.UI.S.cardR) or 10, 0, 0, w, h, Ironclad.UI.C.bg2)
        end

        -- Единая чистая структура вкладок (Отзывы + Поддержка совмещены!)
        local tabs = {
            { id = 1, name = "Новости и Помощь",     col = Ironclad.UI.C.accent },
            { id = 2, name = "Жалобы и Голосование", col = Ironclad.UI.C.red    },
            { id = 7, name = "Поддержка",            col = Ironclad.UI.C.green  },
        }
        if st.isAdmin or st.isDedushka then
            tabs[#tabs + 1] = { id = 3, name = "Логи Жалоб и Итоги", col = Ironclad.UI.C.orange }
        end
        if st.isDedushka then
            tabs[#tabs + 1] = { id = 4, name = "Управление Микой", col = Ironclad.UI.C.accent2 }
        end

        local navBtns = {}
        local function SwitchTab(id)
            if id == 6 then id = 7 end
            CL.activeTab = id
            for k, nb in pairs(navBtns) do nb._icActive = (k == id) end
            content:Clear()

            if id == 1 then
                local sc = vgui.Create("DScrollPanel", content)
                sc:Dock(FILL); sc:DockMargin(14, 14, 14, 14)
                Ironclad.UI.StyleScroll(sc)

                -- Объявление от Дедушки (если задано в Управлении Микой!)
                local ann = string.Trim(tostring(cfg.MikaAnnouncement or ""))
                if ann ~= "" then
                    local aCard = vgui.Create("DPanel", sc)
                    aCard:Dock(TOP); aCard:DockMargin(0, 0, 6, 12); aCard:DockPadding(16, 12, 16, 12)
                    aCard.Paint = function(_, w, h) Ironclad.UI.DrawStyledCard(0, 0, w, h, Ironclad.UI.C.card, Ironclad.UI.C.gold) end
                    local at = vgui.Create("DLabel", aCard); at:Dock(TOP); at:SetTall(22); at:SetFont("IC_UI_Sub"); at:SetTextColor(Ironclad.UI.C.gold); at:SetText("ОБЪЯВЛЕНИЕ СЕРВЕРА")
                    local ab = vgui.Create("DLabel", aCard); ab:Dock(TOP); ab:SetFont("IC_UI_Body"); ab:SetTextColor(Ironclad.UI.C.text); ab:SetWrap(true); ab:SetAutoStretchVertical(true); ab:SetText(ann)
                    timer.Simple(0.02, function() if IsValid(aCard) and IsValid(ab) then aCard:SetTall(ab:GetTall() + 48) end end)
                end

                BuildTabHub(sc, st)

                local kbHdr = vgui.Create("DLabel", sc)
                kbHdr:Dock(TOP); kbHdr:DockMargin(4, 6, 0, 6); kbHdr:SetTall(24); kbHdr:SetFont("IC_UI_Title"); kbHdr:SetTextColor(Ironclad.UI.C.gold)
                kbHdr:SetText("БАЗА ЗНАНИЙ СЕРВЕРА: КЛАНЫ, БИЗНЕС, АИРДРОПЫ И ЗАРАБОТОК")

                for i = 1, #IronMika.QuickFAQ do
                    local fq = IronMika.QuickFAQ[i]
                    local card = vgui.Create("DPanel", sc)
                    card:Dock(TOP); card:DockMargin(0, 0, 6, 6); card:DockPadding(14, 9, 14, 9)
                    card.Paint = function(_, w, h) Ironclad.UI.DrawStyledCard(0, 0, w, h, Ironclad.UI.C.card, Ironclad.UI.C.accent) end
                    local ql = vgui.Create("DLabel", card)
                    ql:Dock(TOP); ql:SetFont("IC_UI_Sub"); ql:SetTextColor(Ironclad.UI.C.accent); ql:SetWrap(true); ql:SetText(fq.q); ql:DockMargin(0, 0, 0, 4)
                    local al = vgui.Create("DLabel", card)
                    al:Dock(TOP); al:SetFont("IC_UI_Body"); al:SetTextColor(Ironclad.UI.C.text); al:SetWrap(true); al:SetAutoStretchVertical(true); al:SetText(fq.a)

                    local extraH = 24
                    if fq.clanLicenseBtn then
                        extraH = 66
                        local bRow = vgui.Create("DPanel", card)
                        bRow:Dock(BOTTOM); bRow:SetTall(34); bRow:DockMargin(0, 6, 0, 0); bRow.Paint = function() end
                        local bLic = Ironclad.UI.CreateButton(bRow, "Клановая лицензия (DedShop [F3])", Ironclad.UI.C.gold, function()
                            if IsValid(frame) then frame:Close() end
                            if PS and PS.ToggleMenu then PS:ToggleMenu() end
                        end)
                        bLic:Dock(LEFT); bLic:SetWide(310); bLic:DockMargin(0, 0, 8, 0)
                        local bCln = Ironclad.UI.CreateButton(bRow, "Подробнее о кланах (/claninfo)", Ironclad.UI.C.accent, function()
                            if IsValid(frame) then frame:Close() end
                            RunConsoleCommand("say", "/claninfo")
                        end)
                        bCln:Dock(FILL)
                    end
                    timer.Simple(0.05, function()
                        if IsValid(card) and IsValid(ql) and IsValid(al) then
                            local cw = math_max(320, card:GetWide() - 28)
                            ql:SetWide(cw); ql:InvalidateLayout(true); ql:SizeToContentsY()
                            al:SetWide(cw); al:InvalidateLayout(true); al:SizeToContentsY()
                            card:SetTall(ql:GetTall() + al:GetTall() + extraH)
                        end
                    end)
                end

            elseif id == 2 then
                BuildTabCourt(content, st)

            elseif id == 7 then
                -- ВКЛАДКА ПОДДЕРЖКИ: ПРЕДЛОЖЕНИЯ И ВОПРОСЫ В ПОДДЕРЖКУ
                local sc = vgui.Create("DScrollPanel", content)
                sc:Dock(FILL); sc:DockMargin(14, 14, 14, 14)
                Ironclad.UI.StyleScroll(sc)

                local form = vgui.Create("DPanel", sc)
                form:Dock(TOP); form:DockMargin(0, 0, 6, 14); form:SetTall(168); form:DockPadding(16, 12, 16, 12)
                form.Paint = function(_, w, h) Ironclad.UI.DrawStyledCard(0, 0, w, h, Ironclad.UI.C.card, Ironclad.UI.C.gold) end

                local fl = vgui.Create("DLabel", form)
                fl:Dock(TOP); fl:SetTall(22); fl:SetFont("IC_UI_Sub"); fl:SetTextColor(Ironclad.UI.C.gold)
                fl:SetText("ПОДДЕРЖКА СЕРВЕРА: ОТПРАВЬТЕ ПРЕДЛОЖЕНИЕ ИЛИ ЗАДАЙТЕ ВОПРОС")

                local inp = vgui.Create("DTextEntry", form)
                inp:Dock(TOP); inp:DockMargin(0, 6, 0, 10); inp:SetTall(62); inp:SetFont("IC_UI_Body"); inp:SetMultiline(true)
                inp:SetPlaceholderText("Напишите предложение по улучшению сервера или личный вопрос в поддержку...")

                local brow = vgui.Create("DPanel", form); brow:Dock(FILL); brow.Paint = function() end
                local bSug = Ironclad.UI.CreateButton(brow, "Отправить ПРЕДЛОЖЕНИЕ", Ironclad.UI.C.accent, function()
                    local txt = string.Trim(inp:GetValue() or "")
                    if #txt < 3 then
                        if Ironclad and Ironclad.UI then Ironclad.UI.Notify("Напишите текст предложения (минимум 3 символа)!", "error", 3) end
                        return
                    end
                    SendAction({ act = "add_feedback", kind = "Предложение", text = txt })
                    inp:SetText("")
                end)
                bSug:Dock(LEFT); bSug:SetWide(380); bSug:DockMargin(0, 0, 10, 0)
                local bSup = Ironclad.UI.CreateButton(brow, "Задать вопрос в ПОДДЕРЖКУ", Ironclad.UI.C.gold, function()
                    local txt = string.Trim(inp:GetValue() or "")
                    if #txt < 3 then
                        if Ironclad and Ironclad.UI then Ironclad.UI.Notify("Опишите свой вопрос в поддержку (минимум 3 символа)!", "error", 3) end
                        return
                    end
                    SendAction({ act = "add_support", text = txt })
                    inp:SetText("")
                end)
                bSup:Dock(FILL)

                if not st.canModSupport then
                    local infoCard = vgui.Create("DPanel", sc)
                    infoCard:Dock(TOP); infoCard:DockMargin(0, 0, 6, 8); infoCard:SetTall(68); infoCard:DockPadding(16, 12, 16, 12)
                    infoCard.Paint = function(_, w, h) Ironclad.UI.DrawStyledCard(0, 0, w, h, Ironclad.UI.C.card, Ironclad.UI.C.green) end
                    local il = vgui.Create("DLabel", infoCard)
                    il:Dock(FILL); il:SetWrap(true); il:SetFont("IC_UI_Body"); il:SetTextColor(Ironclad.UI.C.muted)
                    il:SetText("Все предложения и вопросы в поддержку передаются напрямую Дедушке с указанием вашего ника и SteamID. Спасибо, что помогаете делать сервер лучше!")
                end

                -- Журнал всех предложений и вопросов в поддержку — ВИДЯТ ДЕДУШКА И РАЗРЕШЁННЫЕ РАНГИ!
                if st.canModSupport then
                    local inbox = st.supportInbox or {}
                    local hdrRow = vgui.Create("DPanel", sc)
                    hdrRow:Dock(TOP); hdrRow:DockMargin(0, 8, 6, 8); hdrRow:SetTall(36); hdrRow.Paint = function() end
                    local sh = vgui.Create("DLabel", hdrRow); sh:Dock(LEFT); sh:SetWide(580); sh:SetFont("IC_UI_Sub"); sh:SetTextColor(Ironclad.UI.C.gold)
                    sh:SetText("ЛОГ ПРЕДЛОЖЕНИЙ И ВОПРОСОВ В ПОДДЕРЖКУ (" .. #inbox .. ")")
                    if st.isDedushka and #inbox > 0 then
                        local bClr = Ironclad.UI.CreateButton(hdrRow, "Очистить всё", Ironclad.UI.C.red, function()
                            SendAction({ act = "clear_support" })
                        end)
                        bClr:Dock(RIGHT); bClr:SetWide(160)
                    end

                    if #inbox == 0 then
                        local em = vgui.Create("DLabel", sc); em:Dock(TOP); em:SetTall(28); em:SetFont("IC_UI_Body"); em:SetTextColor(Ironclad.UI.C.muted)
                        em:SetText("Входящих предложений и вопросов в поддержку пока нет.")
                    else
                        for i = 1, #inbox do
                            local it = inbox[i]
                            local card = vgui.Create("DPanel", sc)
                            card:Dock(TOP); card:DockMargin(0, 0, 6, 8); card:DockPadding(14, 10, 14, 10)
                            local col = (it.src == "sup") and Ironclad.UI.C.gold or Ironclad.UI.C.accent
                            card.Paint = function(_, w, h) Ironclad.UI.DrawStyledCard(0, 0, w, h, Ironclad.UI.C.card, col) end

                            local tl = vgui.Create("DLabel", card)
                            tl:Dock(TOP); tl:SetTall(20); tl:SetFont("IC_UI_Small"); tl:SetTextColor(col)
                            local badge = (it.src == "sup") and "ВОПРОС В ПОДДЕРЖКУ" or "ПРЕДЛОЖЕНИЕ"
                            tl:SetText(string.format("[%s #%d]  %s  |  Ранг: %s  |  %s", badge, tonumber(it.id) or 0, tostring(it.nick), string.upper(tostring(it.rank or "user")), tostring(it.time)))

                            local meta = vgui.Create("DLabel", card)
                            meta:Dock(TOP); meta:SetTall(18); meta:SetFont("IC_UI_Micro"); meta:SetTextColor(Ironclad.UI.C.muted)
                            local s64 = (it.sid64 and it.sid64 ~= "") and ("  |  SteamID64: " .. it.sid64) or ""
                            meta:SetText("SteamID: " .. tostring(it.sid) .. s64)

                            local bl = vgui.Create("DLabel", card)
                            bl:Dock(TOP); bl:DockMargin(0, 4, 0, 0); bl:SetFont("IC_UI_Body"); bl:SetTextColor(Ironclad.UI.C.text); bl:SetWrap(true); bl:SetAutoStretchVertical(true); bl:SetText(tostring(it.text or ""))

                            local actBar = vgui.Create("DPanel", card)
                            actBar:Dock(BOTTOM); actBar:SetTall(28); actBar:DockMargin(0, 6, 0, 0); actBar.Paint = function() end
                            local bCopy = Ironclad.UI.CreateButton(actBar, "Копировать SteamID", Ironclad.UI.C.accent, function()
                                SetClipboardText(tostring(it.sid or ""))
                                if Ironclad and Ironclad.UI then Ironclad.UI.Notify("SteamID скопирован: " .. tostring(it.sid or ""), "info", 3) end
                            end)
                            bCopy._icFont = "IC_UI_Micro"; bCopy:Dock(LEFT); bCopy:SetWide(164); bCopy:DockMargin(0, 0, 8, 0)

                            local bDel = Ironclad.UI.CreateButton(actBar, "Удалить", Ironclad.UI.C.red, function()
                                SendAction({ act = (it.src == "fb") and "del_feedback" or "del_support", id = it.id, retTab = 7 })
                            end)
                            bDel._icFont = "IC_UI_Micro"; bDel:Dock(LEFT); bDel:SetWide(96)
                            timer.Simple(0.03, function()
                                if IsValid(card) and IsValid(bl) then
                                    local cw = math_max(320, card:GetWide() - 28)
                                    bl:SetWide(cw); bl:InvalidateLayout(true); bl:SizeToContentsY()
                                    card:SetTall(bl:GetTall() + 100)
                                end
                            end)
                        end
                    end
                end

            elseif id == 3 and (st.isAdmin or st.isDedushka) then
                BuildTabLogs(content, st)

            elseif id == 4 and st.isDedushka then
                local wrap = vgui.Create("DPanel", content)
                wrap:Dock(FILL); wrap.Paint = function() end

                local topCtrl1 = vgui.Create("DPanel", wrap)
                topCtrl1:Dock(TOP); topCtrl1:DockMargin(12, 12, 12, 6); topCtrl1:SetTall(42); topCtrl1.Paint = function() end

                local wsLbl = (cfg.WorkshopSkinID and cfg.WorkshopSkinID ~= "") and ("Workshop: " .. tostring(cfg.WorkshopSkinID)) or "Скин из Workshop"
                local bWS = Ironclad.UI.CreateButton(topCtrl1, wsLbl, Ironclad.UI.C.accent2, function()
                    Derma_StringRequest("Скин Мики из Steam Workshop", "Ссылка или ID Workshop-аддона с Playermodel (оставьте пустым для сброса):", tostring(cfg.WorkshopSkinID or ""), function(val)
                        local wid = string.match(tostring(val or ""), "(%d+)") or ""
                        SendAction({ act = "ded_save_config", cfg = { WorkshopSkinID = wid } })
                        if IronMika.MountWorkshopSkin then IronMika.MountWorkshopSkin(wid) end
                    end)
                end)
                bWS:Dock(LEFT); bWS:SetWide(196); bWS:DockMargin(0, 0, 8, 0)

                local bTg = Ironclad.UI.CreateButton(topCtrl1, "Ссылка Telegram Мики", Color(255, 85, 165), function()
                    Derma_StringRequest("Ссылка на Telegram-бот Мика", "Введите актуальную ссылку (https://t.me/...):", tostring(cfg.MikaTelegramURL or "https://t.me/virtual_friend_pro_bot"), function(val)
                        SendAction({ act = "ded_save_config", cfg = { MikaTelegramURL = tostring(val or "") } })
                    end)
                end)
                bTg:Dock(LEFT); bTg:SetWide(210); bTg:DockMargin(0, 0, 8, 0)

                local bAnn = Ironclad.UI.CreateButton(topCtrl1, "Объявление в Мике", Ironclad.UI.C.gold, function()
                    Derma_StringRequest("Объявление на главной Мики", "Введите текст объявления (или оставьте пустым, чтобы скрыть):", tostring(cfg.MikaAnnouncement or ""), function(val)
                        SendAction({ act = "ded_save_config", cfg = { MikaAnnouncement = tostring(val or "") } })
                    end)
                end)
                bAnn:Dock(LEFT); bAnn:SetWide(200); bAnn:DockMargin(0, 0, 8, 0)

                local bRanks = Ironclad.UI.CreateButton(topCtrl1, "Ранги Поддержки: " .. tostring(cfg.SupportAccessRanks or "ga"), Ironclad.UI.C.green, function()
                    Derma_StringRequest("Доступ рангов к Поддержке и Отзывам", "Ранги через запятую (например: ga, admin) или пусто:", tostring(cfg.SupportAccessRanks or "ga"), function(val)
                        SendAction({ act = "ded_save_config", cfg = { SupportAccessRanks = tostring(val or "") } })
                    end)
                end)
                bRanks:Dock(FILL)

                local dedBody = vgui.Create("DPanel", wrap)
                dedBody:Dock(FILL); dedBody.Paint = function() end
                BuildTabDedushka(dedBody, st)
            end
        end

        for i = 1, #tabs do
            local t = tabs[i]
            local tb = Ironclad.UI.CreateButton(sidebar, t.name, t.col, function() SwitchTab(t.id) end)
            tb:Dock(TOP); tb:DockMargin(10, i == 1 and 12 or 8, 10, 0); tb:SetTall(50)
            navBtns[t.id] = tb
        end

        -- Яркая притягательная кнопка Telegram-бота Мика + Поблагодарить Мику + Поблагодарить Админа!
        local tgBtn = vgui.Create("DButton", sidebar)
        tgBtn:Dock(BOTTOM); tgBtn:DockMargin(10, 6, 10, 12); tgBtn:SetTall(54); tgBtn:SetText(""); tgBtn:SetCursor("hand")
        tgBtn.Paint = function(self, w, h)
            local pulse = 185 + math.floor(math.sin(CurTime() * 3.5) * 60)
            draw.RoundedBox(10, 0, 0, w, h, self:IsHovered() and Color(255, 65, 150, 95) or Color(255, 65, 150, 45))
            surface.SetDrawColor(255, 95, 175, pulse)
            surface.DrawOutlinedRect(0, 0, w, h, 2)
            draw.SimpleText("<3  МИКА В TELEGRAM  <3", "IC_UI_Sub", w * 0.5, 18, Color(255, 225, 240), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Попробуй живое общение 24/7!", "IC_UI_Micro", w * 0.5, 38, Color(255, 175, 215), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        tgBtn.DoClick = function()
            Ironclad.UI.PlaySuccess()
            local u = string.Trim(tostring(cfg.MikaTelegramURL or ""))
            if u == "" or u == "https://t.me/" then u = "https://t.me/virtual_friend_pro_bot" end
            gui.OpenURL(u)
            SetClipboardText(u)
        end

        local bThxMika = Ironclad.UI.CreateButton(sidebar, "Поблагодарить Мику", Color(255, 110, 185), function()
            SendAction({ act = "thank_mika" })
        end)
        bThxMika:Dock(BOTTOM); bThxMika:DockMargin(10, 4, 10, 4); bThxMika:SetTall(40)

        local bThxAdm = Ironclad.UI.CreateButton(sidebar, "Поблагодарить Админа", Ironclad.UI.C.green, function()
            local adms = {}
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) and p ~= LocalPlayer() and Ironclad.IsAdmin(p) then adms[#adms + 1] = p end
            end
            if #adms == 0 then
                Ironclad.UI.Notify("Сейчас нет других администраторов онлайн.", "info", 4)
                return
            end
            local dm = DermaMenu()
            for _, ap in ipairs(adms) do
                dm:AddOption("Поблагодарить: " .. ap:Nick(), function() RunConsoleCommand("say", "!спасибо " .. ap:Nick()) end)
            end
            dm:Open()
        end)
        bThxAdm:Dock(BOTTOM); bThxAdm:DockMargin(10, 4, 10, 4); bThxAdm:SetTall(40)

        SwitchTab(st.openTab or CL.activeTab or 1)
    end

    local lastVotedEndTime = 0
    local function ShowVotePopup(v)
        if not v or not v.active then
            if IsValid(CL.votePanel) then CL.votePanel:Remove() end
            return
        end
        -- Если игрок уже проголосовал в этом суде, не показываем повторно при обновлении счетчика
        local voteKey = math_floor(tonumber(v.endTime) or 0)
        if lastVotedEndTime == voteKey then
            if IsValid(CL.votePanel) then CL.votePanel:Remove() end
            return
        end

        if IsValid(CL.votePanel) then CL.votePanel:Remove() end

        -- Затемнённый полноэкранный оверлей (блокирует игру до выбора голоса!)
        local overlay = vgui.Create("DPanel")
        overlay:SetSize(ScrW(), ScrH())
        overlay:SetPos(0, 0)
        overlay:SetZPos(32760)
        overlay:MakePopup()
        overlay:SetKeyboardInputEnabled(true)
        overlay:SetMouseInputEnabled(true)
        CL.votePanel = overlay

        local overlayBg = Color(4, 7, 14, 195)
        overlay.Paint = function(self, w, h)
            local left = math_max(0, math_ceil((v.endTime or 0) - CurTime()))
            if left <= 0 then self:Remove() return end
            surface_SetDrawColor(overlayBg)
            surface_DrawRect(0, 0, w, h)
        end

        local cw, ch = 560, 290
        local p = vgui.Create("DPanel", overlay)
        p:SetSize(cw, ch)
        p:SetPos(math_floor((ScrW() - cw) * 0.5), math_floor((ScrH() - ch) * 0.5))
        p:DockPadding(22, 18, 22, 20)

        local pct = math_floor(((v.yesCount or 0) / math_max(1, v.eligible or 1)) * 100)
        p.Paint = function(self, w, h)
            local left = math_max(0, math_ceil((v.endTime or 0) - CurTime()))
            if left <= 0 then
                if IsValid(overlay) then overlay:Remove() end
                return
            end
            draw_RoundedBox(14, 0, 0, w, h, C.bg)
            surface_SetDrawColor(C.crimson); surface_DrawRect(0, 0, w, 4)
            surface_SetDrawColor(C.crimson.r, C.crimson.g, C.crimson.b, 210); surface.DrawOutlinedRect(0, 0, w, h, 2)

            draw_SimpleText("ГОЛОСОВАНИЕ СЕРВЕРА (МИКА)  |  ОСТАЛОСЬ " .. left .. " СЕК.", "IMika_Title", w * 0.5, 28, C.crimson, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw_SimpleText("Для продолжения игры необходимо проголосовать!", "IMika_Small", w * 0.5, 54, C.textMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            draw_RoundedBox(8, 20, 74, w - 40, 118, C.bgCard)
            draw_SimpleText("МЕРА: " .. (v.voteType == "okayan" and ("ОКАЯНИЕ НА " .. tostring(v.okayanMinutes or 5) .. " МИН.") or (v.voteType == "cheater" and "ОКАЯНИЕ НА 15 МИН." or "КИК С СЕРВЕРА")), "IMika_Bold", 36, 94, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText("Обвиняемый: " .. tostring(v.targetNick) .. "   (Инициатор: " .. tostring(v.initNick) .. ")", "IC_UI_Body", 36, 120, C.white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText("Причина: " .. tostring(v.reason), "IC_UI_Body", 36, 146, C.cyan, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText(string.format("Проголосовало ЗА: %d  |  ПРОТИВ: %d  |  Поддержка: %d%% (нужно %d%%)", v.yesCount or 0, v.noCount or 0, pct, v.threshold or 65), "IMika_Small", 36, 174, C.textMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local row = CreateFlexRow(p, 52, 14)
        row:Dock(BOTTOM); row:DockMargin(0, 0, 0, 0)
        row:AddItem(CreateNeonButton(row, "ЗА НАКАЗАНИЕ", C.crimson, ICO.accept, function()
            lastVotedEndTime = voteKey
            SendAction({ act = "cast_vote", yes = true })
            if IsValid(overlay) then overlay:Remove() end
        end, "IMika_Bold"), 1)
        row:AddItem(CreateNeonButton(row, "ПРОТИВ (ОПРАВДАТЬ)", C.green, ICO.cancel, function()
            lastVotedEndTime = voteKey
            SendAction({ act = "cast_vote", yes = false })
            if IsValid(overlay) then overlay:Remove() end
        end, "IMika_Bold"), 1)

        surface_PlaySound("buttons/blip1.wav")
    end

    -- ------------------------------------------------------------------------
    -- 4.8. Сетевые приемники клиента
    -- ------------------------------------------------------------------------

    net.Receive("IronMika_Open", function() local st = ReadCompressed(); if istable(st) then OpenMikaMenu(st) end end)
    net.Receive("IronMika_VotePopup", function() local v = ReadCompressed(); if istable(v) then ShowVotePopup(v) end end)

    net.Receive("IronMika_AIReply", function()
        local r = ReadCompressed()
        if not istable(r) then return end
        CL.lastAIAns = tostring(r.a or "")
        if IsValid(CL.aiAnsLabel) then CL.aiAnsLabel:SetText(CL.lastAIAns) end
    end)

    net.Receive("IronMika_Chat", function()
        local m = ReadCompressed()
        if not istable(m) then return end
        local col = m.alert and C.crimson or C.purple
        chat.AddText(col, "[" .. tostring(m.name or "МИКА") .. "] ", C.white, tostring(m.text or ""))
        surface_PlaySound(m.alert and "buttons/button10.wav" or "buttons/button15.wav")
    end)

end

