-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/addon/utils/entity_load.lua
local function server(path)
	if SERVER then include(path) end
end

local function client(path)
	if SERVER then AddCSLuaFile(path) end
	if CLIENT then include(path) end
end

local function shared(path)
    if SERVER then AddCSLuaFile(path) end
    
	include(path)
end

local loadEntities do
    local copy, insert = table.Copy, table.insert
    local find = file.Find

    local match = string.match

    local identify_shit = {
        ['cl_init.lua'] = client,
        ['init.lua'] = server,
        ['shared.lua'] = shared,
    }

    function loadEntities(path, key, func, data)
        local files, folders = find(path .. '/*', 'LUA')
        local temp = {}

        for _, folder in ipairs(folders) do
            local class = folder
            data.ClassName = class

            _G[key] = copy(data)

            local files, folders = find(path .. '/' .. folder .. '/*', 'LUA')

            for _, filename in ipairs(files) do
                if identify_shit[filename] then
                    identify_shit[filename](path .. '/' .. folder .. '/' .. filename)
                end
            end

            insert(temp, _G[key])

            _G[key] = nil
        end

        for _, file in ipairs(files) do
            local class = match(file, '([%w_]*).lua')

            data.ClassName = class
            _G[key] = copy(data)

            shared(path .. file)

            insert(temp, _G[key])

            _G[key] = nil
        end

        if not temp[1] then return end

        for _, object in ipairs(temp) do
            func(object, object.ClassName)
        end
    end
end

vg.loadEntities = function(path)
    loadEntities(path .. '/entities', 'ENT', scripted_ents.Register, {
        Type = 'anim',
        Base = 'base_gmodentity',
        Spawnable = true
    })

    loadEntities(path .. '/weapons', 'SWEP', weapons.Register, {
        Primary = {},
        Secondary = {},
        Base = 'weapon_base'
    })
end
