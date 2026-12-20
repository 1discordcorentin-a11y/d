-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/party/sh_cfg.lua
Party = Party or {}

Party.MAX_SIZE = 3
Party.INVITE_SECONDS = 60
Party.COMMAND_COOLDOWN = 1.5
Party.PRESENCE_RANGE = 1500
Party.PAIR_WINDOW = 10
Party.TRACKER_INTERVAL = 1
Party.ESP_RANGE = 3000
Party.CHAT_TYPE = 10
Party.COLOR = Color(120, 200, 255)
Party.MessageID = Party.MessageID or Cloud.Message.Register(Party.COLOR, "Party")
Cloud.Questions.Register("join_party", "Party Invite", "Join %s's party?", 1, true, Party.INVITE_SECONDS)

Party.WEEKLY_ACTIVITY_BOND = 45
Party.WEEKLY_CONTRACT_BOND = 30
Party.WEEKLY_ACTIVITY_LIMIT = 5
Party.AFK_SECONDS = 180
Party.ARREST_REPEAT_SECONDS = 3600
Party.BETRAYAL_BOND = 15
Party.BETRAYAL_BLOCK_SECONDS = 86400
Party.UPKEEP_SECONDS = 14 * 86400
Party.UPKEEP_RECOVERY_BOND = 10
Party.UPKEEP_FIRST_RANK = 3
Party.CLEAN_RAID_SECONDS = 600
Party.PURGE_ASSIST_SECONDS = 15
Party.LOW_HEALTH = 25
Party.REVENGE_SECONDS = 15
Party.BAIL_COST = 50000
Party.CONTRACT_BOND = 10
Party.CONTRACTS_PER_WEEK = 3

Party.Activities = {
	bank_raid = {name = "Bank raids", desc = "Finish a bank robbery, both in the bank", hook = "Robbery.Completed", points = 3, area = "bank", cooldown = 1200},
	bank_defence = {name = "Bank defences", desc = "Stop a bank robbery as police", hook = "Robbery.Failed", points = 3, area = "bank", cooldown = 1200},
	terrorist_mission = {name = "Terrorist missions", desc = "Finish a terrorist mission", hook = "Terrorist.MissionReward", points = 3, each = true, cooldown = 60},
	locker_capture = {name = "Locker captures", desc = "Dock a stolen locker at a locker holder", hook = "Terrorist.CaptureLocker", points = 2, cooldown = 60},
	locker_return = {name = "Locker returns", desc = "Return the stolen locker as police", hook = "CP.ReturnedLocker", points = 2, cooldown = 60},
	mayor_hack = {name = "Mainframe hacks", desc = "Hack the mayor's computer", hook = "Mayor.Hacked", points = 2, cooldown = 60},
	mainframe_restore = {name = "Mainframe restores", desc = "Restore the hacked mainframe as police", hook = "Mayor.Restored", points = 2, cooldown = 60},
	event_win = {name = "Event wins", desc = "Both win the same event", hook = "Cloud.EventEnded", points = 2, each = true, cooldown = 60},
	purge_takedown = {name = "Purge takedowns", desc = "Both hurt a player in the purge and one of you kills", points = 2, cooldown = 120},
	hit = {name = "Hits", desc = "Finish a hit", hook = "onHitCompleted", points = 1, cooldown = 120},
	arrest = {name = "Arrests", desc = "Arrest a wanted player, same player once an hour", hook = "playerArrested", plyArgumentIndex = 3, points = 1, cooldown = 120},
	drug_sale = {name = "Drug sales", desc = "Sell drugs, gold or cigarettes", hook = "Cloud.DrugSold", points = 1, cooldown = 600},
}

Party.ActivityOrder = table.GetKeys(Party.Activities)
table.sort(Party.ActivityOrder)

Party.ExtraPoints = {
	contract = Party.CONTRACT_BOND,
	betrayal = -1,
}

Party.Ranks = {
	{name = "Party member", points = 0, variety = 0, unlocks = "Party chat, HUD roster, pings, prop sharing"},
	{name = "Associates", points = 30, variety = 0, unlocks = "Death marker"},
	{name = "Partners", points = 100, variety = 0, unlocks = "Wanted and arrest alerts, low health alert, bail your partner, hit warning"},
	{name = "Trusted", points = 225, variety = 3, unlocks = "No friendly fire (still on in turfs), shared Mine Shaft and fishing net"},
	{name = "Ride or Die", points = 400, variety = 4, trial = "hold", unlocks = "ESP, revenge marker"},
	{name = "Inseparable", points = 600, variety = 5, trial = "proven", unlocks = "Long range tracker, party radio, duo calling card"},
}

