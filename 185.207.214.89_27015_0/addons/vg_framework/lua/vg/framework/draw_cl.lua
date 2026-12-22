-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/draw_cl.lua
local RNDX = vg.RNDX
local rndxDraw = RNDX.Draw

local function getFlag(id, value)
    return value and 0 or id
end

local currentDraw do
    local roundedBoxEx = vg.paint.roundedBoxes.roundedBoxEx

    local cachedMaterials = {}

    local function getCachedMaterial(rounded, x, y, w, h, leftTop, rightTop, rightBottom, leftBottom)
        local name = string.format('round.%d.%d.%d.%d.%d', rounded, x, y, w, h)
        
        local stored = cachedMaterials[name]
        if stored then
            return stored
        end

        local rect = RNDX().Rect(x, y, w, h):Rad(rounded):Color(color_white)
        
        local material = rect:GetMaterial()
        cachedMaterials[name] = material

        return material
    end

    timer.Create('clearMaterialsCache', 60, 0, function()
        cachedMaterials = {}
    end)

    local function currentDrawEx(rounded, x, y, w, h, colors, leftTop, rightTop, rightBottom, leftBottom)
        local isGradient = colors[4] ~= nil
        if isGradient then
            local mat = getCachedMaterial(rounded, x, y, w, h, leftTop, rightTop, rightBottom, leftBottom)

            return roundedBoxEx(rounded, x, y, w, h, colors, leftTop, rightTop, rightBottom, leftBottom, mat)
        end

        local flags = 0

        flags = flags + getFlag(RNDX.NO_TL, leftTop)
        flags = flags + getFlag(RNDX.NO_TR, rightTop)
        flags = flags + getFlag(RNDX.NO_BR, rightBottom)
        flags = flags + getFlag(RNDX.NO_BL, leftBottom)

        return rndxDraw(rounded, x, y, w, h, colors, flags)
    end

    function currentDraw(rounded, x, y, w, h, colors)
        return currentDrawEx(rounded, x, y, w, h, colors, true, true, true, true)
    end

    vg.roundedBox = currentDraw
    vg.roundedBoxEx = currentDrawEx
end

function vg.drawBlur(rounded, x, y, w, h, colors, intencity)
    RNDX().Rect(x, y, w, h)
        :Blur(intencity or 1)
        :Rad(rounded)
    :Draw()

    if colors then
        currentDraw(rounded, x, y, w, h, colors)
    end
end

local drawOutline = RNDX.DrawOutlined
vg.drawOutline = RNDX.DrawOutlined

function vg.drawOutlineEx(rounded, x, y, w, h, color, thickness, leftTop, rightTop, rightBottom, leftBottom)
    local flags = 0

    flags = flags + getFlag(RNDX.NO_TL, leftTop)
    flags = flags + getFlag(RNDX.NO_TR, rightTop)
    flags = flags + getFlag(RNDX.NO_BR, rightBottom)
    flags = flags + getFlag(RNDX.NO_BL, leftBottom)

    drawOutline(rounded, x, y, w, h, color, thickness, flags)
end

vg.drawCircle = vg.paint.circles.drawCircle
