-- oink.industries
-- lua source: SF:sliding_props.txt
--@name Sliding Props
--@author СКИБОБ
--@shared

-- ================= НАСТРОЙКИ =================
local DEFAULT_DIST  = 80   -- расстояние открывания у новой пары дверей (потом меняется в окне на N)
local MIN_DIST      = 30    -- минимум, который можно выставить в окне
local MAX_DIST      = 600   -- максимум, который можно выставить в окне
local DIST_STEP     = 10    -- шаг кнопок «-» и «+» в окне
local CLEAR_DIST    = 90    -- пока кто-то стоит в проёме, двери не закрываются (но не больше расстояния открывания)
local OPEN_TIME     = 1.0   -- секунд, за которые дверь проходит ~99% пути (разгон и торможение плавные; больше = медленнее и мягче)
local SLIDE_SCALE   = 1.0   -- на сколько уезжает каждая дверь (1.0 = на свою ширину)
local MAX_PICK_DIST = 2000  -- дальность выбора пропов и дверей
local SETTINGS_KEY  = KEY.N -- клавиша окна настроек двери под прицелом
local MANAGER_KEY   = KEY.M -- клавиша менеджера дверей (список всех пар)
local MAX_NAME_BYTES = 48   -- максимальная длина имени двери

-- запрос доступа (игрок без доступа жмёт E на дверь; включается в окне двери отдельно для каждой двери)
local REQUEST_RANGE    = 150 -- с какого расстояния игрок может сделать запрос
local REQUEST_COOLDOWN = 8   -- секунд между запросами одного игрока на одну дверь
local REQUEST_TIMEOUT  = 30  -- сколько секунд запрос ждёт твоего ответа
local GUEST_TIME       = 30  -- на сколько секунд «Впустить» открывает игроку эту дверь
local REQ_ACCEPT_KEY   = KEY.RIGHT -- «Впустить» (отвечает на самый старый запрос в очереди)
local REQ_DENY_KEY     = KEY.LEFT  -- «Отказать»
local TOAST_CURSOR_KEY = KEY.T     -- Alt + эта клавиша: включить / выключить курсор для окошка запросов (вверху справа)
local SND_REQUEST      = "buttons/blip1.wav" -- сигнал о новом запросе, слышишь только ты
                                             -- (другие: buttons/blip2.wav, buttons/button17.wav, buttons/button9.wav)
local SND_REQUEST_VOL  = 1.0   -- громкость сигнала (0..1)

-- звуки (механические)
local SND_OPEN        = "Boulder.ScrapeSmooth" -- трение металла, звучит пока двери открываются
                                                                          -- (погрубее: metal_box_scrape_rough_loop1.wav)
local SND_CLOSE       = "MetalGrate.ImpactSoft"                     -- глухой стук, когда двери закрылись
                                                                          -- (резче: physics/metal/metal_solid_impact_hard1.wav)
local SND_START       = "ItemSoda.Bounce"                           -- щелчок / клац в момент, когда двери трогаются с места
                                                                          -- (другие: doors/door_latch3.wav, plats/hall_elev_door.wav)
local SND_DENY        = "Plastic_Barrel.Strain"                            -- сигнал отказа, когда подошёл игрок без доступа
                                                                          -- (другие: buttons/combine_button_locked.wav, buttons/button8.wav)
local SND_OPEN_VOL    = 1.0   -- громкость трения (0..1)
local SND_CLOSE_VOL   = 1.0   -- громкость стука (0..1)
local SND_START_VOL   = 1.0   -- громкость звука старта (0..1)
local START_ON_CLOSE  = true  -- true = звук старта и при закрытии, false = только при открытии
local SND_DENY_VOL    = 1.0   -- громкость сигнала отказа (0..1)
local DENY_COOLDOWN   = 2.0   -- минимум секунд между двумя сигналами отказа у одной пары дверей
local SCRAPE_ON_CLOSE = false -- true = трение звучит и пока двери закрываются
-- ==============================================

-- Управление:
--   Alt + ПКМ    — выбрать проп (два пропа подряд = одна пара дверей, пар может быть сколько угодно)
--   Alt + Mouse5 — сбросить ПОСЛЕДНИЕ двери (каждое нажатие убирает одну пару, начиная с новых)
--                  если сейчас выбран один проп из пары — сначала отменяется этот выбор
--   N            — навести прицел на готовую дверь и нажать N: откроется окно настроек ИМЕННО этой двери
--                  (расстояние открывания и доступ). Окно видишь только ты. Закрыть: N ещё раз или крестик.
--                  Окно можно таскать за синий заголовок.
--                  Кнопка «ПРИМЕНИТЬ КО ВСЕМ ДВЕРЯМ» внизу окна копирует расстояние и доступ
--                  этой двери на все уже существующие двери (включая режим запросов).
--                  Внизу окна — «УДАЛИТЬ ЭТУ ДВЕРЬ» (с подтверждением вторым нажатием).
--   M            — менеджер дверей: список всех пар (открыта / закрыта, расстояние, режим). Нажми на дверь — её настройки.
--   Поиск        — в окне двери над списком игроков: нажми клавишу чата (обычно Y) и пиши часть ника — список фильтруется
--                  на лету, регистр не важен. Enter / Esc закрывают чат, найденное остаётся. «СБРОС» очищает поиск.
--                  Пока окно двери открыто, всё набранное в чат считается поиском и в общий чат не уходит.
--   !имя Склад   — написать в чат: переименовать дверь, открытую в окне (просто «!имя» — вернуть номер).
--   Запрос по E  — в окне двери включи «ЗАПРОС ДОСТУПА ПО E». Тогда игрок без доступа жмёт E на дверь, а у тебя
--                  вверху справа появляется уведомление: «Впустить» (→ на GUEST_TIME секунд) или «Отказать» (←).
--                  Новый запрос: короткий сигнал (слышишь только ты) и мигающее окошко вверху справа.
--                  Кнопки в окошке кликаются, когда включён курсор: Alt + T (или открыто окно N / M).
--                  Когда запросов не осталось, курсор Alt + T выключается сам. Клавиши ← → работают всегда.
--   «ЧС»         — кнопка напротив игрока в окне двери: чёрный список этой двери. Такого игрока дверь не пускает
--                  никогда (даже при «Открыть всем»), его запросы не приходят. Копируется кнопкой «применить ко всем».

local MOUSE5 = MOUSE.MOUSE5 or 111

