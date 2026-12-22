-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/accessor_cl.lua
local accessor = {}

local defaultGetter, defaultSetter do
    function defaultGetter(self, field)
        return self[field]
    end

    function defaultSetter(self, field, value)
        self[field] = value
    end
end

local sub = string.sub
local upper = string.upper

function accessor.create(obj, field, data)
    local setFunc = data and data.set or defaultSetter
    local getFunc = data and data.get or defaultGetter

    local capField = upper(sub(field, 1, 1)) .. sub(field, 2)

    if data and data.default then
        obj[field] = data.default
    end

    obj["Get" .. capField] = function(self)
        return getFunc(self, field)
    end

    obj["Set" .. capField] = function(self, ...)
        if not data or (data and not data.set and not data.get and data.default) then
            setFunc(self, field, value)
        else
            setFunc(self, ...)
        end

        return self
    end
end

function accessor.simple(obj, field, default)
    local capField = upper(sub(field, 1, 1)) .. sub(field, 2)

    obj[field] = default

    obj['Get' .. capField] = function(self)
        return self[field]
    end

    obj['Set' .. capField] = function(self, value)
        self[field] = value

        return self
    end

    return obj
end

vg.accessor = accessor
