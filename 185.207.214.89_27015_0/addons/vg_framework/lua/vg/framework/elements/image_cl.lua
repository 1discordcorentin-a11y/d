-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/elements/image_cl.lua
local PANEL = {}

local DEFAULT_MATERIAL = Material("icon16/user.png")

function PANEL:Init()
    self.color = color_white
    self.material = DEFAULT_MATERIAL
end

function PANEL:SetMaterial(material)
    self.material = material
end

function PANEL:SetColor(color)
    self.color = color
end

function PANEL:Paint(w, h)
    vg.drawMaterial(self.material, 0, 0, w, h, self.color)
end

vgui.Register("vg.image", PANEL)

