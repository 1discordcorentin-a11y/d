-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/jobs/sh_level.lua
JobLevels = JobLevels || {Trees={}, JobToID={}, IDToName={}, UnlockIDToData={}, IDToNotifyID={}, Gadgets={}, LeafFinals={}}
JobLevels.Gadgets = JobLevels.Gadgets || {}
JobLevels.LeafFinals = JobLevels.LeafFinals || {}

JobLevels.RespecCost = 10000000

local compound = 30

local function AddUnlocks(id, tree, previous_unlock_id)
	for k, v in ipairs(tree) do
		v.previous = previous_unlock_id || 0
		JobLevels.UnlockIDToData[id][v.id] = v
		if v.tree then
			AddUnlocks(id, v.tree, v.id)
			if !JobLevels.UnlockIDToData[id][previous_unlock_id].opposing then
				JobLevels.UnlockIDToData[id][previous_unlock_id].opposing = {}
			end
			JobLevels.UnlockIDToData[id][previous_unlock_id].opposing[v.id] = true
			continue
		end
		previous_unlock_id = v.id
	end
end

local function CollectLeafFinals(tree, out)
	local has_branch = false
	for k, v in ipairs(tree) do
		if v.tree then
			has_branch = true
			CollectLeafFinals(v.tree, out)
		end
	end
	if !has_branch && #tree > 0 then
		table.insert(out, tree[#tree].id)
	end
end

function JobLevels.Register(job_index, id, tree, name, notify_id)
	JobLevels.Trees[id] = tree
	JobLevels.JobToID[job_index] = id
	JobLevels.IDToName[id] = name
	JobLevels.UnlockIDToData[id] = {}
	JobLevels.IDToNotifyID[id] = notify_id
	AddUnlocks(id, tree)
	JobLevels.LeafFinals[id] = {}
	CollectLeafFinals(tree, JobLevels.LeafFinals[id])
end

function JobLevels.RegisterGadgets(id, gadgets)
	JobLevels.Gadgets[id] = gadgets
	for k, v in ipairs(gadgets) do
		v.previous = 0
		v.gadget = true
		JobLevels.UnlockIDToData[id][v.id] = v
	end
end

function JobLevels.OwnsAnyLeafFinal(job_id, unlocks)
	if !unlocks then return false end
	for k, unlock_id in ipairs(JobLevels.LeafFinals[job_id] || {}) do
		local v = unlocks[unlock_id]
		if v != nil && v != false then
			return true
		end
	end
	return false
end

function JobLevels.AddJob(job_index, id)
	JobLevels.JobToID[job_index] = id
end

function JobLevels.RemoveJob(job_index)
	JobLevels.JobToID[job_index] = nil
end

local function TableMatch(tbl1, tbl2)
	for k, v in pairs(tbl1) do
		for x, y in pairs(tbl2) do
			if k == x then
				return true
			end
		end
	end
end

local function UnlockIsOwned(unlocks, unlock_id)
	local v = unlocks[unlock_id]
	return v != nil && v != false
end

local function HasUnlockAncestorChain(job_id, unlocks, unlock)
	if !unlocks || !unlock then return false end
	local cur = unlock
	while cur.previous != 0 do
		local pid = cur.previous
		if !UnlockIsOwned(unlocks, pid) then
			return false
		end
		cur = JobLevels.UnlockIDToData[job_id][pid]
		if !cur then return false end
	end
	return true
end

function JobLevels.SanitizeUnlocks(job_id, unlocks)
	if !unlocks || !JobLevels.UnlockIDToData[job_id] then return end
	local changed = true
	while changed do
		changed = false
		local remove = {}
		for uid, eq in pairs(unlocks) do
			local u = JobLevels.UnlockIDToData[job_id][uid]
			if !u || !HasUnlockAncestorChain(job_id, unlocks, u) then
				remove[#remove + 1] = uid
			end
		end
		for i = 1, #remove do
			unlocks[remove[i]] = nil
			changed = true
		end
	end
end

function JobLevels.CanUnlock(job_id, unlock_id, unlock, data)
	if !unlock || !data then return false end
	if Cloud.QAMode then return true end
	local ulocks = data.unlocks || {}
	if unlock.gadget then
		return data.points && data.points >= 1 && !ulocks[unlock_id] && JobLevels.OwnsAnyLeafFinal(job_id, ulocks)
	end
	local previous_unlock = unlock.previous != 0 && JobLevels.UnlockIDToData[job_id][unlock.previous]
	local is_opposed = previous_unlock && previous_unlock.opposing && TableMatch(ulocks, previous_unlock.opposing)
	local has_previous = HasUnlockAncestorChain(job_id, ulocks, unlock)
	return data.points && data.points >= 1 && !is_opposed && has_previous && !ulocks[unlock_id]
end

function JobLevels.JobExists(job)
	return JobLevels.Trees[job]
end

function JobLevels.TotalMinutesToLevel(level)
	local total = 0
	for i=0, level do
		total = total + (60 + (i * compound))
	end
	return total
end

function JobLevels.GetLevelProgress(total_minutes, current_level)
	local minutes_overlap = (total_minutes - JobLevels.TotalMinutesToLevel((current_level - 1)))
	return minutes_overlap 
end

function JobLevels.GetMinutesToLevel(level)
	return 60 + (level * compound)
end

function JobLevels.Armor(amount)
	return function(ply) ply:SetArmor(ply:Armor() + amount) end
end

function JobLevels.Speed(amount)
	return function(ply) ply:SetRunSpeed(ply:GetRunSpeed() + amount) end
end

local function CountPossibleOptions(tree)
	local count = 0
	for k, v in ipairs(tree) do
		if v.tree then 
			count = count + 1 
		end
	end
	return count
end

function JobLevels.CountTree(tree)
	local count = 0
	local options = CountPossibleOptions(tree)
	if options > 0 then
		for k, v in ipairs(tree) do
			if v.tree then
				count = count + k + JobLevels.CountTree(v.tree)
				break
			end
		end
	else
		count = count + #tree
	end
	return count
end

function JobLevels.CountBuyout(job_id)
	return JobLevels.CountTree(JobLevels.Trees[job_id]) + #(JobLevels.Gadgets[job_id] || {})
end
