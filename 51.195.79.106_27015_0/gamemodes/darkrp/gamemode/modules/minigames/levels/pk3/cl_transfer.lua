-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/levels/pk3/cl_transfer.lua
local minigames = DarkRP.Minigames
local PK3 = minigames.PK3
local prefix = "DarkRP.Minigames.PK3."
local cacheFile = "minigames_pk3/latest.dat"
local upload, offer

local function readFile(path)
	local size = file.Size(path, "DATA")
	if not size or size < 22 or size > PK3.MaxArchiveBytes then return nil end
	local bytes = file.Read(path, "DATA")
	if bytes and #bytes == size then return bytes end
end

local function forget(entry)
	net.Start(prefix .. "Forget")
	net.WriteString(entry.hash)
	net.WriteString(entry.path)
	net.SendToServer()
end

local function prepare(bytes, hash, path)
	local existing = PK3.Cached(hash, path)
	if existing then return existing end
	local map, archive = PK3.DecodeMap(bytes, path)
	if not map then return nil, archive end
	path = map.bspPath
	existing = PK3.Cached(hash, path)
	if existing then return existing end
	local ok, renderer, reason = pcall(PK3.PrepareRender, archive, map, hash)
	if not ok or not renderer then return nil, reason or "Could not prepare PK3 renderer" end
	local entry = {hash = hash, path = path, map = map, renderer = renderer}
	local removed = PK3.Store(entry)
	if removed then
		forget(removed)
		removed.renderer:Destroy()
	end
	return entry
end

function PK3.GetRenderer(hash, path)
	local match, pl = minigames.GetActive(), LocalPlayer()
	if not match or match.state ~= "running" or not IsValid(pl) then return end
	local source = match.levelSnapshot and match.levelSnapshot.provenance
	if not source or source.kind ~= "pk3" or source.hash ~= hash or source.bspPath ~= path then return end
	local scenario, instance = minigames.GetClientIdentity(pl)
	if instance ~= match.serverInstanceId or scenario ~= match.scenarioId then return end
	local entry = PK3.Cached(hash, path)
	return entry and entry.renderer
end

function PK3.Upload(filename, path, callback)
	if upload then callback(nil, "Another PK3 upload is pending") return end
	if type(filename) ~= "string" or #filename > 200 or not filename:lower():match("^event_levels/[^/%c:\\]+%.pk3$") then
		callback(nil, "Invalid event_levels PK3 filename")
		return
	end
	local bytes = readFile(filename)
	if not bytes then callback(nil, "PK3 is missing or exceeds the archive limit") return end
	local hash = util.SHA256(bytes)
	local entry, reason = prepare(bytes, hash, path)
	if not entry then callback(nil, reason) return end
	PK3.uploadId = ((PK3.uploadId or 0) + 1) % 4294967296
	local request = {id = PK3.uploadId, hash = hash, path = entry.path, bytes = bytes, callback = callback}
	upload = request
	net.Start(prefix .. "Probe")
	net.WriteUInt(request.id, 32)
	net.WriteString(hash)
	net.WriteString(entry.path)
	net.WriteUInt(#bytes, 24)
	net.SendToServer()
	timer.Simple(150, function()
		if upload ~= request then return end
		upload = nil
		if request.session and request.session:IsValid() then request.session:Stop() end
		request.bytes, request.session = nil, nil
		callback(nil, "PK3 upload timed out")
	end)
end

net.Receive(prefix .. "Need", function()
	local id, channel = net.ReadUInt(32), net.ReadString()
	local request = upload
	if not request or request.id ~= id or not request.bytes then return end
	local key = channel:sub(#prefix + 8)
	if channel ~= prefix .. "Upload." .. key or #key ~= 64 or not key:match("^[a-f0-9]+$") then return end
	request.session = ray.netb.SendData(channel, request.bytes)
	request.bytes = nil
end)

net.Receive(prefix .. "Result", function()
	local id, success, reason = net.ReadUInt(32), net.ReadBool(), net.ReadString()
	local request = upload
	if not request or request.id ~= id then return end
	upload = nil
	request.bytes, request.session = nil, nil
	if not success then request.callback(nil, reason) return end
	if not PK3.Cached(request.hash, request.path) then
		forget(request)
		request.callback(nil, "Prepared map was replaced")
		return
	end
	request.callback(request.hash, request.path)
end)

local function respond(id, action)
	net.Start(prefix .. "Response")
	net.WriteUInt(id, 32)
	net.WriteUInt(action, 2)
	net.SendToServer()
end

net.Receive(prefix .. "Offer", function()
	local id, hash, path = net.ReadUInt(32), net.ReadString(), net.ReadString()
	offer = nil
	if not PK3.ValidKey(hash, path) then return end
	if PK3.Cached(hash, path) then respond(id, 1) return end
	-- A single disk slot survives reconnects. Its contents, never its filename, prove identity.
	local bytes = readFile(cacheFile)
	if bytes and util.SHA256(bytes) == hash and prepare(bytes, hash, path) then respond(id, 1) return end
	offer = {id = id, hash = hash, path = path, expires = RealTime() + 150}
	respond(id, 0)
end)

ray.netb.Receive(prefix .. "Download", function(readData)
	local id, size = net.ReadUInt(32), net.ReadUInt(24)
	local pending = offer
	if not pending or pending.id ~= id or size < 22 or size > PK3.MaxArchiveBytes then return end
	local bytes = readData()
	if offer ~= pending or RealTime() > pending.expires then return end
	offer = nil
	if type(bytes) ~= "string" or #bytes ~= size or util.SHA256(bytes) ~= pending.hash then respond(id, 2) return end
	local entry, reason = prepare(bytes, pending.hash, pending.path)
	if not entry then
		ErrorNoHalt("[Minigames] PK3 preparation failed: " .. tostring(reason) .. "\n")
		respond(id, 2)
		return
	end
	respond(id, 1)
	file.CreateDir("minigames_pk3")
	file.Write(cacheFile, bytes)
end)

