-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/weapon_skins/sh_custom_case.lua
Tokens.Skins.CustomCasePrice = 12500000

function Tokens.Skins.VerifyCase(case_data)
	local counts = {}

	for _, rarity in ipairs(Tokens.Skins.Rarities) do
		if !case_data[rarity] then 
			return false
		end

		if #case_data[rarity] <= 0 || #case_data[rarity] > 3 then
			return false
		end


		for _, item_id in ipairs(case_data[rarity]) do
			if !Tokens.Skins.IDToRarity[item_id] || Tokens.Skins.IDToRarity[item_id] != rarity then
				return false
			end

			counts[item_id] = (counts[item_id] || 0) + 1
			if counts[item_id] > 1 then
				return false
			end
		end
	end

	return true
end
