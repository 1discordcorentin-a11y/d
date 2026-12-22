-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/wrap_cl.lua
local getTextSize = vg.getTextSize
local explode = string.Explode

function vg.wrap(font, text, width)
    local space = getTextSize(' ', font)
    local result = {}
    local cur = ''
    local wide = 0

    local lines = explode('\n', text)
    for i = 1, #lines do
        local line = lines[i]

        local words = explode(' ', line, false)
        for i = 1, #words do
            local word = words[i]
            local wordWide = getTextSize(word, font)

            if wide + wordWide >= width then
                result[#result + 1] = cur
                cur = word .. ' '
                wide = wordWide + space
            else
                cur = cur .. word .. ' '
                wide = wide + wordWide + space
            end
        end

        result[#result + 1] = cur
        cur = ''
        wide = 0
    end

    if cur ~= '' then
        result[#result + 1] = cur
    end

    return result
end

