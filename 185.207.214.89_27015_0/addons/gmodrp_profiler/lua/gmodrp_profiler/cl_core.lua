-- oink.industries
-- lua source: addons/gmodrp_profiler/lua/gmodrp_profiler/cl_core.lua
local MP = GmodRPProfiler
local Cfg = MP.Cfg

local SysTime = SysTime
local collectgarbage = collectgarbage
local isfunction = isfunction
local debug_getinfo = debug.getinfo
local math_max = math.max

MP.Units    = MP.Units or {}
MP.UnitList = MP.UnitList or {}
MP.Buckets  = MP.Buckets or {}
MP.Spikes   = MP.Spikes or {}
MP.C        = MP.C or {}
MP.CFrame   = MP.CFrame or {}
MP.CTotal   = MP.CTotal or {}

MP.Recording  = false
MP.BucketHead = 0
MP.BucketFill = 0
MP.BucketSeq  = 0
MP.Frames     = 0
MP.StartedAt  = 0
MP.Elapsed    = 0
MP.CallCost   = 0
MP.AvgFT      = 0
MP.LastFT     = 0
MP.LastLuaMs  = 0
MP.LastAlloc  = 0
MP.WorstFT    = 0
MP.CallsFrame = 0

local rec = false
local touched, nTouched = {}, 0
local btouch, nBTouch = {}, 0
local childTime = 0
local lastEnd = 0
local lastMem = 0
local bucket = nil
local bucketStart = 0
local callsFrame = 0

for _, ci in ipairs(MP.CounterInfo) do
	MP.C[ci.key] = 0
	MP.CFrame[ci.key] = 0
	MP.CTotal[ci.key] = 0
end

