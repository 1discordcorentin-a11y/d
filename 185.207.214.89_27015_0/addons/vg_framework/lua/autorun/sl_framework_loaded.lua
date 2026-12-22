-- oink.industries
-- lua source: addons/vg_framework/lua/autorun/sl_framework_loaded.lua
---@class vg
vg             = {
    name    = 'vorngames framework',
    author  = 'vorngames games',
    version = 1.0,
    load    = {}
}

local suffix   = '_([cs][lvh])[.lua]*$'
local prefixes = {
    sv = function(File, directory)
        if CLIENT then return end

        return include(directory .. File)
    end,
    sh = function(File, directory)
        if SERVER then
            AddCSLuaFile(directory .. File)
        end

        return include(directory .. File)
    end,
    cl = function(File, directory)
        if SERVER then
            AddCSLuaFile(directory .. File)
        elseif CLIENT then
            return include(directory .. File)
        end
    end,
}

local find     = file.Find

--- Gets the realm of a file based on its name.
--- @param name string # The name to the file.
--- @return string|nil # The realm of the file.

function vg.load.getRealm(name)
    if not name then return end

    local matchName = string.match(name, suffix)

    return matchName or 'sh'
end

--- Loads a file from a specified directory based on its realm.
--- Determines the realm of the file (client, server, or shared)
--- and includes or sends it to the client accordingly.
--- @param fileName string The name of the file to load.
--- @param directory string The directory where the file is located.
--- @param ruleOverride? string
--- @usage vg.load.file('vorngames.lua', 'core/')
function vg.load.file(fileName, directory, ruleOverride)
    local path = directory .. fileName

    local realm = vg.load.getRealm(path)
    local rule = prefixes[ruleOverride or realm]

    if rule then return rule(fileName, directory) end
end

--- Load files from directory recursively
--- @param directory string
--- @usage vg.load.dir('directory')
function vg.load.dir(directory, ruleOverride, onLoaded)
    directory = directory .. '/'

    local files, directories = find(directory .. '*', 'LUA')

    for i = 1, #files do
        local v = files[i]

        local extension = string.EndsWith(v, '.lua')
        if not extension then continue end

        vg.load.file(v, directory, ruleOverride)
    end

    for i = 1, #directories do
        local dir = directories[i]
        vg.load.dir(directory .. dir, ruleOverride)
    end

    if onLoaded then onLoaded() end
end

local sorted = {
    { 'thirdparty', function()
        vg.load.file('draw_cl.lua', 'vg/framework/')
    end },
    'extensions',
    'base',
    'elements',
    'languages'
}

for i = 1, #sorted do
    local sort = sorted[i]
    local name = istable(sort) and sort[1] or sort
    local callback = istable(sort) and sort[2]

    local path = 'vg/framework/' .. name
    vg.load.dir(path, nil, callback)
end

if not SERVER then
    local LUA_PATTERN = '(%w+)%.lua$'
    local languagePath = 'vg/framework/languages/'
    local files, folders = file.Find(languagePath .. '*', 'LUA')

    local match = string.match

    for i = 1, #files do
        local fileName = files[i]
        local languageID = match(fileName, LUA_PATTERN)

        vg.languages.load(languageID, languagePath .. fileName)
    end
end

vg.loadAddons('vg/addons')

