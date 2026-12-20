-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/skills/sh_challenges.lua
-- Do not have challenges with the same hook name, if being called at the same time.
-- This causes a race condition.
-- Use a timer if two different challenges are progressed at the same time
Cloud.Skills.Challenges = {
    ["30_turf_wins"] = {
        hook = "Turf.Won",
        name = "Win %s turf wars.",
        reward = 20,
        tiers = {
            [1] = 30,
            [2] = 60,
            [3] = 120,
            [4] = 240,
            [5] = 500,
        },
        goal = 30,
		category = "Gangs",
    },
    ["30_hits"] = {
        hook = "onHitCompleted",
        name = "Complete %s hits.",
        reward = 20,
        tiers = {
            [1] = 30,
            [2] = 60,
            [3] = 120,
            [4] = 240,
            [5] = 500,
        },
        goal = 30,
		category = "Criminal",
    },
    ["sell_5m_weed"] = {
        hook = "Cloud.DrugSold",
        name = "Sell %s worth of weed.",
        reward = 25,
        customCheck = function(ply, money, drugType) return drugType == "weed" || drugType == "weed_box" end,
        customProgress = function(ply, money, drugType) return money end,
        goalFormat = function(goal) return DarkRP.formatMoney(goal) end,
        tiers = {
            [1] = 5000000,
            [2] = 10000000,
            [3] = 25000000,
            [4] = 50000000,
            [5] = 100000000,
        },
		category = "Criminal",
        goal = 5000000
    },
    ["sell_5m_meth"] = {
        hook = "Cloud.DrugSold",
        name = "Sell %s worth of meth.",
        reward = 25,
        customCheck = function(ply, money, drugType) return drugType == "meth" end,
        customProgress = function(ply, money, drugType) return money end,
        goalFormat = function(goal) return DarkRP.formatMoney(goal) end,
        tiers = {
            [1] = 5000000,
            [2] = 10000000,
            [3] = 25000000,
            [4] = 50000000,
            [5] = 100000000,
        },
		category = "Criminal",
        goal = 5000000
    },
	["sell_cocaine"] = {
        hook = "Cloud.DrugSold",
        name = "Sell %s worth of cocaine.",
        reward = 25,
        customCheck = function(ply, money, drugType) return drugType == "cocaine" end,
        customProgress = function(ply, money, drugType) return money end,
        goalFormat = function(goal) return DarkRP.formatMoney(goal) end,
        tiers = {
            [1] = 5000000,
            [2] = 10000000,
            [3] = 25000000,
            [4] = 50000000,
            [5] = 100000000,
        },
		category = "Criminal",
        goal = 5000000
    },
    ["sell_2m_moonshine"] = {
        hook = "Cloud.DrugSold",
        name = "Sell %s worth of moonshine.",
        reward = 20,
        customCheck = function(ply, money, drugType) return drugType == "moonshine" end,
        customProgress = function(ply, money, drugType) return money end,
        goalFormat = function(goal) return DarkRP.formatMoney(goal) end,
        tiers = {
            [1] = 5000000,
            [2] = 10000000,
            [3] = 25000000,
            [4] = 50000000,
            [5] = 100000000,
        },
		category = "Criminal",
        goal = 2500000
    },
    ["sell_cigarettes"] = {
        hook = "Cloud.DrugSold",
        name = "Sell %s worth of cigarettes.",
        reward = 20,
        customCheck = function(ply, money, drugType) return drugType == "cigarettes" end,
        customProgress = function(ply, money, drugType) return money end,
        goalFormat = function(goal) return DarkRP.formatMoney(goal) end,
        tiers = {
            [1] = 5000000,
            [2] = 15000000,
            [3] = 30000000,
            [4] = 50000000,
        },
		category = "Criminal",
        goal = 5000000
    },
    ["sell_2m_gold"] = {
        hook = "Cloud.DrugSold",
        name = "Sell %s worth of gold.",
        reward = 30,
        customCheck = function(ply, money, drugType) return drugType == "gold" end,
        customProgress = function(ply, money, drugType) return money end,
        goalFormat = function(goal) return DarkRP.formatMoney(goal) end,
        tiers = {
            [1] = 5000000,
            [2] = 10000000,
            [3] = 25000000,
            [4] = 50000000,
            [5] = 100000000,
        },
		category = "Criminal",
        goal = 2500000
    },
    ["harvest_50_weed"] = {
        hook = "Cloud.DrugHarvested",
        name = "Harvest %s ounces of weed.",
        reward = 10,
        customCheck = function(ply, ent, drugType) return drugType == "weed" end,
        customProgress = function(ply, ent, drugType, amount) return amount or 1 end,
        tiers = {
            [1] = 50,
            [2] = 100,
            [3] = 250,
            [4] = 500,
            [5] = 1000
        },
		category = "Criminal",
        goal = 50
    },
    ["enter_lottery_50"] = {
        hook = "playerEnteredLottery",
        name = "Enter the lottery %s times.",
        reward = 5,
        tiers = {
            [1] = 50,
            [2] = 100,
            [3] = 250,
            [4] = 500,
            [5] = 1000
        },
		category = "Misc",
        goal = 50
    },
    ["start_lottery_100"] = {
        hook = "lotteryStarted",
        name = "Start a lottery %s times as Mayor.",
		customCheck = function(ply, amount) return ply:isMayor() end,
        reward = 10,
        tiers = {
            [1] = 100,
            [2] = 250,
            [3] = 750,
            [4] = 1500,
            [5] = 3000
        },
		category = "CP",
        goal = 100
    },
    ["win_lottery_30"] = {
        hook = "lotteryEnded",
        name = "Win the lottery %s times.",
        plyArgumentIndex = 2,
        customCheck = function(people, winner) return IsValid(winner) end,
        reward = 30,
        tiers = {
            [1] = 30,
            [2] = 60,
            [3] = 150,
            [4] = 300,
            [5] = 600
        },
		category = "Misc",
        goal = 30
    },
    ["survive_25_hits"] = {
        hook = "onHitFailedMayor",
        name = "Survive 25 hits as Mayor.",
        reward = 20,
        customCheck = function(ply, target, reason) return target:isMayor() end,
        plyArgumentIndex = 2,
		category = "CP",
        goal = 25
    },
    ["survive_50_hits"] = {
        hook = "onHitFailed",
        name = "Survive 50 hits.",
        reward = 15,
        plyArgumentIndex = 2,
		category = "Misc",
        goal = 50
    },
    ["win_20_events"] = {
        hook = "Cloud.EventEnded",
        name = "Win %s events.",
        customCheck = function(ply, event, prize) return event != "custom" end,
        reward = 30,
        tiers = {
            [1] = 20,
            [2] = 50,
            [3] = 100,
            [4] = 250,
            [5] = 500
        },
		category = "Misc",
        goal = 30
    },
    ["earn_1m_from_events"] = {
        hook = "Cloud.EventRewarded",
        name = "Earn %s from events.",
        customCheck = function(ply, event, prize) return event != "custom" end,
        customProgress = function(ply, event, prize) return prize end,
        goalFormat = function(goal) return DarkRP.formatMoney(goal) end,
        tiers = {
            [1] = 1000000,
            [2] = 2500000,
            [3] = 5000000,
            [4] = 10000000,
            [5] = 25000000
        },
		category = "Misc",
        reward = 15,
        goal = 1000000
    },
    ["100_robberies"] = {
        hook = "Robbery.Started",
        name = "Start %s robberies.",
        reward = 20,
        tiers = {
            [1] = 100,
            [2] = 250,
            [3] = 500,
            [4] = 1000,
            [5] = 2500 
        },
		category = "Criminal",
        goal = 100
    },
    ["stop_50_robberies"] = {
        hook = "Robbery.Failed",
        name = "Stop %s robberies as CP.",
        reward = 25,
        tiers = {
            [1] = 50,
            [2] = 100,
            [3] = 250,
            [4] = 500,
            [5] = 1000 
        },
		category = "CP",
        goal = 50
    },
    ["200_deliveries"] = {
        hook = "Delivery.Ended",
        name = "Complete %s deliveries.",
        customCheck = function(ply, success) return success end,
        reward = 15,
        tiers = {
            [1] = 200,
            [2] = 500,
            [3] = 1000,
            [4] = 2500,
            [5] = 5000 
        },
		category = "Criminal",
        goal = 200
    },
    ["arrest_100_players"] = {
        hook = "playerArrested",
        name = "Arrest %s wanted players.",
        reward = 25,
        customCheck = function(criminal, time, cp) return criminal:isWanted() end,
        plyArgumentIndex = 3,
		category = "CP",
        tiers = {
            [1] = 100,
            [2] = 250,
            [3] = 500,
            [4] = 1000,
            [5] = 2500
        },
        goal = 100
    },
    ["buy_350_printers"] = {
        hook = "playerBoughtCustomEntity",
        name = "Buy a printer %s times.",
        reward = 40,
        customCheck = function(ply, tbl, ent, price) return ent.IsPrinter || ent.IsPrinterPlugin end,
        tiers = {
            [1] = 350,
            [2] = 1000,
            [3] = 2500,
            [4] = 5000,
            [5] = 10000
        },
		category = "Misc",
        goal = 350
    },
    ["buy_150_weedpots"] = {
        hook = "playerBoughtCustomEntity",
        name = "Buy a weed pot %s times.",
        reward = 10,
        customCheck = function(ply, tbl, ent, price) return ent.IsWeedPot end,
        tiers = {
            [1] = 150,
            [2] = 750,
            [3] = 1500,
            [4] = 3000,
            [5] = 6000
        },
		category = "Criminal",
        goal = 150
    },
    ["confiscate_1m_weed"] = {
        hook = "Cloud.CPConfiscated",
        name = "Confiscate %s worth of drugs as CP.",
        reward = 30,
        customCheck = function(ply, criminal, drugType, reward) return drugType == "drug" end,
        customProgress = function(ply, criminal, drugType, reward) return reward end,
        goalFormat = function(goal) return DarkRP.formatMoney(goal) end,
        tiers = {
            [1] = 1000000,
            [2] = 2500000,
            [3] = 5000000,
            [4] = 10000000,
            [5] = 25000000
        },
		category = "CP",
        goal = 1000000
    },
    ["confiscate_1m_gold"] = {
        hook = "Cloud.CPConfiscated",
        name = "Confiscate %s worth of gold as CP.",
        reward = 20,
        customCheck = function(ply, criminal, drugType, reward) return drugType == "gold" end,
        customProgress = function(ply, criminal, drugType, reward) return reward end,
        goalFormat = function(goal) return DarkRP.formatMoney(goal) end,
        tiers = {
            [1] = 1000000,
            [2] = 2500000,
            [3] = 5000000,
            [4] = 10000000,
            [5] = 25000000
        },
		category = "CP",
        goal = 1500000
    },
    ["return_locker"] = {
        hook = "CP.ReturnedLocker",
        name = "Return the locker %s times.",
        reward = 25,
		category = "CP",
        tiers = {
            [1] = 50,
            [2] = 100,
            [3] = 250,
            [4] = 500
        }
    },
    ["seize_100_ents"] = {
        hook = "DarkRP.EntitySeized",
        name = "Stun stick 100 illegal entites as CP.",
        reward = 20,
        customCheck = function(ply, ent) return ply != ent:CPPIGetOwner() end,
        customProgress = function(ply, ent) 
			local count = 1
			if ent.IsPrinter then
				for k, v in pairs(DarkRP.PrinterPlugins) do
					if ent.dt[k] then
						count = count + 1
					end
				end
			end
			return count 
		end,
		category = "CP",
        goal = 100
    }
}