---@param key string
---@param kind string
---@param fn function|nil
---@return table
function MP.GetUnit(key, kind, fn)
	local u = MP.Units[key]
	if u then return u end

	u = {
		key = key, kind = kind, src = '?', line = 0,
		calls = 0, incl = 0, excl = 0, peak = 0, frames = 0,
		fIncl = 0, fExcl = 0, fCalls = 0, touched = false,
		bIncl = 0, bExcl = 0, bCalls = 0, bTouch = false,
	}

	if isfunction(fn) then
		local ok, info = pcall(debug_getinfo, fn, 'S')
		if ok and info then
			u.src = info.short_src or '?'
			u.line = info.linedefined or 0
		end
	end

	MP.Units[key] = u
	MP.UnitList[#MP.UnitList + 1] = u

	return u
end

---@param u table
---@param dt number
---@param child number
local function Record(u, dt, child)
	local excl = dt - child
	if excl < 0 then excl = 0 end

	u.calls = u.calls + 1
	u.incl = u.incl + dt
	u.excl = u.excl + excl
	if dt > u.peak then u.peak = dt end

	if not u.touched then
		u.touched = true
		nTouched = nTouched + 1
		touched[nTouched] = u
		u.fIncl, u.fExcl, u.fCalls = 0, 0, 0
		u.frames = u.frames + 1
	end

	u.fIncl = u.fIncl + dt
	u.fExcl = u.fExcl + excl
	u.fCalls = u.fCalls + 1
	callsFrame = callsFrame + 1
end

MP.Record = Record

local function Finish(u, t0, saved, ...)
	local dt = SysTime() - t0

	Record(u, dt, childTime)
	childTime = saved + dt

	return ...
end

---@param u table
---@param fn function
---@return function
function MP.Wrap(u, fn)
	return function(...)
		if not rec then return fn(...) end

		local saved = childTime
		childTime = 0

		local t0 = SysTime()
		return Finish(u, t0, saved, fn(...))
	end
end

---@param arr table
---@param n number
---@param cap number
---@param ms number
---@param key string
---@param src string
---@param line number
---@param calls number
---@param kind string
---@return number
local function TopInsert(arr, n, cap, ms, key, src, line, calls, kind)
	if n >= cap and ms <= arr[cap].ms then return n end

	local pos = (n < cap) and (n + 1) or cap
	while pos > 1 and arr[pos - 1].ms < ms do
		local dst, s = arr[pos], arr[pos - 1]
		dst.ms, dst.key, dst.src, dst.line, dst.calls, dst.kind = s.ms, s.key, s.src, s.line, s.calls, s.kind
		pos = pos - 1
	end

	local e = arr[pos]
	e.ms, e.key, e.src, e.line, e.calls, e.kind = ms, key, src, line, calls, kind

	return (n < cap) and (n + 1) or n
end

MP.TopInsert = TopInsert

---@param t number
local function NewBucket(t)
	MP.BucketHead = MP.BucketHead % Cfg.MaxBuckets + 1

	local b = MP.Buckets[MP.BucketHead]
	if not b then
		b = { top = {}, cnt = {}, fn = {} }
		for i = 1, Cfg.TopPerBucket do
			b.top[i] = { ms = 0 }
			b.fn[i] = { ms = 0 }
		end
		MP.Buckets[MP.BucketHead] = b
	end

	b.t0 = t
	b.dt = 0
	b.frames = 0
	b.sumFT = 0
	b.worstFT = 0
	b.worstLuaMs = 0
	b.luaMs = 0
	b.alloc = 0
	b.mem = lastMem
	b.fps = 0
	b.fpsMin = 0
	b.nTop = 0
	b.nFn = 0

	local cnt = b.cnt
	for i = 1, #MP.CounterInfo do cnt[MP.CounterInfo[i].key] = 0 end

	bucket = b
	bucketStart = t
end

---@param t number
local function CloseBucket(t)
	local b = bucket
	if not b then return end

	local dt = t - b.t0
	b.dt = dt
	b.fps = (dt > 0) and (b.frames / dt) or 0
	b.fpsMin = (b.worstFT > 0) and (1 / b.worstFT) or 0

	local n, cap, top = 0, Cfg.TopPerBucket, b.top
	for i = 1, nBTouch do
		local u = btouch[i]
		local ms = u.bExcl * 1000
		if ms >= Cfg.MinCallMs then
			n = TopInsert(top, n, cap, ms, u.key, u.src, u.line, u.bCalls, u.kind)
		end
		u.bTouch = false
		u.bIncl, u.bExcl, u.bCalls = 0, 0, 0
		btouch[i] = nil
	end
	b.nTop = n
	nBTouch = 0

	if MP.SamplerFillBucket then MP.SamplerFillBucket(b) end

	MP.BucketSeq = MP.BucketSeq + 1
	b.seq = MP.BucketSeq

	if MP.BucketFill < Cfg.MaxBuckets - 1 then
		MP.BucketFill = MP.BucketFill + 1
	end
end

---@param i number
---@return table|nil
function MP.BucketAt(i)
	local fill = MP.BucketFill
	if i < 1 or i > fill then return nil end

	local idx = MP.BucketHead - fill + i - 1
	idx = (idx - 1) % Cfg.MaxBuckets + 1

	return MP.Buckets[idx]
end

---@param t number
---@param ft number
---@param luaMs number
local function CaptureSpike(t, ft, luaMs)
	local sp = MP.Spikes
	local e

	if #sp >= Cfg.MaxSpikes then
		e = table.remove(sp, 1)
	else
		e = { list = {} }
		for i = 1, Cfg.SpikeTop do e.list[i] = { ms = 0 } end
	end

	sp[#sp + 1] = e
	e.t = t
	e.ms = ft * 1000
	e.luaMs = luaMs
	e.real = RealTime()

	local n, cap = 0, Cfg.SpikeTop
	for i = 1, nTouched do
		local u = touched[i]
		n = TopInsert(e.list, n, cap, u.fExcl * 1000, u.key, u.src, u.line, u.fCalls, u.kind)
	end
	e.n = n
end

local function OnFrame()
	local now = SysTime()
	local ft = now - lastEnd
	lastEnd = now

	local mem = collectgarbage('count')
	local alloc = mem - lastMem
	lastMem = mem
	if alloc < 0 then alloc = 0 end

	local luaS = 0
	for i = 1, nTouched do
		local u = touched[i]
		luaS = luaS + u.fExcl

		if not u.bTouch then
			u.bTouch = true
			nBTouch = nBTouch + 1
			btouch[nBTouch] = u
			u.bIncl, u.bExcl, u.bCalls = 0, 0, 0
		end

		u.bIncl = u.bIncl + u.fIncl
		u.bExcl = u.bExcl + u.fExcl
		u.bCalls = u.bCalls + u.fCalls
	end

	local luaMs = luaS * 1000
	local valid = (ft > 0)

	if valid then
		MP.Frames = MP.Frames + 1
		MP.LastFT = ft
		MP.LastLuaMs = luaMs
		MP.LastAlloc = alloc
		MP.CallsFrame = callsFrame
		if ft > MP.WorstFT then MP.WorstFT = ft end

		if MP.AvgFT <= 0 then
			MP.AvgFT = ft
		else
			MP.AvgFT = MP.AvgFT * 0.94 + ft * 0.06
		end

		local b = bucket
		if b then
			b.frames = b.frames + 1
			b.sumFT = b.sumFT + ft
			b.luaMs = b.luaMs + luaMs
			b.alloc = b.alloc + alloc
			b.mem = mem

			if ft > b.worstFT then
				b.worstFT = ft
				b.worstLuaMs = luaMs
			end

			local cnt, cur = b.cnt, MP.C
			for i = 1, #MP.CounterInfo do
				local k = MP.CounterInfo[i].key
				cnt[k] = cnt[k] + cur[k]
			end
		end

		if ft > math_max(MP.AvgFT * Cfg.SpikeFactor, Cfg.SpikeMinMs / 1000) then
			CaptureSpike(now, ft, luaMs)
		end
	end

	local cur, frm, tot = MP.C, MP.CFrame, MP.CTotal
	for i = 1, #MP.CounterInfo do
		local k = MP.CounterInfo[i].key
		frm[k] = cur[k]
		tot[k] = tot[k] + cur[k]
		cur[k] = 0
	end

	for i = 1, nTouched do
		touched[i].touched = false
		touched[i] = nil
	end
	nTouched = 0
	childTime = 0
	callsFrame = 0

	if now - bucketStart >= Cfg.BucketTime then
		CloseBucket(now)
		NewBucket(now)
	end
end

local function Calibrate()
	local u = MP.GetUnit('__calibrate', 'internal', nil)
	u.touched = true

	local f = function() end
	local w = MP.Wrap(u, f)

	local t0 = SysTime()
	for _ = 1, 3000 do w() end
	local t1 = SysTime()
	for _ = 1, 3000 do f() end
	local t2 = SysTime()

	MP.CallCost = math_max(((t1 - t0) - (t2 - t1)) / 3000, 0)

	MP.Units['__calibrate'] = nil
	for i = #MP.UnitList, 1, -1 do
		if MP.UnitList[i] == u then
			table.remove(MP.UnitList, i)
			break
		end
	end

	callsFrame = 0
end

function MP.Reset()
	MP.Units = {}
	MP.UnitList = {}
	MP.Spikes = {}
	MP.Frames = 0
	MP.BucketHead = 0
	MP.BucketFill = 0
	MP.BucketSeq = 0
	MP.AvgFT = 0
	MP.WorstFT = 0
	MP.LastFT = 0
	MP.LastLuaMs = 0
	MP.LastAlloc = 0
	MP.Elapsed = 0
	MP.CallsFrame = 0

	for i = 1, nTouched do touched[i] = nil end
	for i = 1, nBTouch do btouch[i] = nil end
	nTouched, nBTouch = 0, 0
	childTime = 0
	callsFrame = 0
	bucket = nil

	for i = 1, #MP.CounterInfo do
		local k = MP.CounterInfo[i].key
		MP.C[k], MP.CFrame[k], MP.CTotal[k] = 0, 0, 0
	end
end

function MP.Start()
	if MP.Recording then return end

	MP.Reset()

	rec = true
	MP.Recording = true
	MP.StartedAt = SysTime()
	lastEnd = SysTime()
	lastMem = collectgarbage('count')

	NewBucket(SysTime())
	Calibrate()

	MP.InstallCounters()
	MP.InstallInstrumentation()

	hook.Add('PostRender', 'GmodRPProfiler.Frame', OnFrame)
end

function MP.Stop()
	if not MP.Recording then return end

	rec = false
	MP.Recording = false
	MP.Elapsed = SysTime() - MP.StartedAt

	hook.Remove('PostRender', 'GmodRPProfiler.Frame')

	MP.SamplerStop()
	MP.RemoveInstrumentation()
	MP.RemoveCounters()

	CloseBucket(SysTime())
end

function MP.Toggle()
	if MP.Recording then MP.Stop() else MP.Start() end
end

