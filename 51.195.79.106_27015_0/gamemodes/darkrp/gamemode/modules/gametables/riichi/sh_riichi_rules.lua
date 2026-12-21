-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/riichi/sh_riichi_rules.lua
-- Pure Lua 5.2 four-player riichi rules. Context flags describe an adjudicated win;
-- turn history, furiten, riichi eligibility and responsibility payments belong to the caller.
RiichiRules = {}
local rules = RiichiRules
local floor, ceil = math.floor, math.ceil
local green = {[20] = true, [21] = true, [22] = true, [24] = true, [26] = true, [33] = true}
local honors = {"E", "S", "W", "N", "P", "F", "C"}
local yakuNames = {
	riichi = "Риичи", doubleRiichi = "Дабуру-риичи", ippatsu = "Иппацу",
	menzentsumo = "Мэндзэн-цумо", tanyao = "Танъяо", pinfu = "Пинфу",
	iipeikou = "Иипэйко", ryanpeikou = "Рянпэйко",
	yakuhaiWhite = "Якухай: белый дракон", yakuhaiGreen = "Якухай: зелёный дракон", yakuhaiRed = "Якухай: красный дракон",
	yakuhaiSeatWind = "Якухай: ветер места", yakuhaiRoundWind = "Якухай: ветер раунда",
	chiitoitsu = "Тиитойцу", toitoi = "Тойтой", sanankou = "Сананко",
	sankantsu = "Санканцу", sanshokuDoujun = "Сансёку-додзюн",
	sanshokuDoukou = "Сансёку-доко", ittsu = "Иццу",
	chanta = "Тянта", junchan = "Дзюнтян", honroutou = "Хонрото",
	shousangen = "Сёсангэн", honitsu = "Хоницу", chinitsu = "Тиницу",
	rinshan = "Ринсян-кайхо", chankan = "Тянкан", haitei = "Хайтэй", houtei = "Хотэй",
	kokushi = "Кокуси-мусо", suuankou = "Су-анко", daisangen = "Дайсангэн",
	shousuushii = "Сёсуси", daisuushii = "Дайсуси", tsuuiisou = "Цуисо",
	chinroutou = "Тинрото", ryuuiisou = "Рюисо", chuuren = "Тюрен-пото",
	tenhou = "Тэнхо", chiihou = "Тихо", renhou = "Рэнхо", suukantsu = "Су-канцу"
}

function rules.tileType(tile)
	if type(tile) ~= "number" or tile < 1 or tile > 37 or tile ~= floor(tile) then return nil end
	return tile <= 34 and tile or 5 + (tile - 35) * 9
end

local function isTile(tile)
	return rules.tileType(tile) ~= nil
end

function rules.isRed(tile)
	return isTile(tile) and tile >= 35
end

function rules.sortTiles(tiles)
	table.sort(tiles, function(left, right)
		local leftType, rightType = rules.tileType(left), rules.tileType(right)
		return leftType == rightType and left < right or leftType < rightType
	end)
	return tiles
end

function rules.tileBodygroup(tile)
	if not isTile(tile) then return nil end
	return tile <= 34 and tile - 1 or tile
end

local function arrayLength(list, maximum)
	if type(list) ~= "table" then return nil end
	local length = #list
	if length > maximum then return nil end
	for index in pairs(list) do
		if type(index) ~= "number" or index < 1 or index > length or index ~= floor(index) then return nil end
	end
	for index = 1, length do
		if list[index] == nil then return nil end
	end
	return length
end

local function isOutside(tile)
	return tile >= 28 or (tile - 1) % 9 == 0 or tile % 9 == 0
end

function rules.tileName(tile)
	if not isTile(tile) then return nil end
	if rules.isRed(tile) then return "0" .. ({"m", "p", "s"})[tile - 34] end
	if tile >= 28 then return honors[tile - 27] end
	return tostring((tile - 1) % 9 + 1) .. ({"m", "p", "s"})[floor((tile - 1) / 9) + 1]
