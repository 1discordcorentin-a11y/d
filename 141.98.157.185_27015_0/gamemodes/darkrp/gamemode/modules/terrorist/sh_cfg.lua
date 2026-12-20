-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/terrorist/sh_cfg.lua
Terrorist = Terrorist || {}

Terrorist.MaxTalent = 4
Terrorist.MissionCooldown = 200
-- When true, starting a mission skips the 20 players + 3 CPs online check.
Terrorist.MissionSkipOnlineRequirements = true

function Terrorist.CalculateTalentValue(talents)
	local total = 0
	for id, v in pairs(talents) do
		total = total + Terrorist.Talents[id].value
	end
	return total
end

DarkRP.AddNotifyType("Terrorist", Color(20, 20, 20))
Prices.Register("locker", 6500, 40000, 50, 6500)

hook.Add("DarkRPFinishedLoading", "Terrorist.Trees", function()
	Terrorist.JobLevels = {
		[TEAM_TERRORIST] = {id="terrorist", name="Terrorist", tree={
			[1] = {name="Armor", id="armor", hook="PlayerLoadout", func=JobLevels.Armor(25), desc="25 armor boost."},
			[2] = {name="Salary", id="salary", salary=200},
			[3] = {name="HK45", id="hk45", swep="m9k_hk45"},
			[4] = {name="Cracker", id="t_cracker", swep="3d2dcracker_weapon"},
			[5] = {name="BO2 M1616", id="armor2", swep="mac_bo2_m1216"},
			[6] = {name="Restraints", id="restraints", swep="weapon_cuff_rope", model="models/props_lab/huladoll.mdl"},
			[7] = {name="Lockpick", id="t_lockpick", swep="pro_lockpick_update"},
			[8] = {name="AKM", id="akm", swep="m9k_ak74"},
			[9] = {name="Salary", id="salary2", salary=300},
			[10] = {name="Armor", id="armor3", hook="PlayerLoadout", func=JobLevels.Armor(25), desc="25 armor boost."},
			[11] = {name="Salary", id="salary3", salary=400},
			[12] = {name="Gun Dealer", id="gun_dealer", job="tgun_dealer"},
			},
		}
	}
	for k, v in pairs(Terrorist.JobLevels) do
		JobLevels.Register(k, v.id, v.tree, v.name, "Terrorist")
	end
	JobLevels.AddJob(TEAM_TERRORISTL, "terrorist")

	JobLevels.RegisterGadgets("terrorist", {
		{name="Signal Jammer", id="gadget_jammer", swep="weapon_signal_jammer"},
		{name="Flashbang", id="gadget_flashbang", swep="weapon_flashbang"},
		{name="Smoke", id="gadget_smoke", swep="weapon_smoke"},
		{name="Decoy", id="gadget_decoy", swep="weapon_decoy_grenade"},
	})
end)

