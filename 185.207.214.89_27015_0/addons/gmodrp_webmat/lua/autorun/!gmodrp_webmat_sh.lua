-- oink.industries
-- lua source: addons/gmodrp_webmat/lua/autorun/!gmodrp_webmat_sh.lua
if SERVER then
	AddCSLuaFile()
	WebMat = { Get = Material }
	_G.WebMaterial = Material
	return
end

WebMat = WebMat or {}

local HOST = "https://media.gmodrp.shop/i/gmodrpcontent/"
local DIR = "webmat"
local INDEX = DIR .. "/index.json"
local LAYOUT = 2
local RECHECK = 21600
local PARALLEL = 4
local RETRIES = 3
local TIMEOUT = 15
local SPINNER = 64
local DOTS = 8

local enabled = CreateClientConVar("webmat_enabled", "1", true, false,
	"Брать иконки с media.gmodrp.shop. 0 — только материалы сборки, нужен перезаход")
local deferred = CreateClientConVar("webmat_lazy", "1", true, false,
	"Поднимать материал при первой отрисовке, а не при вызове. 0 — сразу, нужен перезаход")
local budget = CreateClientConVar("webmat_budget", "6", true, false,
	"Сколько материалов поднимать за один кадр")
local budgetMs = CreateClientConVar("webmat_budget_ms", "1", true, false,
	"Сколько миллисекунд за кадр тратить на подъём материалов")

local entries = {}
local aliases = {}
local owners = {}
local hot, cold = {}, {}
local items = {}
local sleeping = {}
local asleep = 0
local inflight = 0
local waiting = 0
local pumping = false
local spinner
local blanked = false
local frame, spent, loadTime = -1, 0, 0

local pump, enqueue, request, receive, retry, resolve

local function normalize(path)
	path = string.gsub(path, "\\", "/")
	path = string.gsub(path, "^/+", "")
	path = string.gsub(path, "^materials/", "")
	return string.lower(path)
end

local function encode(path)
	return (string.gsub(path, "[^%w%-%._~/]", function(char)
		return string.format("%%%02X", string.byte(char))
	end))
end

local function safe(text, extra)
	return (string.gsub(text, "[^%w%-_%." .. (extra or "") .. "]", "_"))
end

local function slot(key, version)
	local dir, name = string.match(key, "^(.*)/([^/]+)$")
	if not name then dir, name = "", key end

	local ext = string.lower(string.match(name, "%.(%a+)$") or "")
	if ext ~= "png" and ext ~= "jpg" and ext ~= "jpeg" then ext = "png" end

	local base = safe((string.gsub(name, "%.%a+$", "")))
	local root = dir == "" and DIR or (DIR .. "/" .. safe(dir, "/"))
	return root .. "/" .. base .. "_" .. version .. "." .. ext
end

local function ensureDir(path)
	local dir = string.match(path, "^(.*)/[^/]+$")
	if not dir then return end

	local built
	for part in string.gmatch(dir, "[^/]+") do
		built = built and (built .. "/" .. part) or part
		if not file.IsDir(built, "DATA") then file.CreateDir(built) end
	end
end

local function wipe(dir)
	dir = dir or DIR
	local files, dirs = file.Find(dir .. "/*", "DATA")
	for _, name in ipairs(files or {}) do file.Delete(dir .. "/" .. name) end
	for _, name in ipairs(dirs or {}) do wipe(dir .. "/" .. name) end
	if dir ~= DIR then file.Delete(dir) end
end

local function readIndex()
	local raw = file.Read(INDEX, "DATA")
	local data = raw and util.JSONToTable(raw)
	if istable(data) and data.v == LAYOUT and istable(data.items) then
		items = data.items
		return
	end

	wipe()
	items = {}
end

local function saveIndex()
	timer.Create("webmat.index", 3, 1, function()
		file.Write(INDEX, util.TableToJSON({ v = LAYOUT, items = items }))
	end)
end

