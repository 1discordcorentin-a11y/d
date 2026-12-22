-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/fonts_cl.lua
local fontsCache = {}

local FIGMA_RATE = 2

local createFont = surface.CreateFont
local match = string.match
local format = string.format

function vg.font(family, weight, size, blur)
    blur = blur or 0

    local cacheKey = format("%s.%s.%d.%d", family, weight, size, blur)
    local stored = fontsCache[cacheKey]
    if stored then
        return stored
    end

    size = size + FIGMA_RATE
    family = family .. ' ' .. weight

    local name = format("vg.font.%d.%s.%d", size, family, blur)
    createFont(name, {
        font = family,
        weight = 500,
        size = vg.screenScale(size),
        extended = true,
        blursize = blur
    })

    fontsCache[cacheKey] = name

    return name
end

hook.Add('OnScreenSizeChanged', 'vg.dropFonts', function()
    fontsCache = {}
end)