if SERVER then

    local sel    = {}         -- выбранные, ещё не собранные пропы
    local doors  = {}         -- собранные пары дверей (последняя = самая новая)
    local nextId = 1          -- номер для следующей пары дверей
    local oldCol = {}
    local pending    = {}     -- ожидающие запросы доступа: [rid] = { did, ply, sid, pname, expire }
    local nextRid    = 1
    local selectedId = nil    -- дверь, открытая в окне последней (её переименовывает команда !имя)
    local searching, searchUntil = false, 0   -- у владельца открыт чат ради поиска игрока в окне двери

    local function isOwner(ply)
        return ply:getSteamID() == owner():getSteamID()
    end

    local function doorTitle(d)
        if d.name and d.name ~= "" then return d.name end
        return "Дверь #" .. d.id
    end

    -- обрезает строку до maxBytes байт, не ломая UTF-8
    local function cutUtf8(str, maxBytes)
        if #str <= maxBytes then return str end
        local cut = maxBytes
        while cut > 1 do
            local c = str:byte(cut + 1)
            if c and c >= 128 and c < 192 then cut = cut - 1 else break end
        end
        return str:sub(1, cut)
    end

    -- ---------- связь с окном настроек (получает только владелец) ----------
    -- show = true: окно нужно открыть / переключить на эту дверь; false: только обновить, если она уже открыта
    local function sendDoor(d, show)
        net.start("sp_door")
        net.writeTable({ id = d.id, name = d.name, dist = d.dist, all = d.everyone, acc = d.access,
                         req = d.requests, bl = d.black, show = show == true })
        net.send(owner())
    end

    local function sendGone(id)
        net.start("sp_gone")
        net.writeUInt(id, 32)
        net.send(owner())
    end

    -- запрос доступа закрыт (ответили, истёк срок, дверь пропала): уведомление у владельца исчезает
    local function sendReqEnd(rid)
        net.start("sp_reqend")
        net.writeUInt(rid, 32)
        net.send(owner())
    end

    -- ---------- подсветка выбранных пропов ----------
    local function tint(e, first)
        pcall(function()
            oldCol[e:entIndex()] = e:getColor()
            e:setColor(first and Color(255, 220, 0) or Color(0, 220, 120))
        end)
    end

    local function untint(e)
        if not e:isValid() then return end
        local id = e:entIndex()
        local c = oldCol[id]
        if c then pcall(function() e:setColor(c) end) end
        oldCol[id] = nil
    end

    local function clearSel()
        for _, e in ipairs(sel) do untint(e) end
        sel = {}
    end

    -- ---------- звуки ----------
    -- создаёт звук на проп; если лимит звуков Starfall исчерпан — вернёт nil, двери просто будут молчать
    local function makeSound(ent, path, vol)
        local ok, s = pcall(sound.create, ent, path)
        if not ok or not s then return nil end
        pcall(function() s:setVolume(vol) end)
        return s
    end

    local function killSound(s)
        if not s then return end
        pcall(function() s:stop() end)
        pcall(function() s:destroy() end)
    end

    -- трение: включается / выключается только при смене состояния
    local function setScrape(d, on)
        if d.scraping == on then return end
        d.scraping = on
        if not d.sndMove then return end
        pcall(function()
            if on then d.sndMove:play() else d.sndMove:stop() end
        end)
    end

    -- звук старта: один раз, когда двери трогаются с места
    local function playStart(d)
        if not d.sndStart then return end
        pcall(function()
            d.sndStart:stop()
            d.sndStart:play()
        end)
    end

    -- сигнал отказа: подошёл игрок, которого двери не пускают
    local function playDeny(d)
        if not d.sndDeny then return end
        pcall(function()
            d.sndDeny:stop()
            d.sndDeny:play()
        end)
    end

    -- стук при закрытии
    local function playThud(d)
        if not d.sndStop then return end
        pcall(function()
            d.sndStop:stop()
            d.sndStop:play()
        end)
    end

    -- ---------- двери ----------
    -- найти пару дверей, в которую входит проп (или nil)
    local function doorByEnt(ent)
        local id = ent:entIndex()
        for _, d in ipairs(doors) do
            for _, part in ipairs(d.parts) do
                if part.ent:isValid() and part.ent:entIndex() == id then return d end
            end
        end
        return nil
    end

    local function doorById(id)
        for _, d in ipairs(doors) do
            if d.id == id then return d end
        end
        return nil
    end

    -- убрать одну пару дверей (пропы возвращаются на закрытое место)
    local function removeDoor(i)
        local d = doors[i]
        if not d then return end
        killSound(d.sndMove)
        killSound(d.sndStop)
        killSound(d.sndStart)
        killSound(d.sndDeny)
        for _, part in ipairs(d.parts) do
            if part.ent:isValid() then
                pcall(function() part.ent:setPos(part.closed) end)
            end
        end
        table.remove(doors, i)
        for rid, r in pairs(pending) do
            if r.did == d.id then
                pending[rid] = nil
                sendReqEnd(rid)
            end
        end
        sendGone(d.id)   -- если окно настроек было открыто на этой двери — оно переключится на список
    end

    -- длина проекции бокса пропа на ось (насколько он «широкий» вдоль движения)
    local function extentAlong(ent, axis)
        local size = ent:obbMaxs() - ent:obbMins()
        local ang = ent:getAngles()
        return math.abs(axis:dot(ang:getForward())) * size.x
             + math.abs(axis:dot(ang:getRight()))   * size.y
             + math.abs(axis:dot(ang:getUp()))      * size.z
    end

    local function buildDoors(a, b)
        local ca, cb = a:obbCenterW(), b:obbCenterW()
        local diff = ca - cb
        if diff:getLength() < 1 then error("пропы стоят в одной точке") end
        local axis = diff:getNormalized()
        local pa, pb = a:getPos(), b:getPos()

        a:setFrozen(true)
        b:setFrozen(true)

        local id = nextId
        nextId = nextId + 1

        table.insert(doors, {
            id = id,
            parts = {
                { ent = a, closed = pa, open = pa + axis * extentAlong(a, axis) * SLIDE_SCALE },
                { ent = b, closed = pb, open = pb - axis * extentAlong(b, axis) * SLIDE_SCALE },
            },
            mid = (ca + cb) / 2,
            progress = 0,   -- 0 = закрыто, 1 = открыто (положение, которое видно на двери)
            target = 0,
            vel = 0,        -- скорость движения (для плавного разгона и торможения)
            stage = 0,      -- промежуточная ступень сглаживания (двойное сглаживание даёт мягкий старт и мягкую остановку)
            stageVel = 0,
            scraping = false,
            moving = false,

            -- настройки именно этой пары (меняются в окне на N)
            dist     = DEFAULT_DIST,  -- с какого расстояния открывается
            everyone = true,          -- true = открывается для всех, false = только тебе и тем, кто в списке
            access   = {},            -- [steamID] = true — кому разрешено (работает, когда everyone = false)
            name     = "",            -- имя двери (задаётся командой !имя в чате)
            requests = false,         -- true = игрок без доступа может запросить доступ по E (включается в окне)
            guests   = {},            -- [steamID] = до какого момента временно впущен по запросу
            reqCool  = {},            -- [steamID] = когда последний раз делал запрос
            black    = {},            -- чёрный список: [steamID] = ник (не пускает никогда, запросов не принимает)

            sndMove  = makeSound(a, SND_OPEN,  SND_OPEN_VOL),    -- трение
            sndStop  = makeSound(a, SND_CLOSE, SND_CLOSE_VOL),   -- стук
            sndStart = makeSound(a, SND_START, SND_START_VOL),   -- старт
            sndDeny  = makeSound(a, SND_DENY,  SND_DENY_VOL),    -- отказ
            denied   = {},          -- кто из игроков без доступа уже стоит в зоне (чтобы сигнал не повторялся)
            lastDeny = -1000,       -- когда был последний сигнал отказа
        })
    end

    -- ---------- выбор пропов (Alt + ПКМ) ----------
    local function handlePick()
        local ply = owner()
        local tr = ply:getEyeTrace()
        local ent = tr.Entity
        local ok = ent and ent:isValid() and ent:getClass() == "prop_physics"
                   and tr.HitPos:getDistance(ply:getShootPos()) <= MAX_PICK_DIST

        -- клик мимо пропа ничего не делает (сброс на Alt + Mouse5)
        if not ok then return end

        if doorByEnt(ent) then
            print("Этот проп уже стал дверью. Убрать последние двери: Alt + Mouse5.")
            return
        end

        -- повторный клик по выбранному пропу снимает выбор
        for i, e in ipairs(sel) do
            if e:entIndex() == ent:entIndex() then
                untint(e)
                table.remove(sel, i)
                print("Выбор снят.")
                return
            end
        end

        table.insert(sel, ent)
        tint(ent, #sel == 1)

        if #sel == 1 then
            print("Проп 1 выбран. Выбери второй: Alt + ПКМ.")
        else
            local a, b = sel[1], sel[2]
            local good, err = pcall(buildDoors, a, b)
            clearSel()
            if good then
                print("Готово: пара дверей собрана. Всего пар: " .. #doors .. ". Настройки: наведись на дверь и нажми N.")
            else
                print("Не получилось: " .. tostring(err))
            end
        end
    end

    net.receive("sp_pick", function(_, ply)
        if not isOwner(ply) then return end
        handlePick()
    end)

    -- ---------- сброс последних дверей (Alt + Mouse5) ----------
    net.receive("sp_reset", function(_, ply)
        if not isOwner(ply) then return end

        if #sel > 0 then
            clearSel()
            print("Выбор пропов отменён.")
        elseif #doors > 0 then
            removeDoor(#doors)
            print("Последние двери убраны. Осталось пар: " .. #doors)
        else
            print("Сбрасывать нечего.")
        end
    end)

    -- ---------- окно настроек (N) ----------
    -- клиент просит окно -> смотрим, на какую дверь целится владелец, и отдаём настройки именно этой двери
    net.receive("sp_open", function(_, ply)
        if not isOwner(ply) then return end

        local tr = ply:getEyeTrace()
        local ent = tr.Entity
        if not (ent and ent:isValid())
           or tr.HitPos:getDistance(ply:getShootPos()) > MAX_PICK_DIST then
            print("Наведи прицел на дверь и нажми N.")
            return
        end

        local d = doorByEnt(ent)
        if not d then
            print("Это не дверь. Наведи прицел на готовую пару дверей.")
            return
        end

        selectedId = d.id
        sendDoor(d, true)
    end)

    -- расстояние открывания (слайдер / кнопки в окне)
    net.receive("sp_dist", function(_, ply)
        if not isOwner(ply) then return end
        local id   = net.readUInt(32)
        local dist = net.readUInt(16)
        local d = doorById(id)
        if not d then sendGone(id) return end
        d.dist = math.max(MIN_DIST, math.min(MAX_DIST, dist))
    end)

    -- «открыть всем» / «по списку»
    net.receive("sp_all", function(_, ply)
        if not isOwner(ply) then return end
        local id  = net.readUInt(32)
        local all = net.readBool()
        local d = doorById(id)
        if not d then sendGone(id) return end
        d.everyone = all
        sendDoor(d, false)
    end)

    -- выдать / забрать доступ у конкретного игрока (работает в режиме «по списку»)
    net.receive("sp_toggle", function(_, ply)
        if not isOwner(ply) then return end
        local id  = net.readUInt(32)
        local sid = net.readString()
        local d = doorById(id)
        if not d then sendGone(id) return end
        if not d.everyone and sid ~= owner():getSteamID() and not d.black[sid] then
            d.access[sid] = (not d.access[sid]) or nil
        end
        sendDoor(d, false)
    end)

    -- «применить ко всем»: настройки этой двери (расстояние, режим, список доступа, запросы по E) копируются на все остальные
    net.receive("sp_apply", function(_, ply)
        if not isOwner(ply) then return end
        local id = net.readUInt(32)
        local src = doorById(id)
        if not src then sendGone(id) return end

        local others = 0
        for _, d in ipairs(doors) do
            if d ~= src then
                d.dist     = src.dist
                d.everyone = src.everyone
                d.requests = src.requests
                d.access   = {}
                for sid, v in pairs(src.access) do d.access[sid] = v end
                d.black = {}
                for sid, nm in pairs(src.black) do d.black[sid] = nm end
                others = others + 1
            end
        end

        net.start("sp_applied")
        net.writeUInt(others, 16)
        net.send(owner())
    end)

    -- ---------- доступ ----------
    local function hasAccess(d, p)
        local sid = p:getSteamID()
        if d.black[sid] then return false end   -- чёрный список: не пускает никогда, даже если открыто всем
        if d.everyone then return true end
        if sid == owner():getSteamID() or d.access[sid] == true then return true end
        -- временный доступ после «Впустить»
        local until_t = d.guests[sid]
        if until_t then
            if timer.curtime() < until_t then return true end
            d.guests[sid] = nil
        end
        return false
    end


    -- ---------- менеджер дверей (M) и действия над дверью ----------
    -- список всех пар для менеджера
    net.receive("sp_getlist", function(_, ply)
        if not isOwner(ply) then return end
        local t = {}
        for _, d in ipairs(doors) do
            t[#t + 1] = { id = d.id, name = d.name, dist = d.dist, all = d.everyone,
                          req = d.requests, open = d.progress > 0.01 }
        end
        net.start("sp_list")
        net.writeTable(t)
        net.send(owner())
    end)

    -- дверь выбрана в менеджере: открыть её настройки
    net.receive("sp_sel", function(_, ply)
        if not isOwner(ply) then return end
        local id = net.readUInt(32)
        local d = doorById(id)
        if not d then sendGone(id) return end
        selectedId = d.id
        sendDoor(d, true)
    end)

    -- удалить дверь (кнопка в окне, подтверждение — на клиенте)
    net.receive("sp_del", function(_, ply)
        if not isOwner(ply) then return end
        local id = net.readUInt(32)
        for i, d in ipairs(doors) do
            if d.id == id then
                local title = doorTitle(d)
                removeDoor(i)
                print("Дверь «" .. title .. "» удалена. Осталось пар: " .. #doors)
                return
            end
        end
        sendGone(id)
    end)

    -- включить / выключить запросы доступа на этой двери
    net.receive("sp_reqmode", function(_, ply)
        if not isOwner(ply) then return end
        local id = net.readUInt(32)
        local on = net.readBool()
        local d = doorById(id)
        if not d then sendGone(id) return end
        d.requests = on
        sendDoor(d, false)
    end)

    -- чёрный список двери: добавить / убрать игрока
    net.receive("sp_black", function(_, ply)
        if not isOwner(ply) then return end
        local id  = net.readUInt(32)
        local sid = net.readString()
        local d = doorById(id)
        if not d then sendGone(id) return end

        if sid ~= owner():getSteamID() then
            if d.black[sid] then
                d.black[sid] = nil                -- вынут из чёрного списка
            else
                local nm = sid
                for _, p in ipairs(find.allPlayers()) do
                    if p:getSteamID() == sid then
                        nm = p:getName()
                        break
                    end
                end
                d.black[sid]  = nm
                d.access[sid] = nil               -- доступ и временный пропуск снимаются
                d.guests[sid] = nil
                for rid, r in pairs(pending) do   -- его ожидающие запросы к этой двери отменяются
                    if r.did == d.id and r.sid == sid then
                        pending[rid] = nil
                        sendReqEnd(rid)
                    end
                end
            end
        end
        sendDoor(d, false)
    end)

    -- ---------- запросы доступа по E ----------
    local function requestAccess(ply, ent, hitPos)
        if not (ply and ply:isValid() and ply:isAlive()) then return end
        if not (ent and ent:isValid()) then return end
        if isOwner(ply) then return end

        local d = doorByEnt(ent)
        if not d or not d.requests then return end      -- запросы на этой двери не включены
        if hasAccess(d, ply) then return end            -- и так пускает
        if hitPos and ply:getShootPos():getDistance(hitPos) > REQUEST_RANGE then return end

        local sid = ply:getSteamID()
        if d.black[sid] then return end                 -- из чёрного списка запросы не принимаются
        for _, r in pairs(pending) do                   -- уже ждёт ответа
            if r.did == d.id and r.sid == sid then return end
        end
        local now = timer.curtime()
        if now - (d.reqCool[sid] or -1000) < REQUEST_COOLDOWN then return end
        d.reqCool[sid] = now

        local rid = nextRid
        nextRid = nextRid + 1
        local pname = ply:getName()
        pending[rid] = { did = d.id, ply = ply, sid = sid, pname = pname, expire = now + REQUEST_TIMEOUT }

        playStart(d)   -- щелчок у двери: запрос отправлен

        net.start("sp_req")
        net.writeTable({ rid = rid, did = d.id, dname = doorTitle(d), pname = pname })
        net.send(owner())
        print("Запрос доступа: " .. pname .. " → «" .. doorTitle(d) .. "». Ответ — в уведомлении справа вверху.")
    end

    -- E на пропе: PlayerUse срабатывает на нажатие / удержание, KeyPress — запасной путь (повторы отсекает ожидание и кулдаун)
    hook.add("PlayerUse", "sp_use", function(ply, ent)
        requestAccess(ply, ent, nil)
    end)

    hook.add("KeyPress", "sp_keypress", function(ply, key)
        if key ~= IN_KEY.USE then return end
        if not (ply and ply:isValid()) then return end
        local tr = ply:getEyeTrace()
        local ent = tr.Entity
        if ent and ent:isValid() then requestAccess(ply, ent, tr.HitPos) end
    end)

    -- ответ владельца: «Впустить» / «Отказать»
    net.receive("sp_resp", function(_, ply)
        if not isOwner(ply) then return end
        local rid = net.readUInt(32)
        local yes = net.readBool()
        local r = pending[rid]
        if not r then return end
        pending[rid] = nil
        sendReqEnd(rid)

        local d = doorById(r.did)
        if not d then return end
        if yes then
            d.guests[r.sid] = timer.curtime() + GUEST_TIME
        else
            playDeny(d)
        end
    end)

    -- ---------- переименование командой в чат ----------
    -- поиск по нику идёт через чат: пока он открыт, сообщения владельца не должны уходить в общий чат
    net.receive("sp_search", function(_, ply)
        if not isOwner(ply) then return end
        if net.readBool() then
            searching = true
        else
            searching = false
            searchUntil = timer.curtime() + 0.6   -- последний Enter ещё успеет дойти до сервера
        end
    end)

    -- Starfall ограничивает сложность шаблонов (string.match и т.п.), поэтому команда разбирается без них
    local function trimSpaces(str)
        local i, j = 1, #str
        while i <= j and str:byte(i) <= 32 do i = i + 1 end   -- байты кириллицы всегда >= 128, их это не заденет
        while j >= i and str:byte(j) <= 32 do j = j - 1 end
        return str:sub(i, j)
    end

    -- «!имя Склад» / «!name Склад» -> "Склад"; просто «!имя» -> "" (вернуть номер); не команда -> nil
    local function parseNameCommand(text)
        local cmds = { "!имя", "!name" }
        for i = 1, #cmds do
            local cmd = cmds[i]
            if text == cmd then return "" end
            local pre = cmd .. " "
            if text:sub(1, #pre) == pre then return text:sub(#pre + 1) end
        end
        return nil
    end

    hook.add("PlayerSay", "sp_say", function(ply, text)
        if not isOwner(ply) then return end

        -- набирал поиск в окне двери: сообщение в общий чат не идёт
        local swallow = searching or timer.curtime() < searchUntil

        local newName = nil
        if #text <= 200 then newName = parseNameCommand(text) end   -- длинное — точно не команда
        if not newName then
            if swallow then return "" end
            return
        end

        local d = selectedId and doorById(selectedId)
        if not d then
            print("Сначала выбери дверь: наведись и нажми N или открой список (M).")
            return ""
        end

        d.name = cutUtf8(trimSpaces(newName), MAX_NAME_BYTES)
        print("Дверь #" .. d.id .. " теперь называется: «" .. doorTitle(d) .. "»")
        sendDoor(d, false)
        return ""   -- команда не уходит в общий чат
    end)

    -- ---------- открывание / закрывание ----------
    timer.create("sp_check", 0.1, 0, function()
        -- запросы, на которые не ответили вовремя (или игрок вышел)
        local nowT = timer.curtime()
        for rid, r in pairs(pending) do
            if nowT >= r.expire or not r.ply:isValid() then
                pending[rid] = nil
                sendReqEnd(rid)
            end
        end

        if #doors == 0 then return end
        local players = find.allPlayers()

        for i = #doors, 1, -1 do
            local d = doors[i]
            if not (d.parts[1].ent:isValid() and d.parts[2].ent:isValid()) then
                -- один из пропов пропал — эту пару убираем
                removeDoor(i)
            else
                local trig  = d.dist                      -- расстояние открывания этой пары
                local clear = math.min(CLEAR_DIST, trig)  -- зона, где двери не закрываются

                local want = false
                for _, p in ipairs(players) do
                    if p:isValid() and p:isAlive() then
                        local dist = p:obbCenterW():getDistance(d.mid)
                        if d.progress > 0.01 and dist <= clear and not d.black[p:getSteamID()] then
                            want = true
                            break
                        end
                        if dist <= trig and hasAccess(d, p) then
                            want = true
                            break
                        end
                    end
                end
                d.target = want and 1 or 0

                -- сигнал отказа: игрок без доступа вошёл в зону, а двери остались закрытыми
                local inZone = {}
                if not want then
                    local now = timer.curtime()
                    for _, p in ipairs(players) do
                        if p:isValid() and p:isAlive()
                           and p:obbCenterW():getDistance(d.mid) <= trig
                           and not hasAccess(d, p) then
                            local id = p:entIndex()
                            inZone[id] = true
                            if not d.denied[id] and now - d.lastDeny >= DENY_COOLDOWN then
                                d.lastDeny = now
                                playDeny(d)
                            end
                        end
                    end
                end
                d.denied = inZone
            end
        end
    end)

    -- плавное движение к цели (критически затухающая пружина): без рывков, с мягким разгоном и торможением,
    -- а если цель сменилась на полпути (кто-то вошёл / вышел) — дверь плавно разворачивается, а не дёргается
    local function smoothDamp(cur, target, vel, smoothTime, dt)
        local omega = 2 / smoothTime
        local x = omega * dt
        local ex = 1 / (1 + x + 0.48 * x * x + 0.235 * x * x * x)
        local change = cur - target
        local temp = (vel + omega * change) * dt
        local newVel = (vel - omega * temp) * ex
        return target + (change + temp) * ex, newVel
    end

    local function clamp01(v, vel)
        if v < 0 then return 0, 0 end
        if v > 1 then return 1, 0 end
        return v, vel
    end

    hook.add("think", "sp_anim", function()
        if #doors == 0 then return end
        local dt = math.min(timer.frametime(), 0.05)   -- после лага не прыгаем сразу далеко
        if dt <= 0 then return end
        local smoothTime = OPEN_TIME / 5               -- две ступени подряд: ~99% пути за OPEN_TIME

        for _, d in ipairs(doors) do
            if d.progress ~= d.target or d.stage ~= d.target or d.vel ~= 0 or d.stageVel ~= 0 then

                -- двери только тронулись с места
                if not d.moving then
                    d.moving = true
                    if d.target == 1 or START_ON_CLOSE then playStart(d) end
                end

                -- ступень 1: цель -> промежуточная точка, ступень 2: промежуточная точка -> двери
                local m, mv = smoothDamp(d.stage, d.target, d.stageVel, smoothTime, dt)
                m, mv = clamp01(m, mv)
                local p, v = smoothDamp(d.progress, m, d.vel, smoothTime, dt)
                p, v = clamp01(p, v)

                -- доехали: остаток пути и скорость пренебрежимо малы
                local arrived = math.abs(p - d.target) < 0.002 and math.abs(v) < 0.02
                                and math.abs(m - d.target) < 0.002 and math.abs(mv) < 0.02
                if arrived then
                    p, v, m, mv = d.target, 0, d.target, 0
                end
                d.progress, d.vel, d.stage, d.stageVel = p, v, m, mv

                for _, part in ipairs(d.parts) do
                    if part.ent:isValid() then
                        part.ent:setPos(part.closed + (part.open - part.closed) * p)
                    end
                end

                -- звук
                if arrived then
                    -- доехали: трение стихает, а при закрытии — стук
                    d.moving = false
                    setScrape(d, false)
                    if d.target == 0 then playThud(d) end
                else
                    -- трение звучит, пока дверь реально едет (стихает вместе с торможением)
                    setScrape(d, math.abs(v) > 0.08 and (v > 0 or SCRAPE_ON_CLOSE))
                end
            end
        end
    end)

elseif player() == owner() then -- CLIENT (всё ниже нужно только владельцу)

    -- ---------- окно: рисуется на HUD, курсор включается только пока окно открыто ----------
    -- два вида окна: "door" — настройки одной двери (N), "list" — менеджер всех дверей (M)
    local WIN_W, WIN_H = 440, 640
    local PER_PAGE = 5     -- игроков на странице (окно двери)
    local PER_LIST = 11    -- дверей на странице (менеджер)

    local font  = render.createFont("Arial", 24, 700, true)
    local small = render.createFont("Arial", 20, 500, true)
    local tiny  = render.createFont("Arial", 16, 500, true)

    local C = {
        white    = Color(255, 255, 255),
        border   = Color(60, 70, 95),
        bg       = Color(16, 18, 24),
        title    = Color(40, 90, 200),
        titleH   = Color(50, 105, 225),
        close    = Color(170, 45, 45),
        closeH   = Color(215, 65, 65),
        dim      = Color(170, 175, 190),
        faint    = Color(130, 136, 152),
        btn      = Color(50, 54, 66),
        btnH     = Color(75, 80, 95),
        track    = Color(50, 54, 66),
        fill     = Color(40, 90, 200),
        knob     = Color(235, 238, 245),
        allOn    = Color(30, 150, 80),
        allOnD   = Color(26, 70, 46),
        allOnH   = Color(40, 190, 100),
        allOff   = Color(170, 45, 45),
        allOffD  = Color(86, 34, 34),
        allOffH  = Color(215, 65, 65),
        rowAll   = Color(26, 62, 44),
        rowAllT  = Color(190, 215, 200),
        rowOn    = Color(30, 150, 80),
        rowOnH   = Color(40, 190, 100),
        nav      = Color(40, 90, 200),
        navH     = Color(60, 120, 240),
        navDis   = Color(36, 40, 50),
        navDisT  = Color(90, 96, 110),
        toastBg  = Color(34, 28, 12),
        toastB   = Color(230, 170, 40),
        dotOpen  = Color(40, 190, 100),
        dotShut  = Color(230, 170, 40),
        toastHead = Color(120, 84, 10),
        toastHot  = Color(255, 210, 60),
        black    = Color(24, 18, 4),
        row      = Color(30, 34, 44),
        nameBlk  = Color(240, 150, 150),
    }

    -- подписи клавиш для подсказки на уведомлении
    local function keyLabel(k)
        if k == KEY.RIGHT then return "→" end
        if k == KEY.LEFT  then return "←" end
        if k == KEY.UP    then return "↑" end
        if k == KEY.DOWN  then return "↓" end
        local ok, n = pcall(function() return input.getKeyName(k) end)
        if ok and n then return tostring(n) end
        return "?"
    end
    local ACCEPT_LABEL, DENY_LABEL = keyLabel(REQ_ACCEPT_KEY), keyLabel(REQ_DENY_KEY)

    local isOpen = false               -- окно показано (курсор включён)
    local view   = "door"              -- "door" | "list"
    local cur    = nil                 -- { id, name, dist, all, acc, req } — настройки двери в окне
    local doorList = {}                -- данные менеджера: { {id, name, dist, all, req, open}, ... }
    local reqs   = {}                  -- ожидающие запросы доступа: { {rid, did, dname, pname}, ... }
    local wx, wy = 0, 0                -- позиция окна
    local page = 1
    local list = {}                    -- игроки (кроме владельца)
    local buttons = {}
    local mx, my = -1, -1
    local mouseWas = false
    local nWas, mWas = false, false
    local drag, dragDX, dragDY = nil, 0, 0     -- drag = "win" | "slider"
    local trackX1, trackX2 = 0, 1
    local distDirty, lastDistSend = false, 0
    local lastToggle = 0
    local appliedUntil, appliedCount = 0, 0    -- подтверждение «применено ко всем»
    local delArmedUntil = 0                    -- кнопка «Удалить» нажата один раз и ждёт подтверждения
    local toastCursor = false                  -- Alt + T: курсор включён ради кнопок окошка запросов
    local cursorOn = false                     -- курсор / блокировка управления сейчас реально включены
    local cursorNext, cursorForceUntil = 0, 0  -- когда в следующий раз перепроверить курсор / до какого момента включать его каждый кадр
    local alertUntil = 0                       -- до какого момента окошко запросов мигает (пришёл новый запрос)
    local rows, rowsDirty = {}, true           -- строки игроков в окне двери: онлайн + из чёрного списка (офлайн)
    local searchText, searchLow = "", ""       -- поиск по нику в окне двери (как набрано / в нижнем регистре)
    local chatOpen = false                     -- чат открыт ради поиска (пока показано окно двери)
    local pendingClearAt = nil                 -- чат мог выдать пустой текст просто при закрытии: ждём, не стирать ли поиск

    local function clamp(v, a, b) return math.max(a, math.min(b, v)) end

    local function doorName(name, id)
        if name and name ~= "" then return name end
        return "Дверь #" .. id
    end

    local function screenSize()
        if render.getGameResolution then return render.getGameResolution() end
        return render.getResolution()
    end

    -- список игроков (кроме владельца)
    local function rebuild()
        list = {}
        for _, p in ipairs(find.allPlayers()) do
            if p:getSteamID() ~= owner():getSteamID() then
                table.insert(list, p)
            end
        end
        table.sort(list, function(a, b) return a:getName():lower() < b:getName():lower() end)
        rowsDirty = true
    end
    rebuild()
    timer.create("sp_list", 1, 0, rebuild)

    -- обрезает длинный текст по ширине (текущий шрифт)
    local function fit(text, maxW)
        if render.getTextSize(text) <= maxW then return text end
        while #text > 1 do
            local cut = #text
            while cut > 1 do
                local c = text:byte(cut)
                if c >= 128 and c < 192 then cut = cut - 1 else break end
            end
            text = text:sub(1, cut - 1)
            if render.getTextSize(text .. "..") <= maxW then break end
        end
        return text .. ".."
    end

    -- ---------- связь с сервером ----------
    local function flushDist()
        if distDirty and cur then
            distDirty = false
            lastDistSend = timer.curtime()
            net.start("sp_dist")
            net.writeUInt(cur.id, 32)
            net.writeUInt(cur.dist, 16)
            net.send()
        end
    end

    local function setDist(v)
        v = math.floor(clamp(v, MIN_DIST, MAX_DIST) + 0.5)
        if v == cur.dist then return end
        cur.dist = v
        distDirty = true
    end

    local function sliderSet(x)
        local f = clamp((x - trackX1) / (trackX2 - trackX1), 0, 1)
        setDist(math.floor((MIN_DIST + f * (MAX_DIST - MIN_DIST)) / 5 + 0.5) * 5)
    end

    local function requestList()
        net.start("sp_getlist")
        net.send()
    end

    -- ответ на запрос доступа
    local function answer(rid, yes)
        for i, r in ipairs(reqs) do
            if r.rid == rid then
                table.remove(reqs, i)
                break
            end
        end
        net.start("sp_resp")
        net.writeUInt(rid, 32)
        net.writeBool(yes)
        net.send()
    end

    local function answerFirst(yes)
        if reqs[1] then answer(reqs[1].rid, yes) end
    end

    -- ---------- курсор: нужен окнам (N / M) и режиму Alt + T для кнопок окошка запросов ----------
    local function syncCursor()
        local want = isOpen or toastCursor
        if want == cursorOn then return end
        cursorOn = want
        pcall(function() input.enableCursor(want) end)
        pcall(function() input.lockControls(want) end)   -- чтобы клики не стреляли из оружия / тулгана
    end

    local function setToastCursor(on)
        if on == toastCursor then return end
        toastCursor = on
        if on then mouseWas = input.isMouseDown(MOUSE.LEFT) end   -- зажатая ЛКМ не считается кликом
        syncCursor()
    end

    -- чат (и Esc, которым его закрывают) сбрасывает курсор игры, а наш флаг при этом остаётся «включён» —
    -- поэтому курсор включается заново, пока нужно окно или режим Alt + T
    local function reassertCursor(withLock)
        if not (isOpen or toastCursor) then return end
        pcall(function() input.enableCursor(true) end)
        if withLock then pcall(function() input.lockControls(true) end) end
    end

    -- ---------- сигнал о новом запросе (создан на клиенте владельца, поэтому слышишь только ты) ----------
    local reqSound = nil
    do
        local ok, snd = pcall(sound.create, owner(), SND_REQUEST)
        if ok and snd then
            reqSound = snd
            pcall(function() snd:setVolume(SND_REQUEST_VOL) end)
        end
    end

    local function playRequestSound()
        if reqSound then
            pcall(function()
                reqSound:stop()
                reqSound:play()
            end)
        else
            -- запасной путь: звук на клиенте слышен только владельцу
            pcall(function() owner():emitSound(SND_REQUEST, 75, 100, SND_REQUEST_VOL) end)
        end
    end

    -- ---------- поиск по нику ----------
    -- нижний регистр с учётом кириллицы (обычный lower() русские буквы не трогает)
    local function lowerUtf8(str)
        local out, i, n = {}, 1, #str
        while i <= n do
            local c = str:byte(i)
            if c >= 65 and c <= 90 then
                out[#out + 1] = string.char(c + 32)
                i = i + 1
            elseif c == 0xD0 and i < n then
                local d = str:byte(i + 1)
                if d >= 0x90 and d <= 0x9F then
                    out[#out + 1] = string.char(0xD0, d + 0x20)       -- А-П -> а-п
                elseif d >= 0xA0 and d <= 0xAF then
                    out[#out + 1] = string.char(0xD1, d - 0x20)       -- Р-Я -> р-я
                elseif d == 0x81 then
                    out[#out + 1] = string.char(0xD1, 0x91)           -- Ё -> ё
                else
                    out[#out + 1] = string.char(c, d)
                end
                i = i + 2
            else
                out[#out + 1] = string.char(c)
                i = i + 1
            end
        end
        return table.concat(out)
    end

    -- есть ли needle внутри hay (обе строки уже в нижнем регистре); без шаблонов
    local function contains(hay, needle)
        if needle == "" then return true end
        local nl = #needle
        for i = 1, #hay - nl + 1 do
            if hay:sub(i, i + nl - 1) == needle then return true end
        end
        return false
    end

    local function trimSpaces(str)
        local i, j = 1, #str
        while i <= j and str:byte(i) <= 32 do i = i + 1 end
        while j >= i and str:byte(j) <= 32 do j = j - 1 end
        return str:sub(i, j)
    end

    -- обрезка до maxBytes байт, не ломая UTF-8
    local function cutBytes(str, maxBytes)
        if #str <= maxBytes then return str end
        local cut = maxBytes
        while cut > 1 do
            local c = str:byte(cut + 1)
            if c and c >= 128 and c < 192 then cut = cut - 1 else break end
        end
        return str:sub(1, cut)
    end

    local function setSearch(text)
        if text:sub(1, 1) == "!" then text = "" end   -- команды (!имя ...) — не поиск
        text = cutBytes(trimSpaces(text), 40)
        if text == searchText then return end
        searchText = text
        searchLow = lowerUtf8(text)
        page = 1
        rowsDirty = true
    end

    -- подпись клавиши чата для подсказки
    local CHAT_KEY = "Y"
    do
        local ok, k = pcall(function() return input.lookupBinding("messagemode") end)
        if ok and k then CHAT_KEY = tostring(k):upper() end
    end

    -- сервер должен знать, что чат открыт ради поиска: тогда Enter не отправит текст в общий чат
    local function sendSearching(on)
        net.start("sp_search")
        net.writeBool(on)
        net.send()
    end

    -- строки игроков для окна двери (онлайн + игроки из чёрного списка, которых сейчас нет на сервере), с учётом поиска
    local function buildRows()
        rowsDirty = false
        rows = {}
        local seen = {}
        for _, p in ipairs(list) do
            if p:isValid() then
                local sid = p:getSteamID()
                seen[sid] = true
                local nm = p:getName()
                rows[#rows + 1] = { sid = sid, name = nm, key = lowerUtf8(nm) }
            end
        end
        if cur and cur.bl then
            for sid, nm in pairs(cur.bl) do
                if not seen[sid] then
                    local full = tostring(nm) .. " (офлайн)"
                    rows[#rows + 1] = { sid = sid, name = full, key = lowerUtf8(full) }
                end
            end
        end
        table.sort(rows, function(x, y) return x.key < y.key end)

        -- поиск: оставляем тех, в чьём нике есть введённая часть
        if searchLow ~= "" then
            local found = {}
            for _, rw in ipairs(rows) do
                if contains(rw.key, searchLow) then found[#found + 1] = rw end
            end
            rows = found
        end
    end

    -- ---------- открыть / закрыть окно ----------
    local function closeWindow()
        if not isOpen then return end
        flushDist()
        isOpen = false
        cur = nil
        drag = nil
        distDirty = false
        appliedUntil = 0
        delArmedUntil = 0
        if chatOpen then
            chatOpen = false
            sendSearching(false)
        end
        pendingClearAt = nil
        searchText, searchLow = "", ""
        syncCursor()   -- курсор остаётся, если включён Alt + T
    end

    -- вид (view) нужно выставить ДО вызова
    local function openWindow()
        if isOpen then return end
        isOpen = true
        page = 1
        drag = nil
        distDirty = false
        appliedUntil = 0
        delArmedUntil = 0
        rebuild()
        local sw, sh = screenSize()
        wx = math.floor((sw - WIN_W) / 2)
        wy = math.floor((sh - WIN_H) / 2)
        pcall(function() enableHud(owner(), true) end)
        syncCursor()
        mouseWas = input.isMouseDown(MOUSE.LEFT)         -- зажатая ЛКМ при открытии не считается кликом
        nWas = input.isKeyDown(SETTINGS_KEY)
        mWas = input.isKeyDown(MANAGER_KEY)
    end

    pcall(function() enableHud(owner(), true) end)

    -- ---------- сообщения от сервера ----------
    net.receive("sp_door", function()
        local t = net.readTable()
        if t.show then
            -- ответ на N (дверь под прицелом) или на выбор двери в менеджере
            if not (isOpen and view == "door" and cur and cur.id == t.id) then
                page = 1
                delArmedUntil = 0
            end
            cur = t
            view = "door"
            rowsDirty = true
            openWindow()
        elseif isOpen and view == "door" and cur and cur.id == t.id then
            -- обновление уже открытой двери (после кнопок, переименования и т.п.)
            if distDirty then t.dist = cur.dist end
            cur = t
            rowsDirty = true
        end
    end)

    net.receive("sp_list", function()
        doorList = net.readTable()
    end)

    net.receive("sp_gone", function()
        local id = net.readUInt(32)
        if isOpen and view == "door" and cur and cur.id == id then
            distDirty = false
            cur = nil
            view = "list"
            page = 1
            delArmedUntil = 0
            requestList()
        elseif isOpen and view == "list" then
            requestList()
        end
    end)

    net.receive("sp_applied", function()
        appliedCount = net.readUInt(16)
        appliedUntil = timer.curtime() + 2.5
    end)

    net.receive("sp_req", function()
        local t = net.readTable()
        reqs[#reqs + 1] = t
        if #reqs > 20 then table.remove(reqs, 1) end
        alertUntil = timer.curtime() + 3   -- окошко мигает
        playRequestSound()
    end)

    net.receive("sp_reqend", function()
        local rid = net.readUInt(32)
        for i, r in ipairs(reqs) do
            if r.rid == rid then
                table.remove(reqs, i)
                break
            end
        end
    end)

    -- менеджер дверей обновляется раз в секунду, пока открыт (чтобы видеть открыта / закрыта дверь)
    timer.create("sp_poll", 1, 0, function()
        if isOpen and view == "list" then requestList() end
    end)

    -- ---------- клавиши ----------
    local function typing()
        local ok, r = pcall(function() return owner():isTyping() end)
        return ok and r
    end

    -- N: окно двери под прицелом (или закрыть окно)
    local function toggleWindow()
        local now = timer.curtime()
        if now - lastToggle < 0.25 then return end
        lastToggle = now
        if isOpen then
            closeWindow()
        else
            net.start("sp_open")
            net.send()
        end
    end

    -- M: менеджер дверей (или закрыть его / вернуться из окна двери к списку)
    local function toggleManager()
        local now = timer.curtime()
        if now - lastToggle < 0.25 then return end
        lastToggle = now
        if isOpen and view == "list" then
            closeWindow()
        elseif isOpen then
            flushDist()
            cur = nil
            view = "list"
            page = 1
            delArmedUntil = 0
            requestList()
        else
            view = "list"
            cur = nil
            openWindow()
            requestList()
        end
    end

    -- N / M -> окна; ← / → -> ответ на запрос доступа; Alt + ПКМ -> выбрать проп; Alt + Mouse5 -> сбросить последние двери
    hook.add("inputPressed", "sp_keys", function(key)
        if typing() then return end

        -- Alt + T: курсор для кнопок окошка запросов (когда открыто окно N / M, курсор и так есть)
        if key == TOAST_CURSOR_KEY and input.isKeyDown(KEY.LALT) then
            if not isOpen and #reqs > 0 then setToastCursor(not toastCursor) end
            return
        end

        if key == SETTINGS_KEY then
            toggleWindow()
            return
        end
        if key == MANAGER_KEY then
            toggleManager()
            return
        end

        if #reqs > 0 then
            if key == REQ_ACCEPT_KEY then
                answerFirst(true)
                return
            elseif key == REQ_DENY_KEY then
                answerFirst(false)
                return
            end
        end

        if isOpen or toastCursor then return end
        if not input.isKeyDown(KEY.LALT) then return end

        if key == MOUSE.RIGHT then
            net.start("sp_pick")
            net.send()
        elseif key == MOUSE5 then
            net.start("sp_reset")
            net.send()
        end
    end)

    -- ---------- поиск по нику: пока в окне двери открыт чат, набираемый текст читается на лету ----------
    hook.add("StartChat", "sp_chat_start", function()
        if isOpen and view == "door" and not chatOpen then
            chatOpen = true
            pendingClearAt = nil
            sendSearching(true)
        end
    end)

    hook.add("ChatTextChanged", "sp_chat_text", function(text)
        if not chatOpen then return end
        if text == "" then
            pendingClearAt = timer.curtime()   -- возможно, чат просто закрывается — подождём, прежде чем стирать поиск
        else
            pendingClearAt = nil
            setSearch(text)
        end
    end)

    hook.add("FinishChat", "sp_chat_end", function()
        -- Esc / Enter закрыли чат: игра убирает курсор — возвращаем (несколько раз подряд, пока чат окончательно закроется)
        if isOpen or toastCursor then
            cursorForceUntil = timer.curtime() + 0.8
            reassertCursor(true)
        end
        if not chatOpen then return end
        chatOpen = false
        pendingClearAt = nil   -- закрытие чата найденное не стирает
        sendSearching(false)
    end)

    -- ---------- рисование ----------
    local function inside(b)
        return mx >= b.x1 and mx <= b.x2 and my >= b.y1 and my <= b.y2
    end

    -- невидимая зона клика
    local function hit(act, x, y, w, h, arg)
        local b = { act = act, arg = arg, x1 = x, y1 = y, x2 = x + w, y2 = y + h }
        buttons[#buttons + 1] = b
        return b
    end

    -- кнопка: рисуется и запоминается для обработки клика
    local function button(act, x, y, w, h, col, colHover, arg)
        local b = hit(act, x, y, w, h, arg)
        render.setColor(inside(b) and colHover or col)
        render.drawRectFast(x, y, w, h)
        return b
    end

    -- стрелка-шеврон: dir = -1 влево, 1 вправо
    local function chevron(x, y, dir)
        for o = -1, 1 do
            render.drawLine(x - dir * 8 + o, y - 14, x + dir * 8 + o, y)
            render.drawLine(x + dir * 8 + o, y, x - dir * 8 + o, y + 14)
        end
    end

    -- крестик закрытия
    local function cross(x, y, r)
        for o = -1, 1 do
            render.drawLine(x - r + o, y - r, x + r + o, y + r)
            render.drawLine(x - r + o, y + r, x + r + o, y - r)
        end
    end

    -- действия кнопок
    local function press(b)
        local a = b.act
        if a == "close" then
            closeWindow()
        elseif a == "back" then
            flushDist()
            cur = nil
            view = "list"
            page = 1
            delArmedUntil = 0
            requestList()
        elseif a == "title" then
            drag, dragDX, dragDY = "win", mx - wx, my - wy
        elseif a == "slider" then
            drag = "slider"
            sliderSet(mx)
        elseif a == "dm" then
            setDist(cur.dist - DIST_STEP)
        elseif a == "dp" then
            setDist(cur.dist + DIST_STEP)
        elseif a == "all_on" or a == "all_off" then
            net.start("sp_all")
            net.writeUInt(cur.id, 32)
            net.writeBool(a == "all_on")
            net.send()
        elseif a == "reqmode" then
            net.start("sp_reqmode")
            net.writeUInt(cur.id, 32)
            net.writeBool(not (cur.req == true))
            net.send()
        elseif a == "row" then
            net.start("sp_toggle")
            net.writeUInt(cur.id, 32)
            net.writeString(b.arg)
            net.send()
        elseif a == "sclear" then
            setSearch("")
        elseif a == "black" then
            net.start("sp_black")
            net.writeUInt(cur.id, 32)
            net.writeString(b.arg)
            net.send()
        elseif a == "apply" then
            flushDist()   -- сначала уходит актуальное расстояние, потом команда «применить»
            net.start("sp_apply")
            net.writeUInt(cur.id, 32)
            net.send()
        elseif a == "del" then
            if timer.curtime() < delArmedUntil then
                delArmedUntil = 0
                net.start("sp_del")
                net.writeUInt(cur.id, 32)
                net.send()
            else
                delArmedUntil = timer.curtime() + 3   -- нужно нажать ещё раз
            end
        elseif a == "pick" then
            net.start("sp_sel")
            net.writeUInt(b.arg, 32)
            net.send()
        elseif a == "req_yes" then
            answer(b.arg, true)
        elseif a == "req_no" then
            answer(b.arg, false)
        elseif a == "prev" then
            page = page - 1
        elseif a == "next" then
            page = page + 1
        end
    end

    -- переключатель страниц (на первой / последней странице тускнеет)
    local function drawPager(X, py, pages)
        local canPrev, canNext = page > 1, page < pages
        button("prev", X + 20, py, 90, 34,
            canPrev and C.nav or C.navDis, canPrev and C.navH or C.navDis)
        button("next", X + WIN_W - 110, py, 90, 34,
            canNext and C.nav or C.navDis, canNext and C.navH or C.navDis)
        render.setColor(canPrev and C.white or C.navDisT)
        chevron(X + 65, py + 17, -1)
        render.setColor(canNext and C.white or C.navDisT)
        chevron(X + WIN_W - 65, py + 17, 1)

        render.setFont(small)
        render.setColor(C.dim)
        render.drawSimpleText(X + WIN_W / 2, py + 17, "Стр. " .. page .. "/" .. pages, TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
    end

    -- ---------- вид «менеджер дверей» (M) ----------
    local function drawListView(X, Y)
        button("title", X, Y, WIN_W - 44, 44, C.title, C.titleH)
        render.setFont(font)
        render.setColor(C.white)
        render.drawSimpleText(X + (WIN_W - 44) / 2, Y + 22, "ДВЕРИ  (" .. #doorList .. ")", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
        button("close", X + WIN_W - 44, Y, 44, 44, C.close, C.closeH)
        render.setColor(C.white)
        cross(X + WIN_W - 22, Y + 22, 8)

        local pages = math.max(1, math.ceil(#doorList / PER_LIST))
        page = clamp(page, 1, pages)
        local first = (page - 1) * PER_LIST

        for i = 1, PER_LIST do
            local dd = doorList[first + i]
            if not dd then break end
            local ry = Y + 58 + (i - 1) * 46

            button("pick", X + 20, ry, WIN_W - 40, 42, C.btn, C.btnH, dd.id)

            -- точка: зелёная — открыта, жёлтая — закрыта
            render.setColor(dd.open and C.dotOpen or C.dotShut)
            render.drawRectFast(X + 32, ry + 16, 10, 10)

            render.setFont(small)
            render.setColor(C.white)
            render.drawSimpleText(X + 52, ry + 21, fit(doorName(dd.name, dd.id), 170), TEXT_ALIGN.LEFT, TEXT_ALIGN.CENTER)

            local info = dd.dist .. " · " .. (dd.all and "всем" or "список") .. (dd.req and " · запрос" or "")
            render.setFont(tiny)
            render.setColor(C.dim)
            render.drawSimpleText(X + WIN_W - 32, ry + 21, info, TEXT_ALIGN.RIGHT, TEXT_ALIGN.CENTER)
        end

        if #doorList == 0 then
            render.setFont(small)
            render.setColor(C.dim)
            render.drawSimpleText(X + WIN_W / 2, Y + 200, "Дверей пока нет", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
            render.setFont(tiny)
            render.setColor(C.faint)
            render.drawSimpleText(X + WIN_W / 2, Y + 228, "Alt + ПКМ — выбери два пропа", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
        end

        drawPager(X, Y + 572, pages)

        render.setFont(tiny)
        render.setColor(C.faint)
        render.drawSimpleText(X + WIN_W / 2, Y + WIN_H - 11, "M — закрыть  ·  нажми на дверь, чтобы настроить", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
    end

    -- ---------- вид «настройки двери» (N) ----------
    local function drawDoorView(X, Y)
        local allOn = cur.all == true

        -- заголовок: назад к списку / имя двери (за него таскается окно) / закрыть
        button("back", X, Y, 44, 44, C.titleH, C.navH)
        render.setColor(C.white)
        chevron(X + 22, Y + 22, -1)
        button("title", X + 44, Y, WIN_W - 88, 44, C.title, C.titleH)
        render.setFont(font)
        render.setColor(C.white)
        render.drawSimpleText(X + WIN_W / 2, Y + 22, fit(doorName(cur.name, cur.id), WIN_W - 120), TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
        button("close", X + WIN_W - 44, Y, 44, 44, C.close, C.closeH)
        render.setColor(C.white)
        cross(X + WIN_W - 22, Y + 22, 8)

        render.setFont(tiny)
        render.setColor(C.faint)
        render.drawSimpleText(X + WIN_W / 2, Y + 58, "Переименовать: напиши в чат  !имя Новое название", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)

        -- расстояние открывания
        render.setFont(small)
        render.setColor(C.dim)
        render.drawSimpleText(X + 20, Y + 84, "Расстояние открывания", TEXT_ALIGN.LEFT, TEXT_ALIGN.CENTER)
        render.setColor(C.white)
        render.drawSimpleText(X + WIN_W - 20, Y + 84, tostring(cur.dist), TEXT_ALIGN.RIGHT, TEXT_ALIGN.CENTER)

        local by = Y + 100
        button("dm", X + 20, by, 44, 36, C.btn, C.btnH)
        button("dp", X + WIN_W - 64, by, 44, 36, C.btn, C.btnH)
        render.setFont(font)
        render.setColor(C.white)
        render.drawSimpleText(X + 42, by + 18, "-", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
        render.drawSimpleText(X + WIN_W - 42, by + 18, "+", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)

        trackX1, trackX2 = X + 82, X + WIN_W - 82
        hit("slider", trackX1 - 8, by, trackX2 - trackX1 + 16, 36)
        if drag == "slider" then sliderSet(mx) end

        local frac = (cur.dist - MIN_DIST) / (MAX_DIST - MIN_DIST)
        local kx = math.floor(trackX1 + clamp(frac, 0, 1) * (trackX2 - trackX1))
        render.setColor(C.track)
        render.drawRectFast(trackX1, by + 14, trackX2 - trackX1, 8)
        render.setColor(C.fill)
        render.drawRectFast(trackX1, by + 14, kx - trackX1, 8)
        render.setColor(C.knob)
        render.drawRectFast(kx - 7, by + 4, 14, 28)

        -- режим доступа
        render.setFont(small)
        render.setColor(C.dim)
        render.drawSimpleText(X + 20, Y + 152, "Доступ", TEXT_ALIGN.LEFT, TEXT_ALIGN.CENTER)
        if not allOn then
            render.setFont(tiny)
            render.setColor(C.faint)
            render.drawSimpleText(X + WIN_W - 20, Y + 152, "тебе открыто всегда", TEXT_ALIGN.RIGHT, TEXT_ALIGN.CENTER)
        end

        local bw = (WIN_W - 50) / 2
        local lx, rx, my2 = X + 20, X + 30 + bw, Y + 168
        render.setColor(C.white)
        render.drawRectFast((allOn and lx or rx) - 3, my2 - 3, bw + 6, 46)
        button("all_on",  lx, my2, bw, 40,
            allOn and C.allOn or C.allOnD, C.allOnH)
        button("all_off", rx, my2, bw, 40,
            (not allOn) and C.allOff or C.allOffD, C.allOffH)
        render.setFont(small)
        render.setColor(C.white)
        render.drawSimpleText(lx + bw / 2, my2 + 20, "ОТКРЫТЬ ВСЕМ", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
        render.drawSimpleText(rx + bw / 2, my2 + 20, "ПО СПИСКУ", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)

        -- запрос доступа по E (включается отдельно для каждой двери)
        local reqOn = cur.req == true
        button("reqmode", X + 20, Y + 220, WIN_W - 40, 36,
            reqOn and C.rowOn or C.btn, reqOn and C.rowOnH or C.btnH)
        render.setFont(small)
        render.setColor(C.white)
        render.drawSimpleText(X + WIN_W / 2, Y + 238, "ЗАПРОС ДОСТУПА ПО E:  " .. (reqOn and "ВКЛ" or "ВЫКЛ"), TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)

        -- поиск по нику: нажми клавишу чата и пиши — список фильтруется на лету (Enter в общий чат не уходит)
        local sy = Y + 262
        render.setColor(chatOpen and C.fill or C.border)
        render.drawRectFast(X + 20, sy, WIN_W - 112, 32)
        render.setColor(C.row)
        render.drawRectFast(X + 22, sy + 2, WIN_W - 116, 28)
        if searchText ~= "" then
            render.setFont(small)
            render.setColor(C.white)
            local caret = (chatOpen and math.floor(timer.curtime() * 2) % 2 == 0) and "|" or ""
            render.drawSimpleText(X + 32, sy + 16, fit(searchText, WIN_W - 150) .. caret, TEXT_ALIGN.LEFT, TEXT_ALIGN.CENTER)
            button("sclear", X + WIN_W - 84, sy, 64, 32, C.btn, C.btnH)
            render.setFont(tiny)
            render.setColor(C.white)
            render.drawSimpleText(X + WIN_W - 52, sy + 16, "СБРОС", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
        else
            render.setFont(tiny)
            render.setColor(C.faint)
            render.drawSimpleText(X + 32, sy + 16,
                chatOpen and "пиши часть ника..." or ("Поиск: нажми " .. CHAT_KEY .. " и пиши часть ника"),
                TEXT_ALIGN.LEFT, TEXT_ALIGN.CENTER)
        end

        -- строки игроков: слева ник, справа «ДОСТУП / НЕТ» и кнопка «ЧС» (чёрный список)
        if rowsDirty then buildRows() end
        local pages = math.max(1, math.ceil(#rows / PER_PAGE))
        page = clamp(page, 1, pages)

        local first = (page - 1) * PER_PAGE
        for i = 1, PER_PAGE do
            local rw = rows[first + i]
            if not rw then break end

            local ry  = Y + 302 + (i - 1) * 38
            local sid = rw.sid
            local on    = cur.acc ~= nil and cur.acc[sid] == true
            local black = cur.bl ~= nil and cur.bl[sid] ~= nil

            -- фон строки и ник
            render.setColor(black and C.allOffD or (allOn and C.rowAll or C.row))
            render.drawRectFast(X + 20, ry, WIN_W - 40, 34)
            render.setFont(small)
            render.setColor(black and C.nameBlk or (allOn and C.rowAllT or C.white))
            render.drawSimpleText(X + 32, ry + 17, fit(rw.name, 222), TEXT_ALIGN.LEFT, TEXT_ALIGN.CENTER)

            -- доступ
            local ax = X + 262
            if black then
                render.setColor(C.navDis)
                render.drawRectFast(ax, ry + 3, 94, 28)
                render.setColor(C.nameBlk)
                render.drawSimpleText(ax + 47, ry + 17, "ЗАПРЕТ", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
            elseif allOn then
                -- открыто всем: кнопка только для вида
                render.setColor(C.allOnD)
                render.drawRectFast(ax, ry + 3, 94, 28)
                render.setColor(C.rowAllT)
                render.drawSimpleText(ax + 47, ry + 17, "ДОСТУП", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
            else
                button("row", ax, ry + 3, 94, 28,
                    on and C.rowOn or C.btn, on and C.rowOnH or C.btnH, sid)
                render.setColor(C.white)
                render.drawSimpleText(ax + 47, ry + 17, on and "ДОСТУП" or "НЕТ", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
            end

            -- чёрный список
            button("black", X + 362, ry + 3, 54, 28,
                black and C.allOff or C.btn, black and C.allOffH or C.btnH, sid)
            render.setColor(black and C.white or C.dim)
            render.drawSimpleText(X + 389, ry + 17, "ЧС", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
        end

        if #rows == 0 then
            render.setFont(small)
            render.setColor(C.dim)
            render.drawSimpleText(X + WIN_W / 2, Y + 360,
                searchText ~= "" and "Никого не найдено" or "Других игроков нет", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
        end

        drawPager(X, Y + 494, pages)

        -- применить настройки этой двери ко всем существующим дверям
        local ay = Y + 534
        local label
        if timer.curtime() < appliedUntil then
            if appliedCount > 0 then
                label = "ПРИМЕНЕНО КО ВСЕМ ДВЕРЯМ (" .. (appliedCount + 1) .. ")"
                button("apply", X + 20, ay, WIN_W - 40, 38, C.allOn, C.allOnH)
            else
                label = "ДРУГИХ ДВЕРЕЙ НЕТ"
                button("apply", X + 20, ay, WIN_W - 40, 38, C.btn, C.btnH)
            end
        else
            label = "ПРИМЕНИТЬ КО ВСЕМ ДВЕРЯМ"
            button("apply", X + 20, ay, WIN_W - 40, 38, C.nav, C.navH)
        end
        render.setFont(small)
        render.setColor(C.white)
        render.drawSimpleText(X + WIN_W / 2, ay + 19, label, TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)

        -- удалить эту дверь (с подтверждением вторым нажатием)
        local dy = Y + 578
        local armed = timer.curtime() < delArmedUntil
        if armed then
            button("del", X + 20, dy, WIN_W - 40, 38, C.allOff, C.allOffH)
        else
            button("del", X + 20, dy, WIN_W - 40, 38, C.allOffD, C.allOff)
        end
        render.setFont(small)
        render.setColor(C.white)
        render.drawSimpleText(X + WIN_W / 2, dy + 19,
            armed and "ТОЧНО УДАЛИТЬ? НАЖМИ ЕЩЁ РАЗ" or "УДАЛИТЬ ЭТУ ДВЕРЬ", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)

        render.setFont(tiny)
        render.setColor(C.faint)
        render.drawSimpleText(X + WIN_W / 2, Y + WIN_H - 11, "N — закрыть  ·  M — список дверей", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
    end

    -- ---------- уведомления о запросах доступа (видны всегда, кнопки — когда открыто окно с курсором) ----------
    local function toastButton(act, rid, x, y, w, h, col, colH, label)
        local b = { act = act, arg = rid, x1 = x, y1 = y, x2 = x + w, y2 = y + h }
        if isOpen or toastCursor then buttons[#buttons + 1] = b end   -- кликабельны только при включённом курсоре
        render.setColor(inside(b) and colH or col)
        render.drawRectFast(x, y, w, h)
        render.setColor(C.white)
        render.drawSimpleText(x + w / 2, y + h / 2, label, TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
    end

    -- маленькое окно справа сверху: все ожидающие запросы (первые три), мигает при новом запросе
    local function drawToasts(sw)
        local n = math.min(#reqs, 3)
        if n == 0 then return end

        local pw = 320
        local px, py0 = sw - pw - 20, 20
        local ph = 30 + n * 82 + 24
        local now = timer.curtime()
        local hot = now < alertUntil and math.floor(now * 4) % 2 == 0

        -- рамка, фон, заголовок
        render.setColor(hot and C.toastHot or C.toastB)
        render.drawRectFast(px - 2, py0 - 2, pw + 4, ph + 4)
        render.setColor(C.toastBg)
        render.drawRectFast(px, py0, pw, ph)
        render.setColor(hot and C.toastHot or C.toastHead)
        render.drawRectFast(px, py0, pw, 30)
        render.setFont(small)
        render.setColor(hot and C.black or C.white)
        render.drawSimpleText(px + pw / 2, py0 + 15, "ЗАПРОСЫ ДОСТУПА  (" .. #reqs .. ")", TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)

        for i = 1, n do
            local r = reqs[i]
            local ry = py0 + 30 + (i - 1) * 82

            if i > 1 then
                render.setColor(C.toastB)
                render.drawRectFast(px + 10, ry, pw - 20, 1)
            end

            render.setFont(small)
            render.setColor(C.white)
            render.drawSimpleText(px + 10, ry + 16, fit(tostring(r.pname), pw - 20), TEXT_ALIGN.LEFT, TEXT_ALIGN.CENTER)
            render.setFont(tiny)
            render.setColor(C.dim)
            render.drawSimpleText(px + 10, ry + 38, fit("просит открыть: " .. tostring(r.dname), pw - 20), TEXT_ALIGN.LEFT, TEXT_ALIGN.CENTER)

            -- подсказки клавиш только у первого в очереди: клавиши отвечают именно ему
            local yesLabel = i == 1 and ("ВПУСТИТЬ  [" .. ACCEPT_LABEL .. "]") or "ВПУСТИТЬ"
            local noLabel  = i == 1 and ("ОТКАЗАТЬ  [" .. DENY_LABEL .. "]") or "ОТКАЗАТЬ"
            toastButton("req_yes", r.rid, px + 10,  ry + 48, 145, 26, C.allOn,  C.allOnH,  yesLabel)
            toastButton("req_no",  r.rid, px + 165, ry + 48, 145, 26, C.allOff, C.allOffH, noLabel)
        end

        render.setFont(tiny)
        render.setColor(C.faint)
        local hint
        if toastCursor then
            hint = "Alt+T — убрать курсор"
        elseif isOpen then
            hint = "нажимай кнопки"
        else
            hint = "Alt+T — курсор для кнопок"
        end
        render.drawSimpleText(px + pw / 2, py0 + ph - 12, hint, TEXT_ALIGN.CENTER, TEXT_ALIGN.CENTER)
    end

    hook.add("drawhud", "sp_window", function()
        -- запросов не осталось — курсор Alt + T выключается сам
        if toastCursor and #reqs == 0 then setToastCursor(false) end
        if not isOpen and #reqs == 0 then return end

        local sw, sh = screenSize()
        buttons = {}
        local pressed, down = false, false

        if pendingClearAt and chatOpen and timer.curtime() - pendingClearAt >= 0.15 then
            pendingClearAt = nil
            setSearch("")   -- текст в чате стёрли и чат остался открытым
        end

        if isOpen or toastCursor then
            local nowC = timer.curtime()
            if nowC < cursorForceUntil or nowC >= cursorNext then
                cursorNext = nowC + 0.25
                reassertCursor(false)   -- страховка: курсор мог пропасть из-за чата, меню и т.п.
            end

            mx, my = input.getCursorPos()
            mx, my = mx or 0, my or 0

            down = input.isMouseDown(MOUSE.LEFT)
            pressed = down and not mouseWas
            mouseWas = down
        else
            mx, my = -1, -1   -- курсор не включён: подсветки и кликов нет
        end

        if isOpen then
            -- резервный вариант клавиш N / M по фронту нажатия, если inputPressed почему-то не дошёл
            local nNow, mNow = input.isKeyDown(SETTINGS_KEY), input.isKeyDown(MANAGER_KEY)
            local nEdge, mEdge = nNow and not nWas, mNow and not mWas
            nWas, mWas = nNow, mNow
            if not typing() then
                if nEdge then toggleWindow() elseif mEdge then toggleManager() end
            end
        end

        if isOpen then
            -- перетаскивание окна
            if drag == "win" then
                if down then
                    wx = clamp(mx - dragDX, 0, math.max(0, sw - WIN_W))
                    wy = clamp(my - dragDY, 0, math.max(0, sh - WIN_H))
                else
                    drag = nil
                end
            elseif drag == "slider" and not input.isMouseDown(MOUSE.LEFT) then
                drag = nil
            end

            local X, Y = wx, wy

            -- рамка и фон
            render.setColor(C.border)
            render.drawRectFast(X - 2, Y - 2, WIN_W + 4, WIN_H + 4)
            render.setColor(C.bg)
            render.drawRectFast(X, Y, WIN_W, WIN_H)

            if view == "list" then
                drawListView(X, Y)
            elseif cur then
                drawDoorView(X, Y)
            end
        end

        drawToasts(sw)

        -- клик: берём самую верхнюю кнопку под курсором (уведомления лежат поверх окна)
        if pressed and (isOpen or toastCursor) then
            for i = #buttons, 1, -1 do
                if inside(buttons[i]) then
                    press(buttons[i])
                    break
                end
            end
        end

        -- расстояние уходит на сервер не чаще 10 раз в секунду (последнее значение улетит обязательно)
        if distDirty and timer.curtime() - lastDistSend >= 0.1 then
            flushDist()
        end
    end)

end

