-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/panel_cl.lua
local PANEL = FindMetaTable('Panel')

function PANEL:Margin(x, y, x2, y2)
    self:DockMargin(x or 0, y or 0, x2 or 0, y2 or 0) 
end

function PANEL:Padding(x, y, x2, y2)
    self:DockPadding(x, y or x, x2 or x, y2 or x) 
end

function PANEL:SetGap(gap)
    local dockType = self:GetDock()

    local margins = {
        [TOP] = {0, 0, 0, gap},
        [LEFT] = {0, 0, gap},
        [BOTTOM] = {0, gap},
        [RIGHT] = {gap},
    }

    self:Margin(unpack(margins[dockType]))
end
