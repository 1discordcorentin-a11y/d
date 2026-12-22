-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/ent_riotshield/cl_init.lua
include("shared.lua")

--[[---------------------------------------------------------
   Name: ENT:Draw()
---------------------------------------------------------]]
function ENT:Draw()
	if(EyePos():Distance(self:GetPos())<1500)then
	self:DrawModel()
end
end
