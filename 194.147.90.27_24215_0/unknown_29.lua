-- oink.industries
-- lua source: SF:chip_switcher.txt
--@name Chip Switcher
--@author СКИБОБ
--@shared
--@outputs Slot1:number Slot2:number Slot3:number

-- Клавиши читаются на клиенте (inputPressed) и отправляются на сервер через net.
-- Выходы Slot1..Slot3 надо соединить проводом со входом Active на каждом чипе.

-- ===================== НАСТРОЙКИ =====================
local SLOTS      = 3
local DELAY      = 0.3
local START_SLOT = 1
local START_DELAY = 2      -- сек: ждём, пока чипы загрузятся и подключатся проводами, и только потом включаем START_SLOT
local TOGGLE_OFF = false
local DEBUG      = false   -- false: убрать отладочные сообщения

-- Код клавиши -> номер чипа (0 = выключить все).
-- Основной ряд: 8/9/10 = клавиши 7/8/9, 1 = клавиша 0
-- Нампад: 44/45/46 = PAD 7/8/9, 37 = PAD 0
local KEYS = {
    [8] = 1,  [9] = 2,  [10] = 3,  [1] = 0,
    [44] = 1, [45] = 2, [46] = 3,   [37] = 0,
}
-- ======================================================

if SERVER then
    local outs = {}
    for i = 1, SLOTS do outs["Slot" .. i] = "number" end
    wire.adjustPorts({}, outs)

    local active = 0
    local busy = false

    local function setOutputs(n)
        for i = 1, SLOTS do
            wire.ports["Slot" .. i] = (i == n) and 1 or 0
        end
    end

    local function switchTo(n)
        if busy then return end

        if n == active then
            if not (TOGGLE_OFF and n ~= 0) then return end
            n = 0
        end

        busy = true
        setOutputs(0)
        timer.simple(DELAY, function()
            setOutputs(n)
            active = n
            busy = false
            print(n == 0 and "Все чипы выключены" or ("Активен чип #" .. n))
        end)
    end

    -- Основной путь: команда от клиента владельца
    net.receive("chip_switcher_key", function(len, ply)
        if ply ~= owner() then return end
        local n = net.readUInt(8)
        if n <= SLOTS then switchTo(n) end
    end)

    -- Запасной путь: серверный хук (если сработает, дубль отсеет busy)
    hook.add("PlayerButtonDown", "chip_switcher_keys", function(ply, key)
        if ply ~= owner() then return end
        local n = KEYS[key]
        if n ~= nil then switchTo(n) end
    end)

    -- Старт: сначала все выходы в 0, потом (после START_DELAY) стартовый слот
    -- включается как обычное переключение, то есть 0 -> 1. Если сразу выставить 1,
    -- чип на этом слоте может загрузиться позже и не заметить, что вход уже включён.
    setOutputs(0)
    active = 0
    busy = true
    print("Переключатель запущен")
    timer.simple(START_DELAY, function()
        busy = false
        if START_SLOT > 0 then switchTo(START_SLOT) end
    end)
else
    -- Клиент: слушаем клавиши только у владельца
    if player() ~= owner() then return end

    hook.add("inputPressed", "chip_switcher_client", function(key)
        if DEBUG then print("клавиша: " .. tostring(key)) end
        local n = KEYS[key]
        if n == nil then return end
        net.start("chip_switcher_key")
        net.writeUInt(n, 8)
        net.send()
    end)
end
