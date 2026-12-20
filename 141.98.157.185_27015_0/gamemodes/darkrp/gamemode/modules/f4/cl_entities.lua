-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/f4/cl_entities.lua
function F4.CreateEntitiesPage(panel)
	local catagories = {
		["Ammo"] = {},
		["Shipments"] = {},
		["Weapons"] = {}
	}
	for k, v in pairs(DarkRPEntities) do
		if !catagories[v.category] then
			catagories[v.category] = {}
		end
		table.insert(catagories[v.category], v)
	end

	for k, v in pairs(GAMEMODE.AmmoTypes) do
		table.insert(catagories["Ammo"], v)
	end

	for k, v in pairs(CustomShipments) do
		if v.seperate then
			table.insert(catagories["Weapons"], v)
		end
		if !v.noship then
			table.insert(catagories["Shipments"], v)
		end
	end
	F4.AddEntitiesTo(panel, catagories, "/buy")
end