local function spinnerTexture()
	spinner = spinner or GetRenderTarget("webmat_spinner", SPINNER, SPINNER)
	return spinner
end

local function paint(entry, tex)
	if not tex or tex:IsError() or tex:IsErrorTexture() then return false end
	entry.mat:SetTexture("$basetexture", tex)
	entry.mat:SetFloat("$alpha", 1)
	if entry.followers then
		for _, follower in ipairs(entry.followers) do
			follower.mat:SetTexture(follower.param, tex)
		end
	end
	return true
end

local function isImage(body)
	if not body or #body < 16 then return false end
	if string.sub(body, 1, 8) == "\137PNG\13\10\26\10" then
		return #body >= 45 and string.sub(body, -12) == "\0\0\0\0IEND\174\66\96\130"
	end
	return string.sub(body, 1, 3) == "\255\216\255" and string.sub(body, -2) == "\255\217"
end

local function loadFile(path, params, crc)
	local body = file.Read(path, "DATA")
	if not isImage(body) or (crc and util.CRC(body) ~= crc) then return nil end

	local mat = Material("data/" .. path, params)
	if not mat or mat:IsError() then
		mat = Material("../data/" .. path, params)
	end
	if not mat or mat:IsError() then return nil end
	return mat
end

local function fromFile(entry, path)
	local mat = loadFile(path, entry.params)
	if not mat then return false end

	entry.source = mat
	return paint(entry, mat:GetTexture("$basetexture"))
end

local function settle(entry)
	if not entry.waiting then return end
	entry.waiting = false
	waiting = waiting - 1
end

local function fallback(entry)
	settle(entry)
	if entry.origin then
		entry.state = "local"
		paint(entry, entry.origin)
	else
		entry.state = "missing"
		paint(entry, Material("vgui/notices/error"):GetTexture("$basetexture"))
	end
end

local function headerValue(list, name)
	if not istable(list) then return nil end
	for key, value in pairs(list) do
		if string.lower(key) == name then return value end
	end
	return nil
end

local function store(entry, body, etag)
	local crc = util.CRC(body)
	local version = crc
	if (entry.salt or 0) > 0 then
		version = version .. "_" .. entry.salt
	end

	local path = slot(entry.key, version)
	ensureDir(path)
	file.Write(path, body)
	if file.Read(path, "DATA") ~= body or not fromFile(entry, path) then
		file.Delete(path)
		return false
	end

	local previous = entry.file
	entry.file = path
	items[entry.key] = { etag = etag, file = path, crc = crc, checked = os.time() }
	saveIndex()
	if previous and previous ~= path then file.Delete(previous) end
	return true
end

