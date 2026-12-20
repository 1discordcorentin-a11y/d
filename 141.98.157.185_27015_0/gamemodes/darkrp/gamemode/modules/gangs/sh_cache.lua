-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/sh_cache.lua
if Gangs.Cache then return end

Gangs.Cache = Gangs.Cache or {}

local cache = {}
local ids = {}

local cached_names = {}
local cached_ids = {}

function Gangs.Cache.GetNames()
	return cached_names
end

function Gangs.Cache.GetName(id)
	return cached_names[id] || ids[id]
end

-- Server: id->name from a trusted query (e.g. rival display resolve). Does not load full gang or touch ids[] (IsCached / GetGangData).
function Gangs.Cache.StoreResolvedGangName(gang_id, name)
	if not SERVER then return end
	local gid = tonumber(gang_id)
	if not gid or gid <= 0 or not name or name == "" then return end
	cached_names[gid] = tostring(name)
end

function Gangs.Cache.GetAll()
	return cache
end

function Gangs.Cache.IDFromName(name)
	return cached_ids[name]
end

function Gangs.Cache.GetItems(gang)
    return cache[gang].items
end

function Gangs.Cache.HasItem(gang, item_id)
	if not gang or not cache[gang] or not cache[gang].items then return false end
	return table.HasValue(cache[gang].items, item_id)
end

function Gangs.Cache.NewGang(data)
    cache[data.name] = data
    ids[data.gang_id] = data.name

	//global
	cached_names[data.gang_id] = data.name
	cached_ids[data.name] = data.gang_id
end

function Gangs.Cache.GetPrestige(gang)
	return cache[gang].prestige || 0
end

function Gangs.Cache.UpdatePrestige(gang, prestige)
	cache[gang].prestige = prestige
end

function Gangs.Cache.GetPrestigeTokens(gang)
	return cache[gang].prestige_tokens || 0
end

function Gangs.Cache.UpdatePrestigeTokens(gang, tokens)
	cache[gang].prestige_tokens = tokens
end

function Gangs.Cache.GetData(gang)
    return cache[gang]
end

function Gangs.Cache.GetMemberData(gang, steamid)
    return cache[gang].members[steamid]
end

function Gangs.Cache.IsCached(gang_id)
    return ids[gang_id] != nil
end

function Gangs.Cache.IDToName(gang_id)
    return ids[gang_id]
end

function Gangs.Cache.GetPower(gang)
    return cache[gang].power or 0
end

function Gangs.Cache.GetCredits(gang)
    return cache[gang].credits or 0
end

function Gangs.Cache.GetBankBalance(gang)
	return cache[gang].bank_balance or 0
end

function Gangs.Cache.GetID(gang)
	if not gang or not cache[gang] then return nil end
	return cache[gang].gang_id
end

function Gangs.Cache.GetAllyGangName(gang)
	if not gang or not cache[gang] then return nil end
	local id = cache[gang].ally_gang_id
	if not id then return nil end
	return Gangs.Cache.GetName(id)
end

function Gangs.Cache.GetAllyGangId(gang)
	if not gang or not cache[gang] then return nil end
	return cache[gang].ally_gang_id
end

function Gangs.Cache.SetAllyGangId(gang, allyGangIdOrNil)
	if not cache[gang] then return end
	cache[gang].ally_gang_id = allyGangIdOrNil
end

function Gangs.Cache.GetAllyDoorAccess(gang)
	if not gang or not cache[gang] then return false end
	return cache[gang].ally_door_access == true
end

function Gangs.Cache.SetAllyDoorAccess(gang, enabled)
	if not cache[gang] then return end
	cache[gang].ally_door_access = enabled and true or false
end

function Gangs.Cache.ChangeGangName(oldName, newName)
    local data = cache[oldName]

    cache[newName] = data
    ids[data.gang_id] = newName
    cached_names[data.gang_id] = newName
    cached_ids[newName] = data.gang_id

    cached_ids[oldName] = nil
    cache[oldName] = nil
end

function Gangs.Cache.GetMOTD(gang)
    return cache[gang].motd or "Welcome!"
end

function Gangs.Cache.UpdateMOTD(gang, motd)
    cache[gang].motd = motd
end

function Gangs.Cache.GetLevel(gang)
    return (cache[gang] && cache[gang].level) or 0
end

function Gangs.Cache.GetPermanentLevels(gang)
	return cache[gang].permanent_levels
