-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/ffa/sh_weapons.lua
FFA = FFA or {}
FFA.Weapons = FFA.Weapons or {}

function FFA.Weapons.GetAllWeapons()
    local result = {}
    for class, data in pairs(FFA.Config.WeaponUnlocks) do
        table.insert(result, {class = class, level = data.level, name = data.name, category = data.category})
    end
    table.SortByMember(result, "level", true)
    return result
end

function FFA.Weapons.GetWeaponName(class)

    local configData = FFA.Config.WeaponUnlocks[class]
    if configData and configData.name then
        return configData.name
    end

    local wepData = weapons.Get(class)
    if wepData and wepData.PrintName and wepData.PrintName ~= "" then
        return wepData.PrintName
    end

    local name = class
    name = string.gsub(name, "^m9k_", "")
    name = string.gsub(name, "^weapon_", "")
    name = string.gsub(name, "_", " ")
    name = string.gsub(name, "(%a)([%w_']*)", function(first, rest)
        return string.upper(first) .. rest
    end)
    return name
end

function FFA.Weapons.GetWeaponCategory(class)
    local configData = FFA.Config.WeaponUnlocks[class]
    return (configData and configData.category) or "Special"
end

function FFA.Weapons.GetWeaponsByCategory()
    local categories = {}
    local allWeapons = FFA.Weapons.GetAllWeapons()

    for _, data in ipairs(allWeapons) do
        local category = FFA.Weapons.GetWeaponCategory(data.class)
        if not categories[category] then
            categories[category] = {}
        end
        table.insert(categories[category], data)
    end

    return categories
end


