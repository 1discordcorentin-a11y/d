-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/addon/sql/providers/sqlite.lua
---@class db.provider
---@field Connect fun(self, config, callback):table?
---@field Query fun(self, q, data, onSuccess, onError): table
---@field Alies fun(self):table
---@field private PrepareQuery fun(self, q, data):string
local SQLITE = {}

function SQLITE:Connect(_, callback)
    if callback then
        callback(true)
    end
end

local gsub = string.gsub

function SQLITE:PrepareQuery(query, data)
    data = data or {}

    local index = 0

    return (gsub(query, "%?", function()
        index = index + 1

        local value = data[index]
        if value == nil then return end

        return sql.SQLStr(value)
    end))
end

function SQLITE:Query(query, data, onSuccess, onError)
    local args = self:PrepareQuery(query, data)
    local responce = sql.Query(args) or {}

    if responce then
        if onSuccess then
            onSuccess(responce)
        end
    else
        if onError then
            onError(responce)
        end
    end

    return responce
end

function SQLITE:Alies()
    return {
        id = "primary key",
        uid = "unique",
        autoincrement = "autoincrement",

        primary_key = "primary key",
    }
end

local db = vg.database
db.providers.sqlite = SQLITE
