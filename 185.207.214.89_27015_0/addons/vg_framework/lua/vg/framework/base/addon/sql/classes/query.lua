-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/addon/sql/classes/query.lua
local db = vg.database

local QUERY_FROM_T = "FROM %s"
local QUERY_WHERE_T = "WHERE %s"

local INSERT_QUERY_T = "INSERT INTO `%s` (%s) VALUES (%s)"
local concat, next = table.concat, next

local format = string.format

---@class db.query
---@field private query string
local query = {}
query.__index = query

function query.New(str)
    return setmetatable({ query = str or "" }, query)
end

function query:GetQuery()
    return self.query
end

function query:Add(val)
    -- format is so slowly
    self.query = self.query .. " " .. val
    return self
end

function query:From(modelID)
    local formattedQuery = format(QUERY_FROM_T, modelID)

    return self:Add(formattedQuery)
end

---Adds WHERE clause to the query.
---@param conditions table
---@return db.query
function query:Where(conditions)
    if not conditions then
        return self
    end

    local whereParts = {}
    for k, v in next, conditions do
        whereParts[#whereParts + 1] = format("%s = ?", k, v)
    end

    local formattedQuery = format(QUERY_WHERE_T, concat(whereParts, " AND "))

    return self:Add(formattedQuery)
end

---Updates existing model.
---@param conditions table
---@return db.query
function query:Update(conditions)
    local setParts = {}

    for k, v in next, conditions do
        setParts[#setParts + 1] = format("%s = ?", k, v)
    end

    return self:Add("SET " .. concat(setParts, ", "))
end

function query:Replace(tableName, data)
    local keys, placeholders = {}, {}

    for k in pairs(data) do
        keys[#keys + 1] = "`" .. k .. "`"
        placeholders[#placeholders + 1] = "?"
    end

    self.query = string.format(
        "REPLACE INTO `%s` (%s) VALUES (%s)",
        tableName,
        table.concat(keys, ", "),
        table.concat(placeholders, ", ")
    )

    return self
end

---Updates existing model with specified conditions.
---@param modelID string|nil
---@param data table
---@return db.query
function query:Insert(modelID, data)
    local columns, values = {}, {}

    for col in next, data do
        columns[#columns + 1] = col
        values[#values + 1] = "?"
    end

    local formattedQuery = format(INSERT_QUERY_T, modelID, concat(columns, ", "), concat(values, ", "))
    return self:Add(formattedQuery)
end

db.queryClass = query