end

function Gangs.Cache.GetSignMaterial(gang)
	return cache[gang].sign_material
end

function Gangs.Cache.UpdateSignMaterial(gang, mat)
	cache[gang].sign_material = mat
end

function Gangs.Cache.SpawnedPrinter(gang)
	cache[gang].spawned_printer = true
end

function Gangs.Cache.ClearSpawnedPrinter(gang)
	if cache[gang] then
		cache[gang].spawned_printer = false
	end
end

function Gangs.Cache.HasSpawnedPrinter(gang)
	return cache[gang].spawned_printer
end

function Gangs.Cache.GetWealth(gang)
    return cache[gang].wealth
end

function Gangs.Cache.UpdateLevel(gang, newLevel)
    cache[gang].level = newLevel
end

function Gangs.Cache.GetMembers(gang)
    return cache[gang].members
end

function Gangs.Cache.GetMaxSlots(gang)
    return cache[gang].slots
end

function Gangs.Cache.UpdateItems(gang, items)
    cache[gang].items = items
end

function Gangs.Cache.AddItem(gang, item)
    table.insert(cache[gang].items, item)
end

function Gangs.Cache.RemoveItem(gang, item_id)
	if not gang or not cache[gang] or not cache[gang].items then return false end
	for i, id in ipairs(cache[gang].items) do
		if id == item_id then
			table.remove(cache[gang].items, i)
			return true
		end
	end
	return false
end

function Gangs.Cache.AddPlayerModel(gang, mdl)
    table.insert(cache[gang].player_models, mdl)
end

function Gangs.Cache.RemovePlayerModelByPath(gang, player_model)
	if not gang or not cache[gang] or not cache[gang].player_models then return false end
	for i, row in ipairs(cache[gang].player_models) do
		local path = Gangs.Exclusives and Gangs.Exclusives.ModelRowPath(row) or (istable(row) and row[1] or row)
		if path == player_model then
			table.remove(cache[gang].player_models, i)
			return true
		end
	end
	return false
end

function Gangs.Cache.GetPlayerModels(gang, mdl)
    return cache[gang].player_models || {}
end

function Gangs.Cache.UpdateMaxSlots(gang, amount)
    cache[gang].slots = amount
end

function Gangs.Cache.UpdatePower(gang, power)
    cache[gang].power = power 
end

function Gangs.Cache.UpdateCredits(gang, credits)
    cache[gang].credits = credits 
end

function Gangs.Cache.UpdateBankBalance(gang, bankBalance)
	cache[gang].bank_balance = bankBalance
end

function Gangs.Cache.GetWealth(gang)
    return cache[gang].wealth
end

function Gangs.Cache.UpdateWealth(gang, wealth)
    cache[gang].wealth = wealth
end

function Gangs.Cache.GetMaxRanks(gang)
    return cache[gang].max_ranks
end

function Gangs.Cache.GetElo(gang)
	return cache[gang].elo
end

function Gangs.Cache.SetElo(gang, elo)
	cache[gang].elo = elo
end

function Gangs.Cache.GetTurfWins(gang)
	return cache[gang].turf_wins || 0
end

function Gangs.Cache.UpdateTurfWins(gang, wins)
	if not cache[gang] then return end
	cache[gang].turf_wins = wins
end

-- Rival opponent gang_ids (numbers). Display names come from Gangs.Cache.GetName(id) / RivalIdToDisplayName.
function Gangs.Cache.GetRivals(gang)
	if not gang or not cache[gang] then return {} end
	return cache[gang].rivals or {}
end

function Gangs.Cache.SetRivals(gang, rivalGangIds)
	if not cache[gang] then return end
	cache[gang].rivals = rivalGangIds or {}
end

function Gangs.Cache.SetNumberOne(gang, status)
	cache[gang].number_one = status
end

function Gangs.Cache.IsNumberOne(gang)
	return cache[gang].number_one
end

function Gangs.Cache.UpdateMaxRanks(gang, amount)
    cache[gang].max_ranks = amount
end

function Gangs.Cache.CountOwners(gang)
    local count = 0
    for k, v in pairs(Gangs.Cache.GetMembers(gang)) do
        if v.rank == "owner" then
            count = count + 1
        end
    end
    return count
end

function Gangs.Cache.RankCount(gang)
    return table.Count(cache[gang].ranks)
end

