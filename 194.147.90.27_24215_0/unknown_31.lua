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



--[[
  B      - стать пауком / вернуться
  MOUSE5 - паук: режим стен (идёшь сквозь стены, оставляя полупрозрачно-белый след);
           ворон: ЗАЛП ПЕРЬЕВ (механика из Sirufim, см. ниже)
  N      - стать вороном / вернуться
  SHIFT  - ускорение (удерживать): паук, ползание по стенам, режим стен и ворон
  MOUSE4 - ворон: покакать (капля летит вниз и оставляет белую кляксу на поверхности)
  R      - голос. Ворон каркает 2-3 раза подряд (звук + анимация: клюв раскрывается,
           голова запрокидывается, горло раздувается). Паук шипит (только звук).
  G      - ворон: сесть на плечо игроку (посмотри на него или подлети ближе).
           Ворон никому не мешает: без коллизии, а на экране хозяина плеча
           остаётся за спиной. Ещё раз G или CTRL - слететь с плеча.
  J      - метки игроков вкл / выкл (пока ты паук или ворон, см. ниже)

  Ворон в полёте теряет перья (они планируют вниз и лежат на земле). Когда ворон
  превращается во что-то другое (или погибает), из него вылетает стая мелких воронов,
  а из паука так же разбегаются мелкие паучки.

  Паук:  WASD + SPACE (прыжок). Упрись в стену - залезет сам и поползёт по ней
         (и по потолку). На стене WASD ведёт по поверхности, куда смотришь - туда и ползёшь.
         SPACE - спрыгнуть со стены, CTRL - отпустить стену.
  Ворон: WASD + SPACE (вверх) + CTRL (вниз). Остановился - плавно снижается и садится
         на землю как обычный ворон. Начал двигаться - взлетает.

  Камера всегда от третьего лица: за пауком, вороном и вороном на плече.
  Движение (полёт, стены) взято из прошлой версии: игрок сам и есть зверь,
  двигается настоящее тело. Звери собраны из кубических голограмм,
  настоящее тело невидимо. При запуске чип пишет в чат, какой способ движения доступен.

  Звуки голоса меняются в таблицах CAW_SNDS и HISS_SNDS. Громкость: VOICE_VOL (ворон) и
  HISS_VOL (паук), длина шипения - HISS_LEN.

  ЗАЛП ПЕРЬЕВ (ворон, MOUSE5) - механика из Sirufim. Крылья раскрываются, ворон каркает, и из крыльев (от кончика
  к кончику) вылетает веер чёрных перьев с холодным сине-фиолетовым шлейфом. Перья сходятся к точке прицела
  с небольшим разбросом, летят до первой стены или до первого игрока / NPC и там взрываются (game.blastDamage).
  САМОНАВЕДЕНИЕ: цель, ближайшая к прицелу (в конусе LOCK_ANGLE), захватывается, и перья на лету доворачивают
  к ней, даже если она движется. В месте попадания разлетаются тёмный дым и чёрные перья.
  Полёт считает сервер и 20 раз в секунду шлёт позиции всем игрокам, их клиенты рисуют перья.
  Все настройки (количество, скорость, урон, наведение, цвета) - в таблице FCFG в начале файла.
  Для урона нужно право чипа game.blastDamage: без него перья летят и взрываются, но никого не ранят.

  МЕТКИ ИГРОКОВ (как в Sirufim). Пока ты паук или ворон, над игроками в радиусе RADIUS висят метки (видны и сквозь
  стены): имя, здоровье и расстояние в метрах. Цель, ближайшая к прицелу, подсвечивается белым с уголками -
  именно её захватывают перья ворона при самонаведении. Рисуются на твоём HUD, другие игроки их не видят.
  Кнопка J включает / отключает метки. Метки над NPC по умолчанию выключены (MCFG.NPC = true включает).
  Настройки и цвета - в таблице MCFG в начале файла. Нужен Starfall HUD (чип включает его сам, как для камеры).
]]

local CUBE       = "models/holograms/cube.mdl"
local CUBE_UNIT  = 12    -- размер куба при scale=1. Если части выйдут не того размера - поменяй
-- Камера ВСЕГДА от третьего лица (за зверем, куда смотришь - туда и камера).
local CAM_DIST_SPIDER, CAM_DIST_RAVEN = 62, 90 -- расстояние камеры от зверя
local CAM_UP_SPIDER, CAM_UP_RAVEN = 12, 6      -- на сколько камера смотрит выше центра зверя

-- Залп перьев ворона (MOUSE5 в режиме ворона). Механика из Sirufim, цвета и эффекты - вороньи
local FCFG = {
    COUNT       = 9,     -- сколько перьев в залпе (от 1 до 12)
    WINDUP      = 0.12,  -- замах перед залпом (сек)
    CD          = 0.2,   -- пауза между залпами
    SPEED       = 3500,  -- скорость перьев (ед/сек)
    RANGE       = 10000,  -- дальность перьев
    SCATTER     = 110,   -- разброс перьев вокруг точки прицела (ед.): больше - шире веер
    HIT_R       = 45,    -- насколько близко к линии полёта пера должна быть цель, чтобы перо в неё попало
    BLAST       = true,  -- перья взрываются через game.blastDamage (нужно право game.blastDamage)
    BLAST_R     = 90,    -- радиус взрыва одного пера
    DMG         = 5,    -- урон одного пера (в центре взрыва)
    PLAYERS     = true,  -- перья бьют игроков
    NPC         = true,  -- перья бьют NPC
    HOMING      = true,  -- самонаведение на цель, ближайшую к прицелу
    LOCK_ANGLE  = 14,    -- в каком конусе вокруг прицела (градусы) цель захватывается
    TURN        = 8,     -- насколько резко перья доворачивают к цели (больше - круче; 0 - не доворачивают)
    CAW         = true,  -- ворон каркает при залпе
    BODY_COL    = Color(34, 34, 54, 255),     -- перо: угольно-чёрное с синевой
    TRAIL_COL   = Color(120, 140, 255, 120),  -- шлейф: холодное сине-фиолетовое свечение (alpha - яркость)
    SIZE        = Vector(26, 6, 1.1),         -- размер пера (длина, ширина, толщина)
    TRAIL_LEN   = 100,   -- максимальная длина шлейфа
    TRAIL_W     = 4,     -- толщина шлейфа
}

-- Метки игроков на HUD (видишь только ты, и сквозь стены): работают, пока ты паук или ворон. Кнопка J - вкл / выкл
local MCFG = {
    ON         = true,   -- метки включены при запуске
    RADIUS     = 5000,   -- в каком радиусе показывать метки
    PLAYERS    = true,   -- метки над игроками
    NPC        = false,  -- метки над NPC
    COL_PLAYER = Color(150, 170, 255, 235), -- обычная метка: холодный синий (цвет ворона)
    COL_NPC    = Color(190, 150, 255, 225), -- метка NPC
    COL_LOCK   = Color(255, 255, 255, 255), -- цель, ближайшая к прицелу (подсвечивается, с уголками)
}

