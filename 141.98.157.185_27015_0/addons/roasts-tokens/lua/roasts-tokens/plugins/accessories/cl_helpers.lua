-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/cl_helpers.lua
function Tokens.Accessories.GetOwned()
	local accessories = {}
	for _, item in pairs(Tokens.Accessories.Items) do
		if LocalPlayer():OwnsItem(item:GetID()) then
			table.insert(accessories, item)
		end
	end
	return accessories
end

function Tokens.Accessories.GetOwnedForAdjust()
	local accessories = Tokens.Accessories.GetOwned()
	if !Cloud.DevMode && !Cloud.QAMode then
		return accessories
	end
	if !Gangs || !Gangs.PrestigeAccessoryIds then
		return accessories
	end

	local seen = {}
	for _, item in ipairs(accessories) do
		seen[item:GetID()] = true
	end

	for id in pairs(Gangs.PrestigeAccessoryIds) do
		if !seen[id] then
			local item = Tokens.Accessories.Get(id)
			if item then
				table.insert(accessories, item)
				seen[id] = true
			end
		end
	end

	return accessories
end

function Tokens.Accessories.Get(id)
	for _, accessory in pairs(Tokens.Accessories.Items) do
		if accessory:GetID() == id then
			return accessory
		end
	end
end
