-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/sh_mappings.lua
local mappings = {}

mappings["hat"] = {}
mappings["hat"].ByID = {}
mappings["hat"].ByInt = {}
local count = 1
for k, v in pairs(Tokens.Accessories.Hats) do
	mappings["hat"].ByInt[count] = v.id
	mappings["hat"].ByID[v.id] = count
	count = count + 1
end

mappings["mask"] = {}
mappings["mask"].ByID = {}
mappings["mask"].ByInt = {}
count = 1
for k, v in pairs(Tokens.Accessories.Masks) do
	mappings["mask"].ByInt[count] = v.id
	mappings["mask"].ByID[v.id] = count
	count = count + 1
end

function Tokens.Accessories.GetInt(itemid, slot)
	return mappings[slot].ByID[itemid]
end

function Tokens.Accessories.GetID(int, slot)
	return mappings[slot].ByInt[int]
end

function Tokens.Accessories.CreateMapping(v, is_hat)
	if is_hat then
		local count = #mappings["hat"].ByInt + 1
		mappings["hat"].ByInt[count] = v.id
		mappings["hat"].ByID[v.id] = count
		return count
	else
		local count = #mappings["mask"].ByInt + 1
		mappings["mask"].ByInt[count] = v.id
		mappings["mask"].ByID[v.id] = count
		return count
	end
end
