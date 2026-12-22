-- oink.industries
-- lua source: addons/gmodrp_profiler/lua/gmodrp_profiler/cl_instrument.lua
local MP = GmodRPProfiler

local isstring = isstring
local isfunction = isfunction
local istable = istable
local debug_getupvalue = debug.getupvalue
local debug_getinfo = debug.getinfo

MP.Targets = MP.Targets or {
	hooks     = true,
	gamemode  = true,
	timers    = true,
	net       = true,
	entities  = true,
	panels    = true,
}

MP.Coverage = MP.Coverage or {}

local patched = {}
local realHookAdd, realNetReceive, realTimerCreate, realTimerSimple
local installed = false

---@param fn function
---@return boolean
local function IsOwn(fn)
	if not isfunction(fn) then return true end

	local ok, info = pcall(debug_getinfo, fn, 'S')
	if not ok or not info or not info.short_src then return false end

	return info.short_src:find('gmodrp_profiler', 1, true) ~= nil
end

---@param id any
---@return string
local function IdName(id)
	if isstring(id) then return id end

	local ok, res = pcall(function()
		if not IsValid(id) then return '<dead>' end
		if isfunction(id.GetClass) then return '<' .. tostring(id:GetClass()) .. '>' end
		return '<object>'
	end)

	return ok and res or '<object>'
end

