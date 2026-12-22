-- oink.industries
-- lua source: addons/pp_communications/lua/entities/rd_defcon_console/cl_init.lua
include("shared.lua")

function ENT:Draw()
    self:DrawModel()
    if render.GetRenderTarget() ~= nil or self:GetPos():DistToSqr(EyePos()) > 550 * 550 then return end
    local defcon = RDV and RDV.DEFCON
    if defcon and defcon.DrawWorldConsoleStandby then defcon.DrawWorldConsoleStandby(self) end
end