local url = "https://cloud-gaming.co.uk/darkrp/talents/"
Terrorist.Talents = {
	["locker_speed"] = {
		title = "Locker Speed",
        desc = "Increases sprint speed with locker.",
        icon = url .. "speed" .. ".png",
        hook = "Terrorist.LockerCarrySpeed",
        hookFunc = function(ply, ent, num) 
			return num
        end,
		shouldReturn = true,
		baseNum = 150,
        tiers = {
            [1] = 185,
            [2] = 210,
            [3] = 240
        },
		value = 1,
        realm = SERVER,
		progress = {
			hook = "Terrorist.CaptureLocker",
			name = "Capture the locker",
			tiers = {
				[1] = 15,
				[2] = 45,
				[3] = 100
			},
		}
	},
	["locker_drops"] = {
		title = "Locker Drops",
        desc = "Better locker drops.",
        icon = url .. "Drops" .. ".png",
        hook = "Terrorist.LockerLootOdds",
        hookFunc = function(ply, ent, num) 
			return num
        end,
		shouldReturn = true,
		increment = 15,
        tiers = {
            [1] = 30,
            [2] = 45,
            [3] = 60
        },
        realm = SERVER,
		value = 1,
		progress = {
			hook = "DarkRP.IllegalItemObtained",
			customCheck = function(ply, from_locker, class) return from_locker end,
			name = "Obtain locker loot",
			tiers = {
				[1] = 50,
				[2] = 150,
				[3] = 300
			},
		}
	},
	["locker_camper"] = {
		title = "Locker Camper",
        desc = "Better locker money rewards.",
        icon = url .. "Camp" .. ".png",
        hook = "Terrorist.LockerMoneyBonus",
        hookFunc = function(ply, amount, num) 
			return math.floor(amount * num)
        end,
		shouldReturn = true,
		increment = 10,
        tiers = {
            [1] = 0.1,
            [2] = 0.2,
            [3] = 0.3
        },
        realm = SERVER,
		value = 1,
		progress = {
			hook = "Terrorist.LockerMoneyReceived",
			customProgress = function(ply, amount) return amount end,
			goalFormat = function(goal) return DarkRP.formatMoney(goal) end,
			name = "Obtain locker money.",
			tiers = {
				[1] = 3000000,
				[2] = 10000000,
				[3] = 20000000
			},
		}
	},
	["under_radar"] = {
		title = "Incognito",
        desc = "Chance that server wants don't work.",
        icon = url .. "Incognito1" .. ".png",
        hook = "CP.BlockWant",
        hookFunc = function(ply, num) 
			return math.random(1, num) == 1
        end,
		shouldReturn = true,
		increment = 25,
        tiers = {
            [1] = 4,
            [2] = 3,
            [3] = 2
        },
        realm = SERVER,
		value = 1,
		progress = {
			hook = "CP.UnWantedAfterTime",
			name = "Lose wanted status.",
			tiers = {
				[1] = 50,
				[2] = 150,
				[3] = 300
			},
		}
	},
	["locker_courier"] = {
		title = "Locker Courier",
        desc = "Gain health when carrying the locker",
        icon = url .. "courier" .. ".png",
        hook = "Terrorist.LockerStolen",
        hookFunc = function(ply, ent, num) 
			ply:SetHealth(num)
        end,
		baseNum = 100,
        tiers = {
            [1] = 110,
            [2] = 125,
            [3] = 150
        },
        realm = SERVER,
		value = 1,
		progress = {
			hook = "PostEntityTakeDamage",
			customCheck = function(targ, dmg, took)
				if took && targ && targ:IsPlayer() && dmg:GetAttacker() && dmg:GetAttacker():IsPlayer() && dmg:GetAttacker():isCP() && targ:GetNetVar("carrying") && targ:GetNetVar("carrying").IsLocker then return true end
			end,
			customProgress = function(targ, dmg) return math.floor(dmg:GetDamage()) end,
			name = "Take damage while carrying locker.",
			tiers = {
				[1] = 2000,
				[2] = 6000,
				[3] = 16000
			},
		}
	},
	["mayor_stealer"] = {
		title = "Kidnap Speed",
        desc = "Faster kidnapping",
        icon = url .. "Hostage" .. ".png",
        hook = "HandcuffTime",
        hookFunc = function(ply, num) 
			return num
        end,
		shouldReturn = true,
		baseNum = 1.4,
        tiers = {
            [1] = 1.2,
            [2] = 1,
            [3] = 0.8
        },
        realm = SERVER,
		value = 1,
		progress = {
			hook = "CP.MayorKidnapped",
			name = "Kidnap the mayor.",
			tiers = {
				[1] = 20,
				[2] = 60,
				[3] = 120
			},
		}
	},
	["hacker"] = {
		title = "Elite Hacker",
        desc = "Decreases time it takes to hack the PD.",
        icon = url .. "speed" .. ".png",
        hook = "Terrorist.HackSpeed",
        hookFunc = function(ply, ent, num) 
			return num
        end,
		shouldReturn = true,
		baseNum = 10,
        tiers = {
            [1] = 9,
            [2] = 8,
            [3] = 7 
        },
		value = 1,
        realm = SERVER,
		progress = {
			hook = "Mayor.Hacked",
			name = "Hack the PD.",
			tiers = {
				[1] = 25,
				[2] = 75,
				[3] = 150
			},
		}
	},
	["lottery"] = {
		title = "Osama Bin Stealin",
        desc = "Adds more to your cut of the lotteries.",
        icon = url .. "speed" .. ".png",
        hook = "lotteryCut",
        hookFunc = function(ply, num) 
			return num
        end,
		shouldReturn = true,
		format = function(num)
			return num * 100
		end,
		baseNum = 0.05,
        tiers = {
            [1] = 0.06,
            [2] = 0.08,
            [3] = 0.1 
        },
		value = 1,
        realm = SERVER,
		progress = {
			hook = "lotteryStarted",
			name = "Run a lottery as terrorist.",
			customCheck = function(ply) return ply:isTerrorist() end,
			tiers = {
				[1] = 25,
				[2] = 75,
				[3] = 150
			},
		}
	},
	["true_leader"] = {
		title = "True Leader",
        desc = "Less cool down between missions.",
        icon = url .. "speed" .. ".png",
        hook = "Terrorist.MissionCooldown",
        hookFunc = function(ply, num) 
			return num
        end,
		shouldReturn = true,
		baseNum = 300,
        tiers = {
            [1] = 275,
            [2] = 225,
            [3] = 175 
        },
		value = 1,
        realm = SERVER,
		progress = {
			hook = "Terrorist.MissionStarted",
			name = "Initiate a mission.",
			tiers = {
				[1] = 25,
				[2] = 75,
				[3] = 150
			},
		}
	},
}

