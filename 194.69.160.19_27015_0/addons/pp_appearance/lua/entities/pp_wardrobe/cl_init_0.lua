-- oink.industries
-- lua source: addons/pp_appearance/lua/entities/pp_wardrobe/cl_init.lua
include("shared.lua")

if not PP or not PP.UI or not PP.UI.Loaded then include("darkrp/gamemode/core/bootstrap.lua").RequirePhase("ui") end

function ENT:Draw()
    self:DrawModel()
    local ui = PP and PP.UI and (PP.UI.Modern or PP.UI)
    local label = ui and ui.World and ui.World.ServiceLabel
    if label then label(self, "Armoire de tenues", "wardrobe") end
end

