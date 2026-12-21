-- oink.industries
-- lua source: SF:chip_with_switch.txt
--@name Chip With Switch
--@author СКИБОБ
--@shared
--@inputs Active:number

-- ШАГ 1. Служебные строки твоего чипа (include, model и т.п.) держи здесь, вверху.
--        Файлы через require() можно подключать здесь же, выше шапки: голограммы,
--        которые создадут такие файлы, тоже удалятся при выключении (см. __stop).
--
--        Порты создаются из кода (строки __IN / __OUT ниже), директива --@inputs
--        не обязательна. Active должен остаться в __IN.
--        Если у твоего чипа есть свои входы или выходы, ДОПИШИ их в эти таблицы,
--        иначе они пропадут. Пример:
--            local __IN  = { Active = "number", Speed = "number" }
--            local __OUT = { Done = "number" }
--        Свой wire.adjustPorts(...) в коде чипа можно оставить как есть: обёртка
--        добавит его порты к Active, а не заменит ими (иначе Active пропадает).
local __IN  = { Active = "number" }
local __OUT = {}

-- ==================== ШАПКА (не трогать) ====================
local __DEBUG = false   -- true: после выключения писать в чат, сколько голограмм осталось в лимите

local __on, __sid = false, 0
local __objs, __hooks, __timers = {}, {}, {}
local __hook, __timer = hook, timer

-- Клавиши. Клиент владельца читает inputPressed / inputReleased и шлёт на сервер,
-- сервер запускает хуки PlayerButtonDown / PlayerButtonUp, на которые подписан код чипа.
-- Чтобы не было дублей (если родной серверный хук тоже срабатывает), код чипа
-- подписывается на внутренние имена хуков, а родные события его не касаются.
local __KEYMAP = { PlayerButtonDown = "__PlayerButtonDown", PlayerButtonUp = "__PlayerButtonUp" }
local function __ev(ev)
    if SERVER and __KEYMAP[ev] then return __KEYMAP[ev] end
    return ev
end

-- Сервер сообщает клиентам, включён чип или нет (клиентская часть кода чипа
-- запускается и останавливается по этому сигналу).
local function __sync(ply)
    if CLIENT then return end
    net.start("__active")
    net.writeBool(__on)
    net.send(ply)   -- ply = nil: всем
end

