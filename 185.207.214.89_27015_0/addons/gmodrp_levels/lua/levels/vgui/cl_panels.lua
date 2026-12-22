-- oink.industries
-- lua source: addons/gmodrp_levels/lua/levels/vgui/cl_panels.lua
local config = LEVELS.config
local colors, materials = config.colors, config.materials

---@class Levels.ui.back:Panel
local back = {}

function back:Init()

end

function back:Paint(w, h)
    local border_radius = h / 2

    RNDX.Draw(border_radius, 0, 0, w, h, colors.background, RNDX.SHAPE_CIRCLE)
    RNDX.DrawOutlined(border_radius, 0, 0, w, h, colors.border, 1, RNDX.SHAPE_CIRCLE)
end

vgui.Register('levels.back', back, 'EditablePanel')