if Cloud.QAMode || Cloud.DevMode then
	Terrorist.Talents["test"] = {
		title = "Test QA",
        desc = "Increases sprint speed fucking loads",
        icon = url .. "406" .. ".png",
        hook = "PlayerLoadout",
        hookFunc = function(ply, num) 
            ply:SetRunSpeed(num) 
        end,
		baseNum = 270,
        tiers = {
            [1] = 300,
            [2] = 400,
            [3] = 500
        },
        realm = SERVER,
		value = 1,
		activateOnBuy = true,
		progress = {
			hook = "PlayerDeath",
			name = "Die with tiers. [qa test challenge]",
			tiers = {
				[1] = 2,
				[2] = 5,
				[3] = 10
			},
		}
	}
end

local function AddHook(hookName, funcs)
	hook.Add(hookName, "Terrorist.Talent." .. hookName, function(...)
		for k, info in ipairs(funcs) do
			local args = {...}
			if info.customCheck then
				table.insert(args, #args + 1, info.skill_id)
				if info.shouldReturn then 
					return info.hookFunc(unpack(args)) 
				else
					info.hookFunc(unpack(args))
				end
			else
				local ply = args[info.plyArgumentIndex or 1]
				if !ply:isTerrorist() then return end
				local tier = Terrorist.HasTalent(info.skill_id, ply)
				if tier then
					if ply:InEvent() then return end
					table.insert(args, #args + 1, info.tiers[tier])
					if info.shouldReturn then 
						local res = info.hookFunc(unpack(args))
						if res then return res end
					else
						info.hookFunc(unpack(args))
					end
				end
			end
		end
	end)
end

local SHARED = true
for k, v in pairs(Terrorist.Talents) do
    local hooks = {
        [SERVER] = {},
        [CLIENT] = {},
        [SHARED] = {}
    }

    for skill_id, v in pairs(Terrorist.Talents) do
        if v.hook then
            if !hooks[v.realm][v.hook] then
                hooks[v.realm][v.hook] = {}
            end
			v.skill_id = skill_id
            table.insert(hooks[v.realm][v.hook], v)
        end
    end

    for isCorrectRealm, hookz in pairs(hooks) do
        if isCorrectRealm then
            for hookName, funcs in pairs(hookz) do
                AddHook(hookName, funcs)
            end
        end
    end
end

Cloud.Questions.Register("join_mission", "Mission", "Join %s mission?", 1, true, 45)

Terrorist.TurfLocations = {
    ["farm"] = true,
	["meth buyer"] = true,
    ["residential"] = true,
	["hoboville"] = true
}

Terrorist.Missions = {}
local colors = {
	["Terrorist"] = Color(10, 10, 10),
	["CP"] = Color(0, 0, 200)
}
timer.Simple(1, function()
	Terrorist.Missions[1] = {name="Plant Bomb", desc="Plant the bomb in the given location. CPs will be notified. To complete the mission the bomb carrier must plant the bomb and let it explode.", supplies=1, notify_cp=true, required=2, difficulty=2, start=Terrorist.BombMission, cooldown=450}
	Terrorist.Missions[2] = {name="Vandalism", desc="Vandalise the given location. CPs will be notified. To complete the mission atleast 65% of you must finish your graffiti cans.", notify_cp=true, required=2, difficulty=1, reward_each=10000, start=Terrorist.VandalismMission, cooldown=300}
	Terrorist.Missions[3] = {name="Hack PD", desc="Raid the PD and hack into the mainframe. Gives you access to lotteries and the lawboards. To complete the mission one of you must hack PD in the time given.", check=function() 
		if CP.MayorHacked then
			return false, "The PD is already hacked." 
		end
		if CP.MayorNextHack && CP.MayorNextHack > CurTime() then
			return false, "You must wait " .. Cloud.TimeLeftString(CP.MayorNextHack - CurTime()) .. " before the PD becomes hackable again."
		end
		return true
	end, supplies=1, difficulty=3, reward_each=15000, required=1, start=Terrorist.HackMission, cooldown=300}
	Terrorist.Missions[4] = {name="Turf", desc="Turf war against the CPs. To complete the mission you must win the turf war.", supplies=2, difficulty=3, required=3, check=Terrorist.CanTurf, start=Terrorist.TurfMission, cooldown=1500}
	Terrorist.Missions[5] = {name="Kidnap Mayor", desc="Kidnap the mayor. To complete the mission you must kidnap and hold the mayor for 1 minute.", difficulty=3, required=1, check=function() return #team.GetPlayers(TEAM_MAYOR) >= 1, "No mayor online." end, start=Terrorist.KidnapMayorMission, cooldown=450}
	Turfs.Register("terrorist", function(ply) return ply:isCP() && "CP" || ply:isTerrorist() && "Terrorist" end, function(t) return colors[t] || color_black end, SERVER && Terrorist.StartTurf, SERVER && Terrorist.EndTurf, 2, Color(20, 20, 20, 200), nil, nil, nil, "Terrorist VS CP Turf")
end)

nw.Register "mission"
	:Write(net.WriteUInt, 3)
	:Read(net.ReadUInt, 3)
    :SetLocalPlayer()

nw.Register "missionStage"
	:Write(net.WriteUInt, 2)
	:Read(net.ReadUInt, 2)
    :SetLocalPlayer()
