-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/addon/sql/providers/tmysql4.lua
---@class db.provider
---@field Connect fun(self, config, callback):table?
---@field Query fun(self, q, data, onSuccess, onError): table
---@field Alies fun(self):table
---@field private PrepareQuery fun(self, q, data):string
local TMYSQL = {}

function TMYSQL:Connect(config, callback)
    if not SERVER then
        if callback then callback(false) end

        return
    end

    if not util.IsBinaryModuleInstalled('tmysql4') then
        if callback then callback(false) end

        return
    end

    include('gmodrp/tmysql.lua')

    local db, err = tmysql.initialize(
        config.hostname,
        config.user,
        config.password,
        config.database,
        config.port
    )

    if not db then
        if callback then callback(false, err) end

        return
    end

    self.db = db

    -- Без этого клиентская кодировка по умолчанию не пропускает 4-байтовые символы (эмодзи в никах).
    if db.SetCharacterSet then
        db:SetCharacterSet('utf8mb4')
    end

    if callback then callback(true) end

    return self.db
end

local gsub = string.gsub

function TMYSQL:Escape(value)
    local valueType = type(value)

    if valueType == 'number' then
        return tostring(value)
    end

    if valueType == 'boolean' then
        return value and '1' or '0'
    end

    return "'" .. self.db:Escape(tostring(value)) .. "'"
end

function TMYSQL:PrepareQuery(query, data)
    data = data or {}

    local index = 0

    return (gsub(query, '%?', function()
        index = index + 1

        local value = data[index]
        if value == nil then return end

        return self:Escape(value)
    end))
end

function TMYSQL:Query(query, data, onSuccess, onError)
    if not self.db then
        if onError then onError('tmysql4 is not connected') end

        return
    end

    local prepared = self:PrepareQuery(query, data)

    self.db:Query(prepared, function(results)
        local result = results and results[1]

        if not result or not result.status then
            if onError then
                onError(result and result.error)
            end

            return
        end

        if onSuccess then
            onSuccess(result.data or {})
        end
    end)
end

function TMYSQL:Alies()
    return {
        id = 'primary key',
        uid = 'unique',
        autoincrement = 'auto_increment',

        primary_key = 'primary key',
    }
end

local db = vg.database
db.providers.tmysql4 = TMYSQL

