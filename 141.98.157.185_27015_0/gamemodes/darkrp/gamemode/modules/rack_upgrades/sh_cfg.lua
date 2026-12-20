-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/rack_upgrades/sh_cfg.lua
RackUpgrades = RackUpgrades or {}
RackUpgrades.UseRange = 150
RackUpgrades.AlertDelay = 30
RackUpgrades.ArmourStep = 0.25
RackUpgrades.PickUpCost = 100000
RackUpgrades.PickUpSeconds = 10
Cloud.Questions.Register("rack_pickup", "Rack Pickup", "Pick up this rack for %s?\nIts upgrades will be lost.", 1, true, RackUpgrades.PickUpSeconds)

RackUpgrades.Racks = {
	moonshine_rack = {
		name = "moonshine rack",
		category = "Drugs",
		upgrades = {
			{key = "Slots", name = "Brewer slots", levels = 2, cost = 40000, desc = "+1 brewer slot"},
			{key = "Crate", name = "Crate", levels = 2, cost = 20000, desc = "+2 jars in the crate"},
			{key = "Armour", name = "Armour", levels = 3, cost = 40000, desc = "+25% health"},
			{key = "RaidAlert", name = "Raid alert", levels = 1, cost = 50000, desc = "Chat alert when it gets shot"},
			{key = "WithdrawAlert", name = "Withdraw alert", levels = 1, cost = 50000, desc = "Chat alert when others take from it"},
		},
	},
	weed_rack = {
		name = "weed rack",
		category = "Weed",
		upgrades = {
			{key = "Slots", name = "Pot slots", levels = 4, cost = 40000, desc = "+1 pot slot"},
			{key = "Basket", name = "Bigger basket", levels = 2, cost = 20000, desc = "+50 oz in the basket"},
			{key = "Armour", name = "Armour", levels = 3, cost = 40000, desc = "+25% health"},
			{key = "RaidAlert", name = "Raid alert", levels = 1, cost = 50000, desc = "Chat alert when it gets shot"},
			{key = "WithdrawAlert", name = "Withdraw alert", levels = 1, cost = 50000, desc = "Chat alert when others take from it"},
		},
	},
	drug_vault = {
		name = "drug vault",
		category = "Drugs",
		upgrades = {
			{key = "Storage", name = "Storage", levels = 3, cost = 20000, desc = "+50 of each drug"},
			{key = "Security", name = "Security", levels = 5, cost = 100000, desc = "Hacking takes 10 seconds longer"},
			{key = "Insurance", name = "Insurance", levels = 3, cost = 40000, desc = "Hackers can take 10% less"},
			{key = "Armour", name = "Armour", levels = 3, cost = 40000, desc = "+25% health"},
			{key = "RaidAlert", name = "Raid alert", levels = 1, cost = 50000, desc = "Chat alert when it gets hacked or shot"},
			{key = "WithdrawAlert", name = "Withdraw alert", levels = 1, cost = 50000, desc = "Chat alert when others take from it"},
		},
	},
}

function RackUpgrades.SetupDataTables(ent, class, first)
	for index, upgrade in ipairs(RackUpgrades.Racks[class].upgrades) do
		ent:NetworkVar("Int", first + index - 1, "Upgrade" .. upgrade.key)
	end
end

function RackUpgrades.Level(ent, key)
	return ent["GetUpgrade" .. key](ent)
end

function RackUpgrades.Cost(upgrade, level)
	return upgrade.cost * (level + 1)
end

function RackUpgrades.Damage(ent, amount)
	return amount / (1 + RackUpgrades.ArmourStep * RackUpgrades.Level(ent, "Armour"))
end