function Gangs.Cache.GetRankWeight(gang, rank)
    if rank == "owner" then return 10 end
    if Gangs.DefaultRanks[rank] then
        return Gangs.DefaultRanks[rank]["weight"]
    end
    return cache[gang].ranks[rank]["weight"]
end

function Gangs.Cache.GetRankFlags(gang, rank)
    if Gangs.DefaultRanks[rank] then
        return Gangs.DefaultRanks[rank]
    end
    return cache[gang].ranks[rank]
end

function Gangs.Cache.GetRanks(gang)
    return cache[gang].ranks
end

function Gangs.Cache.GetContributionLevels(gang)
	if not gang or not cache[gang] then return {} end
	cache[gang].contribution_levels = cache[gang].contribution_levels or {}
	return cache[gang].contribution_levels
end

function Gangs.Cache.SetContributionLevels(gang, levels)
	if not gang or not cache[gang] then return end
	cache[gang].contribution_levels = levels or {}
end

function Gangs.Cache.GetRankChatColorsTable(gang)
    if not gang or not cache[gang] then return {} end
    cache[gang].rank_chat_colors = cache[gang].rank_chat_colors or {}
    return cache[gang].rank_chat_colors
end

function Gangs.Cache.GetRankChatColor(gang, rankName)
    if not gang or not cache[gang] then return Color(220, 220, 220) end
    local t = cache[gang].rank_chat_colors
    if t and t[rankName] then
        local c = Gangs.StringToColor(t[rankName])
        if c then return c end
    end
    return Color(220, 220, 220)
end

function Gangs.Cache.SetRankChatColorEntry(gang, rankName, colorString)
    if not gang or not cache[gang] then return end
    local tbl = Gangs.Cache.GetRankChatColorsTable(gang)
    tbl[rankName] = colorString
    cache[gang].rank_chat_colors = tbl
end

function Gangs.Cache.ClearRankChatColor(gang, rankName)
    if not gang or not cache[gang] then return end
    local tbl = cache[gang].rank_chat_colors
    if tbl then tbl[rankName] = nil end
end

function Gangs.Cache.GetRankNamesTable(gang)
    if not gang or not cache[gang] then return {} end
    cache[gang].rank_names = cache[gang].rank_names or {}
    return cache[gang].rank_names
end

function Gangs.Cache.GetRankName(gang, rank)
    local names = gang and cache[gang] and cache[gang].rank_names
    return names and names[rank] or rank
end

function Gangs.Cache.SetRankNames(gang, names)
    if not gang or not cache[gang] then return end
    cache[gang].rank_names = names
end

function Gangs.Cache.RankNameTaken(gang, name, ignoreRank)
    local ranks = table.GetKeys(Gangs.Cache.GetRanks(gang))
    table.Add(ranks, table.GetKeys(Gangs.DefaultRanks))
    for _, rank in ipairs(ranks) do
        if rank != ignoreRank and string.lower(Gangs.Cache.GetRankName(gang, rank)) == string.lower(name) then
            return true
        end
    end
    return false
end

function Gangs.Cache.RankNameError(gang, rank, name)
    if string.len(name) < 3 or string.len(name) > 9 then
        return "Rank names must be between 3 and 9 characters."
    end
    if Cloud.ContainsBadWord(name) then
        return "That rank name is not allowed."
    end
    if Gangs.Cache.RankNameTaken(gang, name, rank) then
        return "Another rank already has that name."
    end
end

function Gangs.Cache.UpdateMembersRank(gang, steamid, rank)
    cache[gang].members[steamid].rank = rank
end

function Gangs.Cache.NewRank(gang, rank, permissions)
    cache[gang].ranks[rank] = permissions
end

function Gangs.Cache.RemoveSteamID(gang, steamid)
    cache[gang].members[steamid] = nil
end

function Gangs.Cache.AddMember(gang, member, rank)
	local data = {
		steamid = member:SteamID64(),
		name = member:Name(),
		rank = rank,
		wealth = member:GetNetVar("money"),
		last_seen = nil,
		contribution_total = 0,
		last_subscription_paid = nil
	}
	cache[gang].members[member:SteamID64()] = data
	return data
end

function Gangs.Cache.UpdateMemberLastSeen(gang, steamid, timestamp)
	if cache[gang] and cache[gang].members[steamid] then
		cache[gang].members[steamid].last_seen = timestamp
	end
end

