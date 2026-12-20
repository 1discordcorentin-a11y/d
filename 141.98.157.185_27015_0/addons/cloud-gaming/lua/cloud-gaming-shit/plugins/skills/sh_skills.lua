-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/skills/sh_skills.lua
local url = "https://cloud-gaming.co.uk/darkrp/skills/"
local SHARED = true

if CLIENT then
    function SkillFunc.CreateDrugBonusFunc() end
end

Cloud.Skills.All = {
    ["sprint_speed"] = {
        title = "Sprint Speed",
        desc = "Increases sprint speed.",
        price = 60,
        icon = url .. "406" .. ".png",
        category = "misc",
        hook = "DarkRP.SpeedsReset",
        hookFunc = function(ply, num) 
            if !ply:isArrested() then 
                ply:SetRunSpeed(num) 
            end 
        end,
        baseNum = 280,
        activateOnBuy = true,
        tiers = {
            [1] = 294,
            [2] = 301,
            [3] = 308
        },
        realm = SERVER
    },
    ["mutant_armor"] = {
        title = "Mutant Armor",
        desc = "Spawn with 100 armor when underground mutant.",
        price = 20,
        icon = url .. "515" .. ".png",
        category = "criminal",
        hook = "PlayerLoadout",
        hookFunc = function(ply) if ply:Team() == TEAM_MUTANT then timer.Simple(0.25, function() ply:SetArmor(100) end) end end,
        realm = SERVER
    },
    ["vampire"] = {
        title = "Vampire",
        desc = "Gain 15 health points for every kill.",
        price = 80,
        icon = url .. "105" .. ".png",
        category = "criminal",
        hook = "PlayerDeath",
        plyArgumentIndex = 3,
        hookFunc = function(x, y, ply) ply:SetHealth(math.max(ply:Health(), math.Clamp(ply:Health() + 15, 15, 100))) end,
        realm = SERVER
    },
    ["mega_plant"] = {
        title = "Mega Plant",
        desc = "Add a chance to get an extra ounce per harvest.",
        price = 60,
        icon = url .. "404" .. ".png",
        category = "drugs",
        hook = "Cloud.DrugHarvested",
        hookFunc = function(ply, ent, drug, amount, tier) 
			if drug == "weed" and math.random(1, tier) == 1 && Cloud.Weed.CanPickUp(ply, 1) then 
				local bag = ent.LastWeedBag
				if IsValid(bag) then
					bag:SetAmount(bag:GetAmount() + 1)
				else
					ent:CreateWeedBag(1)
				end
			end
		end,
        increment = 25,
        tiers = {
            [1] = 4,
            [2] = 3,
            [3] = 2,
            [4] = 1 
        },
        realm = SERVER
    },
    ["weed_weight"] = {
        title = "Weed Weight",
        desc = "Increases weed weight, meaning you gain a 10% bonus on each sale.",
        price = 100,
        icon = url .. "511" .. ".png",
        category = "drugs",
        hook = "Cloud.DrugSold",
        hookFunc = SkillFunc.CreateDrugBonusFunc("weed", 0.1),
        realm = SERVER
    },
    ["moonshine_bonus"] = {
        title = "Moonshine Bonus",
        desc = "Increases moonshine sales by 15%.",
        price = 80,
        icon = url .. "402" .. ".png",
        category = "drugs",
        hook = "Cloud.DrugSold",
        hookFunc = SkillFunc.CreateDrugBonusFunc("moonshine", 0.15),
        realm = SERVER
    },
    ["premium_blend"] = {
        title = "Premium Blend",
        desc = "Produced cigarette packs sell for 15% more.",
        price = 80,
        icon = url .. "402" .. ".png",
        category = "drugs",
        hook = "Cloud.DrugSold",
        hookFunc = SkillFunc.CreateDrugBonusFunc("cigarettes", 0.15),
        realm = SERVER
    },
    ["meth_pure"] = {
        title = "Meth Purity",
        desc = "Increases meth purity, meaning you gain a 10% bonus on each sale.",
        price = 80,
        icon = url .. "401" .. ".png",
        category = "drugs",
        hook = "Cloud.DrugSold",
        hookFunc = SkillFunc.CreateDrugBonusFunc("meth", 0.1),
        realm = SERVER
    },
    ["gold_bonus"] = {
        title = "Gold Bonus",
        desc = "Increases gold sale price by 15%.",
        price = 60,
        icon = url .. "511" .. ".png",
        category = "criminal",
        hook = "Cloud.DrugSold",
        hookFunc = SkillFunc.CreateDrugBonusFunc("gold", 0.15),
        realm = SERVER
    },
    ["delivery_bonus"] = {
        title = "Delivery Bonus",
        desc = "Increases delivery earnings.",
        price = 30,
        icon = url .. "203" .. ".png",
        category = "criminal",
        hook = "Delivery.Ended",
        hookFunc = function(ply, success, reward, num) if success then SkillFunc.Bonus(ply, reward, num) end end,
        increment = 10,
        tiers = {
            [1] = 0.1,
            [2] = 0.2,
            [3] = 0.3,
            [4] = 0.4, 
            [5] = 0.5, 
        },
        realm = SERVER
    },
    ["confiscate_bonus"] = {
        title = "Confiscation Bonus",
        desc = "Gives a bonus when confiscating drugs, gold, etc.",
        price = 50,
        icon = url .. "203" .. ".png",
        category = "cp",
        hook = "Cloud.CPConfiscated",
        hookFunc = SkillFunc.ConfiscateBonus,
        increment = 10,
        tiers = {
            [1] = 0.1,
            [2] = 0.2,
            [3] = 0.3,
        },
        realm = SERVER
    },
    ["locker_return_speed"] = {
        title = "Locker Return Speed",
        desc = "Makes returning the locker much faster.",
        price = 40,
        icon = url .. "209" .. ".png",
        category = "cp",
        hook = "CP.LockerReturnSpeed",
        hookFunc = function(ply, num) return num end,
		shouldReturn = true,
		baseNum = 10,
        tiers = {
            [1] = 9,
            [2] = 8,
            [3] = 7,
            [4] = 6,
        },
        realm = SERVER
    },
    ["delivery_speed"] = {
        title = "Delivery Speed",
        desc = "Increases sprint speed during deliveries.",
        price = 20,
        icon = url .. "406" .. ".png",
        category = "criminal",
        hook = "Delivery.Started",
        hookFunc = function(ply, num) ply:SetRunSpeed(num) end,
        baseNum = 280,
        tiers = {
            [1] = 308,
            [2] = 336,
            [3] = 364
        },
        realm = SERVER
    },
    ["gun_license"] = {
        title = "Permanent License",
        desc = "Always spawn with a gun license.",
        price = 25,
        icon = url .. "505" .. ".png",
        category = "misc",
        hook = "PlayerLoadout",
        hookFunc = function(ply) if !ply:getDarkRPVar("HasGunlicense") then ply:setDarkRPVar("HasGunlicense", true) end end,
        realm = SERVER
    },
    ["fall_damage"] = {
        title = "No Fall Damage",
        desc = "You will no longer take fall damage.",
        price = 55,
        icon = url .. "604" .. ".png",
        category = "misc",
        hook = "GetFallDamage",
        shouldReturn = true,
        hookFunc = function(ply) return 0 end,
        realm = SERVER
    },
    ["wanted_markers"] = {
        title = "Wanted ESP",
        desc = "Wanted players will be marked through walls.",
        price = 85,
        icon = url .. "5101" .. ".png",
        category = "cp"
    },
    ["bounty_hunter_distance"] = {
        title = "Bounty Hunter Distance",
        desc = "See how far a bounty hunter is from you when you are being hunted.",
        price = 65,
        icon = url .. "5101" .. ".png",
        category = "criminal",
        hook = "CP.NewBountyHunter",
        hookFunc = SkillFunc.BountyMarker,
        realm = CLIENT
    },
    ["drug_harvet"] = {
        title = "Drug Harvest",
        desc = "You will be notified of an area where a drug was just harvested.",
        price = 50,
        icon = url .. "612" .. ".png",
        category = "cp",
        hook = "Cloud.DrugHarvested",
        hookFunc = SkillFunc.DrugHarvested,
        customCheck = true,
        realm = SERVER
    },
    ["arrest_money"] = {
        title = "Rich Arrests",
        desc = "Earn %s when arresting players wanted by crimes (automatic wants).",
        price = 30,
        icon = url .. "511" .. ".png",
        category = "cp",
        tiers = {
            [1] = 10000,
            [2] = 12500,
            [3] = 25000,
        },
        realm = SERVER
    },
    ["door_ram_cooldown"] = {
        title = "Battering Ram",
        desc = "Battering ram cooldown is halfed.",
        price = 20,
        icon = url .. "514" .. ".png",
        category = "cp",
        hook = "DarkRP.PreDoorRam",
        hookFunc = function(ply) return 2.5 end,
        shouldReturn = true,
        realm = SHARED
    },
    ["weapon_check_time"] = {
        title = "Weapon Checker",
        desc = "Time it takes to check peoples weapons is halfed.",
        price = 10,
        icon = url .. "607" .. ".png",
        category = "cp",
        hook = "DarkRP.PreWeaponCheck",
        hookFunc = function(ply) return 2.5, 5 end,
        shouldReturn = true,
        realm = SHARED
    },
    ["arrest_range"] = {
        title = "Arrest Baton",
        desc = "Arrest baton range is increased by 10%.",
        price = 75,
        icon = url .. "508" .. ".png",
        category = "cp",
        hook = "DarkRP.PreArrestBaton",
        hookFunc = function(ply) return 1.1 end,
        shouldReturn = true,
        realm = SERVER
    },
    ["hit_distance"] = {
        title = "Hit Distance",
        desc = "See how far away your target is.",
        price = 75,
        icon = url .. "5101" .. ".png",
        category = "criminal",
        hook = "onHitAccepted",
        hookFunc = SkillFunc.HitDistance,
        realm = CLIENT
    },
    ["moonshine_speed"] = {
        title = "Brew Speed",
        desc = "Increases speed of moonshine brewers by 15%.",
        price = 75,
        icon = url .. "607" .. ".png",
        category = "drugs",
        hook = "Cloud.MoonshineTime",
        hookFunc = function() return 204 end,
        shouldReturn = true,
        realm = SHARED
    },
    ["cig_box_size"] = {
        title = "Bigger Boxes",
        desc = "Max cigarette packs in export box 80/96/128.",
        price = 75,
        icon = url .. "203" .. ".png",
        category = "drugs",
        hook = "Cloud.CigaretteBoxSize",
        hookFunc = function(ply, size) return size end,
        shouldReturn = true,
        tierFormat = function(v) return v .. " packs" end,
        tiers = {
            [1] = 80,
            [2] = 96,
            [3] = 128
        },
        realm = SERVER
    },
    ["cig_carry"] = {
        title = "Expanded Storage",
        desc = "Max cigarette packs held 320/384/512.",
        price = 75,
        icon = url .. "511" .. ".png",
        category = "drugs",
        hook = "Cloud.CigaretteCarry",
        hookFunc = function(ply, size) return size end,
        shouldReturn = true,
        tierFormat = function(v) return v .. " packs" end,
        tiers = {
            [1] = 320,
            [2] = 384,
            [3] = 512
        },
        realm = SERVER
    },
    ["cig_speed"] = {
        title = "Overclock",
        desc = "The AUTO-CIG 2000 produces cigarette packs faster.",
        price = 75,
        icon = url .. "607" .. ".png",
        category = "drugs",
        hook = "Cloud.CigaretteSpeed",
        hookFunc = function(ply, pct) return 1 + pct / 100 end,
        shouldReturn = true,
        tiers = {
            [1] = 2,
            [2] = 4,
            [3] = 8,
            [4] = 12
        },
        realm = SERVER
    },
    ["less_arrest_time"] = {
        title = "Jail Time",
        desc = "Jail time reduced by 50%.",
        price = 50,
        icon = url .. "313" .. ".png",
        category = "criminal",
        hook = "DarkRP.ArrestTime",
        hookFunc = function(ply) return 60 end,
        shouldReturn = true,
        realm = SERVER 
    },
    ["lotteries"] = {
        title = "Lottery Limit",
        desc = "As mayor you will be able to run high roller lotteries, amounting to a bigger cut.",
        price = 30,
        icon = url .. "211" .. ".png",
        category = "cp",
        hook = "DarkRP.LotteryLimit",
        hookFunc = function(ply, num) return num end,
        baseNum = 5000,
        tiers = {
            [1] = 10000,
            [2] = 25000,
            [3] = 50000,
            [4] = 75000, 
            [5] = 100000, 
        },
        shouldReturn = true,
        realm = SERVER 
    },
    ["entity_discount"] = {
        title = "Entities Discount",
        desc = "Discounts all entites on the F4 menu.",
        price = 40,
        icon = url .. "211" .. ".png",
        category = "misc",
        hook = "DarkRP.PriceDiscount",
        hookFunc = function(ply, entity, entType, num) if entType == "entity" then return num end end,
        increment = 10,
        tiers = {
            [1] = 0.15,
            [2] = 0.25,
            [3] = 0.35,
            [4] = 0.45, 
            [5] = 0.55, 
        },
        shouldReturn = true,
        realm = SHARED
    },
    ["weapon_discount"] = {
        title = "Weapons Discount",
        desc = "Discounts all weapons on the F4 menu.",
        price = 75,
        icon = url .. "211" .. ".png",
        category = "misc",
        hook = "DarkRP.PriceDiscount",
        hookFunc = function(ply, entity, entType, num) if entType == "weapon" then return num end end,
        shouldReturn = true,
        increment = 5,
        tiers = {
            [1] = 0.1,
            [2] = 0.15,
            [3] = 0.2,
            [4] = 0.25, 
        },
        realm = SHARED 
    },
    ["skills_discount"] = {
        title = "Skills Discount",
        desc = "All skills are discounted by 20%.",
        price = 110,
        icon = url .. "311" .. ".png",
        category = "misc",
        hook = "Skills.PriceDiscount",
        hookFunc = function(ply, skill_id) return 0.20 end,
        shouldReturn = true,
        realm = SHARED 
    },
    ["keypad_crack_faster"] = {
        title = "Keypad Crack Time",
        desc = "Reduces key pad crack time.",
        price = 50,
        icon = url .. "607" .. ".png",
        category = "criminal",
        hook = "Cloud.KeypadCrackTime",
        hookFunc = function(ply, num) return num end,
        baseNum = 6,
        tiers = {
            [1] = 5,
            [2] = 4,
            [3] = 3,
        },
        shouldReturn = true,
        realm = SHARED 
    },
    ["sell_weed_faster"] = {
        title = "Speedy Ganja",
        desc = "Reduces time it takes to sell weed.",
        price = 50,
        icon = url .. "111" .. ".png",
        category = "drugs",
        hook = "Weed.TimeModify",
        hookFunc = function(ply, num) return num end,
        baseNum = 1,
        tiers = {
            [1] = 0.75,
            [2] = 0.5,
            [3] = 0.25,
        },
        shouldReturn = true,
        realm = SERVER 
    },
    ["silent_lockpick"] = {
        title = "Silent Lockpick",
        desc = "Your lockpick will make no noise.",
        price = 35,
        icon = url .. "403" .. ".png",
        category = "criminal",
        hook = "Lockpick.BlockSound",
        hookFunc = function() return true end,
        shouldReturn = true,
        realm = SERVER
    },
    ["hit_damage"] = {
        title = "Hit Damage 25%",
        desc = "25% damage increase on your hit target.",
        price = 50,
        icon = url .. "400" .. ".png",
        category = "criminal",
        hook = "EntityTakeDamage",
        hookFunc = SkillFunc.HitDamage,
        customCheck = true,
        realm = SERVER
    },
    ["print_more"] = {
        title = "Print More",
        desc = "Your printers will print 10% more money.",
        price = 100,
        icon = url .. "203" .. ".png",
        category = "criminal",
        hook = "DarkRP.PrinterMultipliers",
        hookFunc = SkillFunc.PrintMore,
        shouldReturn = false,
        customCheck = true,
        realm = SERVER
    },
    ["printr_upgrade"] = {
        title = "Printer Auto-Upgrade",
        desc = "Your printers will spawn with a CPU.",
        price = 50,
        icon = url .. "514" .. ".png",
        category = "criminal",
        hook = "playerBoughtCustomEntity",
        hookFunc = function(ply, tbl, ent, price) 
			if ent.IsPrinter then 
				ent:SetCPU(true) 
				ent:AdjustTimer() 
			end 
		end,
        realm = SERVER
    },
    ["silent_keypad_crack"] = {
        title = "Silent Keypad Cracker",
        desc = "Your keypad cracker will become silent.",
        price = 50,
        icon = url .. "403" .. ".png",
        category = "criminal",
        hook = "Cloud.BeginCrackKeypad",
        shouldReturn = true,
        hookFunc = function(ply, device) if device == "cg_keypad_cracker" then return {volume=0} end end,
        realm = SERVER
    },
    ["silent_hack_phone"] = {
        title = "Silent Hack Phone",
        desc = "Your hack phone will become silent.",
        price = 65,
        icon = url .. "403" .. ".png",
        category = "criminal",
        realm = SERVER
    },
    ["cooldown_hack_phone"] = {
        title = "Hack Phone Cooldown",
        desc = "Halves the cooldown time for your hackphone.",
        price = 70,
        icon = url .. "607" .. ".png",
        category = "criminal",
        realm = SERVER
    },
    ["magic_sword_regen"] = {
        title = "Magic Sword Regen",
        desc = "Your magic sword will regenerate faster.",
        price = 70,
        icon = url .. "607" .. ".png",
        category = "misc",
        increment = 10,
        tiers = {
            [1] = 0.1,
            [2] = 0.2,
            [3] = 0.3,
        },
        hook = "Cloud.MagicSwordRegen",
        hookFunc = function(ply, base_num, num) return base_num - (base_num * num) end,
        shouldReturn = true,
        realm = SERVER
    },
    ["100_armor_all_jobs"] = {
        title = "Default Armor",
        desc = "All jobs spawn with atleast %s armor.",
        price = 60,
        icon = url .. "206" .. ".png",
        category = "misc",
        tiers = {
            [1] = 50,
            [2] = 75,
            [3] = 100,
        },
        hook = "PostPlayerLoadout",
        hookFunc = function(ply, num) ply:SetArmor(math.Clamp(num, ply:Armor(), 200)) end,
        realm = SERVER
    },
	["cocaine_cook_time"] = {
        title = "Cocaine Cook Time",
        desc = "Reduces the time it takes to cook cocaine.",
        price = 75,
        icon = url .. "610" .. ".png",
        category = "drugs",
		increment = 5,
        tiers = {
            [1] = 0.05,
            [2] = 0.10,
            [3] = 0.15,
        },
        hook = "Cocaine.CookTime",
		shouldReturn = true,
        hookFunc = function(ply, base_num, num) return base_num - (base_num * num) end,
        realm = SERVER
    },
}
