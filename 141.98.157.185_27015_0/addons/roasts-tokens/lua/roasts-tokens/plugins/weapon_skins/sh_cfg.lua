-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/weapon_skins/sh_cfg.lua
for class, skinz in pairs(Tokens.Skins.All) do
	for _, data in pairs(skinz) do
		if Tokens.Skins.NameToRarities[data.name] then
			Tokens.Skins.IDToRarity[data.id] = Tokens.Skins.NameToRarities[data.name]
		end
	end
end

Tokens.Skins.IDToClass = {}
Tokens.Skins.ClassToID = {}

Tokens.Skins.NameToID = {}
Tokens.Skins.IDToName = {}

local count = 0
for class, v in pairs(Tokens.Skins.All) do
	Tokens.Skins.IDToClass[count] = class
	Tokens.Skins.ClassToID[class] = count

	Tokens.Skins.NameToID[class] = {}
	Tokens.Skins.IDToName[class] = {}
	for id, data in ipairs(v) do
		Tokens.Skins.NameToID[class][data.id] = id
		Tokens.Skins.IDToName[class][id] = data.id
	end

	count = count + 1
end

// string id to int id
function Tokens.Skins.GetIDByName(class, name)
	return Tokens.Skins.NameToID[class] && Tokens.Skins.NameToID[class][name]
end

function Tokens.Skins.GetNameByID(class, id)
	return Tokens.Skins.IDToName[class] && Tokens.Skins.IDToName[class][id]
end

function Tokens.Skins.GetData(skin_id)
	for class, skins in pairs(Tokens.Skins.All) do
		for k, v in ipairs(skins) do
			if v.id == skin_id then
				return class, v
			end
		end
	end
end

function Tokens.Skins.GetClass(id)
	return Tokens.Skins.IDToClass[id]
end

function Tokens.Skins.GetClassID(class)
	return Tokens.Skins.ClassToID[class]
end

function Tokens.Skins.GetSkin(class, id)
	return Tokens.Skins.All[class] && Tokens.Skins.All[class][id]
end 

/*
	local skin = {
		id = id,
		dispName = dispName,
		material = material,
		category = category,
		currency = currency,
		price = price,
		donatorPrice = donatorPrice,
		donatorOnly = donatorOnly,
		steamgroupOnly = steamgroupOnly,
		nameTagOnly = nameTagOnly,
		purchasable = purchasable,
		weaponTbl = {}
	}
	
*/
