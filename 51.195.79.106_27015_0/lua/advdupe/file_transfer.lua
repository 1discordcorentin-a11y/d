-- oink.industries
-- lua source: lua/advdupe/file_transfer.lua
local transfer = {}
local outbound = SERVER and "AdvDupeDownload" or "AdvDupeUpload"
local inbound = SERVER and "AdvDupeUpload" or "AdvDupeDownload"
local mib = 1024 * 1024
local legacySize, partSize = 8 * mib, 4 * mib
local timeout = 120
local sending = SERVER and util.PlayerCache() or {}
local nextId = 0

local function validPath(path)
	-- Bound metadata in bytes without truncating the storage layer's UTF-8 names.
	return type(path) == "string" and #path > 0 and #path <= 1024 and not path:find("%z")
end

local function sendString(pl, channel, data, additional)
	local session
	if SERVER then
		session = ray.netb.SendString(pl, channel, data, additional)
	else
		session = ray.netb.SendString(channel, data, additional)
	end

	-- Stock netb does not acknowledge a denied upload. Don't leave Send locked forever.
	local watchdog = "AdvDupeFileTransferSend:" .. tostring(session)
	local timedOut = false
	timer.Create(watchdog, timeout, 1, function()
		timedOut = true
		session:Stop()
	end)
	await(session.promise)
	timer.Remove(watchdog)
	return not timedOut and (not SERVER or IsValid(pl))
end

local function sendFile(pl, path, bytes)
	local total = #bytes
	if total <= legacySize then
		return sendString(pl, outbound, bytes, function() net.WriteString(path) end)
	end

	nextId = nextId % 4294967295 + 1
	local id = nextId
	for index = 1, math.ceil(total / partSize) do
		if SERVER and not IsValid(pl) then return false end
		local part = bytes:sub((index - 1) * partSize + 1, index * partSize)
		local digest = util.SHA256(part)
		local sent = sendString(pl, outbound .. "Part", part, function()
			net.WriteString(path)
			net.WriteUInt(id, 32)
			net.WriteUInt(total, 32)
			net.WriteUInt(index, 8)
			net.WriteString(digest)
		end)
		if not sent then return false end
	end

	return true
end

transfer.Send = async(function(pl, path, bytes)
	if SERVER and not IsValid(pl) then return false end
	if not validPath(path) or type(bytes) ~= "string" or #bytes > dupeshare.MaxFileSize then return false end
	local peer = SERVER and pl or true
	if sending[peer] then return false end
	sending[peer] = true
	local ok, sent = xpcall(sendFile, debug.traceback, pl, path, bytes)
	sending[peer] = nil
	if not ok then ErrorNoHalt(sent .. "\n") end
	return ok and sent
end)

function transfer.Receive(callback, progress, allowUpload)
	local active = SERVER and util.PlayerCache() or {}
	local function allowed(pl)
		return not SERVER or (IsValid(pl) and pl:IsSuperAdmin() and (not allowUpload or allowUpload(pl)))
	end

	local function discard(peer, state, complete)
		-- A suspended bulk reader may outlive this entry. Release prior parts even then.
		state.parts = nil
		active[peer] = nil
		if not complete and not SERVER and progress then progress(0, true) end
	end

	timer.Create("AdvDupeFileTransferExpiry", 5, 0, function()
		local now = SysTime()
		for peer, state in pairs(active) do
			if state.expires <= now or not allowed(peer) then discard(peer, state) end
		end
	end)

	local function receiveFile(pl, read)
		if not allowed(pl) then return end
		local path = net.ReadString()
		if not validPath(path) then return end
		local bytes = read()
		if not allowed(pl) or type(bytes) ~= "string" or #bytes > dupeshare.MaxFileSize then
			if not SERVER and progress then progress(0, true) end
			return
		end

		callback(pl, path, bytes)
	end

	local function receivePart(pl, read)
		if not allowed(pl) then return end
		-- Additional fields are only readable during the initial net callback.
		local path = net.ReadString()
		local id, total, index = net.ReadUInt(32), net.ReadUInt(32), net.ReadUInt(8)
		local digest = net.ReadString()
		local peer = pl or true
		local state = active[peer]
		if state and state.expires <= SysTime() then
			discard(peer, state)
			state = nil
		end

		if not validPath(path) or id == 0 or total <= legacySize or total > dupeshare.MaxFileSize then return end
		local count = math.ceil(total / partSize)
		if index < 1 or index > count or #digest ~= 64 or not digest:match("^%x+$") then return end
		if not state then
			if index ~= 1 then return end
			state = {id = id, path = path, total = total, parts = {}}
			active[peer] = state
		end

		if state.id ~= id then return end
		if state.path ~= path or state.total ~= total or state.reading or index ~= #state.parts + 1 then
			discard(peer, state)
			return
		end

		state.reading = true
		state.expires = SysTime() + timeout
		local part = read()
		if active[peer] ~= state then return end
		local expected = math.min(partSize, total - (index - 1) * partSize)
		if not allowed(pl) or state.expires <= SysTime()
			or type(part) ~= "string" or #part ~= expected or util.SHA256(part) ~= digest then
			discard(peer, state)
			return
		end

		state.parts[index] = part
		state.reading = false
		state.expires = SysTime() + timeout
		if not SERVER and progress then progress(math.min(index * partSize, total) / total) end
		if index ~= count then return end
		local bytes = table.concat(state.parts)
		discard(peer, state, true)
		if allowed(pl) and #bytes == total then callback(pl, path, bytes) end
	end

	local function register(channel, receive, onProgress, rawLimit)
		if SERVER then
			-- HTTP preflight supplies the compressed size; legacy netb supplies only pl.
			ray.netb.Receive(channel, receive, nil, function(pl, size)
				if not allowed(pl) then
					if active[pl] then discard(pl, active[pl]) end
					return false
				end

				local wireLimit = (rawLimit or dupeshare.MaxFileSize) + mib
				return size == nil or (type(size) == "number" and size >= 0 and size <= wireLimit)
			end)
		else
			ray.netb.Receive(channel, function(read) receive(nil, read) end, onProgress)
		end
	end

	register(inbound, receiveFile, progress)
	register(inbound .. "Part", receivePart, nil, partSize)
end

return transfer