-- Обёртка над функциями создания: запоминает всё, что создал чип
local function __wrap(lib, names)
    if not lib then return nil end
    local proxy = {}
    for _, n in ipairs(names) do
        local f = lib[n]
        if f then
            proxy[n] = function(...)
                local o = f(...)
                if o ~= nil then
                    if __on then
                        __objs[#__objs + 1] = o
                    else
                        -- что-то создалось уже после выключения (net-приёмник, хвост корутины)
                        pcall(function() o:remove() end)
                    end
                end
                return o
            end
        end
    end
    return setmetatable(proxy, { __index = lib })
end

local __holo = __wrap(hologram, { "create" })
local __prop = __wrap(prop, { "create", "createCustom", "createRagdoll", "createSeat", "createSent", "createComponent" })

-- Запоминаем хуки и таймеры, чтобы убрать их при выключении
local __hookP = setmetatable({
    add = function(ev, name, fn)
        ev = __ev(ev)
        __hooks[#__hooks + 1] = { ev, name }
        return __hook.add(ev, name, fn)
    end,
    remove = function(ev, name)
        return __hook.remove(__ev(ev), name)
    end,
}, { __index = hook })

local __timerP = setmetatable({
    create = function(name, delay, reps, fn)
        __timers[#__timers + 1] = name
        return __timer.create(name, delay, reps, fn)
    end,
    simple = function(delay, fn)
        local sid = __sid
        return __timer.simple(delay, function()
            if __on and sid == __sid then fn() end
        end)
    end,
}, { __index = timer })

-- wire.adjustPorts заменяет ВСЕ порты чипа. Если код чипа вызовет его со своими выходами,
-- вход Active пропадёт и чип потеряет связь с переключателем. Поэтому для кода чипа
-- adjustPorts подменён: его порты ДОБАВЛЯЮТСЯ к __IN / __OUT.
local __wire = wire
local __wireP = nil
if __wire then
    __wireP = setmetatable({
        adjustPorts = function(inp, out)
            local ni, no = {}, {}
            for k, v in pairs(__IN)        do ni[k] = v end
            for k, v in pairs(__OUT)       do no[k] = v end
            for k, v in pairs(inp or {})   do ni[k] = v end
            for k, v in pairs(out or {})   do no[k] = v end
            return __wire.adjustPorts(ni, no)
        end,
    }, { __index = __wire })
end

-- Выключение: удаляем хуки, таймеры, голограммы и пропы
local function __stop()
    if not __on then return end
    -- Хук removed игра вызывает только при удалении самого чипа. Запускаем его вручную,
    -- чтобы код чипа успел вернуть игроку тело, скорость и убрать свои пропы.
    pcall(__hook.run, "removed")
    __on = false
    __sid = __sid + 1
    for _, h in ipairs(__hooks) do pcall(__hook.remove, h[1], h[2]) end
    for _, t in ipairs(__timers) do pcall(__timer.remove, t) end
    for _, o in ipairs(__objs) do
        pcall(function() if isValid(o) then o:remove() end end)
    end
    __hooks, __timers, __objs = {}, {}, {}

    -- Страховка: удаляет всё, что чип создал мимо обёртки
    -- (голограммы из require-файлов, из сохранённых ссылок на hologram.create и т.п.)
    if hologram and hologram.removeAll then pcall(hologram.removeAll) end
    if SERVER and prop and prop.destroyAll then pcall(prop.destroyAll) end

    __sync()

    if __DEBUG and SERVER and hologram and hologram.hologramsLeft then
        __timer.simple(0.2, function()
            local ok, left = pcall(hologram.hologramsLeft)
            print("[wrapper] голограмм осталось в лимите: " .. tostring(left))
        end)
    end
end

local function __body()
local hologram, prop, hook, timer, wire = __holo or hologram, __prop or prop, __hookP, __timerP, __wireP or wire
-- ================== КОНЕЦ ШАПКИ ==================


-- ШАГ 2. ↓↓↓ ВСТАВЬ СЮДА ВЕСЬ КОД СВОЕГО ЧИПА (без служебных строк вверху) ↓↓↓
--        Код чипа можно оставлять как есть: и серверная, и клиентская часть
--        (if SERVER / if CLIENT / else) теперь работают.



local CUBE      = "models/holograms/cube.mdl"
local CUBE_UNIT = 12     -- размер куба при scale=1. Если части выйдут не того размера - поменяй

local CFG = {
    SC            = 0.6,    -- общий размер дракона (1.0 - как нарисован: тело ~700 ед.)
    DETAIL        = 0,      -- 0 - занять все свободные голограммы; 1..4 - фиксированный уровень
    MATERIAL      = "models/debug/debugwhite",  -- матовый материал деталей; "" - стандартный материал голограмм
    EYE_COLOR     = { 40, 190, 255 },   -- цвет глаз (R, G, B): голубой под цвет дракона; зелёный - { 70, 255, 130 }
    THIRD_PERSON  = true,
    CAM_DIST      = 340,    -- камера дальше / ближе
    CAM_UP        = 115,
    MORPH_TIME    = 1.7,    -- сколько секунд длится превращение
    AURA          = 1.0,    -- голубые молнии вокруг дракона (0 = выключить, 2 = сильнее)

    -- движение
    WALK_SPEED    = 260,
    RUN_SPEED     = 620,
    RUN_STEP      = 80,     -- шаг изменения скорости бега кнопками = и -
    RUN_MIN       = 200,
    RUN_MAX       = 3000,
    FLY_SPEED     = 900,    -- скорость полёта (как RIDE_FLY у Mech Dragon)
    FLY_SPRINT    = 2.2,    -- множитель SHIFT в полёте
    FLY_ACCEL     = 4.0,    -- как быстро скорость догоняет желаемую
    FLY_TAKEOFF   = 320,    -- начальный подъём при взлёте (ед./сек)
    LAND_SPEED    = 360,    -- макс. скорость посадки

    -- извивание (градусы на сустав)
    WAVE_IDLE     = 5.0,    -- стоит
    WAVE_RUN      = 13.0,   -- бежит
    WAVE_FLY      = 3.0,    -- летит (по бокам, чуть-чуть)
    WAVE_FLY_V    = 7.5,    -- летит (волна вверх-вниз по телу, к хвосту сильнее)
    TAIL_LAG      = 0.03,   -- задержка поворота каждого следующего звена хвоста за телом (сек на звено)
    TAIL_CURL     = 1.0,    -- сила закручивания хвоста при поворотах (0 - выключить)
    TURN_STEP     = 1.0,    -- шаги лапами на месте при повороте (0 - выключить)
    IDLE_SIT      = true,   -- среди занятий в покое есть "садится"
    IDLE_BEHAVIORS = true,  -- пока стоит (до отдыха): осматривается, принюхивается, встряхивается, виляет хвостом, садится
    REST_ENABLED  = true,   -- отдых: стоит без дела -> ложится, скручивается, зевает; ещё позже - засыпает
    REST_AFTER    = 30,     -- сколько секунд стоять на месте, чтобы лечь (и зевнуть)
    SLEEP_AFTER   = 60,     -- сколько ещё секунд после этого не двигаться, чтобы уснуть
    LIE_TIME      = 3.0,    -- сколько секунд он ложится
    YAWN_TIME     = 3.4,    -- длительность зевка
    REST_CURL     = 20,   -- на сколько градусов на звено скручивается тело, когда лежит
    GROUND_HUG    = true,   -- тело ложится по рельефу
    GAIT          = 1.0,    -- размах лап при беге

    -- прыжковый бег (только вперёд по земле: W - небольшие прыжки, SHIFT+W - дальше и чуть выше)
    HOP_ENABLED     = true,
    HOP_TIME        = 0.55,
    HOP_TIME_SPRINT = 0.68,
    HOP_HEIGHT      = 24,
    HOP_HEIGHT_SPRINT = 36,
    HOP_BEND        = 1.0,
    HOP_TAIL        = 1.3,
    HOP_TAIL_LAG    = 1.0,
    HOP_TAIL_DAMP   = 0.65,

    -- приседание (CTRL на земле) и инерция тела при прыжке на пробел / падении
    CROUCH        = 0.65,
    AIR_INERTIA   = 1.0,

    -- прыжок на жертву (G)
    POUNCE_RANGE  = 5000,   -- с какого расстояния достаёт цель
    POUNCE_AIM    = 30,     -- насколько точно надо смотреть на цель (градусы от прицела)
    POUNCE_WIND   = 0.22,   -- замах: прижался перед прыжком (сек)
    POUNCE_SPEED  = 4000,   -- максимальная горизонтальная скорость броска
    POUNCE_ARC    = 300,     -- высота дуги прыжка над самой высокой из точек (ед.); больше - выше прыжок
    POUNCE_MIN    = 200,    -- минимальная дальность прыжка, если цели нет (прыжок в сторону прицела)
    POUNCE_DMG    = 80,
    POUNCE_R      = 130,    -- радиус удара при приземлении (умножается на SC)
    POUNCE_CD     = 1,

    -- урон (весь через game.blastDamage)
    DMG_PLAYERS   = true,
    DMG_NPC       = true,
    BLAST_R       = 40,     -- радиус маленького взрыва в центре каждой цели

    -- укус (ЛКМ+ПКМ)
    BITE_DMG      = 70,
    BITE_R        = 100,
    BITE_LUNGE    = 48,
    BITE_CD       = 0.12,

    -- рывок (MOUSE4)
    DASH_SPEED    = 2100,
    DASH_TIME     = 0.30,
    DASH_CD       = 2.0,
    DASH_DMG      = 20,
    DASH_FOV      = 22,

    -- пламя (MOUSE5): быстрый, но маленький урон
    FLAME_DMG     = 17,
    FLAME_TICK    = 0.15,
    FLAME_RANGE   = 420,
    FLAME_R0      = 28,
    FLAME_R1      = 105,

    -- фаербол (R)
    FB_DMG        = 80,
    FB_R          = 210,
    FB_FALL       = 0.35,
    FB_SPEED      = 4000,
    FB_RANGE      = 9000,
    FB_CD         = 1.3,
    FB_CHARGE     = 0.32,

    -- хитбокс
    HIT_ENABLED    = true,
    HIT_HP         = 2000,
    HIT_PAD        = 1.0,
    HIT_KILL_OWNER = true,
    HIT_OWN_DAMAGE = true,
    HIT_VISIBLE    = false,
    HIT_NO_FIRE    = true,

    SAFE_FALL     = true,
    FALL_MAX      = 520,
    STEP_SHAKE    = true,
    SND_VOL       = 1.0,
    SND_LVL       = 75,
}

------------------------------------------------------------------------------
if SERVER then
------------------------------------------------------------------------------

local V, A, C = Vector, Angle, Color
local ME = owner()
local SC = CFG.SC
local BODY_OFF = 32          -- центр игрока над полом
local sin, cos, rad, deg, PI = math.sin, math.cos, math.rad, math.deg, math.pi

local function clamp(x, a, b) return math.max(a, math.min(b, x)) end
local function lerp(a, b, t) return a + (b - a) * t end
local function rnd(a, b) return a + math.random() * (b - a) end
local function ease(t) t = clamp(t, 0, 1); return t * t * (3 - 2 * t) end
local function atan2(y, x) if math.atan2 then return math.atan2(y, x) end return math.atan(y, x) end
local function approachAngle(cur, tgt, step)
    local d = ((tgt - cur + 180) % 360) - 180
    return cur + clamp(d, -step, step)
end
local function rdir()
    local x, y, z = math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1
    local l = math.sqrt(x * x + y * y + z * z)
    if l < 0.05 then return V(0, 0, 1) end
    return V(x / l, y / l, z / l)
end
-- загрузка процессора чипа: 0..1 (1 - предел квоты)
local function cpuLoad() return quotaAverage() / math.max(1e-9, quotaMax()) end

local MASK_MOVE, MASK_SOLID, MASK_WORLD = 33636363, 33570827, 16395
local IN = { ATK = 1, JUMP = 2, DUCK = 4, FWD = 8, BACK = 16, LEFT = 512, RIGHT = 1024, ATK2 = 2048, SPEED = 131072 }
local MT_WALK = (MOVETYPE and MOVETYPE.WALK) or 2
local MT_NONE = (MOVETYPE and MOVETYPE.NONE) or 0

local wireOK = pcall(wire.adjustPorts,
    {},
    { Active = "number", Speed = "number", HP = "number", Flying = "number", Boom = "number", HitPos = "vector",
      Strike = "number", StrikeEnt = "entity", Flame = "number", Fireball = "number", Dash = "number" })
local function wout(name, val)
    if wireOK then pcall(function() wire.ports[name] = val end) end
end

local function validEnt(e)
    if not e then return false end
    local ok, v = pcall(function() return e:isValid() end)
    return (ok and v) and true or false
end
local function sameEnt(a, b)
    local ok, r = pcall(function() return a:entIndex() == b:entIndex() end)
    return (ok and r) and true or false
end
local lastMsg = {}
local function say(key, msg, gap)
    local now = timer.curtime()
    if lastMsg[key] and now - lastMsg[key] < (gap or 4) then return end
    lastMsg[key] = now
    print("[Dragon] " .. msg)
end
local function kd(k) return ME:keyDown(k) and 1 or 0 end

local W, SK, HB = {}, {}, {}

local S = { form = "none", on = false, ready = false, shrink = false, grow = 0.02, gMode = 0, gp = 0,
            canMT = false, canPos = false, canVel = false, canSpeed = false, origMT = MT_WALK, origWalk = nil, origRun = nil,
            runSpeed = CFG.RUN_SPEED, lastT = timer.curtime(), wepT = 0, strikeN = 0, shake = 0,
            fly = 0, flyT0 = 0, carried = false }
local P  = { pos = V(0, 0, 0), vx = 0, vy = 0, vz = 0, yaw = 0 }
local AN = { ph = 0, vph = 0, gp = 0, yawV = 0, bend = 0, flyK = 0, airK = 0, landK = 0, wasAir = false, vzLast = 0, off = V(0, 0, 0),
             sprintK = 0, spdPrev = 0, stepT = 0, auraT = 0, boltT = 0, fxT = 0, windT = 0, idleP = 0, roarT0 = -10, chestP = 0, chestR = 0,
             flinchT0 = -10, flinchS = 0, flinchSide = 1, leakT = 0, hugT = 0, wasMove = false, flapT = 0, dashK = 0, jawS = 0, extS = 0,
             hop = { k = 0, u = 0.15, sp = 0, h = 0, dip = 0, pit = 0, arch = 0, air = 0 },
             tail = { z = {}, v = {}, y = {}, h = 0, w = 0, tuft = 0 },
             body = { s = 0, sv = 0, p = 0, pv = 0 },     -- пружины тела: просадка и наклон
             crK = 0, crLow = 0, airV = 0, airUp = 0.5, alt = 0, stillT = 0, pnK = 0, windK = 0, fallT = 0 }
SK.po = { on = false, phase = "none", t0 = 0, t1 = 0, T = 0.6, cd = 0, cmd = 0, dest = V(0, 0, 0), dir = V(1, 0, 0), from = V(0, 0, 0) }
local RS  = { k = 0, sl = 0, idle0 = timer.curtime(), act = true, yawned = false, yawn0 = -100, yawnSnd = false, snoreT = 0 }
local IB  = { name = nil, cur = nil, t0 = 0, dur = 1, next = timer.curtime() + 5, side = 1, last = "", env = 0, fxT = 0 }
local IBD = { look = 4.8, sniff = 3.6, shake = 1.3, wag = 3.2, sit = 7.0 }
local WKS = { L = {}, R = {} }
local BT  = { on = false, t0 = 0, wind = 0.20, hit = 0.10, rec = 0.30, cd = 0, done = false }
local DS  = { on = false, t0 = 0, cd = 0, dir = V(1, 0, 0), fxT = 0, hitT = 0, hit = {} }
local FL  = { on = false, hb = 0, t0 = 0, tick = 0, snd = 0, k = 0, fxT = 0, boltT = 0 }
local FB  = { state = "none", t0 = 0, cd = 0, pos = V(0, 0, 0), v = V(0, 0, 0), age = 0, trail = 0, recT = -10 }
local DT  = { on = false, t0 = 0, dur = 5.4, fxT = 0, revive = false, order = {}, ptr = 1, thud = false, final = false }
local DTK = { COLLAPSE = 1.2, DISS0 = 2.4, DISS = 2.0 }
local HBS = { ents = {}, idx = {}, hp = 0, dead = false, hookSeen = false, ignoreUntil = 0, inBlast = false, retryAt = 0, sendT = 0,
              warn50 = false, warn25 = false, fireUntil = 0, blast = nil }
local HB_HUGE = 1e9

------------------------------------------------------------------------------
-- Описание модели (+X вперёд, +Y влево, +Z вверх). Начало - на уровне пола под грудью.
-- Уровни T: 1 силуэт, 2 детали, 3 мелочи, 4 тонкие детали. Родитель всегда не старше ребёнка.
-- Флаги: "h" - невидимый корень, "g" - светится, "c" - положение детали считает анимация (цепочка).
-- ВАЖНО (CPU): здесь хранятся только числа. Vector/Angle создаются при постройке детали (buildPart),
-- иначе запуск чипа съедал квоту процессора за один тик.
------------------------------------------------------------------------------
local BODY_Z = 56
local NB = 22
local BL, BW, BH, ZB, CUM, ZR = {}, {}, {}, {}, {}, {}
for i = 1, NB do
    local u = (i - 1) / (NB - 1)
    BL[i] = 36 - 12 * u ^ 1.5
    BW[i] = 8 + 38 * (1 - u) ^ 0.9
    BH[i] = BW[i] * 0.92
    ZB[i] = BODY_Z - (BODY_Z - 9) * u ^ 1.1
    CUM[i] = (i == 1) and 0 or (CUM[i - 1] + (BL[i - 1] + BL[i]) * 0.5)
    ZR[i] = BH[i] * 0.5 + 1.2
end
local NL   = { 26, 24, 22, 20 }
local NWd  = { 34, 30, 27, 25 }
local NPIT = { -32, -12, 14, 18 }
local HEAD_L, HEAD_PIT = 30, 12
local NREST, HEAD_REST = { -2, 0, -4, 0 }, 10
local WK_L = 14
local LEGS = {
    { n = "FL", seg = 1, side = 1,  x = 4, l1 = 24, l2 = 24, tw = 10, ph = 5.5 },
    { n = "FR", seg = 1, side = -1, x = 4, l1 = 24, l2 = 24, tw = 10, ph = 5.5 },
    { n = "RL", seg = 7, side = 1,  x = 0, l1 = 22, l2 = 22, tw = 12, ph = 5.5 },
    { n = "RR", seg = 7, side = -1, x = 0, l1 = 22, l2 = 22, tw = 12, ph = 5.5 },
}
for _, L in ipairs(LEGS) do
    L.hipZ = -BH[L.seg] * 0.3
    L.hipY = L.side * (BW[L.seg] * 0.5 - 1)
    local H = ZB[L.seg] + L.hipZ
    local need = clamp((H - 2.5 - ((L.seg == 1) and 2 or 4.5) - L.l1 * cos(rad(35))) / L.l2, 0.2, 1)
    L.r1 = -35
    L.r2 = deg(math.acos(need)) + 35
end

local defs, curT = {}, 1
local function T(n) curT = n end
local function PART(n, par, x, y, z, sx, sy, sz, col, flag, pit, yaw, rol)
    defs[#defs + 1] = { n = n, p = par, x = x, y = y, z = z, sx = sx, sy = sy, sz = sz, c = col, f = flag,
                        pit = pit or 0, yw = yaw or 0, rol = rol or 0, t = curT }
end
local function hasF(d, f) return d.f ~= nil and string.find(d.f, f, 1, true) ~= nil end

do
    local NONE = C(0, 0, 0, 0)
    local B1, B2, B3, B4 = C(36, 88, 192), C(50, 112, 212), C(64, 128, 226), C(128, 182, 240)
    local BELLY = C(198, 212, 230)
    local GD, GM, GL = C(52, 54, 66), C(112, 114, 128), C(176, 178, 192)
    local RED, TONG, TOOTH = C(172, 28, 40), C(214, 86, 98), C(244, 240, 226)
    local EC = CFG.EYE_COLOR
    local EYE  = C(EC[1], EC[2], EC[3])
    local IRIS = C(math.floor(lerp(EC[1], 255, 0.78)), math.floor(lerp(EC[2], 255, 0.78)), math.floor(lerp(EC[3], 255, 0.78)))
    local PUP, CYAN, WHITE = C(3, 8, 22), C(130, 225, 255), C(255, 255, 255)
    local NOSE = C(14, 40, 92)
    local WHISK = C(78, 150, 232)

    ------------- уровень 1: силуэт -------------
    T(1)
    PART("root", nil, 0, 0, 0, 1, 1, 1, NONE, "h")
    PART("s1", "root", 0, 0, BODY_Z, BL[1] * 1.08, BW[1], BH[1], B2, "c")
    for i = 2, NB do
        PART("s" .. i, "s1", -CUM[i], 0, 0, BL[i] * 1.1, BW[i], BH[i], (i % 2 == 0) and B3 or B2, "c")
    end
    local px = BL[1] * 0.5
    for j = 1, 4 do
        PART("n" .. j, (j == 1) and "s1" or ("n" .. (j - 1)), px + NL[j] * 0.5, 0, 0, NL[j] * 1.1, NWd[j], NWd[j] * 0.95,
             (j % 2 == 0) and B3 or B2, "c", NPIT[j], 0, 0)
        px = NL[j] * 0.5
    end
    PART("hd", "n4", NL[4] * 0.5 + HEAD_L * 0.5, 0, 0, HEAD_L, 30, 26, B2, "c", HEAD_PIT, 0, 0)
    PART("mz", "hd", 24, 0, -3, 30, 21, 14.5, B2)
    PART("nz", "mz", 17, 0, 1.5, 9, 25, 12.5, B1)
    PART("jw", "hd", 4, 0, -11.5, 6, 20, 5, B1)
    PART("jb", "jw", 19, 0, -0.5, 36, 19, 8, B2)
    for _, s in ipairs({ 1, -1 }) do
        local k = (s == 1) and "L" or "R"
        PART("hn" .. k, "hd", -9, s * 9, 14, 7, 6, 15, GD, nil, -38, 0, -s * 14)
    end
    for _, L in ipairs(LEGS) do
        PART("lt" .. L.n, "s" .. L.seg, L.x, L.hipY, L.hipZ - L.l1 * 0.5, L.tw, L.tw * 0.9, L.l1, B1, "c")
        PART("ls" .. L.n, "lt" .. L.n, 0, 0, -(L.l1 + L.l2) * 0.5, L.tw * 0.8, L.tw * 0.72, L.l2, B2, "c")
    end

    ------------- уровень 2: детали -------------
    T(2)
    for i = 1, 16 do
        PART("bl" .. i, "s" .. i, 0, 0, -BH[i] * 0.5 + 1.5, BL[i] * 0.95, BW[i] * 0.74, 4.5, BELLY)
    end
    for _, L in ipairs(LEGS) do
        PART("lp" .. L.n, "ls" .. L.n, L.ph * 0.47, 0, -(L.l2 * 0.5 + L.ph * 0.5), L.tw * 1.25, L.tw, L.ph, B1, "c")
    end
    PART("pal", "mz", 0, 0, -6.6, 28, 17, 1.8, RED)
    PART("jr", "jb", -1, 0, 4.2, 30, 14, 1.8, RED)
    PART("rdg1", "hd", 12, 0, 12.8, 22, 6, 3.5, GD)
    PART("rdg2", "mz", 0, 0, 8.4, 18, 5, 3, GD)
    for _, s in ipairs({ 1, -1 }) do
        local k = (s == 1) and "L" or "R"
        PART("ey" .. k, "hd", 15.8, s * 9, 8.6, 3.4, 6, 5.6, EYE, "g", 0, s * 15, 0)
        PART("ei" .. k, "ey" .. k, 0.9, 0, 0, 1.8, 4.8, 4.4, IRIS, "g")
        PART("br" .. k, "hd", 6, s * 11.6, 10.5, 16, 6, 4.5, B1, nil, 16, 0, 0)
        PART("lp" .. k, "mz", 0, s * 11.6, -6.2, 26, 3, 7, B4)
        PART("hm" .. k, "hn" .. k, -1.5, 0, 9, 6, 5, 14, GD, nil, -22, 0, 0)
    end
    PART("mh1", "hd", -17, 0, 7, 12, 10, 9, GD, nil, -14, 0, 0)
    PART("mh2", "hd", -14, 0, 14, 10, 8, 8, GD, nil, -25, 0, 0)
    for j = 1, 4 do
        PART("nm" .. j, "n" .. j, 0, 0, NWd[j] * 0.5 + 2.5, NL[j] * 0.85, 5.5, 8, GD, nil, -12, 0, 0)
    end
    PART("tt1", "s" .. NB, -10, 0, 0, 18, 4, 14, GD, nil, 20, 0, 0)

    ------------- уровень 3: мелочи -------------
    T(3)
    for i = 2, 20, 2 do
        PART("sp" .. i, "s" .. i, 0, 0, BH[i] * 0.5 + 3, BL[i] * 0.55, 3, 11, B1, nil, -20, 0, 0)
    end
    for _, L in ipairs(LEGS) do
        for q, y in ipairs({ -L.tw * 0.26, L.tw * 0.26 }) do
            PART("lc" .. L.n .. q, "lp" .. L.n, L.tw * 0.65, y, -0.6, L.tw * 0.6, 2.1, 2.1, GD)
        end
    end
    PART("fu1", "mz", 10, 8.5, -9.5, 2.6, 2.6, 8, TOOTH)
    PART("fu2", "mz", 10, -8.5, -9.5, 2.6, 2.6, 8, TOOTH)
    PART("fl1", "jb", 14, 7.5, 6, 2.2, 2.2, 7, TOOTH)
    PART("fl2", "jb", 14, -7.5, 6, 2.2, 2.2, 7, TOOTH)
    PART("tg", "jb", 2, 0, 5.2, 20, 6, 2, TONG)
    PART("ns1", "nz", 3.5, 8, 1, 3, 4, 4, NOSE)
    PART("ns2", "nz", 3.5, -8, 1, 3, 4, 4, NOSE)
    PART("nf1", "nz", -1, 10.5, 2, 7, 5, 8, B1)
    PART("nf2", "nz", -1, -10.5, 2, 7, 5, 8, B1)
    PART("lj1", "jb", 0, 10, 3, 30, 2.2, 5, B4)
    PART("lj2", "jb", 0, -10, 3, 30, 2.2, 5, B4)
    PART("bd1", "jb", -6, 0, -7, 9, 10, 10, GD)
    PART("bd2", "bd1", -3, 0, -7, 7, 7, 9, GM)
    for _, s in ipairs({ 1, -1 }) do
        local k = (s == 1) and "L" or "R"
        PART("ht" .. k, "hm" .. k, -1.5, 0, 8.5, 4.5, 3.6, 12, GL, nil, -22, 0, 0)
        PART("fr" .. k, "hd", -12, s * 14, 1, 12, 3, 15, B4, nil, -8, 0, -s * 34)
        PART("mt" .. k, "hd", -18, s * 11, -2, 12, 4, 10, GD)
        PART("cb" .. k, "hd", -4, s * 13.5, -9, 12, 4, 9, GM)
        local prev = "mz"
        for j = 1, 4 do
            local nm = "wk" .. k .. j
            if j == 1 then PART(nm, prev, 14 + WK_L * 0.5, s * 11, 1.5, WK_L, 2.6, 2.6, WHISK, "c")
            else PART(nm, prev, WK_L, 0, 0, WK_L, 2.6, 2.6, WHISK, "c") end
            prev = nm
        end
    end
    PART("tt2", "s" .. NB, -4, 0, 7, 10, 3, 12, GD, nil, -35, 0, 0)
    PART("tt3", "tt1", -9, 0, -3, 10, 3, 10, GD, nil, 40, 0, 0)
    PART("tf1", "tt1", -11, 0, 1.5, 22, 1.4, 12, B4, nil, 6, 0, 0)
    PART("tf2", "tt1", -7, 0, -5, 16, 1.4, 8, WHISK, nil, -8, 0, 0)

    ------------- уровень 4: тонкие детали -------------
    T(4)
    for _, s in ipairs({ 1, -1 }) do
        local k = (s == 1) and "L" or "R"
        PART("pu" .. k, "ey" .. k, 1.5, 0, 0, 1.8, 1.9, 4.8, PUP)
        PART("eh" .. k, "ey" .. k, 1.9, -s * 0.9, 1.5, 1.2, 1.3, 1.3, WHITE, "g")
        PART("ha" .. k, "hm" .. k, 3, 0, 2, 2.6, 2.6, 9, GM, nil, 55, 0, 0)
        PART("hr" .. k, "hn" .. k, 0, 0, -4, 8, 7, 2.2, GL)
        PART("bs" .. k, "br" .. k, -8, 0, 3.5, 6, 1.8, 5, GD, nil, -40, 0, 0)
    end
    PART("ti1", "mz", 16, 3, -8, 2, 2, 4, TOOTH)
    PART("ti2", "mz", 16, -3, -8, 2, 2, 4, TOOTH)
    PART("tj1", "jb", 17, 3, 5, 2, 2, 3.5, TOOTH)
    PART("tj2", "jb", 17, -3, 5, 2, 2, 3.5, TOOTH)
    PART("gem", "hd", 11, 0, 14.6, 5, 5, 2.6, CYAN, "g")
    for _, i in ipairs({ 2, 5, 8, 11 }) do
        for _, s in ipairs({ 1, -1 }) do
            PART("sc" .. i .. ((s == 1) and "L" or "R"), "s" .. i, 0, s * (BW[i] * 0.5 + 0.6), 0.5, BL[i] * 0.8, 1.8, BH[i] * 0.55, B4)
        end
    end
end
------------------------------------------------------------------------------
-- Сборка голограмм (постепенно): модель, потом молнии, фаербол, частицы
------------------------------------------------------------------------------
local ORG = chip():getPos() + V(0, 0, 40)
local parts, plist, pts, boltH, fbH = {}, {}, {}, {}, {}
local queue, qi = {}, 1
local BOLT_N, FB_N, PT_N = 16, 3, 18

do
    local ord, cnt = {}, { 0, 0, 0, 0 }
    for t = 1, 4 do
        for _, d in ipairs(defs) do
            if d.t == t then ord[#ord + 1] = d; cnt[t] = cnt[t] + 1 end
        end
    end
    local left = 0
    pcall(function() left = hologram.hologramsLeft() end)
    local take
    if CFG.DETAIL >= 1 then
        take = 0
        for t = 1, math.min(4, CFG.DETAIL) do take = take + cnt[t] end
        take = math.min(take, math.max(0, left - 4))
    else
        take = math.min(#ord, left - (BOLT_N + FB_N + PT_N + 2))
        if take < cnt[1] then take = math.min(cnt[1], math.max(0, left - 10)) end
    end
    for i = 1, take do queue[i] = ord[i] end
    queue.total, queue.cnt, queue.all, queue.left = take, cnt, #ord, left
end

local function buildPart(d)
    if d.p and not parts[d.p] then return end   -- родителя нет (не построен) - деталь пропускаем
    d.pos = V(d.x * SC, d.y * SC, d.z * SC)
    d.s = V(d.sx * SC, d.sy * SC, d.sz * SC)
    d.ang = A(d.pit, d.yw, d.rol)
    local h = hologram.create(ORG, A(0, 0, 0), CUBE, d.s / CUBE_UNIT)
    parts[d.n] = h
    plist[#plist + 1] = { h = h, d = d }
    h:setColor(d.c)
    if CFG.MATERIAL and CFG.MATERIAL ~= "" then pcall(h.setMaterial, h, CFG.MATERIAL) end
    if d.f == "h" then h:setRenderMode(4) end
    if hasF(d, "g") then pcall(h.suppressEngineLighting, h, true) end
    pcall(h.setNoDraw, h, true)                 -- пока дракон не вызван, детали скрыты
    if d.p then
        h:setParent(parts[d.p])
        h:setLocalPos(d.pos)
        h:setLocalAngles(d.ang)
    end
end

------------------------------------------------------------------------------
-- Показ/скрытие и масштаб деталей - ПОСТЕПЕННО (по несколько деталей за тик).
-- Раньше всё это делалось за один тик (330 деталей x несколько вызовов) и убивало чип по квоте CPU.
------------------------------------------------------------------------------
local SFJ = { on = false, vis = false, i = 1 }                       -- задание "показать / скрыть все детали"
local GRP = { i = 1, pending = false, k0 = 0, cover = 0 }            -- задание "применить масштаб ко всем деталям"

local function showForm(vis)
    AN.eyesClosed = nil
    WKS.L, WKS.R, AN.wkPos = {}, {}, nil
    SFJ.on, SFJ.vis, SFJ.i = true, vis, 1
end

function W.fk() return math.max(0.02, S.grow) end

local function growReq(restart)
    if restart then GRP.i, GRP.cover = 1, 0 end
    GRP.pending = true
end

function W.pump()
    local ld = cpuLoad()
    local b = (ld < 0.35) and 70 or ((ld < 0.55) and 40 or ((ld < 0.75) and 16 or 6))
    local n = #plist
    if n == 0 then return end
    if GRP.pending then
        if GRP.i == 1 then GRP.k0 = W.fk() end
        local k = W.fk()
        local c = 0
        while c < b and GRP.i <= n do
            local e = plist[GRP.i]
            local d, h = e.d, e.h
            h:setScale(d.s * (k / CUBE_UNIT))
            if d.p and not hasF(d, "c") then h:setLocalPos(d.pos * k) end
            GRP.i = GRP.i + 1
            c = c + 1
        end
        if GRP.i > n then
            GRP.cover = n
            GRP.i = 1
            GRP.pending = (S.gMode ~= 0) or (math.abs(GRP.k0 - W.fk()) > 0.002)   -- масштаб менялся во время прохода - ещё один проход
        elseif GRP.i - 1 > GRP.cover then
            GRP.cover = GRP.i - 1
        end
    end
    if SFJ.on then
        local lim = (SFJ.vis and GRP.pending) and GRP.cover or n     -- показываем только уже отмасштабированные
        local c = 0
        while c < b and SFJ.i <= lim do
            local e = plist[SFJ.i]
            pcall(e.h.setNoDraw, e.h, not SFJ.vis)
            SFJ.i = SFJ.i + 1
            c = c + 1
        end
        if SFJ.i > n then SFJ.on = false end
    end
end

------------------------------------------------------------------------------
-- Сеть
------------------------------------------------------------------------------
local function sendState()
    net.start("dr_state")
    net.writeBool(S.on)
    net.writeBool(S.fly ~= 0)
    net.send(ME)
end
local function sendRoots()
    if not S.ready then return end
    net.start("dr_roots")
    net.writeEntity(parts.root)
    net.send(ME)
end
local function sendShake(amp, dur)
    net.start("dr_shake")
    net.writeFloat(amp)
    net.writeFloat(dur)
    net.send(ME)
end
local function sendFade(dur)
    net.start("dr_fade")
    net.writeFloat(dur)
    net.send(ME)
end
local function sendDash(dur)
    net.start("dr_dash")
    net.writeFloat(dur)
    net.send(ME)
end
local function sendK()
    net.start("dr_k")
    net.writeFloat(S.runSpeed)
    net.send(ME)
end

------------------------------------------------------------------------------
-- Невидимость настоящего тела
------------------------------------------------------------------------------
local function hideWeapons(vis)
    pcall(function()
        for _, w in ipairs(ME:getWeapons()) do pcall(w.setNoDraw, w, not vis) end
    end)
end
local function setBodyVisible(vis)
    pcall(function() ME:setNoDraw(not vis) end)
    pcall(function() ME:setColor(vis and C(255, 255, 255, 255) or C(255, 255, 255, 0)) end)
    pcall(function() ME:setRenderMode(vis and 0 or 4) end)
    hideWeapons(vis)
end

------------------------------------------------------------------------------
-- Звуки
------------------------------------------------------------------------------
local function snd(path, pitch, vol, lvl)
    if type(path) == "table" then path = path[math.random(1, #path)] end
    vol = clamp((vol or 0.6) * CFG.SND_VOL, 0, 1)
    local ent = parts.root or ME
    local ok = pcall(function() ent:emitSound(path, lvl or CFG.SND_LVL, pitch or 100, vol) end)
    if not ok then pcall(function() ME:emitSound(path, lvl or CFG.SND_LVL, pitch or 100, vol) end) end
end

local SUCK = "ambient/levels/labs/teleport_preblast_suckin1.wav"
local SN = {
    step   = { "player/footsteps/dirt1.wav", "player/footsteps/dirt2.wav", "player/footsteps/dirt3.wav", "player/footsteps/grass1.wav" },
    roar   = { "npc/antlion_guard/angry1.wav", "npc/antlion_guard/angry2.wav", "npc/antlion_guard/angry3.wav", "npc/combine_gunship/gunship_moan.wav" },
    growl  = {  },
    swing  = {  },
    hit    = { "physics/flesh/flesh_impact_hard1.wav" },
    wind   = { "ambient/wind/windgust.wav", "ambient/wind/windgust_strong.wav" },
    thunder = { "ambient/atmosphere/thunder1.wav", "ambient/atmosphere/thunder2.wav", "ambient/atmosphere/thunder3.wav", "ambient/atmosphere/thunder4.wav" },
    zap    = { "ambient/energy/zap1.wav", "ambient/energy/zap2.wav", "ambient/energy/zap3.wav" },
    spark  = { "ambient/energy/spark1.wav", "ambient/energy/spark2.wav", "ambient/energy/spark3.wav" },
    boom   = { "ambient/explosions/explode_1.wav", "ambient/explosions/explode_2.wav", "ambient/explosions/explode_3.wav" },
    fire   = { "ambient/fire/gascan_ignite1.wav", "ambient/fire/ignite.wav" },
    flame  = { "ambient/fire/mtov_flame2.wav" },
    metal  = { "physics/metal/metal_solid_impact_bullet1.wav", "physics/metal/metal_solid_impact_bullet2.wav", "physics/metal/metal_solid_impact_bullet3.wav" },
}

------------------------------------------------------------------------------
-- Частицы (общий пул кубиков). kind: 1 пыль, 2 голубой туман, 3 обломок (свой цвет), 4 вспышка (свой цвет), 5 голубое пламя, 6 искра
------------------------------------------------------------------------------
local function pColor(p, u)
    local k = p.kind
    if k == 1 then
        local g = lerp(150, 100, u)
        return g * 0.9, g, g * 1.1, 160 * math.min(1, u * 8) * (1 - u)
    elseif k == 2 then
        return lerp(170, 90, u), lerp(210, 140, u), 255, 170 * math.min(1, u * 8) * (1 - u)
    elseif k == 3 then
        return p.col.r, p.col.g, p.col.b, 235 * (1 - u * u)
    elseif k == 5 then
        return lerp(215, 20, u), lerp(245, 80, u), lerp(255, 235, u), 230 * math.min(1, u * 10) * (1 - u) ^ 1.1
    elseif k == 6 then
        return 190, 235, 255, 255 * (1 - u)
    end
    return p.col.r, p.col.g, p.col.b, 235 * (1 - u) * (1 - u)
end

local function applyPart(p, u)
    local s = lerp(p.s0, p.s1, math.sqrt(u)) / CUBE_UNIT
    p.h:setPos(p.pos)
    p.h:setScale(V(s, s, s))
    local r, g, b, a = pColor(p, u)
    p.h:setColor(C(math.floor(clamp(r, 0, 255)), math.floor(clamp(g, 0, 255)),
                   math.floor(clamp(b, 0, 255)), math.floor(clamp(a, 0, 255))))
end

local function takePart()
    local best, bu = nil, -1
    for _, p in ipairs(pts) do
        if p.life <= 0 then return p end
        local u = p.life / p.max
        if u > bu then best, bu = p, u end
    end
    return best
end

local function spawn(pos, vel, s0, s1, life, kind, grav, drag, col)
    local p = takePart()
    if not p then return end
    p.pos, p.v = pos, vel
    p.s0, p.s1, p.max = s0, s1, life
    p.kind, p.grav, p.drag, p.col = kind, grav or 0, drag or 2, col
    p.life = 0.0001
    pcall(p.h.setAngles, p.h, A(rnd(0, 360), rnd(0, 360), rnd(0, 360)))
    applyPart(p, 0)
    pcall(p.h.setNoDraw, p.h, false)
end

local function pUpdate(dt)
    for _, p in ipairs(pts) do
        if p.life > 0 then
            p.life = p.life + dt
            local u = p.life / p.max
            if u >= 1 then
                p.life = 0
                pcall(p.h.setNoDraw, p.h, true)
            else
                local d = 1 - math.min(1, p.drag * dt)
                p.v = V(p.v.x * d, p.v.y * d, p.v.z * d + p.grav * dt)
                p.pos = p.pos + p.v * dt
                applyPart(p, u)
            end
        end
    end
end

local function newHidden(scale)
    local ok, h = pcall(hologram.create, ORG, A(0, 0, 0), CUBE, scale or V(0.1, 0.1, 0.1))
    if not ok or not h then return nil end
    h:setRenderMode(4)
    h:setColor(C(255, 255, 255, 0))
    if CFG.MATERIAL and CFG.MATERIAL ~= "" then pcall(h.setMaterial, h, CFG.MATERIAL) end
    pcall(h.suppressEngineLighting, h, true)
    pcall(h.setNoDraw, h, true)
    return h
end

local function buildPt()
    local h = newHidden()
    if not h then return end
    pts[#pts + 1] = { h = h, life = 0, max = 1, pos = ORG, v = V(0, 0, 0), s0 = 1, s1 = 1, kind = 1, grav = 0, drag = 2 }
end
local function buildBolt()
    local h = newHidden()
    if h then boltH[#boltH + 1] = h end
end
local function buildFb()
    local h = newHidden()
    if h then fbH[#fbH + 1] = h end
end

-- пыль, вспышки, взрывы (всё голубое)
function W.dust(pos, n, kk, speed)
    for i = 1, n do
        spawn(pos + rdir() * 10 * kk, (rdir() * (speed or 130) + V(0, 0, 40)) * kk, 8 * kk, 28 * kk, rnd(0.5, 0.9), 1, 20, 2.2)
    end
end

function W.boomFx(pos, n, big)
    local kk = SC * big
    local t1 = n:cross(V(0, 0, 1))
    if t1:getLength() < 0.2 then t1 = n:cross(V(1, 0, 0)) end
    t1 = t1 / t1:getLength()
    local t2 = n:cross(t1)
    local c = pos + n * 6
    spawn(c, V(0, 0, 0), 10 * kk, 80 * kk, 0.28, 4, 0, 2, C(190, 235, 255))
    for i = 1, 5 do
        local a = math.rad(i * 72 + rnd(-10, 10))
        spawn(c, (t1 * math.cos(a) + t2 * math.sin(a)) * rnd(200, 320) * kk + n * 30, 9 * kk, 32 * kk, rnd(0.5, 0.8), 5, 0, 2.4)
    end
    for i = 1, 3 do
        spawn(c, (n + rdir() * 0.9) * rnd(200, 380) * kk, 4 * kk, 2.5 * kk, rnd(0.6, 1.0), 6, -380, 0.8)
    end
end

-- кольцо вспышек, расходящееся по горизонтали (ударная волна)
function W.ringFx(c, R, n, big)
    n = n or 8
    for i = 1, n do
        local a = (i - 1) * 2 * PI / n + rnd(-0.2, 0.2)
        local dir = V(cos(a), sin(a), 0)
        spawn(c + dir * 8, dir * (R * 2.6) + V(0, 0, 25), 10 * big, 30 * big, 0.38, 4, 0, 3.2, C(120, 200, 255))
    end
end

function W.morphFx(pos, toForm)
    local kk = SC
    spawn(pos, V(0, 0, 0), 16 * kk, 120 * kk, 0.4, 4, 0, 2, toForm and C(110, 190, 255) or C(200, 235, 255))
    for i = 1, 5 do
        spawn(pos + rdir() * 10, rdir() * rnd(80, 200) * kk, 14 * kk, 46 * kk, rnd(0.9, 1.5), 2, 10, 1.6)
    end
    for i = 1, 4 do
        spawn(pos + rdir() * 14, (rdir() * rnd(60, 150) + V(0, 0, 40)) * kk, 4 * kk, 3 * kk, rnd(1.0, 1.6), 6, -55, 1.3)
    end
    for i = 1, 4 do W.boltStart(pos + V(0, 0, 20 * kk), pos + V(0, 0, 20 * kk) + rdir() * rnd(60, 110) * kk, 0.25, 2.2 * kk) end
end

local FLASH = {}
function W.flashPart(name, now, dur)    -- деталь на миг вспыхивает светлым и возвращает цвет
    local h = parts[name]
    if not h then return end
    local f = FLASH[name]
    if not f then
        local ok, col = pcall(h.getColor, h)
        if not ok or not col then return end
        f = { col = col }
        FLASH[name] = f
        pcall(h.setColor, h, C(215, 245, 255))
    end
    f.t = now + dur
end
function W.flashTick(now)
    for name, f in pairs(FLASH) do
        if now >= f.t then
            local h = parts[name]
            if h then pcall(h.setColor, h, f.col) end
            FLASH[name] = nil
        end
    end
end

function W.hitFx(pos)
    local kk = SC
    spawn(pos, V(0, 0, 0), 8 * kk, 46 * kk, 0.3, 4, 0, 2, C(190, 235, 255))
    for i = 1, 2 do
        spawn(pos, (rdir() * rnd(80, 220) + V(0, 0, 60)) * kk, 3 * kk, 2.5 * kk, rnd(0.5, 1.0), 3, -500, 0.5, C(200, 40, 40))
    end
end

------------------------------------------------------------------------------
-- Голубые молнии: 4 молнии по 4 звена (зигзаг), форма перебрасывается каждые ~0.045 с - трещат
------------------------------------------------------------------------------
local BOLT = { { on = false }, { on = false }, { on = false }, { on = false } }

function W.boltRoll(B)
    local d = B.b - B.a
    local len = d:getLength()
    if len < 1 then return end
    local dir = d / len
    local t1 = dir:cross(V(0, 0, 1))
    if t1:getLength() < 0.2 then t1 = dir:cross(V(1, 0, 0)) end
    t1 = t1 / t1:getLength()
    local t2 = dir:cross(t1)
    local amp = math.min(len * 0.16, 70 * SC)
    B.pts = { B.a }
    for i = 1, 3 do
        B.pts[#B.pts + 1] = B.a + d * (i / 4) + (t1 * rnd(-1, 1) + t2 * rnd(-1, 1)) * amp
    end
    B.pts[#B.pts + 1] = B.b
end

function W.boltStart(a, bp, life, w)
    if #boltH < BOLT_N then return end
    local pick, old = 1, 1e9
    for i = 1, 4 do
        local B = BOLT[i]
        if not B.on then pick = i; break end
        if B.t0 < old then pick, old = i, B.t0 end
    end
    local B = BOLT[pick]
    B.on, B.t0, B.life, B.a, B.b, B.w, B.roll = true, timer.curtime(), life, a, bp, w or 1.6 * SC, 0
    W.boltRoll(B)
end

function W.boltTick(now)
    for i = 1, 4 do
        local B = BOLT[i]
        if B.on then
            local u = (now - B.t0) / B.life
            local base = (i - 1) * 4
            if u >= 1 or not B.pts then
                B.on = false
                for j = 1, 4 do
                    local h = boltH[base + j]
                    if h then pcall(h.setNoDraw, h, true) end
                end
            else
                if now >= B.roll then B.roll = now + 0.045; W.boltRoll(B) end
                local alpha = clamp(255 * (1 - u) * (0.6 + 0.4 * sin(now * 70 + i * 3)), 0, 255)
                local col = (i % 2 == 0) and C(205, 238, 255, math.floor(alpha)) or C(90, 190, 255, math.floor(alpha))
                for j = 1, 4 do
                    local h = boltH[base + j]
                    local p1, p2 = B.pts[j], B.pts[j + 1]
                    if h and p1 and p2 then
                        local d = p2 - p1
                        local len = d:getLength()
                        if len > 0.5 then
                            h:setPos((p1 + p2) * 0.5)
                            h:setAngles(d:getAngle())
                            h:setScale(V(len + 1.5, B.w, B.w) / CUBE_UNIT)
                            h:setColor(col)
                            h:setNoDraw(false)
                        end
                    end
                end
            end
        end
    end
end

function SK.partPos(n)
    local h = parts[n]
    if not h then return nil end
    local ok, p = pcall(function() return h:getPos() end)
    if ok then return p end
    return nil
end

-- постоянные голубые молнии по всему телу дракона и между рогами
function W.auraTick(dt, now, boost)
    if CFG.AURA <= 0 then return end
    AN.auraT = AN.auraT - dt
    if AN.auraT > 0 then return end
    AN.auraT = rnd(0.07, 0.2) / (CFG.AURA * boost)
    local k = SC
    local r = math.random()
    if r < 0.2 and parts.htL and parts.htR then
        local a, b = SK.partPos("htL"), SK.partPos("htR")
        if a and b then W.boltStart(a, b, rnd(0.08, 0.16), 1.4 * k) return end
    end
    local i
    if r < 0.5 then i = math.random(1, 4) else i = math.random(1, NB) end
    local c = SK.partPos("s" .. i)
    if r < 0.38 then c = SK.partPos("hd") or c end
    if not c then return end
    local a = c + rdir() * (BW[i] * 0.4 + 4) * k
    local dir = rdir()
    W.boltStart(a, a + dir * rnd(24, 62) * k, rnd(0.1, 0.2), 1.4 * k)
    spawn(a, rdir() * 60 * k, 4 * k, 2 * k, rnd(0.3, 0.6), 6, 0, 1.5)
    if math.random() < 0.2 then snd(SN.spark, rnd(110, 140), 0.22, 65) end
end

------------------------------------------------------------------------------
-- Мир: фильтр, прицел, скорость, перенос игрока, полёт
------------------------------------------------------------------------------
function W.filt()
    local list = { ME }
    for _, r in pairs(HBS.ents) do
        if r.ent and validEnt(r.ent) then list[#list + 1] = r.ent end
    end
    if #list == 1 then return ME end
    return list
end

function W.feet() return P.pos - V(0, 0, BODY_OFF) end

function W.aimOrigin()
    if CFG.THIRD_PERSON then return W.feet() + V(0, 0, CFG.CAM_UP * SC) end
    return ME:getShootPos()
end

function W.aimPoint(range)
    local fwd = ME:getEyeAngles():getForward()
    local o = W.aimOrigin()
    local flt = W.filt()
    local tr = trace.line(o, o + fwd * range, flt, MASK_SOLID)
    if tr.Hit and not tr.StartSolid then
        local n = tr.HitNormal
        if n:getLength() < 0.1 then n = V(0, 0, 1) end
        return tr.HitPos, n
    end
    return o + fwd * range, V(0, 0, 1)
end

-- видна ли точка p из точки o (стены между ними блокируют урон)
function W.visible(o, p)
    local ok, tr = pcall(trace.line, o, p, W.filt(), MASK_WORLD)
    if not ok or not tr then return true end
    return not tr.Hit
end

function W.onGround()
    local ok, r = pcall(function() return ME:isOnGround() end)
    if ok then return r and true or false end
    return true
end

function W.detectMover()
    S.canMT  = pcall(function() ME:setMoveType(ME:getMoveType()) end)
    S.canPos = pcall(function() ME:setPos(ME:getPos()) end)
    S.canVel = pcall(function() ME:setVelocity(V(0, 0, 0)) end)
end

function W.carryBody()
    pcall(function() ME:setPos(P.pos - V(0, 0, BODY_OFF)) end)
    pcall(function() ME:setVelocity(-ME:getVelocity()) end)
end

-- задать скорость игрока (setVelocity прибавляет, поэтому вычитаем текущую)
function W.vel(v)
    pcall(function() ME:setVelocity(v - ME:getVelocity()) end)
end

function W.speeds() return CFG.WALK_SPEED, S.runSpeed end

function W.applySpeed(restore)
    local w, r
    if restore then w, r = S.origWalk or 200, S.origRun or 400
    else w, r = W.speeds() end
    local ok1 = pcall(function() ME:setWalkSpeed(w) end)
    local ok2 = pcall(function() ME:setRunSpeed(r) end)
    if not restore then
        S.canSpeed = (ok1 and ok2) and true or false
        if not S.canSpeed then
            say("nospeed", "Нет права менять скорость игрока (setWalkSpeed / setRunSpeed) - бег разгоняется через setVelocity.", 30)
        end
    end
    wout("Speed", S.runSpeed)
end

function W.boostMove(dt, ea)
    if S.canSpeed or not W.onGround() then return end
    local fwd, side = kd(IN.FWD) - kd(IN.BACK), kd(IN.RIGHT) - kd(IN.LEFT)
    if fwd == 0 and side == 0 then return end
    local fa = A(0, ea.y, 0)
    local w = fa:getForward() * fwd + fa:getRight() * side
    local l = w:getLength()
    if l < 0.01 then return end
    w = w / l
    local wsp, rsp = W.speeds()
    local sp = ME:keyDown(IN.SPEED) and rsp or wsp
    local vel = ME:getVelocity()
    local d = V(w.x * sp - vel.x, w.y * sp - vel.y, 0)
    if d:getLength() < 5 then return end
    pcall(function() ME:setVelocity(d) end)
end

-- после посадки не даём разбиться: ограничиваем скорость падения
local FG = { on = false, t = 0, min = 0 }
function SK.fallGuard(now)
    if not FG.on then return end
    if now > FG.t or (now > FG.min and W.onGround()) then FG.on = false return end
    pcall(function()
        local vz = ME:getVelocity().z
        if vz < -CFG.FALL_MAX then ME:setVelocity(V(0, 0, -CFG.FALL_MAX - vz)) end
    end)
end
function SK.fallArm(now)
    if CFG.SAFE_FALL then FG.on, FG.t, FG.min = true, now + 8, now + 0.5 end
end

------------------------------------------------------------------------------
-- Полёт
------------------------------------------------------------------------------
local HULL_MIN, HULL_MAX = V(-18, -18, -34), V(18, 18, 34)

function W.groundAt(x, y, zref, up)
    local tr = trace.line(V(x, y, zref + (up or 64)), V(x, y, zref - 4000), W.filt(), MASK_WORLD)
    if tr.Hit and not tr.StartSolid then return tr.HitPos.z end
    return nil
end

function W.altitude()
    local fz = P.pos.z - BODY_OFF
    local g = W.groundAt(P.pos.x, P.pos.y, P.pos.z, 30)
    local alt = g and math.max(0, fz - g) or 9999
    return alt, g
end

function W.flyMove(dt, wx, wy, wz, snap)
    if snap then
        P.vx, P.vy, P.vz = wx, wy, wz
    else
        local k = math.min(1, dt * CFG.FLY_ACCEL)
        P.vx, P.vy, P.vz = lerp(P.vx, wx, k), lerp(P.vy, wy, k), lerp(P.vz, wz, k)
    end
    local flt = W.filt()
    local p0 = P.pos
    local function axis(p, d)
        if d:getLength() < 0.001 then return p end
        local tr = trace.hull(p, p + d, HULL_MIN, HULL_MAX, flt, MASK_MOVE)
        if tr.StartSolid then return p + d end
        return tr.HitPos
    end
    local d = V(P.vx, P.vy, P.vz) * dt
    local p = axis(p0, V(d.x, 0, 0))
    p = axis(p, V(0, d.y, 0))
    p = axis(p, V(0, 0, d.z))
    local m = p - p0
    if math.abs(m.x) < math.abs(d.x) * 0.5 then P.vx = 0 end
    if math.abs(m.y) < math.abs(d.y) * 0.5 then P.vy = 0 end
    if math.abs(m.z) < math.abs(d.z) * 0.5 then P.vz = 0 end
    P.pos = p
end

function W.canAct()
    return S.on and S.form == "dragon" and S.grow >= 0.97 and not S.shrink and not DT.on
end

function W.flyStart(now)
    if S.fly ~= 0 or not W.canAct() or DS.on or SK.po.on then return end
    W.detectMover()
    if not S.canPos then
        say("nopos", "У чипа нет права setPos - полёт (N) не заработает. Выдай право в окне разрешений и нажми N ещё раз.", 10)
        return
    end
    S.fly, S.flyT0 = 1, now
    if S.canMT then pcall(function() ME:setMoveType(MT_NONE) end) end
    S.carried = true
    P.pos = ME:getPos() + V(0, 0, BODY_OFF)
    P.vx, P.vy, P.vz = 0, 0, CFG.FLY_TAKEOFF
    wout("Flying", 1)
    sendState()
    W.dust(W.feet(), 5, SC, 220)
    W.ringFx(W.feet() + V(0, 0, 6), 160 * SC, 8, SC)
    snd(SN.wind, rnd(90, 110), 0.7, 85)
    snd(SN.roar, rnd(120, 140), 0.5, 85)
    sendShake(0.25, 0.3)
end

function W.flyLand(now)
    if S.fly ~= 1 then return end
    S.fly = 2
    sendState()
end

-- вернуть управление движку
function W.flyEnd()
    if S.fly == 0 and not S.carried then return end
    S.fly = 0
    if S.carried then
        if S.canMT then pcall(function() ME:setMoveType(S.origMT or MT_WALK) end) end
        pcall(function() ME:setVelocity(-ME:getVelocity()) end)
        S.carried = false
    end
    P.vx, P.vy, P.vz = 0, 0, 0
    SK.fallArm(timer.curtime())
    wout("Flying", 0)
    sendState()
end

function W.flyStep(dt, now, ea)
    local fwd, side, up = kd(IN.FWD) - kd(IN.BACK), kd(IN.RIGHT) - kd(IN.LEFT), kd(IN.JUMP) - kd(IN.DUCK)
    local run = ME:keyDown(IN.SPEED)
    local alt, g = W.altitude()
    local wx, wy, wz, snap = 0, 0, 0, false
    if DS.on then
        local v = DS.dir * CFG.DASH_SPEED
        wx, wy, wz, snap = v.x, v.y, v.z, true
    elseif S.fly == 2 then
        local fa = A(0, ea.y, 0)
        local w = fa:getForward() * fwd + fa:getRight() * side
        wx, wy = w.x * CFG.FLY_SPEED * 0.3, w.y * CFG.FLY_SPEED * 0.3
        wz = -clamp(alt * 2.5 + 40, 40, CFG.LAND_SPEED)
    else
        local w = ea:getForward() * fwd + ea:getRight() * side + V(0, 0, up)
        local wl = w:getLength()
        if wl > 1 then w = w / wl end
        local sp = CFG.FLY_SPEED * (run and CFG.FLY_SPRINT or 1)
        wx, wy, wz = w.x * sp, w.y * sp, w.z * sp
        if up < 0 and alt <= 14 then S.fly = 2; sendState() end      -- CTRL у земли - посадка
    end
    W.flyMove(dt, wx, wy, wz, snap)
    if S.fly == 2 and alt <= 10 and not DS.on then                   -- коснулись земли
        if g then P.pos = V(P.pos.x, P.pos.y, g + BODY_OFF + 1) end
        W.carryBody()
        W.flyEnd()
        local feet = W.feet()
        W.dust(feet, 6, SC, 260)
        W.ringFx(feet + V(0, 0, 6), 220 * SC, 10, SC * 1.2)
        for i = 1, 3 do W.boltStart(feet + V(0, 0, 10), feet + V(0, 0, 10) + rdir() * rnd(50, 110) * SC, 0.25, 2 * SC) end
        snd(SN.zap, rnd(90, 110), 0.7, 90)
        sendShake(0.35, 0.3)
        return
    end
    W.carryBody()
end

------------------------------------------------------------------------------
-- УРОН: только game.blastDamage - маленький взрыв в центре каждой цели
------------------------------------------------------------------------------
function SK.targetKind(e)
    local kind
    pcall(function()
        if e:isPlayer() then kind = "player" elseif e:isNPC() then kind = "npc" end
    end)
    return kind
end

function SK.allowed(kind)
    if kind == "player" then return CFG.DMG_PLAYERS end
    if kind == "npc" then return CFG.DMG_NPC end
    return false
end

function SK.blastCenter(e, kind)
    local c
    if kind == "player" then pcall(function() c = e:getEyePos() end) end
    if not c then pcall(function() c = e:localToWorld(e:obbCenter()) end) end
    if not c then pcall(function() c = e:getPos() + V(0, 0, 34) end) end
    return c
end

function SK.entCenter(e)
    local c
    pcall(function() c = e:getPos() + V(0, 0, 34) end)
    return c or V(0, 0, 0)
end

function SK.distToOwner(c)
    local mn, mx, pos = V(-16, -16, 0), V(16, 16, 72), V(0, 0, 0)
    pcall(function() mn = ME:obbMins() end)
    pcall(function() mx = ME:obbMaxs() end)
    pcall(function() pos = ME:getPos() end)
    local dx = math.max(mn.x + pos.x - c.x, 0, c.x - (mx.x + pos.x))
    local dy = math.max(mn.y + pos.y - c.y, 0, c.y - (mx.y + pos.y))
    local dz = math.max(mn.z + pos.z - c.z, 0, c.z - (mx.z + pos.z))
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

SK.minR = 24

function SK.blastAt(c, R, dmg)
    if not (game and game.blastDamage) then
        say("noblast", "В этой версии Starfall нет game.blastDamage.", 10)
        return nil
    end
    local rr = math.min(R, SK.distToOwner(c) - 4)
    if rr < SK.minR then return nil end
    HBS.ignoreUntil = timer.curtime() + 0.05      -- свои взрывы не считаем уроном по хитбоксу
    HBS.inBlast = true
    local ok, err = pcall(game.blastDamage, c, rr, dmg)
    HBS.inBlast = false
    if not ok then
        local txt = (type(err) == "table") and tostring(err.message or "?") or tostring(err)
        say("noblast", "game.blastDamage не сработал (" .. txt .. ") - выдай право game.blastDamage в окне разрешений.", 10)
        return nil
    end
    return rr
end

function SK.hurt(e, kind, dmg)
    if not validEnt(e) then return false end
    local c = SK.blastCenter(e, kind)
    if not c then return false end
    return SK.blastAt(c, CFG.BLAST_R, dmg) ~= nil
end

function SK.countHit(e)
    S.strikeN = S.strikeN + 1
    wout("Strike", S.strikeN)
    wout("StrikeEnt", e)
end

-- Список целей (игроки + NPC) обновляется раз в 0.8 с (и только когда нужен: урон, прыжок на жертву).
SK.tgt = { t = -1, list = {} }
function SK.targets(now)
    if now < SK.tgt.t then return SK.tgt.list end
    SK.tgt.t = now + 0.8
    local list = {}
    local function add(arr)
        for _, e in ipairs(arr or {}) do
            if validEnt(e) and not sameEnt(e, ME) then
                local kind = SK.targetKind(e)
                if kind and SK.allowed(kind) then list[#list + 1] = { e = e, kind = kind } end
            end
        end
    end
    local ok, pl = pcall(find.allPlayers)
    if ok then add(pl) end
    local ok2, ns = pcall(find.byClass, "npc_*")
    if ok2 then add(ns) end
    SK.tgt.list = list
    return list
end

function SK.areaDamage(c, R, dmg, fall)
    local n = 0
    for _, t in ipairs(SK.targets(timer.curtime())) do
        local e = t.e
        if validEnt(e) then
            local ep = SK.entCenter(e)
            local d = (ep - c):getLength()
            if d <= R + 24 * SC then
                SK.hurt(e, t.kind, dmg * (1 - fall * clamp(d / R, 0, 1)))
                SK.countHit(e)
                if n < 4 then W.hitFx(ep) end
                n = n + 1
            end
        end
    end
    return n
end

-- урон по конусу (струя пламени)
function SK.coneDamage(o, dir, range, r0, r1, dmg, maxHits)
    local n = 0
    for _, t in ipairs(SK.targets(timer.curtime())) do
        if n >= (maxHits or 3) then break end
        local e = t.e
        if validEnt(e) then
            local ep = SK.entCenter(e)
            local v = ep - o
            local along = v:dot(dir)
            if along > -20 and along < range + 30 then
                local rr = lerp(r0, r1, clamp(along / range, 0, 1)) + 26 * SC
                if v:getLengthSqr() - along * along < rr * rr and W.visible(o, ep) then
                    if SK.hurt(e, t.kind, dmg) then SK.countHit(e); n = n + 1 end
                end
            end
        end
    end
    return n
end

function SK.killOwner()
    local function dead()
        local a = true
        pcall(function() a = ME:isAlive() end)
        return not a
    end
    local c = ME:getPos() + V(0, 0, 36)
    if game and game.blastDamage then pcall(game.blastDamage, c, 60, 1000000) end
    if dead() then return true end
    pcall(function() ME:applyDamage(1000000, ME, ME) end)
    if dead() then return true end
    pcall(function() ME:setHealth(0) end)
    if dead() then return true end
    pcall(function() ME:kill() end)
    return dead()
end

------------------------------------------------------------------------------
-- ХИТБОКС: невидимые пропы-кубы вдоль всего тела. Общее здоровье HIT_HP.
-- Нет слотов пропов - убери нижние строки таблицы HBG (чип работает с теми, что создались)
------------------------------------------------------------------------------
local HBM = {
    { "models/hunter/blocks/cube2x2x2.mdl", 24 },
    { "models/hunter/blocks/cube2x2x2.mdl", 36 },
    { "models/hunter/blocks/cube2x2x2.mdl", 47.5 },
    { "models/hunter/blocks/cube2x2x2.mdl", 95 },
    { "models/hunter/blocks/cube3x3x3.mdl", 142.5 },
    { "models/hunter/blocks/cube4x4x4.mdl", 190 },
}
local HBG = {
    { size = 120 },                                    -- грудь, основание шеи и ты
    { part = "hd",  fwd = 10, size = 108 },            -- голова с рогами и шея
    { part = "s3",  size = 120 },                      -- туловище
    { part = "s6",  size = 116 },
    { part = "s9",  size = 110 },
    { part = "s12", size = 104 },
    { part = "s15", size = 100 },
    { part = "s18", size = 96 },
    { part = "s21", size = 100 },                      -- конец хвоста с кистью
}

function HB.size(i) return HBG[i].size * SC * CFG.HIT_PAD end

function HB.pose(i)
    local g = HBG[i]
    if not g.part then
        local f = A(0, P.yaw, 0):getForward()
        return W.feet() + f * (22 * SC) + V(0, 0, 40 * SC), P.yaw
    end
    local h = parts[g.part]
    if not h then return nil end
    local ok, p, a = pcall(function() return h:getPos(), h:getAngles() end)
    if not ok or not p then return nil end
    if g.fwd then p = p + a:getForward() * (g.fwd * SC) end
    return p, a.y
end

function HB.pick(sz)
    local best, bc = 1, 1e9
    for i, m in ipairs(HBM) do
        local c = math.abs(math.log(sz / m[2]))
        if sz > m[2] then c = c * 0.7 end
        if c < bc then best, bc = i, c end
    end
    return best
end

function HB.alive(r) return r and r.ent and validEnt(r.ent) end
function HB.any()
    for _, r in pairs(HBS.ents) do
        if HB.alive(r) then return true end
    end
    return false
end
function HB.indexOf(e)
    local ok, id = pcall(function() return e:entIndex() end)
    if not ok then return nil end
    local i = HBS.idx[id]
    if i and HBS.ents[i] and HBS.ents[i].ent then return i end
    return nil
end

function HB.send(force)
    local now = timer.curtime()
    if not force and now < HBS.sendT then HBS.dirty = true return end
    HBS.dirty = false
    HBS.sendT = now + 0.1
    wout("HP", math.max(0, HBS.hp))
    net.start("dr_hp")
    net.writeFloat(math.max(0, HBS.hp))
    net.writeFloat(CFG.HIT_HP)
    net.writeBool(HB.any() and not HBS.dead)
    net.send(ME)
end

function HB.reset()
    HBS.hp, HBS.dead, HBS.retryAt, HBS.hookSeen = CFG.HIT_HP, false, 0, false
    HBS.warn50, HBS.warn25 = false, false
    HB.send(true)
end

function HB.remove()
    for _, r in pairs(HBS.ents) do
        if r.ent then pcall(function() r.ent:remove() end) end
    end
    HBS.ents = {}
    HBS.idx = {}
    HB.send(true)
end

function HB.spawnOne(i)
    local sz = HB.size(i)
    local pos, yaw = HB.pose(i)
    if not pos then return false end
    local mi = HB.pick(sz)
    local ent
    local order = { mi }
    for j = 1, #HBM do if j ~= mi then order[#order + 1] = j end end
    for _, j in ipairs(order) do
        local ok, e = pcall(prop.create, pos, A(0, yaw, 0), HBM[j][1], true)
        if ok and validEnt(e) then ent, mi = e, j; break end
    end
    if not ent then return false end
    local r = { ent = ent, ratio = 1, engine = false, engPrev = HB_HUGE }
    HBS.ents[i] = r
    pcall(function() HBS.idx[ent:entIndex()] = i end)
    pcall(function() ent:setCollisionGroup((COLLISION_GROUP and COLLISION_GROUP.WEAPON) or 11) end)   -- не толкает игроков, но пули попадают
    if CFG.HIT_VISIBLE then
        pcall(function() ent:setColor(C(120, 200, 255, 90)); ent:setRenderMode(4) end)
    else
        pcall(function() ent:setNoDraw(true) end)
        pcall(function() ent:setColor(C(255, 255, 255, 0)); ent:setRenderMode(4) end)
    end
    pcall(function() ent:setHealth(HB_HUGE); r.engine = true; r.engPrev = HB_HUGE end)   -- запасной способ измерять урон
    r.ratio = clamp(sz / HBM[mi][2], 0.2, 6)
    pcall(function() ent:setModelScale(r.ratio, 0) end)
    return true
end

-- пропы создаются по 2 за вызов (раньше - все 9 за один тик, это давало скачок CPU)
function HB.spawn()
    local now = timer.curtime()
    HBS.retryAt = now + 0.05
    if not CFG.HIT_ENABLED or HBS.dead or not parts.root then return end
    local okL, left = pcall(function() return prop.propsLeft() end)
    if okL and left ~= nil and left <= 0 then
        say("nohit", "Хитбокс не создан: нет свободных слотов пропов.", 15)
        HBS.retryAt = now + 2
        return
    end
    local made, missing = 0, 0
    for i = 1, #HBG do
        if not HB.alive(HBS.ents[i]) then
            HBS.ents[i] = nil
            if made < 2 and HB.spawnOne(i) then made = made + 1 end
            if not HB.alive(HBS.ents[i]) then missing = missing + 1 end
        end
    end
    if missing == 0 then
        HBS.retryAt = now + 2
        HB.send(true)
    elseif made == 0 then
        HBS.retryAt = now + 2
        if HB.any() then
            say("nohit2", "Создана только часть пропов хитбокса (лимит пропов) - тело закрыто не полностью.", 15)
            HB.send(true)
        else
            say("nohit", "Хитбокс не создан: выдай чипу право prop.create (Spawn props) и проверь лимит пропов. Пока дракон неуязвим.", 15)
        end
    end
end

function HB.die()
    if HBS.dead then return end
    HBS.dead, HBS.hp = true, 0
    local c = W.feet() + V(0, 0, 40 * SC)
    W.boomFx(c, V(0, 0, 1), 2.2)
    W.ringFx(c, 260 * SC, 10, SC * 1.4)
    snd(SN.boom, rnd(70, 90), 1.0, 100)
    snd(SN.thunder, rnd(80, 100), 0.8, 100)
    sendShake(1.0, 0.8)
    wout("Boom", 1)
    timer.simple(0.3, function() wout("Boom", 0) end)
    print("[Dragon] Хитбокс разрушен - здоровье кончилось!")
    HB.remove()
    if CFG.HIT_KILL_OWNER then
        if not SK.killOwner() then
            say("nokill", "Не удалось убить владельца (нужны права game.blastDamage / applyDamage / setHealth). Дракон просто распадается.", 15)
            if S.on then W.deathStart(true) end
        end
    elseif S.on then
        W.deathStart(true)
    end
end

function HB.hurt(amount, dpos)
    if HBS.dead or not (amount and amount > 0) then return end
    HBS.hp = HBS.hp - amount
    local now = timer.curtime()
    local feet = W.feet()
    local bestI, bd = math.random(1, NB), 1e18
    local hasPos = dpos and dpos:getLengthSqr() > 1
    if hasPos then
        for i = 1, NB, 2 do
            local sp = SK.partPos("s" .. i)
            if sp then
                local d = (sp - dpos):getLengthSqr()
                if d < bd then bd, bestI = d, i end
            end
        end
    end
    local p = SK.partPos("s" .. bestI) or (feet + V(0, 0, 30 * SC))
    AN.flinchT0, AN.flinchS = now, clamp(amount / 160, 0.4, 1.3)
    if hasPos then AN.flinchSide = ((dpos - feet):dot(A(0, P.yaw, 0):getRight()) >= 0) and 1 or -1
    else AN.flinchSide = (math.random() < 0.5) and 1 or -1 end
    for i = math.max(1, bestI - 1), math.min(NB, bestI + 1) do W.flashPart("s" .. i, now, 0.14) end   -- место удара вспыхивает
    W.hitFx(p)
    if math.random() < 0.6 then W.boltStart(p, p + rdir() * rnd(30, 70) * SC, 0.18, 1.8 * SC) end
    snd(SN.metal, rnd(90, 110), 0.5, 85)
    snd(SN.growl, rnd(95, 120), 0.5, 80)
    if amount >= 150 or (HBS.hp < CFG.HIT_HP * 0.3 and math.random() < 0.35) then
        AN.roarT0 = now
        snd(SN.roar, rnd(105, 125), 0.5, 90)
    end
    sendShake(clamp(amount / 800, 0.12, 0.5), 0.25)
    if HBS.hp <= 0 then HB.die() return end
    HB.send(false)
    if not HBS.warn50 and HBS.hp <= CFG.HIT_HP * 0.5 then HBS.warn50 = true; print("[Dragon] Хитбокс: осталось меньше половины здоровья.") end
    if not HBS.warn25 and HBS.hp <= CFG.HIT_HP * 0.25 then HBS.warn25 = true; print("[Dragon] Хитбокс: осталось меньше четверти здоровья!") end
end

function HB.noFire(now)
    if not CFG.HIT_NO_FIRE then return end
    for _, r in pairs(HBS.ents) do
        if HB.alive(r) then
            local burning = false
            pcall(function() burning = r.ent:isOnFire() and true or false end)
            pcall(function() r.ent:extinguish() end)
            if burning then HBS.fireUntil = (now or timer.curtime()) + 0.5 end
        end
    end
end

function HB.update(dt, now)
    if not CFG.HIT_ENABLED or HBS.dead or S.shrink or S.gMode ~= 0 then return end
    local missing = false
    for i = 1, #HBG do
        if not HB.alive(HBS.ents[i]) then HBS.ents[i] = nil; missing = true end
    end
    if missing then
        if now >= HBS.retryAt then HB.spawn() end
        if not HB.any() then return end
    end
    HBS.n = (HBS.n or 0) + 1
    local every = (cpuLoad() > 0.7) and 3 or 2                      -- пропы двигаем через тик (при нагрузке - через два)
    if HBS.n % every ~= 0 then return end
    HB.noFire(now)
    if HBS.dirty and now >= HBS.sendT then HB.send(true) end
    for i = 1, #HBG do
        local r = HBS.ents[i]
        if r and HB.alive(r) then
            local pos, yaw = HB.pose(i)
            if pos then
                pcall(function() r.ent:setPos(pos) end)
                pcall(function() r.ent:setAngles(A(0, yaw, 0)) end)
            end
            if r.engine then
                local ok, h = pcall(function() return r.ent:getHealth() end)
                if ok and h and h < r.engPrev - 0.5 then
                    local d = r.engPrev - h
                    pcall(function() r.ent:setHealth(HB_HUGE) end)
                    r.engPrev = HB_HUGE
                    if not HBS.hookSeen and now >= HBS.ignoreUntil and now >= HBS.fireUntil and CFG.HIT_OWN_DAMAGE then HB.hurt(d) end
                end
            end
        end
    end
end
------------------------------------------------------------------------------
-- Анимация. Туловище - цепочка: центр каждого звена ставится так, чтобы его передний стык совпал с задним стыком родителя
------------------------------------------------------------------------------
local DPH, DPV = 0.42, 0.38
local HUG, HUGT, GS = {}, {}, { n = 0, d = {}, z = {} }
local GZ, GZT = {}, {}
for i = 1, NB do HUG[i], HUGT[i] = 0, 0 end
local HUG_S = { 1, 4, 8, 12, 16, 20, 22 }

local laC = {}
local function LA(n, p, y, r)
    local h = parts[n]
    if not h then return end
    local c = laC[n]
    if c then
        if math.abs(c[1] - p) < 0.12 and math.abs(c[2] - y) < 0.12 and math.abs(c[3] - r) < 0.12 then return end
        c[1], c[2], c[3] = p, y, r
    else
        laC[n] = { p, y, r }
    end
    h:setLocalAngles(A(p, y, r))
end

function W.seg(age, wd, hd, rd, r0, wnd, hit, r1)
    if age < wd then return lerp(r0, wnd, ease(age / wd)) end
    if age < wd + hd then return lerp(wnd, hit, clamp((age - wd) / hd, 0, 1)) end
    return lerp(hit, r1, ease((age - wd - hd) / rd))
end

local function KK() return SC * W.fk() end

-- Все звенья - дети груди s1 (лимит цепочки родителей - 16). Положение каждого звена считаем сами (FK).
local FKp, FKa = V(0, 0, 0), A(0, 0, 0)
-- История направления тела: каждое звено поворачивается так, как тело было повёрнуто TAIL_LAG * (номер звена) секунд назад.
local YH = { t = {}, y = {}, n = 0, head = 0, cap = 160 }
local function yhPush(now, yaw)
    if YH.n > 0 and now - YH.t[YH.head] > 0.3 then YH.n = 0 end
    YH.head = YH.head % YH.cap + 1
    YH.t[YH.head], YH.y[YH.head] = now, yaw
    if YH.n < YH.cap then YH.n = YH.n + 1 end
end
local function yhLags(now, out)
    local cap = YH.cap
    if YH.n < 2 then
        for i = 1, NB do out[i] = YH.y[YH.head] end
        return
    end
    local nw = YH.head
    local od = (nw - 2) % cap + 1
    local cnt = 1
    for i = 1, NB do
        local tq = now - CFG.TAIL_LAG * (i - 1)
        while tq < YH.t[od] and cnt < YH.n - 1 do
            nw = od
            od = (od - 2) % cap + 1
            cnt = cnt + 1
        end
        local t0, t1 = YH.t[od], YH.t[nw]
        if tq >= t1 then out[i] = YH.y[nw]
        elseif tq <= t0 then out[i] = YH.y[od]
        else out[i] = lerp(YH.y[od], YH.y[nw], (tq - t0) / math.max(1e-4, t1 - t0)) end
    end
end
local yawLag, JYF = {}, {}
local SEGP, SEGX, SEGZ = { 0 }, { 0 }, { 0 }

local function setSeg(i, pit, yaw, roll)
    if i == 2 then FKp, FKa = V(0, 0, 0), A(0, 0, 0) end   -- начало: грудь
    local k = KK()
    local d = A(pit, yaw, 0):getForward()
    local pl, hf = BL[i - 1] * 0.5 * k, BL[i] * 0.5 * k
    local la = A(pit, yaw, roll)
    FKp, FKa = localToWorld(V(-pl - d.x * hf, -d.y * hf, -d.z * hf), la, FKp, FKa)
    SEGP[i], SEGX[i], SEGZ[i] = FKa.p, FKp.x, FKp.z
    local h = parts["s" .. i]
    if not h then return end
    h:setLocalPos(FKp)
    h:setLocalAngles(FKa)
end

local function setNeck(j, pit, yaw)
    local h = parts["n" .. j]
    if not h then return end
    local k = KK()
    local d = A(pit, yaw, 0):getForward()
    local pl, hf = ((j == 1) and BL[1] or NL[j - 1]) * 0.5 * k, NL[j] * 0.5 * k
    h:setLocalPos(V(pl + d.x * hf, d.y * hf, d.z * hf))
    h:setLocalAngles(A(pit, yaw, 0))
end

local function setHead(pit, yaw, roll)
    local h = parts.hd
    if not h then return end
    local k = KK()
    local d = A(pit, yaw, 0):getForward()
    local pl, hf = NL[4] * 0.5 * k, HEAD_L * 0.5 * k
    h:setLocalPos(V(pl + d.x * hf, d.y * hf, d.z * hf))
    h:setLocalAngles(A(pit, yaw, roll))
end

local function setWhisker(sd, j, pit, yaw, roll)
    local h = parts["wk" .. sd .. j]
    if not h then return end
    local k = KK()
    local d = A(pit, yaw, 0):getForward()
    local hf = WK_L * 0.5 * k
    if j == 1 then
        local s = (sd == "L") and 1 or -1
        h:setLocalPos(V(14 * k + d.x * hf, s * 11 * k + d.y * hf, 1.5 * k + d.z * hf))
    else
        h:setLocalPos(V(hf + d.x * hf, d.y * hf, d.z * hf))
    end
    h:setLocalAngles(A(pit, yaw, roll or 0))
end

local function angLerp(c, t, f)
    local d = ((t - c + 180) % 360) - 180
    return c + d * f
end
local function whiskers(now, dt, amp01, fly, sniff)
    local mz, hd = parts.mz, parts.hd
    if not mz or not hd then return end
    local hp = hd:getPos()
    local vy, vz = 0, 0
    if AN.wkPos and dt > 0 then
        local v = (hp - AN.wkPos) / dt
        if v:getLengthSqr() < 3000 * 3000 then
            local lv = worldToLocal(v, A(0, 0, 0), V(0, 0, 0), hd:getAngles())
            vy, vz = lv.y, lv.z
        end
    end
    AN.wkPos = hp
    local sm = math.min(1, dt * 10)
    AN.wvy, AN.wvz = lerp(AN.wvy or 0, vy, sm), lerp(AN.wvz or 0, vz, sm)
    local windY = clamp(AN.wvy * 0.04, -22, 22)
    local windP = clamp(AN.wvz * 0.035, -22, 22)
    local sweep = amp01 * 38 * (1 - fly) + fly * 55
    local pa, zero = mz:getAngles(), V(0, 0, 0)
    for _, sd in ipairs({ "L", "R" }) do
        local s = (sd == "L") and 1 or -1
        local ph0 = (s == 1) and 0 or 1.7
        local st, par = WKS[sd], pa
        for j = 1, 4 do
            local bp, by
            if j == 1 then
                bp = -8 + 6 * sin(now * 1.7 + ph0) + windP + sniff * 6 * sin(now * 23 + ph0)
                by = s * (112 + sweep + 6 * sin(now * 2.1 + ph0)) + windY
            else
                bp = 7 * sin(now * 2.4 + j * 0.7 + ph0) + windP * 0.5 + sniff * 8 * sin(now * 25 + j + ph0)
                by = s * (6 + amp01 * 4 + 11 * sin(now * 3 + j * 0.9 + ph0)) + windY * 0.3
            end
            local _, tw = localToWorld(zero, A(bp, by, 0), zero, par)
            local cur = st[j] or tw
            local f = 1 - math.exp(-dt / (0.08 + 0.05 * j))
            cur = A(angLerp(cur.p, tw.p, f), angLerp(cur.y, tw.y, f), angLerp(cur.r, tw.r, f))
            st[j] = cur
            local _, la = worldToLocal(zero, cur, zero, par)
            setWhisker(sd, j, la.p, la.y, la.r)
            par = cur
        end
    end
end

local function setLeg(L, a1, a2, a3)
    local th, sh, pw = parts["lt" .. L.n], parts["ls" .. L.n], parts["lp" .. L.n]
    local k = KK()
    if th then
        local up = A(a1, 0, 0):getUp()
        th:setLocalPos(V(L.x - up.x * L.l1 * 0.5, L.hipY - up.y * L.l1 * 0.5, L.hipZ - up.z * L.l1 * 0.5) * k)
        th:setLocalAngles(A(a1, 0, 0))
    end
    if sh then
        local up = A(a2, 0, 0):getUp()
        sh:setLocalPos(V(-up.x * L.l2 * 0.5, 0, -L.l1 * 0.5 - up.z * L.l2 * 0.5) * k)
        sh:setLocalAngles(A(a2, 0, 0))
    end
    if pw then
        local ang = A(a3, 0, 0)
        local up, fw = ang:getUp(), ang:getForward()
        local hh, pf = L.ph * 0.5, L.ph * 0.47
        pw:setLocalPos(V(-up.x * hh + fw.x * pf, 0, -L.l2 * 0.5 - up.z * hh + fw.z * pf) * k)
        pw:setLocalAngles(ang)
    end
end

local function place(shake)
    local p = W.feet() + AN.off
    if shake and shake > 0 then p = p + V(rnd(-shake, shake), rnd(-shake, shake), rnd(-shake, shake) * 0.5) * W.fk() end
    parts.root:setPos(p)
    parts.root:setAngles(A(0, P.yaw, 0))
end

-- тело ложится по рельефу: меряем землю позади дракона, считаем наклоны звеньев
function W.hugUpdate(dt, now, hugK)
    if now >= AN.hugT then
        local rk0, sk0 = AN.restK or 0, AN.sitK or 0
        AN.hugT = now + ((math.abs(AN.yawV) > 40 or (rk0 > 0.01 and rk0 < 0.99) or (sk0 > 0.01 and sk0 < 0.99)) and 0.05 or 0.09)
        GS.n = 0
        if CFG.GROUND_HUG and hugK > 0.05 then
            local feet = W.feet()
            local flt = W.filt()
            local lastz = 0
            local px, py, hdg = feet.x, feet.y, P.yaw
            local PX, PY = { px }, { py }
            for i = 2, NB do
                hdg = hdg + (JYF[i] or 0)
                local st = (CUM[i] - CUM[i - 1]) * SC
                px, py = px - cos(rad(hdg)) * st, py - sin(rad(hdg)) * st
                PX[i], PY[i] = px, py
            end
            for _, si in ipairs(HUG_S) do
                local p = V(PX[si], PY[si], feet.z)
                local gz = lastz
                local ok, tr = pcall(trace.line, V(p.x, p.y, feet.z + 90), V(p.x, p.y, feet.z - 260), flt, MASK_WORLD)
                if ok and tr and tr.Hit and not tr.StartSolid then gz = clamp(tr.HitPos.z - feet.z, -140, 140) end
                lastz = gz
                GS.n = GS.n + 1
                GS.d[GS.n], GS.z[GS.n] = CUM[si], gz
            end
        end
        local zt = {}
        for i = 1, NB do
            local g = 0
            if GS.n > 1 then
                g = GS.z[GS.n]
                for q = 1, GS.n - 1 do
                    if CUM[i] <= GS.d[q + 1] then
                        local u = (CUM[i] - GS.d[q]) / math.max(1e-3, GS.d[q + 1] - GS.d[q])
                        g = lerp(GS.z[q], GS.z[q + 1], clamp(u, 0, 1))
                        break
                    end
                end
            end
            local m = math.max(AN.restK or 0, AN.crLow, (AN.sitK or 0) * clamp((i - 1) / 7, 0, 1))
            zt[i] = lerp(ZB[i], ZR[i], m) + g / SC
            GZT[i] = g / SC
        end
        local absPrev = 0
        for i = 2, NB do
            local a = deg(atan2(zt[i] - zt[i - 1], (BL[i - 1] + BL[i]) * 0.5))
            HUGT[i] = clamp(a - absPrev, -24, 24)
            absPrev = a
        end
    end
    local sm = math.min(1, dt * ((math.abs(AN.yawV) > 40) and 12 or 7))
    for i = 2, NB do HUG[i] = lerp(HUG[i], HUGT[i], sm) end
    for i = 1, NB do GZ[i] = lerp(GZ[i] or 0, GZT[i] or 0, math.min(1, dt * 10)) end
end

-- ПРЫЖКОВЫЙ БЕГ: считает фазу прыжка.
function W.hopUpdate(dt, c)
    local H = AN.hop
    local want = CFG.HOP_ENABLED and c.hop or 0
    local k = lerp(H.k, want, math.min(1, dt * ((want > 0) and 7 or 6)))
    if want == 0 and k < 0.01 then k = 0 end
    H.k = k
    if k == 0 then
        H.u, H.sp = 0.15, c.sprint or 0
        H.h, H.dip, H.pit, H.arch, H.air = 0, 0, 0, 0, 0
        return H
    end
    H.sp = lerp(H.sp, c.sprint or H.sp, math.min(1, dt * 4))
    local sp = H.sp
    local ground = lerp(0.36, 0.28, sp)
    local u0 = H.u
    local u = (u0 + dt / math.max(0.2, lerp(CFG.HOP_TIME, CFG.HOP_TIME_SPRINT, sp))) % 1
    H.u, H.ground = u, ground
    local h, dip, pit = 0, 0, 0
    if u < ground then
        local w = u / ground
        dip = sin(PI * w) * lerp(7, 9, sp)
        pit = cos(PI * w)
        H.air = 0
    else
        local v = (u - ground) / (1 - ground)
        h = 4 * v * (1 - v)
        pit = -cos(PI * v)
        H.air = ease(h * 1.8) * k
        h = h * lerp(CFG.HOP_HEIGHT, CFG.HOP_HEIGHT_SPRINT, sp)
    end
    H.h, H.dip = h * k, dip * k
    H.pit = pit * lerp(7, 10, sp) * k
    H.arch = (0.35 + 0.65 * cos(2 * PI * (u - ground * 0.6))) * lerp(22, 27, sp) * CFG.HOP_BEND * k
    if u < u0 and want > 0 and k > 0.5 then
        snd(SN.step, rnd(55, 72), 0.4 + 0.25 * sp, 75)
        W.dust(W.feet(), (sp > 0.5) and 3 or 1, SC * (0.7 + 0.3 * sp), 90)
    end
    return H
end

function W.hopBend(H, i)
    if i <= 7 then return H.arch * sin(2 * PI * (i - 1) / 6) end
    local y = AN.tail.y
    local slope = ((y[i] or 0) - (y[i - 1] or 0)) / ((BL[i - 1] + BL[i]) * 0.5)
    return deg(math.asin(clamp(slope, -0.55, 0.55))) + 4 * H.k * ease((i - 7) / 4)
end

-- ИНЕРЦИЯ ТЕЛА в прыжке и падении
function W.bodyPhys(dt, inAir, vz)
    local B = AN.body
    local tp = inAir and clamp(-vz / 28, -14, 13) * CFG.AIR_INERTIA or 0
    local n = math.min(8, math.max(1, math.ceil(dt * 100)))
    local st = dt / n
    for q = 1, n do
        B.sv = B.sv + (-196 * B.s - 10 * B.sv) * st
        B.s = B.s + B.sv * st
        B.pv = B.pv + (150 * (tp - B.p) - 12 * B.pv) * st
        B.p = B.p + B.pv * st
    end
    B.s = clamp(B.s, -18, 10)
    if not inAir and math.abs(B.s) < 0.05 and math.abs(B.sv) < 1 then B.s, B.sv = 0, 0 end
    if not inAir and math.abs(B.p) < 0.05 and math.abs(B.pv) < 1 then B.p, B.pv = 0, 0 end
end

-- ХВОСТ ПО ИНЕРЦИИ: цепочка грузов на пружинах
function W.tailPhys(dt, H, c)
    local T = AN.tail
    local bz, bp = c.bodyZ or 0, c.bodyP or 0
    local airV, alt = c.airV or 0, c.alt or 0
    local h = H.h - H.dip + bz + sin(rad(H.pit + bp)) * (CUM[7] - CUM[4] * 0.6)
    T.alt = alt
    if c.fly > 0.01 or not T.z[NB] or (H.k == 0 and T.w == 0 and airV == 0 and math.abs(h) < 0.5) then
        T.h, T.w, T.tuft = h, 0, 0
        for i = 7, NB do T.z[i], T.v[i], T.y[i] = h, 0, 0 end
        return T
    end
    local n = math.min(8, math.max(1, math.ceil(dt * 120)))   -- (раньше до 20 шагов x 15 звеньев за тик)
    local step = dt / n
    local damp = clamp(CFG.HOP_TAIL_DAMP, 0.55, 1.2)
    local heavy = clamp(CFG.HOP_TAIL_LAG, 0.5, 2)
    local rise = airV * dt
    local fallT = c.fallT or 0
    local gust = clamp((fallT - 0.35) * 3, 0, 1) * 7 * CFG.AIR_INERTIA * sin(fallT * 13)
    for q = 1, n do
        T.z[7] = lerp(T.h, h + rise, q / n) + gust
        local lift = 0
        for i = 8, NB do
            local om = (55 - 17 * (i - 7) / (NB - 7)) / heavy
            lift = lift + (BL[i - 1] + BL[i]) * 0.5 * sin(rad(4 * H.k * ease((i - 7) / 4)))
            local ground = BH[i] * 0.5 + 1 - lerp(ZB[i], ZR[i], AN.crLow) - lift - alt + rise * q / n
            local v = T.v[i] + (om * om * (T.z[i - 1] - T.z[i]) - 2 * damp * om * T.v[i]) * step
            local z = T.z[i] + v * step
            if z < ground then
                z = ground
                if v < 0 then v = -0.25 * v end
            end
            T.z[i], T.v[i] = z, v
        end
    end
    local swing = 0
    for i = 8, NB do
        T.z[i] = T.z[i] - rise
        T.y[i] = clamp((T.z[i] - h) * CFG.HOP_TAIL, -80, 80)
        swing = math.max(swing, math.abs(T.z[i] - h), math.abs(T.v[i]) * 0.03)
    end
    T.h = h
    T.tuft = clamp(T.v[NB] / 250, -1, 1)
    T.w = math.max(H.k, clamp(swing / 6, 0, 1), (airV ~= 0) and 1 or 0)
    if H.k == 0 and airV == 0 and swing < 0.4 then T.w = 0 end
    return T
end

-- считаем настоящую высоту бедра и поднимаем лапу, если она ушла бы под пол
function W.legFloor(L, c, H, hopZ, lowK, bodyP, alt, a1, a2, a3)
    local k = KK()
    local cp = rad(c.chestP + H.pit + bodyP)
    local sx, sz = SEGX[L.seg] / k, SEGZ[L.seg] / k
    local phi = c.chestP + H.pit + bodyP + SEGP[L.seg]
    local pr = rad(phi)
    local hz = lerp(BODY_Z, ZR[1], lowK) + hopZ + H.h + alt + (-sx * sin(cp) + sz * cos(cp))
               + (-L.x * sin(pr) + L.hipZ * cos(pr))
    local ankle = (GZ[L.seg] or 0) * (1 - c.air) + L.ph - 0.2
    local th = phi + a1
    if hz - L.l1 * cos(rad(th)) < ankle then
        th = deg(math.acos(clamp((hz - ankle) / L.l1, -1, 1))) * (th < 0 and -1 or 1)
        a1 = th - phi
    end
    local knee = hz - L.l1 * cos(rad(th))
    if knee - L.l2 * cos(rad(th + a2)) < ankle - 0.3 then
        local al = deg(math.acos(clamp((knee - ankle) / L.l2, -1, 1)))
        a2, a3 = al - th, -al
    end
    local near = clamp(1 - (knee - L.l2 * cos(rad(th + a2)) - ankle) / 7, 0, 1)
    a3 = a3 - (th + a2 + a3) * near
    return a1, a2, a3
end

-- лапы в прыжке: передние парой и задние парой
function W.hopLeg(H, front)
    local u, g = H.u, H.ground or 0.36
    if u < g then
        local w = ease(u / g)
        if front then return lerp(-24, 22, w) end
        return lerp(-24, 20, w)
    end
    local v = (u - g) / (1 - g)
    if front then return lerp(22, -24, ease(v * 1.5)) end
    if v < 0.4 then return lerp(20, 44, ease(v / 0.4)) end
    return lerp(44, -24, ease((v - 0.4) / 0.6))
end

-- c: spd, dirK, fly, air, look, lookP, jaw, ext, headP, chestP, chestR, shake, dash, flame, flinch
function W.animDragon(now, dt, c)
    -- защита от лимита процессора: чем ближе к квоте, тем реже обновляем позу (фаза волны не отстаёт)
    local ld = cpuLoad()
    local every = (ld > 0.9) and 4 or ((ld > 0.7) and 3 or ((ld > 0.5) and 2 or 1))
    AN.skipDt = (AN.skipDt or 0) + dt
    AN.skipN = (AN.skipN or 0) + 1
    if AN.skipN % every ~= 0 then return end
    dt, AN.skipDt = math.min(AN.skipDt, 0.2), 0

    local k = KK()
    local spd, fly, air = c.spd, c.fly, c.air
    local amp01 = clamp(spd / 420, 0, 1)
    local lite = ld > 0.5
    local H = W.hopUpdate(dt, c)
    local hopK = H.k
    local tail = W.tailPhys(dt, H, c)
    local cr, bodyP = c.crouch or 0, c.bodyP or 0
    local lowK = math.max(c.rest, AN.crLow)
    local swayK = math.max(hopK, tail.w)

    AN.ph = AN.ph + dt * (1.5 + spd / 72) * (1 + 0.25 * fly) * c.dirK
    AN.vph = AN.vph + dt * lerp(1.1 + spd / 150, 2.3 + spd / 520, fly)
    local dpv = lerp(DPV, 0.27, fly)
    AN.gp = AN.gp + dt * (2 + spd * 0.012 + math.abs(AN.yawV) * 0.014 * CFG.TURN_STEP) * c.dirK * (1 - air)
    local straight = 1 - 0.85 * c.dash
    local calm = 1 - 0.8 * c.rest - 0.15 * c.sleep
    local aH = lerp(lerp(CFG.WAVE_IDLE, CFG.WAVE_RUN, amp01), CFG.WAVE_FLY, fly) * straight * calm * (1 - 0.6 * hopK)
    local aV = lerp(lerp(0.25, 0.7, amp01), CFG.WAVE_FLY_V, fly) * straight * calm * (1 - 0.7 * hopK)
    local bendT = clamp(-AN.yawV / math.max(spd, 180), -0.12, 0.12)
    AN.bend = lerp(AN.bend, bendT, math.min(1, dt * 3))
    local hugK = 1 - math.max(air, fly)
    AN.restK = c.rest
    AN.sitK = c.sit or 0
    yhPush(now, P.yaw)
    yhLags(now, yawLag)
    local follow = CFG.TAIL_CURL * straight
    for i = 2, NB do
        JYF[i] = follow * clamp(yawLag[i] - yawLag[i - 1], -25, 25) - c.rest * CFG.REST_CURL * ease((i - 1.5) / 4.5)
                 + (c.lash or 0) * 9 * ease((i - 1.5) / 4.5)
                 + (c.wag or 0) * 9 * sin((c.ibT or 0) * 5 - i * 0.28) * ease((i - 6) / 8)
                 + (c.shiv or 0) * 7 * sin((c.ibT or 0) * 26 - i * 0.45) * ease((i - 1.5) / 4.5)
                 + (c.crouch or 0) * 3 * sin(now * 3.2 - i * 0.3) * ease((i - 9) / 8)
                 + (c.wind or 0) * 8 * sin(now * 22 - i * 0.4) * ease((i - 6) / 8)
    end
    W.hugUpdate(dt, now, ((c.alt or 0) > 0) and 0 or hugK)

    local hopZ = -H.dip - sin(rad(H.pit + bodyP)) * CUM[4] * 0.6 + (c.bodyZ or 0)
    local s1 = parts.s1
    if s1 then
        s1:setLocalPos(V(0, 0, (lerp(BODY_Z, ZR[1], lowK) + c.rest * 0.6 * sin(now * (1.7 - 0.7 * c.sleep)) + hopZ + H.h) * k))
        s1:setLocalAngles(A(c.chestP + H.pit + bodyP + fly * 3.2 * sin(AN.vph + 0.9), 0, c.chestR))
    end
    local hopY = lerp(BODY_Z, ZR[1], lowK) + hopZ + H.h
    local hopPrev = c.chestP + H.pit + bodyP
    local hopFix = 0
    for i = 2, NB do
        local u = (i - 1) / (NB - 1)
        local ramp = ease((i - 1.5) / 4.5)
        local tailOnly = lerp(ease((i - 8) / 7), 1, fly)
        local gain = ramp * (0.55 + 0.9 * u) * tailOnly
        local jyw = aH * gain * sin(AN.ph - i * DPH) + AN.bend * BL[i] * (0.4 + 0.6 * ramp) * (1 - c.rest)
        local jy = jyw + JYF[i]
        local vgain = lerp(ramp * tailOnly, ramp * (0.35 + 1.05 * u ^ 1.2), fly)
        local jp = HUG[i] * hugK + aV * vgain * sin(AN.vph - i * dpv + 1.3)
        jp = jp + fly * 0.9 * clamp((i - 10) / 12, 0, 1)
        local jr = clamp(jyw * 0.15, -3, 3)
        if i <= 9 then jp = jp - c.chestP * 0.1 end
        if i == 2 then jr = jr - c.chestR end
        if i >= 7 and i <= 9 then jp = jp - bodyP / 3 end
        if swayK > 0 or cr > 0 then
            jp = jp + W.hopBend(H, i) - W.hopBend(H, i - 1)
            if i >= 7 and i <= 9 then jp = jp - H.pit / 3 end
            local back = clamp(hopFix, 0, 8)
            local want = jp
            jp = jp - back
            local a, b = BL[i - 1] * 0.5, BL[i] * 0.5
            local base = hopY + a * sin(rad(hopPrev))
            local need = (GZ[i] or 0) * (1 - air) + BH[i] * 0.5 + 1 - tail.alt
            if base + b * sin(rad(hopPrev + jp)) < need then
                local low = deg(math.asin(clamp((need - base) / b, -1, 1))) - hopPrev
                jp = lerp(jp, math.max(jp, low), math.max(swayK, math.min(1, cr * 3)))
            end
            hopFix = hopFix + jp - want
            hopY, hopPrev = base + b * sin(rad(hopPrev + jp)), hopPrev + jp
        end
        setSeg(i, jp, jy, jr)
    end

    -- шея и голова
    local rk = c.rest
    local look = clamp(c.look + (c.lookX or 0), -75, 75) * (1 - 0.85 * rk)
    local lp = clamp(c.lookP - c.chestP, -60, 60) * (1 - 0.85 * rk)
    local WY = { 0.12, 0.2, 0.3, 0.38 }
    local WP = { 0.1, 0.2, 0.3, 0.25 }
    local aN = aH * 0.45 * lerp(0.4, 1, fly)
    local ext = c.ext
    local NCR = { -6, -6, 6, 10 }
    for j = 1, 4 do
        local np = lerp(lerp(NPIT[j], NCR[j], cr), NREST[j], rk) * (1 - ext) + lp * WP[j] * 1.4 + (2.5 + 2 * fly) * sin(AN.vph * 1.1 + (j - 1) * 0.5) - c.neckUp
                   - (c.bodyZ or 0) * 0.45 - bodyP * 0.15
                   - H.pit * 0.18 + 3.5 * hopK * sin(2 * PI * (H.u - 0.15))
        local ny = look * WY[j] + aN * sin(AN.ph + (j - 1) * DPH) + 2.5 * sin(AN.idleP * 0.8 + j) + rk * 14 + c.sleep * 5
        if c.shake > 0 then np = np + rnd(-1, 1) * c.shake; ny = ny + rnd(-1, 1) * c.shake end
        setNeck(j, np, ny)
    end
    local hp = lerp(HEAD_PIT, HEAD_REST, rk) * (1 - ext) - 4 * cr - (c.bodyZ or 0) * 0.3 + lp * 0.15 + c.headP + (c.shake > 0 and rnd(-1, 1) * c.shake * 1.5 or 0)
    setHead(hp, 0, 2 * sin(AN.idleP * 1.1))
    LA("jw", c.jaw, 0, 0)

    -- лапы
    local turnK = clamp(math.abs(AN.yawV) / 130, 0, 1) * 0.85 * CFG.TURN_STEP
    local turnS = clamp(AN.yawV / 150, -1, 1)
    local lamp = math.max(clamp(spd / 260, 0, 1), turnK, clamp(spd / 90, 0, 1) * 0.7 * cr) * (1 - air) * (1 - fly) * CFG.GAIT * (1 - c.rest)
    for _, L in ipairs(LEGS) do
        local phs = AN.gp + ((L.n == "FL" or L.n == "RR") and 0 or PI)
        -- Положительный угол бедра = лапа назад. В воздухе (lift > 0) лапа идёт ВПЕРЁД, на земле - НАЗАД: sw = -sin(phs).
        local sw, lift = -sin(phs), math.max(0, cos(phs))
        local a1 = L.r1 + 24 * lamp * sw + L.side * 9 * turnS * turnK * (1 - air) * (1 - fly)
        local a2 = L.r2 + 40 * lamp * lift
        local a3 = -(a1 + a2) + 6 * lamp * lift
        local front = (L.seg == 1)
        if hopK > 0 then
            a1 = lerp(a1, L.r1 + W.hopLeg(H, front), hopK)
            a2 = lerp(a2, L.r2, hopK)
        end
        local step = lamp * (1 - hopK)
        a1 = a1 - cr * (front and 22 or 32)
        local rfi = c.rest
        if L.seg ~= 1 then rfi = math.max(rfi, c.sit or 0) end
        local ikW = (1 - air) * (1 - fly) * (1 - rfi)
        if ikW > 0.001 then
            local cp = rad(c.chestP + H.pit + bodyP)
            local zs1 = lerp(BODY_Z, ZR[1], lowK) + hopZ
            local sx, sz = SEGX[L.seg] / k, SEGZ[L.seg] / k
            local zc = zs1 + (-sx * sin(cp) + sz * cos(cp))
            local phi = c.chestP + H.pit + bodyP + SEGP[L.seg]
            local pr = rad(phi)
            local hz = zc + (-L.x * sin(pr) + L.hipZ * cos(pr)) + H.h
            local kneeZ = hz - L.l1 * cos(rad(phi + a1))
            local ankle = (GZ[L.seg] or 0) + L.ph - 0.2 + 9 * step * lift
            local al2 = deg(math.acos(clamp((kneeZ - ankle) / L.l2, -1, 1)))
            a2 = lerp(a2, al2 - (phi + a1), ikW)
            a3 = lerp(a3, -al2 + 6 * step * lift, ikW)
            if H.air > 0 then
                local w = H.air * ikW
                local j2 = front and 48 or 52
                a2, a3 = lerp(a2, j2, w), lerp(a3, -(a1 + j2) * 0.6 + 10, w)
            end
        end
        if air > 0.001 then
            local up, pn = c.airUp or 0.5, c.pounce or 0
            local j1 = front and lerp(-48, -60, up) or lerp(-45, 20, up)
            local j2 = front and lerp(22, 75, up) or lerp(75, 35, up)
            if pn > 0 then
                j1 = lerp(j1, front and -88 or lerp(-20, 48, up), pn)
                j2 = lerp(j2, front and 18 or lerp(65, 28, up), pn)
            end
            local flail = clamp(((c.fallT or 0) - 0.4) * 2, 0, 1) * (1 - pn)
            if flail > 0 then
                local ph = (c.fallT or 0) * 11 + (front and 0 or 2) + ((L.side == 1) and 0 or PI)
                j1, j2 = j1 + 18 * flail * sin(ph), j2 + 14 * flail * cos(ph)
            end
            a1, a2, a3 = lerp(a1, j1, air), lerp(a2, j2, air), lerp(a3, -(j1 + j2) * 0.6 + 10, air)
        end
        if fly > 0.01 then
            local fs = sin(AN.vph + (front and 0.4 or 2.2) + ((L.side == -1) and 0.35 or 0))
            local f1 = front and (-8 + 13 * fs) or (22 + 14 * fs)
            local f2 = front and (68 + 12 * fs) or (36 + 10 * fs)
            local f3 = -(f1 + f2) * 0.55 + 18
            a1, a2, a3 = lerp(a1, f1, fly), lerp(a2, f2, fly), lerp(a3, f3, fly)
        end
        local rf = c.rest
        if L.seg ~= 1 then rf = math.max(rf, c.sit or 0) end
        if rf > 0.001 then a1, a2, a3 = lerp(a1, 62, rf), lerp(a2, 105, rf), lerp(a3, -30, rf) end
        if fly < 0.01 and rfi < 0.99 and (hopK > 0 or cr > 0.01 or air > 0.001 or (c.bodyZ or 0) ~= 0) then
            a1, a2, a3 = W.legFloor(L, c, H, hopZ, lowK, bodyP, tail.alt, a1, a2, a3)
        end
        setLeg(L, a1, a2, a3)
    end

    if lite then return end
    -- усы, мелочи: гребень, грива, борода, кисть хвоста, плавники (при высокой нагрузке пропускаются)
    whiskers(now, dt, amp01, fly, c.sniff or 0)
    for i = 2, 20, 2 do
        LA("sp" .. i, -20 - 10 * amp01 + 7 * sin(AN.ph * 1.3 - i * 0.55), 0, 0)
    end
    for j = 1, 4 do LA("nm" .. j, -12 - 8 * amp01 + 4 * sin(now * 3 + j), 0, 0) end
    LA("mh1", -14 - 10 * amp01 + 4 * sin(now * 2.3), 0, 0)
    LA("mh2", -25 - 12 * amp01 + 5 * sin(now * 2.9 + 1), 0, 0)
    LA("bd1", lerp(10 + 8 * sin(now * 2.2) + amp01 * 30, 60, rk), 0, 0)
    LA("bd2", 8 * sin(now * 2.7 + 1), 0, 0)
    local tw = sin(AN.ph - NB * DPH - 0.6)
    local tv = sin(AN.vph - NB * dpv + 1.3)
    local twm = tw * (1 - fly) + tv * fly
    if swayK > 0 then twm = lerp(twm, -tail.tuft, swayK) end
    LA("tt1", 20 + 14 * twm, 0, 0)
    LA("tt2", -35 + 10 * twm, 0, 0)
    LA("tt3", 40 - 12 * twm, 0, 0)
    LA("tf1", 6 + (10 + 16 * fly) * twm, 0, 0)
    LA("tf2", -8 - (8 + 12 * fly) * twm, 0, 0)
    LA("frL", -8 - 10 * amp01, 0, -34 + 5 * sin(now * 2.4))
    LA("frR", -8 - 10 * amp01, 0, 34 - 5 * sin(now * 2.4 + 1))
    LA("tg", 3 * sin(now * (c.flame > 0.1 and 30 or 3)) + 18 * c.yawn, 0, 0)
    if now >= (AN.eyeT or 0) then
        AN.eyeT = now + 0.1
        if now >= (AN.blinkAt or 0) then AN.blinkUntil = now + 0.18; AN.blinkAt = now + rnd(2.5, 6) end
        local closed = c.sleep > 0.5 or c.yawn > 0.3 or now < (AN.blinkUntil or 0)
        local fl = math.max(clamp(c.flame, 0, 1), clamp((c.jaw - 8) / 32, 0, 1))
        local b = 0.06 + 0.1 * (0.5 + 0.5 * sin(now * 2.4)) + 0.55 * fl
        local bi = 0.78 + 0.2 * fl
        local EC = CFG.EYE_COLOR
        local hurt = c.hurt or 0
        local dim = (hurt > 0 and math.random() < 0.3 * hurt) and 0.3 or 1
        local cE = C(math.floor(lerp(EC[1], 255, b) * dim), math.floor(lerp(EC[2], 255, b) * dim), math.floor(lerp(EC[3], 255, b) * dim))
        local cI = C(math.floor(lerp(EC[1], 255, bi) * dim), math.floor(lerp(EC[2], 255, bi) * dim), math.floor(lerp(EC[3], 255, bi) * dim))
        for _, sd in ipairs({ "L", "R" }) do
            local e, ir, pu, eh = parts["ey" .. sd], parts["ei" .. sd], parts["pu" .. sd], parts["eh" .. sd]
            if closed then
                if e then e:setColor(C(16, 42, 104)) end
            else
                if e then e:setColor(cE) end
                if ir then ir:setColor(cI) end
            end
            if closed ~= AN.eyesClosed then
                if ir then pcall(ir.setNoDraw, ir, closed) end
                if pu then pcall(pu.setNoDraw, pu, closed) end
                if eh then pcall(eh.setNoDraw, eh, closed) end
            end
        end
        AN.eyesClosed = closed
        if parts.gem then parts.gem:setColor(C(math.floor(lerp(130, 40, c.sleep)), math.floor(lerp(225, 90, c.sleep)), math.floor(lerp(255, 140, c.sleep)))) end
    end
end

------------------------------------------------------------------------------
-- Способности
------------------------------------------------------------------------------
function SK.mouthPos()
    local h = parts.mz or parts.hd
    if h then
        local ok, p, a = pcall(function() return h:getPos(), h:getAngles() end)
        if ok and p and a then
            local f = a:getForward()
            return p + f * (16 * SC) - a:getUp() * (4 * SC), f
        end
    end
    return P.pos + V(0, 0, 50), A(0, P.yaw, 0):getForward()
end

-- точка и направление выстрела: из пасти в точку под прицелом
function SK.mouthAim(range)
    local mp, f = SK.mouthPos()
    local aimP = W.aimPoint(range)
    local ef = ME:getEyeAngles():getForward()
    local dir = aimP - mp
    local l = dir:getLength()
    if l < 40 or dir:dot(ef) <= 0 then dir = ef else dir = dir / l end
    return mp, dir
end

------------------------------------------------------------------------------
-- УКУС (ЛКМ+ПКМ)
------------------------------------------------------------------------------
function SK.bitePose(now)
    local age = now - BT.t0
    local function g(r0, wnd, hit, r1) return W.seg(age, BT.wind, BT.hit, BT.rec, r0, wnd, hit, r1) end
    return { jaw = g(2, 42, 1, 2), ext = g(0, -0.45, 1.0, 0), lunge = g(0, -8, CFG.BITE_LUNGE, 0),
             chestP = g(0, -6, 7, 0), headP = g(0, -16, 14, 0) }
end

function SK.biteImpact(now)
    local mp, f = SK.mouthPos()
    local c = mp + f * (26 * SC)
    spawn(c, V(0, 0, 0), 10 * SC, 80 * SC, 0.22, 4, 0, 2, C(190, 235, 255))
    for i = 1, 5 do
        spawn(c + rdir() * 10 * SC, (rdir() * rnd(160, 340) + f * 140) * SC, 4 * SC, 2 * SC, rnd(0.3, 0.7), 6, -200, 1.5)
    end
    for i = 1, 3 do W.boltStart(c, c + (f + rdir() * 0.9) * rnd(40, 80) * SC, 0.2, 1.8 * SC) end
    snd(SN.hit, rnd(90, 110), 0.9, 90)
    snd(SN.zap, rnd(110, 130), 0.5, 85)
    sendShake(0.4, 0.25)
    SK.areaDamage(c, CFG.BITE_R * SC, CFG.BITE_DMG, 0.35)
end

function SK.biteTick(now)
    local both = ME:keyDown(IN.ATK) and ME:keyDown(IN.ATK2)
    if not BT.on then
        if both and now >= BT.cd and W.canAct() and not DS.on and not SK.po.on and not FL.on and FB.state ~= "charge" then
            BT.on, BT.t0, BT.done, BT.sw = true, now, false, false
            snd(SN.growl, rnd(80, 100), 0.6, 85)
        end
        return
    end
    if not W.canAct() then BT.on = false return end
    local age = now - BT.t0
    if age >= BT.wind and not BT.sw then
        BT.sw = true
        snd(SN.swing, rnd(70, 90), 0.9, 85)
    end
    if age >= BT.wind + BT.hit * 0.7 and not BT.done then
        BT.done = true
        SK.biteImpact(now)
    end
    if age >= BT.wind + BT.hit + BT.rec then
        BT.on = false
        BT.cd = now + CFG.BITE_CD
    end
end

------------------------------------------------------------------------------
-- РЫВОК (MOUSE4)
------------------------------------------------------------------------------
function SK.dashStart(now)
    if DS.on or SK.po.on or now < DS.cd or not W.canAct() or BT.on or FB.state == "charge" then return end
    SK.flameStop()
    local ea = ME:getEyeAngles()
    if S.fly ~= 0 then DS.dir = ea:getForward() else DS.dir = A(0, ea.y, 0):getForward() end
    if S.fly == 0 then W.detectMover() end
    DS.on, DS.t0, DS.fxT, DS.hitT, DS.hit = true, now, 0, 0, {}
    wout("Dash", 1)
    local feet = W.feet()
    W.ringFx(feet + V(0, 0, 8), 200 * SC, 10, SC * 1.3)
    spawn(feet + V(0, 0, 40 * SC), V(0, 0, 0), 20 * SC, 150 * SC, 0.3, 4, 0, 2, C(170, 225, 255))
    for i = 1, 4 do W.boltStart(feet + V(0, 0, 40), feet + V(0, 0, 40) + (DS.dir + rdir() * 0.6) * rnd(80, 160) * SC, 0.25, 2.4 * SC) end
    snd(SN.roar, rnd(115, 135), 0.7, 90)
    snd(SN.wind, rnd(120, 150), 0.9, 90)
    snd(SN.zap, rnd(90, 110), 0.8, 90)
    sendShake(0.5, 0.35)
    sendDash(CFG.DASH_TIME)
end

function SK.dashEnd(now)
    if not DS.on then return end
    DS.on = false
    DS.cd = now + CFG.DASH_CD
    wout("Dash", 0)
    if S.fly == 0 then
        local vz = 0
        pcall(function() vz = ME:getVelocity().z end)
        W.vel(V(DS.dir.x * 260, DS.dir.y * 260, math.min(vz, 0)))
    end
    local feet = W.feet()
    W.ringFx(feet + V(0, 0, 8), 150 * SC, 8, SC)
    W.dust(feet, 4, SC, 200)
    snd(SN.thunder, rnd(110, 130), 0.4, 85)
end

function SK.dashTick(dt, now)
    if not DS.on then return end
    local age = now - DS.t0
    if age >= CFG.DASH_TIME or not W.canAct() then SK.dashEnd(now) return end
    if S.fly == 0 then
        local v = DS.dir * CFG.DASH_SPEED
        if S.canVel then
            local vz = 0
            pcall(function() vz = ME:getVelocity().z end)
            W.vel(V(v.x, v.y, W.onGround() and 0 or math.min(vz, 0)))
        else
            local o = ME:getPos() + V(0, 0, 36)
            local ok, tr = pcall(trace.hull, o, o + v * dt, V(-16, -16, -36), V(16, 16, 36), W.filt(), MASK_MOVE)
            if ok and tr then pcall(function() ME:setPos(tr.HitPos - V(0, 0, 36)) end) end
        end
    end
    DS.fxT = DS.fxT - dt
    if DS.fxT <= 0 then
        DS.fxT = 0.03
        for _, nm in ipairs({ "hd", "s3", "s8", "s14", "s20" }) do
            local p = SK.partPos(nm)
            if p then spawn(p + rdir() * 8 * SC, rdir() * 70 * SC - DS.dir * 120 * SC, 12 * SC, 38 * SC, rnd(0.25, 0.45), 5, 0, 1.6) end
        end
    end
    if CFG.DASH_DMG > 0 and now >= DS.hitT then
        DS.hitT = now + 0.05
        local hp = SK.partPos("hd")
        if hp then
            local rr = 95 * SC
            for _, t in ipairs(SK.targets(now)) do          -- цели из общего списка (без find.inSphere по всем энтити)
                local e = t.e
                if validEnt(e) then
                    local idx = -1
                    pcall(function() idx = e:entIndex() end)
                    if not DS.hit[idx] and (SK.entCenter(e) - hp):getLengthSqr() < (rr + 30) * (rr + 30) then
                        DS.hit[idx] = true
                        if SK.hurt(e, t.kind, CFG.DASH_DMG) then SK.countHit(e); W.hitFx(SK.entCenter(e)) end
                    end
                end
            end
        end
    end
end

------------------------------------------------------------------------------
-- ПРЫЖОК НА ЖЕРТВУ (G): прижимается, бросается ПО ВЫСОКОЙ ДУГЕ на цель под прицелом (нет цели - в сторону прицела)
-- и бьёт при приземлении.
-- ИСПРАВЛЕНО: раньше время полёта было 0.5-0.9 с при дальности 700 - дуга получалась высотой ~20 ед., и это выглядело
-- как короткий рывок вперёд, а не прыжок. Теперь время полёта считается из высоты дуги (CFG.POUNCE_ARC) и гравитации,
-- минимальная дальность без цели - CFG.POUNCE_MIN.
------------------------------------------------------------------------------
local GRAV = 600
pcall(function() GRAV = clamp(math.abs(physenv.getGravity().z), 150, 3000) end)

function SK.standOff() return math.max(64, 110 * SC) end   -- приземляется чуть не долетая: голова на жертве

function SK.pounceAlive(e)
    if not validEnt(e) then return false end
    local ok, dead = pcall(function() return (e:isPlayer() and not e:isAlive()) or e:getHealth() <= 0 end)
    return not (ok and dead)
end

-- цель: игрок или NPC ближе всего к прицелу, в пределах дальности и не за стеной
function SK.pounceTarget(now)
    local ea = ME:getEyeAngles()
    local o = W.aimOrigin()
    local from = W.feet() + V(0, 0, 40)
    local best, bestScore = nil, 1e9
    for _, t in ipairs(SK.targets(now)) do
        if SK.pounceAlive(t.e) then
            local c = SK.entCenter(t.e)
            local d, v = c - from, c - o
            local side = math.abs(((deg(atan2(d.y, d.x)) - ea.y + 180) % 360) - 180)
            local updn = math.abs(deg(atan2(-v.z, math.sqrt(v.x * v.x + v.y * v.y))) - ea.p)
            local score = side + 0.5 * updn
            if side <= CFG.POUNCE_AIM and updn <= CFG.POUNCE_AIM + 25 and score < bestScore
               and d:getLength() <= CFG.POUNCE_RANGE and W.visible(from, c) then
                best, bestScore = t.e, score
            end
        end
    end
    return best
end

-- куда лететь: за жертвой следим всё время прыжка
function SK.pounceAimAt()
    local po = SK.po
    if not (po.tgt and SK.pounceAlive(po.tgt)) then return end
    local me, tp = ME:getPos(), po.tgt:getPos()
    local d = V(tp.x - me.x, tp.y - me.y, 0)
    local l = d:getLength()
    if l > 1 then po.dir = d / l end
    if l < SK.standOff() then po.dest = V(me.x, me.y, tp.z)
    else po.dest = tp - po.dir * SK.standOff() end
end

function SK.pounceStart(now)
    local po = SK.po
    if po.on or now < po.cd or not W.canAct() or DS.on or BT.on or FB.state == "charge" then return end
    if S.fly ~= 0 then say("pofly", "Прыжок на жертву (G) - только с земли: сначала приземлись.", 3) return end
    if not W.onGround() then return end
    W.detectMover()
    if not (S.canVel or S.canPos) then say("pono", "У чипа нет права двигать игрока - прыжок на жертву не заработает.", 10) return end
    SK.flameStop()
    local me = ME:getPos()
    po.tgt = SK.pounceTarget(now)
    local f = A(0, ME:getEyeAngles().y, 0):getForward()
    po.dir = f
    if po.tgt then
        SK.pounceAimAt()
    else   -- жертвы нет: прыжок в сторону прицела, не короче POUNCE_MIN
        local aim = W.aimPoint(CFG.POUNCE_RANGE + CFG.CAM_DIST)
        local d = V(aim.x - me.x, aim.y - me.y, 0)
        local l = d:getLength()
        if l > 1 then po.dir = d / l end
        local at = me + po.dir * clamp(l - 40, CFG.POUNCE_MIN, CFG.POUNCE_RANGE * 0.6)
        local gz = W.groundAt(at.x, at.y, math.max(me.z, aim.z) + 40, 30)
        po.dest = V(at.x, at.y, gz and clamp(gz, me.z - 600, me.z + 220) or me.z)
    end
    po.on, po.phase, po.t0, po.cmd, po.blocked = true, "wind", now, 0, false
    snd(SN.growl, rnd(70, 85), 0.9, 85)
end

function SK.pounceEnd(now)
    local po = SK.po
    if not po.on then return end
    po.on, po.phase, po.tgt = false, "none", nil
    po.cd = now + CFG.POUNCE_CD
end

function SK.pounceHit(now)
    local po = SK.po
    po.phase, po.t1 = "land", now
    local me = ME:getPos()
    local c
    if po.tgt and SK.pounceAlive(po.tgt) then
        local tc = SK.entCenter(po.tgt)
        if (tc - me):getLength() < SK.standOff() + 90 then c = tc end
    end
    c = c or (me + po.dir * SK.standOff() + V(0, 0, 30))
    if S.canVel then W.vel(V(po.dir.x * 40, po.dir.y * 40, math.min(ME:getVelocity().z, 0))) end
    spawn(c, V(0, 0, 0), 10 * SC, 100 * SC, 0.25, 4, 0, 2, C(190, 235, 255))
    for i = 1, 4 do W.boltStart(c, c + (rdir() + V(0, 0, 0.3)) * rnd(50, 110) * SC, 0.22, 2 * SC) end
    W.ringFx(me + V(0, 0, 8), 190 * SC, 10, SC * 1.2)
    W.dust(me, 6, SC, 240)
    snd(SN.hit, rnd(80, 100), 1.0, 90)
    snd(SN.thunder, rnd(110, 130), 0.5, 85)
    sendShake(0.6, 0.35)
    SK.areaDamage(c, CFG.POUNCE_R * SC, CFG.POUNCE_DMG, 0.5)
end

-- время полёта: из высоты дуги и гравитации (но не быстрее POUNCE_SPEED по горизонтали)
function SK.pounceTime(dist, dz)
    local hgt = math.max(CFG.POUNCE_ARC, CFG.POUNCE_ARC + dz)          -- высота вершины над точкой взлёта
    local t1 = math.sqrt(2 * hgt / GRAV)
    local t2 = math.sqrt(2 * math.max(hgt - dz, 1) / GRAV)
    local Tm = t1 + t2
    if dist / Tm > CFG.POUNCE_SPEED then Tm = dist / CFG.POUNCE_SPEED end
    return clamp(Tm, 0.45, 2.4)
end

function SK.pounceTick(dt, now)
    local po = SK.po
    if not po.on then return end
    if not W.canAct() or S.fly ~= 0 then SK.pounceEnd(now) return end
    if po.phase == "land" then
        if now - po.t1 >= 0.35 then SK.pounceEnd(now) end
        return
    end
    SK.pounceAimAt()
    local me = ME:getPos()
    if po.phase == "wind" then
        if S.canVel then W.vel(V(0, 0, math.min(ME:getVelocity().z, 0))) end
        if now - po.t0 < CFG.POUNCE_WIND then return end
        local dx, dy = po.dest.x - me.x, po.dest.y - me.y
        po.T = SK.pounceTime(math.sqrt(dx * dx + dy * dy), po.dest.z - me.z)
        po.phase, po.t1, po.from = "leap", now, me
        SK.fallArm(now)
        snd(SN.roar, rnd(105, 125), 0.8, 90)
        snd(SN.wind, rnd(120, 140), 0.8, 85)
        W.dust(W.feet(), 4, SC, 180)
        sendDash(po.T)
    end
    local tl = now - po.t1
    local near = false
    if po.tgt and SK.pounceAlive(po.tgt) then
        local tp = po.tgt:getPos()
        local dx, dy = tp.x - me.x, tp.y - me.y
        near = tl > 0.05 and math.sqrt(dx * dx + dy * dy) <= SK.standOff() + 10 and math.abs(tp.z - me.z) < 110
    end
    if near or po.blocked or tl >= po.T or (S.canVel and tl > 0.25 and W.onGround()) then SK.pounceHit(now) return end
    if S.canVel then
        local rem = math.max(po.T - tl, 0.08)
        local vx, vy = (po.dest.x - me.x) / rem, (po.dest.y - me.y) / rem
        local sp = math.sqrt(vx * vx + vy * vy)
        if sp > 2400 then vx, vy, sp = vx * 2400 / sp, vy * 2400 / sp, 2400 end
        -- вертикаль: баллистика с учётом гравитации (чтобы долететь до точки за оставшееся время)
        local vz = clamp((po.dest.z - me.z) / rem + 0.5 * GRAV * rem, -1500, 1100)
        local v = ME:getVelocity()
        if tl > 0.15 and po.cmd > 200 and math.sqrt(v.x * v.x + v.y * v.y) < po.cmd * 0.2 then po.blocked = true end   -- врезался в стену
        po.cmd = sp
        W.vel(V(vx, vy, vz))
    else   -- нет права setVelocity: ведём игрока по дуге через setPos
        local u = clamp((tl + dt) / po.T, 0, 1)
        local a, b = po.from, po.dest
        local at = V(lerp(a.x, b.x, u), lerp(a.y, b.y, u), lerp(a.z, b.z, u) + 4 * u * (1 - u) * CFG.POUNCE_ARC)
        local up = V(0, 0, 36)
        local ok, tr = pcall(trace.hull, me + up, at + up, V(-16, -16, -34), V(16, 16, 34), W.filt(), MASK_MOVE)
        if ok and tr then
            if tr.Hit then po.blocked = true end
            pcall(function() ME:setPos(tr.HitPos - up) end)
        end
    end
end

------------------------------------------------------------------------------
-- ПЛАМЯ (MOUSE5, зажать)
------------------------------------------------------------------------------
function SK.flameStart(now)
    if FL.on or not W.canAct() or BT.on or DS.on or SK.po.on or FB.state == "charge" then return end
    FL.on, FL.hb, FL.t0, FL.tick, FL.snd, FL.fxT = true, now, now, 0, 0, 0
    FL.lastD = nil
    wout("Flame", 1)
    snd(SN.fire, rnd(70, 90), 0.8, 85)
    snd(SUCK, rnd(150, 170), 0.3, 75)
end

function SK.flameStop()
    if not FL.on then return end
    FL.on = false
    wout("Flame", 0)
end

function SK.flameTick(dt, now)
    FL.k = lerp(FL.k, FL.on and 1 or 0, math.min(1, dt * (FL.on and 9 or 6)))
    if not FL.on then return end
    if not W.canAct() or now - FL.hb > 0.7 or DS.on or BT.on then SK.flameStop() return end
    if now - FL.t0 < 0.12 then return end
    local busy = cpuLoad() > 0.7
    local mp, dir = SK.mouthAim(CFG.FLAME_RANGE + 500)
    FL.fxT = FL.fxT - dt
    if FL.fxT < -0.1 then FL.fxT = 0 end
    local n = 0
    while FL.fxT <= 0 and n < (busy and 1 or 2) do
        FL.fxT = FL.fxT + 0.03
        n = n + 1
        spawn(mp + dir * 6 + rdir() * 4, dir * rnd(850, 1150) + rdir() * 100, 16 * SC, 66 * SC, rnd(0.32, 0.42), 5, 40, 1.3)
    end
    if now >= FL.tick then
        local el = CFG.FLAME_TICK
        if FL.lastD and now - FL.lastD < 0.5 then el = now - FL.lastD end
        FL.lastD = now
        FL.tick = now + CFG.FLAME_TICK * (busy and 1.6 or 1)
        SK.coneDamage(mp, dir, CFG.FLAME_RANGE * SC, CFG.FLAME_R0 * SC, CFG.FLAME_R1 * SC, CFG.FLAME_DMG * el / CFG.FLAME_TICK, 3)
        if not busy then
            local ok, tr = pcall(trace.line, mp, mp + dir * (CFG.FLAME_RANGE * SC), W.filt(), MASK_SOLID)
            if ok and tr and tr.Hit and not tr.StartSolid and math.random() < 0.5 then
                spawn(tr.HitPos + tr.HitNormal * 6, tr.HitNormal * 120 + rdir() * 80, 14 * SC, 46 * SC, rnd(0.3, 0.5), 5, 20, 1.5)
            end
            if math.random() < 0.3 then W.boltStart(mp, mp + (dir + rdir() * 0.5) * rnd(50, 110) * SC, 0.12, 1.6 * SC) end
        end
    end
    if now >= FL.snd then
        FL.snd = now + 0.45
        snd(SN.flame, rnd(110, 125), 0.7, 85)
    end
end

------------------------------------------------------------------------------
-- ФАЕРБОЛ (R)
------------------------------------------------------------------------------
local FB_COL = { C(235, 252, 255, 255), C(70, 190, 255, 200), C(30, 100, 255, 120) }
local function fbShow(p, now, grow)
    local kk = math.max(0.8, SC)
    local s = 24 * kk * (1 + 0.12 * sin(now * 40)) * grow
    for i, h in ipairs(fbH) do
        local m = (i == 1) and 1 or ((i == 2) and 1.7 or 2.5)
        h:setPos(p)
        h:setAngles(A(now * 300 * ((i % 2 == 0) and 1 or -1), now * 420 + i * 40, now * 220))
        h:setScale(V(s * m, s * m, s * m) / CUBE_UNIT)
        h:setColor(FB_COL[i] or FB_COL[3])
        h:setNoDraw(false)
    end
end

function SK.fbStart(now)
    if FB.state ~= "none" or now < FB.cd or not W.canAct() or BT.on or DS.on or SK.po.on then return end
    if #fbH < FB_N then say("nofb", "Не хватило голограмм на фаербол - R не работает.", 10) return end
    SK.flameStop()
    FB.state, FB.t0 = "charge", now
    snd(SN.fire, rnd(60, 80), 0.8, 85)
    snd(SUCK, rnd(120, 140), 0.5, 80)
end

function SK.fbLaunch(now)
    local mp, dir = SK.mouthAim(CFG.FB_RANGE)
    FB.pos, FB.v, FB.age, FB.trail = mp, dir * CFG.FB_SPEED, 0, 0
    FB.state, FB.cd, FB.recT = "fly", now + CFG.FB_CD, now
    wout("Fireball", 1)
    fbShow(mp, now, 1)
    for i = 1, 6 do spawn(mp, (dir * rnd(300, 700) + rdir() * 120) * SC, 10 * SC, 30 * SC, rnd(0.3, 0.6), 5, 30, 1.5) end
    W.boltStart(mp, mp + dir * 90 * SC + rdir() * 20, 0.15, 2 * SC)
    snd(SN.fire, rnd(80, 100), 0.9, 95)
    snd(SN.roar, rnd(100, 120), 0.6, 90)
    sendShake(0.3, 0.3)
end

function SK.fbExplode(p, n)
    FB.state = "none"
    for _, h in ipairs(fbH) do pcall(h.setNoDraw, h, true) end
    wout("Fireball", 0)
    local R = CFG.FB_R * SC
    W.boomFx(p, n, 2.0)
    for i = 1, 6 do spawn(p, (n + rdir() * 0.9) * rnd(150, 520) * SC, 14 * SC, 40 * SC, rnd(0.4, 0.9), 5, 40, 1.4) end
    W.ringFx(p + n * 6, R, 10, SC * 1.4)
    for i = 1, 3 do W.boltStart(p, p + (n + rdir()) * rnd(60, 130) * SC, 0.25, 2.4 * SC) end
    snd(SN.boom, rnd(80, 100), 1.0, 105)
    snd("weapons/explode3.wav", rnd(90, 110), 0.6, 100)
    snd(SN.zap, rnd(90, 110), 0.8, 95)
    sendShake(0.8, 0.5)
    wout("HitPos", p)
    wout("Boom", 1)
    timer.simple(0.3, function() wout("Boom", 0) end)
    SK.areaDamage(p, R, CFG.FB_DMG, CFG.FB_FALL)
end

function SK.fbFly(dt, now)
    FB.age = FB.age + dt
    local p0 = FB.pos
    local p1 = p0 + FB.v * dt
    local rr = 10 * math.max(0.8, SC)
    local tr = trace.hull(p0, p1, V(-rr, -rr, -rr), V(rr, rr, rr), W.filt(), MASK_SOLID)
    if tr.Hit and not (tr.StartSolid and FB.age < 0.12) then
        local n = tr.HitNormal
        if n:getLength() < 0.1 then
            local vl = FB.v:getLength()
            n = (vl > 1) and (FB.v * -1 / vl) or V(0, 0, 1)
        end
        SK.fbExplode(tr.StartSolid and p0 or tr.HitPos, n)
        return
    end
    if FB.age > 6 or p1.z < -30000 then SK.fbExplode(p1, V(0, 0, 1)) return end
    FB.pos = p1
    fbShow(p1, now, 1)
    FB.trail = FB.trail - dt
    if FB.trail <= 0 then
        FB.trail = 0.04
        spawn(p1 - FB.v:getNormalized() * 14 * SC + rdir() * 6 * SC, rdir() * 60 * SC, 16 * SC, 5 * SC, rnd(0.3, 0.5), 5, 60, 1.2)
        if math.random() < 0.4 then W.boltStart(p1, p1 + rdir() * rnd(30, 60) * SC, 0.1, 1.4 * SC) end
    end
end

function SK.fbTick(dt, now)
    if FB.state == "charge" then
        if not W.canAct() then SK.fbCancel() return end
        local age = now - FB.t0
        local mp = SK.mouthPos()
        if math.random() < 0.7 then
            spawn(mp + rdir() * 30 * SC, rdir() * 40 * SC, 12 * SC, 3 * SC, rnd(0.15, 0.25), 5, 0, 0)
        end
        fbShow(mp, now, ease(age / CFG.FB_CHARGE) * 0.7)
        if age >= CFG.FB_CHARGE then SK.fbLaunch(now) end
    elseif FB.state == "fly" then
        SK.fbFly(dt, now)
    end
end

function SK.fbCancel()
    if FB.state == "none" then return end
    FB.state = "none"
    for _, h in ipairs(fbH) do pcall(h.setNoDraw, h, true) end
    wout("Fireball", 0)
end

function SK.cancelAll()
    SK.pounceEnd(timer.curtime())
    BT.on = false
    SK.flameStop()
    SK.dashEnd(timer.curtime())
    SK.fbCancel()
end
------------------------------------------------------------------------------
-- Превращение
------------------------------------------------------------------------------
function W.growFx(dt, now)
    local g = S.grow
    AN.fxT = AN.fxT - dt
    if AN.fxT <= 0 then
        AN.fxT = 0.06
        local feet = W.feet()
        local kk = math.max(0.4, g * SC)
        local r = 40 * kk
        spawn(feet + V(rnd(-r, r), rnd(-r, r), rnd(2, 40 * kk)), V(rnd(-30, 30), rnd(-30, 30), rnd(40, 110)) * kk,
              10 * kk, 44 * kk, rnd(0.9, 1.5), 2, 30, 1.2)
        if math.random() < 0.4 then
            spawn(feet + V(rnd(-r, r), rnd(-r, r), rnd(2, 40 * kk)), V(rnd(-20, 20), rnd(-20, 20), rnd(30, 90)) * kk,
                  6 * kk, 20 * kk, rnd(0.6, 1.0), 5, 30, 1.2)
        end
    end
    AN.boltT = AN.boltT - dt
    if AN.boltT <= 0 then
        AN.boltT = 0.07
        local kk = math.max(0.5, g * SC)
        local a = W.feet() + V(rnd(-40, 40), rnd(-40, 40), rnd(4, 60)) * kk
        W.boltStart(a, a + rdir() * rnd(50, 120) * kk, rnd(0.12, 0.26), 2 * kk)
        if math.random() < 0.3 then snd(SN.zap, rnd(100, 130), 0.5, 80) end
    end
end

function W.growDone(now)
    growReq(false)                 -- финальный проход масштаба с k = 1 (постепенно)
    HBS.retryAt = 0                -- пропы хитбокса создаются сами (по 2 за тик) в HB.update
    HB.reset()
    local feet = W.feet()
    W.ringFx(feet + V(0, 0, 8), 320 * SC, 12, SC * 1.5)
    W.boomFx(feet + V(0, 0, 4), V(0, 0, 1), 1.5)
    spawn(feet + V(0, 0, 40 * SC), V(0, 0, 0), 30 * SC, 220 * SC, 0.35, 4, 0, 2, C(190, 235, 255))
    for i = 1, 4 do W.boltStart(feet + V(0, 0, 30), feet + V(0, 0, 30) + rdir() * rnd(80, 150) * SC, 0.3, 2.6 * SC) end
    snd(SN.zap, rnd(90, 110), 0.9, 95)
    snd(SN.thunder, rnd(90, 110), 0.7, 95)
    snd(SN.roar, rnd(75, 90), 1.0, 95)
    AN.roarT0 = now
    sendShake(0.6, 0.5)
end

function W.finishNone()
    SK.cancelAll()
    if S.fly ~= 0 or S.carried then W.flyEnd() end
    HB.remove()
    local c = P.pos
    showForm(false)                -- детали скрываются постепенно
    for _, h in ipairs(boltH) do pcall(h.setNoDraw, h, true) end
    setBodyVisible(true)
    W.applySpeed(true)
    S.shrink = false
    S.gMode, S.gp, S.grow = 0, 0, 0.02
    GRP.pending = false
    W.morphFx(c, false)
    snd(SN.wind, rnd(110, 130), 0.5, 75)
    S.form, S.on = "none", false
    RS.k, RS.sl, RS.yawned = 0, 0, false
    wout("Active", 0)
    sendState()
end

function W.setForm(f)
    if not S.ready then return end
    if f == "none" then
        if S.shrink or S.form == "none" then return end
        S.shrink, S.gMode = true, -1
        SK.cancelAll()
        HB.remove()
        snd(SN.roar, rnd(120, 140), 0.6, 85)
        snd(SN.wind, rnd(110, 130), 0.6, 80)
        W.morphFx(P.pos, false)
        sendFade(CFG.MORPH_TIME)
        return
    end
    if S.form ~= "none" then return end
    if not parts.root then
        say("noroot", "Для дракона не хватило голограмм. Освободи слоты и перезапусти чип.", 15)
        return
    end
    pcall(function() S.origMT = ME:getMoveType() end)
    pcall(function() S.origWalk = ME:getWalkSpeed() end)
    pcall(function() S.origRun = ME:getRunSpeed() end)
    P.pos = ME:getPos() + V(0, 0, BODY_OFF)
    P.vx, P.vy, P.vz = 0, 0, 0
    P.yaw = ME:getEyeAngles().y
    AN.airK, AN.flyK, AN.wasAir, AN.off, AN.yawV, AN.bend, AN.chestP, AN.chestR, AN.dashK = 0, 0, false, V(0, 0, 0), 0, 0, 0, 0, 0
    AN.hop.k, AN.tail.w, AN.tail.z[NB] = 0, 0, nil
    AN.body.s, AN.body.sv, AN.body.p, AN.body.pv = 0, 0, 0, 0
    AN.crK, AN.crLow, AN.airV, AN.alt, AN.pnK, AN.windK, AN.fallT = 0, 0, 0, 0, 0, 0, 0
    RS.k, RS.sl, RS.yawned, RS.idle0, RS.act = 0, 0, false, timer.curtime(), true
    S.fly = 0
    S.lastT, S.wepT = timer.curtime(), 0
    setBodyVisible(false)
    S.grow, S.gp, S.gMode, S.gNext, S.shrink = 0.02, 0, 1, 0, false
    growReq(true)                  -- масштаб применяется постепенно, показ деталей идёт следом
    showForm(true)
    S.form, S.on = "dragon", true
    W.applySpeed(false)
    W.morphFx(P.pos, true)
    snd(SUCK, rnd(110, 130), 0.7, 90)
    snd(SN.roar, rnd(100, 120), 0.7, 85)
    wout("Active", 1)
    sendState()
    sendK()
    sendFade(CFG.MORPH_TIME)
end

function W.toggleB()
    if S.shrink or DT.on then return end
    if S.fly ~= 0 then say("flyB", "Сначала приземлись (N) - потом можно превращаться обратно.", 3) return end
    if S.form == "none" then W.setForm("dragon") else W.setForm("none") end
end

function W.speedStep(dir)
    local ns = clamp(S.runSpeed + dir * CFG.RUN_STEP, CFG.RUN_MIN, CFG.RUN_MAX)
    if ns == S.runSpeed then
        say("spdlim", (dir > 0) and "Это максимальная скорость бега." or "Это минимальная скорость бега.", 1.5)
        return
    end
    S.runSpeed = ns
    print("[Dragon] Скорость бега: " .. ns)
    wout("Speed", ns)
    if S.on then W.applySpeed(false) end
    sendK()
end

function W.stepFx(dt, spd, flying, onGnd)
    if flying then
        AN.windT = AN.windT - dt
        if spd > 500 and AN.windT <= 0 then
            AN.windT = 1.1
            snd(SN.wind, 100 + clamp((spd - 500) / 20, 0, 50), 0.35, 75)
        end
        return
    end
    if AN.hop.k > 0.5 then return end
    local es = math.max(spd, math.abs(AN.yawV) * 0.9 * CFG.TURN_STEP)
    if not onGnd or es < 80 then return end
    AN.stepT = AN.stepT - dt * clamp(es / 260, 0.4, 3)
    if AN.stepT <= 0 then
        AN.stepT = 0.5
        snd(SN.step, rnd(60, 80), 0.25, 70)
        if spd > 400 then W.dust(W.feet() - A(0, P.yaw, 0):getForward() * (60 * SC), 1, SC, 80) end
    end
end

------------------------------------------------------------------------------
-- Смерть: падает с рёвом, лежит, затем рассыпается по частям от хвоста к голове
------------------------------------------------------------------------------
-- к какому звену тела относится деталь (по имени - без вызовов getPos для 300+ деталей, это давало скачок CPU)
local function segKey(n)
    local i = tonumber(string.match(n, "^s(%d+)$")) or tonumber(string.match(n, "^bl(%d+)$"))
              or tonumber(string.match(n, "^sp(%d+)$")) or tonumber(string.match(n, "^sc(%d+)"))
    if i then return clamp(i, 1, NB) end
    local p = string.sub(n, 1, 2)
    if p == "tt" or p == "tf" then return NB end
    if p == "lt" or p == "ls" or p == "lp" or p == "lc" then
        local id = string.sub(n, 3, 4)
        if id == "FL" or id == "FR" then return 1 end
        if id == "RL" or id == "RR" then return 7 end
    end
    return 1
end

function W.deathStart(revive)
    if DT.on or S.form == "none" then return end
    DT.on, DT.t0, DT.revive, DT.fxT = true, timer.curtime(), revive, 0
    DT.thud, DT.ptr, DT.final = false, 1, false
    SK.cancelAll()
    if S.fly ~= 0 or S.carried then W.flyEnd() end
    HB.remove()
    if S.gMode ~= 0 or S.shrink then   -- погиб посреди превращения - падает уже целым драконом
        S.gMode, S.shrink, S.gp, S.grow = 0, false, 1, 1
        growReq(true)
    end
    local order = {}
    for _, e in ipairs(plist) do
        local key = segKey(e.d.n)
        order[#order + 1] = { e = e, t = DTK.DISS0 + (1 - (key - 1) / (NB - 1)) * DTK.DISS + rnd(0, 0.4) }
    end
    table.sort(order, function(a, b) return a.t < b.t end)
    DT.order = order
    snd(SN.roar, rnd(70, 85), 1.0, 95)
    snd(SN.thunder, rnd(80, 100), 0.8, 95)
    sendShake(0.7, 0.6)
    local c = W.feet() + V(0, 0, 50 * SC)
    W.boomFx(c, V(0, 0, 1), 1.2)
end

function W.deathTick(dt, now)
    local t = now - DT.t0
    AN.crK, AN.crLow = 0, 0
    local k = ease(t / DTK.COLLAPSE)
    local roar = clamp(1 - t / 0.7, 0, 1)
    W.animDragon(now, dt, {
        spd = 0, dirK = 1, fly = 0, air = 0, look = 0, lookP = 0,
        jaw = 40 * sin(clamp(t / 0.7, 0, 1) * PI), ext = -0.3 * roar, headP = -24 * roar,
        chestP = -12 * roar, chestR = 0, shake = 1.6 * roar, dash = 0, flame = 0,
        rest = k, sleep = ease((t - 0.3) / 0.9), yawn = 0, neckUp = 0, lash = 0, hurt = 0,
    })
    if not DT.thud and t >= DTK.COLLAPSE then
        DT.thud = true
        snd(SN.step, 35, 1.0, 90)
        W.dust(W.feet(), 6, SC, 140)
        sendShake(0.35, 0.4)
    end
    DT.fxT = DT.fxT - dt
    if DT.fxT <= 0 then
        DT.fxT = (t < DTK.DISS0) and 0.1 or 0.05
        local p = SK.partPos("s" .. math.random(1, NB)) or W.feet()
        spawn(p, rdir() * 120 * SC + V(0, 0, 60), 12 * SC, 40 * SC, rnd(0.5, 0.9), 5, 30, 1.4)
        W.boltStart(p, p + rdir() * rnd(40, 100) * SC, 0.15, 2 * SC)
        if math.random() < 0.3 then snd(SN.zap, rnd(90, 120), 0.5, 85) end
    end
    local ord, n = DT.order, 0
    while ord[DT.ptr] and ord[DT.ptr].t <= t and n < 25 do
        local o = ord[DT.ptr]
        DT.ptr = DT.ptr + 1
        n = n + 1
        pcall(o.e.h.setNoDraw, o.e.h, true)
        if DT.ptr % 6 == 0 then
            local ok, q = pcall(o.e.h.getPos, o.e.h)
            if ok and q then spawn(q, (rdir() * 80 + V(0, 0, 90)) * SC, 10 * SC, 34 * SC, rnd(0.5, 0.9), 5, 30, 1.4) end
        end
    end
    if DT.ptr > #ord and not DT.final then
        DT.final = true
        local c = W.feet() + V(0, 0, 40 * SC)
        W.boomFx(c, V(0, 0, 1), 1.4)
        W.ringFx(c, 200 * SC, 8, SC * 1.2)
        snd(SN.boom, rnd(90, 110), 0.8, 95)
        sendShake(0.3, 0.4)
    end
    if t >= DT.dur then
        DT.on = false
        W.finishNone()
    end
end

------------------------------------------------------------------------------
-- Главный цикл
------------------------------------------------------------------------------
local function update()
    if not S.on or not S.ready then return end
    local now = timer.curtime()
    local dt = clamp(now - S.lastT, 0, 0.08)
    S.lastT = now
    if dt <= 0 then return end
    if DT.on then W.deathTick(dt, now) return end
    if not ME:isAlive() then W.deathStart(false) return end

    S.wepT = S.wepT - dt
    if S.wepT <= 0 then S.wepT = 1; hideWeapons(false) end

    local ea = ME:getEyeAngles()

    if S.gMode == 1 then
        S.gp = math.min(1, S.gp + dt / CFG.MORPH_TIME)
        S.grow = 0.02 + 0.98 * ease(S.gp)
        if S.gp >= 1 then S.gMode = 0; S.grow = 1; W.growDone(now) end
    elseif S.gMode == -1 then
        S.gp = math.max(0, S.gp - dt / CFG.MORPH_TIME)
        S.grow = 0.02 + 0.98 * ease(S.gp)
        if S.gp <= 0 then W.finishNone() return end
    end
    if S.gMode ~= 0 then W.growFx(dt, now); GRP.pending = true end

    -- движение: на земле игрока двигает движок (рывок - скрипт), в полёте - скрипт; мы следуем за ним
    SK.dashTick(dt, now)
    SK.pounceTick(dt, now)
    local po = SK.po
    local flying = S.fly ~= 0
    if flying then
        W.flyStep(dt, now, ea)
        flying = S.fly ~= 0
    else
        local vel = ME:getVelocity()
        P.pos = ME:getPos() + V(0, 0, BODY_OFF)
        P.vx, P.vy, P.vz = vel.x, vel.y, vel.z
        if not DS.on and not po.on then W.boostMove(dt, ea) end
    end
    if not S.on then return end

    local spd2 = math.sqrt(P.vx * P.vx + P.vy * P.vy)
    local spd = flying and math.sqrt(P.vx * P.vx + P.vy * P.vy + P.vz * P.vz) or spd2
    local onGnd = W.onGround()
    if math.abs(P.vz) > 20 then AN.stillT = 0 else AN.stillT = AN.stillT + dt end
    local walkAir = (not flying) and (not onGnd) and (P.vz > 20 or P.vz < -80 or (AN.wasAir and AN.stillT < 0.25))
    if po.phase == "leap" and not flying then walkAir = true end
    AN.airK = lerp(AN.airK, walkAir and 1 or 0, math.min(1, dt * (walkAir and 9 or 14)))
    AN.flyK = lerp(AN.flyK, flying and 1 or 0, math.min(1, dt * 3))

    local yaw0 = P.yaw
    local look0 = ((ea.y - P.yaw + 180) % 360) - 180
    if not (RS.k > 0.3 and not RS.act and not flying and math.abs(look0) < 45) then
        local face, turn = ea.y, flying and 220 or 340
        if po.on and po.phase ~= "land" then face, turn = deg(atan2(po.dir.y, po.dir.x)), 900 end   -- в броске смотрит на жертву
        P.yaw = approachAngle(P.yaw, face, turn * dt)
    end
    AN.yawV = lerp(AN.yawV, (((P.yaw - yaw0 + 180) % 360) - 180) / dt, math.min(1, dt * 8))
    local look = ((ea.y - P.yaw + 180) % 360) - 180

    -- приземление после прыжка
    if AN.wasAir and not walkAir and not flying then
        local kq = clamp(-AN.vzLast / 450, 0.3, 1)
        snd(SN.step, rnd(60, 80), 0.8 * kq + 0.2, 80)
        W.dust(W.feet(), 3, SC * kq, 100)
        if kq > 0.6 then sendShake(0.12 * kq, 0.2) end
        AN.body.sv = AN.body.sv - clamp(-AN.vzLast / SC * 0.8, 60, 360) * CFG.AIR_INERTIA
    end
    if walkAir and not AN.wasAir and P.vz > 60 then AN.body.sv = AN.body.sv + 110 * CFG.AIR_INERTIA end
    W.bodyPhys(dt, walkAir, P.vz)
    local airT = walkAir and clamp(P.vz / SC, -260, 260) * CFG.AIR_INERTIA or 0
    AN.airV = lerp(AN.airV, airT, math.min(1, dt * 18))
    if airT == 0 and math.abs(AN.airV) < 2 then AN.airV = 0 end
    AN.alt = walkAir and math.min(W.altitude(), 2000) / SC or 0
    AN.fallT = (walkAir and P.vz < -80) and (AN.fallT + dt) or 0
    if walkAir then AN.airUp = lerp(AN.airUp, clamp(P.vz / 220 + 0.5, 0, 1), math.min(1, dt * 10)) end
    local duck = (not flying) and onGnd and (not po.on) and ME:keyDown(IN.DUCK)
    AN.crK = lerp(AN.crK, (duck or po.phase == "wind") and 1 or 0, math.min(1, dt * (po.on and 16 or 8)))
    if AN.crK < 0.005 then AN.crK = 0 end
    AN.crLow = AN.crK * clamp(CFG.CROUCH, 0, 0.85)
    AN.pnK = lerp(AN.pnK, (po.phase == "leap") and 1 or 0, math.min(1, dt * 12))
    AN.windK = lerp(AN.windK, (po.phase == "wind") and 1 or 0, math.min(1, dt * 14))
    AN.wasAir = walkAir
    AN.vzLast = P.vz

    local dirK = 1
    if spd2 > 30 then
        local yr = rad(P.yaw)
        if (P.vx * cos(yr) + P.vy * sin(yr)) / spd2 < -0.35 then dirK = -1 end
    end
    local rsp = select(2, W.speeds())
    AN.sprintK = lerp(AN.sprintK, clamp((spd - 250) / (0.5 * rsp), 0, 1), math.min(1, dt * 4))

    -- прыжковый бег: только вперёд по земле
    local hopT = 0
    if not flying and not walkAir and not DS.on and not po.on and AN.crK < 0.3 and S.gMode == 0 and spd2 > 150 and ME:keyDown(IN.FWD) then
        local yr = rad(P.yaw)
        if (P.vx * cos(yr) + P.vy * sin(yr)) / spd2 > 0.5 then hopT = 1 end
    end
    local hopSprint = nil
    if hopT > 0 then hopSprint = ME:keyDown(IN.SPEED) and 1 or 0 end

    -- способности
    SK.biteTick(now)
    SK.flameTick(dt, now)
    SK.fbTick(dt, now)

    -- общая поза головы и тела
    AN.idleP = AN.idleP + dt
    local flinchF = clamp(1 - (now - AN.flinchT0) / 0.55, 0, 1)
    flinchF = flinchF * flinchF * AN.flinchS
    local ps = { jaw = 2 + 1.2 * sin(AN.idleP * 1.7), ext = 0, lunge = 0, chestP = 0, headP = 0, shake = 0 }
    if BT.on then
        local bp = SK.bitePose(now)
        ps.jaw, ps.ext, ps.lunge, ps.chestP, ps.headP = bp.jaw, bp.ext, bp.lunge, bp.chestP, bp.headP
    end
    if FL.k > 0.01 then
        ps.jaw = math.max(ps.jaw, 36 * FL.k)
        ps.ext = ps.ext + 0.35 * FL.k
        ps.headP = ps.headP - 6 * FL.k
        ps.shake = 1.4 * FL.k
    end
    local fbK = (FB.state == "charge") and clamp((now - FB.t0) / CFG.FB_CHARGE, 0, 1) or 0
    local fbR = clamp(1 - (now - FB.recT) / 0.35, 0, 1)
    fbR = fbR * fbR
    if fbK > 0 or fbR > 0 then
        ps.jaw = math.max(ps.jaw, 32 * fbK + 22 * fbR)
        ps.ext = ps.ext - 0.3 * fbK + 0.7 * fbR
        ps.lunge = ps.lunge + 16 * fbR
        ps.headP = ps.headP - 8 * fbK
    end
    local ra = now - AN.roarT0
    if ra >= 0 and ra < 1.2 then
        local rk = sin(PI * ra / 1.2) ^ 0.7
        ps.jaw = math.max(ps.jaw, 40 * rk)
        ps.ext = ps.ext - 0.3 * rk
        ps.headP = ps.headP - 18 * rk
        ps.shake = math.max(ps.shake, 1.2 * rk)
    end
    if AN.windK > 0.01 then ps.headP = ps.headP + 8 * AN.windK; ps.jaw = math.max(ps.jaw, 12 * AN.windK) end
    if AN.pnK > 0.01 then   -- в броске: шея вытянута, пасть раскрыта
        ps.jaw = math.max(ps.jaw, 42 * AN.pnK)
        ps.ext = ps.ext + 0.75 * AN.pnK
        ps.headP = ps.headP - 6 * AN.pnK
    end
    if po.phase == "land" then   -- вцепился: пасть захлопывается, голова вниз
        local u = clamp((now - po.t1) / 0.35, 0, 1)
        ps.jaw = math.max(ps.jaw, 30 * clamp(1 - u * 4, 0, 1))
        ps.headP = ps.headP + 18 * sin(PI * u)
    end
    AN.dashK = lerp(AN.dashK, DS.on and 1 or 0, math.min(1, dt * 12))
    ps.ext = ps.ext + AN.dashK - 0.5 * flinchF
    ps.jaw = math.max(ps.jaw, 22 * AN.dashK, 24 * flinchF)
    ps.headP = ps.headP - 16 * flinchF
    ps.chestP = ps.chestP - 8 * flinchF
    ps.shake = math.max(ps.shake, 0.9 * flinchF)
    -- ранен (меньше 40% здоровья): тяжело дышит, из тела сыплются искры, глаза мерцают
    local hurtK = 0
    if CFG.HIT_ENABLED and not HBS.dead and HBS.hp > 0 then hurtK = clamp(1 - HBS.hp / (CFG.HIT_HP * 0.4), 0, 1) end
    if hurtK > 0 then
        ps.chestP = ps.chestP + hurtK * 2.5 * sin(now * 5.5)
        AN.leakT = AN.leakT - dt
        if AN.leakT <= 0 then
            AN.leakT = rnd(0.35, 0.9) / (0.4 + hurtK)
            local sp = SK.partPos("s" .. math.random(1, NB))
            if sp then
                spawn(sp, V(rnd(-30, 30), rnd(-30, 30), 40) * SC, 5 * SC, 1.5 * SC, rnd(0.4, 0.8), 6, -300, 0.8)
                if math.random() < 0.25 then W.boltStart(sp, sp + rdir() * rnd(20, 50) * SC, 0.12, 1.2 * SC) end
            end
        end
    end

    -- ОТДЫХ: стоит без дела REST_AFTER сек -> ложится, зевает; ещё SLEEP_AFTER сек -> засыпает; любое действие будит
    local act = flying or walkAir or (not onGnd) or spd2 > 40 or math.abs(AN.yawV) > 25 or BT.on or FL.on or DS.on or po.on or AN.crK > 0.05
                or FB.state ~= "none" or flinchF > 0.01 or S.gMode ~= 0
    RS.act = act
    if act or not CFG.REST_ENABLED then RS.idle0 = now end
    local idle = now - RS.idle0
    if idle >= CFG.REST_AFTER then
        if RS.k <= 0.001 then snd(SN.growl, 50, 0.3, 65) end
        RS.k = math.min(1, RS.k + dt / CFG.LIE_TIME)
    else
        RS.k = math.max(0, RS.k - dt / 1.2)
    end
    if idle >= CFG.REST_AFTER + CFG.SLEEP_AFTER and RS.k >= 1 then RS.sl = math.min(1, RS.sl + dt / 2.5)
    else RS.sl = math.max(0, RS.sl - dt / 0.5) end
    if RS.k >= 1 and not RS.yawned then
        RS.yawned, RS.yawn0, RS.yawnSnd = true, now, false
        snd(SN.step, 40, 0.8, 75)
        W.dust(W.feet(), 2, SC, 70)
    elseif RS.k < 0.02 then
        RS.yawned = false
    end
    local yawn = 0
    local yu = (now - RS.yawn0) / CFG.YAWN_TIME
    if RS.yawned and yu >= 0 and yu < 1 then
        yawn = ease(yu / 0.3) * ease((1 - yu) / 0.35) * clamp((RS.k - 0.8) / 0.2, 0, 1)
        if yu > 0.2 and not RS.yawnSnd then RS.yawnSnd = true; snd(SN.growl, 62, 0.55, 75) end
    end
    local restE, slE = ease(RS.k), ease(RS.sl)
    if RS.sl > 0.95 then   -- спит: храп и голубые облачка у морды
        RS.snoreT = RS.snoreT - dt
        if RS.snoreT <= 0 then
            RS.snoreT = 3.6
            snd(SN.growl, 38, 0.3, 65)
            local hpos = SK.partPos("hd")
            if hpos then
                for q = 1, 3 do
                    spawn(hpos + V(rnd(-6, 6), rnd(-6, 6), 18 * SC), V(rnd(-10, 10), rnd(-10, 10), 26) * SC, 3 * SC, 10 * SC, 2.2, 2, 14, 1.6)
                end
            end
        end
    end
    ps.neckUp = 0
    if yawn > 0.001 then
        ps.jaw = math.max(ps.jaw, 46 * yawn)
        ps.headP = ps.headP - 22 * yawn
        ps.neckUp = 9 * yawn
        ps.chestP = ps.chestP - 5 * yawn
    end
    ps.chestP = ps.chestP + restE * 1.1 * sin(now * (1.7 - 0.7 * slE))

    -- ПОКОЙ: пока стоит (и ещё не лёг) - иногда осматривается, принюхивается, встряхивается, виляет хвостом, садится
    local ibN, envT = nil, 0
    if act or RS.k > 0.02 or not CFG.IDLE_BEHAVIORS then
        IB.name = nil
        IB.next = now + rnd(3, 6)
    else
        if not IB.name and idle >= 3 and now >= IB.next then
            local names = { "look", "sniff", "shake", "wag" }
            if CFG.IDLE_SIT then names[#names + 1] = "sit" end
            local pick = names[math.random(#names)]
            if pick == IB.last then pick = names[math.random(#names)] end
            IB.name, IB.last, IB.t0, IB.dur = pick, pick, now, IBD[pick]
            IB.side = (math.random() < 0.5) and 1 or -1
            if pick == "shake" then
                snd(SN.zap, rnd(95, 110), 0.3, 70)
                for q = 1, 2 do
                    local sp = SK.partPos("s" .. math.random(1, NB))
                    if sp then W.boltStart(sp, sp + rdir() * rnd(25, 50) * SC, 0.2, 1.4 * SC) end
                end
            end
        end
        if IB.name then
            local u = (now - IB.t0) / IB.dur
            if u >= 1 then
                IB.name = nil
                IB.next = now + rnd(4, 8)
            else
                ibN = IB.name
                envT = ease(u / 0.2) * ease((1 - u) / 0.2)
            end
        end
    end
    if ibN then IB.cur = ibN end
    local ibFast = AN.windK > 0.01 or AN.crK > 0.05 or AN.airK > 0.05 or SK.po.on
    IB.env = lerp(IB.env, envT, math.min(1, dt * (ibN and 12 or (ibFast and 20 or 6))))
    if IB.env < 0.005 and not ibN then IB.cur = nil end
    local ibe, ibT = IB.env, now - IB.t0
    local ibLookX, ibWag, ibShiv, ibSit, ibSniff = 0, 0, 0, 0, 0
    if IB.cur == "look" then
        ibLookX = IB.side * 55 * sin(ibT * 1.4) * ibe
        ps.headP = ps.headP + 5 * sin(ibT * 1.4 + 1) * ibe
    elseif IB.cur == "sniff" then
        ibSniff = ibe
        ibLookX = IB.side * 10 * sin(ibT * 3) * ibe
        ps.headP = ps.headP + (12 + 4 * sin(ibT * 13)) * ibe
        ps.neckUp = ps.neckUp - 6 * ibe
    elseif IB.cur == "shake" then
        ibShiv = ibe
        ibLookX = 14 * sin(ibT * 33) * ibe
        ps.chestP = ps.chestP + 2 * sin(ibT * 29) * ibe
        IB.fxT = IB.fxT - dt
        if IB.fxT <= 0 and ibe > 0.3 then
            IB.fxT = 0.12
            local sp = SK.partPos("s" .. math.random(1, NB))
            if sp then spawn(sp, rdir() * 60 * SC, 4 * SC, 14 * SC, 0.5, 2, 0, 1.5) end
        end
    elseif IB.cur == "wag" then
        ibWag = ibe
    elseif IB.cur == "sit" then
        ibSit = ibe
        ibLookX = IB.side * 35 * sin(ibT * 0.9) * ibe
        ps.headP = ps.headP - 6 * ibe
    end

    local fp = 0
    if flying then   -- нос приподнят, на скорости тело выравнивается
        local sp01 = clamp(spd / CFG.FLY_SPEED, 0, 1.5)
        fp = clamp(-P.vz / 900 * 32, -38, 38) - 22 * (1 - 0.55 * math.min(1, sp01)) + 7 * sp01
    end
    AN.chestP = lerp(AN.chestP, fp, math.min(1, dt * 6))
    local crT = clamp(-AN.yawV * 0.06, -22, 22) * (0.35 + 0.65 * AN.flyK)
    AN.chestR = lerp(AN.chestR, crT, math.min(1, dt * 6))

    AN.off = A(0, P.yaw, 0):getForward() * (ps.lunge * SC) + V(0, 0, AN.flyK * 5 * SC * sin(AN.vph - 0.4))   -- парение
    place(S.shake)

    if S.gMode == 0 then
        local boost = 1 + 1.5 * AN.sprintK + (BT.on and 1.5 or 0) + FL.k * 0.8 + AN.dashK * 6 + ((FB.state ~= "none") and 1 or 0)
        boost = math.max(0.15, boost * (1 - 0.85 * slE))
        if cpuLoad() < 0.6 then W.auraTick(dt, now, boost) end   -- при высокой нагрузке молнии ауры не спавним
    end

    W.animDragon(now, dt, {
        spd = spd, dirK = dirK, fly = AN.flyK, air = AN.airK, look = look, lookP = ea.p,
        jaw = ps.jaw, ext = ps.ext, headP = ps.headP, chestP = AN.chestP + ps.chestP, chestR = AN.chestR + AN.flinchSide * 6 * flinchF,
        shake = ps.shake, dash = AN.dashK, flame = FL.k,
        rest = restE, sleep = slE, yawn = yawn, neckUp = ps.neckUp,
        lash = AN.flinchSide * flinchF, hurt = hurtK,
        hop = hopT, sprint = hopSprint,
        crouch = AN.crK, wind = AN.windK, pounce = AN.pnK,
        bodyZ = AN.body.s, bodyP = AN.body.p, airV = AN.airV, airUp = AN.airUp, alt = AN.alt, fallT = AN.fallT,
        lookX = ibLookX, wag = ibWag, shiv = ibShiv, sit = ibSit, sniff = ibSniff, ibT = ibT,
    })

    W.stepFx(dt, spd, flying, onGnd)
    HB.update(dt, now)
end

local fxT = timer.curtime()
local fxAcc, fxN = 0, 0
local function fxUpdate()
    local now = timer.curtime()
    local dt = clamp(now - fxT, 0, 0.1)
    fxT = now
    if dt <= 0 then return end
    SK.fallGuard(now)
    fxAcc = math.min(fxAcc + dt, 0.15)
    fxN = fxN + 1
    if cpuLoad() > 0.65 and fxN % 2 == 1 then return end    -- при нагрузке частицы и молнии обновляем через тик
    local d = fxAcc
    fxAcc = 0
    pUpdate(d)
    W.boltTick(now)
    W.flashTick(now)
end

local lastErr = nil
hook.add("tick", "dr_tick", function()
    pcall(fxUpdate)
    pcall(W.pump)
    local ok, err = pcall(update)
    if not ok then
        local txt = (type(err) == "table") and tostring(err.message or "?") or tostring(err)
        if txt ~= lastErr then lastErr = txt; print("[Dragon] ошибка: " .. txt) end
    end
end)

------------------------------------------------------------------------------
-- Ввод от клиента: 1 = B, 2 = N, 3 = MOUSE4, 4 = MOUSE5 зажата (повторяется), 5 = MOUSE5 отпущена, 6 = R, 7 = "=", 8 = "-", 9 = G
------------------------------------------------------------------------------
net.receive("dr_key", function(_, ply)
    if ply ~= ME then return end
    local k = net.readUInt(4)
    if not S.ready then print("[Dragon] Модель ещё собирается..."); return end
    local ok, err = pcall(function()
        local now = timer.curtime()
        if k == 1 then W.toggleB()
        elseif k == 2 then
            if S.fly == 0 then W.flyStart(now)
            elseif S.fly == 1 then W.flyLand(now)
            else S.fly = 1; sendState() end
        elseif k == 3 then SK.dashStart(now)
        elseif k == 4 then
            if FL.on then FL.hb = now else SK.flameStart(now) end
        elseif k == 5 then SK.flameStop()
        elseif k == 6 then SK.fbStart(now)
        elseif k == 7 then W.speedStep(1)
        elseif k == 8 then W.speedStep(-1)
        elseif k == 9 then SK.pounceStart(now) end
    end)
    if not ok then print("[Dragon] ошибка: " .. tostring(type(err) == "table" and err.message or err)) end
end)

net.receive("dr_hello", function(_, ply)
    if ply ~= ME then return end
    sendState(); sendRoots(); sendK()
end)

-- урон по хитбоксу
local DMG_FIRE = bit.bor((DMG and DMG.BURN) or 8, (DMG and DMG.SLOWBURN) or 2097152)
local function isFireDmg(t)
    local ok, r = pcall(function() return bit.band(t, DMG_FIRE) ~= 0 end)
    return ok and r or false
end
local DMG_BLAST = (DMG and DMG.BLAST) or 64
local function isBlastDmg(t)
    local ok, r = pcall(function() return bit.band(t, DMG_BLAST) ~= 0 end)
    return ok and r or false
end

hook.add("EntityTakeDamage", "dr_hit", function(target, attacker, inflictor, amount, dtype, dpos, dforce)
    if HBS.dead or not next(HBS.ents) then return end
    local idx = HB.indexOf(target)
    if not idx then return end
    HBS.hookSeen = true
    if CFG.HIT_NO_FIRE and isFireDmg(dtype) then HB.noFire(); return true end
    if HBS.inBlast then return end
    local now = timer.curtime()
    if now < HBS.ignoreUntil then return end
    if not CFG.HIT_OWN_DAMAGE and sameEnt(attacker, ME) then return end
    local amt = amount
    if isBlastDmg(dtype) then
        local b = HBS.blast
        if b and now - b.t < 0.05 and b.i ~= idx then
            amt = math.max(0, amount - b.amt)
            b.amt = math.max(b.amt, amount)
        else
            HBS.blast = { t = now, i = idx, amt = amount }
        end
    end
    if amt > 0 then pcall(HB.hurt, amt, dpos) end
end)

hook.add("playerDeath", "dr_death", function(victim)
    if victim == ME and S.on then pcall(W.deathStart, false) end
end)
hook.add("removed", "dr_removed", function()
    pcall(HB.remove)
    if S.on then pcall(W.applySpeed, true) end
    if S.carried or S.fly ~= 0 then pcall(W.flyEnd) end
    if S.canMT and S.on then pcall(function() ME:setMoveType(S.origMT) end) end
    setBodyVisible(true)
    wout("Boom", 0); wout("Active", 0); wout("Flying", 0); wout("Flame", 0); wout("Fireball", 0); wout("Dash", 0)
end)

------------------------------------------------------------------------------
-- Запуск: постепенная сборка (сначала модель, потом молнии, фаербол, частицы).
-- За один тик строится не больше нескольких голограмм (при нагрузке - ещё меньше).
------------------------------------------------------------------------------
setBodyVisible(true)
wout("Active", 0); wout("Speed", S.runSpeed); wout("Boom", 0); wout("Strike", 0)
wout("Flying", 0); wout("Flame", 0); wout("Fireball", 0); wout("Dash", 0)
do
    local c = queue.cnt
    print("[Dragon] Свободно голограмм: " .. queue.left .. ". Собираю дракона: " .. queue.total .. " деталей из " .. queue.all ..
          " (уровни 1-4: " .. c[1] .. "/" .. c[2] .. "/" .. c[3] .. "/" .. c[4] .. ")...")
end

local planned, nBolt, nFb, nPt = false, 0, 0, 0
hook.add("think", "dr_build", function()
    local lim = (cpuLoad() > 0.5) and 3 or 8
    local made = 0
    local function can()
        return made < lim and hologram.canSpawn() and cpuLoad() <= 0.6
    end
    local out = false
    while qi <= #queue do
        if hologram.hologramsLeft() <= 0 then out = true; break end
        if not can() then return end
        buildPart(queue[qi])
        qi = qi + 1
        made = made + 1
    end
    if out then
        print("[Dragon] Лимит голограмм исчерпан - часть деталей не построена. Освободи слоты и перезапусти чип.")
        qi = #queue + 1
    end

    if not planned then
        planned = true
        local left = hologram.hologramsLeft()
        nBolt = (left >= BOLT_N + 2) and BOLT_N or 0
        left = left - nBolt
        nFb = (left >= FB_N + 2) and FB_N or 0
        left = left - nFb
        nPt = clamp(left - 1, 0, PT_N)
        print("[Dragon] Эффекты: звеньев молний " .. nBolt .. ", деталей фаербола " .. nFb .. ", частиц " .. nPt ..
              ", осталось голограмм " .. math.max(0, left - nPt))
        if nFb == 0 then print("[Dragon] Не хватило голограмм на фаербол - R работать не будет.") end
    end
    while #boltH < nBolt do
        if not can() then return end
        buildBolt()
        made = made + 1
    end
    while #fbH < nFb do
        if not can() then return end
        buildFb()
        made = made + 1
    end
    while #pts < nPt do
        if not can() then return end
        buildPt()
        made = made + 1
    end

    hook.remove("think", "dr_build")
    AN.eyesClosed = nil                     -- детали уже скрыты при постройке
    W.detectMover()
    S.ready = true
    sendRoots(); sendState(); sendK()
    print("[Dragon] Готово! B - дракон, N - полёт, ЛКМ+ПКМ - укус, MOUSE4 - рывок, MOUSE5 (зажать) - пламя, R - фаербол, G - прыжок на жертву, CTRL - присесть. " ..
          "Хитбокс: " .. CFG.HIT_HP .. " HP.")
    if not S.canPos then print("[Dragon] У чипа нет права setPos - полёт (N) и рывок без setVelocity работать не будут.") end
end)

------------------------------------------------------------------------------
elseif player() == owner() then -- КЛИЕНТ (только у владельца)
------------------------------------------------------------------------------

local K_B  = (KEY and KEY.B) or 12
local K_N  = (KEY and KEY.N) or 24
local K_R  = (KEY and KEY.R) or 28
local K_G  = (KEY and KEY.G) or 17
local K_EQ = (KEY and KEY.EQUAL) or 63
local K_MN = (KEY and KEY.MINUS) or 62
local K_M4 = (MOUSE and MOUSE.MOUSE4) or 110
local K_M5 = (MOUSE and MOUSE.MOUSE5) or 111

local on, flying = false, false
local gRoot
local held, nextSend = false, 0
local hudWarned, camSeen = false, false
local shakeAmp, shakeUntil, shakeDur = 0, 0, 1
local hbHp, hbMax, hbOn = 0, 1, false
local runSpd = CFG.RUN_SPEED
local fadeT0, fadeDur = 0, 0
local dashT0, dashDur = -10, 0

local function ensureHud()
    local ok, err = pcall(enableHud, player(), true)
    if not ok and not hudWarned then
        hudWarned = true
        local txt = (type(err) == "table") and tostring(err.message or "?") or tostring(err)
        print("[Dragon] Не удалось включить Starfall HUD (" .. txt .. "): камера от третьего лица может не работать")
    end
end

local function send(k)
    net.start("dr_key")
    net.writeUInt(k, 4)
    net.send()
end

hook.add("inputPressed", "dr_keys", function(key)
    local typing = false
    pcall(function() typing = player():isTyping() end)
    if typing then return end
    if key == K_B then send(1)
    elseif key == K_N then send(2)
    elseif key == K_EQ then send(7)
    elseif key == K_MN then send(8)
    elseif key == K_M4 and on then send(3)
    elseif key == K_M5 and on then
        held = true
        nextSend = timer.curtime() + 0.2
        send(4)
    elseif key == K_R and on then send(6)
    elseif key == K_G and on then send(9) end
end)

hook.add("inputReleased", "dr_keys_up", function(key)
    if key == K_M5 and held then held = false; send(5) end
end)

-- пока MOUSE5 зажата, подтверждаем это серверу (иначе пламя само гаснет)
hook.add("think", "dr_hold", function()
    if not held then return end
    local now = timer.curtime()
    if not on then
        held = false
        send(5)
    elseif now >= nextSend then
        nextSend = now + 0.2
        send(4)
    end
end)

net.receive("dr_state", function()
    on = net.readBool()
    flying = net.readBool()
    if on and CFG.THIRD_PERSON then
        ensureHud()
        camSeen = false
        timer.simple(1, function()
            if on and not camSeen then
                print("[Dragon] Камера не включилась: у чипа нет права на смену вида (calcview) или не подключён Starfall HUD. Поставь THIRD_PERSON = false")
            end
        end)
    end
end)

net.receive("dr_fade", function()
    fadeDur = net.readFloat()
    fadeT0 = timer.curtime()
end)

net.receive("dr_dash", function()
    dashDur = net.readFloat()
    dashT0 = timer.curtime()
end)

net.receive("dr_k", function()
    runSpd = net.readFloat()
end)

net.receive("dr_hp", function()
    hbHp, hbMax, hbOn = net.readFloat(), math.max(1, net.readFloat()), net.readBool()
end)

net.receive("dr_roots", function()
    net.readEntity(function(e) gRoot = e end)
end)

net.receive("dr_shake", function()
    local a, d = net.readFloat(), net.readFloat()
    local now = timer.curtime()
    if now > shakeUntil or a >= shakeAmp * 0.5 then
        shakeAmp, shakeDur, shakeUntil = a, math.max(0.1, d), now + d
    end
end)

hook.add("drawhud", "dr_hud", function()
    if not on and not (fadeDur > 0 and timer.curtime() - fadeT0 < fadeDur) then return end
    pcall(function()
        local sw, sh = 1920, 1080
        local okR, rw, rh = pcall(render.getGameResolution)
        if not okR or not rw then okR, rw, rh = pcall(render.getResolution) end
        if okR and rw then sw, sh = rw, rh end
        render.setFont(render.getDefaultFont())
        local nowF = timer.curtime()
        if fadeDur > 0 and nowF - fadeT0 < fadeDur then      -- экран темнеет, мелькают голубые вспышки молний
            local u = (nowF - fadeT0) / fadeDur
            render.setColor(Color(4, 14, 40, math.floor(185 * math.sin(u * math.pi))))
            render.drawRect(0, 0, sw, sh)
            if math.random() < 0.12 then
                render.setColor(Color(120, 200, 255, math.floor(60 + 50 * math.random())))
                render.drawRect(0, 0, sw, sh)
            end
        end
        if not on then return end
        if hbOn then
            local w, h = math.floor(sw * 0.28), 14
            local x, y = math.floor(sw / 2 - w / 2), 36
            local f = math.max(0, math.min(1, hbHp / hbMax))
            render.setColor(Color(0, 0, 0, 170))
            render.drawRect(x - 2, y - 2, w + 4, h + 4)
            render.setColor(Color(math.floor(255 - 195 * f), math.floor(90 + 120 * f), math.floor(120 + 135 * f), 235))
            render.drawRect(x, y, math.floor(w * f), h)
            render.setColor(Color(255, 255, 255, 255))
            render.drawSimpleText(math.floor(sw / 2), y + h + 10, "DRAGON  " .. math.ceil(hbHp) .. " / " .. math.floor(hbMax), 1, 1)
        end
        render.setColor(Color(255, 255, 255, 235))
        render.drawSimpleText(math.floor(sw / 2), sh - 46, string.format("%s   RUN %d", flying and "FLY" or "GROUND", math.floor(runSpd)), 1, 1)
    end)
end)

hook.add("calcview", "dr_cam", function(pos, ang, fov, znear, zfar)
    if not on or not CFG.THIRD_PERSON then return end
    if not (gRoot and gRoot:isValid()) then return end
    camSeen = true
    local kk = CFG.SC
    local target = gRoot:getPos() + Vector(0, 0, CFG.CAM_UP * kk)
    local dist = CFG.CAM_DIST * kk * (flying and 1.15 or 1)
    local origin = target - ang:getForward() * dist
    local tr = trace.line(target, origin, nil, 16395)
    if tr.Hit then origin = tr.HitPos + tr.HitNormal * 4 end
    local a2 = ang
    local now = timer.curtime()
    if now < shakeUntil then
        local k = ((shakeUntil - now) / shakeDur) * shakeAmp
        origin = origin + Vector(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1) * (7 * k)
        a2 = Angle(ang.p + (math.random() * 2 - 1) * 1.1 * k, ang.y + (math.random() * 2 - 1) * 1.1 * k, ang.r)
    end
    local f2 = fov
    local du = (now - dashT0) / (dashDur + 0.25)
    if du >= 0 and du < 1 then f2 = fov + CFG.DASH_FOV * math.sin(du * math.pi) ^ 0.8 end   -- FOV растёт в рывке
    return { origin = origin, angles = a2, fov = f2, znear = znear, zfar = zfar }
end)

timer.simple(1.5, function()
    if CFG.THIRD_PERSON then ensureHud() end
    net.start("dr_hello")
    net.send()
end)

end


-- ↑↑↑ КОНЕЦ КОДА ЧИПА ↑↑↑


-- ==================== ПОДВАЛ (не трогать) ====================
end

local function __start()
    if __on then return end
    __on = true
    __sid = __sid + 1
    -- Сначала сигнал клиентам, потом серверный код: так клиентская часть
    -- успеет запуститься и принять net-сообщения чипа.
    __sync()
    __body()
end

if CLIENT then
    net.receive("__active", function()
        if net.readBool() then __start() else __stop() end
    end)

    -- Перенос клавиш (только владелец)
    if player() == owner() then
        local function __send(key, down)
            if not __on then return end
            net.start("__key_fwd")
            net.writeUInt(key, 16)
            net.writeBool(down)
            net.send()
        end
        __hook.add("inputPressed",  "__key_fwd_d", function(key) __send(key, true)  end)
        __hook.add("inputReleased", "__key_fwd_u", function(key) __send(key, false) end)

        -- Запасной запрос состояния, если ClientInitialized не сработал
        net.start("__req")
        net.send()
    end
else
    wire.adjustPorts(__IN, __OUT)

    net.receive("__key_fwd", function(len, ply)
        if ply ~= owner() then return end
        local key  = net.readUInt(16)
        local down = net.readBool()
        __hook.run(down and "__PlayerButtonDown" or "__PlayerButtonUp", ply, key)
    end)

    net.receive("__req", function(len, ply) __sync(ply) end)

    -- Клиент, который загрузился позже, сразу узнаёт состояние
    __hook.add("ClientInitialized", "__chip_sync", function(ply) __sync(ply) end)

    local __gotInput = false
    __hook.add("input", "__chip_switch", function(name, value)
        if name ~= "Active" then return end
        __gotInput = true
        if value ~= 0 then __start() else __stop() end
    end)

    -- Безопасное чтение входа: если Active не создан, ошибки не будет
    local __ok, __v = pcall(function() return wire.ports.Active end)
    if __ok and (__v or 0) ~= 0 then __start() end

    -- Страховка только для старта: если провод подключился уже после загрузки чипа,
    -- событие input могло не прийти (чип выключен, хотя на входе 1). Раз в секунду
    -- смотрим на вход; как только пришло первое настоящее событие input, опрос выключается.
    -- Выключает чип только событие input, опрос его никогда не останавливает.
    __timer.create("__chip_poll", 1, 0, function()
        if __gotInput then
            pcall(__timer.remove, "__chip_poll")
            return
        end
        local ok, v = pcall(function() return wire.ports.Active end)
        if ok and v ~= nil and v ~= 0 and not __on then __start() end
    end)
end