------------------------------------------------------------------------------
-- Перья залпа на клиенте (у всех игроков): перо = тёмный клинок + светящийся шлейф. Полёт (с самонаведением)
-- считает сервер и 20 раз в секунду присылает позиции и направления перьев; клиент рисует их и плавно
-- досчитывает движение между пакетами. Нет пакетов дольше 0.4 с - перья скрываются.
------------------------------------------------------------------------------
local function fcInstall()
    local F = { pool = {}, ok = false, t = timer.curtime() }

    local function create()
        local n = math.max(1, math.min(12, math.floor(FCFG.COUNT)))
        for i = 1, n do
            local ok, rec = pcall(function()
                local body = hologram.create(Vector(0, 0, 0), Angle(0, 0, 0), CUBE, Vector(0.1, 0.1, 0.1))
                local glow = hologram.create(Vector(0, 0, 0), Angle(0, 0, 0), CUBE, Vector(0.1, 0.1, 0.1))
                if not (body and glow) then error("no hologram") end
                body:setColor(FCFG.BODY_COL)
                glow:setRenderMode(5)
                glow:setColor(Color(FCFG.TRAIL_COL.r, FCFG.TRAIL_COL.g, FCFG.TRAIL_COL.b, 0))
                pcall(body.suppressEngineLighting, body, true)
                pcall(glow.suppressEngineLighting, glow, true)
                body:setNoDraw(true)
                glow:setNoDraw(true)
                return { body = body, glow = glow, on = false }
            end)
            if not ok or not rec then break end
            F.pool[#F.pool + 1] = rec
        end
        F.ok = #F.pool > 0
    end

    local function hideF(f)
        f.on = false
        pcall(f.body.setNoDraw, f.body, true)
        pcall(f.glow.setNoDraw, f.glow, true)
    end

    -- пакет от сервера: сколько перьев ещё летит, и для каждого - номер, позиция, направление
    net.receive("sr_fea", function()
        local now = timer.curtime()
        local n = net.readUInt(5)
        local seen = {}
        for _ = 1, n do
            local i = net.readUInt(4) + 1
            local P, d = net.readVector(), net.readVector()
            local f = F.pool[i]
            if f then
                seen[i] = true
                f.p, f.d, f.t = P, d, now
                if not f.on then f.on, f.rp, f.sl = true, P, 0 end
            end
        end
        for i, f in ipairs(F.pool) do
            if f.on and not seen[i] then hideF(f) end                 -- пера в пакете нет - оно взорвалось
        end
    end)

    hook.add("think", "sr_fea_cl", function()
        if not F.ok then return end
        local now = timer.curtime()
        local dt = math.min(0.1, math.max(0, now - F.t))
        F.t = now
        for i, f in ipairs(F.pool) do
            if f.on then
                local age = now - f.t
                if age > 0.4 then
                    hideF(f)
                else
                    local ep = f.p + f.d * (FCFG.SPEED * math.min(0.15, age))   -- где перо должно быть сейчас
                    local from = f.rp
                    f.rp = f.rp + (ep - f.rp) * math.min(1, dt * 25)            -- плавно, без скачков между пакетами
                    f.sl = math.min(FCFG.TRAIL_LEN, f.sl + (f.rp - from):getLength())
                    local ang = f.d:getAngle()
                    f.body:setPos(f.rp)
                    f.body:setAngles(Angle(ang.p, ang.y, (now * 700 + i * 57) % 360))   -- перо крутится вокруг оси
                    f.body:setScale(FCFG.SIZE / CUBE_UNIT)
                    f.body:setNoDraw(false)
                    local sl = math.max(2, f.sl)                                         -- шлейф растёт от нуля до TRAIL_LEN
                    f.glow:setPos(f.rp - f.d * (sl * 0.5))
                    f.glow:setAngles(Angle(ang.p, ang.y, 0))
                    f.glow:setScale(Vector(sl, FCFG.TRAIL_W, FCFG.TRAIL_W) / CUBE_UNIT)
                    f.glow:setColor(FCFG.TRAIL_COL)
                    f.glow:setNoDraw(false)
                end
            end
        end
    end)

    timer.simple(1.6, create)
    return F
end

------------------------------------------------------------------------------
if SERVER then
------------------------------------------------------------------------------

local ME = owner()
local V, A, C = Vector, Angle, Color

function clamp(x, a, b) return math.max(a, math.min(b, x)) end
function lerp(a, b, t) return a + (b - a) * t end
function approach(cur, tgt, step)
    if cur < tgt then return math.min(tgt, cur + step) end
    return math.max(tgt, cur - step)
end
function angDiff(a, b) return ((b - a + 180) % 360) - 180 end
function approachAngle(cur, tgt, step) return cur + clamp(angDiff(cur, tgt), -step, step) end
function norm(v, fb)
    local l = v:getLength()
    if l > 0.0001 then return v / l end
    return fb or V(0, 0, 1)
end

-- настройки
SPIDER_SPEED, WALL_SPEED, RAVEN_SPEED, CLIMB_SPEED = 230, 150, 400, 190
SPRINT_SPIDER, SPRINT_WALL, SPRINT_RAVEN, SPRINT_CLIMB = 2.4, 2.6, 4, 2.2 -- во сколько раз быстрее при SHIFT
PERCH_RANGE = 450   -- на каком расстоянии ищется игрок для посадки на плечо
AUTO_LAND   = true  -- ворон сам снижается и садится, когда ты стоишь на месте
IDLE_TIME   = 0.6   -- сколько секунд без нажатий до посадки
LAND_SINK   = 0.22  -- скорость снижения при посадке (доля от скорости полёта)
LAND_SPEED  = 70    -- то же, но для способа "native" (единиц в секунду)
SIT_LIFT, SIT_PITCH = 5.9, -28 -- высота центра сидящего ворона над "полом" и наклон тела
STICK       = 6     -- на каком расстоянии паук ещё "чувствует" поверхность под лапами
SND_VOL, SND_LVL = 0.25, 48 -- громкость и дальность звуков (тихие)
CAW_SNDS    = { "npc/crow/alert3.wav" } -- карканье (R, ворон)
HISS_SNDS   = { "ambient/gas/steam2.wav" }                                              -- шипение (R, паук)
VOICE_VOL, VOICE_LVL = 3, 66 -- громкость и дальность карканья (громче остальных звуков)
HISS_VOL, HISS_LVL, HISS_LEN = 4, 50, 0.4 -- шипение паука: громкость, дальность и длительность (сек)
CAW_GAP     = 0.42  -- пауза между "кар-кар" (секунды)
GRAVITY, JUMP, STEP = 650, 230, 9
HULL_MIN, HULL_MAX = V(-6, -6, -5), V(6, 6, 5)
BODY_MIN, BODY_MAX = V(-16, -16, 0), V(16, 16, 72)
MASK_MOVE, MASK_BRUSH = 33636363, 16395 -- PLAYERSOLID, SOLID_BRUSHONLY
IN_JUMP, IN_DUCK, IN_FWD, IN_BACK, IN_LEFT, IN_RIGHT = 2, 4, 8, 16, 512, 1024
IN_SPEED = 131072 -- SHIFT
MT_WALK    = (MOVETYPE and MOVETYPE.WALK) or 2
MT_NOCLIP  = (MOVETYPE and MOVETYPE.NOCLIP) or 8
MT_NONE    = (MOVETYPE and MOVETYPE.COL_NONE) or 0
HOLE_W     = 16   -- ширина белого тоннеля
HOLE_LIFE  = 30   -- за сколько секунд тает след
HOLE_ALPHA = 110  -- прозрачность следа (0-255)
HOLE_MAX   = 0
SIDES = { 1, -1 }

MODE_HUMAN, MODE_SPIDER, MODE_RAVEN = 0, 1, 2
local mode, noclip, ready = MODE_HUMAN, false, false
local mover, canPos = "pawn", false -- mover: "native" | "carry" | "pawn" (определяется при запуске)
local origMT = MT_WALK
local pawn = { pos = V(0, 0, 0), vx = 0, vy = 0, vz = 0, yaw = 0, ground = false }
local lastT, wepT = timer.curtime(), 0
local wasIn, acc = false, 0
local surf = nil        -- паук на стене: { n = нормаль поверхности, h = куда смотрит }
local perch = nil       -- ворон на плече: { ply, side, from, t0, dur, dist, body }
local noAttach = 0      -- до этого времени паук не цепляется за стены
local lastJump = false
local vpos, vn, vh = V(0, 0, 0), V(0, 0, 1), V(1, 0, 0) -- сглаженные позиция/ориентация паука
local sitK, idleT, flapPh, bank, gait = 0, 0, 0, 0, 0   -- ворон: поза (0 летит .. 1 сидит), махи, крен; паук: фаза шага
local animOK = true

------------------------------------------------------------------------------
-- Описание моделей
------------------------------------------------------------------------------
SC1, SC2, SC3 = C(20, 18, 24), C(36, 32, 42), C(70, 64, 80)
SBONE, SRED, SEYE = C(228, 222, 206), C(150, 18, 24), C(255, 40, 28)
BK1, BK2, BK3 = C(15, 15, 21), C(28, 30, 42), C(56, 62, 88)
BEAK, BEAK2, LEGC, REYE = C(36, 34, 36), C(70, 68, 70), C(62, 54, 50), C(205, 215, 240)
COL_NONE = C(0, 0, 0, 0)

PRE = { spider = "s_", raven = "v_" }
local defs = { spider = {}, raven = {} }
local function part(grp, n, p, x, y, z, sx, sy, sz, col, flag, pit, yaw, rol)
    local pre = PRE[grp]
    local list = defs[grp]
    list[#list + 1] = {
        n = pre .. n, p = p and (pre .. p) or nil,
        pos = V(x, y, z), s = V(sx, sy, sz), c = col, f = flag,
        ang = A(pit or 0, yaw or 0, rol or 0),
    }
end
local function SP(...) part("spider", ...) end
local function RV(...) part("raven", ...) end

-- ===== ПАУК (+X вперёд, начало координат на уровне лап) =====
SP("root", nil, 0, 0, 0, 1, 1, 1, COL_NONE, "h")
SP("ct",  "root", 3.6, 0, 5.8, 8.4, 7.2, 5.0, SC2)        -- головогрудь
SP("ctt", "root", 3.6, 0, 8.2, 6.6, 5.6, 1.2, SC3)        -- блик на панцире
SP("ped", "root", -1.1, 0, 6.0, 3.4, 3.8, 3.2, SC1)       -- перемычка
SP("abp", "root", -2.4, 0, 6.4, 1, 1, 1, COL_NONE, "h")       -- сустав брюшка (качается)
SP("abd", "abp", -5.8, 0, 0.6, 12.4, 9.6, 8.6, SC1)       -- брюшко
SP("mk1", "abp", -5.4, 0, 5.1, 5.6, 3.0, 0.6, SBONE)      -- костяной узор
SP("mk2", "abp", -9.0, 0, 4.7, 3.0, 1.9, 0.6, SRED)
SP("spn", "abp", -12.6, 0, -0.2, 2.6, 2.6, 2.2, SC2)      -- паутинные бородавки
for _, s in ipairs(SIDES) do
    local k = (s == 1) and "L" or "R"
    SP("fg" .. k, "root", 7.9, s * 1.3, 4.3, 1.7, 1.5, 3.4, SC3)           -- хелицеры
    SP("ft" .. k, "root", 8.3, s * 1.3, 2.3, 0.9, 0.8, 2.0, SBONE)         -- клыки
    SP("pd" .. k, "root", 8.2, s * 2.9, 5.2, 3.8, 1.2, 1.2, SC3, nil, 0, -s * 10) -- педипальпы
    SP("e1" .. k, "root", 7.9, s * 1.5, 7.3, 1.3, 1.5, 1.6, SEYE, "g")     -- глаза
    SP("e2" .. k, "root", 7.5, s * 2.8, 7.7, 1.1, 1.1, 1.1, SEYE, "g")
    SP("e3" .. k, "root", 5.9, s * 1.9, 8.6, 1.0, 1.0, 1.0, SEYE, "g")
end

-- 8 ног: сустав у тела + три сегмента (вверх, наружу-вниз, вниз к земле)
LEG_X   = { 5.4, 3.2, 1.0, -1.2 }
LEG_FAN = { 52, 18, -16, -50 }  -- куда смотрит нога (+ вперёд)
LEG_SEG = { { 7.0, 45, 1.6, SC2 }, { 7.0, -35, 1.4, SC1 }, { 7.2, -78, 1.0, SC3 } } -- длина, угол (вверх +), толщина, цвет
for i = 1, 4 do
    for _, s in ipairs(SIDES) do
        local k = (s == 1) and "L" or "R"
        local pv = "l" .. i .. k
        SP(pv, "root", LEG_X[i], s * 3.0, 6.2, 1, 1, 1, COL_NONE, "h", 0, -s * LEG_FAN[i], 0)
        local cy, cz = 0, 0
        for j, sg in ipairs(LEG_SEG) do
            local len, a, th, col = sg[1], sg[2], sg[3], sg[4]
            local ar = math.rad(a)
            SP(pv .. "_" .. j, pv, 0, s * (cy + math.cos(ar) * len / 2), cz + math.sin(ar) * len / 2,
                th, len, th, col, nil, 0, 0, s * a)
            cy = cy + math.cos(ar) * len
            cz = cz + math.sin(ar) * len
        end
    end
end

-- ===== ВОРОН (начало координат - центр тела, +X вперёд) =====
RV("root", nil, 0, 0, 0, 1, 1, 1, COL_NONE, "h")
RV("bp",    "root", 0, 0, 0, 1, 1, 1, COL_NONE, "h")          -- сустав тела (наклон при сидении)
RV("body",  "bp", 0, 0, 0, 13, 8.2, 8.4, BK1)
RV("chest", "bp", 4.6, 0, 0.5, 6.4, 8.8, 8.0, BK2)
RV("rump",  "bp", -6.2, 0, 0.3, 6.2, 6.4, 6.0, BK1)
RV("mant",  "bp", -0.4, 0, 4.1, 10.5, 6.6, 0.9, BK3)       -- блеск на спине
RV("np",    "bp", 7.6, 0, 2.2, 1, 1, 1, COL_NONE, "h")         -- шея
RV("neck",  "np", 1.0, 0, 1.2, 4.6, 5.0, 5.6, BK2)
RV("ruff",  "np", 2.2, 0, -1.4, 3.6, 4.4, 3.4, BK1)        -- взъерошенное горло
RV("hp",    "np", 3.0, 0, 3.2, 1, 1, 1, COL_NONE, "h")         -- голова
RV("skull", "hp", 1.4, 0, 0.3, 6.4, 5.8, 5.6, BK1)
RV("crown", "hp", 0.2, 0, 3.0, 3.4, 3.8, 1.3, BK2)
RV("bkU",   "hp", 5.9, 0, -0.4, 6.6, 2.6, 2.4, BEAK)        -- мощный клюв
RV("bkT",   "hp", 9.1, 0, -1.0, 1.8, 2.0, 1.5, BEAK2, nil, 20) -- загнутый кончик
RV("bj",    "hp", 3.4, 0, -1.9, 1, 1, 1, COL_NONE, "h")
RV("jaw",   "bj", 2.6, 0, -0.1, 5.8, 2.2, 1.1, BEAK)
RV("tp",    "bp", -9.0, 0, 0.2, 1, 1, 1, COL_NONE, "h")         -- хвост
RV("tl0",   "tp", -5.6, 0, -0.4, 11.5, 3.8, 0.8, BK1)
RV("tlL",   "tp", -5.2, 2.3, -0.5, 10.5, 2.4, 0.7, BK2, nil, 0, -7)
RV("tlR",   "tp", -5.2, -2.3, -0.5, 10.5, 2.4, 0.7, BK2, nil, 0, 7)

PRIM = { { 0.2, 10.6, 5.8, -9 }, { -1.2, 10.8, 6.2, -3 }, { -2.6, 10.4, 5.8, 4 }, { -3.9, 9.8, 5.0, 10 } }
for _, s in ipairs(SIDES) do
    local k = (s == 1) and "L" or "R"
    RV("eye" .. k, "hp", 2.8, s * 2.95, 1.3, 1.5, 1.2, 1.5, REYE, "g")
    RV("brw" .. k, "hp", 2.9, s * 2.8, 2.5, 3.0, 1.6, 0.8, BK1, nil, 0, 0, s * 14)
    -- крыло: плечо (машет) -> локоть -> кисть и маховые перья
    RV("w" .. k,   "bp", 1.8, s * 4.9, 2.2, 1, 1, 1, COL_NONE, "h")
    RV("arm" .. k, "w" .. k, -0.5, s * 3.3, 0, 7.0, 6.8, 1.0, BK1)
    RV("cov" .. k, "w" .. k, -0.3, s * 3.4, 0.55, 5.2, 5.4, 0.5, BK3)
    RV("we" .. k,  "w" .. k, -0.8, s * 6.4, 0, 1, 1, 1, COL_NONE, "h", 0, s * 14)
    RV("hd" .. k,  "we" .. k, -1.2, s * 3.9, 0, 6.2, 7.8, 0.7, BK1)
    for i, f in ipairs(PRIM) do
        RV("pf" .. i .. k, "we" .. k, f[1], s * f[2], 0, 2.2, f[3], 0.35, (i % 2 == 0) and BK2 or BK1, nil, 0, s * f[4], 0)
    end
    -- лапы: сустав -> перья бедра -> цевка -> стопа
    RV("lg" .. k, "bp", -1.0, s * 2.5, -3.6, 1, 1, 1, COL_NONE, "h")
    RV("th" .. k, "lg" .. k, 0.3, 0, -0.9, 3.4, 3.0, 3.2, BK1)
    RV("sh" .. k, "lg" .. k, 0.2, 0, -4.4, 1.0, 1.0, 4.4, LEGC)
    RV("ft" .. k, "lg" .. k, 1.4, 0, -6.9, 4.2, 2.6, 0.7, LEGC)
end

------------------------------------------------------------------------------
-- Сборка голограмм (постепенно, чтобы не упереться в лимиты)
------------------------------------------------------------------------------
ORG = chip():getPos() + V(0, 0, 40)
local parts, groups = {}, { spider = {}, raven = {} }
local queue, qi = {}, 1
for _, g in ipairs({ "spider", "raven" }) do
    for _, d in ipairs(defs[g]) do queue[#queue + 1] = { d, g } end
end

local function buildPart(d, g)
    local h = hologram.create(ORG, A(0, 0, 0), CUBE, d.s / CUBE_UNIT)
    parts[d.n] = h
    local gl = groups[g]
    gl[#gl + 1] = h
    h:setColor(d.c)
    if d.f == "h" then h:setRenderMode(4) end -- невидимые "суставы"
    if d.f == "g" then pcall(h.suppressEngineLighting, h, true) end -- светящиеся глаза
    if d.p then
        h:setParent(parts[d.p])
        h:setLocalPos(d.pos)
        h:setLocalAngles(d.ang)
    end
end

local function showGroup(g, vis)
    for _, h in ipairs(groups[g]) do pcall(h.setNoDraw, h, not vis) end
end

------------------------------------------------------------------------------
-- Сеть
------------------------------------------------------------------------------
local function sendState()
    net.start("sr_state")
    net.writeUInt(mode, 2)
    net.writeBool(noclip)
    net.writeBool(mover == "pawn")  -- виртуальная камера за зверем
    net.writeBool(surf ~= nil)      -- паук на стене: камера от третьего лица
    net.writeBool(perch ~= nil)     -- ворон на плече: камера у ворона
    net.send(ME)
end

local function sendRoots()
    if not ready then return end
    net.start("sr_roots")
    net.writeEntity(parts.s_root)
    net.writeEntity(parts.v_root)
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
-- Физика (нужна, если игрока двигает сам скрипт)
------------------------------------------------------------------------------
local function inSolid(p, mask)
    return trace.hull(p, p, HULL_MIN, HULL_MAX, ME, mask).StartSolid
end

local function moveAxis(p, d)
    if d.x == 0 and d.y == 0 and d.z == 0 then return p, false end
    local tr = trace.hull(p, p + d, HULL_MIN, HULL_MAX, ME, MASK_MOVE)
    if tr.StartSolid then return p + d, false end -- застряли - не держим
    return tr.HitPos, tr.Hit
end

local function checkGround(p)
    local tr = trace.hull(p, p - V(0, 0, 2), HULL_MIN, HULL_MAX, ME, MASK_MOVE)
    return tr.Hit and not tr.StartSolid and tr.HitNormal.z > 0.6
end

local function moveH(p, d)
    local np, hit = moveAxis(p, d)
    if hit and pawn.ground then -- ступеньки
        local up = moveAxis(p, V(0, 0, STEP))
        local np2 = moveAxis(up, d)
        if (np2 - up):getLength() > (np - p):getLength() + 0.2 then
            return (moveAxis(np2, V(0, 0, -STEP)))
        end
    end
    return np
end

-- паук по земле (mult - множитель скорости, SHIFT)
local function simGround(dt, w, jump, mult)
    local k = math.min(1, dt * 10)
    local sp = SPIDER_SPEED * mult
    pawn.vx = lerp(pawn.vx, w.x * sp, k)
    pawn.vy = lerp(pawn.vy, w.y * sp, k)
    pawn.ground = checkGround(pawn.pos)
    if pawn.ground then
        if pawn.vz < 0 then pawn.vz = 0 end
        if jump then pawn.vz = JUMP end
    else
        pawn.vz = pawn.vz - GRAVITY * dt
    end
    local p = pawn.pos
    p = moveH(p, V(pawn.vx * dt, 0, 0))
    p = moveH(p, V(0, pawn.vy * dt, 0))
    local np, hit = moveAxis(p, V(0, 0, pawn.vz * dt))
    if hit then pawn.vz = 0 end
    p = np
    if pawn.ground and pawn.vz <= 0 then p = (moveAxis(p, V(0, 0, -STEP))) end
    pawn.pos = p
end

-- свободное движение без столкновений (режим стен)
local function simFree(dt, w, speed, rate)
    local k = math.min(1, dt * rate)
    pawn.vx = lerp(pawn.vx, w.x * speed, k)
    pawn.vy = lerp(pawn.vy, w.y * speed, k)
    pawn.vz = lerp(pawn.vz, w.z * speed, k)
    pawn.pos = pawn.pos + V(pawn.vx, pawn.vy, pawn.vz) * dt
end

-- полёт ворона (со столкновениями)
local function simFly(dt, w, mult)
    local k = math.min(1, dt * (mult > 1 and 8 or 5)) -- со спринтом разгоняется быстрее
    local sp = RAVEN_SPEED * mult
    pawn.vx = lerp(pawn.vx, w.x * sp, k)
    pawn.vy = lerp(pawn.vy, w.y * sp, k)
    pawn.vz = lerp(pawn.vz, w.z * sp, k)
    local p, hit = pawn.pos, false
    p, hit = moveAxis(p, V(pawn.vx * dt, 0, 0)); if hit then pawn.vx = 0 end
    p, hit = moveAxis(p, V(0, pawn.vy * dt, 0)); if hit then pawn.vy = 0 end
    p, hit = moveAxis(p, V(0, 0, pawn.vz * dt)); if hit then pawn.vz = 0 end
    pawn.pos = p
end

-- перенос настоящего тела за виртуальной позицией (способ "carry" и ползание по стене)
local function carryBody()
    pcall(function() ME:setPos(pawn.pos - V(0, 0, 5)) end)
    pcall(function() ME:setVelocity(-ME:getVelocity()) end)
end

------------------------------------------------------------------------------
-- Эффекты превращения и тихие звуки
------------------------------------------------------------------------------
SPHERE = "models/holograms/hq_sphere.mdl"
FX_N = 12 -- сколько голограмм уходит под эффекты (1 вспышка + клубы дыма)
local fx = {}
local fxT = timer.curtime()
-- цвета дыма и вспышки и звук - по тому, во что превращаешься
FX_KIND = {
    spider = { smoke = C(74, 66, 92),  flash = C(235, 235, 255), snd = "npc/headcrab/alert1.wav", pitch = 150 },
    raven  = { smoke = C(28, 30, 48),  flash = C(150, 170, 255), snd = "npc/crow/alert2.wav", pitch = 100 },
    human  = { smoke = C(190, 205, 222), flash = C(255, 255, 255), snd = "physics/flesh/flesh_squishy_impact_hard4.wav", pitch = 105 },
}

local function snd(path, pitch, vol)
    pcall(function() ME:emitSound(path, SND_LVL, pitch or 100, vol or SND_VOL) end)
end

local function buildFx()
    local ok, h = pcall(hologram.create, ORG, A(0, 0, 0), SPHERE, V(0.1, 0.1, 0.1))
    if not ok or not h then
        h = hologram.create(ORG, A(0, 0, 0), CUBE, V(0.1, 0.1, 0.1)) -- запасной вариант: куб
    end
    h:setRenderMode(4)
    h:setColor(C(255, 255, 255, 0))
    pcall(h.suppressEngineLighting, h, true)
    pcall(h.setNoDraw, h, true)
    fx[#fx + 1] = { h = h, life = 0, max = 1 }
end

-- центр эффекта для режима m (куда превращаешься)
local function fxCenter(m)
    local up = (m == MODE_SPIDER) and 8 or ((m == MODE_RAVEN) and 0 or 30)
    if mover == "native" then
        return ME:getPos() + V(0, 0, up + ((m == MODE_RAVEN) and 36 or 0))
    end
    return pawn.pos + V(0, 0, up)
end

-- вспышка + клубы дыма разлетаются и тают
local function burst(pos, kind)
    local k = FX_KIND[kind]
    if not k then return end
    snd(k.snd, k.pitch)
    snd("ambient/energy/whiteflash.wav", 160, SND_VOL * 0.5)
    for i, f in ipairs(fx) do
        if i == 1 then -- вспышка
            f.max, f.s0, f.s1, f.a0, f.col = 0.28, 3, 20, 190, k.flash
            f.p, f.v = pos, V(0, 0, 0)
        else -- клуб дыма
            local x, y, z = math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 0.9 + 0.1
            local l = math.sqrt(x * x + y * y + z * z)
            f.max, f.s0, f.s1, f.a0, f.col = 0.55 + math.random() * 0.45, 2, 9 + math.random() * 8, 170, k.smoke
            f.p = pos + V(x, y, z) / l * 3
            f.v = V(x, y, z) / l * (40 + math.random() * 70)
        end
        f.life = 0.0001
        pcall(f.h.setNoDraw, f.h, false)
    end
end

local function fxUpdate()
    local now = timer.curtime()
    local dt = clamp(now - fxT, 0, 0.1)
    fxT = now
    for _, f in ipairs(fx) do
        if f.life > 0 then
            f.life = f.life + dt
            local u = f.life / f.max
            if u >= 1 then
                f.life = 0
                pcall(f.h.setNoDraw, f.h, true)
            else
                f.v = f.v * (1 - math.min(1, 3 * dt))
                f.p = f.p + f.v * dt
                local s = lerp(f.s0, f.s1, math.sqrt(u)) / CUBE_UNIT
                f.h:setPos(f.p)
                f.h:setScale(V(s, s, s))
                f.h:setColor(C(f.col.r, f.col.g, f.col.b, math.floor(f.a0 * (1 - u) * (1 - u))))
            end
        end
    end
end

------------------------------------------------------------------------------
-- Способ движения
------------------------------------------------------------------------------
local function detectMover()
    local mt = MT_WALK
    pcall(function() mt = ME:getMoveType() end)
    canPos = pcall(function() ME:setPos(ME:getPos()) end)
    if pcall(function() ME:setMoveType(mt) end) then return "native" end
    if canPos then return "carry" end
    return "pawn"
end

-- "native": движок сам двигает игрока (noclip = полёт и стены)
local function applyMoveType(restore)
    if mover ~= "native" then return end
    local want
    if restore then
        want = origMT
    elseif perch or surf then
        want = MT_NONE -- на плече и на стене тело держит скрипт
    else
        want = (mode == MODE_RAVEN or noclip) and MT_NOCLIP or MT_WALK
    end
    pcall(function() ME:setMoveType(want) end)
end

-- true, если позицию считает скрипт (иначе игрок двигается сам)
local function simDriven()
    if mover == "pawn" then return true end
    if mode == MODE_SPIDER then
        if surf then return true end
        if mover == "native" then return false end
        return noclip
    end
    return mover ~= "native"
end

-- ищем свободное место для настоящего тела игрока (рядом со стеной, в полу и т.п.)
LIFTS = { 0, 12, 24, 36, 48, 64, -12, -24 }
RING = {}
for _, r in ipairs({ 0, 10, 20, 32 }) do
    if r == 0 then
        RING[#RING + 1] = V(0, 0, 0)
    else
        for a = 0, 315, 45 do
            RING[#RING + 1] = V(math.cos(math.rad(a)) * r, math.sin(math.rad(a)) * r, 0)
        end
    end
end

local function placeBodyFree(p)
    if not canPos then return end
    for _, lift in ipairs(LIFTS) do
        for _, c in ipairs(RING) do
            local q = p + c + V(0, 0, lift)
            if not trace.hull(q, q, BODY_MIN, BODY_MAX, ME, MASK_MOVE).StartSolid then
                pcall(function() ME:setPos(q) end)
                return
            end
        end
    end
end

local function returnBody(old)
    local off = (mover == "native" and old == MODE_RAVEN) and 36 or 5
    placeBodyFree(pawn.pos - V(0, 0, off))
end

------------------------------------------------------------------------------
-- Ползание паука по стенам и потолку
------------------------------------------------------------------------------
local function isLiving(e)
    local r = false
    pcall(function() r = e and e:isValid() and (e:isPlayer() or e:isNPC()) end)
    return r
end

local function attach(n, h, hitPos)
    surf = { n = n, h = h }
    if hitPos then pawn.pos = hitPos end
    pawn.vx, pawn.vy, pawn.vz = 0, 0, 0
    applyMoveType()
    sendState()
    snd("physics/body/body_medium_impact_soft1.wav", 150)
end

-- vel - с какой скоростью паук отрывается от поверхности; keepBody - не трогать настоящее тело
local function detachSurf(vel, keepBody)
    if not surf then return end
    surf = nil
    applyMoveType()
    if mover ~= "pawn" and not keepBody then
        placeBodyFree(pawn.pos - V(0, 0, 5))
        if vel then pcall(function() ME:setVelocity(vel - ME:getVelocity()) end) end
    end
    if vel then
        pawn.vx, pawn.vy, pawn.vz = vel.x, vel.y, vel.z
    else
        pawn.vx, pawn.vy, pawn.vz = 0, 0, 0
    end
    sendState()
end

-- dir - куда хочет идти паук (горизонтально), dist - как далеко искать стену
local function tryAttach(now, dir, dist)
    if surf or noclip or now < noAttach then return false end
    if mover == "native" and not canPos then return false end
    local l = dir:getLength()
    if l < 0.3 then return false end
    dir = dir / l
    local p = pawn.pos
    local tr = trace.hull(p, p + dir * dist, HULL_MIN, HULL_MAX, ME, MASK_MOVE)
    if not tr.Hit or tr.StartSolid then return false end
    local nrm = tr.HitNormal
    if math.abs(nrm.z) > 0.6 or nrm:dot(dir) > -0.35 then return false end
    if isLiving(tr.Entity) then return false end
    -- препятствие должно быть выше ступеньки, иначе паук просто перешагнёт
    local hp = p + V(0, 0, 16)
    local hi = trace.line(hp, hp + dir * (dist + 8), ME, MASK_MOVE)
    if not hi.Hit then return false end
    attach(nrm, norm(V(0, 0, 1) - nrm * nrm.z, V(0, 0, 1)), tr.HitPos)
    return true
end

-- движение по поверхности. Поверхность = surf.n (нормаль), вперёд берётся по взгляду
local function simSurf(now, dt, ea, fwd, side, jumpPressed, duck, mult)
    local n, H = surf.n, surf.h
    local f = ea:getForward()
    local fp = f - n * f:dot(n)
    local fl = fp:getLength()
    local F
    if fl > 0.4 then
        F = fp / fl
    else
        -- смотришь почти в саму стену: держим прежний курс, чтобы не дёргало
        F = norm(fp + H * ((0.4 - fl) * 2.5), H)
    end
    local Rt = F:cross(n)
    local w = F * fwd + Rt * side
    local wl = w:getLength()
    if wl > 1 then w = w / wl; wl = 1 end
    local sp = CLIMB_SPEED * mult
    local v = V(pawn.vx, pawn.vy, pawn.vz)

    if jumpPressed then -- спрыгнуть
        noAttach = now + 0.35
        detachSurf(n * (JUMP * 1.15) + w * (sp * 0.6) + V(0, 0, 40))
        return
    end
    if duck then -- отпустить стену
        noAttach = now + 0.6
        detachSurf(n * 60)
        return
    end

    v = v + (w * sp - v) * math.min(1, dt * 10)
    v = v - n * v:dot(n)
    if wl > 0.1 then surf.h = norm(w - n * w:dot(n), H) end

    local p = pawn.pos
    local d = v * dt
    if d:getLength() > 0.001 then
        local tr = trace.hull(p, p + d, HULL_MIN, HULL_MAX, ME, MASK_MOVE)
        if tr.StartSolid then
            p = p + d
        else
            p = tr.HitPos
            if tr.Hit and tr.HitNormal:dot(n) < 0.95 then
                -- внутренний угол (пол-стена, стена-потолок): переходим на новую поверхность
                local n2 = tr.HitNormal
                local dir = norm(d, H)
                local nh
                if dir:dot(n2) < -0.3 then nh = n - n2 * n:dot(n2) else nh = H - n2 * H:dot(n2) end
                surf.n, surf.h = n2, norm(nh, H)
                n = n2
                v = v - n2 * v:dot(n2)
            end
        end
    end

    -- прижимаемся к поверхности
    local st = trace.hull(p, p - n * STICK, HULL_MIN, HULL_MAX, ME, MASK_MOVE)
    if st.StartSolid then
        -- застряли в чём-то: оставляем как есть
    elseif st.Hit then
        p = st.HitPos
        local n3 = st.HitNormal
        if n3:dot(n) > 0.7 then surf.n = n3; n = n3 end -- плавный изгиб/пандус
    else
        -- поверхность кончилась: пробуем завернуть за внешний угол
        local done = false
        if v:getLength() > 8 then
            local hd = norm(v, surf.h)
            local q = p - n * (HULL_MAX.z + 5)
            local wt = trace.line(q, q - hd * 14, ME, MASK_MOVE)
            if wt.Hit and not wt.StartSolid and wt.HitNormal:dot(hd) > 0.5 then
                local n2 = wt.HitNormal
                local back = n * -1
                local nh = back - n2 * back:dot(n2)
                p = wt.HitPos + n2 * HULL_MAX.x
                surf.n, surf.h = n2, norm(nh, hd * -1)
                n = n2
                v = surf.h * v:getLength()
                done = true
            end
        end
        if not done then -- опоры нет: падаем
            pawn.pos = p
            detachSurf(V(v.x, v.y, v.z))
            return
        end
    end

    pawn.pos = p
    pawn.vx, pawn.vy, pawn.vz = v.x, v.y, v.z
    if surf and surf.n.z > 0.92 then -- спустились на пол: дальше обычная ходьба
        noAttach = now + 0.5
        detachSurf(V(v.x, v.y, 0))
    end
end

------------------------------------------------------------------------------
-- Прозрачно-белый след в стенах (режим стен)
------------------------------------------------------------------------------
local holes, holeIdx, fadeT = {}, 0, 0

local function placeHole(pos, ang, size)
    local now = timer.curtime()
    local rec
    if #holes < HOLE_MAX and hologram.canSpawn() then
        local h = hologram.create(pos, ang, CUBE, size / CUBE_UNIT)
        h:setRenderMode(4) -- прозрачность
        pcall(h.suppressEngineLighting, h, true)
        rec = { h = h }
        holes[#holes + 1] = rec
    else
        if #holes == 0 then return end
        holeIdx = holeIdx % #holes + 1 -- самый старый след перезаписывается
        rec = holes[holeIdx]
        rec.h:setPos(pos)
        rec.h:setAngles(ang)
        rec.h:setScale(size / CUBE_UNIT)
        pcall(rec.h.setNoDraw, rec.h, false)
    end
    rec.born = now
    rec.h:setColor(C(255, 255, 255, HOLE_ALPHA))
end

-- след постепенно тает
local function holesFade(now)
    if now < fadeT then return end
    fadeT = now + 0.25
    for _, r in ipairs(holes) do
        if r.born then
            local u = (now - r.born) / HOLE_LIFE
            if u >= 1 then
                pcall(r.h.setNoDraw, r.h, true)
                r.born = nil
            else
                r.h:setColor(C(255, 255, 255, math.floor(HOLE_ALPHA * (1 - u))))
            end
        end
    end
end

local function holeLogic(prev, active)
    if not active and not wasIn then return end
    local inside = inSolid(pawn.pos, MASK_BRUSH)
    local d = pawn.pos - prev
    local dl = d:getLength()
    if dl > 0.05 then
        local dir = d / dl
        if inside and not wasIn then -- вход в стену
            local tr = trace.line(prev, prev + dir * 30, ME, MASK_BRUSH)
            if tr.Hit then
                placeHole(tr.HitPos + tr.HitNormal * 0.6, tr.HitNormal:getAngle(), V(1.2, HOLE_W + 6, HOLE_W + 6))
            end
            acc = 0
        elseif wasIn and not inside then -- выход из стены
            local tr = trace.line(pawn.pos, pawn.pos - dir * 30, ME, MASK_BRUSH)
            if tr.Hit then
                placeHole(tr.HitPos + tr.HitNormal * 0.6, tr.HitNormal:getAngle(), V(1.2, HOLE_W + 6, HOLE_W + 6))
            end
        end
        if inside then -- тоннель
            acc = acc + dl
            if acc >= 9 then
                acc = 0
                placeHole(pawn.pos, dir:getAngle(), V(13, HOLE_W, HOLE_W))
            end
        end
    end
    wasIn = inside
end

------------------------------------------------------------------------------
-- Ворон на плече (клавиша G)
------------------------------------------------------------------------------
-- куда ворон ставит лапы: на плечо игрока (по глазам и повороту головы хозяина плеча)
local function shoulderPos(p, side)
    local ya = A(0, p:getEyeAngles().y, 0)
    return p:getEyePos() + ya:getRight() * (side * 13) + ya:getForward() * -8 + V(0, 0, -10)
end

-- ищем игрока: в приоритете тот, на кого смотришь, близких берём и без прицела
local function findPerchTarget()
    local list = {}
    local ok = pcall(function() list = find.allPlayers() end)
    if not ok or type(list) ~= "table" then return nil end
    local from = pawn.pos
    local aim = ME:getEyeAngles():getForward()
    local best, bestScore
    for _, p in ipairs(list) do
        local good = false
        pcall(function() good = (p ~= ME) and p:isValid() and p:isAlive() end)
        if good then
            local d = p:getPos() + V(0, 0, 50) - from
            local dist = d:getLength()
            if dist > 1 and dist <= PERCH_RANGE then
                local ca = d:dot(aim) / dist
                if ca > 0.6 or dist < 150 then
                    local score = dist * (2.2 - ca)
                    if not bestScore or score < bestScore then best, bestScore = p, score end
                end
            end
        end
    end
    return best
end

-- takeoff: true - слететь с плеча (взлёт), false - просто сбросить состояние (смена режима)
local function releasePerch(takeoff)
    if not perch then return end
    local hp = pawn.pos
    perch = nil
    pawn.vx, pawn.vy, pawn.vz = 0, 0, takeoff and 120 or 0
    applyMoveType()
    if takeoff then
        if mover == "native" and canPos then
            -- настоящее тело оставалось на месте, возвращаем его к ворону
            pcall(function() ME:setPos(hp - V(0, 0, 36)) end)
            pcall(function() ME:setVelocity(V(0, 0, 120) - ME:getVelocity()) end)
        end
        snd("ambient/wind/wind_snippet2.wav", 150, SND_VOL * 0.7)
    end
    sendState()
end

local function tryPerch()
    if mode ~= MODE_RAVEN then return end
    if perch then releasePerch(true) return end
    local host = findPerchTarget()
    if not host then
        print("[Паук/Ворон] Рядом нет игрока: посмотри на него или подлети ближе (до " .. PERCH_RANGE .. " ед.) и нажми G")
        return
    end
    local from = pawn.pos
    local ya = A(0, host:getEyeAngles().y, 0)
    local side = ((from - host:getPos()):dot(ya:getRight()) >= 0) and 1 or -1 -- садимся на ближнее плечо
    local dist = (shoulderPos(host, side) - from):getLength()
    perch = {
        ply = host, side = side, from = from, t0 = timer.curtime(),
        dur = clamp(dist / 520, 0.35, 1.2), dist = dist,
    }
    -- настоящее тело оставляем там, где было: оно не должно толкать хозяина плеча
    if mover == "carry" then perch.body = ME:getPos() end
    pawn.vx, pawn.vy, pawn.vz = 0, 0, 0
    idleT = 0
    applyMoveType()
    snd("ambient/wind/wind_snippet2.wav", 170, SND_VOL * 0.6)
    sendState()
    print("[Паук/Ворон] Летишь на плечо к " .. host:getName() .. ". G или CTRL - слететь")
end

------------------------------------------------------------------------------
-- Ворон какает (MOUSE4)
------------------------------------------------------------------------------
POOP_DROPS, POOP_SPLATS = 3, 10 -- сколько капель может лететь сразу / сколько клякс держится в мире
POOP_LIFE = 40                  -- через сколько секунд клякса исчезает
POOP_COL = C(238, 238, 228)
local drops, splats, splatIdx = {}, {}, 0
local poopT, poopLast = -10, timer.curtime() -- poopT: когда какнули в последний раз (для движения хвоста)

local function buildDrop()
    local sz = V(2.2, 2.2, 2.2) / CUBE_UNIT
    local ok, h = pcall(hologram.create, ORG, A(0, 0, 0), SPHERE, sz)
    if not ok or not h then h = hologram.create(ORG, A(0, 0, 0), CUBE, sz) end -- запасной вариант: куб
    h:setColor(POOP_COL)
    pcall(h.setNoDraw, h, true)
    drops[#drops + 1] = { h = h, on = false }
end

local function buildSplat()
    local h = hologram.create(ORG, A(0, 0, 0), CUBE, V(0.4, 6, 6) / CUBE_UNIT)
    h:setColor(POOP_COL)
    pcall(h.setNoDraw, h, true)
    splats[#splats + 1] = { h = h }
end

-- капля долетела: ставим плоскую кляксу на поверхность
local function makeSplat(tr, now)
    local pos, nrm = tr.HitPos, tr.HitNormal
    if isLiving(tr.Entity) then -- на игроках и NPC следа нет (они двигаются), только звук
        snd("physics/flesh/flesh_squishy_impact_hard4.wav", 175, SND_VOL * 0.8)
        return
    end
    if #splats == 0 then return end
    splatIdx = splatIdx % #splats + 1 -- самая старая клякса перезаписывается
    local s = splats[splatIdx]
    local a = nrm:getAngle()
    local size = 5.5 + math.random() * 3.5
    s.h:setPos(pos + nrm * 0.3)
    s.h:setAngles(A(a.p, a.y, math.random() * 360))
    s.h:setScale(V(0.4, size * (0.75 + math.random() * 0.5), size) / CUBE_UNIT)
    pcall(s.h.setNoDraw, s.h, false)
    s.born = now
    pcall(function() s.h:emitSound("physics/flesh/flesh_squishy_impact_hard4.wav", SND_LVL + 6, 175, SND_VOL * 2) end)
end

local function doPoop()
    if mode ~= MODE_RAVEN then return end
    local now = timer.curtime()
    if now - poopT < 0.3 then return end
    local d
    for _, x in ipairs(drops) do
        if not x.on then d = x; break end
    end
    if not d then return end
    poopT = now
    -- откуда: из-под хвоста (в полёте чуть выше, сидя ниже)
    local p = pawn.pos + V(0, 0, -3)
    pcall(function()
        p = parts.v_root:localToWorld(V(lerp(-10, -8.5, sitK), 0, lerp(-1.5, -4.8, sitK)))
    end)
    d.on, d.p, d.born = true, p, now
    d.v = V(pawn.vx, pawn.vy, pawn.vz) * 0.6 + V(0, 0, -20) -- летит дальше по инерции ворона
    d.h:setPos(p)
    pcall(d.h.setNoDraw, d.h, false)
end

local function poopUpdate()
    local now = timer.curtime()
    local dt = clamp(now - poopLast, 0, 0.1)
    poopLast = now
    for _, d in ipairs(drops) do
        if d.on then
            d.v = d.v - V(0, 0, GRAVITY * dt)
            local np = d.p + d.v * dt
            local tr = trace.line(d.p, np, ME, MASK_MOVE)
            if tr.Hit then
                d.on = false
                pcall(d.h.setNoDraw, d.h, true)
                makeSplat(tr, now)
            elseif now - d.born > 6 then
                d.on = false
                pcall(d.h.setNoDraw, d.h, true)
            else
                d.p = np
                d.h:setPos(np)
            end
        end
    end
    for _, sp in ipairs(splats) do
        if sp.born and now - sp.born > POOP_LIFE then
            pcall(sp.h.setNoDraw, sp.h, true)
            sp.born = nil
        end
    end
end

------------------------------------------------------------------------------
-- Голос (клавиша R): ворон каркает (звук + анимация), паук шипит (только звук)
------------------------------------------------------------------------------
-- q - очередь звуков, cawT0/cawCnt - когда началось карканье и сколько раз каркнуть (для анимации),
-- hissT - когда шипели в последний раз, puff - насколько сейчас раздуто горло ворона
local voice = { q = {}, mode = 0, cawT0 = -10, cawCnt = 0, hissT = -10, puff = 0 }

-- голос звучит от настоящего тела игрока, а если оно осталось в стороне (виртуальный режим,
-- ворон на плече) - от самого зверя
local function voiceSnd(path, pitch, vol)
    local src = ME
    if mover == "pawn" or perch then
        src = (mode == MODE_SPIDER) and parts.s_root or parts.v_root
    end
    local ok = pcall(function() src:emitSound(path, VOICE_LVL, pitch, vol) end)
    if not ok and src ~= ME then pcall(function() ME:emitSound(path, VOICE_LVL, pitch, vol) end) end
end

-- поставить звук в очередь: через delay секунд сыграется случайный из списка
local function voiceSay(delay, list, pitch, vol)
    voice.q[#voice.q + 1] = { at = timer.curtime() + delay, list = list, pitch = pitch, vol = vol }
end

local function voiceUpdate()
    if voice.mode ~= mode then -- сменили зверя: старый голос не доигрываем
        voice.q, voice.cawCnt, voice.mode = {}, 0, mode
        return
    end
    local now = timer.curtime()
    for i = #voice.q, 1, -1 do
        local s = voice.q[i]
        if now >= s.at then
            table.remove(voice.q, i)
            voiceSnd(s.list[math.random(#s.list)], s.pitch, s.vol)
        end
    end
end

-- короткое тихое шипение паука: звук длинный, поэтому через HISS_LEN секунд плавно глушим и обрываем его
local function doHiss()
    local src = (mover == "pawn") and parts.s_root or ME
    local path = HISS_SNDS[math.random(#HISS_SNDS)]
    local pitch = math.random(165, 185)
    local s
    pcall(function() s = sound.create(src, path) end)
    if s then
        pcall(function() s:setSoundLevel(HISS_LVL) end)
        pcall(function() s:setVolume(HISS_VOL) end)
        pcall(function() s:setPitch(pitch) end)
        local ok = pcall(function() s:play() end)
        if ok then
            pcall(function() s:setVolume(HISS_VOL) end)
            pcall(function() s:setPitch(pitch) end)
            timer.simple(HISS_LEN, function() pcall(function() s:setVolume(0, 0.12) end) end)
            timer.simple(HISS_LEN + 0.15, function()
                pcall(function() s:stop() end)
                pcall(function() s:destroy() end)
            end)
            return
        end
    end
    -- запасной вариант: обычный звук на самом быстром тоне (он короче), оборвать получится не везде
    pcall(function() src:emitSound(path, HISS_LVL, 255, HISS_VOL) end)
    timer.simple(HISS_LEN, function() pcall(function() src:stopSound(path) end) end)
end

local function doVoice()
    if mode ~= MODE_RAVEN and mode ~= MODE_SPIDER then return end
    local now = timer.curtime()
    voice.mode = mode
    if mode == MODE_RAVEN then
        if now < voice.cawT0 + voice.cawCnt * CAW_GAP then return end -- ещё каркает
        local n = math.random(2, 3)
        voice.cawT0, voice.cawCnt = now, n
        for i = 0, n - 1 do
            voiceSay(i * CAW_GAP, CAW_SNDS, math.random(90, 112), VOICE_VOL)
        end
    else
        if now < voice.hissT + 0.7 then return end
        voice.hissT = now
        doHiss()
    end
    voiceUpdate()
end

-- 0..1: насколько сейчас раскрыт клюв (на каждое "кар" - один резкий взмах)
local function cawEnv(t)
    local el = t - voice.cawT0
    if voice.cawCnt == 0 or el < 0 or el >= voice.cawCnt * CAW_GAP then return 0 end
    local u = clamp((el % CAW_GAP) / CAW_GAP / 0.7, 0, 1) -- клюв открыт первые 70% паузы
    return math.sin(u * math.pi) ^ 0.6
end

------------------------------------------------------------------------------
-- Падающие перья и стая при превращении
------------------------------------------------------------------------------
FEATHER_N, FLOCK_N = 6, 5 -- сколько перьев может быть одновременно / сколько воронов (или паучков) в стае
FEATHER_LIFE = 8          -- сколько секунд перо лежит на земле
local feathers, flock = {}, {}
local featherT, critLast = 1, timer.curtime()
local birdI = 1 -- номер детали стаи, которую собираем следующей

-- ----- перья -----
local function buildFeather()
    local h = hologram.create(ORG, A(0, 0, 0), CUBE, V(0.15, 4.2, 1.1) / CUBE_UNIT)
    h:setColor((#feathers % 2 == 0) and BK1 or BK2)
    pcall(h.setNoDraw, h, true)
    feathers[#feathers + 1] = { h = h, st = 0 } -- st: 0 свободно, 1 падает, 2 лежит
end

local function spawnFeather(pos, vel)
    local f
    for _, x in ipairs(feathers) do
        if x.st == 0 then f = x; break end
    end
    if not f then -- свободных нет: заменяем самое старое лежачее
        for _, x in ipairs(feathers) do
            if x.st == 2 and (not f or x.born < f.born) then f = x end
        end
    end
    if not f then return end
    f.st, f.born, f.p = 1, timer.curtime(), pos
    f.v = V(vel.x * 0.25, vel.y * 0.25, -15)
    f.ph = math.random() * 6.28
    f.h:setPos(pos)
    pcall(f.h.setNoDraw, f.h, false)
end

local function featherUpdate(now, dt)
    for _, f in ipairs(feathers) do
        if f.st == 1 then
            local drag = math.min(1, 1.5 * dt)
            f.v = V(f.v.x * (1 - drag), f.v.y * (1 - drag), lerp(f.v.z, -38, math.min(1, 3 * dt)))
            local sway = math.sin(now * 2.6 + f.ph) * 22 -- перо покачивается из стороны в сторону
            local np = f.p + (f.v + V(math.cos(f.ph) * sway, math.sin(f.ph) * sway, 0)) * dt
            local tr = trace.line(f.p, np, ME, MASK_MOVE)
            if tr.Hit then
                if isLiving(tr.Entity) then
                    f.st = 0
                    pcall(f.h.setNoDraw, f.h, true)
                else -- легло на поверхность
                    local a = tr.HitNormal:getAngle()
                    f.h:setPos(tr.HitPos + tr.HitNormal * 0.25)
                    f.h:setAngles(A(a.p, a.y, math.random() * 360))
                    f.st, f.born = 2, now
                end
            elseif now - f.born > 14 then
                f.st = 0
                pcall(f.h.setNoDraw, f.h, true)
            else
                f.p = np
                f.h:setPos(np)
                f.h:setAngles(A(-90 + math.sin(now * 2.4 + f.ph) * 50, now * 35 + f.ph * 57, math.sin(now * 1.9 + f.ph) * 40))
            end
        elseif f.st == 2 and now - f.born > FEATHER_LIFE then
            f.st = 0
            pcall(f.h.setNoDraw, f.h, true)
        end
    end
end

-- ----- стая: мелкие вороны или паучки (общий пул: тело + две детали на каждого) -----
-- у воронов эти детали - крылья, у паучков - ножки
local function buildBirdPart(i, kind)
    local function cube(sz, col)
        local h = hologram.create(ORG, A(0, 0, 0), CUBE, sz / CUBE_UNIT)
        h:setRenderMode(4) -- нужна прозрачность: к концу все тают
        h:setColor(col)
        pcall(h.setNoDraw, h, true)
        return h
    end
    if kind == 1 then
        flock[i] = { b = cube(V(4, 2, 2), BK1), on = false, c1 = BK1, c2 = BK2 }
    else
        local bd = flock[i]
        local w = cube(V(2.4, 5.2, 0.3), BK2)
        w:setParent(bd.b)
        if kind == 2 then bd.wl = w else bd.wr = w end
    end
end

local function birdAlpha(bd, a)
    bd.b:setColor(C(bd.c1.r, bd.c1.g, bd.c1.b, a))
    bd.wl:setColor(C(bd.c2.r, bd.c2.g, bd.c2.b, a))
    bd.wr:setColor(C(bd.c2.r, bd.c2.g, bd.c2.b, a))
end

local function birdShow(bd, vis)
    pcall(bd.b.setNoDraw, bd.b, not vis)
    pcall(bd.wl.setNoDraw, bd.wl, not vis)
    pcall(bd.wr.setNoDraw, bd.wr, not vis)
end

-- kind: "raven" (по умолчанию) - стая воронов, "spider" - разбегающиеся паучки
local function spawnFlock(pos, kind)
    kind = kind or "raven"
    local now = timer.curtime()
    local any = false
    for _, bd in ipairs(flock) do
        if bd.wr then
            any = true
            local th = math.random() * 6.283
            local dir = V(math.cos(th), math.sin(th), 0)
            bd.kind = kind
            bd.on, bd.born = true, now
            bd.out = dir
            bd.p = pos + dir * (math.random() * 4)
            bd.ph = math.random() * 6.28
            if kind == "spider" then
                bd.c1, bd.c2 = SC2, SC1
                bd.life = 3.0 + math.random() * 1.0
                bd.rate = 26 + math.random() * 8
                bd.v = dir * (55 + math.random() * 55) + V(0, 0, 30 + math.random() * 40) -- прыжок и бег
                bd.b:setScale(V(3.2, 2.8, 1.8) / CUBE_UNIT)
                bd.wl:setScale(V(0.5, 7.2, 0.4) / CUBE_UNIT)
                bd.wr:setScale(V(0.5, 7.2, 0.4) / CUBE_UNIT)
                bd.wl:setLocalPos(V(0.4, 0, -0.3))
                bd.wr:setLocalPos(V(-0.4, 0, -0.3))
            else
                bd.c1, bd.c2 = BK1, BK2
                bd.life = 2.4 + math.random() * 0.8
                bd.rate = 15 + math.random() * 5
                bd.p = bd.p + V(0, 0, math.random() * 6)
                bd.v = dir * (70 + math.random() * 60) + V(0, 0, 55 + math.random() * 70)
                bd.b:setScale(V(4, 2, 2) / CUBE_UNIT)
                bd.wl:setScale(V(2.4, 5.2, 0.3) / CUBE_UNIT)
                bd.wr:setScale(V(2.4, 5.2, 0.3) / CUBE_UNIT)
            end
            bd.b:setPos(bd.p)
            birdAlpha(bd, 255)
            birdShow(bd, true)
        end
    end
    if any then
        if kind == "spider" then
            snd("npc/headcrab/alert1.wav", 190, SND_VOL * 1.4)
        else
            snd("npc/crow/alert3.wav", 105, SND_VOL * 1.4)
        end
    end
end

local function flockUpdate(now, dt)
    for _, bd in ipairs(flock) do
        if bd.on and bd.wr then
            local age = now - bd.born
            if age >= bd.life then
                bd.on = false
                birdShow(bd, false)
            else
                if bd.kind == "spider" then
                    -- паучок бежит по земле: отскакивает от стен и липнет к полу
                    local hstep = V(bd.v.x, bd.v.y, 0) * dt
                    local look = bd.p + V(0, 0, 2)
                    local wt = trace.line(look, look + hstep * 2.5, ME, MASK_MOVE)
                    if wt.Hit and not wt.StartSolid and math.abs(wt.HitNormal.z) < 0.7 then
                        local n = wt.HitNormal
                        local vh = V(bd.v.x, bd.v.y, 0)
                        vh = vh - n * (2 * vh:dot(n))
                        bd.v = V(vh.x, vh.y, bd.v.z)
                        hstep = V(bd.v.x, bd.v.y, 0) * dt
                    end
                    local np = bd.p + hstep
                    bd.v = V(bd.v.x, bd.v.y, bd.v.z - GRAVITY * dt)
                    local nz = np.z + bd.v.z * dt
                    local gt = trace.line(V(np.x, np.y, np.z + 8), V(np.x, np.y, nz - 1.5), ME, MASK_MOVE)
                    if gt.Hit and not gt.StartSolid and gt.HitNormal.z > 0.3 then
                        np = V(np.x, np.y, gt.HitPos.z + 1.3)
                        bd.v = V(bd.v.x, bd.v.y, 0)
                    else
                        np = V(np.x, np.y, nz)
                    end
                    bd.p = np
                    local hv = V(bd.v.x, bd.v.y, 0)
                    local yaw = (hv:getLength() > 5) and hv:getAngle().y or (bd.yaw or 0)
                    bd.yaw = yaw
                    bd.b:setPos(np)
                    bd.b:setAngles(A(0, yaw, 0))
                    local w = math.sin(age * bd.rate + bd.ph) * 20 -- ножки семенят
                    bd.wl:setLocalAngles(A(0, 35 + w, 0))
                    bd.wr:setLocalAngles(A(0, -35 - w, 0))
                else
                    bd.v = bd.v + (bd.out * 25 + V(0, 0, 40)) * dt -- вороны набирают высоту и разлетаются
                    bd.p = bd.p + bd.v * dt
                    local a = bd.v:getAngle()
                    bd.b:setPos(bd.p)
                    bd.b:setAngles(A(clamp(a.p, -60, 60), a.y, math.sin(age * 5 + bd.ph) * 12))
                    local f = math.sin(age * bd.rate + bd.ph) * 55 + 10 -- взмах
                    local fr = math.rad(f)
                    local wy, wz = 1 + 2.6 * math.cos(fr), 2.6 * math.sin(fr)
                    bd.wl:setLocalPos(V(0, wy, wz))
                    bd.wl:setLocalAngles(A(0, 0, f))
                    bd.wr:setLocalPos(V(0, -wy, wz))
                    bd.wr:setLocalAngles(A(0, 0, -f))
                end
                local left = bd.life - age
                if left < 0.5 then birdAlpha(bd, math.floor(255 * left / 0.5)) end
            end
        end
    end
end

local function critterUpdate()
    local now = timer.curtime()
    local dt = clamp(now - critLast, 0, 0.1)
    critLast = now
    featherUpdate(now, dt)
    flockUpdate(now, dt)
end

------------------------------------------------------------------------------
-- Залп перьев (MOUSE5, ворон). Механика из Sirufim: замах, веер перьев из крыльев, самонаведение, взрыв.
-- Полёт считает сервер и 20 раз в секунду шлёт позиции всем игрокам, перья рисуют клиенты (fcInstall вверху файла).
-- Настройки - в таблице FCFG в начале файла; звуки и цвета эффектов - в таблице RF ниже.
------------------------------------------------------------------------------
local RF = {
    wind = false, t0 = 0, cd = 0, hold = -10, flare = 0, -- замах / его начало / пауза / до какого момента крылья раскрыты / раскрытие крыльев 0..1
    list = {}, cands = {}, bcT = 0, sndT = 0, puffT = 0,
    last = timer.curtime(), warned = {},
    MASK_AIM = 33570827, -- MASK_SOLID: мир, пропы, игроки и NPC
    SND_LAUNCH = { "npc/crow/flap1.wav" },                   -- взмах крыльев при залпе
    SND_HIT    = { "weapons/crossbow/hitbod1.wav", "weapons/crossbow/hitbod2.wav" }, -- попадание пера
    COL_FLASH  = C(150, 170, 255), -- вспышка при попадании (тот же цвет, что при превращении в ворона)
    COL_SMOKE  = C(28, 30, 48),    -- тёмный дым
}

function RF.rnd(a, b) return a + math.random() * (b - a) end

function RF.rdir()
    local x, y, z = math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1
    local l = math.sqrt(x * x + y * y + z * z)
    if l < 0.05 then return V(0, 0, 1) end
    return V(x / l, y / l, z / l)
end

function RF.valid(e)
    if not e then return false end
    local ok, v = pcall(function() return e:isValid() end)
    return (ok and v) and true or false
end

function RF.same(a, b)
    local ok, r = pcall(function() return a:entIndex() == b:entIndex() end)
    return (ok and r) and true or false
end

function RF.kind(e)
    local kind
    pcall(function()
        if e:isPlayer() then kind = "player" elseif e:isNPC() then kind = "npc" end
    end)
    return kind
end

function RF.alive(e, kind)
    local a = false
    pcall(function()
        if kind == "player" then a = e:isAlive() else a = e:getHealth() > 0 end
    end)
    return a
end

function RF.tcenter(e) return e:getPos() + V(0, 0, 34) end         -- центр цели (для наведения и попаданий)
function RF.bird() return pawn.pos + V(0, 0, SIT_LIFT * sitK) end  -- центр ворона

function RF.errText(err)
    return (type(err) == "table") and tostring(err.message or "?") or tostring(err)
end

function RF.warn(key, msg)
    if RF.warned[key] then return end
    RF.warned[key] = true
    print("[Паук/Ворон] " .. msg)
end

-- расстояние от точки до коробки столкновения владельца (чтобы взрыв не убил тебя самого)
function RF.distToOwner(c)
    local mn, mx, pos = V(-16, -16, 0), V(16, 16, 72), V(0, 0, 0)
    pcall(function() mn = ME:obbMins() end)
    pcall(function() mx = ME:obbMaxs() end)
    pcall(function() pos = ME:getPos() end)
    local dx = math.max(mn.x + pos.x - c.x, 0, c.x - (mx.x + pos.x))
    local dy = math.max(mn.y + pos.y - c.y, 0, c.y - (mx.y + pos.y))
    local dz = math.max(mn.z + pos.z - c.z, 0, c.z - (mx.z + pos.z))
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

-- один взрыв game.blastDamage в точке c. Радиус урезается, чтобы не достать владельца.
-- Возвращает радиус, с которым взрыв прошёл, или nil (нет права / владелец слишком близко)
function RF.blastAt(c, R, dmg)
    if not (game and game.blastDamage) then
        RF.warn("noblast", "В этой версии Starfall нет game.blastDamage - перья не наносят урон.")
        return nil
    end
    local rr = math.min(R, RF.distToOwner(c) - 4)
    if rr < 24 then return nil end
    local ok, err = pcall(game.blastDamage, c, rr, dmg)
    if not ok then
        RF.warn("noblast2", "game.blastDamage не сработал (" .. RF.errText(err) .. ") - выдай чипу право game.blastDamage в окне разрешений.")
        return nil
    end
    return rr
end

-- взрыв точно в центре цели (у игрока - в глазах), урон полный
function RF.blastKill(e, kind, R, dmg)
    local c
    if kind == "player" then pcall(function() c = e:getEyePos() end) end
    if not c then pcall(function() c = e:localToWorld(e:obbCenter()) end) end
    if not c then pcall(function() c = e:getPos() + V(0, 0, 34) end) end
    if not c then return false end
    return RF.blastAt(c, R, dmg) ~= nil
end

-- клуб дыма / вспышка из пула эффектов (тот же пул, что у превращения); если свободных нет - пропускаем
function RF.puff(pos, vel, s0, s1, life, col, a0)
    for _, f in ipairs(fx) do
        if f.life <= 0 then
            f.max, f.s0, f.s1, f.a0, f.col = life, s0, s1, a0, col
            f.p, f.v = pos, vel
            f.life = 0.0001
            pcall(f.h.setNoDraw, f.h, false)
            return true
        end
    end
    return false
end

-- пакет клиентам: сколько перьев летит и для каждого номер, позиция, направление (пустой пакет - все взорвались)
function RF.broadcast()
    net.start("sr_fea")
    net.writeUInt(#RF.list, 5)
    for _, f in ipairs(RF.list) do
        net.writeUInt(f.idx, 4)
        net.writeVector(f.pos)
        net.writeVector(f.dir)
    end
    net.send()
end

-- прицел. Камера считается так же, как на клиенте (calcview), поэтому точка прицела совпадает с тем, что видно на экране.
-- Возвращает: центр ворона, направление взгляда, положение камеры, точку прицела
function RF.aim()
    local view = ME:getEyeAngles():getForward()
    local E = RF.bird()
    local target = E + V(0, 0, CAM_UP_RAVEN)
    local camO = target - view * CAM_DIST_RAVEN
    local ct = trace.line(target, camO, ME, MASK_BRUSH)
    if ct.Hit then camO = ct.HitPos + ct.HitNormal * 3 end
    local flt = ME
    if perch and RF.valid(perch.ply) then flt = { ME, perch.ply } end   -- на плече: хозяин плеча не перекрывает прицел
    local tr = trace.line(camO, camO + view * FCFG.RANGE, flt, RF.MASK_AIM)
    local aimP
    if tr.Hit and not tr.StartSolid then aimP = tr.HitPos else aimP = camO + view * FCFG.RANGE end
    local d = aimP - E
    if d:getLength() < 200 or d:dot(view) <= 0 then aimP = E + view * 200 end   -- точка слишком близко / позади
    return E, view, camO, aimP
end

-- цель для самонаведения: ближайшая к линии прицела в конусе LOCK_ANGLE
function RF.lock(o, view, cands)
    if not FCFG.HOMING then return nil end
    local bestCos, best = math.cos(math.rad(FCFG.LOCK_ANGLE)), nil
    for _, c in ipairs(cands) do
        if RF.valid(c.e) and RF.alive(c.e, c.kind) then
            local v = RF.tcenter(c.e) - o
            local l = v:getLength()
            if l > 50 and l <= FCFG.RANGE then
                local cs = v:dot(view) / l
                if cs > bestCos then bestCos, best = cs, c end
            end
        end
    end
    return best
end

-- MOUSE5 у ворона: начать залп (замах)
function RF.start()
    local now = timer.curtime()
    if mode ~= MODE_RAVEN or RF.wind or now < RF.cd then return end
    RF.wind, RF.t0 = true, now
    snd("ambient/wind/wind_snippet2.wav", math.random(150, 175), SND_VOL * 0.8)
    snd(RF.SND_LAUNCH[math.random(#RF.SND_LAUNCH)], math.random(90, 105), SND_VOL * 2)
end

-- замах кончился: из крыльев вылетает веер перьев
function RF.launch(now)
    RF.wind = false
    RF.cd = now + FCFG.CD
    RF.hold = now + 0.35 -- крылья остаются раскрытыми ещё немного
    local n = clamp(math.floor(FCFG.COUNT), 1, 12)
    local E, view, camO, aimP = RF.aim()

    local right = view:cross(V(0, 0, 1))
    if right:getLength() < 0.1 then right = V(1, 0, 0) end
    right = right / right:getLength()
    local up = right:cross(view)

    -- перья вылетают вдоль размаха крыльев: от кончика левого до кончика правого
    local pL, pR
    pcall(function()
        pL = parts.v_pf2L:getPos()
        pR = parts.v_pf2R:getPos()
    end)
    if not (pL and pR) then pL, pR = nil, nil end

    -- цели (игроки / NPC): для захвата и для проверки попаданий
    local range = FCFG.RANGE
    local cands = {}
    pcall(function()
        for _, e in ipairs(find.inSphere(E + view * (range * 0.5), range * 0.5 + 400)) do
            if RF.valid(e) and not RF.same(e, ME) and not (perch and RF.same(e, perch.ply)) then
                local kind = RF.kind(e)
                if kind and ((kind == "player" and FCFG.PLAYERS) or (kind == "npc" and FCFG.NPC)) then
                    cands[#cands + 1] = { e = e, kind = kind }
                end
            end
        end
    end)
    RF.cands = cands
    local lock = RF.lock(camO, view, cands)

    RF.list = {}
    for i = 1, n do
        local u = (n == 1) and 0.5 or (i - 1) / (n - 1)
        local O = (pL and pR) and (pL + (pR - pL) * u) or E
        local R = FCFG.SCATTER
        local T = aimP + right * (((u * 2 - 1) * 0.6 + RF.rnd(-0.4, 0.4)) * R) + up * (RF.rnd(-0.7, 0.7) * R)
        local d = T - O
        local l = d:getLength()
        if l < 1 then d = view else d = d / l end
        RF.list[i] = { idx = i - 1, pos = O, dir = d, travel = 0,
                       lock = lock and lock.e or nil, lkind = lock and lock.kind or nil }
    end
    RF.bcT = 0.05
    RF.broadcast()

    -- эффекты: холодная вспышка, дым с кончиков крыльев, чёрные перья, карканье
    RF.puff(E, V(0, 0, 0), 8, 46, 0.25, RF.COL_FLASH, 190)
    if pL and pR then
        for _, tip in ipairs({ pL, pR }) do
            RF.puff(tip, RF.rdir() * 40, 4, 16, 0.45, RF.COL_SMOKE, 160)
            spawnFeather(tip, view * 300 + RF.rdir() * 100)
        end
    end
    snd(RF.SND_LAUNCH[math.random(#RF.SND_LAUNCH)], math.random(85, 100), SND_VOL * 2.5)
    snd("ambient/wind/wind_snippet2.wav", math.random(130, 160), SND_VOL * 0.9)
    if FCFG.CAW and now >= voice.cawT0 + voice.cawCnt * CAW_GAP then -- одно "кар!" (клюв открывается, горло раздувается)
        voice.mode, voice.cawT0, voice.cawCnt = mode, now, 1
        voiceSay(0, CAW_SNDS, math.random(88, 100), VOICE_VOL)
    end
end

-- попадание пера: вспышка, тёмный дым, чёрные перья
function RF.hitFx(H, n)
    RF.puff(H + n * 3, V(0, 0, 0), 6, 42, 0.22, RF.COL_FLASH, 210)
    if math.random() < 0.5 then
        RF.puff(H + n * 4, (n + RF.rdir() * 0.8) * RF.rnd(30, 90), 6, RF.rnd(18, 30), RF.rnd(0.5, 0.8), RF.COL_SMOKE, 170)
    end
    if math.random() < 0.6 then
        spawnFeather(H + n * 3, (n + RF.rdir() * 0.8) * RF.rnd(140, 340))
    end
end

-- взрыв пера в точке H (n - нормаль поверхности); ent - цель, в которую попало перо
function RF.hit(H, n, ent, kind, now)
    RF.hitFx(H, n)
    if now - RF.sndT > 0.06 then
        RF.sndT = now
        snd(RF.SND_HIT[math.random(#RF.SND_HIT)], math.random(95, 130), SND_VOL * 2)
    end
    if FCFG.BLAST then
        if ent and RF.valid(ent) then RF.blastKill(ent, kind, FCFG.BLAST_R, FCFG.DMG)
        else RF.blastAt(H, FCFG.BLAST_R, FCFG.DMG) end
    end
end

-- каждый тик: замах, раскрытие крыльев, полёт перьев (самонаведение, стены, цели), пакеты клиентам
function RF.tick()
    local now = timer.curtime()
    local dt = clamp(now - RF.last, 0, 0.1)
    RF.last = now
    if dt <= 0 then return end

    if RF.wind and mode ~= MODE_RAVEN then RF.wind = false end -- превратился во что-то другое: замах отменяется
    local want = ((RF.wind or now < RF.hold) and mode == MODE_RAVEN) and 1 or 0
    RF.flare = lerp(RF.flare, want, math.min(1, dt * 14))

    if RF.wind then
        RF.puffT = RF.puffT - dt
        if RF.puffT <= 0 then                                     -- тёмный дымок стягивается в ворона
            RF.puffT = 0.03
            local c = RF.bird()
            local p = c + RF.rdir() * 38
            RF.puff(p, (c - p) * 5, 6, 2, 0.22, RF.COL_SMOKE, 150)
        end
        if now - RF.t0 >= FCFG.WINDUP then RF.launch(now) end
    end
    if #RF.list == 0 then return end

    local step = FCFG.SPEED * dt
    local hitAny = false
    for i = #RF.list, 1, -1 do
        local f = RF.list[i]

        -- самонаведение: направление плавно доворачивает к центру цели (двигающаяся цель тоже)
        if f.lock then
            if RF.valid(f.lock) and RF.alive(f.lock, f.lkind) then
                local want2 = RF.tcenter(f.lock) - f.pos
                local wl = want2:getLength()
                if wl > 1 then
                    want2 = want2 / wl
                    local nd = f.dir + (want2 - f.dir) * math.min(1, FCFG.TURN * dt)
                    local nl = nd:getLength()
                    if nl > 0.01 then f.dir = nd / nl end
                end
            else
                f.lock = nil                                     -- цель умерла / пропала - летим прямо
            end
        end

        -- шаг: стена, затем цели на этом отрезке
        local p0 = f.pos
        local p1 = p0 + f.dir * step
        local tr = trace.line(p0, p1, ME, MASK_BRUSH)
        local seg = step
        local hitPos, nrm, ent, ekind
        if tr.Hit then
            hitPos = tr.HitPos
            nrm = (tr.HitNormal:getLength() > 0.1) and tr.HitNormal or (f.dir * -1)
            seg = (hitPos - p0):getLength()
        end
        for _, c in ipairs(RF.cands) do
            if RF.valid(c.e) and RF.alive(c.e, c.kind) then
                local cc = RF.tcenter(c.e)
                local t = clamp((cc - p0):dot(f.dir), 0, seg)
                if (cc - (p0 + f.dir * t)):getLength() <= FCFG.HIT_R then
                    seg, ent, ekind = t, c.e, c.kind
                    hitPos, nrm = p0 + f.dir * t, f.dir * -1
                end
            end
        end
        f.travel = f.travel + step
        if not hitPos and f.travel >= FCFG.RANGE then      -- долетело до предела дальности
            hitPos, nrm = p1, f.dir * -1
        end

        if hitPos then
            table.remove(RF.list, i)
            RF.hit(hitPos, nrm, ent, ekind, now)
            hitAny = true
        else
            f.pos = p1
        end
    end

    RF.bcT = RF.bcT - dt
    if hitAny or RF.bcT <= 0 then
        RF.bcT = 0.05
        RF.broadcast()                                       -- при попадании - сразу, чтобы перо тут же исчезло
    end
    if #RF.list == 0 then RF.cands = {} end
end

------------------------------------------------------------------------------
-- Размещение и анимация
------------------------------------------------------------------------------
-- угол по направлению "вперёд" h и "вверх" n (чтобы паук лежал на стене или потолке)
local function basisAngle(h, n)
    local a = h:getAngle()
    local left = a:getRight() * -1
    local roll = math.deg(math.atan2(-n:dot(left), n:dot(a:getUp())))
    return A(a.p, a.y, roll)
end

-- плавно поворачиваем паука при переходе пол -> стена -> потолок
local function spiderBasis(dt)
    local tn = surf and surf.n or V(0, 0, 1)
    local th = surf and surf.h or A(0, pawn.yaw, 0):getForward()
    local k = math.min(1, dt * 12)
    vn = norm(vn + (tn - vn) * k, tn)
    local h = vh + (th - vh) * k
    h = h - vn * h:dot(vn)
    vh = norm(h, th - vn * th:dot(vn))
end

local function place(pitch, roll)
    if mode == MODE_SPIDER then
        parts.s_root:setPos(vpos - vn * 5)
        parts.s_root:setAngles(basisAngle(vh, vn))
    elseif mode == MODE_RAVEN then
        parts.v_root:setPos(pawn.pos + V(0, 0, SIT_LIFT * sitK)) -- сидя, лапы стоят на земле
        parts.v_root:setAngles(A(pitch or 0, pawn.yaw, roll or 0))
    end
end

local function setLA(n, ang) local h = parts[n]; if h then h:setLocalAngles(ang) end end

-- паук: тетраподная походка (лапы работают двумя четвёрками)
local function animSpider(t, spd, dt)
    if not animOK then return end
    local ok = pcall(function()
        local mv = math.min(1, spd / 70)
        gait = gait + dt * (10 + math.max(0, spd - 100) * 0.03)
        for i = 1, 4 do
            for _, s in ipairs(SIDES) do
                local k = (s == 1) and "L" or "R"
                local ph = gait + ((i + (s == 1 and 0 or 1)) % 2) * math.pi
                local swing = math.sin(ph) * 20 * mv + math.sin(t * 1.4 + i * 1.7 + s) * 2.5 * (1 - mv)
                local lift = math.max(0, math.cos(ph)) * 16 * mv
                lift = lift + math.max(0, math.sin(t * 1.9 + i * 2.3 + s * 1.1)) ^ 10 * 14 * (1 - mv)
                setLA("s_l" .. i .. k, A(0, -s * (LEG_FAN[i] + swing), s * lift))
            end
        end
        setLA("s_abp", A(math.sin(t * 2.2) * 2.5 + mv * math.sin(gait * 2) * 2,
            math.sin(t * 1.3) * 3 + mv * math.sin(gait) * 3, 0))
    end)
    if not ok then animOK = false; print("Анимация отключена (setLocalAngles недоступен?)") end
end

-- ворон: sitK 0 - летит (машет крыльями, лапы поджаты), 1 - сидит (крылья сложены, лапы стоят)
local function animRaven(t, spd, dt, lookYaw, lookPitch)
    if not animOK then return end
    local ok = pcall(function()
        local sk, fk = sitK, 1 - sitK
        local fl = RF.flare -- 0..1: залп перьев (MOUSE5) - крылья раскрыты, ворон подаётся назад, клюв открыт
        local wk = sk * (1 - fl) -- насколько сложены крылья: на залп даже сидящий ворон раскрывает их
        local fkw = 1 - wk
        local ce = cawEnv(t) -- 0..1: карканье (R) - клюв раскрыт, голова запрокинута
        flapPh = flapPh + dt * (7.5 + math.min(spd, 420) * 0.013)
        local amp = 24 + math.min(spd, 420) / 420 * 24
        local armR = math.sin(flapPh) * amp + 8
        local lag = (math.sin(flapPh - 0.8) - math.sin(flapPh)) * amp * 0.6 -- кончик крыла отстаёт
        for _, s in ipairs(SIDES) do
            local k = (s == 1) and "L" or "R"
            -- сложенное крыло: pitch -90 и roll s*90 кладут его вдоль бока назад
            setLA("v_w" .. k, A(-90 * wk, 0, s * (armR * fkw + 90 * wk + 16 * fl)))
            setLA("v_we" .. k, A(0, s * (14 * fkw + 10 * fl), s * lag * fkw))
            setLA("v_lg" .. k, A(lerp(72, 28, sk), 0, 0)) -- в полёте лапы назад, сидя - вертикально
        end
        setLA("v_bp", A(SIT_PITCH * sk + math.sin(t * 2.4) * 0.8 * sk - 8 * ce - 9 * fl, 0, 0)) -- при карканье и залпе грудь подаётся вверх
        local ly, lp = lookYaw * sk, lookPitch * sk -- сидящий ворон смотрит туда же, куда ты
        local peck = math.max(0, math.sin(t * 1.3)) ^ 14 * 24 * sk * (1 - ce)
        setLA("v_np", A(lerp(-4, 12, sk) - 16 * ce, ly * 0.45, 0))
        setLA("v_hp", A(lerp(0, 14, sk) + lp * 0.7 + peck - 26 * ce,
            ly * 0.55 + math.sin(t * 0.8) * 6 * sk, math.sin(t * 0.55) * 4 * sk))
        local caw = math.max(0, math.sin(t * 0.9 + 2)) ^ 30 * 30 * sk
        setLA("v_bj", A(4 + math.max(caw, 42 * ce, 26 * fl), 0, 0)) -- нижняя часть клюва открывается
        local pk = math.sin(clamp((t - poopT) / 0.5, 0, 1) * math.pi) -- хвост задирается, когда какает
        setLA("v_tp", A(-4 - 6 * sk + math.sin(t * 2) * 2 + pk * 32, math.sin(t * 0.9) * 4 * sk, 0))
        -- горло раздувается на каждое "кар"
        if math.abs(ce - voice.puff) > 0.03 or (ce == 0 and voice.puff ~= 0) then
            voice.puff = ce
            local pf = 1 + 0.5 * ce
            parts.v_ruff:setScale(V(3.6 * (1 + 0.3 * ce), 4.4 * pf, 3.4 * pf) / CUBE_UNIT)
        end
    end)
    if not ok then animOK = false; print("Анимация отключена (setLocalAngles недоступен?)") end
end

------------------------------------------------------------------------------
-- Ворон на плече: каждый тик
------------------------------------------------------------------------------
local function updatePerch(now, dt, ea)
    local p = perch
    local host = p.ply
    local alive = false
    pcall(function() alive = host:isValid() and host:isAlive() end)
    if not alive then
        print("[Паук/Ворон] Игрока, на плече которого ты сидел, больше нет - взлетаешь")
        releasePerch(true)
        return
    end
    if now - p.t0 > 0.45 and ME:keyDown(IN_DUCK) then releasePerch(true) return end

    local prevZ = pawn.pos.z
    local S = shoulderPos(host, p.side) + V(0, 0, 5) -- центр "сидящего" ворона
    local e = clamp((now - p.t0) / p.dur, 0, 1)
    local k = e * e * (3 - 2 * e)
    local arc = math.sin(math.pi * k) * math.min(40, p.dist * 0.15) -- перелёт дугой
    pawn.pos = p.from + (S - p.from) * k + V(0, 0, arc)
    pawn.vx, pawn.vy, pawn.vz = 0, 0, 0

    -- на лету смотрим по ходу, севший ворон смотрит туда же, куда хозяин плеча
    local targetYaw = host:getEyeAngles().y
    if e < 0.85 then
        local dv = S - p.from
        local hv = V(dv.x, dv.y, 0)
        if hv:getLength() > 20 then targetYaw = hv:getAngle().y end
    end
    pawn.yaw = approachAngle(pawn.yaw, targetYaw, 540 * dt)
    sitK = approach(sitK, (e >= 0.85) and 1 or 0, dt * 4)

    if mover == "carry" and p.body then -- настоящее тело держим на месте
        pcall(function() ME:setPos(p.body) end)
        pcall(function() ME:setVelocity(-ME:getVelocity()) end)
    end

    local vz = (pawn.pos.z - prevZ) / dt
    place(clamp(-vz / 400 * 40, -35, 35) * (1 - sitK), 0)
    animRaven(now, 0, dt, clamp(angDiff(pawn.yaw, ea.y), -85, 85), clamp(ea.p, -45, 45))
end

------------------------------------------------------------------------------
-- Смена режима
------------------------------------------------------------------------------
local function toggleNoclip()
    if mode ~= MODE_SPIDER then return end
    if noclip then
        if inSolid(pawn.pos, MASK_MOVE) then
            print("Сначала выберись из стены, потом выключай режим стен")
            return
        end
        noclip = false
    else
        noclip = true
        if surf then detachSurf(nil, true) end
        if mover == "carry" then
            pawn.vx, pawn.vy, pawn.vz = 0, 0, 0
            pawn.pos = ME:getPos() + V(0, 0, 5)
        end
    end
    applyMoveType()
    print(noclip and "Режим стен: ВКЛ" or "Режим стен: ВЫКЛ")
    sendState()
end

local function setMode(m)
    if m == mode or not ready then return end
    RF.wind = false -- замах залпа не доигрываем (уже летящие перья долетят)
    local old = mode
    local wasPerch = perch ~= nil
    if old == MODE_RAVEN then pcall(spawnFlock, pawn.pos, "raven") end   -- из ворона вылетает стая воронов
    if old == MODE_SPIDER then pcall(spawnFlock, pawn.pos, "spider") end -- из паука разбегаются паучки
    if perch then releasePerch(false) end
    if surf then detachSurf(nil, true) end
    mode = m
    sitK, idleT, bank = 0, 0, 0
    if m == MODE_HUMAN then
        showGroup("spider", false); showGroup("raven", false)
        noclip = false
        applyMoveType(true)
        setBodyVisible(true)
        -- после стены/пола/плеча ищем свободное место для настоящего тела
        if canPos and not wasPerch and ME:isAlive() then returnBody(old) end
        if ME:isAlive() then burst(fxCenter(MODE_HUMAN), "human") end
    else
        if old == MODE_HUMAN then
            pcall(function() origMT = ME:getMoveType() end)
            pawn.vx, pawn.vy, pawn.vz = 0, 0, 0
            pawn.yaw = ME:getEyeAngles().y
            wasIn = false
            setBodyVisible(false)
        end
        if old == MODE_HUMAN or mover == "native" then
            pawn.pos = ME:getPos() + V(0, 0, (m == MODE_RAVEN and mover == "native") and 36 or 5)
        end
        if m == MODE_SPIDER and old == MODE_RAVEN then
            local c = (mover == "pawn") and pawn.pos or (ME:getPos() + V(0, 0, 5))
            if inSolid(c, MASK_MOVE) then
                noclip = true
                print("Ты в стене - режим стен включён автоматически")
            end
        end
        if m ~= MODE_SPIDER then noclip = false end
        applyMoveType()
        showGroup("spider", m == MODE_SPIDER)
        showGroup("raven", m == MODE_RAVEN)
        vpos = pawn.pos
        vn = V(0, 0, 1)
        vh = A(0, pawn.yaw, 0):getForward()
        lastT = timer.curtime()
        lastJump = false
        place(0, 0)
        burst(fxCenter(m), (m == MODE_SPIDER) and "spider" or "raven")
    end
    sendState()
end

------------------------------------------------------------------------------
-- Главный цикл: паук
------------------------------------------------------------------------------
local function updateSpider(now, dt, ea)
    local prev = pawn.pos
    local function kd(k) return ME:keyDown(k) and 1 or 0 end
    local fwd, side = kd(IN_FWD) - kd(IN_BACK), kd(IN_RIGHT) - kd(IN_LEFT)
    local jump, duck = ME:keyDown(IN_JUMP), ME:keyDown(IN_DUCK)
    local jumpPressed = jump and not lastJump -- прыжок со стены только по новому нажатию
    lastJump = jump
    local run = ME:keyDown(IN_SPEED) -- SHIFT: спринт
    local targetYaw, spd = pawn.yaw, 0

    local ya = A(0, ea.y, 0)
    local wH = ya:getForward() * fwd + ya:getRight() * side
    local wl = wH:getLength()
    if wl > 1 then wH = wH / wl; wl = 1 end

    if noclip and surf then detachSurf(nil, true) end

    if simDriven() then
        -- позицию считает скрипт
        local stuck = (not surf) and inSolid(pawn.pos, MASK_MOVE)
        if noclip or stuck then
            local up = (jump and 1 or 0) - (duck and 1 or 0)
            local w = ea:getForward() * fwd + ea:getRight() * side + V(0, 0, up)
            local l = w:getLength(); if l > 1 then w = w / l end
            simFree(dt, w, WALL_SPEED * (run and SPRINT_WALL or 1), 8)
            local hv = V(w.x, w.y, 0)
            if hv:getLength() > 0.1 then targetYaw = hv:getAngle().y end
        elseif surf then
            simSurf(now, dt, ea, fwd, side, jumpPressed, duck, run and SPRINT_CLIMB or 1)
        else
            simGround(dt, wH, jump, run and SPRINT_SPIDER or 1)
            if wl > 0.1 then targetYaw = wH:getAngle().y end
            tryAttach(now, wH, 6) -- упёрлись в стену - лезем
        end
        holeLogic(prev, noclip or stuck)
        if simDriven() and mover ~= "pawn" then carryBody() end
        spd = V(pawn.vx, pawn.vy, surf and pawn.vz or 0):getLength()
    else
        -- игрока двигает сам движок: просто следуем за ним
        -- (SHIFT тут работает как обычный бег игрока - его скорость задаёт сервер)
        local vel = ME:getVelocity()
        local hv = V(vel.x, vel.y, 0)
        pawn.pos = ME:getPos() + V(0, 0, 5)
        pawn.vx, pawn.vy, pawn.vz = vel.x, vel.y, vel.z
        spd = hv:getLength()
        if spd > 25 then targetYaw = hv:getAngle().y end
        holeLogic(prev, noclip)
        if not noclip then tryAttach(now, wH, 18) end -- у настоящего тела хитбокс шире, ищем стену подальше
    end

    if surf then
        pawn.yaw = surf.h:getAngle().y
    else
        pawn.yaw = approachAngle(pawn.yaw, targetYaw, 600 * dt)
    end
    -- зверь чуть догоняет позицию: при прилипании к стене нет резкого "прыжка"
    local dv = pawn.pos - vpos
    if dv:getLength() > 80 then vpos = pawn.pos else vpos = vpos + dv * math.min(1, dt * 22) end
    spiderBasis(dt)
    place()
    animSpider(now, spd, dt)
end

------------------------------------------------------------------------------
-- Главный цикл: ворон
------------------------------------------------------------------------------
local function updateRaven(now, dt, ea)
    local function kd(k) return ME:keyDown(k) and 1 or 0 end
    local fwd, side, up = kd(IN_FWD) - kd(IN_BACK), kd(IN_RIGHT) - kd(IN_LEFT), kd(IN_JUMP) - kd(IN_DUCK)
    local run = ME:keyDown(IN_SPEED)
    if fwd == 0 and side == 0 and up == 0 then idleT = idleT + dt else idleT = 0 end
    local canLand = AUTO_LAND and (mover ~= "native" or canPos)
    local idleLong = idleT > IDLE_TIME
    local spd = 0

    if simDriven() then
        local w = ea:getForward() * fwd + ea:getRight() * side + V(0, 0, up)
        if canLand and idleLong then w = V(0, 0, -LAND_SINK) end -- ничего не нажато: плавно снижаемся
        local l = w:getLength(); if l > 1 then w = w / l end
        simFly(dt, w, run and SPRINT_RAVEN or 1)
        if mover ~= "pawn" then carryBody() end
        spd = V(pawn.vx, pawn.vy, 0):getLength()
    else
        -- игрока двигает сам движок (noclip): просто следуем за ним
        local vel = ME:getVelocity()
        pawn.pos = ME:getPos() + V(0, 0, 36)
        pawn.vx, pawn.vy, pawn.vz = vel.x, vel.y, vel.z
        spd = V(vel.x, vel.y, 0):getLength()
        if canLand and idleLong then -- опускаем настоящее тело до земли
            local tr = trace.hull(pawn.pos, pawn.pos - V(0, 0, LAND_SPEED * dt), HULL_MIN, HULL_MAX, ME, MASK_MOVE)
            if not tr.StartSolid then
                local dz = pawn.pos.z - tr.HitPos.z
                if dz > 0.01 then
                    pcall(function() ME:setPos(ME:getPos() - V(0, 0, dz)) end)
                    pawn.pos = tr.HitPos
                end
            end
        end
    end

    -- с летящего ворона время от времени падают перья
    featherT = featherT - dt
    if spd > 110 and featherT <= 0 then
        featherT = (0.5 + math.random() * 0.9) / (run and 2 or 1)
        local ya = A(0, pawn.yaw, 0)
        local off = ya:getRight() * ((math.random() * 2 - 1) * 12) + ya:getForward() * (math.random() * -6)
        spawnFeather(pawn.pos + off, V(pawn.vx, pawn.vy, pawn.vz))
    end

    -- поза: пока снижается - машет крыльями, коснулся земли и стоит - садится
    local landed = checkGround(pawn.pos)
    local sitGoal = 0
    if idleLong and (landed or not canLand) then sitGoal = 1 end
    sitK = approach(sitK, sitGoal, dt * 4)

    -- курс: в полёте по взгляду; сидя - голова смотрит куда ты, тело поворачивается, только если шея не достаёт
    local targetYaw = ea.y
    if sitK > 0.5 and math.abs(angDiff(pawn.yaw, ea.y)) < 80 then targetYaw = pawn.yaw end
    local oldYaw = pawn.yaw
    pawn.yaw = approachAngle(pawn.yaw, targetYaw, ((sitK > 0.5) and 220 or 420) * dt)
    local rate = angDiff(oldYaw, pawn.yaw) / dt
    local bankT = clamp(-rate * 0.07, -30, 30) * (1 - sitK) -- крен на поворотах
    bank = bank + (bankT - bank) * math.min(1, dt * 6)
    local pitch = clamp(-pawn.vz / 400 * 40, -35, 35) * (1 - sitK)

    place(pitch, bank)
    animRaven(now, spd, dt, clamp(angDiff(pawn.yaw, ea.y), -85, 85), clamp(ea.p, -45, 45))
end

local function update()
    if mode == MODE_HUMAN or not ready then return end
    local now = timer.curtime()
    local dt = clamp(now - lastT, 0, 0.05)
    lastT = now
    if dt <= 0 then return end
    if not ME:isAlive() then setMode(MODE_HUMAN) return end

    wepT = wepT - dt
    if wepT <= 0 then wepT = 1; hideWeapons(false) end

    local ea = ME:getEyeAngles()
    if mode == MODE_SPIDER then
        updateSpider(now, dt, ea)
    elseif perch then
        updatePerch(now, dt, ea)
    else
        updateRaven(now, dt, ea)
    end
end

local errShown = false
hook.add("tick", "sr_tick", function()
    pcall(fxUpdate)
    pcall(holesFade, timer.curtime())
    pcall(poopUpdate)
    pcall(voiceUpdate)
    pcall(critterUpdate)
    pcall(RF.tick)
    local ok, err = pcall(update)
    if not ok and not errShown then errShown = true; print("[Паук/Ворон] ошибка: " .. tostring(err)) end
end)

------------------------------------------------------------------------------
-- Ввод от клиента
------------------------------------------------------------------------------
net.receive("sr_key", function(_, ply)
    if ply ~= ME then return end
    local k = net.readUInt(3)
    if not ready then print("Модели ещё загружаются..."); return end
    local ok, err = pcall(function()
        if k == 1 then
            setMode(mode == MODE_SPIDER and MODE_HUMAN or MODE_SPIDER)
        elseif k == 2 then
            setMode(mode == MODE_RAVEN and MODE_HUMAN or MODE_RAVEN)
        elseif k == 3 then
            if mode == MODE_RAVEN then RF.start() else toggleNoclip() end -- MOUSE5: ворон - залп перьев, паук - режим стен
        elseif k == 4 then
            tryPerch()
        elseif k == 5 then
            doPoop()
        elseif k == 6 then
            doVoice()
        end
    end)
    if not ok then print("[Паук/Ворон] ошибка: " .. tostring(err)) end
end)

net.receive("sr_hello", function(_, ply)
    if ply ~= ME then return end
    sendState(); sendRoots()
end)

hook.add("playerDeath", "sr_death", function(victim)
    if victim == ME then pcall(setMode, MODE_HUMAN) end
end)
hook.add("removed", "sr_removed", function()
    setBodyVisible(true)
    if mover == "native" and mode ~= MODE_HUMAN then pcall(function() ME:setMoveType(origMT) end) end
end)

------------------------------------------------------------------------------
-- Запуск: постепенная сборка
------------------------------------------------------------------------------
setBodyVisible(true)
print("[Паук/Ворон] Собираю модели...")

hook.add("think", "sr_build", function()
    while qi <= #queue do
        if hologram.hologramsLeft() <= 0 then
            print("[Паук/Ворон] Лимит голограмм исчерпан. Освободи слоты и перезапусти чип.")
            hook.remove("think", "sr_build")
            return
        end
        if not hologram.canSpawn() or quotaAverage() > quotaMax() * 0.6 then return end
        buildPart(queue[qi][1], queue[qi][2])
        qi = qi + 1
    end
    -- пул голограмм для эффектов превращения (если слотов мало, будет меньше дыма)
    while #fx < FX_N do
        if hologram.hologramsLeft() <= 4 then break end
        if not hologram.canSpawn() or quotaAverage() > quotaMax() * 0.6 then return end
        buildFx()
    end
    -- капли и кляксы для "какашек" ворона
    while #drops < POOP_DROPS do
        if hologram.hologramsLeft() <= 4 then break end
        if not hologram.canSpawn() or quotaAverage() > quotaMax() * 0.6 then return end
        buildDrop()
    end
    while #splats < POOP_SPLATS do
        if hologram.hologramsLeft() <= 4 then break end
        if not hologram.canSpawn() or quotaAverage() > quotaMax() * 0.6 then return end
        buildSplat()
    end
    -- перья и стая (если слотов мало, будет меньше)
    while #feathers < FEATHER_N do
        if hologram.hologramsLeft() <= 4 then break end
        if not hologram.canSpawn() or quotaAverage() > quotaMax() * 0.6 then return end
        buildFeather()
    end
    while birdI <= FLOCK_N * 3 do
        if hologram.hologramsLeft() <= 5 then break end
        if not hologram.canSpawn() or quotaAverage() > quotaMax() * 0.6 then return end
        buildBirdPart(math.ceil(birdI / 3), (birdI - 1) % 3 + 1)
        birdI = birdI + 1
    end
    hook.remove("think", "sr_build")
    showGroup("spider", false); showGroup("raven", false)
    HOLE_MAX = math.max(0, math.min(60, hologram.hologramsLeft() - 3))
    mover = detectMover()
    ready = true
    sendRoots(); sendState()
    print("[Паук/Ворон] Готово! B - паук, N - ворон, MOUSE5 - стены (паук) / залп перьев (ворон), SHIFT - ускорение, G - сесть на плечо (ворон), MOUSE4 - покакать (ворон), R - каркнуть (ворон) / зашипеть (паук), J - метки игроков.")
    print("[Паук/Ворон] Паук сам лезет на стену, если упереться в неё. На стене: SPACE - спрыгнуть, CTRL - отпустить.")
    if mover == "native" then
        print("[Паук/Ворон] Способ движения: noclip игрока (настоящее движение).")
    elseif mover == "carry" then
        print("[Паук/Ворон] Способ движения: перенос игрока скриптом (setPos).")
    else
        print("[Паук/Ворон] Серверу запрещено двигать игрока - зверь двигается виртуально, камера следует за ним.")
    end
    if mover == "native" and not canPos then
        print("[Паук/Ворон] Внимание: setPos запрещён, поэтому ползание по стенам и посадка ворона на землю отключены.")
    end
end)

------------------------------------------------------------------------------
elseif player() == owner() then -- КЛИЕНТ (только у владельца)
------------------------------------------------------------------------------

local K_B  = (KEY and KEY.B) or 12
local K_N  = (KEY and KEY.N) or 24
local K_M5 = (MOUSE and MOUSE.MOUSE5) or 111
local K_R  = (KEY and KEY.R) or 28 -- голос: ворон каркает, паук шипит
local K_G  = (KEY and KEY.G) or 17 -- ворон: сесть на плечо / слететь
local K_M4 = (MOUSE and MOUSE.MOUSE4) or 110

local mode, noclip = 0, false
local spiderRoot, ravenRoot
local camOk, hudWarned = false, false

-- Хук calcview в Starfall работает, только когда чип подключён к Starfall HUD.
-- Без этого камера остаётся обычной, поэтому включаем HUD сами.
local function ensureHud()
    local ok, err = pcall(enableHud, player(), true)
    if not ok and not hudWarned then
        hudWarned = true
        local txt = (type(err) == "table") and tostring(err.message or "?") or tostring(err)
        print("[Паук/Ворон] Не удалось включить Starfall HUD (" .. txt .. "): вид от третьего лица может не работать")
    end
end

local function send(k)
    net.start("sr_key")
    net.writeUInt(k, 3)
    net.send()
end

hook.add("inputPressed", "sr_keys", function(key)
    local typing = false
    pcall(function() typing = player():isTyping() end)
    if typing then return end
    if key == K_B then send(1)
    elseif key == K_N then send(2)
    elseif key == K_M5 then send(3)
    elseif key == K_G then send(4)
    elseif key == K_M4 then send(5)
    elseif key == K_R then send(6) end
end)

net.receive("sr_state", function()
    local old = mode
    mode = net.readUInt(2)
    noclip = net.readBool()
    net.readBool() -- виртуальный режим: камера теперь всегда от третьего лица
    net.readBool() -- паук на стене
    net.readBool() -- ворон на плече
    if mode ~= 0 then
        ensureHud()
        if old == 0 then
            camOk = false
            timer.simple(0.8, function()
                if mode ~= 0 and not camOk then
                    print("[Паук/Ворон] Вид от 3 лица не включился: у чипа нет права на смену вида (calcview) или не подключён Starfall HUD")
                end
            end)
        end
    end
end)

net.receive("sr_roots", function()
    net.readEntity(function(e) spiderRoot = e end)
    net.readEntity(function(e) ravenRoot = e end)
end)

-- камера от третьего лица: везде - на земле, на стене, в полёте, на плече
hook.add("calcview", "sr_cam", function(pos, ang, fov, znear, zfar)
    if mode == 0 then return end
    local root = (mode == 1) and spiderRoot or ravenRoot
    if not (root and root:isValid()) then return end
    local up = (mode == 1) and root:getUp() or Vector(0, 0, 1) -- на стене камера поднимается от её поверхности
    local target = root:getPos() + up * ((mode == 1) and CAM_UP_SPIDER or CAM_UP_RAVEN)
    local dist = (mode == 1) and CAM_DIST_SPIDER or CAM_DIST_RAVEN
    local origin = target - ang:getForward() * dist
    if not noclip then
        local tr = trace.line(target, origin, nil, 16395)
        if tr.Hit then origin = tr.HitPos + tr.HitNormal * 3 end -- не заходим в стены
    end
    camOk = true
    return { origin = origin, angles = ang, fov = fov, znear = znear, zfar = zfar }
end)

------------------------------------------------------------------------------
-- МЕТКИ ИГРОКОВ: маркеры над игроками (и NPC, если MCFG.NPC) в радиусе MCFG.RADIUS, видны и сквозь стены.
-- Показывают имя, здоровье и расстояние в метрах. Цель, ближайшая к прицелу, подсвечивается белым с уголками.
-- Список целей обновляется 3 раза в секунду, маркеры рисуются каждый кадр. Кнопка J - включить / отключить.
------------------------------------------------------------------------------
local MK = { list = {}, t = 0, origin = Vector(0, 0, 0), warned = false, on = MCFG.ON }

-- от чего считаем расстояние: от зверя (если он есть), иначе от игрока
local function mkOrigin()
    local root = (mode == 1) and spiderRoot or ravenRoot
    if root and root:isValid() then return root:getPos() end
    return player():getPos()
end

local function mkRefresh()
    local myIdx = player():entIndex()
    local origin = mkOrigin()
    local src
    if MCFG.NPC then src = find.inSphere(origin, MCFG.RADIUS) else src = find.allPlayers() end
    local list = {}
    for _, e in ipairs(src) do
        if e:isValid() and e:entIndex() ~= myIdx then
            local kind
            if e:isPlayer() then
                if MCFG.PLAYERS then kind = "player" end
            elseif MCFG.NPC and e:isNPC() then
                kind = "npc"
            end
            if kind and (e:getPos() - origin):getLength() <= MCFG.RADIUS then
                list[#list + 1] = { e = e, kind = kind }
            end
        end
    end
    MK.list, MK.origin = list, origin
end

hook.add("think", "sr_marks_think", function()
    if not MK.on or mode == 0 then return end
    local now = timer.curtime()
    if now < MK.t then return end
    MK.t = now + 0.33
    local ok, err = pcall(mkRefresh)
    if not ok and not MK.warned then
        MK.warned = true
        print("[Паук/Ворон] Метки игроков: не удалось получить список целей (" .. tostring(type(err) == "table" and err.message or err) .. ")")
    end
end)

-- кнопка J: включить / отключить метки
local K_J = (KEY and KEY.J) or 20
hook.add("inputPressed", "sr_marks_key", function(key)
    if key ~= K_J then return end
    local typing = false
    pcall(function() typing = player():isTyping() end)
    if typing then return end
    MK.on = not MK.on
    MK.t = 0 -- сразу обновить список целей
    print("[Паук/Ворон] Метки игроков: " .. (MK.on and "включены" or "отключены"))
end)

-- треугольник остриём вниз (остриё в точке x, y); рисуем дважды со сдвигом, чтобы линия была толще
local function mkTri(x, y, r)
    for dy = 0, 1 do
        render.drawLine(x - r, y - r + dy, x + r, y - r + dy)
        render.drawLine(x + r, y - r + dy, x, y + dy)
        render.drawLine(x, y + dy, x - r, y - r + dy)
    end
end

hook.add("drawhud", "sr_marks", function()
    if not MK.on or mode == 0 then return end
    local ok, err = pcall(function()
        local sw, sh = 1920, 1080
        local okR, rw, rh = pcall(render.getGameResolution)
        if not okR or not rw then okR, rw, rh = pcall(render.getResolution) end
        if okR and rw then sw, sh = rw, rh end
        local cx, cy = sw / 2, sh / 2

        local items, lock, lockD = {}, nil, 1e9
        for _, m in ipairs(MK.list) do
            local e = m.e
            if e:isValid() then
                local alive = true
                if m.kind == "player" then alive = e:isAlive() else alive = e:getHealth() > 0 end
                if alive then
                    local top = 72
                    pcall(function() top = e:obbMaxs().z end)
                    local pos = e:getPos() + Vector(0, 0, top + 12)
                    local sc = pos:toScreen()
                    if sc.visible then
                        local dist = (pos - MK.origin):getLength()
                        if dist <= MCFG.RADIUS then
                            local it = { e = e, kind = m.kind, x = sc.x, y = sc.y, dist = dist }
                            items[#items + 1] = it
                            local d = math.sqrt((sc.x - cx) ^ 2 + (sc.y - cy) ^ 2)
                            if d < 160 and d < lockD then lock, lockD = it, d end
                        end
                    end
                end
            end
        end

        render.setFont(render.getDefaultFont())
        for _, it in ipairs(items) do
            local locked = (it == lock)
            local r = math.max(7, math.min(15, 16 - it.dist / 700)) * (locked and 1.45 or 1)
            if locked then render.setColor(MCFG.COL_LOCK)
            elseif it.kind == "player" then render.setColor(MCFG.COL_PLAYER)
            else render.setColor(MCFG.COL_NPC) end
            local x, y = it.x, it.y
            mkTri(x, y, r)
            if locked then -- уголки вокруг цели у прицела
                local b, L = r * 1.9, r * 0.9
                for _, sx in ipairs({ -1, 1 }) do
                    for _, sy in ipairs({ -1, 1 }) do
                        local px, py = x + sx * b, (y - r) + sy * b
                        render.drawLine(px, py, px - sx * L, py)
                        render.drawLine(px, py, px, py - sy * L)
                    end
                end
            end
            local name = "?"
            pcall(function()
                if it.kind == "player" then name = it.e:getName()
                else name = (tostring(it.e:getClass()):gsub("^npc_", "")) end
            end)
            local hp = 0
            pcall(function() hp = math.max(0, math.floor(it.e:getHealth())) end)
            render.drawSimpleText(x, y - r * 2 - 3, name, 1, 4)
            render.drawSimpleText(x, y + 4, hp .. " HP  " .. math.floor(it.dist * 0.01905) .. " m", 1, 3)
        end
    end)
    if not ok and not MK.warned then
        MK.warned = true
        print("[Паук/Ворон] Метки игроков: ошибка рисования (" .. tostring(type(err) == "table" and err.message or err) .. ")")
    end
end)

fcInstall() -- перья залпа ворона (рисует клиент)

timer.simple(1.5, function()
    ensureHud()
    net.start("sr_hello")
    net.send()
end)

else -- КЛИЕНТЫ ОСТАЛЬНЫХ ИГРОКОВ: видят перья ворона (по данным сервера)
------------------------------------------------------------------------------

fcInstall()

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

