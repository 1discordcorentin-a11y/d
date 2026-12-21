-- oink.industries
-- lua source: SF:tp.txt
--@name TP Seat
--@author
--@shared

-- ============================================================
--  Команда в чат:  &tp имя_игрока
--
--  1. Перед этим игроком появляется стул.
--  2. Ему (и только ему) приходит сообщение MESSAGE.
--  3. Когда он садится, через TP_DELAY сек. стул вместе с ним
--     переезжает к тебе, игрока высаживает, стул исчезает.
--
--  Отмена:  &untp  (убирает стул и отменяет телепорт)
--
--  Команды принимает только владелец чипа (ты).
-- ============================================================

local PREFIX     = "&tp"
local CANCEL     = "&untp"   -- отмена: убирает стул и отменяет телепорт
local MESSAGE    = "садись, это тп к СКИБОБ"            -- <-- текст для игрока
local MSG_COLOR  = Color(255, 220, 80)                  -- цвет текста
local SEAT_MODEL = "models/nova/chair_plastic01.mdl"    -- модель стула
local TP_DELAY   = 1    -- сек. между "сел" и переездом к тебе
local LIFETIME   = 60   -- сек. стул ждёт, если никто не садится
local HIDE_COMMAND = true   -- true = твоё "&tp имя" не появляется в чате; false = видно всем

local function hide()
    if HIDE_COMMAND then return "" end
end


-- ============================================================
--  КЛИЕНТ (запасной способ показать текст, см. tellPlayer ниже)
-- ============================================================
if CLIENT then
    pcall(function()
        net.receive("tp_seat_text", function()
            local txt = net.readString()
            pcall(function() chat.addText(MSG_COLOR, txt) end)
        end)
    end)
    return
end


-- ============================================================
--  СЕРВЕР
-- ============================================================
local me = owner()

-- Размер "коробки" игрока (чтобы понять, поместится ли он на месте)
local HULL_MIN = Vector(-16, -16, 0)
local HULL_MAX = Vector(16, 16, 72)


-- ---------- Обрезка пробелов по краям (без regex) ----------
local function trim(s)
    local a, b = 1, #s
    while a <= b and s:sub(a, a) == " " do a = a + 1 end
    while b >= a and s:sub(b, b) == " " do b = b - 1 end
    return s:sub(a, b)
end