function Gangs.Cache.RankExists(gang, rank)
    return cache[gang].ranks[rank] != nil
end

function Gangs.Cache.RemoveDeadRanks(gang)
    for k, v in pairs(cache[gang].members) do
        if !Gangs.DefaultRanks[v.rank] and !Gangs.Cache.RankExists(gang, v.rank) then
            cache[gang].members[k].rank = Gangs.StartingRank
        end
    end
end

function Gangs.Cache.RemoveRank(gang, rank)
    cache[gang].ranks[rank] = nil
end

function Gangs.Cache.RemoveGang(gang)
    cache[gang] = nil
end

-- Drop server cache entry by gang name so GetGangData will reload from DB (used for dev benchmark gang refresh).
function Gangs.Cache.UncacheGangByName(gangName)
	local data = cache[gangName]
	if not data then return end
	local gid = data.gang_id
	cache[gangName] = nil
	ids[gid] = nil
	cached_names[gid] = nil
	cached_ids[gangName] = nil
	if SERVER and Gangs.Rivals and Gangs.Rivals._rivalsNamesLoadedFromDb and gid then
		Gangs.Rivals._rivalsNamesLoadedFromDb[tonumber(gid) or gid] = nil
	end
end

Gangs.Cache.NetFields = {
    ["motd"] = {id = 0, send = net.WriteString, read = net.ReadString},
    ["ranks"] = {id = 1, send = net.WriteTable, read = net.ReadTable, key = {send = net.WriteString, read = net.ReadString}},
    ["members"] = {id = 2, send = net.WriteTable, read = net.ReadTable, key = {send = net.WriteString, read = net.ReadString}},
    ["level"] = {id = 3, send = function(value) net.WriteUInt(value, 6) end, read = function() return net.ReadUInt(6) end},
    ["slots"] = {id = 4, send = function(value) net.WriteUInt(value, 6) end, read = function() return net.ReadUInt(6) end},
    ["max_ranks"] = {id = 4, send = function(value) net.WriteUInt(value, 6) end, read = function() return net.ReadUInt(6) end},
    ["power"] = {id = 5, send = function(value) net.WriteUInt(value, 8) end, read = function() return net.ReadUInt(8) end},
    ["wealth"] = {id = 6, send = function(value) net.WriteUInt(value, 32) end, read = function() return net.ReadUInt(32) end},
    ["credits"] = {id = 7, send = function(value) net.WriteUInt(value, 32) end, read = function() return net.ReadUInt(32) end},
    ["items"] = {id = 8, send = net.WriteTable, read = net.ReadTable},
    ["prestige_tokens"] = {id = 9, send = function(value) net.WriteUInt(value, 5) end, read = function() return net.ReadUInt(5) end},
    ["permanent_levels"] = {id = 10, send = net.WriteTable, read = net.ReadTable},
    ["elo"] = {id = 11, send = function(value) net.WriteUInt(value, 16) end, read = function() return net.ReadUInt(16) end},
    ["number_one"] = {id = 12, send = net.WriteBool, read = net.ReadBool},
    ["player_models"] = {id = 13, send = net.WriteTable, read = net.ReadTable},
    ["turf_wins"] = {id = 14, send = function(value) net.WriteUInt(value, 16) end, read = function() return net.ReadUInt(16) end},
    ["rivals"] = {id = 15, send = net.WriteTable, read = net.ReadTable},
    ["rank_chat_colors"] = {id = 16, send = net.WriteTable, read = net.ReadTable},
	["bank_balance"] = {
		id = 17,
		send = function(value) net.WriteString(tostring(value or 0)) end,
		read = function() return tonumber(net.ReadString() or "0") or 0 end
	},
	["contribution_levels"] = {id = 18, send = net.WriteTable, read = net.ReadTable},
	["ally_door_access"] = {id = 19, send = net.WriteBool, read = net.ReadBool},
	["rank_names"] = {id = 20, send = net.WriteTable, read = net.ReadTable},
}

Gangs.Cache.NetIDs = {}
for k, v in pairs(Gangs.Cache.NetFields) do
    Gangs.Cache.NetIDs[v.id] = k
end