Party.PerkRanks = {
	death_marker = 1,
	alerts = 2,
	low_health = 2,
	bail = 2,
	hit_warning = 2,
	no_friendly_fire = 3,
	shared_storage = 3,
	esp = 4,
	revenge = 4,
	tracker = 5,
	radio = 5,
	duo_card = 5,
}

Party.Trials = {
	hold = {name = "Hold the Line", desc = "3 bank raids in one week where neither of you dies. Police: stop 3 bank robberies", goal = 3},
	proven = {name = "Proven", desc = "3 different activities in one week, one a bank raid. Police: one a bank defence", goal = 3},
}

Party.Contracts = {
	bank_job = {name = "Bank job", desc = "2 bank raids together", side = "criminal", event = "bank_raid", goal = 2},
	clean_getaway = {name = "Clean getaway", desc = "1 bank raid where neither of you dies", side = "criminal", event = "bank_raid", clean = true, goal = 1},
	street_business = {name = "Street business", desc = "5 drug runs together, 10 minutes apart", side = "criminal", event = "drug_sale", goal = 5},
	contract_work = {name = "Contract work", desc = "3 hits together", side = "criminal", event = "hit", goal = 3},
	mission_partners = {name = "Mission partners", desc = "2 terrorist missions together", side = "terrorist", event = "terrorist_mission", goal = 2},
	locker_heist = {name = "Locker heist", desc = "1 locker capture together", side = "terrorist", event = "locker_capture", goal = 1},
	thin_blue_line = {name = "Thin blue line", desc = "Arrest 5 wanted players together", side = "police", event = "arrest", goal = 5},
	bank_guards = {name = "Bank guards", desc = "Stop 2 bank robberies together", side = "police", event = "bank_defence", goal = 2},
	recovered = {name = "Recovered", desc = "Return the stolen locker together", side = "police", event = "locker_return", goal = 1},
	event_duo = {name = "Event duo", desc = "Both win the same event", side = "anyone", event = "event_win", goal = 1},
	rock_buddies = {name = "Rock buddies", desc = "Mine 40 ore together", side = "anyone", event = "ore", goal = 40},
	gone_fishing = {name = "Gone fishing", desc = "Catch 25 fish together", side = "anyone", event = "fish", goal = 25},
}

Party.SidePools = {
	police = {police = true, anyone = true},
	terrorist = {terrorist = true, criminal = true, anyone = true},
	criminal = {criminal = true, anyone = true},
}

function Party.GetPoints(counts)
	local points = 0
	for id, count in pairs(counts) do
		local activity = Party.Activities[id]
		points = points + count * (activity && activity.points || Party.ExtraPoints[id] || 0)
	end
	return math.max(points, 0)
end

function Party.GetVariety(counts)
	local variety = 0
	for id, count in pairs(counts) do
		if Party.Activities[id] && count > 0 then
			variety = variety + 1
		end
	end
	return variety
end

function Party.GetRankInfo(rank)
	return Party.Ranks[rank + 1]
end

function Party.MeetsRank(rank, counts, trials)
	local info = Party.GetRankInfo(rank)
	if Party.GetPoints(counts) < info.points || Party.GetVariety(counts) < info.variety then return false end
	return !info.trial || tobool(trials[info.trial])
end

function Party.GetRank(counts, trials)
	local rank = 0
	while Party.GetRankInfo(rank + 1) && Party.MeetsRank(rank + 1, counts, trials) do
		rank = rank + 1
	end
	return rank
end

function Party.RankHasPerk(rank, paused, perkId)
	local needed = Party.PerkRanks[perkId]
	if paused && needed >= Party.UPKEEP_FIRST_RANK then return false end
	return rank >= needed
end

function Party.GetTrialProgress(trialId, weekCounts, cleanRaids)
	if trialId == "hold" then
		return math.max(cleanRaids, weekCounts.bank_defence or 0)
	end
	local kinds = 0
	for id, count in pairs(weekCounts) do
		if Party.Activities[id] && count > 0 then
			kinds = kinds + 1
		end
	end
	if !weekCounts.bank_raid && !weekCounts.bank_defence then
		kinds = math.min(kinds, Party.Trials.proven.goal - 1)
	end
	return kinds
end

function Party.SameGang(a, b)
	local gang = a:GetGang()
	return gang != nil && gang == b:GetGang()
end

function Party.GangsAreRivals(a, b)
	local gangA, gangB = a:GetGangID(), b:GetGangID()
	return Gangs.Rivals.GangHasRivalIds(gangA, gangB) || Gangs.Rivals.GangHasRivalIds(gangB, gangA)
end

function Party.PerksSuspended(a, b)
	if tobool(a:isCP()) != tobool(b:isCP()) then return true end
	if a:OutOfRP() || b:OutOfRP() then return true end
	return Party.SameGang(a, b) || Party.GangsAreRivals(a, b)
end

