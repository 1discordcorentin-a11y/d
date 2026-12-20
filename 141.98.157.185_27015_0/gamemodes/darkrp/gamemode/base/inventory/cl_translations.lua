-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/cl_translations.lua
local cache = {}

function Inventory.GetWeaponName(class)
    if cache[class] then
        return cache[class]
    end
    local weapon = weapons.Get(class)
    if weapon then
        cache[class] = weapon.PrintName
        return weapon.PrintName
    end
end

local entities = {
    ["spawned_weapon"] = "Weapon",
    ["spawned_shipment"] = "Shipment"
}

function Inventory.GetEntityName(entity)
    if entities[entity] then
        return entities[entity]
    end
    return entity
end