---@param tbl table
---@param key any
---@param unitKey string
---@param kind string
local function PatchField(tbl, key, unitKey, kind)
	local orig = rawget(tbl, key)
	if not isfunction(orig) or IsOwn(orig) then return false end

	local u = MP.GetUnit(unitKey, kind, orig)
	local wrapper = MP.Wrap(u, orig)

	tbl[key] = wrapper
	patched[#patched + 1] = { tbl = tbl, key = key, orig = orig, wrapper = wrapper }

	return true
end

---@param fn function
---@param validator fun(t: table): boolean
---@return table|nil
local function FindUpvalueTable(fn, validator)
	if not isfunction(fn) then return nil end

	local ok, info = pcall(debug_getinfo, fn, 'S')
	if not ok or not info or info.what == 'C' then return nil end

	for i = 1, 64 do
		local okup, name, val = pcall(debug_getupvalue, fn, i)
		if not okup or name == nil then break end

		if istable(val) then
			local okv, res = pcall(validator, val)
			if okv and res then return val end
		end
	end

	return nil
end

local function InstallHooks()
	local a = hook.GetTable()
	local b = hook.GetTable()
	local n = 0

	if istable(a) and a == b then
		for event, tbl in pairs(a) do
			if istable(tbl) then
				for id, fn in pairs(tbl) do
					if PatchField(tbl, id, event .. '  ' .. IdName(id), 'hook') then n = n + 1 end
				end
			end
		end

		MP.Coverage.hooks = 'stock'
	else
		local store = FindUpvalueTable(hook.Call, function(t)
			for _, v in pairs(t) do
				if not istable(v) then return false end
				if v[1] ~= nil and not isfunction(v[1]) then return false end
			end
			return next(t) ~= nil
		end)

		local ids = FindUpvalueTable(hook.Add, function(t)
			for _, v in pairs(t) do
				if not istable(v) then return false end
				for k2, v2 in pairs(v) do
					return isnumber(k2) and isstring(v2)
				end
			end
			return false
		end)

		if store then
			for event, arr in pairs(store) do
				if istable(arr) then
					for i = 1, #arr do
						local name = (ids and ids[event] and ids[event][i]) or ('#' .. i)
						if PatchField(arr, i, event .. '  ' .. IdName(name), 'hook') then n = n + 1 end
					end
				end
			end

			MP.Coverage.hooks = 'plib'
		else
			MP.Coverage.hooks = 'none'
		end
	end

	MP.Coverage.hookCount = n

	realHookAdd = hook.Add
	hook.Add = function(event, id, fn, ...)
		if not MP.Recording or not isfunction(fn) or IsOwn(fn) then
			return realHookAdd(event, id, fn, ...)
		end

		local u = MP.GetUnit(tostring(event) .. '  ' .. IdName(id), 'hook', fn)
		return realHookAdd(event, id, MP.Wrap(u, fn), ...)
	end
end

local function InstallGamemode()
	local gm = GAMEMODE or GM
	if not istable(gm) then
		MP.Coverage.gamemode = 'none'
		return
	end

	local n = 0
	for k, v in pairs(gm) do
		if isstring(k) and isfunction(v) and k ~= 'BaseClass' then
			if PatchField(gm, k, 'GM:' .. k, 'gamemode') then n = n + 1 end
		end
	end

	MP.Coverage.gamemode = n
end

local function InstallTimers()
	local n = 0

	local store = FindUpvalueTable(timer.Create, function(t)
		for _, v in pairs(t) do
			return istable(v) and isfunction(rawget(v, 'Func'))
		end
		return false
	end)

	if store then
		for name, rec in pairs(store) do
			if istable(rec) and isfunction(rawget(rec, 'Func')) then
				if PatchField(rec, 'Func', 'timer  ' .. tostring(name), 'timer') then n = n + 1 end
			end
		end
	end

	MP.Coverage.timers = store and n or 'new-only'

	realTimerCreate = timer.Create
	timer.Create = function(name, delay, reps, fn, ...)
		if not MP.Recording or not isfunction(fn) or IsOwn(fn) then
			return realTimerCreate(name, delay, reps, fn, ...)
		end

		local u = MP.GetUnit('timer  ' .. tostring(name), 'timer', fn)
		return realTimerCreate(name, delay, reps, MP.Wrap(u, fn), ...)
	end

	realTimerSimple = timer.Simple
	timer.Simple = function(delay, fn, ...)
		if not MP.Recording or not isfunction(fn) or IsOwn(fn) then
			return realTimerSimple(delay, fn, ...)
		end

		local src = '?'
		local ok, info = pcall(debug_getinfo, fn, 'S')
		if ok and info then src = (info.short_src or '?') .. ':' .. (info.linedefined or 0) end

		local u = MP.GetUnit('timer.Simple  ' .. src, 'timer', fn)
		return realTimerSimple(delay, MP.Wrap(u, fn), ...)
	end
end

local function InstallNet()
	local n = 0

	local store = FindUpvalueTable(net.Receive, function(t)
		for k, v in pairs(t) do
			return isstring(k) and isfunction(v)
		end
		return false
	end)

	if store then
		for name, fn in pairs(store) do
			if isfunction(fn) then
				if PatchField(store, name, 'net  ' .. tostring(name), 'net') then n = n + 1 end
			end
		end
	end

	MP.Coverage.net = store and n or 'new-only'

	realNetReceive = net.Receive
	net.Receive = function(name, fn, ...)
		if not MP.Recording or not isfunction(fn) or IsOwn(fn) then
			return realNetReceive(name, fn, ...)
		end

		local u = MP.GetUnit('net  ' .. tostring(name), 'net', fn)
		return realNetReceive(name, MP.Wrap(u, fn), ...)
	end
end

local function InstallEntities()
	local ok, stored = pcall(scripted_ents.GetList)
	if not ok or not istable(stored) then
		MP.Coverage.entities = 'none'
		return
	end

	local n = 0
	for class, data in pairs(stored) do
		local t = istable(data) and rawget(data, 't') or nil
		if istable(t) then
			if PatchField(t, 'Draw', 'ent:Draw  ' .. class, 'entity') then n = n + 1 end
			if PatchField(t, 'DrawTranslucent', 'ent:DrawTranslucent  ' .. class, 'entity') then n = n + 1 end
			if PatchField(t, 'Think', 'ent:Think  ' .. class, 'entity') then n = n + 1 end
		end
	end

	MP.Coverage.entities = n
end

local PANEL_METHODS = { 'Paint', 'PaintOver', 'Think', 'PerformLayout' }

local function InstallPanels()
	local store = FindUpvalueTable(vgui.GetControlTable, function(t)
		for k, v in pairs(t) do
			return isstring(k) and istable(v)
		end
		return false
	end)

	if not store then
		MP.Coverage.panels = 'none'
		return
	end

	local n = 0
	for name, tbl in pairs(store) do
		if istable(tbl) then
			for i = 1, #PANEL_METHODS do
				local m = PANEL_METHODS[i]
				if PatchField(tbl, m, 'panel:' .. m .. '  ' .. name, 'panel') then n = n + 1 end
			end
		end
	end

	MP.Coverage.panels = n
end

---@param pnl Panel
---@param depth number
---@param acc table
local function WalkLivePanels(pnl, depth, acc)
	local okt, tbl = pcall(pnl.GetTable, pnl)

	if okt and istable(tbl) then
		local class = '?'
		local okc, c = pcall(pnl.GetClassName, pnl)
		if okc and isstring(c) then class = c end

		for i = 1, #PANEL_METHODS do
			local m = PANEL_METHODS[i]
			if PatchField(tbl, m, 'panel:' .. m .. '  ' .. class, 'panel') then acc.n = acc.n + 1 end
		end
	end

	if depth >= 32 then return end

	local okk, kids = pcall(pnl.GetChildren, pnl)
	if not okk or not istable(kids) then return end

	for i = 1, #kids do
		local c = kids[i]
		if IsValid(c) then WalkLivePanels(c, depth + 1, acc) end
	end
end

local function InstallLivePanels()
	local world = vgui.GetWorldPanel()
	if not IsValid(world) then
		MP.Coverage.livePanels = 'none'
		return
	end

	local acc = { n = 0 }
	WalkLivePanels(world, 0, acc)

	MP.Coverage.livePanels = acc.n
end

function MP.InstallInstrumentation()
	if installed then return end
	installed = true

	patched = {}
	MP.Coverage = {}

	local T = MP.Targets
	if T.hooks    then pcall(InstallHooks) end
	if T.gamemode then pcall(InstallGamemode) end
	if T.timers   then pcall(InstallTimers) end
	if T.net      then pcall(InstallNet) end
	if T.entities then pcall(InstallEntities) end
	if T.panels   then pcall(InstallPanels) pcall(InstallLivePanels) end

	MP.Coverage.total = #patched
end

function MP.RemoveInstrumentation()
	if not installed then return end
	installed = false

	for i = #patched, 1, -1 do
		local p = patched[i]
		if rawget(p.tbl, p.key) == p.wrapper then
			p.tbl[p.key] = p.orig
		end
		patched[i] = nil
	end

	if realHookAdd then hook.Add = realHookAdd realHookAdd = nil end
	if realNetReceive then net.Receive = realNetReceive realNetReceive = nil end
	if realTimerCreate then timer.Create = realTimerCreate realTimerCreate = nil end
	if realTimerSimple then timer.Simple = realTimerSimple realTimerSimple = nil end
end

