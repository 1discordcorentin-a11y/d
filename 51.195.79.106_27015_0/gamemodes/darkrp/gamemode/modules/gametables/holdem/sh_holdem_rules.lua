-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/holdem/sh_holdem_rules.lua
HoldemRules = {}

local names = {
	[0] = "high_card", "pair", "two_pair", "three_kind", "straight",
	"flush", "full_house", "four_kind", "straight_flush"
}

local function validCard(card)
	return type(card) == "number" and card >= 1 and card <= 52 and card % 1 == 0
end

function HoldemRules.rank(card)
	if not validCard(card) then return nil, "card must be an integer from 1 to 52" end
	if card <= 36 then return (card - 1) % 9 + 6 end
	return (card - 37) % 4 + 2
end

function HoldemRules.suit(card)
	if not validCard(card) then return nil, "card must be an integer from 1 to 52" end
	if card <= 36 then return math.floor((card - 1) / 9) + 1 end
	return math.floor((card - 37) / 4) + 1
end

local function evaluateFive(cards)
	local counts, ranks, groups = {}, {}, {}
	local flush = true
	local suit = HoldemRules.suit(cards[1])
	for _, card in ipairs(cards) do
		local rank = HoldemRules.rank(card)
		counts[rank] = (counts[rank] or 0) + 1
		if HoldemRules.suit(card) ~= suit then flush = false end
	end

	for rank = 14, 2, -1 do
		if counts[rank] then
			table.insert(ranks, rank)
			table.insert(groups, {rank = rank, count = counts[rank]})
		end
	end

	table.sort(groups, function(a, b)
		if a.count ~= b.count then return a.count > b.count end
		return a.rank > b.rank
	end)

	local straight
	if #ranks == 5 then
		if ranks[1] - ranks[5] == 4 then straight = ranks[1] end
		if ranks[1] == 14 and ranks[2] == 5 and ranks[5] == 2 then straight = 5 end
	end

	local category, values = 0, ranks
	if straight and flush then
		category, values = 8, {straight}
	elseif groups[1].count == 4 then
		category, values = 7, {groups[1].rank, groups[2].rank}
	elseif groups[1].count == 3 and groups[2].count == 2 then
		category, values = 6, {groups[1].rank, groups[2].rank}
	elseif flush then
		category = 5
	elseif straight then
		category, values = 4, {straight}
	elseif groups[1].count >= 2 then
		category = groups[1].count == 3 and 3 or (groups[2].count == 2 and 2 or 1)
		values = {}
		for _, group in ipairs(groups) do table.insert(values, group.rank) end
	end

	-- Fixed-width base-15 digits keep every category and kicker lexicographic.
	local score = category
	for index = 1, 5 do score = score * 15 + (values[index] or 0) end

	return {category = category, name = names[category], values = values, score = score}
end

function HoldemRules.evaluate(cards)
	if type(cards) ~= "table" then return nil, "cards must be a dense table of 5 to 7 cards" end

	local count, seen = 0, {}
	for index, card in next, cards do
		if type(index) ~= "number" or index % 1 ~= 0 or index < 1 or index > 7 then
			return nil, "cards must be a dense table of 5 to 7 cards"
		end

		if not validCard(card) then return nil, "card must be an integer from 1 to 52" end
		if seen[card] then return nil, "cards must be distinct" end

		seen[card] = true
		count = count + 1
	end

	if count < 5 or count > 7 then return nil, "expected 5 to 7 cards" end
	for index = 1, count do
		if rawget(cards, index) == nil then return nil, "cards must be dense" end
	end

	local best
	for first = 1, count - 4 do
		for second = first + 1, count - 3 do
			for third = second + 1, count - 2 do
				for fourth = third + 1, count - 1 do
					for fifth = fourth + 1, count do
						local hand = evaluateFive({cards[first], cards[second], cards[third], cards[fourth], cards[fifth]})
						if not best or hand.score > best.score then best = hand end
					end
				end
			end
		end
	end

	return best
end

function HoldemRules.compare(evalA, evalB)
	if type(evalA) ~= "table" or type(evalB) ~= "table" then return nil, "expected evaluated hands" end

	for _, hand in ipairs({evalA, evalB}) do
		if type(hand) ~= "table" or type(hand.score) ~= "number"
			or hand.score ~= hand.score or hand.score < 0 or hand.score >= 9 * 15 ^ 5
			or hand.score % 1 ~= 0 then
			return nil, "expected evaluated hands"
		end
	end

	if evalA.score < evalB.score then return -1 end
	if evalA.score > evalB.score then return 1 end

	return 0
end

