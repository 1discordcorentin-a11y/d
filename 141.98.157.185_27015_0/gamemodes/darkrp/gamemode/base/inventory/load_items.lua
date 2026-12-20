-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/load_items.lua
Inventory.Registered = Inventory.Registered || {}

function Inventory.GetItem(entity)
	return Inventory.Registered[entity]
end

function Inventory.ClassToName(class)
	for entity, item in pairs(Inventory.Registered) do
		if item.Variations && item.Variations[class] then
			return item.Variations[class].name
		end
		if class == item:GetClass() then
			return item.Name
		end
	end
	local wep = weapons.GetStored(class)
	if wep && wep.PrintName then return wep.PrintName end
	return class
end

function Inventory.GetItemByClass(class)
	for entity, item in pairs(Inventory.Registered) do
		if class == item:GetClass() then
			return item
		end
	end

	local variationMatches = {}
	for entity, item in pairs(Inventory.Registered) do
		if item.Variations && item.Variations[class] then
			table.insert(variationMatches, item)
		end
	end
	if #variationMatches == 1 then
		return variationMatches[1]
	end
	if #variationMatches > 1 then
		local order = {weed_pack_ent = 1, weed_brick_ent = 2, weed = 3}
		table.sort(variationMatches, function(a, b)
			local oa = order[a:GetEntity()] or 50
			local ob = order[b:GetEntity()] or 50
			if oa != ob then return oa < ob end
			return tostring(a:GetEntity()) < tostring(b:GetEntity())
		end)
		return variationMatches[1]
	end

	local wep = weapons.GetStored(class)
	if wep then 
		return Inventory.GetItem("spawned_weapon")
	end
end

function Inventory.ClassToModel(class)
	for entity, item in pairs(Inventory.Registered) do
		if item.Variations && item.Variations[class] then
			return item.Variations[class].model
		end
		if class == item:GetClass() then
			return item.Model
		end
	end
	local wep = weapons.GetStored(class)
	if wep then 
		return wep.WorldModel
	end
end

for _, filename in ipairs(file.Find( GM.FolderName.."/gamemode/base/inventory/items/*.lua", "LUA")) do
	ITEM = {}	
	Cloud.IncludeSH(GM.FolderName.."/gamemode/base/inventory/items/" .. filename)
	local wrapped_item = Inventory.Wrap(ITEM)
	Inventory.Registered[wrapped_item:GetEntity()] = ITEM
	if ITEM.Base then
		local base = Inventory.Registered[ITEM.Base]
		if base then
			setmetatable(ITEM, { __index = base } )
		else
			ErrorNoHalt( "Inventory | No base found "..ITEM.Base.."!" )
		end
	end
	print("Inventory | Loaded item " .. wrapped_item:GetEntity())
	ITEM = nil
end

function Inventory.RegisterItem(tbl)
	ITEM = table.Copy(tbl)
	local wrapped_item = Inventory.Wrap(ITEM)
	Inventory.Registered[wrapped_item:GetEntity()] = ITEM
	if ITEM.Base then
		local base = Inventory.Registered[ITEM.Base]
		if base then
			setmetatable(ITEM, { __index = base } )
		else
			ErrorNoHalt( "Inventory | No base found "..ITEM.Base.."!" )
		end
	end
	print("Inventory | Loaded item " .. wrapped_item:GetEntity())
	ITEM = nil
end
