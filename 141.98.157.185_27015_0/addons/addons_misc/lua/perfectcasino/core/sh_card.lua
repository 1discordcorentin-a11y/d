-- oink.industries
-- lua source: addons/addons_misc/lua/perfectcasino/core/sh_card.lua
-- Build a deck
local allCards = {}
-- hearts, diamonds, spades, clubs
for _, s in pairs({"h", "d", "s", "c"}) do
	for _, v in pairs{"a", 2, 3, 4, 5, 6, 7, 8, 9, "t", "j", "k", "q"} do -- We use 't' instead of '10' so that we can just check the 2nd value for what the card is worth
		table.insert(allCards, s..v)
	end
end

function PerfectCasino.Cards:GetRandom()
	local card = table.Random(allCards)

	--return "sq"
	return card
end

function PerfectCasino.Cards:GetValue(card, sum)
	local v = card[2]
	if not v then return false end

	if (v == "t") or (v == "j") or (v == "k") or (v == "q") then
		return 10
	elseif v == "a" then
		if sum then -- Check if we're basing it off a current evaluation
			if sum <= 10 then -- If the current sum is less than 11, we can return 11 without going bust
				return 11
			end

			return 1 -- Return 1 as a fallback
		end

		return 11
	else
		return tonumber(v)
	end
end

-- The card var must be a table of cards in the format obtained with PerfectCasino.Cards:GetRandom()
function PerfectCasino.Cards:GetHandValue(cards)
	local totalValue = 0
	local aces = 0

	for k, v in pairs(cards) do
		-- We calculate the aces after we've summmed up the total
		if v[2] == "a" then
			aces = aces + 1
			continue
		end
		totalValue = totalValue + PerfectCasino.Cards:GetValue(v)
	end

	if aces > 0 then
		for i=1, aces do
			totalValue = totalValue + PerfectCasino.Cards:GetValue("ha", totalValue) -- It doesn't matter the card we give it, as long as it's an ace
		end
	end

	return totalValue
end

CardMaterials = CardMaterials || {Front={}, Back={}}

local skins = {["h"] = "Hearts", ["d"] = "Diamonds", ["c"] = "Clubs", ["s"] = "Spades"}
local bodygroups = {["a"] = "Ace", ["2"] = "2", ["3"] = "3", ["4"] = "4", ["5"] = "5", ["6"] = "6", ["7"] = "7", ["8"] = "8", ["9"] = "9", ["t"] = "10", ["j"] = "Jack", ["q"] = "Queen", ["k"] = "King"}
function PerfectCasino.Cards:GetFaceData(card)
	if not card then return end
	local suit = skins[card[1] or 0]
	local rank = bodygroups[card[2] or 0]
	if suit && rank then 
		return CardMaterials.Front[suit] && CardMaterials.Front[suit][rank]
	end
end


if CLIENT then
	local fallbackBack = CreateMaterial("pCasino_card_back", "VertexLitGeneric", {
		["$basetexture"] = "vgui/white", ["$color"] = "[0.3 0.025 0.045]"
	})

	function PerfectCasino.Cards:GetBackMaterial()
		local material = CardMaterials.Back[1]
		return "!" .. ((material and not material:IsError()) and material or fallbackBack):GetName()
	end

	local rank = {"Ace", "2", "3", "4", "5", "6", "7", "8", "9", "10", "Jack", "Queen", "King"}
	local suit = {"Hearts", "Spades", "Diamonds", "Clubs"}
	local suitNames = {"Spades", "Clubs", "Diamonds", "Hearts"}
	local offX, offY = 0, 0
	local cardW, cardH = 0.125, 0.142

	DankUI.URLMaterial("https://cloud-files.co.uk/casino/cards.png", function(remoteMat)
		if not remoteMat or remoteMat:IsError() or not remoteMat:GetTexture("$basetexture") then return end
		for row=1, 7 do
			local maxCol = row == 7 and 5 or 8
			for col=1, maxCol do
				local suitIdx = (col-1)%4
				local rankIdx = (row-1)*2 + math.floor((col-1)/4)

				local suit = suitNames[suitIdx+1]
				local rank = rank[rankIdx+1]

				local mat = CreateMaterial("pCasino_card_" .. tostring(suit) .. "x" .. tostring(rank), "VertexLitGeneric", {["$translucent"] = "1"})
				mat:SetTexture("$basetexture", remoteMat:GetTexture("$basetexture"))

				local matrix = Matrix()
				matrix:SetScale(Vector(0.3, 0.253, 1))
				matrix:SetTranslation(Vector(cardW*(col-1), cardH*(row-1), 0))
				mat:SetMatrix("$basetexturetransform", matrix)

				if suit and rank then
					CardMaterials.Front[suit]= CardMaterials.Front[suit] || {}
					CardMaterials.Front[suit][rank] = mat
				else
					table.insert(CardMaterials.Back, mat)
				end
			end
		end
	end)

	if Cloud.DevMode then
		concommand.Add("_x", function(ply)
			local ent = ply:GetEyeTrace().Entity
			print(ent)
			ent:SetMaterial("!"..CardMaterials.Front["Spades"]["5"]:GetName())
			print(ent:GetMaterial())
			//ent:SetSkin(0)
			//ent:SetBodygroup(1, 9)
			//ent:SetMaterial("")
		end)
	end
end

