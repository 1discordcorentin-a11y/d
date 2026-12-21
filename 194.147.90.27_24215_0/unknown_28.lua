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

----------------------------------------------------------------
-- МЕНЮ ВЫБОРА ИГРОКА (клиент, видит только владелец чипа)
----------------------------------------------------------------
if CLIENT then
    if player() ~= owner() then return end

    local VISIBLE = 10                      -- сколько игроков видно без прокрутки
    local W, HEAD, ROW, PAD = 420, 52, 36, 10

    local menuOpen    = false
    local list        = {}
    local scroll      = 0
    local mouseWas    = false
    local nextRefresh = 0
    local lastWheel   = 0
    local L           = nil                 -- где меню на экране (заполняется при отрисовке)

    local fTitle = render.createFont("Roboto", 25, 800, true, false, false, false, 0, true)
    local fRow   = render.createFont("Roboto", 21, 500, true, false, false, false, 0, true)

    local C_BG     = Color(28, 12, 14, 240)
    local C_HEAD   = Color(118, 22, 30, 255)
    local C_GOLD   = Color(236, 190, 78, 255)
    local C_ROW    = Color(255, 240, 210, 18)
    local C_HOVER  = Color(236, 190, 78, 100)
    local C_TEXT   = Color(244, 232, 200, 255)
    local C_CLOSE  = Color(180, 26, 38, 255)
    local C_CLOSE2 = Color(240, 60, 70, 255)

    local function inside(mx, my, x, y, w, h)
        return mx ~= nil and mx >= x and mx < x + w and my >= y and my < y + h
    end

    local function clampScroll()
        scroll = math.max(0, math.min(scroll, math.max(0, #list - VISIBLE)))
    end

    local function refresh()
        list = {}
        for _, p in ipairs(find.allPlayers()) do
            if p:isValid() and p ~= owner() then
                list[#list + 1] = { ply = p, name = p:getName() }
            end
        end
        table.sort(list, function(a, b) return a.name:lower() < b.name:lower() end)
        clampScroll()
    end

    local function openMenu()
        if menuOpen then return end
        enableHud(nil, true)                -- без HUD курсор и отрисовка не работают
        input.enableCursor(true)
        menuOpen, scroll, mouseWas, L = true, 0, false, nil
        nextRefresh = 0
        refresh()
    end

    local function closeMenu()
        if not menuOpen then return end
        menuOpen = false
        input.enableCursor(false)
    end

    local function click()
        if not L then return end
        local mx, my = input.getCursorPos()

        if inside(mx, my, L.x + 10, L.y + 10, 32, 32) then
            closeMenu()
            return
        end

        local top = L.y + HEAD + PAD
        for i = 1, VISIBLE do
            local e = list[i + scroll]
            if e and inside(mx, my, L.x + PAD, top + (i - 1) * ROW, L.rw, ROW - 4) then
                if e.ply:isValid() then
                    net.start("book_go")
                    net.writeEntity(e.ply)
                    net.send()
                    closeMenu()
                end
                return
            end
        end
    end

    net.receive("book_menu", function()
        openMenu()
    end)

    hook.add("think", "book_menu_think", function()
        if not menuOpen then return end

        if timer.curtime() >= nextRefresh then
            nextRefresh = timer.curtime() + 0.5   -- кто-то зашёл / вышел
            refresh()
        end

        -- клик срабатывает при отпускании ЛКМ
        local down = input.isMouseDown(MOUSE.MOUSE1)
        if mouseWas and not down then click() end
        mouseWas = down
    end)

    hook.add("mouseWheeled", "book_menu_wheel", function(delta)
        if not menuOpen or delta == 0 then return end
        local now = timer.systime()
        if now - lastWheel < 0.02 then return end   -- защита от двойного срабатывания
        lastWheel = now
        scroll = scroll + (delta > 0 and -1 or 1)
        clampScroll()
    end)

    -- пока меню открыто, колесо не переключает оружие
    hook.add("inputBindPressed", "book_menu_bind", function(bind)
        if menuOpen and (bind == "invprev" or bind == "invnext") then return true end
    end)

    hook.add("huddisconnected", "book_menu_hud", function()
        menuOpen = false
    end)

    hook.add("drawhud", "book_menu_draw", function()
        if not menuOpen then return end

        local sw, sh   = render.getResolution()
        local rows     = math.max(1, math.min(VISIBLE, #list))
        local scrolls  = #list > VISIBLE
        local h        = HEAD + rows * ROW + PAD * 2
        local x, y     = math.floor((sw - W) / 2), math.floor((sh - h) / 2)
        local rw       = W - PAD * 2 - (scrolls and 12 or 0)
        local mx, my   = input.getCursorPos()
        L = { x = x, y = y, rw = rw }

        -- фон и рамка
        render.setColor(C_GOLD)
        render.drawRoundedBox(10, x - 2, y - 2, W + 4, h + 4)
        render.setColor(C_BG)
        render.drawRoundedBox(8, x, y, W, h)
        render.setColor(C_HEAD)
        render.drawRoundedBox(6, x + 4, y + 4, W - 8, HEAD - 4)

        -- крестик слева сверху
        render.setColor(inside(mx, my, x + 10, y + 10, 32, 32) and C_CLOSE2 or C_CLOSE)
        render.drawRoundedBox(6, x + 10, y + 10, 32, 32)
        render.setFont(fTitle)
        render.setColor(C_TEXT)
        render.drawSimpleText(x + 26, y + 26, "X", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
        render.drawSimpleText(x + W / 2, y + 26, "Телепорт к игроку", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)

        -- список
        render.setFont(fRow)
        local top = y + HEAD + PAD

        if #list == 0 then
            render.drawSimpleText(x + W / 2, top + ROW / 2, "Кроме тебя никого нет", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
            return
        end

        for i = 1, rows do
            local e = list[i + scroll]
            if e then
                local ry = top + (i - 1) * ROW
                render.setColor(inside(mx, my, x + PAD, ry, rw, ROW - 4) and C_HOVER or C_ROW)
                render.drawRoundedBox(6, x + PAD, ry, rw, ROW - 4)

                -- длинные ники обрезаются по краю строки
                render.enableScissorRect(x + PAD, ry, x + PAD + rw - 8, ry + ROW - 4)
                render.setColor(C_TEXT)
                render.drawSimpleText(x + PAD + 12, ry + (ROW - 4) / 2, e.name, TEXT_ALIGN.LEFT, TEXT_ALIGN.CENTER)
                render.disableScissorRect()
            end
        end

        -- полоса прокрутки
        if scrolls then
            local trackH = rows * ROW - 4
            local thumbH = math.max(24, trackH * VISIBLE / #list)
            local ty     = top + (trackH - thumbH) * scroll / (#list - VISIBLE)
            render.setColor(C_ROW)
            render.drawRect(x + W - PAD - 6, top, 6, trackH)
            render.setColor(C_GOLD)
            render.drawRect(x + W - PAD - 6, ty, 6, thumbH)
        end
    end)

    return -- всё, что ниже, выполняется только на сервере
end

----------------------------------------------------------------
-- НАСТРОЙКИ
----------------------------------------------------------------
local COMMAND      = "/go"   -- команда в чате:  /go <имя игрока>, просто /go - меню
local HIDE_COMMAND = true    -- прятать команду из чата

local MODEL        = "models/holograms/cube.mdl"
local CUBE         = 12      -- сторона куба при scale = 1 (юниты). Если всё вышло в 12 раз мельче/крупнее - поменяй

local HOLO_LIMIT   = 200     -- лимит голограмм
local HOLO_MARGIN  = 7       -- запас до лимита (итого создаётся ~193)
local PAGE_STRIDE  = 1       -- страницы обновляются раз в N тиков (1 = плавнее, но тяжелее для CPU)

local BOOK_SCALE   = 0.6     -- РАЗМЕР КНИГИ (1 = крупная, 0.6 = по умолчанию, 0.4 = совсем маленькая)
                         -- можно менять прямо в игре: /gosize 0.8
local BOOK_DIST    = 48      -- расстояние от тебя до книги
local BOOK_Z       = 38      -- высота центра книги над полом
local BOOK_TILT    = -18     -- наклон книги (минус = смотрит вверх на тебя)
local VORTEX_Z     = 38      -- высота центра вихря из страниц

local LEAVES_FROM  = 5       -- листьев там, где ты стоял
local LEAVES_TO    = 6       -- листьев там, куда ты прилетел

-- Таймлайн (секунды от команды). Телепорт происходит в comp1
local TL = {
    assemble = 1.0,   -- книга собралась из кубиков
    open0    = 1.3,   -- обложка начинает открываться
    open1    = 2.5,   -- обложка открыта
    light0   = 1.9,   -- из книги бьёт свет
    burst0   = 2.8,   -- страницы начинают вылетать
    burstLen = 1.2,   -- за сколько секунд вылетают все
    spot     = 6.2,   -- поиск свободного места рядом с целью
    comp0    = 6.6,   -- начало сжатия
    comp1    = 7.3,   -- ТЕЛЕПОРТ
    leafLife = 7.0,   -- через сколько после телепорта листья начинают таять
}

-- Звуки (стандартные HL2/GMod). Не нравится - меняй пути
local SND = {
    appear = "weapons/physcannon/energy_sing_flyby1.wav",
    thud   = "physics/wood/wood_crate_impact_hard2.wav",
    creak  = "ambient/materials/wood_creak1.wav",
    light  = "ambient/energy/force_field_loop1.wav",
    burst  = "weapons/physcannon/energy_sing_explosion2.wav",
    wind   = "ambient/wind/windgust_strong.wav",
    suck   = "ambient/levels/labs/teleport_preblast_suckin1.wav",
    slam   = "physics/wood/wood_crate_impact_hard3.wav",
    tp     = "ambient/levels/labs/teleport_postblast_thunder1.wav",
    rustle = "physics/cardboard/cardboard_box_impact_soft2.wav",
}

local HULL_MIN, HULL_MAX = Vector(-17, -17, 0), Vector(17, 17, 73) -- размер игрока

----------------------------------------------------------------
-- ПРОСТЫЕ СТРОКОВЫЕ ФУНКЦИИ (без шаблонов: на сервере они ограничены)
----------------------------------------------------------------
local function trim(s)
    local a, b = 1, #s
    while a <= b and s:sub(a, a) == " " do a = a + 1 end
    while b >= a and s:sub(b, b) == " " do b = b - 1 end
    return s:sub(a, b)
end

local function contains(hay, needle)
    local n = #needle
    if n == 0 then return true end
    for i = 1, #hay - n + 1 do
        if hay:sub(i, i + n - 1) == needle then return true end
    end
    return false
end

----------------------------------------------------------------
-- ТЕЛЕПОРТ (механика из Goto123): поиск игрока и свободного места рядом
----------------------------------------------------------------
local function findPlayer(name)
    name = name:lower()
    local partial
    for _, p in ipairs(find.allPlayers()) do
        local n = p:getName():lower()
        if n == name then return p end
        if not partial and contains(n, name) then partial = p end
    end
    return partial
end

local function isFree(pos, filter)
    local tr = trace.hull(pos, pos, HULL_MIN, HULL_MAX, filter, MASK.PLAYERSOLID)
    return not tr.StartSolid and not tr.Hit
end

local function findSpot(target)
    local tpos    = target:getPos()
    local filter  = { owner(), target }
    local baseYaw = target:getEyeAngles().y
    local offsets = { 0, 45, -45, 90, -90, 135, -135, 180 }

    for _, radius in ipairs({ 80, 110, 140, 180, 240, 300 }) do
        for _, off in ipairs(offsets) do
            local a    = math.rad(baseYaw + off)
            local flat = tpos + Vector(math.cos(a), math.sin(a), 0) * radius

            -- ищем пол под точкой
            local down = trace.line(flat + Vector(0, 0, 50), flat - Vector(0, 0, 120), filter, MASK.PLAYERSOLID)
            if down.Hit and not down.StartSolid and down.HitNormal.z > 0.7 then
                local pos = down.HitPos + Vector(0, 0, 1)
                if math.abs(pos.z - tpos.z) < 60 and isFree(pos, filter) then
                    -- между игроком и точкой не должно быть стены/пропа
                    local los = trace.line(tpos + Vector(0, 0, 40), pos + Vector(0, 0, 40), filter, MASK.PLAYERSOLID)
                    if not los.Hit then return pos end
                end
            end
        end
    end
    return nil
end

local function groundZ(pos, ignore)
    local tr = trace.line(pos + Vector(0, 0, 8), pos - Vector(0, 0, 400), ignore, MASK.PLAYERSOLID)
    if tr.Hit and not tr.StartSolid then return tr.HitPos.z end
    return pos.z
end

----------------------------------------------------------------
-- МАТЕМАТИКА
----------------------------------------------------------------
local TAU  = math.pi * 2
local SEED = 0

-- детерминированный "рандом" 0..1 (чтобы не зависеть от math.random)
local function hr(i, k)
    local x = math.sin(i * 12.9898 + k * 78.233 + SEED) * 43758.5453
    return x - math.floor(x)
end

local function sat(x)
    if x < 0 then return 0 elseif x > 1 then return 1 end
    return x
end

local function lerp(a, b, t) return a + (b - a) * t end
local function easeOut(x) x = sat(x) return 1 - (1 - x) ^ 3 end
local function easeIn(x) x = sat(x) return x * x * x end
local function easeInOut(x)
    x = sat(x)
    if x < 0.5 then return 4 * x * x * x end
    return 1 - (-2 * x + 2) ^ 3 / 2
end

----------------------------------------------------------------
-- КНИГА: описание деталей (каждая деталь = один кубик-голограмма)
-- grp 0 - неподвижная часть, grp 1 - передняя обложка (вращается вокруг корешка)
-- Оси книги: X - толщина (к тебе), Y - ширина (влево), Z - высота
----------------------------------------------------------------
local GOLD   = Color(236, 190, 78)
local LEATH  = Color(118, 22, 30)
local LEATH2 = Color(88, 15, 22)
local PAPER  = Color(244, 232, 200)
local RIBBON = Color(180, 26, 38)
local NAVY   = Color(24, 30, 78)
local GEM    = Color(140, 225, 255)
local SHINY  = "models/shiny"
local FLAT   = "models/debug/debugwhite"

local DEFS = {}
local function def(name, grp, px, py, pz, sx, sy, sz, col, mat, roll, bright)
    DEFS[#DEFS + 1] = {
        name = name, grp = grp,
        pos = Vector(px, py, pz),
        ang = Angle(0, 0, roll or 0),
        scale = Vector(sx, sy, sz) / CUBE,
        col = col, mat = mat, bright = bright,
    }
end

local T, C, WC, HC = 8, 1.4, 32, 44     -- толщина блока, толщина обложки, ширина и высота обложки
local OX = T / 2 + C                    -- внешняя поверхность передней обложки
local OPEN_ANG = 176                    -- на сколько градусов открывается обложка

-- неподвижная часть
def("back",   0, -(T / 2 + C / 2), 0, 0,  C, WC, HC, LEATH, FLAT)
def("spine",  0, 0, -WC / 2 + 0.3, 0,     T + 2 * C + 0.2, 1.6, HC, LEATH2, FLAT)
def("band1",  0, 0, -WC / 2 - 0.3, -15,   T + 2 * C + 1, 2.2, 1.7, GOLD, SHINY)
def("band2",  0, 0, -WC / 2 - 0.3, 0,     T + 2 * C + 1, 2.2, 1.7, GOLD, SHINY)
def("band3",  0, 0, -WC / 2 - 0.3, 15,    T + 2 * C + 1, 2.2, 1.7, GOLD, SHINY)
def("rstack", 0, -2, 0.9, 0,              4, 29, 41, PAPER, FLAT)
def("ribbon", 0, 0.15, 2, -2,             0.3, 1.6, 50, RIBBON, FLAT)

-- передняя обложка (координаты относительно корешка-петли)
def("cover",  1, T / 2 + C / 2, WC / 2, 0,    C, WC, HC, LEATH, FLAT)
def("lstack", 1, 2, WC / 2 + 0.9, 0,          4, 29, 41, PAPER, FLAT)

-- золотая рамка и уголки
local m, fz = 2.6, 19.2
def("fTop", 1, OX + 0.25, WC / 2, fz,         0.5, WC - 2 * m, 1, GOLD, SHINY)
def("fBot", 1, OX + 0.25, WC / 2, -fz,        0.5, WC - 2 * m, 1, GOLD, SHINY)
def("fL",   1, OX + 0.25, m, 0,               0.5, 1, 2 * fz, GOLD, SHINY)
def("fR",   1, OX + 0.25, WC - m, 0,          0.5, 1, 2 * fz, GOLD, SHINY)
def("c1",   1, OX + 0.45, m, fz,              0.9, 3.4, 3.4, GOLD, SHINY)
def("c2",   1, OX + 0.45, m, -fz,             0.9, 3.4, 3.4, GOLD, SHINY)
def("c3",   1, OX + 0.45, WC - m, fz,         0.9, 3.4, 3.4, GOLD, SHINY)
def("c4",   1, OX + 0.45, WC - m, -fz,        0.9, 3.4, 3.4, GOLD, SHINY)

-- эмблема: ромб, тёмный ромб, камень, 4 наконечника, 4 луча к рамке
def("dia1", 1, OX + 0.4, WC / 2, 0,           0.8, 9, 9, GOLD, SHINY, 45)
def("dia2", 1, OX + 0.9, WC / 2, 0,           0.6, 6, 6, NAVY, FLAT, 45)
def("gem",  1, OX + 1.3, WC / 2, 0,           0.8, 2.8, 2.8, GEM, FLAT, 45, true)
local tip = 6.8
def("tipL", 1, OX + 0.7, WC / 2 - tip, 0,     1, 2, 2, GOLD, SHINY, 45)
def("tipR", 1, OX + 0.7, WC / 2 + tip, 0,     1, 2, 2, GOLD, SHINY, 45)
def("tipU", 1, OX + 0.7, WC / 2, tip,         1, 2, 2, GOLD, SHINY, 45)
def("tipD", 1, OX + 0.7, WC / 2, -tip,        1, 2, 2, GOLD, SHINY, 45)
local ry0, ry1 = m + 0.5, WC / 2 - tip - 1
local rz0, rz1 = tip + 1, fz - 0.5
def("rayL", 1, OX + 0.2, (ry0 + ry1) / 2, 0,          0.4, ry1 - ry0, 0.5, GOLD, SHINY)
def("rayR", 1, OX + 0.2, WC - (ry0 + ry1) / 2, 0,     0.4, ry1 - ry0, 0.5, GOLD, SHINY)
def("rayU", 1, OX + 0.2, WC / 2, (rz0 + rz1) / 2,     0.4, 0.5, rz1 - rz0, GOLD, SHINY)
def("rayD", 1, OX + 0.2, WC / 2, -(rz0 + rz1) / 2,    0.4, 0.5, rz1 - rz0, GOLD, SHINY)

----------------------------------------------------------------
-- ПУЛ ГОЛОГРАММ (создаётся один раз при запуске чипа и переиспользуется)
-- книга 28 + лучи 12 + ядро 1 + вспышки 2 + страницы (остальное до лимита)
----------------------------------------------------------------
local NB     = 12
local FIXED  = #DEFS + NB + 3
local NPAGES = math.max(0, math.min(HOLO_LIMIT - FIXED - HOLO_MARGIN, hologram.hologramsLeft() - FIXED))
local NLEAF  = LEAVES_FROM + LEAVES_TO

local HID        = Vector(0.001, 0.001, 0.001)
local PAGE_SCALE = Vector(8, 6, 0.3) / CUBE
local PAPER_COLS = { { 244, 232, 200 }, { 232, 214, 168 }, { 250, 244, 226 }, { 222, 198, 150 } }

local P = { parts = {}, byName = {}, beams = {}, pages = {}, flash = {}, core = nil }
local POOL_READY = false
local bookScale  = BOOK_SCALE   -- текущий размер (меняется командой /gosize)
local A          = nil     -- текущая анимация
local pending    = false
local tickN      = 0
local hideQ      = {}

local queue, qi = {}, 1
for _, d in ipairs(DEFS) do queue[#queue + 1] = { kind = "part", d = d } end
for i = 1, NB do queue[#queue + 1] = { kind = "beam", i = i } end
queue[#queue + 1] = { kind = "core" }
queue[#queue + 1] = { kind = "flash", i = 1 }
queue[#queue + 1] = { kind = "flash", i = 2 }
for i = 1, NPAGES do queue[#queue + 1] = { kind = "page", i = i } end

local function spawnTask(tk)
    local h = hologram.create(chip():getPos() + Vector(0, 0, 10), Angle(0, 0, 0), MODEL, HID)
    local k = tk.kind

    if k == "part" then
        local d = tk.d
        h:setMaterial(d.mat)
        h:setColor(d.col)
        if d.bright then h:suppressEngineLighting(true) end
        local e = { h = h, d = d, shown = false }
        P.parts[#P.parts + 1] = e
        P.byName[d.name] = e

    elseif k == "beam" then
        local i = tk.i
        h:setMaterial(FLAT)
        h:setColor(Color(255, 236, 160, 105))
        h:suppressEngineLighting(true)
        P.beams[i] = {
            h = h, shown = false,
            az  = hr(i, 50) * TAU,
            al  = math.rad(6 + 38 * hr(i, 51)),
            len = 55 + 70 * hr(i, 52),
            wid = 0.9 + 2.0 * hr(i, 53),
            dir = hr(i, 54) > 0.5 and 0.7 or -0.7,
        }

    elseif k == "core" then
        h:setMaterial(FLAT)
        h:setColor(Color(255, 250, 220, 190))
        h:suppressEngineLighting(true)
        P.core = { h = h, shown = false }

    elseif k == "flash" then
        h:setMaterial(FLAT)
        h:setColor(Color(255, 250, 235, 230))
        h:suppressEngineLighting(true)
        P.flash[tk.i] = { h = h, on = false }

    else -- page
        local c = PAPER_COLS[math.floor(hr(tk.i, 20) * 4) + 1]
        h:setMaterial(FLAT)
        h:setColor(Color(c[1], c[2], c[3], 255))
        P.pages[#P.pages + 1] = { h = h, shown = false, r = c[1], g = c[2], b = c[3] }
    end
end

----------------------------------------------------------------
-- ОЧЕРЕДЬ СКРЫТИЯ (чтобы не прятать сотню голограмм за один тик)
----------------------------------------------------------------
local function queueHide(h)
    hideQ[#hideQ + 1] = h
end

local function flushHide(limit)
    local n = 0
    while #hideQ > 0 and n < limit do
        local h = table.remove(hideQ)
        if h:isValid() then h:setScale(HID) end
        n = n + 1
    end
end

----------------------------------------------------------------
-- ЗВУК
----------------------------------------------------------------
local function sfx(ent, path, vol, pitch, life)
    if not ent or not ent:isValid() then return nil end
    local ok, s = pcall(sound.create, ent, path)
    if not ok or not s then return nil end
    pcall(function()
        if pitch then s:setPitch(pitch) end
        if vol then s:setVolume(vol) end
        s:play()
    end)
    if life then
        timer.simple(life, function()
            pcall(function() s:stop() s:destroy() end)
        end)
    end
    return s
end

local function stopLight()
    if A and A.lightSnd then
        local s = A.lightSnd
        A.lightSnd = nil
        pcall(function() s:stop() s:destroy() end)
    end
end

----------------------------------------------------------------
-- ОБЩИЕ ФУНКЦИИ АНИМАЦИИ
----------------------------------------------------------------
local function hideEverything()
    stopLight()
    for _, e in ipairs(P.parts) do
        if e.shown then e.shown = false queueHide(e.h) end
    end
    for _, b in ipairs(P.beams) do
        if b.shown then b.shown = false queueHide(b.h) end
    end
    for _, pg in ipairs(P.pages) do
        if pg.shown then pg.shown = false queueHide(pg.h) end
    end
    if P.core.shown then P.core.shown = false queueHide(P.core.h) end
    for _, f in ipairs(P.flash) do
        if f.on then f.on = false queueHide(f.h) end
    end
end

local function abortAnim()
    if not A then return end
    hideEverything()
    A = nil
    pending = false
end

local function finishAnim()
    if A and A.leaves then
        for _, lf in ipairs(A.leaves) do
            local pg = P.pages[lf.idx]
            pg.h:setColor(Color(pg.r, pg.g, pg.b, 255))
        end
    end
    if P.byName.gem then P.byName.gem.h:setColor(GEM) end
    hideEverything()
    A = nil
    pending = false
end

local function prepareSpot()
    local tgt = A.target
    if tgt and tgt:isValid() then
        A.spot    = findSpot(tgt)
        A.spotFor = tgt:getPos()
    end
end

-- листок (одна из страниц пула), падающий вниз
local function makeLeaf(idx, k, c, fz, burst)
    local function r(n) return hr(idx * 7 + k, 60 + n) end
    local lf = { idx = idx, floor = fz, landed = false }

    if burst then
        -- там, куда прилетели: листья разлетаются от тебя и плавно опускаются
        local a  = (k / LEAVES_TO) * TAU + r(1)
        local sp = 70 + 45 * r(2)
        lf.p0    = c + Vector(0, 0, 46 + 14 * r(3))
        lf.vx    = math.cos(a) * sp
        lf.vy    = math.sin(a) * sp
        lf.vz    = 38 + 40 * r(4)
        lf.drag  = 3.0
        lf.delay = 0.3 * r(5)
    else
        -- там, где стоял: листья медленно падают с высоты
        lf.p0    = c + Vector((r(1) - 0.5) * 44, (r(2) - 0.5) * 44, 58 + 40 * r(3))
        lf.vx    = (r(4) - 0.5) * 20
        lf.vy    = (r(5) - 0.5) * 20
        lf.vz    = 0
        lf.drag  = 2.0
        lf.delay = 0.25 * r(6)
    end

    lf.fall = 20 + 9 * r(7)        -- скорость падения (юн/сек)
    lf.sa   = 9 + 9 * r(8)         -- амплитуда качания
    lf.sf   = 1.7 + 1.1 * r(9)     -- частота качания
    lf.sph  = r(10) * TAU
    lf.ff   = 2.2 + 1.5 * r(11)    -- частота кувырканий
    lf.yaw  = r(12) * 360
    lf.yr   = (r(13) - 0.5) * 140
    lf.lang = Angle((r(14) - 0.5) * 14, r(12) * 360, (r(15) - 0.5) * 14)

    local pg = P.pages[idx]
    pg.h:setPos(lf.p0)
    pg.h:setAngles(Angle(0, lf.yaw, 0))
    pg.shown = true
    return lf
end

-- ТЕЛЕПОРТ (берём место и сам setPos из Goto123)
local function doTeleport()
    local ply  = owner()
    local from = ply:getPos()
    local tgt  = A.target
    local to

    if tgt and tgt:isValid() then
        local spot = A.spot
        if not spot or (A.spotFor and tgt:getPos():getDistance(A.spotFor) > 150) then
            spot = findSpot(tgt)
        end
        spot = spot or tgt:getPos()   -- если рядом нет места - прямо в игрока
        ply:setPos(spot)
        to = ply:getPos()
    else
        print("Игрок уже вышел")
    end

    A.stage = 2
    A.tTp   = timer.curtime()
    A.from  = from
    A.to    = to

    -- книга и ядро исчезают, оставшиеся страницы тоже (кроме тех, что станут листьями)
    for _, e in ipairs(P.parts) do
        if e.shown then e.shown = false queueHide(e.h) end
    end
    for _, b in ipairs(P.beams) do
        if b.shown then b.shown = false queueHide(b.h) end
    end
    if P.core.shown then P.core.shown = false queueHide(P.core.h) end
    for i, pg in ipairs(P.pages) do
        if i > NLEAF and pg.shown then pg.shown = false queueHide(pg.h) end
    end

    -- листья
    local leaves = {}
    local fz0 = groundZ(from, ply)
    for k = 1, LEAVES_FROM do
        leaves[#leaves + 1] = makeLeaf(k, k, from, fz0, false)
    end
    if to then
        for k = 1, LEAVES_TO do
            leaves[#leaves + 1] = makeLeaf(LEAVES_FROM + k, k, to, to.z, true)
        end
    else
        for k = 1, LEAVES_TO do
            local pg = P.pages[LEAVES_FROM + k]
            if pg and pg.shown then pg.shown = false queueHide(pg.h) end
        end
    end
    A.leaves = leaves

    -- вспышки
    A.fromC = from + Vector(0, 0, VORTEX_Z)
    P.flash[1].h:setPos(A.fromC)
    sfx(P.flash[1].h, SND.tp, 1, 110, 4)
    if to then
        A.toC = to + Vector(0, 0, VORTEX_Z)
        P.flash[2].h:setPos(A.toC)
        sfx(P.flash[2].h, SND.tp, 0.9, 100, 4)
        sfx(P.flash[2].h, SND.rustle, 0.7, 120, 2)
    end
end

----------------------------------------------------------------
-- ЭТАП 1: сборка книги, открытие, свет, вихрь из страниц, сжатие
----------------------------------------------------------------
local function pageUpdate(i, t, ctx)
    local p  = A.pp[i]
    local pg = P.pages[i]
    local tr = TL.burst0 + p.rel
    if t < tr or p.done then return end

    local first = not pg.shown
    if not first and (tickN + i) % PAGE_STRIDE ~= 0 then return end

    -- вихрь вокруг игрока
    local ec  = easeIn(ctx.cc)
    local th  = p.ph + p.w * t + p.w * 5 * ec
    local rr  = p.r + p.ra * math.sin(p.rf * t + p.ph)
    local f   = 1 - easeIn(ctx.cc * (1 + p.cs))
    local ox  = rr * math.cos(th) * f
    local oy  = rr * math.sin(th) * f
    local oz  = (p.h + 7 * math.sin(1.7 * t + p.ph * 2)) * f
    local target = Vector(ctx.Cc.x + ox, ctx.Cc.y + oy, ctx.Cc.z + oz)

    local pos = target
    local rollExtra = 0
    local s = sat((t - tr) / 0.85)
    if s < 1 then
        -- вылет из книги по дуге
        local e   = easeOut(s)
        local src = ctx.base + ctx.left * (p.sy * ctx.bs) + ctx.up * (p.sz * ctx.bs)
        local arc = math.sin(s * math.pi)
        pos = src + (target - src) * e + ctx.fwd * (45 * arc) + Vector(0, 0, 22 * arc)
        rollExtra = (1 - e) * 540
    end

    local ang = Angle(p.pt * math.sin(p.rf * t + p.ph), math.deg(th) + 90, p.spin * t + rollExtra)
    pg.h:setPos(pos)
    pg.h:setAngles(ang)
    if first then
        pg.h:setScale(PAGE_SCALE)
        pg.shown = true
    end

    if f <= 0 then
        p.done = true
        if i > NLEAF then
            pg.shown = false
            queueHide(pg.h)
        end
    end
end

local function stage1(t, ply)
    local pos0 = ply:getPos()
    local Cc   = pos0 + Vector(0, 0, VORTEX_Z)
    local cc   = sat((t - TL.comp0) / (TL.comp1 - TL.comp0))   -- сжатие 0..1
    local ec   = easeIn(cc)

    -- угол открытия обложки
    local th
    if t < TL.comp0 then
        th = OPEN_ANG * easeInOut((t - TL.open0) / (TL.open1 - TL.open0))
    else
        local c = sat((t - TL.comp0) / 0.42)
        th = OPEN_ANG * (1 - c * c)          -- захлопывается всё быстрее
    end

    -- положение и ориентация книги
    local anchor = pos0 + A.off + Vector(0, 0, 1.6 * math.sin(t * 2.2))
    anchor = anchor + (Cc - anchor) * ec     -- при сжатии книга летит к тебе
    local bAng  = Angle(A.bookAng.p, A.bookAng.y + 540 * ec, A.bookAng.r)
    local fwdB  = bAng:getForward()
    local leftB = bAng:getRight() * -1
    local upB   = bAng:getUp()
    local bs    = A.bs
    local yc    = -(WC / 2) * bs * (th / 180)     -- центр раскрытой книги смещается к корешку
    local oW    = anchor + leftB * (-yc)

    -- детали книги
    local hinge    = Vector(0, -WC / 2 * bs, 0)
    local coverAng = Angle(0, -th, 0)
    for k, e in ipairs(P.parts) do
        local d = e.d
        local wp, wa
        if d.grp == 0 then
            wp, wa = localToWorld(d.pos * bs, d.ang, oW, bAng)
        else
            local bp, ba = localToWorld(d.pos * bs, d.ang, hinge, coverAng)
            wp, wa = localToWorld(bp, ba, oW, bAng)
        end

        local show = true
        if t < TL.assemble then
            -- книга собирается из разлетевшихся кубиков
            local pd = A.pd[k]
            if t < pd then
                show = false
            else
                local f  = 1 - easeOut((t - pd) / 0.55)
                local sp = A.spin[k]
                wp = wp + A.fly[k] * f
                wa = Angle(wa.p + sp.p * f, wa.y + sp.y * f, wa.r + sp.r * f)
            end
        end

        if show then
            e.h:setPos(wp)
            e.h:setAngles(wa)
            if not e.shown then
                e.h:setScale(d.scale * bs)
                e.shown = true
            end
        end
    end

    -- свет из книги
    local base = anchor + fwdB * (1.5 * bs)
    local lk   = 0.5 + 0.5 * bs   -- свет уменьшается слабее, чем книга
    local li   = easeOut((t - TL.light0) / 0.7) * (1 - sat((t - TL.comp0) / 0.4))
    if li > 0.001 then
        for i, bm in ipairs(P.beams) do
            local az = bm.az + t * bm.dir
            local al = bm.al + 0.05 * math.sin(t * 4 + i)
            local dl = Vector(math.cos(al), math.sin(al) * math.cos(az), math.sin(al) * math.sin(az))
            local wd = localToWorld(dl, Angle(0, 0, 0), Vector(0, 0, 0), bAng)
            local len = bm.len * lk * li * (0.82 + 0.18 * math.sin(t * 8 + i * 1.7))
            local wid = bm.wid * lk * (0.6 + 0.4 * li)
            bm.h:setPos(base + wd * (len / 2))
            bm.h:setAngles(wd:getAngle())
            bm.h:setScale(Vector(len, wid, wid) / CUBE)
            bm.shown = true
        end
        local cs = (6 + 3 * math.sin(t * 11)) * bs * (0.4 + 0.6 * li)
        P.core.h:setPos(base)
        P.core.h:setAngles(Angle(t * 140, t * 95, t * 60))
        P.core.h:setScale(Vector(cs, cs, cs) / CUBE)
        P.core.shown = true
    elseif t > TL.light0 and P.core.shown then
        P.core.shown = false
        queueHide(P.core.h)
        for _, bm in ipairs(P.beams) do
            if bm.shown then bm.shown = false queueHide(bm.h) end
        end
    end

    -- страницы
    local ctx = A.ctx
    ctx.Cc, ctx.base, ctx.left, ctx.up, ctx.fwd, ctx.cc, ctx.bs = Cc, base, leftB, upB, fwdB, cc, bs
    for i = 1, #P.pages do
        pageUpdate(i, t, ctx)
    end
end

----------------------------------------------------------------
-- ЭТАП 2: вспышки, столб света, падающие листья
----------------------------------------------------------------
local function flashUpdate(fl, pos, ts)
    local f = ts / 0.5
    if f >= 1 then
        if fl.on then
            fl.on = false
            queueHide(fl.h)
        end
        return
    end
    local size = lerp(35, 170, easeOut(f))
    local a    = math.floor(235 * (1 - f) ^ 1.6)
    fl.h:setPos(pos)
    fl.h:setAngles(Angle(ts * 200, ts * 140, ts * 90))
    fl.h:setScale(Vector(size, size, size) / CUBE)
    fl.h:setColor(Color(255, 250, 235, a))
    fl.on = true
end

local function stage2(ts)
    if A.fromC then flashUpdate(P.flash[1], A.fromC, ts) end
    if A.toC   then flashUpdate(P.flash[2], A.toC, ts) end

    -- короткий столб света там, куда прилетели
    if A.to then
        local pf = easeOut(ts / 0.22) * (1 - easeIn((ts - 0.3) / 0.5))
        if pf > 0.01 then
            for i = 1, 8 do
                local bm  = P.beams[i]
                local az  = i / 8 * TAU + ts * 3
                local len = 125 * pf * (0.7 + 0.3 * hr(i, 70))
                local wid = 2.6 * (0.5 + 0.5 * pf)
                bm.h:setPos(A.to + Vector(math.cos(az) * 8, math.sin(az) * 8, len / 2))
                bm.h:setAngles(Angle(-90, 0, 0))
                bm.h:setScale(Vector(len, wid, wid) / CUBE)
                bm.shown = true
            end
            A.pillar = true
        elseif A.pillar then
            A.pillar = false
            for i = 1, 8 do
                P.beams[i].shown = false
                queueHide(P.beams[i].h)
            end
        end
    end

    -- листья
    for _, lf in ipairs(A.leaves) do
        local tl = ts - lf.delay
        if tl >= 0 and not lf.landed then
            local pg = P.pages[lf.idx]
            local ex = (1 - math.exp(-lf.drag * tl)) / lf.drag
            local x  = lf.p0.x + lf.vx * ex + (math.sin(tl * lf.sf + lf.sph) - math.sin(lf.sph)) * lf.sa
            local y  = lf.p0.y + lf.vy * ex + (math.cos(tl * lf.sf + lf.sph) - math.cos(lf.sph)) * lf.sa * 0.7
            local z  = lf.p0.z + lf.vz * ex - lf.fall * tl
            if z <= lf.floor + 0.4 then
                lf.landed = true
                pg.h:setPos(Vector(x, y, lf.floor + 0.4))
                pg.h:setAngles(lf.lang)
                if lf.idx % 3 == 0 then sfx(pg.h, SND.rustle, 0.35, 140, 1.5) end
            else
                pg.h:setPos(Vector(x, y, z))
                pg.h:setAngles(Angle(math.sin(tl * lf.ff + lf.sph) * 38,
                                  lf.yaw + tl * lf.yr,
                                  math.cos(tl * lf.ff * 0.8 + lf.sph) * 45))
            end
        end
    end

    -- листья тают
    if ts > TL.leafLife then
        local f = sat((ts - TL.leafLife) / 1.2)
        local a = math.floor(255 * (1 - f))
        for _, lf in ipairs(A.leaves) do
            local pg = P.pages[lf.idx]
            pg.h:setColor(Color(pg.r, pg.g, pg.b, a))
        end
        if f >= 1 then finishAnim() end
    end
end

----------------------------------------------------------------
-- ГЛАВНЫЙ ЦИКЛ АНИМАЦИИ
----------------------------------------------------------------
local function animTick()
    local now = timer.curtime()
    local t   = now - A.t0
    local ply = owner()

    if A.stage == 1 and (not ply:isValid() or not ply:isAlive()) then
        abortAnim()
        return
    end

    while A and A.evi <= #A.events and A.events[A.evi][1] <= t do
        local ev = A.events[A.evi]
        A.evi = A.evi + 1
        ev[2]()
    end
    if not A then return end

    if A.stage == 1 then
        stage1(t, ply)
    else
        stage2(now - A.tTp)
    end
end

local function startAnim(target)
    local ply = owner()
    SEED = math.floor(timer.curtime() * 10) % 997
    flushHide(100000)

    local yaw = ply:getEyeAngles().y
    local rad = math.rad(yaw)

    A = {
        t0      = timer.curtime(),
        stage   = 1,
        evi     = 1,
        target  = target,
        bs      = bookScale,
        off     = Vector(math.cos(rad), math.sin(rad), 0) * BOOK_DIST + Vector(0, 0, BOOK_Z),
        bookAng = Angle(BOOK_TILT, yaw + 180, 0),
        pd = {}, fly = {}, spin = {}, pp = {}, ctx = {},
    }

    -- сборка книги: у каждой детали своя задержка, направление и вращение
    for k = 1, #P.parts do
        A.pd[k]   = hr(k, 40) * 0.4
        A.fly[k]  = Vector(hr(k, 41) - 0.5, hr(k, 42) - 0.5, hr(k, 43) - 0.3) * (170 * (0.5 + 0.5 * bookScale))
        A.spin[k] = Angle((hr(k, 44) - 0.5) * 720, (hr(k, 45) - 0.5) * 720, (hr(k, 46) - 0.5) * 720)
    end

    -- параметры каждой страницы вихря
    for i = 1, #P.pages do
        local u = hr(i, 2)
        A.pp[i] = {
            rel  = hr(i, 1) * TL.burstLen,                          -- когда вылетает
            h    = -34 + 106 * u,                                   -- высота в вихре
            r    = (36 + 66 * u) * (0.8 + 0.4 * hr(i, 3)),          -- радиус (вихрь шире сверху)
            w    = 1.9 + 1.7 * hr(i, 4),                            -- скорость кружения
            ph   = hr(i, 5) * TAU,
            ra   = 5 + 11 * hr(i, 6),
            rf   = 1 + 2 * hr(i, 7),
            spin = (hr(i, 8) - 0.5) * 720,
            sy   = (hr(i, 9) - 0.5) * 24 - 2,                       -- откуда вылетает из книги
            sz   = (hr(i, 10) - 0.5) * 34,
            pt   = 14 + 26 * hr(i, 11),
            cs   = 0.16 * hr(i, 12),
            done = false,
        }
    end

    local back = P.byName.back.h
    local core = P.core.h

    -- звуки и события по времени (должны идти по возрастанию)
    A.events = {
        { 0.0,            function() sfx(back, SND.appear, 1, 105, 3) end },
        { TL.assemble,    function() sfx(back, SND.thud, 0.8, 120, 2) end },
        { TL.open0,       function() sfx(back, SND.creak, 0.9, 85, 3) end },
        { TL.light0,      function()
              P.byName.gem.h:setColor(Color(255, 246, 200, 255))
              A.lightSnd = sfx(core, SND.light, 0.85, 100)
          end },
        { TL.burst0,      function()
              sfx(core, SND.burst, 1, 100, 3)
              sfx(core, SND.wind, 0.8, 95, 5)
          end },
        { TL.spot,        function() prepareSpot() end },
        { TL.comp0,       function() sfx(core, SND.suck, 1, 100, 3) end },
        { TL.comp0 + 0.4, function()
              sfx(back, SND.slam, 1, 90, 2)
              stopLight()
          end },
        { TL.comp1,       function() doTeleport() end },
    }
end

----------------------------------------------------------------
-- ЗАПУСК ТЕЛЕПОРТА (из чата и из меню)
----------------------------------------------------------------
local function canGo()
    if pending then
        print("Подожди, телепорт уже идёт")
        return false
    end
    if not POOL_READY then
        print("Книга ещё создаётся, подожди пару секунд")
        return false
    end
    return owner():isAlive()
end

local function startGo(target)
    if not target or not target:isValid() then
        print("Игрок уже вышел")
        return
    end
    if target == owner() then
        print("К себе телепортироваться не нужно :)")
        return
    end

    pending = true
    print("Книга открывается... цель: " .. target:getName())
    startAnim(target)
end

-- игрока выбрали в меню
net.receive("book_go", function(len, ply)
    if ply ~= owner() then return end
    local target = net.readEntity()
    if canGo() then startGo(target) end
end)

----------------------------------------------------------------
-- ХУКИ
----------------------------------------------------------------
hook.add("think", "book_goto_think", function()
    tickN = tickN + 1

    -- создаём пул голограмм (с учётом лимита на скорость спавна)
    if qi <= #queue then
        local n = 0
        while qi <= #queue and n < 12 and hologram.canSpawn() do
            local ok, err = pcall(spawnTask, queue[qi])
            if not ok then
                print("Ошибка создания голограммы: " .. tostring(err))
                qi = #queue + 1
                break
            end
            qi = qi + 1
            n = n + 1
        end
        if qi > #queue then
            local fixedOK = #P.parts == #DEFS and #P.beams == NB and P.core ~= nil and P.flash[2] ~= nil
            if fixedOK and #P.pages >= NLEAF then
                POOL_READY = true
                print("Книга готова (" .. (FIXED + #P.pages) .. " голограмм). Команда: " .. COMMAND .. " <имя игрока> или просто " .. COMMAND)
            else
                print("Не хватило голограмм для книги. Освободи лимит и перезапусти чип")
            end
        end
    end

    if A then animTick() end
    flushHide(24)
end)

hook.add("PlayerSay", "book_goto_chat", function(ply, text)
    if ply ~= owner() then return end

    local t  = trim(text)

    -- /gosize 0.8  - поменять размер книги
    if t:sub(1, 7):lower() == "/gosize" then
        local v = tonumber(trim(t:sub(8)))
        if not v then
            print("Размер книги сейчас: " .. bookScale .. ". Пример: /gosize 0.8 (от 0.2 до 2)")
        else
            bookScale = math.max(0.2, math.min(2, v))
            print("Размер книги: " .. bookScale .. " (применится со следующего /go)")
        end
        return HIDE_COMMAND and "" or nil
    end

    local cl = #COMMAND
    if t:sub(1, cl):lower() ~= COMMAND then return end

    local rest = t:sub(cl + 1)
    if rest ~= "" and rest:sub(1, 1) ~= " " then return end -- например "/goto" - не наша команда

    local result = HIDE_COMMAND and "" or nil
    local arg = trim(rest):lower()

    -- просто /go - открыть меню на экране владельца
    if arg == "" then
        net.start("book_menu")
        net.send(owner())
        return result
    end
    if not canGo() then return result end

    local target = findPlayer(arg)
    if not target then
        print("Игрок не найден: " .. arg)
        return result
    end
    startGo(target)

    return result
end)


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

