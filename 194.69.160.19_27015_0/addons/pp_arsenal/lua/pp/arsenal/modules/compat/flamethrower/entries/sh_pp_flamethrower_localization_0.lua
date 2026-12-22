-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/compat/flamethrower/entries/sh_pp_flamethrower_localization.lua
return function(...)
if SERVER then AddCSLuaFile("pp/arsenal/modules/compat/flamethrower/entries/sh_pp_flamethrower_localization.lua") end

local path = "pp/arsenal/modules/compat/flamethrower/sh_stream.lua"
if SERVER then AddCSLuaFile(path) end
local attachStream = include(path)
local CLASS = "weapon_sanic_m2_flamethrower"
local PRINT_NAME = "Lance-flammes M2"
local CATEGORY = "Projet Patate"
local LEGACY_CATEGORY = "M2 Flamethrower"

local function removeLegacyNodes(panel, visited)
    if not IsValid(panel) then return end
    visited = visited or {}
    if visited[panel] then return end
    visited[panel] = true

    if isfunction(panel.GetText) and tostring(panel:GetText() or "") == LEGACY_CATEGORY then
        panel:Remove()
        return
    end

    for _, child in ipairs(panel:GetChildren() or {}) do
        removeLegacyNodes(child, visited)
    end
end

local function removeLegacySpawnmenuCategory()
    if not CLIENT or not IsValid(g_SpawnMenu) or not isfunction(g_SpawnMenu.GetCreationMenu) then return end

    local creationMenu = g_SpawnMenu:GetCreationMenu()
    if not IsValid(creationMenu) or not isfunction(creationMenu.GetCreationTab) then return end
    local tab = creationMenu:GetCreationTab("#spawnmenu.category.weapons")
    local panel = tab and (tab.Panel or tab.ContentPanel or tab)
    removeLegacyNodes(panel)
end

local function applyLocalization()
    local stored = weapons.GetStored(CLASS)
    if istable(stored) then
        attachStream(stored)
        stored.PrintName = PRINT_NAME
        stored.Category = CATEGORY
    end

    if list and list.GetForEdit then
        local weaponsList = list.GetForEdit("Weapon")
        local entry = istable(weaponsList) and weaponsList[CLASS] or nil
        if istable(entry) then
            entry.PrintName = PRINT_NAME
            entry.Category = CATEGORY
        end
    end

    if CLIENT then
        language.Add(CLASS, PRINT_NAME)

        timer.Simple(0, removeLegacySpawnmenuCategory)
    end
end

hook.Add("PreRegisterSWEP", "PP.Flamethrower.Localization", function(swep, class)
    if class ~= CLASS then return end
    attachStream(swep)
    swep.PrintName = PRINT_NAME
    swep.Category = CATEGORY
end)

hook.Add("Initialize", "PP.Flamethrower.Localization", function()
    timer.Simple(0, applyLocalization)
    timer.Simple(1, applyLocalization)
end)
hook.Add("InitPostEntity", "PP.Flamethrower.Localization", applyLocalization)
hook.Add("OnReloaded", "PP.Flamethrower.Localization", function()
    timer.Simple(0, applyLocalization)
end)

if CLIENT then

    hook.Add("PopulateWeapons", "PP.Flamethrower.RemoveLegacyCategory", function(content, tree)
        timer.Simple(0, function()
            removeLegacyNodes(tree)
            removeLegacyNodes(content)
            removeLegacySpawnmenuCategory()
        end)
    end)

    timer.Create("PP.Flamethrower.RemoveLegacyCategory", 2, 10, function()
        applyLocalization()
        removeLegacySpawnmenuCategory()
    end)
end

end

