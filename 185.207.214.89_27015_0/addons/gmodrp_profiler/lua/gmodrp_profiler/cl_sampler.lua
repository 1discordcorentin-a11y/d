-- oink.industries
-- lua source: addons/gmodrp_profiler/lua/gmodrp_profiler/cl_sampler.lua
local MP = GmodRPProfiler

local debug_getinfo = debug.getinfo
local debug_sethook = debug.sethook

local counts = {}
local active = false
local total = 0

MP.SamplerActive = false

local function OnSample()
	local info = debug_getinfo(2, 'Sln')
	if not info then return end

	local src = info.short_src or '?'
	local line = info.linedefined or 0
	local key = src .. ':' .. line

	local e = counts[key]
	if not e then
		e = { n = 0, name = info.name or '?', src = src, line = line }
		counts[key] = e
	elseif e.name == '?' and info.name then
		e.name = info.name
	end

	e.n = e.n + 1
	total = total + 1
end

---@return boolean
function MP.SamplerStart()
	if active then return true end
	if not MP.Recording then return false end

	for _, e in pairs(counts) do e.n = 0 end
	total = 0

	if not pcall(debug_sethook, OnSample, '', MP.Cfg.SampleStep) then return false end

	active = true
	MP.SamplerActive = true

	return true
end

function MP.SamplerStop()
	if not active then return end

	active = false
	MP.SamplerActive = false

	pcall(debug_sethook)
end

function MP.SamplerToggle()
	if active then MP.SamplerStop() else MP.SamplerStart() end
end

---@param b table
function MP.SamplerFillBucket(b)
	if not active then
		b.nFn = 0
		b.fnTotal = 0
		return
	end

	local n, cap = 0, MP.Cfg.TopPerBucket
	for _, e in pairs(counts) do
		if e.n > 0 then
			n = MP.TopInsert(b.fn, n, cap, e.n, e.name, e.src, e.line, e.n, 'sample')
			e.n = 0
		end
	end

	b.nFn = n
	b.fnTotal = total
	total = 0
end