if Cloud.QAMode || Cloud.DevMode then
    Cloud.Skills.Challenges["die_5"] = {
        hook = "PlayerDeath",
        name = "Die with tiers. [qa test challenge]",
        reward = 200,
        tiers = {
            [1] = 2,
            [2] = 4,
            [3] = 6
        },
        goal = 2,
		category = "QA"
    }
    Cloud.Skills.Challenges["die_10"] = {
        hook = "PlayerDeath",
        name = "Die 10 times no tiers. [qa test challenge]",
        reward = 200,
		category = "QA",
        goal = 10
    }
end

Cloud.Skills.ChallengeCategories = {}
function Cloud.Skills.RegisterChallenge(id, v)
	if !Cloud.Skills.Challenges[id] then
		Cloud.Skills.Challenges[id] = v
	end
	print("Registering challenge: ", id)
	Cloud.Skills.ChallengeCategories[v.category] = true
	if SERVER then
		hook.Add(v.hook, "Skills." .. id, function(...)
			local args = {...}
			local ply = args[v.plyArgumentIndex or 1]
			if v.customCheck and !v.customCheck(...) then return end
			local currentProgress, tier = Cloud.Skills.GetChallengeProgress(ply, id)
			local challenge = Cloud.Skills.Challenges[id]
			if !challenge then
				print("no challenge " .. id)
			end
			local goal = challenge.goal
			if (challenge.tiers) then
				local isMaxTier = tier >= #challenge.tiers
				goal = challenge.tiers[isMaxTier && tier || tier + 1]
				if isMaxTier && currentProgress >= goal then
					return
				end
			else
				if currentProgress >= goal then 
					return 
				end
			end
			local progressMade = (v.customProgress and v.customProgress(...)) or 1
			Cloud.Skills.Progress(ply, id, currentProgress + progressMade, challenge, progressMade, currentProgress, goal, tier)
		end)
	end
end
for id, v in pairs(Cloud.Skills.Challenges) do
	Cloud.Skills.RegisterChallenge(id, v)
	Cloud.Skills.ChallengeCategories[v.category] = true
end
