-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/materials.lua
local cacheMaterials = {}

local match = string.match
local Material = Material

function vg.material(name)
    local stored = cacheMaterials[name]
    if stored then 
        return stored 
    end

    local path, mat = match(name, '(.*)/(.*)')
    local currentMaterial = WebMaterial('vorngames/' .. path .. '/' .. mat .. '.png')

    cacheMaterials[name] = currentMaterial

    return currentMaterial
end

if CLIENT then
    local RNDX = vg.RNDX
    local drawTexture = RNDX.DrawTexture

    local function getCacheTexture(material)
        return material:GetTexture('$basetexture')
    end

    local function drawMaterial(mat, x, y, w, h, color)
        color = color or color_white

        local texture = getCacheTexture(mat)

        render.PushFilterMag(TEXFILTER.ANISOTROPIC)
	    render.PushFilterMin(TEXFILTER.ANISOTROPIC)
            drawTexture(0, x, y, w, h, color, texture)
        render.PopFilterMag()
        render.PopFilterMin()
    end

    local stored = {}
    local expectation = {}

    local function drawImage(url, x, y, w, h, color)
        color = color or color_white

        if not stored[url] then
            if expectation[url] then return end
            expectation[url] = true

            vg.PIXEL.GetImage(url, function(mat)
                stored[url] = mat
                expectation[url] = nil
            end)

            return
        end

        drawMaterial(stored[url], x, y, w, h, color)
    end

    local setMaterial = surface.SetMaterial
    local setDrawColor = surface.SetDrawColor
    local drawTexturedRectRotated = surface.DrawTexturedRectRotated
    
    local function drawMaterialRotated(mat, x, y, w, h, color, angle)
        color = color or color_white

        setMaterial(mat)
        setDrawColor(color)
        drawTexturedRectRotated(x, y, w, h, angle)
    end

    vg.texture = getCacheTexture
    vg.drawImage = drawImage
    vg.drawMaterial = drawMaterial
    vg.drawMaterialRotated = drawMaterialRotated
end

