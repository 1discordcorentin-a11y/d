-- oink.industries
-- lua source: addons/gmodrp_profiler/lua/gmodrp_profiler/cl_report.lua
local MP = GmodRPProfiler

---@param n number
---@param d number|nil
---@return string
local function F(n, d)
	return string.format('%.' .. (d or 2) .. 'f', n or 0)
end

MP.F = F

---@param field string
---@param out table|nil
---@param filter fun(u: table): boolean|nil
---@return table
function MP.SortedUnits(field, out, filter)
	out = out or {}
	for i = #out, 1, -1 do out[i] = nil end

	local list = MP.UnitList
	for i = 1, #list do
		local u = list[i]
		if u.calls > 0 and (not filter or filter(u)) then
			out[#out + 1] = u
		end
	end

	table.sort(out, function(a, b) return (a[field] or 0) > (b[field] or 0) end)

	return out
end

local cache, cacheAt = nil, 0

---@return table
function MP.Summary()
	if cache and RealTime() - cacheAt < 0.2 then return cache end

	local frames = math.max(MP.Frames, 1)
	local elapsed = MP.Recording and (SysTime() - MP.StartedAt) or MP.Elapsed
	if elapsed <= 0 then elapsed = 1 end

	local luaMs, minFps, sumFps, nB = 0, math.huge, 0, 0

	for i = 1, MP.BucketFill do
		local b = MP.BucketAt(i)
		if b and b.frames > 0 then
			luaMs = luaMs + b.luaMs
			sumFps = sumFps + b.fps
			nB = nB + 1
			if b.fpsMin > 0 and b.fpsMin < minFps then minFps = b.fpsMin end
		end
	end

	local frameMs = elapsed * 1000 / frames
	local luaAvg = luaMs / frames
	local overhead = MP.CallCost * 1000 * (MP.CallsFrame or 0)

	cache = {
		frames = MP.Frames,
		elapsed = elapsed,
		fpsAvg = MP.Frames / elapsed,
		fpsBucketAvg = nB > 0 and (sumFps / nB) or 0,
		fpsMin = (minFps < math.huge) and minFps or 0,
		frameMs = frameMs,
		luaMs = luaAvg,
		engineMs = math.max(frameMs - luaAvg, 0),
		luaPct = frameMs > 0 and (luaAvg / frameMs * 100) or 0,
		overheadMs = overhead,
		worstFrameMs = MP.WorstFT * 1000,
	}
	cacheAt = RealTime()

	return cache
end

---@return string
function MP.BuildReport()
	local L = {}
	local function add(s) L[#L + 1] = s end

	pcall(MP.UpdateCensus)

	local s = MP.Summary()

	add('=== GmodRP Profiler ' .. MP.Version .. ' ===')
	add('Дата: ' .. os.date('%Y-%m-%d %H:%M:%S'))
	add('Карта: ' .. game.GetMap() .. '   Игроков: ' .. #player.GetAll())
	add('Запись: ' .. F(s.elapsed, 1) .. ' c, кадров: ' .. s.frames)
	add('')
	add('FPS средний: ' .. F(s.fpsAvg, 1) .. '   минимальный: ' .. F(s.fpsMin, 1))
	add('Кадр: ' .. F(s.frameMs) .. ' мс   Lua: ' .. F(s.luaMs) .. ' мс (' .. F(s.luaPct, 1) .. '%)   Движок: ' .. F(s.engineMs) .. ' мс')
	add('Худший кадр: ' .. F(s.worstFrameMs) .. ' мс')
	add('Оверхед профайлера: ~' .. F(s.overheadMs, 3) .. ' мс/кадр (' .. (MP.CallsFrame or 0) .. ' замеров)')

	local cov = MP.Coverage or {}
	add('Покрытие: хуки=' .. tostring(cov.hooks) .. '/' .. tostring(cov.hookCount) ..
		' gm=' .. tostring(cov.gamemode) .. ' таймеры=' .. tostring(cov.timers) ..
		' net=' .. tostring(cov.net) .. ' энты=' .. tostring(cov.entities) ..
		' панели(классы)=' .. tostring(cov.panels) .. ' панели(живые)=' .. tostring(cov.livePanels) ..
		' всего=' .. tostring(cov.total))
	add('')

	add('--- ТОП ПО СОБСТВЕННОМУ ВРЕМЕНИ (мс на кадр) ---')
	local sorted = MP.SortedUnits('excl')
	local frames = math.max(MP.Frames, 1)

	for i = 1, math.min(#sorted, 45) do
		local u = sorted[i]
		add(string.format('%2d. %8s мс  пик %7s мс  %6.1f выз/кадр  %-46s  %s:%d',
			i, F(u.excl * 1000 / frames, 3), F(u.peak * 1000, 2),
			u.calls / frames, u.key, u.src, u.line))
	end
	add('')

	add('--- СЧЁТЧИКИ (в среднем за кадр) ---')
	for _, ci in ipairs(MP.CounterInfo) do
		local per = (MP.CTotal[ci.key] or 0) / frames
		local mark = (per >= ci.bad) and ' [!!]' or ((per >= ci.warn) and ' [!]' or '')
		add(string.format('%-28s %9s%s', ci.name, F(per, 2), mark))
	end
	add('')

	if #MP.Spikes > 0 then
		add('--- ПРОСАДКИ (' .. #MP.Spikes .. ') ---')
		local sp = {}
		for i = 1, #MP.Spikes do sp[i] = MP.Spikes[i] end
		table.sort(sp, function(a, b) return a.ms > b.ms end)

		for i = 1, math.min(#sp, 12) do
			local e = sp[i]
			add(string.format('кадр %s мс (Lua %s мс) на %s c:', F(e.ms, 1), F(e.luaMs, 1), F(e.t - MP.StartedAt, 1)))
			for j = 1, e.n do
				local it = e.list[j]
				add(string.format('      %8s мс  %-44s  %s:%d', F(it.ms, 3), it.key, it.src, it.line))
			end
		end
		add('')
	end

	local cs = MP.Census
	if cs and cs.at > 0 then
		add('--- СОСТОЯНИЕ КЛИЕНТА ---')
		add('Энтити: ' .. cs.entTotal .. ' (клиентских ' .. cs.entClient .. ')')
		add('Панели: ' .. cs.panelTotal .. ' (видимых ' .. cs.panelVisible .. ')')
		add('Хуков зарегистрировано: ' .. cs.hookTotal)
		add('Lua память: ' .. F(cs.mem / 1024, 1) .. ' МБ')
		add('')

		add('Топ классов энтити:')
		for i = 1, math.min(#cs.entTop, 12) do
			add(string.format('      %5d  %s', cs.entTop[i].n, cs.entTop[i].name))
		end
		add('')

		add('Топ событий по числу хуков:')
		for i = 1, math.min(#cs.hookTop, 12) do
			add(string.format('      %5d  %s', cs.hookTop[i].n, cs.hookTop[i].name))
		end
	end

	return table.concat(L, '\n')
end

---@return string|nil
function MP.Export()
	local txt = MP.BuildReport()

	if not file.IsDir('gmodrp_profiler', 'DATA') then
		file.CreateDir('gmodrp_profiler')
	end

	local name = 'gmodrp_profiler/report_' .. os.date('%Y-%m-%d_%H-%M-%S') .. '.txt'
	file.Write(name, txt)

	return name
end

