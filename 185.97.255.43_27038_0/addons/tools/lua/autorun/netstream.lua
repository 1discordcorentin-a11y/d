-- oink.industries
-- lua source: addons/tools/lua/autorun/netstream.lua
--A net extension which allows sending large streams of data without overflowing the reliable channel
--Keep it in lua/autorun so it will be shared between addons
AddCSLuaFile()

net.Stream = {}
net.Stream.SendSize = 20000 --This is the size of each packet to send
net.Stream.Timeout = 30 --How long to wait for client response before cleaning up
net.Stream.MaxWriteStreams = 1024 --The maximum number of write data items to store
net.Stream.MaxReadStreams = 128 --The maximum number of queued read data items to store
net.Stream.MaxChunks = 3200 --Maximum number of pieces the stream can send to the server. 64 MB
net.Stream.MaxSize = net.Stream.SendSize * net.Stream.MaxChunks
net.Stream.MaxTries = 3 --Maximum times the client may retry downloading the whole data

-- Лимиты безопасности для входящих потоков от клиентов на сервер (защита от OOM и LZMA Zip-Bomb)
net.Stream.MaxServerChunks = 400 -- Максимум 8 МБ сжатых данных от клиента к серверу
net.Stream.MaxServerSize = net.Stream.SendSize * net.Stream.MaxServerChunks
net.Stream.MaxDecompressRatio = 32 -- Максимальный коэффициент распаковки одного потока на сервере

local WriteStreamQueue = {
	__index = {
		Add = function(self, stream)
			local identifier = self.curidentifier
			local startid = identifier
			while self.queue[identifier] do
				identifier = identifier % net.Stream.MaxWriteStreams + 1
				if identifier == startid then
					ErrorNoHalt("Netstream is full of WriteStreams!")
					net.WriteUInt(0, 32)
					return
				end
			end
			self.curidentifier = identifier % net.Stream.MaxWriteStreams + 1

			local now = CurTime()
			self.activitytimeout = now + net.Stream.Timeout
			if next(self.queue) == nil then
				timer.Create("netstream_queueclean", 5, 0, function() self:Clean() end)
			end
			self.queue[identifier] = stream
			stream.identifier = identifier
			return stream
		end,

		Write = function(self, ply)
			if SERVER and (not ply or not IsValid(ply)) then return end
			if net.BytesLeft() < 8 then return end

			local identifier = net.ReadUInt(32)
			local chunkidx = net.ReadUInt(32)

			-- ФИКС: Защита от эксплойта пустого или некорректного net-пакета
			if not identifier or not chunkidx then return end
			if identifier < 1 or identifier > net.Stream.MaxWriteStreams then return end
			if chunkidx < 1 or chunkidx > net.Stream.MaxChunks + 1 then return end

			local stream = self.queue[identifier]

			if stream then
				if stream:Write(ply, chunkidx) then
					local now = CurTime()
					self.activitytimeout = now + net.Stream.Timeout
					stream.timeout = now + net.Stream.Timeout
				end
			else
				-- Защита от амплификации (Reflection DDoS): лимитируем ответы сервера на несуществующие потоки
				if SERVER then
					ply._netstream_err_tokens = ply._netstream_err_tokens or 10
					ply._netstream_err_last = ply._netstream_err_last or CurTime()
					local now = CurTime()

					ply._netstream_err_tokens = math.min(ply._netstream_err_tokens + ((now - ply._netstream_err_last) * 5), 10)
					ply._netstream_err_last = now

					if ply._netstream_err_tokens < 1 then return end
					ply._netstream_err_tokens = ply._netstream_err_tokens - 1
				end

				-- Tell them the stream doesn't exist
				net.Start("NetStreamRead")
				net.WriteUInt(identifier, 32)
				net.WriteUInt(0, 32)
				if SERVER then net.Send(ply) else net.SendToServer() end
			end
		end,

		Clean = function(self)
			local t = CurTime()
			for k, stream in pairs(self.queue) do
				if t >= stream.timeout or t >= self.activitytimeout then
					stream:Remove()
					self.queue[k] = nil
				end
			end
			if next(self.queue) == nil then
				timer.Remove("netstream_queueclean")
			end
		end,
	},
	__call = function(t)
		return setmetatable({
			activitytimeout = CurTime() + net.Stream.Timeout,
			curidentifier = 1,
			queue = {}
		}, t)
	end
}
setmetatable(WriteStreamQueue, WriteStreamQueue)
net.Stream.WriteStreams = WriteStreamQueue()

