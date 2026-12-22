-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/territory/!meta.lua
local gangs = vg.addons.gangs
local config = gangs.config

gangs.territory = gangs.territory or {}
gangs.territory.list = gangs.territory.list or {}

local TERRITORY = {}
TERRITORY.__index = TERRITORY

gangs.territory.meta = TERRITORY

local sub, upper = string.sub, string.upper

local fields = { 'id', 'name', 'color', 'points', 'income', 'owner', 'capturedAt', 'flag' }

for _, field in ipairs(fields) do
    local cap = upper(sub(field, 1, 1)) .. sub(field, 2)

    TERRITORY['Get' .. cap] = function(self)
        return self[field]
    end

    TERRITORY['Set' .. cap] = function(self, value)
        self[field] = value

        return self
    end
end

function gangs.territory.new(data)
    data.points = data.points or {}
    data.color = data.color or config.territory.color
    data.income = data.income or config.territory.defaultIncome
    data.fails = {}
    data.rewards = {}

    return setmetatable(data, TERRITORY)
end

function gangs.territory.get(id)
    return gangs.territory.list[id]
end

function TERRITORY:GetFlagPos()
    local flag = self.flag
    if flag then
        return Vector(flag.x, flag.y, flag.z)
    end

    local center = self:GetCenter()
    center.z = self:GetMinZ()

    return center
end

function TERRITORY:GetCenter()
    local points = self.points
    local count = #points

    if count == 0 then return Vector() end

    local x, y, z = 0, 0, 0
    for i = 1, count do
        local point = points[i]

        x = x + point.x
        y = y + point.y
        z = z + point.z
    end

    return Vector(x / count, y / count, z / count)
end

function TERRITORY:GetMinZ()
    local min

    for i = 1, #self.points do
        local z = self.points[i].z
        if not min or z < min then
            min = z
        end
    end

    return min or 0
end

function TERRITORY:IsInside(pos)
    local points = self.points

    local count = #points
    if count < 3 then return false end

    local minZ = self:GetMinZ()
    if pos.z < minZ - 96 or pos.z > minZ + config.territory.wallHeight + 128 then return false end

    local inside = false
    local j = count

    for i = 1, count do
        local pi = points[i]
        local pj = points[j]

        if (pi.y > pos.y) ~= (pj.y > pos.y) and pos.x < (pj.x - pi.x) * (pos.y - pi.y) / (pj.y - pi.y) + pi.x then
            inside = not inside
        end

        j = i
    end

    return inside
end

function gangs.territory.worldToMap(pos, w, h)
    local map = config.territory.map
    local topLeft = map.topLeft
    local bottomRight = map.bottomRight

    local u = (pos.x - topLeft.x) / (bottomRight.x - topLeft.x)
    local v = (pos.y - topLeft.y) / (bottomRight.y - topLeft.y)

    local crop = map.crop
    if crop then
        u = (u * map.sourceSize.x - crop.x) / crop.width
        v = (v * map.sourceSize.y - crop.y) / crop.height
    end

    return u * w, v * h
end

function TERRITORY:GetOwnerGang()
    if not self.owner then return end

    return gangs.getGang(self.owner)
end

function TERRITORY:GetColor()
    local gang = self:GetOwnerGang()

    if gang then
        return gang:GetColor()
    end

    return self.color
end

function TERRITORY:GetData()
    return {
        id = self.id,
        name = self.name,
        color = self.color,
        points = self.points,
        income = self.income,
        owner = self.owner,
        capturedAt = self.capturedAt,
        flag = self.flag,
    }
end

