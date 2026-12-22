-- oink.industries
-- lua source: addons/gmodrp_profiler/lua/gmodrp_profiler/cl_census.lua
local MP = GmodRPProfiler

MP.Census = MP.Census or {
	entTotal = 0, entClient = 0, entTop = {},
	panelTotal = 0, panelVisible = 0, panelTop = {},
	hookTotal = 0, hookTop = {},
	players = 0, mem = 0, at = 0,
}

---@param tbl table
---@param out table
---@param limit number
local function TopOf(tbl, out, limit)
	for i = #out, 1, -1 do out[i] = nil end

	for k, v in pairs(tbl) do
		out[#out + 1] = { name = k, n = v }
	end

	table.sort(out, function(a, b) return a.n > b.n end)

	for i = #out, limit + 1, -1 do out[i] = nil end
end

---@param p Panel
---@param acc table
---@param depth number
local function WalkPanels(p, acc, depth)
	local kids = p:GetChildren()

	for i = 1, #kids do
		local c = kids[i]
		if IsValid(c) then
			local cn = c:GetClassName() or '?'
			acc.counts[cn] = (acc.counts[cn] or 0) + 1
			acc.total = acc.total + 1
			if c:IsVisible() then acc.visible = acc.visible + 1 end

			if depth < 32 then WalkPanels(c, acc, depth + 1) end
		end
	end
end

function MP.UpdateCensus()
	local cs = MP.Census
	cs.at = RealTime()

	local classes = {}
	local all = ents.GetAll()
	local nClient = 0

	for i = 1, #all do
		local e = all[i]
		if IsValid(e) then
			local cn = e:GetClass() or '?'
			classes[cn] = (classes[cn] or 0) + 1
			if e:EntIndex() <= 0 then nClient = nClient + 1 end
		end
	end

	cs.entTotal = #all
	cs.entClient = nClient
	TopOf(classes, cs.entTop, 14)

	local acc = { counts = {}, total = 0, visible = 0 }
	local ok = pcall(WalkPanels, vgui.GetWorldPanel(), acc, 0)
	if ok then
		cs.panelTotal = acc.total
		cs.panelVisible = acc.visible
		TopOf(acc.counts, cs.panelTop, 14)
	end

	local hooks = {}
	local nHooks = 0
	local ht = hook.GetTable()

	if istable(ht) then
		for event, tbl in pairs(ht) do
			if istable(tbl) then
				local n = 0
				for _ in pairs(tbl) do n = n + 1 end
				hooks[event] = n
				nHooks = nHooks + n
			end
		end
	end

	cs.hookTotal = nHooks
	TopOf(hooks, cs.hookTop, 14)

	cs.players = #player.GetAll()
	cs.mem = collectgarbage('count')
end

