-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/colors.lua
local floor = math.floor

local cache = {}
local alphaCache = {}
local hexCache = {}

local cacheColor
do
    local lshift = bit.lshift
    local rshift = bit.rshift
    local band = bit.band

    function cacheColor(colorInt, alpha)
        local key = lshift(colorInt, 8) + alpha

        local stored = cache[key]
        if stored then
            return stored
        end

        local r = band(rshift(colorInt, 16), 0xFF)
        local g = band(rshift(colorInt, 8), 0xFF)
        local b = band(colorInt, 0xFF)

        local color = Color(r, g, b, alpha)
        cache[key] = color

        return color
    end
end

local color
do
    local tonumber = tonumber

    function color(hexColor, alpha)
        local colorInt = hexCache[hexColor]
        if not colorInt then
            colorInt = tonumber(hexColor, 16)
            hexCache[hexColor] = colorInt
        end

        local currentAlpha = alpha and floor(alpha * 2.55) or 255
        return cacheColor(colorInt, currentAlpha)
    end
end

local colorToHex
do
    local format = string.format

    function colorToHex(color)
        return format('%02X%02X%02X', color.r or 0, color.g or 0, color.b or 0)
    end
end

local colorLerp
do
    local function copyColor(color)
        return Color(color.r, color.g, color.b, color.a)
    end

    function colorLerp(from, to, fraction)
        return copyColor(from):Lerp(to, fraction or engine.TickInterval() * 2)
    end
end

vg.color = color
vg.colorToHex = colorToHex
vg.colorLerp = colorLerp
