-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/challenges/sh_craft_defs.lua
--[[
	Every `Crafting.Recipes` entry becomes `craft_recipe_<recipe_id>` in DEFS (all recipes exist).

	`Challenges.SCHEDULE` lists concrete `craft_recipe_<id>` ids where a crafting quest is wanted.

	Optional legacy sentinel `craft_pool`: if a schedule row still contains `craft_pool`,
	`GetScheduledDefIds` resolves it to one `craft_recipe_<id>` (CRC over segment, period, row, column),
	segment-aware by ingredient complexity (easy / medium / hard tier lists).

	Each def still has goal.daily / goal.weekly / goal.monthly (scaled by recipe complexity); the
	active segment decides which goal applies.

	`Crafting.Complete` passes `recipe_id` as the 6th argument (sv_craft.lua).
]]

Challenges.CRAFT_POOL_ID = "craft_pool"

Challenges._CraftRecipeDefIdsSorted = Challenges._CraftRecipeDefIdsSorted or {}
Challenges._CraftPoolEasyDefIds = Challenges._CraftPoolEasyDefIds or {}
Challenges._CraftPoolMediumDefIds = Challenges._CraftPoolMediumDefIds or {}
Challenges._CraftPoolHardDefIds = Challenges._CraftPoolHardDefIds or {}

local function recipeComplexity(recipeTable)
	local total = 0
	local kinds = 0
	for _, amt in pairs(recipeTable or {}) do
		kinds = kinds + 1
		total = total + (tonumber(amt) or 0)
	end
	return total + kinds
end

local function goalsForComplexity(c)
	if c <= 15 then
		return 8, 30, 100
	elseif c <= 45 then
		return 4, 15, 45
	else
		return 1, 5, 15
	end
end

function Challenges.EnsureCraftRecipeChallengeDefs()
	if Challenges._CraftRecipeChallengeDefsBuilt then return end
	if not Crafting or not Crafting.Recipes or not next(Crafting.Recipes) then return end

	Challenges._CraftRecipeChallengeDefsBuilt = true

	local ids = {}
	for recipe_id in pairs(Crafting.Recipes) do
		ids[#ids + 1] = recipe_id
	end
	table.sort(ids)

	Challenges._CraftRecipeDefIdsSorted = {}
	Challenges._CraftPoolEasyDefIds = {}
	Challenges._CraftPoolMediumDefIds = {}
	Challenges._CraftPoolHardDefIds = {}

	for _, recipe_id in ipairs(ids) do
		local defId = "craft_recipe_" .. recipe_id
		Challenges._CraftRecipeDefIdsSorted[#Challenges._CraftRecipeDefIdsSorted + 1] = defId
		local rec0 = Crafting.Recipes[recipe_id]
		local c = recipeComplexity(rec0 and rec0.recipe)
		if c <= 15 then
			Challenges._CraftPoolEasyDefIds[#Challenges._CraftPoolEasyDefIds + 1] = defId
		elseif c <= 45 then
			Challenges._CraftPoolMediumDefIds[#Challenges._CraftPoolMediumDefIds + 1] = defId
		else
			Challenges._CraftPoolHardDefIds[#Challenges._CraftPoolHardDefIds + 1] = defId
		end
	end

	for _, recipe_id in ipairs(ids) do
		local rec = Crafting.Recipes[recipe_id]
		local title = "Craft " .. (rec and rec.name or recipe_id)
		local d, w, m = goalsForComplexity(recipeComplexity(rec and rec.recipe))
		local defId = "craft_recipe_" .. recipe_id
		Challenges.DEFS_DEFAULT[defId] = {
			hook = "Crafting.Complete",
			title = title,
			customCheck = function(ply, _recipeDef, _cost, _amountCrafted, rid)
				if not IsValid(ply) or not ply:IsPlayer() then return false end
				return tostring(rid or "") == recipe_id
			end,
			customProgress = function(_ply, _recipeDef, _cost, amountCrafted, _rid)
				return math.max(0, tonumber(amountCrafted) or 1)
			end,
			goal = { daily = d, weekly = w, monthly = m },
		}
	end
end

local function craftPoolListForSegment(segment)
	segment = tostring(segment or "daily")
	if segment == "daily" then
		local p = Challenges._CraftPoolEasyDefIds
		if p and #p > 0 then return p end
	elseif segment == "weekly" then
		local p = Challenges._CraftPoolMediumDefIds
		if p and #p > 0 then return p end
	else
		local p = Challenges._CraftPoolHardDefIds
		if p and #p > 0 then return p end
	end
	return Challenges._CraftRecipeDefIdsSorted
end

function Challenges.ResolveCraftPoolDefId(segment, periodKey, rowIndex, colIndex)
	Challenges.EnsureCraftRecipeChallengeDefs()
	local list = craftPoolListForSegment(segment)
	if not list or #list < 1 then
		return "ores_mined"
	end
	local crc = util.CRC(
		tostring(segment)
			.. "|"
			.. tostring(periodKey)
			.. "|r"
			.. tostring(rowIndex or 0)
			.. "|c"
			.. tostring(colIndex or 0)
			.. "|craft_pool"
	)
	crc = math.abs(tonumber(crc) or 0) % 2147483647
	local pick = (crc % #list) + 1
	return list[pick]
end

hook.Add("DarkRPFinishedLoading", "Challenges.CraftRecipeDefsPopulate", function()
	Challenges.EnsureCraftRecipeChallengeDefs()
end, -1)

do
	local origGetScheduledDefIds = Challenges.GetScheduledDefIds
	function Challenges.GetScheduledDefIds(segment, periodKey)
		local row = origGetScheduledDefIds(segment, periodKey)
		if not istable(row) then return row end
		local rowIndex = Challenges.ScheduleSlotIndex(segment, periodKey)
		local out = {}
		for i, id in ipairs(row) do
			if id == Challenges.CRAFT_POOL_ID then
				out[i] = Challenges.ResolveCraftPoolDefId(segment, periodKey, rowIndex, i)
			else
				out[i] = id
			end
		end
		return out
	end
end

