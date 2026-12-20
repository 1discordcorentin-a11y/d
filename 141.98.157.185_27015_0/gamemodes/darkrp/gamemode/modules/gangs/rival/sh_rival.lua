-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/rival/sh_rival.lua
-- Rival gangs: unlock via store item gang_rival_system. Integrations (e.g. metal detector) can use
-- Gangs.Rivals.PlayerTargetsRival(viewer, target) when both are players with gangs.

Gangs.Rivals = Gangs.Rivals or {}

if CLIENT then
	Gangs.Rivals._fetchedRivalDisplayNames = Gangs.Rivals._fetchedRivalDisplayNames or {}
end

Gangs.Rivals.MAX_RIVALS = 3
Gangs.Rivals.STORE_ITEM = "gang_rival_system"
-- Server: ply.NextCommand delay after Gangs.Rivals.Add / Remove (seconds).
Gangs.Rivals.CHANGE_COOLDOWN_SECONDS = Gangs.Rivals.CHANGE_COOLDOWN_SECONDS or 180

-- Fixed DB + cache gang for dev (Cloud.TestMode or single-player). Add rival using an online member of this gang (player lookup):
Gangs.Rivals.DEV_BENCHMARK_GANG_NAME = "Benchmark Rival Gang"
-- gw_rival_benchmark — link your gang + seed stats. gw_rival_benchmark_kills [n] — add more kill rows. See rival/sv_rival_dev_gang.lua.

-- Label for UI / logs: AllNames / SendName map first, then client fetch cache (see ResolveDisplayNames), else placeholder.
function Gangs.Rivals.RivalIdToDisplayName(id)
	id = tonumber(id)
	if not id or id <= 0 then return "" end
	if Gangs.Cache and Gangs.Cache.GetName then
		local nm = Gangs.Cache.GetName(id)
		if nm and nm ~= "" then return nm end
	end
	if CLIENT and Gangs.Rivals._fetchedRivalDisplayNames then
		local cached = Gangs.Rivals._fetchedRivalDisplayNames[id]
		if cached and cached ~= "" then return cached end
	end
	return "Unknown gang #" .. tostring(id)
end

-- Killer's gang must have marked victim's gang as a rival (one-way). Uses cached rival *IDs* (see GetRivals).
function Gangs.Rivals.GangHasRivalIds(killerGangId, victimGangId)
	killerGangId = tonumber(killerGangId)
	victimGangId = tonumber(victimGangId)
	if not killerGangId or not victimGangId or killerGangId == victimGangId then return false end
	local killerName = Gangs.Cache.IDToName and Gangs.Cache.IDToName(killerGangId)
	if not killerName then return false end
	local t = Gangs.Cache.GetRivals and Gangs.Cache.GetRivals(killerName)
	if not t then return false end
	for _, rid in ipairs(t) do
		if tonumber(rid) == victimGangId then return true end
	end
	return false
end

-- Backward compat when callers only have gang *names* (both gangs must be in Gangs.Cache for IDs).
function Gangs.Rivals.GangHasRival(gangName, rivalGangName)
	if not gangName or not rivalGangName or gangName == rivalGangName then return false end
	local a = Gangs.Cache.GetID and Gangs.Cache.GetID(gangName)
	local b = Gangs.Cache.GetID and Gangs.Cache.GetID(rivalGangName)
	if a and b then return Gangs.Rivals.GangHasRivalIds(a, b) end
	return false
end

-- For integrations (e.g. metal detector): viewer's gang considers target's gang a rival.
function Gangs.Rivals.PlayerTargetsRival(viewer, target)
	if not IsValid(viewer) or not IsValid(target) or not viewer:IsPlayer() or not target:IsPlayer() then return false end
	local g = viewer:GetGang()
	if not g or g == "" then return false end
	if not Gangs.Cache.HasItem(g, Gangs.Rivals.STORE_ITEM) then return false end
	return Gangs.Rivals.GangHasRivalIds(viewer:GetGangID(), target:GetGangID())
end

