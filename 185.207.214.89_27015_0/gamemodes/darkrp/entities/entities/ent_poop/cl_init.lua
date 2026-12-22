-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/ent_poop/cl_init.lua
include("shared.lua")

--[[---------------------------------------------------------
   Name: ENT:Draw()
---------------------------------------------------------]]
function ENT:Draw()
	if(EyePos():Distance(self:GetPos())<500)then
	self:DrawModel()
end
end
