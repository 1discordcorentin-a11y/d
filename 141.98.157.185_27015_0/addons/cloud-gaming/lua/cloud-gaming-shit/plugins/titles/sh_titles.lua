-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/titles/sh_titles.lua
local Titles = Cloud.Titles
Titles.Defs = Titles.Defs or {}

local LOOKALIKES = {["0"] = "o", ["1"] = "i", ["3"] = "e", ["4"] = "a", ["5"] = "s", ["7"] = "t", ["8"] = "b", ["9"] = "g", ["!"] = "i", ["l"] = "i"}

local function plainLetters(text)
	return (string.gsub(string.lower(text), "[01345789!l]", LOOKALIKES))
end

local function squashed(text)
	local letters = string.gsub(plainLetters(text), "%A", "")
	local kept, last = {}, nil
	for letter in string.gmatch(letters, ".") do
		if letter ~= last then
			table.insert(kept, letter)
		end
		last = letter
	end
	return table.concat(kept)
end

local blockedAnywhere, blockedWhole = {}, {}
for _, word in ipairs(Titles.BlockedWords) do
	table.insert(blockedAnywhere, squashed(word))
end
for _, word in ipairs(Titles.BlockedWholeWords) do
	blockedWhole[plainLetters(word)] = true
end

function Titles.HasBlockedWord(text)
	local letters = squashed(text)
	for _, word in ipairs(blockedAnywhere) do
		if string.find(letters, word, 1, true) then return true end
	end
	for word in string.gmatch(plainLetters(text), "%a+") do
		if blockedWhole[word] then return true end
	end
	return false
end

function Titles.CleanText(text)
	return string.Trim((string.gsub(text, "%s+", " ")))
end

function Titles.CustomTextError(text, allowBlockedWords)
	if #text < Titles.MinLength or #text > Titles.MaxLength then
		return "Titles must be " .. Titles.MinLength .. " to " .. Titles.MaxLength .. " characters long."
	end
	if string.find(text, "[^%w %-!%?'&]") then
		return "Titles can only use letters, numbers, spaces and - ! ? ' &"
	end
	if not allowBlockedWords and Titles.HasBlockedWord(text) then
		return "That title is not allowed."
	end
end

function Titles.IsCustom(id)
	local def = Titles.Defs[id]
	return def ~= nil and def.kind == "custom"
end

function Titles.SlotFor(id)
	local def = Titles.Defs[id]
	return def and def.kind == "effect" and "effect" or "title"
end

function Titles.CustomID()
	for id, def in SortedPairs(Titles.Defs) do
		if def.kind == "custom" then return id end
	end
end

function Titles.SellPrice(paid)
	return math.floor(paid * Titles.SellPercent)
end

