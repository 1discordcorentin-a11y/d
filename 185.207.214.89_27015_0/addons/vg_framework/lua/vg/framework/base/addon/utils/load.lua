-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/addon/utils/load.lua
local find = string.find
local match = string.match

local BAD_DIRITCTORIES = { 'entities', 'weapons' }

local LUA_PATTERN = '(%w+)%.lua$'

local blackList = {
    ['vg_database.lua'] = true,
}

local function loadDirectory(path)
    local files, folders = file.Find(path .. '/*', 'LUA')

    for _, fileName in ipairs(files) do
        if blackList[fileName] then continue end

        if find(path, 'languages') then
            local languageID = match(fileName, LUA_PATTERN)
            if not SERVER and languageID then
                vg.languages.load(languageID, path .. fileName)
            end
        end

        vg.load.file(fileName, path, override)
    end

    return files, folders
end

local function loadDirectoryRecursive(basePath)
    basePath = basePath .. '/'

    for k, v in ipairs(BAD_DIRITCTORIES) do
        if find(basePath, '/' .. v .. '/', 1, true) then return end
    end

    local _, folders = loadDirectory(basePath)
    for _, folder in ipairs(folders) do
        local folderPath = basePath .. folder
        loadDirectoryRecursive(folderPath)
    end
end

vg.loadPluginFiles = loadDirectoryRecursive

