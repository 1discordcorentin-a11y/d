-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/addon/sql/classes/model.lua
local db = vg.database

---@enum db.model.templates
local enums = {
    COLUMN_T = "`%s` %s",

    CREATE_TABLE_T = "CREATE TABLE IF NOT EXISTS `%s` (\n",
    CLOSE_QUERY_T = "\n)",
    PRIMARY_KEY_T = "\t\tPRIMARY KEY(%s),",

    COLUMN_PARSED_T = "\t%s,\n",

    SKIP_CONSTRAINTS = { primary_keys = true },
}

local concat = table.concat
local format = string.format

---@class db.model
---@field modelID string
local model = {}
model.__index = model

function model.new(id, res, addon)
    local obj = { modelID = id, data = res, provider = addon:GetProviderData() }
    setmetatable(obj, model)

    return obj
end

function model:ParseColumnParams(key, line)
    local params = {}

    for param in line:gmatch("%S+") do
        if param:sub(1, 1) == "@" then
            param = db.utils.paramParse(self.provider, param)
        end

        params[#params + 1] = param:upper()
    end

    local type = db.utils.setNullable(params[1])

    params[1] = type

    return format(enums.COLUMN_T, key, concat(params, " "))
end

function model:ParseCreateTable()
    local modelID, data = self.modelID, self.data
    local columns = {}

    for key, line in pairs(data) do
        if enums.SKIP_CONSTRAINTS[key] then
            continue
        end

        columns[#columns + 1] =
            format(enums.COLUMN_PARSED_T, self:ParseColumnParams(key, line))
    end

    if data.primary_keys then
        columns[#columns + 1] =
            format(enums.PRIMARY_KEY_T, concat(data.primary_keys, ", ")):sub(1, -2)
    else
        columns[#columns] = columns[#columns]:sub(1, -3)
    end

    return format(enums.CREATE_TABLE_T, modelID)
        .. concat(columns, "")
        .. enums.CLOSE_QUERY_T
end

---@param query string
---@param data {}?
---@param onSucces? function
---@param onError? function
function model:Query(query, data, onSucces, onError)
    local provider = self.provider

    return provider:Query(query, data, onSucces, onError)
end

---@param data {}
---@param callback? function
---@return db.model
function model:Insert(data, callback)
    local query = db.queryClass.New()
        :Insert(self.modelID, data)
        :GetQuery()

    self:Query(query, db.utils.queryGetValues(data), callback)

    return self
end

---@param data? {}
---@param selectData? {}
---@return db.promise
function model:Select(data, selectData)
    data = data or {}

    local query
    if not data or not next(data) then
        query = format("SELECT * FROM `%s`", self.modelID)
    else
        query = db.queryClass.New("select")
            :Add(db.utils.selectFilter(selectData))
            :From(self.modelID)
            :Where(data.where or data)
            :GetQuery()
    end

    return db.promise(function(promise)
        self:Query(query, db.utils.queryGetValues(data), function(res)
            if not res or not next(res) then
                promise:Reject()
                return
            end

            promise:Resolve(res)
        end)
    end)
end

---@param data {}
---@param whereData? {}
---@param callback? function
---@return db.model
function model:Update(whereData, data, callback)
    data = data or {}
    whereData = whereData or {}

    callback = callback or db.utils.nullFunc

    local updateQuery = db.utils.queryGetValues

    local query = db.queryClass
        .New("update")
        :Add(self.modelID)
        :Update(data)
        :Where(whereData)
        :GetQuery()

    local values = db.utils.combine(updateQuery(data), updateQuery(whereData))
    self:Query(query, values, data.callback or callback)

    return self
end

---@param data {}
---@param callback? function
---@return db.model
function model:Delete(data, callback)
    data = data or {}
    callback = callback or db.utils.nullFunc

    local query = db.queryClass
        .New("delete")
        :From(self.modelID)
        :Where(data)
        :GetQuery()

    self:Query(query, db.utils.queryGetValues(data), callback)

    return self
end

---@param data {}
---@param callback? function
---@return db.model
function model:Replace(data, callback)
    callback = callback or db.utils.nullFunc

    local query = db.queryClass
        .New()
        :Replace(self.modelID, data)
        :GetQuery()

    self:Query(query, db.utils.queryGetValues(data), callback)

    return self
end

db.model = model
