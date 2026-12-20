-- oink.industries
-- lua source: addons/wiremod+wireextras/lua/wire/wire_paths.lua
-- wire_paths.lua
--
-- This file implements syncing of wire paths, which are the visual
-- component of wires.
--
-- Conceptually, a wire path has a material, a color, and a non-zero width, as
-- well as a non-empty polyline along the wire. (Each point in the line
-- has both a parent entity, and a local offset from that entity.)
--

if not WireLib then return end

-- Константы безопасности сетевого буфера (защита от переполнения 64 КБ и рассинхрона)
local MAX_PATH_POINTS = 512
local MAX_BATCH_ENTITIES = 64

if CLIENT then
	local CLIENT_FLUSH_INTERVAL = 0.25 -- Максимум 4 пакета в секунду вместо 66 пакетов/сек

	-- Прием путей от сервера
	net.Receive("WireLib.Paths.TransmitPath", function(length)
		local ent = net.ReadEntity()
		if not IsValid(ent) then return end

		local name = net.ReadString()
		local width = net.ReadFloat()

		if width <= 0 then
			if ent.WirePaths then
				ent.WirePaths[name] = nil
			end
			return
		end

		local path = {
			Entity = ent,
			Name = name,
			Width = width,
			StartPos = net.ReadVector(),
			Material = net.ReadString(),
			Color = net.ReadColor(),
			Path = {}
		}

		local num_points = math.min(net.ReadUInt(16), MAX_PATH_POINTS)
		for i = 1, num_points do
			path.Path[i] = {
				Entity = net.ReadEntity(),
				Pos = net.ReadVector()
			}
		end

		if ent.WirePaths == nil then
			ent.WirePaths = {}
		end
		ent.WirePaths[name] = path
	end)

	-- Клиентский агрегатор запросов WireLib.Paths.RequestPaths:
	-- собирает одиночные вызовы от десятков спавнящихся E2/Wire-сущностей в один батч-пакет,
	-- полностью предотвращая срабатывание серверного анти-DDoS (66 пакетов/сек)
	WireLib._RawNetStart = WireLib._RawNetStart or net.Start
	WireLib._RawNetWriteEntity = WireLib._RawNetWriteEntity or net.WriteEntity
	WireLib._RawNetSendToServer = WireLib._RawNetSendToServer or net.SendToServer

	local raw_net_Start = WireLib._RawNetStart
	local raw_net_WriteEntity = WireLib._RawNetWriteEntity
	local raw_net_SendToServer = WireLib._RawNetSendToServer

	local pending_queue = {}
	local pending_lookup = {}
	local pending_head = 1
	local pending_tail = 0
	local pending_count = 0
	local is_capturing_request = false

	local batch_buffer = {}

	local function FlushClientRequests()
		if pending_count <= 0 then
			timer.Remove("WireLib.Paths.ClientBatchFlush")
			return
		end

		local valid_count = 0
		while pending_count > 0 and valid_count < MAX_BATCH_ENTITIES do
			local ent = pending_queue[pending_head]
			pending_queue[pending_head] = nil
			if ent ~= nil then
				pending_lookup[ent] = nil
			end
			pending_head = pending_head + 1
			pending_count = pending_count - 1

			if IsValid(ent) then
				valid_count = valid_count + 1
				batch_buffer[valid_count] = ent
			end
		end

		if pending_count == 0 then
			pending_head = 1
			pending_tail = 0
			timer.Remove("WireLib.Paths.ClientBatchFlush")
		end

		if valid_count > 0 then
			is_capturing_request = false
			raw_net_Start("WireLib.Paths.RequestPaths")
			raw_net_WriteEntity(batch_buffer[1])
			batch_buffer[1] = nil

			if valid_count > 1 then
				net.WriteUInt(valid_count - 1, 8)
				for i = 2, valid_count do
					raw_net_WriteEntity(batch_buffer[i])
					batch_buffer[i] = nil
				end
			end

			raw_net_SendToServer()
		end
	end

	local function QueueEntityPathRequest(ent)
		if not IsValid(ent) or pending_lookup[ent] then return end

		pending_tail = pending_tail + 1
		pending_queue[pending_tail] = ent
		pending_lookup[ent] = true
		pending_count = pending_count + 1

		if not timer.Exists("WireLib.Paths.ClientBatchFlush") then
			timer.Create("WireLib.Paths.ClientBatchFlush", CLIENT_FLUSH_INTERVAL, 0, FlushClientRequests)
		end
	end

	WireLib.Paths = WireLib.Paths or {}
	WireLib.Paths.Request = QueueEntityPathRequest

	net.Start = function(msgName, unreliable)
		if msgName == "WireLib.Paths.RequestPaths" or (isstring(msgName) and string.lower(msgName) == "wirelib.paths.requestpaths") then
			is_capturing_request = true
			return true
		end
		is_capturing_request = false
		return raw_net_Start(msgName, unreliable)
	end

	net.WriteEntity = function(ent)
		if is_capturing_request then
			QueueEntityPathRequest(ent)
			return
		end
		return raw_net_WriteEntity(ent)
	end

	net.SendToServer = function()
		if is_capturing_request then
			is_capturing_request = false
			return
		end
		return raw_net_SendToServer()
	end

	return
