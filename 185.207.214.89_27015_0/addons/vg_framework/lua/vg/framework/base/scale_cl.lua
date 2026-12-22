-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/scale_cl.lua
local scrW, scrH = ScrW(), ScrH()

local cache = {}
local round = math.Round

local function cacheValue(value, scale)
    local fullSize = scale == scrW and 1920 or 1080
    local newValue = round(value / fullSize * scale)

    cache[value] = newValue

    return newValue
end

local function sizeW(value)
    if cache[value] then
        return cache[value]
    end

    return cacheValue(value, scrW)
end

local function sizeH(value)
    if cache[value] then
        return cache[value]
    end

    return cacheValue(value, scrH)
end

local scaleFunc = sizeW(5) > sizeH(5) and sizeH or sizeW

function vg.screenScale(value)
    return scaleFunc(value)
end

---@param w number
---@param h? number
---@return number
---@return number
function vg.size(w, h)
    return scaleFunc(w), scaleFunc(h or w)
end

hook.Add('OnScreenSizeChanged', 'vg.screenScaleUpdating', function(_, _, newScrW, newScrH)
    scrW, scrH = newScrW, newScrH

    cache = {}
    scaleFunc = sizeW(5) > sizeH(5) and sizeW or sizeH
end)

timer.Create('screenScale.collectGarbage', 100, 0, function()
    cache = {}
end)
