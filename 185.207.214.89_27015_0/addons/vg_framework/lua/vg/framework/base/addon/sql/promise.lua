-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/addon/sql/promise.lua
---@class db.promise
---@field Success? fun(...: any)
---@field Fail? fun(...: any)
local PROMISE = {}
PROMISE.__index = PROMISE

---@param onSuccess? fun(...: any)
---@return db.promise
function PROMISE:Then(onSuccess)
    self.Success = onSuccess
    return self
end

---@param onFail? fun(...: any)
---@return db.promise
function PROMISE:Catch(onFail)
    self.Fail = onFail
    return self
end

---@param ... any
function PROMISE:Resolve(...)
    if self.Success then
        self.Success(...)
    end
end

---@param ... any
function PROMISE:Reject(...)
    if self.Fail then
        self.Fail(...)
    end
end

---@param func? fun(promise: db.promise)
---@return db.promise
function vg.database.promise(func)
    local promise = setmetatable({}, PROMISE)

    if func then
        timer.Simple(0, function()
            func(promise)
        end)
    end

    return promise
end