receive = function(entry, code, body, headers)
	if code == 304 then
		local meta = items[entry.key]
		local cached = entry.cached and meta and meta.file and loadFile(meta.file, entry.params, meta.crc)
		if cached and paint(entry, cached:GetTexture("$basetexture")) then
			meta.checked = os.time()
			saveIndex()
			settle(entry)
			return true
		end
		entry.cached = false
		return false
	end

	local length = tonumber(headerValue(headers, "content-length"))
	local encoding = headerValue(headers, "content-encoding")
	if encoding and string.lower(encoding) ~= "identity" then length = nil end
	if code == 200 and isImage(body) and (not length or #body == length) then
		local etag = headerValue(headers, "etag") or ""
		if store(entry, body, etag) then
			entry.state = "web"
			entry.cached = true
			entry.tries = 0
			settle(entry)
			return true
		end
	end

	return false
end

retry = function(entry, code)
	entry.tries = entry.tries + 1
	entry.salt = (entry.salt or 0) + 1
	if entry.tries <= RETRIES and code ~= 404 and code ~= 410 then
		timer.Create("webmat.retry." .. entry.key, 2 ^ (entry.tries - 1), 1, function()
			enqueue(entry, true)
		end)
	elseif entry.state ~= "web" and entry.state ~= "cache" then
		fallback(entry)
	end
end

request = function(entry)
	inflight = inflight + 1
	entry.active = true

	local headers = {}
	local meta = items[entry.key]
	if entry.cached and meta and meta.etag and meta.etag ~= "" then
		headers["If-None-Match"] = meta.etag
	end

	local answered = false
	local timeout = "webmat.request." .. entry.key
	local function finish(code, body, list, reason)
		if answered then return end
		answered = true
		timer.Remove(timeout)
		entry.active = false
		inflight = inflight - 1
		if receive(entry, code, body, list) then
			entry.error = nil
		else
			entry.error = reason or ("HTTP " .. tostring(code))
			if code == 200 then entry.error = "invalid image or cache write failed" end
			retry(entry, code)
		end
		pump()
	end

	timer.Create(timeout, TIMEOUT, 1, function() finish(nil, nil, nil, "timeout") end)
	local started = HTTP({
		url = entry.url,
		method = "GET",
		timeout = TIMEOUT,
		headers = headers,
		success = finish,
		failed = function(reason) finish(nil, nil, nil, reason) end,
	})

	if started == false then finish(nil, nil, nil, "request rejected") end
end

pump = function()
	if pumping then return end
	pumping = true
	while inflight < PARALLEL do
		local entry = table.remove(hot, 1) or table.remove(cold, 1)
		if not entry then break end
		entry.queued = false
		request(entry)
	end
	pumping = false
end

enqueue = function(entry, back)
	timer.Remove("webmat.retry." .. entry.key)
	if entry.queued or entry.active then return end
	entry.queued = true
	local list = back and cold or hot
	list[#list + 1] = entry
	pump()
end

local function create(entry, seed)
	entry.mat = CreateMaterial("webmat_" .. util.CRC(entry.key) .. "_" .. safe(entry.key), "UnlitGeneric", {
		["$basetexture"] = seed,
		["$alpha"] = "1",
		["$translucent"] = "1",
		["$vertexcolor"] = "1",
		["$vertexalpha"] = "1",
		["Proxies"] = { WebMatFirstBind = {} },
	})

	owners[entry.mat] = entry
end

local function wake(entry)
	if not entry.asleep then return end
	entry.asleep = nil
	sleeping[entry.mat] = nil
	asleep = asleep - 1
end

resolve = function(entry)
	if not entry.asleep then return end
	wake(entry)

	local meta = items[entry.key]
	local cached = meta and meta.file and loadFile(meta.file, entry.params, meta.crc) or nil
	if cached and paint(entry, cached:GetTexture("$basetexture")) then
		entry.source = cached
		entry.file = meta.file
		entry.cached = true
		entry.state = "cache"
		if os.time() - (tonumber(meta.checked) or 0) > RECHECK then
			enqueue(entry, true)
		end
		return
	end

	if meta and meta.file then
		entry.salt = (entry.salt or 0) + 1
		file.Delete(meta.file)
		items[entry.key] = nil
		saveIndex()
	end

	local origin = Material(entry.path, entry.params)
	if origin and not origin:IsError() then
		local tex = origin:GetTexture("$basetexture")
		if tex and not tex:IsError() and not tex:IsErrorTexture() then entry.origin = tex end
	end

	entry.state = "new"
	if entry.origin then
		paint(entry, entry.origin)
	else
		entry.waiting = true
		waiting = waiting + 1
		paint(entry, spinnerTexture())
	end
	enqueue(entry, false)
end

local function tryDemand(entry)
	local now = FrameNumber()
	if frame ~= now then
		frame, spent, loadTime = now, 0, 0
	end

	local cap = budget:GetInt()
	if cap > 0 and spent >= cap then return false end

	local ms = budgetMs:GetFloat()
	if spent > 0 and ms > 0 and loadTime * 1000 >= ms then return false end

	spent = spent + 1
	local start = SysTime()
	resolve(entry)
	loadTime = loadTime + (SysTime() - start)
	return true
end

local requested = {}
local firstRequested, lastRequested = 1, 0

local function drainRequested()
	while firstRequested <= lastRequested do
		local entry = requested[firstRequested]
		if entry.asleep and not tryDemand(entry) then return end
		entry.requested = nil
		requested[firstRequested] = nil
		firstRequested = firstRequested + 1
	end
	firstRequested, lastRequested = 1, 0
	hook.Remove("Think", "webmat.demand")
end

local function deferDemand(entry)
	if entry.requested then return end
	entry.requested = true
	lastRequested = lastRequested + 1
	requested[lastRequested] = entry
	if lastRequested == 1 then hook.Add("Think", "webmat.demand", drainRequested) end
end

local function demand(entry)
	if lastRequested == 0 and tryDemand(entry) then return end
	deferDemand(entry)
end

matproxy.Add({
	name = "WebMatFirstBind",
	bind = function(self, mat)
		local entry = owners[mat]
		if not entry then return end
		if entry.asleep then deferDemand(entry) end
		self.bind = nil
	end,
})

local matmeta = FindMetaTable("IMaterial")
local rawGetTexture = matmeta and matmeta.GetTexture
local rawSurfaceMaterial = surface.SetMaterial
local rawRenderMaterial = render.SetMaterial

if rawGetTexture then
	function matmeta:GetTexture(name)
		if asleep ~= 0 then
			local entry = sleeping[self]
			if entry then demand(entry) end
		end
		return rawGetTexture(self, name)
	end
end

function surface.SetMaterial(mat)
	if asleep ~= 0 then
		local entry = sleeping[mat]
		if entry then demand(entry) end
	end
	return rawSurfaceMaterial(mat)
end

function render.SetMaterial(mat, ...)
	if asleep ~= 0 then
		local entry = sleeping[mat]
		if entry then demand(entry) end
	end
	return rawRenderMaterial(mat, ...)
end

local function get(path, params)
	local entry = aliases[path]
	if entry then return entry.mat end

	if not isstring(path) or path == "" then return Material("error") end
	if not enabled:GetBool() then return Material(path, params) end

	local key = normalize(path)
	entry = entries[key]
	if entry then
		aliases[path] = entry
		return entry.mat
	end

	entry = {
		key = key,
		path = path,
		params = params,
		url = HOST .. encode(key),
		tries = 0,
		state = "sleep",
		asleep = true,
	}
	entries[key] = entry
	aliases[path] = entry

	create(entry, spinnerTexture():GetName())
	sleeping[entry.mat] = entry
	asleep = asleep + 1

	if not deferred:GetBool() then resolve(entry) end

	return entry.mat
end

local lastSpinnerHead
hook.Add("PreDrawHUD", "webmat.spinner", function()
	if not blanked then
		blanked = true

		render.PushRenderTarget(spinnerTexture(), 0, 0, SPINNER, SPINNER)
			render.OverrideAlphaWriteEnable(true, true)
			render.Clear(0, 0, 0, 0, true, true)
			render.OverrideAlphaWriteEnable(false)
		render.PopRenderTarget()
	end

	if waiting < 1 and firstRequested > lastRequested then return end
	local head = math.floor(RealTime() * DOTS) % DOTS
	if head == lastSpinnerHead then return end
	lastSpinnerHead = head

	render.PushRenderTarget(spinnerTexture(), 0, 0, SPINNER, SPINNER)
		render.OverrideAlphaWriteEnable(true, true)
		render.Clear(0, 0, 0, 0, true, true)
		cam.Start2D()
			local middle = SPINNER * 0.5
			local radius = SPINNER * 0.33
			local size = SPINNER * 0.13
			for i = 0, DOTS - 1 do
				local angle = math.rad(i * (360 / DOTS) - 90)
				local age = (head - i) % DOTS
				surface.SetDrawColor(255, 255, 255, 255 - age * (210 / DOTS))
				surface.DrawRect(
					middle + math.cos(angle) * radius - size * 0.5,
					middle + math.sin(angle) * radius - size * 0.5,
					size, size
				)
			end
		cam.End2D()
		render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()
end)

timer.Remove("webmat.drip")

file.CreateDir(DIR)
readIndex()

local settled = { web = true, cache = true, ["local"] = true, missing = true }

-- Пока здесь true, в материале лежит заглушка, а не картинка: вызывающий код
-- не должен запоминать текстуру, иначе иконка застынет пустой навсегда.
function WebMat.Pending(mat)
	local entry = owners[mat]
	if not entry then return false end
	if entry.asleep then demand(entry) end

	return not settled[entry.state]
end

function WebMat.Get(path, params)
	return get(path, params)
end

function WebMat.Seed(path, params)
	local mat = get(path, params)
	local entry = aliases[path]
	if entry then resolve(entry) end

	local tex = mat:GetTexture("$basetexture")
	return tex and tex:GetName() or spinnerTexture():GetName()
end

function WebMat.Follow(mat, param, path, params)
	local web = get(path, params)
	local entry = entries[normalize(path)]
	if not entry then return web end

	entry.followers = entry.followers or {}
	entry.followers[#entry.followers + 1] = { mat = mat, param = param }
	resolve(entry)

	local tex = web:GetTexture("$basetexture")
	if tex then mat:SetTexture(param, tex) end
	return web
end

function WebMat.Refresh()
	for key, entry in pairs(entries) do
		local meta = items[key]
		if meta then meta.checked = 0 end
		entry.tries = 0
		if entry.state == "missing" then
			entry.state = "new"
			entry.waiting = true
			waiting = waiting + 1
			paint(entry, spinnerTexture())
		end
		if not entry.asleep then enqueue(entry, true) end
	end
	saveIndex()
end

function WebMat.Clear()
	wipe()
	items = {}
	saveIndex()
	for _, entry in pairs(entries) do
		entry.tries = 0
		entry.cached = false
		entry.file = nil
		if entry.asleep then
			entry.state = "sleep"
		else
			entry.state = "new"
			if not entry.origin and not entry.waiting then
				entry.waiting = true
				waiting = waiting + 1
			end
			paint(entry, entry.origin or spinnerTexture())
			enqueue(entry, false)
		end
	end
end

function WebMat.Wake()
	local count = 0
	while true do
		local _, entry = next(sleeping)
		if not entry then break end
		resolve(entry)
		count = count + 1
	end
	return count
end

function WebMat.Stats()
	local total, counts, samples = 0, {}, {}
	for key, entry in pairs(entries) do
		total = total + 1
		counts[entry.state] = (counts[entry.state] or 0) + 1
		samples[entry.state] = samples[entry.state] or entry
	end
	return total, counts, samples, #hot + #cold, inflight, asleep
end

_G.WebMaterial = get

concommand.Add("webmat_stats", function()
	local total, counts, samples, queued, active, dormant = WebMat.Stats()
	MsgN(string.format("webmat: %d материалов, спит %d, в очереди %d, качается %d", total, dormant, queued, active))

	for state, count in SortedPairs(counts) do
		local entry = samples[state]
		local tex = not entry.asleep and entry.mat:GetTexture("$basetexture")
		MsgN(string.format("  %-8s %4d  %s -> файл %s, текстура %s",
			state, count, entry.key, tostring(entry.file), tex and tex:GetName() or "нет"))
		if entry.error then MsgN("    ошибка: " .. entry.error .. ", адрес: " .. entry.url) end
	end
end)

concommand.Add("webmat_refresh", function()
	WebMat.Refresh()
	MsgN("webmat: проверка обновлений запущена")
end)

concommand.Add("webmat_clear", function()
	WebMat.Clear()
	MsgN("webmat: кэш очищен, картинки качаются заново")
end)

concommand.Add("webmat_wake", function()
	MsgN(string.format("webmat: поднято %d материалов", WebMat.Wake()))
end)

