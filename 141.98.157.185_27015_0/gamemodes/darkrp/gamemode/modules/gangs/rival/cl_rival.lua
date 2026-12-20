-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/rival/cl_rival.lua
Gangs.Rivals = Gangs.Rivals or {}
Gangs.Rivals._statsCb = Gangs.Rivals._statsCb or nil
Gangs.Rivals._statsTimeoutAt = Gangs.Rivals._statsTimeoutAt or 0
Gangs.Rivals._resolveTimeoutAt = Gangs.Rivals._resolveTimeoutAt or 0

local function normalizeKillerRows(rows)
	if not rows then return {} end
	for _, row in ipairs(rows) do
		if row.steam ~= nil then
			row.steam = tostring(row.steam)
		end
		row.kills = tonumber(row.kills) or 0
	end
	return rows
end

local function normalizeMugRows(rows)
	if not rows then return {} end
	for _, row in ipairs(rows) do
		if row.steam ~= nil then
			row.steam = tostring(row.steam)
		end
		row.amount = tonumber(row.amount) or 0
		row.count = tonumber(row.count) or 0
	end
	return rows
end

Gangs.Rivals._resolveCb = Gangs.Rivals._resolveCb or nil

net.Receive("Gangs.Rivals.Resolve", function()
	local ok = net.ReadBool()
	local str = net.ReadString() or ""
	Gangs.Rivals._resolveTimeoutAt = 0
	if Gangs.Rivals._resolveCb then
		Gangs.Rivals._resolveCb(ok, str)
		Gangs.Rivals._resolveCb = nil
	end
end)

function Gangs.Rivals.RequestResolveSteam32(steam32, callback)
	Gangs.Rivals._resolveCb = callback
	Gangs.Rivals._resolveTimeoutAt = CurTime() + 6
	net.Start("Gangs.Rivals.Resolve")
		net.WriteString(steam32 or "")
	net.SendToServer()
end

net.Receive("Gangs.Rivals.Stats", function()
	local rival = net.ReadString()
	local usVsThem = normalizeKillerRows(net.ReadTable())
	local themVsUs = normalizeKillerRows(net.ReadTable())
	local breakUs = net.ReadTable() or {}
	local breakThem = net.ReadTable() or {}
	local mugsUs = normalizeMugRows(net.ReadTable())
	local mugsThem = normalizeMugRows(net.ReadTable())
	Gangs.Rivals._statsTimeoutAt = 0
	if Gangs.Rivals._statsCb then
		Gangs.Rivals._statsCb(rival, usVsThem, themVsUs, breakUs, breakThem, mugsUs, mugsThem)
	end
end)

function Gangs.Rivals.RequestListFromServer()
	local g = IsValid(LocalPlayer()) and LocalPlayer():GetGang() or nil
	if not g or g == "" then return end
	net.Start("Gangs.Rivals.RequestList")
	net.SendToServer()
end

Gangs.Rivals._displayNameFetchQueue = Gangs.Rivals._displayNameFetchQueue or nil
Gangs.Rivals._displayNameFetchTimer = Gangs.Rivals._displayNameFetchTimer or nil
Gangs.Rivals._pendingDisplayNameIds = Gangs.Rivals._pendingDisplayNameIds or nil

local function flushRivalDisplayNameQueue()
	Gangs.Rivals._displayNameFetchTimer = nil
	local ids = Gangs.Rivals._displayNameFetchQueue
	Gangs.Rivals._displayNameFetchQueue = nil
	if not ids or #ids == 0 then return end
	Gangs.Rivals._pendingDisplayNameIds = ids
	net.Start("Gangs.Rivals.ResolveDisplayNames")
		net.WriteTable(ids)
	net.SendToServer()
end

function Gangs.Rivals.QueueRivalDisplayNameFetch(ids)
	if not ids or #ids == 0 then return end
	Gangs.Rivals._displayNameFetchQueue = Gangs.Rivals._displayNameFetchQueue or {}
	local seen = {}
	for _, x in ipairs(Gangs.Rivals._displayNameFetchQueue) do
		seen[tonumber(x) or 0] = true
	end
	for _, id in ipairs(ids) do
		local n = tonumber(id)
		if n and n > 0 and not seen[n] then
			seen[n] = true
			table.insert(Gangs.Rivals._displayNameFetchQueue, n)
		end
	end
	if Gangs.Rivals._displayNameFetchTimer then return end
	Gangs.Rivals._displayNameFetchTimer = timer.Simple(0.05, flushRivalDisplayNameQueue)
end

net.Receive("Gangs.Rivals.ResolveDisplayNames", function()
	Gangs.Rivals._fetchedRivalDisplayNames = Gangs.Rivals._fetchedRivalDisplayNames or {}
	local t = net.ReadTable() or {}
	for id, name in pairs(t) do
		local nid = tonumber(id)
		if nid and name and tostring(name) ~= "" then
			Gangs.Rivals._fetchedRivalDisplayNames[nid] = tostring(name)
		end
	end
	if Gangs.Rivals._pendingDisplayNameIds then
		for _, nid in ipairs(Gangs.Rivals._pendingDisplayNameIds) do
			nid = tonumber(nid)
			if nid and not Gangs.Rivals._fetchedRivalDisplayNames[nid] then
				Gangs.Rivals._fetchedRivalDisplayNames[nid] = "Unknown gang #" .. tostring(nid)
			end
		end
		Gangs.Rivals._pendingDisplayNameIds = nil
	end
	hook.Run("Gangs.RivalsDisplayNamesFetched")
end)

function Gangs.Rivals.RequestStats(rivalGangId, callback)
	Gangs.Rivals._statsCb = callback
	Gangs.Rivals._statsTimeoutAt = CurTime() + 18
	net.Start("Gangs.Rivals.Stats")
		net.WriteUInt(tonumber(rivalGangId) or 0, 13)
	net.SendToServer()
end

hook.Add("Think", "Gangs.Rivals.Timeouts", function()
	local now = CurTime()

	if Gangs.Rivals._resolveTimeoutAt and Gangs.Rivals._resolveTimeoutAt > 0 and now >= Gangs.Rivals._resolveTimeoutAt then
		Gangs.Rivals._resolveTimeoutAt = 0
		Gangs.Rivals._resolveCb = nil
		Gangs.Notify("Rivals resolve timed out (no server response). If this keeps happening, report it to staff.")
	end

	if Gangs.Rivals._statsTimeoutAt and Gangs.Rivals._statsTimeoutAt > 0 and now >= Gangs.Rivals._statsTimeoutAt then
		Gangs.Rivals._statsTimeoutAt = 0
		Gangs.Rivals._statsCb = nil
		Gangs.Notify("Rivals stats timed out (no server response). If this keeps happening, report it to staff.")
	end
end)

