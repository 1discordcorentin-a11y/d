-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/extensions/text_cl.lua
local setFont = surface.SetFont
local getTextSize = surface.GetTextSize

function vg.getTextSize(text, font)
    setFont(font)

    return getTextSize(text)
end