end

WireLib.Paths = WireLib.Paths or {}

-- Параметры серверной очереди и защиты
local QUEUE_LIMIT = 4096          -- Вместимость очереди на игрока (достаточно для огромных E2-построек)
local PATHS_PER_TICK = 4          -- Отправка до 4 путей за тик на игрока (быстрая прогрузка без лагов)
local PACKET_MAX_BURST = 30       -- Запас токенов на сетевые пакеты
local PACKET_REFILL_RATE = 15     -- Восстановление токенов пакетов в секунду
local ENT_REQUEST_COOLDOWN = 0.5  -- Защита от повторного спама одной и той же сущностью (сек)

local DEFAULT_COLOR = Color(255, 255, 255, 255)
local SEND_COLOR = Color(255, 255, 255, 255)
local ZERO_VECTOR = Vector(0, 0, 0)

-- O(1) кольцевая очередь с дедупликацией для каждого игрока
local transmit_queues = WireLib.RegisterPlayerTable(setmetatable({}, {
	__index = function(t, ply)
		local q = {
			head = 1,
			tail = 0,
			count = 0,
			items = {},
			lookup = {}
		}
		t[ply] = q
		return q
	end
}))

util.AddNetworkString("WireLib.Paths.RequestPaths")
util.AddNetworkString("WireLib.Paths.TransmitPath")

-- O(1) постановка входа в очередь без дубликатов
local function EnqueueInput(ply, input)
	if not IsValid(ply) or not istable(input) or not IsValid(input.Entity) then return end

	local q = transmit_queues[ply]
	if q.lookup[input] then return end
	if q.count >= QUEUE_LIMIT then return end

	local tail = q.tail + 1
	q.tail = tail
	q.items[tail] = input
	q.lookup[input] = true
	q.count = q.count + 1
end

-- O(1) извлечение входа из очереди (без сдвига элементов table.remove)
local function DequeueInput(ply)
	local q = transmit_queues[ply]
	if not q or q.count <= 0 then return nil end

	local head = q.head
	local input = q.items[head]
	q.items[head] = nil

	if input then
		q.lookup[input] = nil
	end

	q.head = head + 1
	q.count = q.count - 1

	if q.count == 0 then
		q.head = 1
		q.tail = 0
	end

	return input
end

-- Постановка всех валидных проводов сущности в очередь игрока
local function ProcessRequestedEntity(ply, ent, ent_cooldowns, ct)
	if not IsValid(ent) or not istable(ent.Inputs) then return end

	local next_allowed = ent_cooldowns[ent]
	if next_allowed and ct < next_allowed then return end
	ent_cooldowns[ent] = ct + ENT_REQUEST_COOLDOWN

	for _, input in pairs(ent.Inputs) do
		if istable(input) and input.Src then
			WireLib.Paths.Add(input, ply)
		end
	end
end