-- ---------- Поиск игрока по имени ----------
-- Точное имя -> сразу он. Иначе по части имени (без учёта регистра).
-- Возвращает игрока ИЛИ nil и число совпадений (0 = нет, 2+ = несколько)
local function findPlayer(query)
    local q = query:lower()
    local partial = {}

    for _, p in ipairs(find.allPlayers()) do
        local name  = p:getName()
        local lname = name:lower()

        if name == query or lname == q then
            return p
        elseif lname:find(q, 1, true) then
            partial[#partial + 1] = p
        end
    end

    if #partial == 1 then return partial[1] end
    return nil, #partial
end


-- ---------- Поиск свободного места вокруг точки ----------
-- Пробует точки вокруг center: сначала по направлению yaw (вперёд),
-- потом по бокам и сзади, на нескольких расстояниях.
local function findSpot(center, yaw, ignore, dists)
    local origin = center + Vector(0, 0, 2)

    for _, dist in ipairs(dists) do
        for _, off in ipairs({ 0, 45, -45, 90, -90, 135, -135, 180 }) do
            local pos = origin + Angle(0, yaw + off, 0):getForward() * dist

            -- протаскиваем "коробку" игрока от центра до точки:
            -- если ничего не задели, путь и место свободны
            local tr = trace.hull(origin, pos, HULL_MIN, HULL_MAX, ignore, MASK.PLAYERSOLID)
            if not tr.Hit and not tr.StartSolid then
                return pos
            end
        end
    end

    return nil
end


-- ---------- Текст только одному игроку ----------
-- Способ 1: включаем игроку HUD чипа и пишем ему напрямую (printHud).
-- Способ 2 (если способ 1 не разрешён): шлём сообщение по сети
--          только этому игроку, а клиентская часть (вверху) пишет в его чат.
-- Возвращает название сработавшего способа.
local function tellPlayer(ply, text)
    local ok = pcall(function()
        enableHud(ply, true)
        printHud(ply, MSG_COLOR, text)
    end)
    pcall(enableHud, ply, false)

    if ok then return "printHud" end

    net.start("tp_seat_text")
    net.writeString(text)
    net.send(ply)
    return "net"
end


-- ---------- Текущий "стул-ловушка" ----------
local trap = nil   -- { seat = стул, target = игрок, triggered = bool }

local function removeTrap()
    if trap and isValid(trap.seat) then
        pcall(function() trap.seat:remove() end)
    end
    trap = nil
end


local function spawnTrap(target)
    removeTrap()

    local yaw  = target:getEyeAngles().y
    local base = target:getPos()

    -- место перед игроком; если там тесно — рядом; если совсем тесно — просто впереди
    local spot = findSpot(base, yaw, { target }, { 80, 110 })
              or (base + Angle(0, yaw, 0):getForward() * 60)

    local ok, seat = pcall(prop.createSeat, spot, Angle(0, yaw + 180, 0), SEAT_MODEL, true)
    if not ok or not isValid(seat) then
        local msg = seat
        if type(msg) == "table" then msg = msg.message or tostring(msg) end
        print("[TP] Не удалось создать стул: " .. tostring(msg))
        return
    end

    local t = { seat = seat, target = target, triggered = false }
    trap = t

    local how = tellPlayer(target, MESSAGE)
    print("[TP] Стул стоит перед " .. target:getName() .. ", текст отправлен (" .. how .. ")")

    -- если никто не сел — убираем стул
    timer.simple(LIFETIME, function()
        if trap == t then
            print("[TP] Стул никто не занял за " .. LIFETIME .. " сек., убираю")
            removeTrap()
        end
    end)
end


-- ---------- Игрок сел на стул ----------
hook.add("PlayerEnteredVehicle", "tp_seat_enter", function(ply, veh)
    local t = trap
    if not t or t.triggered then return end
    if veh ~= t.seat or ply ~= t.target then return end

    t.triggered = true

    timer.simple(TP_DELAY, function()
        if trap ~= t or not isValid(t.seat) or not isValid(t.target) then return end

        -- успел встать за это время — ждём, пока сядет снова
        if t.seat:getDriver() ~= t.target then
            t.triggered = false
            return
        end

        -- куда везти: рядом с тобой, а если места нет — прямо в тебя
        local dest = findSpot(me:getPos(), me:getEyeAngles().y, { me, t.target, t.seat }, { 70, 100, 140 })
                  or me:getPos()

        -- двигаем СТУЛ (он твой), игрок едет вместе с ним
        local ok, err = pcall(function() t.seat:setPos(dest) end)
        if not ok then
            local msg = err
            if type(msg) == "table" then msg = msg.message or tostring(msg) end
            print("[TP] Не удалось сдвинуть стул: " .. tostring(msg))
            removeTrap()
            return
        end

        timer.simple(0.5, function()
            if trap ~= t then return end

            if isValid(t.target) and t.target:getPos():getDistance(dest) < 200 then
                print("[TP] " .. t.target:getName() .. " доставлен к тебе")
            else
                print("[TP] Стул переехал, но игрок не поехал вместе с ним")
            end

            -- высаживаем игрока и убираем стул
            pcall(function() t.seat:ejectDriver() end)
            timer.simple(0.5, function()
                if trap == t then removeTrap() end
            end)
        end)
    end)
end)


-- ---------- Слушаем чат ----------
hook.add("PlayerSay", "tp_command", function(ply, text)
    if ply ~= me then return end   -- только ты

    -- Starfall ограничивает сложные шаблоны (regex), поэтому режем строку вручную
    local line = trim(text)

    -- &untp — отмена: высаживаем игрока (если сидит), убираем стул
    if line:lower() == CANCEL then
        if not trap then
            print("[TP] Отменять нечего — стула нет")
        else
            if isValid(trap.seat) then
                pcall(function() trap.seat:ejectDriver() end)
            end
            removeTrap()
            print("[TP] Отменено, стул убран")
        end
        return hide()
    end

    if line:sub(1, #PREFIX):lower() ~= PREFIX then return end

    local rest = line:sub(#PREFIX + 1)
    if rest ~= "" and rest:sub(1, 1) ~= " " then return end   -- "&tpxyz" не считается

    local arg = trim(rest)

    -- Дальше это точно наша команда. Если вернуть "" — сообщение не появится в чате.
    -- (hide() вернёт "" только когда HIDE_COMMAND = true)
    if arg == "" then
        print("[TP] Напиши так: &tp имя_игрока")
        return hide()
    end

    local target, count = findPlayer(arg)

    if not target then
        if count and count > 1 then
            print("[TP] Найдено несколько игроков по «" .. arg .. "» — уточни имя")
        else
            print("[TP] Игрок «" .. arg .. "» не найден")
        end
        return hide()
    end

    if target == me then
        print("[TP] Это ты сам :)")
        return hide()
    end

    if not target:isAlive() then
        print("[TP] " .. target:getName() .. " мёртв — стул ставить некому")
        return hide()
    end

    spawnTrap(target)
    return hide()
end)

