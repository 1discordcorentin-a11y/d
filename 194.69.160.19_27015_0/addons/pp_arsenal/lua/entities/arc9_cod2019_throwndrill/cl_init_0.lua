-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/arc9_cod2019_throwndrill/cl_init.lua
include("shared.lua")

function ENT:Draw()
   self:DrawModel()
   self:DrawShadow(false)
end
