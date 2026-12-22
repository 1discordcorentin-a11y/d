-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/grid_cl.lua
local PANEL = {}

vg.accessor.simple(PANEL, 'columns', 0)

function PANEL:SetSpace(x, y)
    self:SetSpaceX(x)
    self:SetSpaceY(y)
end

function PANEL:RecalculateLayout(w, h)
    local columns = self:GetColumns()
    local spaceX = self:GetSpaceX()

    local size = (w - ((columns - 1) * spaceX)) / columns

    local childrens = self:GetChildren()
    for _, item in ipairs(childrens) do
        item:SetWide(size)
    end
end

function PANEL:OnSizeChanged(w, h)
    self:RecalculateLayout(w, h)
end

vgui.Register('vg.grid', PANEL, 'DIconLayout')
