-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/ffa/sh_camo.lua
FFA = FFA or {}
FFA.Camo = FFA.Camo or {}

local PLAYER = FindMetaTable("Player")

function FFA.Camo.GetUnlockedCamos(kills)
    local unlocked = {}
    for id, camo in pairs(FFA.Config.Camos) do
        if kills >= camo.kills then
            table.insert(unlocked, {
                id = id,
                name = camo.name,
                tier = camo.tier,
                kills = camo.kills,
                color = camo.color,
                material = camo.material,
            })
        end
    end
    table.sort(unlocked, function(a, b) return a.kills < b.kills end)
    return unlocked
end

function FFA.Camo.GetCamoByName(camoName)
    if not camoName or camoName == "" then return nil end

    for id, camo in pairs(FFA.Config.Camos) do
        if camo.name == camoName then
            return {
                id = id,
                name = camo.name,
                tier = camo.tier,
                kills = camo.kills,
                color = camo.color,
                material = camo.material,
                isMastery = false,
            }
        end
    end

    for _, camo in ipairs(FFA.Config.MasteryCamos) do
        if camo.name == camoName then
            return {
                name = camo.name,
                kills = camo.kills,
                color = camo.color,
                material = camo.material,
                isMastery = true,
            }
        end
    end

    if FFA.Config.AllWeaponsCamo and FFA.Config.AllWeaponsCamo.name == camoName then
        return {
            name = FFA.Config.AllWeaponsCamo.name,
            kills = FFA.Config.AllWeaponsCamo.killsPerWeapon,
            color = FFA.Config.AllWeaponsCamo.color,
            material = FFA.Config.AllWeaponsCamo.material,
            isMastery = true,
        }
    end

    return nil
end

function FFA.Camo.GetCamoForKills(kills)
    local best = nil
    local bestKills = -1

    for id, camo in pairs(FFA.Config.Camos) do
        if kills >= camo.kills and camo.kills > bestKills then
            bestKills = camo.kills
            best = {
                id = id,
                name = camo.name,
                tier = camo.tier,
                kills = camo.kills,
                color = camo.color,
                material = camo.material,
            }
        end
    end

    return best
end

function FFA.Camo.GetNextCamo(kills)
    local nextCamo = nil
    local nextKills = math.huge

    for id, camo in pairs(FFA.Config.Camos) do
        if camo.kills > kills and camo.kills < nextKills then
            nextKills = camo.kills
            nextCamo = {
                id = id,
                name = camo.name,
                tier = camo.tier,
                kills = camo.kills,
                color = camo.color,
                material = camo.material,
            }
        end
    end

    return nextCamo
end

local function GetWeaponCategories()
    local categories = {}
    for class, data in pairs(FFA.Config.WeaponUnlocks) do
        local cat = data.category or "Other"
        if not categories[cat] then
            categories[cat] = {}
        end
        table.insert(categories[cat], class)
    end
    return categories
end

function PLAYER:HasCamoUnlocked(weaponClass, camoName)
    if not camoName or camoName == "" then return true end

    if camoName == "Silver" or camoName == "Gold" or camoName == "Ultimate" then
        return self:HasMasteryCamoUnlocked(weaponClass, camoName)
    end

    if FFA.Config.AllWeaponsCamo and camoName == FFA.Config.AllWeaponsCamo.name then
        return self:HasAllWeaponCamoUnlocked()
    end

    local camoData = FFA.Camo.GetCamoByName(camoName)
    if not camoData then return false end

    local kills
    if CLIENT then
        kills = FFA.Camo.GetLocalWeaponKills(weaponClass)
    else
        kills = self:GetWeaponKills(weaponClass)
    end

    return kills >= camoData.kills
end

function PLAYER:HasAllWeaponCamoUnlocked()
    local requiredKills = FFA.Config.AllWeaponsCamo and FFA.Config.AllWeaponsCamo.killsPerWeapon or 250

    for class, _ in pairs(FFA.Config.WeaponUnlocks) do
        local kills
        if CLIENT then
            kills = FFA.Camo.GetLocalWeaponKills(class)
        else
            kills = self:GetWeaponKills(class)
        end

        if kills < requiredKills then
            return false
        end
    end

    return true
end

function PLAYER:HasSilverUnlocked(weaponClass)
    local silverData = FFA.Config.MasteryCamos[1]
    if not silverData then return false end

    local kills
    if CLIENT then
        kills = FFA.Camo.GetLocalWeaponKills(weaponClass)
    else
        kills = self:GetWeaponKills(weaponClass)
    end

    return kills >= silverData.kills
end

function PLAYER:HasGoldUnlocked(weaponClass)
    local weaponData = FFA.Config.WeaponUnlocks[weaponClass]
    if not weaponData then return false end

    local category = weaponData.category
    if not category then return false end

    local categories = GetWeaponCategories()
    local weaponsInCategory = categories[category]
    if not weaponsInCategory then return false end

    for _, class in ipairs(weaponsInCategory) do
        if not self:HasSilverUnlocked(class) then
            return false
        end
    end

    return true
end

function PLAYER:HasUltimateMasteryUnlocked()
    local categories = GetWeaponCategories()

    for cat, weapons in pairs(categories) do

        if #weapons > 0 then
            if not self:HasGoldUnlocked(weapons[1]) then
                return false
            end
        end
    end

    return true
end

function PLAYER:HasMasteryCamoUnlocked(weaponClass, camoType)
    if camoType == "Silver" then
        return self:HasSilverUnlocked(weaponClass)
    elseif camoType == "Gold" then
        return self:HasGoldUnlocked(weaponClass)
    elseif camoType == "Ultimate" then
        return self:HasUltimateMasteryUnlocked()
    end

    return false
end


