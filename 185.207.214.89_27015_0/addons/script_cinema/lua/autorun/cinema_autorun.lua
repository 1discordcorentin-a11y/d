-- oink.industries
-- lua source: addons/script_cinema/lua/autorun/cinema_autorun.lua
CINEMA = CINEMA or {}

local CONFIG_DIR = 'cinema/config'

local function loadConfig()
    local files = file.Find(CONFIG_DIR .. '/*.lua', 'LUA')
    for _, f in ipairs(files) do
        AddCSLuaFile(CONFIG_DIR .. '/' .. f)
    end

    local cfg = {}

    local mapPath = CONFIG_DIR .. '/' .. game.GetMap() .. '.lua'
    if file.Exists(mapPath, 'LUA') then
        local override = include(mapPath)

        if istable(override) then
            for k, v in pairs(override) do 
                cfg[k] = v 
            end
        end
    end

    CINEMA.config = cfg
end

local function loadFile(path)
    if path:EndsWith('_sv.lua') then
        if SERVER then include(path) end
    elseif path:EndsWith('_cl.lua') then
        if SERVER then AddCSLuaFile(path) else include(path) end
    else
        AddCSLuaFile(path)
        include(path)
    end
end

local function loadDir(dir)
    local files, dirs = file.Find(dir .. '/*', 'LUA')

    for _, f in ipairs(files) do
        if f:EndsWith('.lua') then loadFile(dir .. '/' .. f) end
    end

    for _, d in ipairs(dirs) do
        local sub = dir .. '/' .. d
        if sub ~= CONFIG_DIR then loadDir(sub) end
    end
end

loadConfig()
loadDir('cinema')