net.Receive("WireLib.Paths.RequestPaths", function(length, ply)
	if not IsValid(ply) then return end

	local ct = CurTime()

	-- Защита Token Bucket от намеренного сетевого флуда пакетами
	local last_time = ply._WirePathsLastTime or ct
	local elapsed = math.max(0, ct - last_time)
	ply._WirePathsLastTime = ct

	local tokens = math.min(PACKET_MAX_BURST, (ply._WirePathsTokens or PACKET_MAX_BURST) + elapsed * PACKET_REFILL_RATE)
	if tokens < 1 then
		ply._WirePathsTokens = tokens
		return
	end
	ply._WirePathsTokens = tokens - 1

	local ent_cooldowns = ply._WirePathsEntCooldowns
	if not ent_cooldowns then
		ent_cooldowns = setmetatable({}, { __mode = "k" })
		ply._WirePathsEntCooldowns = ent_cooldowns
	end

	-- Чтение первой сущности (совместимо как со старыми, так и с новыми клиентами)
	local first_ent = net.ReadEntity()
	ProcessRequestedEntity(ply, first_ent, ent_cooldowns, ct)

	-- Если клиент прислал батч-пакет с несколькими сущностями, распаковываем остальные
	local bytes_left, bits_left = net.BytesLeft()
	bits_left = bits_left or (bytes_left and bytes_left * 8) or 0

	if bits_left >= 8 then
		local extra_count = math.min(net.ReadUInt(8), MAX_BATCH_ENTITIES)
		for i = 1, extra_count do
			local _, rem_bits = net.BytesLeft()
			if rem_bits and rem_bits < 8 then break end
			local ent = net.ReadEntity()
			ProcessRequestedEntity(ply, ent, ent_cooldowns, ct)
		end
	end
end)

local valid_points_buffer = {}

local function TransmitPath(input, ply)
	if not istable(input) then return false end

	local ent = input.Entity
	if not IsValid(ent) then return false end

	local name = isstring(input.Name) and input.Name or ""
	local width = tonumber(input.Width) or 0

	net.Start("WireLib.Paths.TransmitPath")
	net.WriteEntity(ent)
	net.WriteString(name)

	if not IsValid(input.Src) or width <= 0 then
		net.WriteFloat(0)
	else
		net.WriteFloat(width)
		net.WriteVector(isvector(input.StartPos) and input.StartPos or ZERO_VECTOR)
		net.WriteString(isstring(input.Material) and input.Material or "")

		local c = istable(input.Color) and input.Color or DEFAULT_COLOR
		SEND_COLOR.r = math.Clamp(tonumber(c.r) or 255, 0, 255)
		SEND_COLOR.g = math.Clamp(tonumber(c.g) or 255, 0, 255)
		SEND_COLOR.b = math.Clamp(tonumber(c.b) or 255, 0, 255)
		SEND_COLOR.a = math.Clamp(tonumber(c.a) or 255, 0, 255)
		net.WriteColor(SEND_COLOR)

		-- Предварительная фильтрация точек пути, чтобы заголовок UInt(16)
		-- всегда строго совпадал с количеством реально записанных точек
		local raw_path = input.Path
		local valid_count = 0

		if istable(raw_path) then
			local raw_len = math.min(#raw_path, MAX_PATH_POINTS)
			for i = 1, raw_len do
				local pt = raw_path[i]
				if istable(pt) and isvector(pt.Pos) then
					valid_count = valid_count + 1
					valid_points_buffer[valid_count] = pt
				end
			end
		end

		net.WriteUInt(valid_count, 16)
		for i = 1, valid_count do
			local pt = valid_points_buffer[i]
			valid_points_buffer[i] = nil
			net.WriteEntity(IsValid(pt.Entity) and pt.Entity or NULL)
			net.WriteVector(pt.Pos)
		end
	end

	net.Send(ply)
	return true
end

local function ProcessQueue()
	for ply, queue in pairs(transmit_queues) do
		if IsValid(ply) and queue.count > 0 then
			local sent = 0
			while sent < PATHS_PER_TICK and queue.count > 0 do
				local next_input = DequeueInput(ply)
				if next_input and TransmitPath(next_input, ply) then
					sent = sent + 1
				end
			end
			if queue.count <= 0 then
				transmit_queues[ply] = nil
			end
		else
			transmit_queues[ply] = nil
		end
	end

	if not next(transmit_queues) then
		timer.Remove("WireLib.Paths.ProcessQueue")
	end
end

-- Add a path to every player's transmit queue
function WireLib.Paths.Add(input, ply)
	if not istable(input) or not IsValid(input.Entity) then return end

	if ply then
		EnqueueInput(ply, input)
	else
		for _, player in player.Iterator() do
			EnqueueInput(player, input)
		end
	end

	if not timer.Exists("WireLib.Paths.ProcessQueue") and next(transmit_queues) ~= nil then
		timer.Create("WireLib.Paths.ProcessQueue", 0, 0, ProcessQueue)
	end
end
