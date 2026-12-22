-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/utils_cl.lua
local function updateValue(panel, key, value)
    panel[key] = value

    local children = panel:GetChildren()
    for _, child in ipairs(children) do
        updateValue(child, key, value)
    end
end

vg.updatePanelValue = updateValue
