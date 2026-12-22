-- oink.industries
-- lua source: addons/gmodrp_levels/lua/autorun/levels_load.lua
local function IncludeDir(path, priority)
    priority = priority or {}
    local f, d = file.Find(path .. '*', 'LUA')

    for file_name in pairs(priority) do
        local full_path = path .. file_name
        if file_name:StartsWith('cl_') then
            AddCSLuaFile(full_path)
            if CLIENT then
                include(full_path)
            end
        elseif file_name:StartsWith('sv_') then
            if SERVER then
                include(full_path)
            end
        else
            AddCSLuaFile(full_path)
            include(full_path)
        end
    end

    for k, v in ipairs(f) do
        if priority[v] then continue end

        if v:sub(1, 3) == 'sh_' then
            if SERVER then
                AddCSLuaFile(path .. v)
            end
            include(path .. v)
        elseif v:sub(1, 3) == 'cl_' then
            if SERVER then
                AddCSLuaFile(path .. v)
            else
                include(path .. v)
            end
        elseif v:sub(1, 3) == 'sv_' then
            if SERVER then
                include(path .. v)
            end
        end
    end

    for k, v in ipairs(d) do
        IncludeDir(path .. v .. '/')
    end
end

IncludeDir('levels/', {
    ['sh_levels.lua'] = true
})

