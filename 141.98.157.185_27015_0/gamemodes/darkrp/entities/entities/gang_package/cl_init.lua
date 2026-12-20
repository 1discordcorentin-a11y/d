-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/gang_package/cl_init.lua
include("shared.lua")

local convar = GetConVar("cg_thirdperson")

function ENT:Draw()
	if LocalPlayer():GetNetVar("carrying") && LocalPlayer():GetNetVar("carrying") == self && !convar:GetBool() then return end
	self:DrawModel()
	if self:GetPos():DistToSqr(LocalPlayer():GetPos()) > 20000 then return end
	Hints.AddEnt(self)
end

