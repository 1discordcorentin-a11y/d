-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/addon/sql/providers/mysql.lua
---@class db.provider
---@field Connect fun(self, config, callback):table?
---@field Query fun(self, q, data, onSuccess, onError):table
---@field Alies fun(self):table
---@field private db table
local MYSQL = {}

function MYSQL:Connect(config, callback)
    if not util.IsBinaryModuleInstalled("mysqloo") then
        if callback then callback(false) end

        return
    end

    require("mysqloo")

    local db = mysqloo.connect(
        config.hostname,
        config.user,
        config.password,
        config.database,
        config.port
    )

    db:connect()

    function db:onConnected()
        if not callback then
            return
        end

        callback(true)
    end

    function db:onDisconnected()
        if not callback then
            return
        end

        callback(false)
    end

    self.db = db

    return self.db
end

local typesFunctions = {
    boolean = function(query, pos, value)
        query:setBoolean(pos, value)
    end,
    string = function(query, pos, value)
        query:setString(pos, value)
    end,
    number = function(query, pos, value)
        query:setNumber(pos, value)
    end,
}

function MYSQL:Query(query, data, onSuccess, onError)
    local preparedQuery = self.db:prepare(query)

    function preparedQuery:onSuccess(data)
        if not onSuccess then
            return
        end

        onSuccess(data)
    end

    function preparedQuery:onError(err)
        if not onError then
            return
        end

        onError(err)
    end

    for k, v in next, data or {} do
        local type = type(v)
        local typeFunc = typesFunctions[type]

        if typeFunc then
            typeFunc(preparedQuery, k, v)
        else
            preparedQuery:setString(k, v)
        end
    end

    preparedQuery:start()

    return preparedQuery
end

function MYSQL:Alies()
    return {
        id = "primary key",
        uid = "unique",
        autoincrement = "auto_increment",

        primary_key = "primary key",
    }
end

local db = vg.database
db.providers.mysql = MYSQL