end

function rules.countTiles(tiles)
	local length = arrayLength(tiles, 136)
	if not length then return nil end
	local counts, reds = {}, {}
	for tile = 1, 34 do counts[tile] = 0 end
	for index = 1, length do
		local raw = tiles[index]
		local tile = rules.tileType(raw)
		if not tile then return nil end
		if rules.isRed(raw) then
			if reds[raw] then return nil end
			reds[raw] = true
		end
		counts[tile] = counts[tile] + 1
		if counts[tile] > 4 then return nil end
	end
	return counts
end

local function validate(hand, melds, winning)
	local counts = rules.countTiles(hand)
	local meldCount = arrayLength(melds, 4)
	if not counts or not meldCount or #hand ~= (winning and 14 or 13) - 3 * meldCount then return nil end
	local physical, groups, closed, reds = {}, {}, true, {}
	for tile = 1, 34 do physical[tile] = counts[tile] end
	for _, raw in ipairs(hand) do
		if rules.isRed(raw) then reds[raw] = true end
	end
	for _, meld in ipairs(melds) do
		if type(meld) ~= "table" or type(meld.open) ~= "boolean" then return nil end
		local kind = meld.kind
		if kind ~= "chi" and kind ~= "pon" and kind ~= "kan" then return nil end
		if not meld.open and kind ~= "kan" then return nil end
		if arrayLength(meld.tiles, 4) ~= (kind == "kan" and 4 or 3) then return nil end
		local tiles = {}
		for index, raw in ipairs(meld.tiles) do
			local tile = rules.tileType(raw)
			if not tile then return nil end
			if rules.isRed(raw) then
				if reds[raw] then return nil end
				reds[raw] = true
			end
			tiles[index] = tile
			physical[tile] = physical[tile] + 1
			if physical[tile] > 4 then return nil end
		end
		table.sort(tiles)
		if kind == "chi" then
			if tiles[1] > 25 or floor((tiles[1] - 1) / 9) ~= floor((tiles[3] - 1) / 9)
				or tiles[2] ~= tiles[1] + 1 or tiles[3] ~= tiles[1] + 2 then return nil end
		elseif tiles[1] ~= tiles[#tiles] then
			return nil
		end
		if meld.open then closed = false end
		groups[#groups + 1] = {tile = tiles[1], sequence = kind == "chi", kan = kind == "kan", open = meld.open, fixed = true}
	end
	return counts, physical, groups, closed
end

local function specialShape(counts)
	local pairsCount, outsideCount, outsidePair = 0, 0, false
	for tile = 1, 34 do
		if counts[tile] == 2 then pairsCount = pairsCount + 1 end
		if counts[tile] > 0 and isOutside(tile) then
			outsideCount = outsideCount + 1
			if counts[tile] == 2 then outsidePair = true end
		end
	end
	return pairsCount == 7, outsideCount == 13 and outsidePair
end

local function decompositions(counts, needed, firstOnly)
	local results, groups = {}, {}
	local function visit(pair, remaining)
		local tile = 1
		while tile <= 34 and counts[tile] == 0 do tile = tile + 1 end
		if tile == 35 then
			if remaining == 0 then
				local copy = {}
				for index, group in ipairs(groups) do copy[index] = group end
				results[#results + 1] = {pair = pair, groups = copy}
				return firstOnly
			end
			return false
		end
		if remaining == 0 then return false end
		if counts[tile] >= 3 then
			counts[tile] = counts[tile] - 3
			groups[#groups + 1] = {tile = tile, sequence = false, open = false}
			local done = visit(pair, remaining - 1)
			groups[#groups] = nil
			counts[tile] = counts[tile] + 3
			if done then return true end
		end
		if tile <= 25 and (tile - 1) % 9 <= 6 and counts[tile + 1] > 0 and counts[tile + 2] > 0 then
			for offset = 0, 2 do counts[tile + offset] = counts[tile + offset] - 1 end
			groups[#groups + 1] = {tile = tile, sequence = true, open = false}
			local done = visit(pair, remaining - 1)
			groups[#groups] = nil
			for offset = 0, 2 do counts[tile + offset] = counts[tile + offset] + 1 end
			if done then return true end
		end
		return false
	end
	for pair = 1, 34 do
		if counts[pair] >= 2 then
			counts[pair] = counts[pair] - 2
			local done = visit(pair, needed)
			counts[pair] = counts[pair] + 2
			if done then break end
		end
	end
	return results
end

-- Cache only boolean shapes, never decompositions or caller-owned tables.
local shapeCache, cacheSize = {}, 0
local function completeShape(counts, meldCount)
	local key = tostring(meldCount) .. ":" .. table.concat(counts)
	if shapeCache[key] ~= nil then return shapeCache[key] end
	local sevenPairs, kokushi = false, false
	if meldCount == 0 then sevenPairs, kokushi = specialShape(counts) end
	local complete = sevenPairs or kokushi or #decompositions(counts, 4 - meldCount, true) > 0
	if cacheSize >= 4096 then shapeCache, cacheSize = {}, 0 end
	shapeCache[key], cacheSize = complete, cacheSize + 1
	return complete
end

function rules.isComplete(hand, melds)
	melds = melds or {}
	local counts = validate(hand, melds, true)
	return counts ~= nil and completeShape(counts, #melds)
end

function rules.waits(hand, melds)
	melds = melds or {}
	local counts, physical = validate(hand, melds, false)
	local waits = {}
	if not counts then return waits end
	for tile = 1, 34 do
		if physical[tile] < 4 then
			counts[tile] = counts[tile] + 1
			if completeShape(counts, #melds) then waits[#waits + 1] = tile end
			counts[tile] = counts[tile] - 1
		end
	end
	return waits
end

-- Minimum draws minus one to a physically possible shape, ignoring visible discards
-- and yaku. A non-winning 14-effective hand has the best post-discard distance.
function rules.shanten(hand, melds)
	if melds == nil then melds = {} end
	local counts, physical = validate(hand, melds, false)
	if not counts then counts, physical = validate(hand, melds, true) end
	if not counts then return nil end

	local needed, targetSize = 4 - #melds, 14 - 3 * #melds
	local capacity, target = {}, {}
	for tile = 1, 34 do
		capacity[tile] = 4 - physical[tile] + counts[tile]
		target[tile] = 0
	end

	-- Suits are independent: retain the greatest overlap for each number of
	-- sets and presence of a head. Enumerate unordered sets, never permutations.
	local combined = {[0] = {[0] = 0}}
	for section = 0, 3 do
		local first, last = section * 9 + 1, math.min(section * 9 + 9, 34)
		local groups, best = {}, {}
		for tile = first, last do
			groups[#groups + 1] = {tile, tile, tile}
			if section < 3 and tile <= last - 2 then groups[#groups + 1] = {tile, tile + 1, tile + 2} end
		end
		local function visit(start, sets, overlap)
			local result = best[sets]
			if not result then
				result = {[0] = -1, [1] = -1}
				best[sets] = result
			end
			result[0] = math.max(result[0], overlap)
			for tile = first, last do
				if target[tile] + 2 <= capacity[tile] then
					local paired = overlap + math.min(counts[tile], target[tile] + 2) - math.min(counts[tile], target[tile])
					result[1] = math.max(result[1], paired)
				end
			end
			if sets == needed then return end

			for groupId = start, #groups do
				local group, added, gain = groups[groupId], 0, 0
				for _, tile in ipairs(group) do
					if target[tile] == capacity[tile] then break end
					if target[tile] < counts[tile] then gain = gain + 1 end
					target[tile] = target[tile] + 1
					added = added + 1
				end
				if added == 3 then visit(groupId, sets + 1, overlap + gain) end
				for index = 1, added do
					local tile = group[index]
					target[tile] = target[tile] - 1
				end
			end
		end
		visit(1, 0, 0)
		local nextCombined = {}
		for sets, heads in pairs(combined) do
			for added = 0, needed - sets do
				local result = best[added]
				if result then
					local merged = nextCombined[sets + added]
					if not merged then
						merged = {[0] = -1, [1] = -1}
						nextCombined[sets + added] = merged
					end
					for head = 0, 1 do
						for addedHead = 0, 1 - head do
							if heads[head] and heads[head] >= 0 and result[addedHead] >= 0 then
								merged[head + addedHead] = math.max(merged[head + addedHead], heads[head] + result[addedHead])
							end
						end
					end
				end
			end
		end
		combined = nextCombined
	end
	local overlap = combined[needed][1]
	if #melds == 0 then
		local pairsOverlap, outsideOverlap, outsidePair = {}, 0, 0
		for tile = 1, 34 do
			pairsOverlap[tile] = math.min(counts[tile], 2)
			if isOutside(tile) then
				outsideOverlap = outsideOverlap + math.min(counts[tile], 1)
				if counts[tile] >= 2 then outsidePair = 1 end
			end
		end
		table.sort(pairsOverlap, function(left, right) return left > right end)
		local sevenPairsOverlap = 0
		for index = 1, 7 do sevenPairsOverlap = sevenPairsOverlap + pairsOverlap[index] end
		overlap = math.max(overlap, sevenPairsOverlap, outsideOverlap + outsidePair)
	end
	return targetSize - overlap - 1
end

-- The caller verifies that tile is the newly drawn tile and riichi is active.
function rules.canRiichiKan(hand, melds, tile)
	melds = melds or {}
	local rawTile = tile
	tile = rules.tileType(tile)
	local counts, _, _, closed = validate(hand, melds, true)
	if not counts or not closed or not tile or counts[tile] ~= 4 or #melds >= 4 then return false end

	local lockedHand, postHand, postMelds, kanTiles = {}, {}, {}, {}
	local removedDraw = false
	for _, handTile in ipairs(hand) do
		if rules.tileType(handTile) ~= tile then
			postHand[#postHand + 1] = handTile
		else
			kanTiles[#kanTiles + 1] = handTile
		end
		if handTile == rawTile and not removedDraw then
			removedDraw = true
		else
			lockedHand[#lockedHand + 1] = handTile
		end
	end
	if not removedDraw then return false end
	for index, meld in ipairs(melds) do postMelds[index] = meld end
	postMelds[#postMelds + 1] = {kind = "kan", tiles = kanTiles, open = false}
	local originalWaits = rules.waits(lockedHand, melds)
	local postWaits = rules.waits(postHand, postMelds)
	if #originalWaits == 0 or #originalWaits ~= #postWaits then return false end

	for index, winTile in ipairs(originalWaits) do
		if winTile ~= postWaits[index] then return false end
	end
	counts[tile] = counts[tile] - 1
	for _, winTile in ipairs(originalWaits) do
		counts[winTile] = counts[winTile] + 1
		if #melds == 0 then
			local sevenPairs, kokushi = specialShape(counts)
			if sevenPairs or kokushi then return false end
		end

		local shapes = decompositions(counts, 4 - #melds)
		if #shapes == 0 then return false end

		for _, shape in ipairs(shapes) do
			local mandatoryTriplet = false
			for _, group in ipairs(shape.groups) do
				if not group.sequence and group.tile == tile then mandatoryTriplet = true end
			end
			if not mandatoryTriplet then return false end
		end
		-- Equal physical waits exclude winning on the kan tile itself. Contracting
		-- its mandatory triplet therefore preserves every other group and win allocation.
		counts[winTile] = counts[winTile] - 1
	end
	return true
end

local function indicatorDora(tile)
	tile = rules.tileType(tile)
	if not tile then return nil end
	if tile <= 27 then return floor((tile - 1) / 9) * 9 + tile % 9 + 1 end
	if tile <= 31 then return 28 + (tile - 27) % 4 end
	return 32 + (tile - 31) % 3
end
rules.indicatorDora = indicatorDora

local function payments(han, fu, yakuman, dealer)
	local base
	if yakuman > 0 then base = 8000 * yakuman
	elseif han >= 13 then base = 8000
	elseif han >= 11 then base = 6000
	elseif han >= 8 then base = 4000
	elseif han >= 6 then base = 3000
	elseif han >= 5 then base = 2000
	else base = math.min(2000, fu * 2 ^ (han + 2)) end
	local function round(value) return ceil(value / 100) * 100 end
	return base, round(base * (dealer and 6 or 4)), round(base * 2), round(base * (dealer and 2 or 1))
end

function rules.score(hand, melds, ctx)
	melds, ctx = melds or {}, ctx or {}
	local counts, physical, fixedGroups, closed = validate(hand, melds, true)
	local winTile = rules.tileType(ctx.winTile)
	if not counts or not winTile or counts[winTile] == 0 then return nil end
	local seatWind, roundWind = ctx.seatWind or 28, ctx.roundWind or 28
	if not isTile(seatWind) or seatWind < 28 or seatWind > 31 then return nil end
	if not isTile(roundWind) or roundWind < 28 or roundWind > 31 then return nil end
	local riichi = closed and (ctx.riichi or ctx.doubleRiichi)
	local dora, akaDora = 0, 0
	for _, raw in ipairs(hand) do
		if rules.isRed(raw) then akaDora = akaDora + 1 end
	end
	for _, meld in ipairs(melds) do
		for _, raw in ipairs(meld.tiles) do
			if rules.isRed(raw) then akaDora = akaDora + 1 end
		end
	end
	for _, indicators in ipairs({ctx.doraIndicators or {}, ctx.uraIndicators or {}}) do
		if not arrayLength(indicators, 5) then return nil end
		for _, indicator in ipairs(indicators) do
			if not isTile(indicator) then return nil end
		end
	end
	for _, indicator in ipairs(ctx.doraIndicators or {}) do dora = dora + physical[indicatorDora(indicator)] end
	if riichi then
		for _, indicator in ipairs(ctx.uraIndicators or {}) do dora = dora + physical[indicatorDora(indicator)] end
	end
	local sevenPairs, kokushi = false, false
	if #melds == 0 then sevenPairs, kokushi = specialShape(counts) end
	local shapes = decompositions(counts, 4 - #melds)
	if sevenPairs then shapes[#shapes + 1] = {special = "chiitoitsu"} end
	if kokushi then shapes[#shapes + 1] = {special = "kokushi"} end
	local best, bestPayment
	local function evaluate(shape, allocation)
		local yaku, han, yakuman = {}, 0, 0
		local function add(id, value, limit)
			local multiplier = limit and value or 0
			yaku[#yaku + 1] = {id = id, name = yakuNames[id], han = limit and 0 or value, yakuman = multiplier}
			if limit then yakuman = yakuman + value else han = han + value end
		end
		local groups = {}
		for _, group in ipairs(shape.groups or {}) do groups[#groups + 1] = group end
		for _, group in ipairs(fixedGroups) do groups[#groups + 1] = group end
		local allSimple, allOutside, allHonor, allTerminal, allGreen = true, true, true, true, true
		local suits, hasHonor = {}, false
		for tile = 1, 34 do
			if physical[tile] > 0 then
				if isOutside(tile) then allSimple = false else allOutside = false end
				if tile < 28 then allHonor = false else hasHonor = true end
				if tile >= 28 or not isOutside(tile) then allTerminal = false end
				if not green[tile] then allGreen = false end
				if tile < 28 then suits[floor((tile - 1) / 9)] = true end
			end
		end
		local suitCount = 0
		for _ in pairs(suits) do suitCount = suitCount + 1 end
		local sequenceCount, tripletCount, concealedTriplets, kans, dragons, winds = 0, 0, 0, 0, 0, 0
		local sequences, triplets = {}, {}
		local outsideGroups = shape.pair and isOutside(shape.pair)
		local fu = 20
		for index, group in ipairs(groups) do
			local tile = group.tile
			if group.sequence then
				sequenceCount = sequenceCount + 1
				sequences[tile] = (sequences[tile] or 0) + 1
				if (tile - 1) % 9 ~= 0 and (tile - 1) % 9 ~= 6 then outsideGroups = false end
			else
				tripletCount = tripletCount + 1
				triplets[tile] = true
				if not isOutside(tile) then outsideGroups = false end
				local concealed = not group.open and (ctx.tsumo or index ~= allocation or group.fixed)
				if concealed then concealedTriplets = concealedTriplets + 1 end
				if group.kan then kans = kans + 1 end
				fu = fu + (group.kan and 8 or 2) * (concealed and 2 or 1) * (isOutside(tile) and 2 or 1)
				if tile >= 32 then dragons = dragons + 1 end
				if tile >= 28 and tile <= 31 then winds = winds + 1 end
			end
		end
		if shape.special == "kokushi" then add("kokushi", 1, true) end
		if concealedTriplets == 4 then add("suuankou", 1, true) end
		if dragons == 3 then add("daisangen", 1, true) end
		if winds == 4 then add("daisuushii", 1, true) end
		if winds == 3 and shape.pair >= 28 and shape.pair <= 31 then add("shousuushii", 1, true) end
		if allHonor then add("tsuuiisou", 1, true) end
		if allTerminal then add("chinroutou", 1, true) end
		if allGreen then add("ryuuiisou", 1, true) end
		if kans == 4 then add("suukantsu", 1, true) end
		if closed and #melds == 0 and suitCount == 1 and not hasHonor then
			local offset = floor((rules.tileType(hand[1]) - 1) / 9) * 9
			local chuuren = counts[offset + 1] >= 3 and counts[offset + 9] >= 3
			for rank = 2, 8 do
				if counts[offset + rank] < 1 then chuuren = false end
			end
			if chuuren then add("chuuren", 1, true) end
		end
		if closed and #melds == 0 and ctx.tsumo then
			if ctx.tenhou and seatWind == 28 then add("tenhou", 1, true) end
			if ctx.chiihou and seatWind ~= 28 then add("chiihou", 1, true) end
		end
		if yakuman == 0 then
			if riichi then add(ctx.doubleRiichi and "doubleRiichi" or "riichi", ctx.doubleRiichi and 2 or 1) end
			if riichi and ctx.ippatsu then add("ippatsu", 1) end
			if closed and ctx.tsumo then add("menzentsumo", 1) end
			if ctx.rinshan and ctx.tsumo and kans > 0 then add("rinshan", 1) end
			if ctx.chankan and not ctx.tsumo then add("chankan", 1) end
			if ctx.haitei and ctx.tsumo and not ctx.rinshan then add("haitei", 1) end
			if ctx.houtei and not ctx.tsumo and not ctx.chankan then add("houtei", 1) end
			if allSimple then add("tanyao", 1) end
			if suitCount == 1 then add(hasHonor and "honitsu" or "chinitsu", hasHonor and (closed and 3 or 2) or (closed and 6 or 5)) end
			if allOutside then add("honroutou", 2) end
			if shape.special == "chiitoitsu" then
				add("chiitoitsu", 2)
				fu = 25
			else
				local pairFu = (shape.pair >= 32 and 2 or 0) + (shape.pair == seatWind and 2 or 0) + (shape.pair == roundWind and 2 or 0)
				local waitFu = 0
				if allocation == 0 then
					waitFu = 2
				elseif groups[allocation].sequence then
					local start = groups[allocation].tile
					if winTile == start + 1 or ((start - 1) % 9 == 0 and winTile == start + 2)
						or ((start - 1) % 9 == 6 and winTile == start) then waitFu = 2 end
				end
				local pinfu = closed and sequenceCount == 4 and pairFu == 0 and waitFu == 0
				if pinfu then add("pinfu", 1) end
				local duplicateSequences = 0
				for _, count in pairs(sequences) do duplicateSequences = duplicateSequences + floor(count / 2) end
				if closed and duplicateSequences > 0 then add(duplicateSequences == 2 and "ryanpeikou" or "iipeikou", duplicateSequences == 2 and 3 or 1) end
				for tile = 28, 34 do
					if triplets[tile] then
						if tile >= 32 then add(({"yakuhaiWhite", "yakuhaiGreen", "yakuhaiRed"})[tile - 31], 1) end
						if tile == seatWind then add("yakuhaiSeatWind", 1) end
						if tile == roundWind then add("yakuhaiRoundWind", 1) end
					end
				end
				if tripletCount == 4 then add("toitoi", 2) end
				if concealedTriplets == 3 then add("sanankou", 2) end
				if kans == 3 then add("sankantsu", 2) end
				if dragons == 2 and shape.pair >= 32 then add("shousangen", 2) end
				for rank = 1, 7 do
					if sequences[rank] and sequences[rank + 9] and sequences[rank + 18] then add("sanshokuDoujun", closed and 2 or 1) end
				end
				for rank = 1, 9 do
					if triplets[rank] and triplets[rank + 9] and triplets[rank + 18] then add("sanshokuDoukou", 2) end
				end
				for offset = 0, 18, 9 do
					if sequences[offset + 1] and sequences[offset + 4] and sequences[offset + 7] then add("ittsu", closed and 2 or 1) end
				end
				if outsideGroups and sequenceCount > 0 then add(hasHonor and "chanta" or "junchan", hasHonor and (closed and 2 or 1) or (closed and 3 or 2)) end
				fu = fu + pairFu + waitFu
				if closed and not ctx.tsumo then fu = fu + 10 end
				if ctx.tsumo and not pinfu then fu = fu + 2 end
				if not closed and not ctx.tsumo and fu == 20 then fu = 30 end
				fu = ceil(fu / 10) * 10
			end
			if han == 0 then return end
			han = han + dora + akaDora
		else
			fu = 0
		end
		local base, ron, tsumoDealer, tsumoOther = payments(han, fu, yakuman, seatWind == 28)
		local payment = ctx.tsumo and (seatWind == 28 and tsumoOther * 3 or tsumoDealer + tsumoOther * 2) or ron
		if not best or payment > bestPayment or (payment == bestPayment and han > best.han) then
			bestPayment = payment
			best = {han = han, fu = fu, yakuman = yakuman, yaku = yaku, dora = yakuman > 0 and 0 or dora,
				akaDora = yakuman > 0 and 0 or akaDora,
				base = base, ron = ron, tsumoDealer = tsumoDealer, tsumoOther = tsumoOther}
		end
	end
	for _, shape in ipairs(shapes) do
		if shape.special then
			evaluate(shape, 0)
		else
			if shape.pair == winTile then evaluate(shape, 0) end
			for index, group in ipairs(shape.groups) do
				if (group.sequence and winTile >= group.tile and winTile <= group.tile + 2)
					or (not group.sequence and winTile == group.tile) then evaluate(shape, index) end
			end
		end
	end
	-- Renhou is an alternative mangan floor, never five additional han.
	if ctx.renhou and not ctx.tsumo and closed and #shapes > 0 and (not best or best.base <= 2000) then
		local base, ron, tsumoDealer, tsumoOther = payments(5, 0, 0, seatWind == 28)
		return {han = 5, fu = 0, yakuman = 0, dora = 0, akaDora = 0, renhouMangan = true,
			yaku = {{id = "renhou", name = yakuNames.renhou, han = 5, yakuman = 0}},
			base = base, ron = ron, tsumoDealer = tsumoDealer, tsumoOther = tsumoOther}
	end
	return best
end

return rules

