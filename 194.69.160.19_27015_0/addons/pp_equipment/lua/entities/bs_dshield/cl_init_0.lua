-- oink.industries
-- lua source: addons/pp_equipment/lua/entities/bs_dshield/cl_init.lua
include("shared.lua")
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:Draw()
    if bshields and bshields.DrawWorld then bshields.DrawWorld(self) end
end

