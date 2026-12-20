-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/cocaine_pack/cl_init.lua
include("shared.lua")

function ENT:Initialize()
end

function ENT:Draw()
	self:DrawModel()		
end		

local green = Color(220, 220, 220, 255)
local dark = Color(25, 25, 25, 100)

function ENT:Draw()
	self:DrawModel();
	
	local pos = self:GetPos()
	local ang = self:GetAngles()

	
	ang:RotateAroundAxis(ang:Up(), 90);
	ang:RotateAroundAxis(ang:Forward(), 90);	
	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) < 30000 then
		cam.Start3D2D(pos + ang:Up(), Angle(0, LocalPlayer():EyeAngles().y-90, 90), 0.1)
				draw.SimpleTextOutlined("Cocaine ("..self:GetAmount().." bricks)", "methFont", 8, -96, green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, dark);
		cam.End3D2D();
	end;
end;