if CLIENT then
    local ALL_DATA = 0
    local FIELD_UPDATE = 1
	local equip_count = 1

	function Gangs.AutoEquipItem(typ, item_id)
		timer.Simple(3 + (2 * equip_count), function()
			RunConsoleCommand("gw_equip_item", typ, item_id)
		end)
		equip_count = equip_count + 1
	end
    net.Receive("Gang.Cache.Sync", function()
        local sync = net.ReadBit()
        if sync == ALL_DATA then
            cache[LocalPlayer():GetGang()] = net.ReadTable()
			if Gangs.Exclusives and Gangs.Exclusives.RegisterOwnedPlayerModels then
				Gangs.Exclusives.RegisterOwnedPlayerModels(Gangs.Cache.GetPlayerModels(LocalPlayer():GetGang()))
			end
			hook.Run("Gangs.RivalsListUpdated")
			if Gangs.Cache.GetLevel(LocalPlayer():GetGang()) >= 13 then
				Gangs.AddESPHook()
			else
				for k, v in pairs(Gangs.Cache.GetPermanentLevels(LocalPlayer():GetGang())) do
					if k == 13 then
						Gangs.AddESPHook()
						break
					end
				end
			end
			for k, item_id in pairs(Gangs.Cache.GetItems(LocalPlayer():GetGang())) do
				if GetConVar("gang_auto_equip"):GetBool() && Gangs.Config.PrestigeShop["weapon"].options[item_id] then
					Gangs.AutoEquipItem("weapon", item_id)
				elseif GetConVar("gang_auto_equip"):GetBool() && Gangs.Config.PrestigeShop["swep"].options[item_id] then
					Gangs.AutoEquipItem("swep", item_id)
				end
			end
			if Gangs.Exclusives and Gangs.Exclusives.TryAutoEquipPendingItems then
				Gangs.Exclusives.TryAutoEquipPendingItems()
			end
        else
            local fieldName = Gangs.Cache.NetIDs[net.ReadUInt(5)]
			local old_var = cache[LocalPlayer():GetGang()][fieldName]
            local var = Gangs.Cache.NetFields[fieldName].read()
            cache[LocalPlayer():GetGang()][fieldName] = var
			if fieldName == "player_models" and Gangs.Exclusives and Gangs.Exclusives.RegisterOwnedPlayerModels then
				Gangs.Exclusives.RegisterOwnedPlayerModels(var)
			end
			if fieldName == "rivals" then
				hook.Run("Gangs.RivalsListUpdated")
			end
            if fieldName == "level" then
				if var >= 13 then
                	Gangs.AddESPHook()
				end
				if var == 0 && Gangs.Config.Levels[old_var + 1] && Gangs.Config.Levels[old_var + 1].prestige then
            		cache[LocalPlayer():GetGang()]["prestige"] = cache[LocalPlayer():GetGang()]["prestige"] + 1
            		cache[LocalPlayer():GetGang()]["prestige_tokens"] = cache[LocalPlayer():GetGang()]["prestige_tokens"] + 1
				end
            end
			if fieldName == "permanent_levels" then
				for k, v in pairs(var) do
					if k == 13 then
                		Gangs.AddESPHook()
						break
					end
				end
			end
        end
    end)

    local REMOVAL = 0
    local UPDATE = 1
    net.Receive("Gangs.Cache.SyncEmbededField", function()
        local fieldName = Gangs.Cache.NetIDs[net.ReadUInt(4)]
        local sync = net.ReadBit()
        local field = Gangs.Cache.NetFields[fieldName]
        local key = field.key.read()
        if sync == UPDATE then
            local value = field.read()
            cache[LocalPlayer():GetGang()][fieldName][key] = value
        else
            cache[LocalPlayer():GetGang()][fieldName][key] = nil
        end
    end)

    net.Receive("Gangs.Cache.AllNames", function()
		cached_names = net.ReadTable()
		for id, name in pairs(cached_names) do
			cached_ids[name] = id
		end
		hook.Run("Gangs.RivalsDisplayNamesFetched")
    end)

	net.Receive("Gangs.Cache.Name", function(l, ply)
		local id = net.ReadUInt(13)
		local name = net.ReadString()

		if LocalPlayer():GetNetVar("gang") == id && Gangs.Cache.GetName(id) then // gang changed name
			local old_name = Gangs.Cache.GetName(id) 
        	cache[name] = cache[old_name]
			cache[old_name] = nil
			cached_ids[old_name] = nil
		end

		cached_names[id] = name
		cached_ids[name] = id
		hook.Run("Gangs.RivalsDisplayNamesFetched")
	end)
end
