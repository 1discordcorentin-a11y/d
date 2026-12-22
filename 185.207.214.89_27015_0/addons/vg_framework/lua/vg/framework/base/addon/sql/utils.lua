-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/addon/sql/utils.lua
local utils = {}

local nullFunc = function() 
end

utils.nullFunc = nullFunc

local sub = string.sub
local len = string.len

function utils.setNullable(str)
    local strLen = len(str)
    if str[strLen] == "?" then
        return sub(str, 1, -2)
    end

    return str .. " NOT NULL"
end

function utils.paramParse(providerData, param)
    param = sub(param, 2)
    
    local alies = providerData:Alies()
    param = alies[param] or param

    return param
end

function utils.updateFilter(data)
    data.where = nil
    data.callback = nil

    return data
end

function utils.combine(a, b)
    for k, v in next, b or {} do
        a[#a + 1] = v
    end

    return a
end

local concat = table.concat

function utils.selectFilter(data)
    return data and concat(data, ", ") or "*"
end

function utils.queryGetValues(data)
    if not data then return end

    local out = {}
    for _, v in next, data do
        out[#out + 1] = v
    end

    return out
end

vg.database.utils = utils
