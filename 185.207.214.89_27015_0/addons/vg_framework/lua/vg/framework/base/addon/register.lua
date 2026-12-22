-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/addon/register.lua
local addons = {}

local registerAddon, getAddonMeta
do
    local copy = table.Copy

    local example = {
        name = 'Example name',
        author = 'Example author',
        description = 'Example addon',
    }

    local ADDON = {}
    ADDON.__index = ADDON

    function registerAddon(data)
        local addon = data or copy(example)
        addon.hooks = {}

        return setmetatable(addon, ADDON)
    end

    function getAddonMeta()
        return ADDON
    end

    local nameTemplate = 'vg.addon.%s:%s:%d'

    local format = string.format
    function ADDON:Hook(id, callback, key)
        local hookQueueID
        if key then
            for index, item in ipairs(self.hooks) do
                if item.id == id and item.key == key then
                    hookQueueID = index
                    break
                end
            end
        end

        hookQueueID = hookQueueID or #self.hooks + 1
        local hookID = format(nameTemplate, self.name, id, hookQueueID)

        self.hooks[hookQueueID] = {
            id = id,
            callback = callback,
            key = key,
        }

        hook.Add(id, hookID, callback)
    end

    function ADDON:Remove(id)
        local hookID = format(nameTemplate, self.name, id)
        hook.Remove(id, hookID)
    end

    function ADDON:Print(...)
        local args = { ... }

        MsgC(Color(255, 66, 28), format('[vg.%s] ', self.name), color_white, unpack(args), '\n')
    end
end

local getAddonInfo, addonInit, loadAddons
do
    local find = file.Find

    local infoFile = {
        ['vg_addon.lua'] = 'sh',
    }

    local databaseFile = {
        ['vg_database.lua'] = 'sv',
    }

    function getAddonInfo(directory, currentFiles, file)
        local path = directory .. '/'
        local files = find(path .. '*', 'LUA')

        for i = 1, #files do
            local fileName = files[i]
            if not currentFiles[fileName] then continue end

            return vg.load.file(fileName, path, currentFiles[fileName])
        end
    end

    function addonInit(directory, file)
        local database = getAddonInfo(directory, databaseFile, file)
        local info = getAddonInfo(directory, infoFile, file)

        local addonMeta = registerAddon(info)
        if not addonMeta.enabled then return end

        addons[addonMeta.name] = addonMeta

        addonMeta:Print('Loaded!')
        addonMeta:SetupProvider(database)

        if file then
            vg.load.file(file, directory .. '/')
        else
            vg.loadPluginFiles(directory)
            vg.loadEntities(directory)
        end
    end

    function loadAddons(directory)
        local files, directories = find(directory .. '/*', 'LUA')

        for i = 1, #files do
            local fileName = files[i]

            addonInit(directory, fileName)
        end

        for i = 1, #directories do
            local directoryName = directories[i]

            addonInit(directory .. '/' .. directoryName)
        end
    end
end

function vg.getAddon(id)
    return addons[id]
end

vg.addons = addons
vg.getAddonMeta = getAddonMeta

vg.loadAddons = loadAddons
vg.registerAddon = registerAddon
vg.addonInit = addonInit
vg.getAddonInfo = getAddonInfo

