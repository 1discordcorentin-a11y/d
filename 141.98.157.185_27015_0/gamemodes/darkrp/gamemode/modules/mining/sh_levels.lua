-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/mining/sh_levels.lua
Mining.Levels = {
	MaxLevel = 100,
	BaseXP = 150,
	OreXP = {
		[Loot.COMMON] = 8,
		[Loot.UNCOMMON] = 14,
		[Loot.RARE] = 24,
		[Loot.EPIC] = 45,
		Default = 5,
	},
	RarityLevels = {
		[Loot.RARE] = 10,
		[Loot.EPIC] = 25,
	},
	LockedRollClass = "silver_ore",
	LuckLevelsPerPoint = 5,
	MaxLuckOffset = 90,
	SpeedPerLevel = 0.01,
	TargetLevel = 40,
	TargetChanceMin = 50,
	TargetChanceMax = 90,
	CoalSwapMax = 85,
	CoalFadeLevel = 40,
	ShaftLevel = 25,
	ShaftBonusOreLevel = 50,
	ShaftFastLevel = 75,
	ShaftFastMultiplier = 0.75,
	GoldPickaxeLevel = 100,
	GoldPickaxeClass = "pickaxe_gold",
	Tools = {
		pickaxe = true,
		better_pickaxe = true,
		pickaxe_gold = true,
		weapon_jackhammer_sd = true,
	},
	MenuOnlyTools = {
		weapon_jackhammer_gold = true,
		scythe = true,
	},
	MenuKey = KEY_G,
	Unlocks = {
		{level = 10, text = "Gold and mythril can now drop for you."},
		{level = 25, text = "Platinum and emerald can now drop for you, and you can craft the Mine Shaft."},
		{level = 40, text = "You can now target an ore. Press G with a mining tool out."},
		{level = 50, text = "Your Mine Shaft now digs 4 ores a trip."},
		{level = 75, text = "Your Mine Shaft trips are now 25% quicker."},
		{level = 100, text = "You earned the Gold Pickaxe!"},
	},
}

function Mining.Levels.GetXPForLevel(level)
	level = math.Clamp(math.floor(tonumber(level) or 1), 1, Mining.Levels.MaxLevel)
	return math.floor(((level - 1) ^ 2) * Mining.Levels.BaseXP)
end

function Mining.Levels.GetLevelFromXP(xp)
	xp = math.max(0, math.floor(tonumber(xp) or 0))

	local level = 1
	for i = 2, Mining.Levels.MaxLevel do
		if xp < Mining.Levels.GetXPForLevel(i) then break end
		level = i
	end

	return level
end

function Mining.Levels.GetLevelProgress(xp)
	local level = Mining.Levels.GetLevelFromXP(xp)
	local levelStartXP = Mining.Levels.GetXPForLevel(level)
	local nextLevelXP = Mining.Levels.GetXPForLevel(math.min(level + 1, Mining.Levels.MaxLevel))

	return level, levelStartXP, nextLevelXP
end

function Mining.Levels.GetOreXP(rarity)
	return Mining.Levels.OreXP[rarity] or Mining.Levels.OreXP.Default
end

function Mining.Levels.GetMaxRarity(level)
	local maxRarity = Loot.UNCOMMON
	for rarity, needed in pairs(Mining.Levels.RarityLevels) do
		if level >= needed and rarity > maxRarity then
			maxRarity = rarity
		end
	end
	return maxRarity
end

function Mining.Levels.IsOreUnlocked(level, class)
	local ore = Mining.OreItems[class]
	if not ore then return false end
	return ore.rarity <= Mining.Levels.GetMaxRarity(level)
end

function Mining.Levels.GetLuckOffset(level, skillOffset)
	return math.Clamp((skillOffset or 0) + math.floor(level / Mining.Levels.LuckLevelsPerPoint), 1, Mining.Levels.MaxLuckOffset)
end

function Mining.Levels.GetSpeedMultiplier(level)
	return 1 + level * Mining.Levels.SpeedPerLevel
end

function Mining.Levels.GetSpeedBonusPercent(level)
	return math.Round((Mining.Levels.GetSpeedMultiplier(level) - 1) * 100)
end

function Mining.Levels.GetToolSpeedMultiplier(level, class)
	if not class or not Mining.Levels.Tools[class] then return 1 end
	return Mining.Levels.GetSpeedMultiplier(level)
end

function Mining.Levels.GetTargetChance(level)
	local levels = Mining.Levels
	if level < levels.TargetLevel then return 0 end
	return math.Round(levels.TargetChanceMin + (level - levels.TargetLevel) * (levels.TargetChanceMax - levels.TargetChanceMin) / (levels.MaxLevel - levels.TargetLevel))
end

function Mining.Levels.GetCoalSwapChance(level)
	return math.floor(math.min(level, Mining.Levels.CoalFadeLevel) * Mining.Levels.CoalSwapMax / Mining.Levels.CoalFadeLevel)
end

function Mining.Levels.GetShaftOresPerTrip(level)
	if level >= Mining.Levels.ShaftBonusOreLevel then
		return Mining.Shaft.OresPerTrip + 1
	end
	return Mining.Shaft.OresPerTrip
end

function Mining.Levels.GetShaftMineSeconds(level)
	if level >= Mining.Levels.ShaftFastLevel then
		return math.floor(Mining.Shaft.MineSeconds * Mining.Levels.ShaftFastMultiplier)
	end
	return Mining.Shaft.MineSeconds
end

function Mining.Levels.GetXP(ply)
	if not IsValid(ply) then return 0 end
	if SERVER then return Mining.Levels.GetProgress(ply).xp end
	return ply.MiningXP or 0
end

function Mining.Levels.GetLevel(ply)
	return Mining.Levels.GetLevelFromXP(Mining.Levels.GetXP(ply))
end

function Mining.Levels.GetTarget(ply)
	if not IsValid(ply) then return end
	if SERVER then return Mining.Levels.GetProgress(ply).target end
	return ply.MiningTarget
end

local function getTargetOre(level, target)
	local levels = Mining.Levels
	local targetOre = target and Mining.OreItems[target]
	if targetOre and level >= levels.TargetLevel and levels.IsOreUnlocked(level, target) then
		return targetOre
	end
end

local function rollOreClass(level, rarity, target)
	local targetOre = getTargetOre(level, target)
	if targetOre and targetOre.rarity == rarity and math.random(1, 100) <= Mining.Levels.GetTargetChance(level) then
		return target
	end

	local pool = Mining.LootTable[rarity]
	return pool[math.random(#pool)].class
end

local function swapCoalByLevel(level, rarity, class)
	if class ~= Mining.Shaft.FuelItem or math.random(1, 100) > Mining.Levels.GetCoalSwapChance(level) then return class end

	local others = {}
	for _, entry in ipairs(Mining.LootTable[rarity]) do
		if entry.class ~= class then
			table.insert(others, entry.class)
		end
	end
	if #others == 0 then return class end
	return others[math.random(#others)]
end

function Mining.Levels.RollDrop(level, skillOffset, target)
	local levels = Mining.Levels
	local luck = levels.GetLuckOffset(level, skillOffset)
	local rarity = Loot.RollRarity(luck)
	local targetOre = getTargetOre(level, target)
	if targetOre and targetOre.rarity ~= rarity and math.random(1, 100) <= levels.GetTargetChance(level) then
		rarity = Loot.RollRarity(luck)
	end
	if rarity > levels.GetMaxRarity(level) then
		return {entity = "ore", class = levels.LockedRollClass}
	end

	return {entity = "ore", class = swapCoalByLevel(level, rarity, rollOreClass(level, rarity, target))}
end