local ReadStreamQueue = {
	__index = {
		Add = function(self, stream)
			local queue = self.queues[stream.player]

			if #queue >= net.Stream.MaxReadStreams then
				-- Уязвимость: скрыто для предотвращения спама консоли сервером от злонамеренных клиентов
				return nil
			end

			for _, v in ipairs(queue) do
				if v.identifier == stream.identifier then
					-- Уязвимость: скрыто для предотвращения спама консоли сервером
					return nil
				end
			end

			queue[#queue + 1] = stream
			if #queue == 1 then
				stream:Request()
			end
			return stream
		end,

		Remove = function(self, stream)
			local queue = rawget(self.queues, stream.player)
			if queue then
				if stream == queue[1] then
					table.remove(queue, 1)
					local nextInQueue = queue[1]
					if nextInQueue then
						nextInQueue:Request()
					else
						self.queues[stream.player] = nil
					end
				else
					for k, v in ipairs(queue) do
						if v == stream then
							table.remove(queue, k)
							break
						end
					end
				end
			end
		end,

		Read = function(self, ply)
			if SERVER and (not ply or not IsValid(ply)) then return end
			local queue = rawget(self.queues, ply)
			if not queue or not queue[1] then return end

			if net.BytesLeft() < 4 then return end
			local identifier = net.ReadUInt(32)

			-- ФИКС: Защита на случай, если клиент прислал пустой запрос чтения
			if not identifier or identifier == 0 then return end

			queue[1]:Read(identifier)
		end
	},
	__call = function(t)
		return setmetatable({
			queues = setmetatable({}, {__index = function(t, k) local r = {} t[k] = r return r end})
		}, t)
	end
}
setmetatable(ReadStreamQueue, ReadStreamQueue)
net.Stream.ReadStreams = ReadStreamQueue()


local WritingDataItem = {
	__index = {
		Write = function(self, ply, chunkidx)
			if SERVER and not IsValid(ply) then return false end
			local client = self.clients[ply]
			if client.finished then return false end

			-- Защита от спама запросами чанков в один тик
			if SERVER then
				local tick = engine.TickCount()
				if client.lastWriteTick == tick then return false end
				client.lastWriteTick = tick
			end

			if chunkidx == #self.chunks + 1 then
				self:Finished(ply)
				return true
			end
			if chunkidx > #self.chunks + 1 or chunkidx < 1 then return false end

			-- Строгая проверка последовательности чанков (допускается только текущий повтор или следующий чанк)
			if chunkidx < client.progress or chunkidx > client.progress + 1 then
				return false
			end

			if chunkidx == client.progress then
				client.chunkTries = (client.chunkTries or 1) + 1
				if client.chunkTries > net.Stream.MaxTries then
					self:Finished(ply)
					return false
				end
			else
				client.chunkTries = 1
			end

			if client.downloads + #self.chunks - client.progress >= net.Stream.MaxTries * #self.chunks then
				self:Finished(ply)
				return false
			end
			client.downloads = client.downloads + 1

			local chunk = self.chunks[chunkidx]
			if not chunk then return false end

			client.progress = chunkidx

			net.Start("NetStreamRead")
			net.WriteUInt(self.identifier, 32)
			net.WriteUInt(#chunk.data, 32)
			net.WriteUInt(chunkidx, 32)
			net.WriteString(chunk.crc)
			net.WriteData(chunk.data, #chunk.data)
			if CLIENT then net.SendToServer() else net.Send(ply) end
			return true
		end,

		Finished = function(self, ply)
			if not self.clients[ply] then return end
			self.clients[ply].finished = true
			if self.callback then
				local ok, err = xpcall(self.callback, debug.traceback, ply)
				if not ok then ErrorNoHalt(err) end
			end
		end,

		GetProgress = function(self, ply)
			if not self.clients[ply] then return 0 end
			if #self.chunks == 0 then return 1 end
			return self.clients[ply].progress / #self.chunks
		end,

		Remove = function(self)
			local sendTo = {}
			for ply, client in pairs(self.clients) do
				if not client.finished then
					client.finished = true
					if CLIENT or (type(ply) == "Player" and IsValid(ply)) then
						sendTo[#sendTo + 1] = ply
					end
				end
			end

			if next(sendTo) ~= nil then
				net.Start("NetStreamRead")
				net.WriteUInt(self.identifier, 32)
				net.WriteUInt(0, 32)
				if SERVER then net.Send(sendTo) else net.SendToServer() end
			end
		end

	},
	__call = function(t, data, callback)
		local chunks = {}
		for i = 1, math.ceil(#data / net.Stream.SendSize) do
			local datachunk = string.sub(data, (i - 1) * net.Stream.SendSize + 1, i * net.Stream.SendSize)
			chunks[i] = { data = datachunk, crc = util.CRC(datachunk) }
		end

		return setmetatable({
			timeout = CurTime() + net.Stream.Timeout,
			chunks = chunks,
			callback = callback,
			lasttouched = 0,
			clients = setmetatable({}, {__index = function(t, k)
				local r = {
					finished = false,
					downloads = 0,
					chunkTries = 0,
					lastWriteTick = 0,
					progress = 0,
				}
				t[k] = r
				return r
			end})
		}, t)
	end
}
setmetatable(WritingDataItem, WritingDataItem)

local streamUidCounter = 0

local ReadingDataItem = {
	__index = {
		Request = function(self)
			if self.removed then return end
			if SERVER and not IsValid(self.player) then
				self:Remove(false, true)
				return
			end

			self.chunkTries = (self.chunkTries or 0) + 1
			if self.chunkTries > net.Stream.MaxTries then
				self:Remove()
				return
			end

			if self.downloads + self.numchunks - #self.chunks >= net.Stream.MaxTries * self.numchunks then
				self:Remove()
				return
			end

			self.downloads = self.downloads + 1
			self.awaiting = true

			timer.Create(self.timerName, net.Stream.Timeout * 0.5, 1, function()
				if not self.removed then
					self:Request()
				end
			end)
			self:WriteRequest()
		end,

		WriteRequest = function(self)
			if SERVER and not IsValid(self.player) then return end
			net.Start("NetStreamWrite")
			net.WriteUInt(self.identifier, 32)
			net.WriteUInt(#self.chunks + 1, 32)
			if CLIENT then net.SendToServer() else net.Send(self.player) end
		end,

		Read = function(self, identifier)
			if self.removed then return end
			if self.identifier ~= identifier then return end

			if net.BytesLeft() < 4 then return end
			local size = net.ReadUInt(32)
			-- Защита от OOM и обработка сигнала отмены (size == 0)
			if not size or size == 0 or size > net.Stream.SendSize then
				self:Remove()
				return
			end

			-- Строгая защита Ping-Pong: принимаем чанк только если мы его запрашивали и не чаще 1 раза за тик
			if not self.awaiting then return end
			if SERVER then
				local tick = engine.TickCount()
				if self.lastReadTick == tick then return end
			end

			if net.BytesLeft() < 4 then
				self:Remove()
				return
			end
			local chunkidx = net.ReadUInt(32)
			-- ФИКС: Проверка chunkidx без мгновенной рефлексии пакетов (таймер сам повторит запрос при потере)
			if not chunkidx or chunkidx ~= #self.chunks + 1 then return end

			-- Проверяем достаточность оставшихся байт в буфере до чтения строки и данных
			local bytesLeft = net.BytesLeft()
			if not bytesLeft or bytesLeft < size + 2 then
				self:Remove()
				return
			end

			local crc = net.ReadString()
			-- ФИКС: Валидация контрольной суммы (util.CRC всегда до 10 символов)
			if not crc or #crc == 0 or #crc > 16 then
				self:Remove()
				return
			end

			local dataBytesLeft = net.BytesLeft()
			if not dataBytesLeft or dataBytesLeft < size then
				self:Remove()
				return
			end

			local data = net.ReadData(size)
			if not data or #data ~= size or crc ~= util.CRC(data) then return end

			self.awaiting = false
			self.chunkTries = 0
			if SERVER then
				self.lastReadTick = engine.TickCount()
			end

			self.chunks[chunkidx] = data
			if #self.chunks == self.numchunks then
				self:Remove(true)
				return
			end

			self:Request()
		end,

		GetProgress = function(self)
			if not self.numchunks or self.numchunks <= 0 then return 1 end
			return #self.chunks / self.numchunks
		end,

		Remove = function(self, finished, silent)
			if self.removed then return end
			self.removed = true
			self.awaiting = false

			timer.Remove(self.timerName)
			timer.Remove("NetStreamReadTimeout" .. self.identifier)

			if finished then
				self:WriteRequest() -- Notify we finished
			end

			net.Stream.ReadStreams:Remove(self)

			if silent or not self.callback then
				self.chunks = {}
				return
			end

			local chunks = self.chunks
			self.chunks = {}
			local compressed = self.compressed
			local callback = self.callback
			local ply = self.player

			-- Вынос склейки, декомпрессии и выполнения тяжелых колбэков из C++ сетевого хука NetStreamRead в следующий кадр
			timer.Simple(0, function()
				if SERVER and not IsValid(ply) then return end

				local data = ""
				if finished then
					local rawData = table.concat(chunks)
					chunks = nil

					if compressed then
						local maxDecompress = net.Stream.MaxSize
						if SERVER then
							-- Защита от LZMA Zip-Bomb на сервере: ограничиваем пропорцию распаковки и верхний предел
							maxDecompress = math.min(
								net.Stream.MaxServerSize,
								math.max(#rawData * net.Stream.MaxDecompressRatio, net.Stream.SendSize * 8)
							)
						end
						data = util.Decompress(rawData, maxDecompress) or ""
					else
						data = rawData
					end
				end

				local ok, err = xpcall(callback, debug.traceback, data)
				if not ok then ErrorNoHalt("NetStream Callback Error: ", err) end
			end)
		end
	},
	__call = function(t, ply, callback, numchunks, identifier, compressed)
		streamUidCounter = (streamUidCounter + 1) % 100000000
		local plyId = (SERVER and IsValid(ply)) and ply:EntIndex() or 0
		return setmetatable({
			identifier = identifier,
			timerName = "NetStreamReadTimeout_" .. plyId .. "_" .. identifier .. "_" .. streamUidCounter,
			chunks = {},
			compressed = compressed,
			numchunks = numchunks,
			callback = callback,
			player = ply,
			downloads = 0,
			chunkTries = 0,
			lastReadTick = 0,
			awaiting = false,
			removed = false
		}, t)
	end
}
setmetatable(ReadingDataItem, ReadingDataItem)


function net.WriteStream(data, callback, dontcompress)
	if not isstring(data) then
		error("bad argument #1 to 'WriteStream' (string expected, got " .. type(data) .. ")", 2)
	end
	if callback ~= nil and not isfunction(callback) then
		error("bad argument #2 to 'WriteStream' (function expected, got " .. type(callback) .. ")", 2)
	end

	local compressed = not dontcompress
	if compressed then
		data = util.Compress(data) or ""
	end

	if #data == 0 then
		net.WriteUInt(0, 32)
		return
	end

	local maxAllowedSize = CLIENT and net.Stream.MaxServerSize or net.Stream.MaxSize
	if #data > maxAllowedSize then
		ErrorNoHalt("net.WriteStream request is too large! ", #data / 1048576, "MiB")
		net.WriteUInt(0, 32)
		return
	end

	local stream = net.Stream.WriteStreams:Add(WritingDataItem(data, callback, compressed))
	if not stream then return end

	net.WriteUInt(#stream.chunks, 32)
	net.WriteUInt(stream.identifier, 32)
	net.WriteBool(compressed)

	return stream
end

function net.ReadStream(ply, callback)
	if CLIENT then
		ply = NULL
	else
		if type(ply) ~= "Player" then
			error("bad argument #1 to 'ReadStream' (Player expected, got " .. type(ply) .. ")", 2)
		elseif not IsValid(ply) then
			error("bad argument #1 to 'ReadStream' (Tried to use a NULL entity!)", 2)
		end
	end
	if not isfunction(callback) then
		error("bad argument #2 to 'ReadStream' (function expected, got " .. type(callback) .. ")", 2)
	end

	if net.BytesLeft() < 4 then return end
	local numchunks = net.ReadUInt(32)
	if numchunks == nil then
		return
	elseif numchunks == 0 then
		local ok, err = xpcall(callback, debug.traceback, "")
		if not ok then ErrorNoHalt("NetStream Callback Error: ", err) end
		return
	end

	if net.BytesLeft() < 4 then return end
	local identifier = net.ReadUInt(32)
	local compressed = net.ReadBool()

	-- ФИКС: Блокировка вызовов с поврежденной структурой payload'а
	if identifier == nil or identifier == 0 or compressed == nil then
		return
	end

	local maxAllowedChunks = SERVER and net.Stream.MaxServerChunks or net.Stream.MaxChunks
	if numchunks > maxAllowedChunks then
		-- Скрыто во избежание спама консоли сервером от злонамеренного клиента (эксплойт)
		return
	end

	return net.Stream.ReadStreams:Add(ReadingDataItem(ply, callback, numchunks, identifier, compressed))
end

if SERVER then
	util.AddNetworkString("NetStreamWrite")
	util.AddNetworkString("NetStreamRead")

	-- Устранение утечки памяти и активных таймеров при выходе игрока с сервера
	hook.Add("PlayerDisconnected", "NetStream_Cleanup", function(ply)
		if net.Stream.ReadStreams and net.Stream.ReadStreams.queues then
			local queue = rawget(net.Stream.ReadStreams.queues, ply)
			if queue then
				for i = #queue, 1, -1 do
					local stream = queue[i]
					if stream then
						stream:Remove(false, true)
					end
				end
				net.Stream.ReadStreams.queues[ply] = nil
			end
		end
		if net.Stream.WriteStreams and net.Stream.WriteStreams.queue then
			for _, stream in pairs(net.Stream.WriteStreams.queue) do
				if stream.clients then
					stream.clients[ply] = nil
				end
			end
		end
	end)
end

local function CheckNetstreamFlood(ply, isReadChannel)
	if not SERVER or not IsValid(ply) then return false end

	-- Строгий по-тиковый лимит: запрещаем пакетный залп в один серверный тик
	local tick = engine.TickCount()
	if isReadChannel then
		if ply._ns_read_tick == tick then
			return true
		end
		ply._ns_read_tick = tick
	else
		if ply._ns_write_tick == tick then
			ply._ns_write_tick_count = (ply._ns_write_tick_count or 1) + 1
			if ply._ns_write_tick_count > 2 then
				return true
			end
		else
			ply._ns_write_tick = tick
			ply._ns_write_tick_count = 1
		end
	end

	ply._ns_tokens = ply._ns_tokens or 20
	ply._ns_last = ply._ns_last or CurTime()

	local now = CurTime()
	local elapsed = math.max(0, now - ply._ns_last)
	ply._ns_last = now

	-- Плавное восполнение: 35 пакетов в секунду при максимальном всплеске 20 токенов
	ply._ns_tokens = math.min(ply._ns_tokens + (elapsed * 35), 20)

	if ply._ns_tokens < 1 then
		return true -- Флуд обнаружен, блокируем пакет
	end

	ply._ns_tokens = ply._ns_tokens - 1
	return false -- Пакет разрешен
end

--Send requested stream data
net.Receive("NetStreamWrite", function(len, ply)
	if len < 64 then return end
	if CheckNetstreamFlood(ply, false) then return end

	net.Stream.WriteStreams:Write(ply or NULL)
end)

--Download the sent stream data
net.Receive("NetStreamRead", function(len, ply)
	if len < 64 then return end
	if SERVER then
		if not IsValid(ply) then return end
		local queue = rawget(net.Stream.ReadStreams.queues, ply)
		if not queue or not queue[1] then return end
	end
	if CheckNetstreamFlood(ply, true) then return end

	net.Stream.ReadStreams:Read(ply or NULL)
end)
