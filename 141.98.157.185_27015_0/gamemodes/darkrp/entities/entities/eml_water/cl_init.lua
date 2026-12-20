-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/eml_water/cl_init.lua
include("shared.lua")

function ENT:Initialize()	

end

function ENT:Draw()
	self:DrawModel()
	
	local pos = self:GetPos()
	local ang = self:GetAngles()

	local waterColor = EML_Water_Color
	
	if (self:GetAmount() >0) then
		waterColor = EML_Water_Color
	else
		waterColor = Color(100, 100, 100, 255)
	end
	
	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)	
	if LocalPlayer():GetPos():Distance(self:GetPos()) < EML_DrawDistance then
		cam.Start3D2D(pos+ang:Up()*3.25, ang, 0.06)
			draw.SimpleTextOutlined("Water", "methFont", 0, 0, waterColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(25, 25, 25, 100))
			draw.SimpleTextOutlined(""..self:GetAmount().."l", "methFont", 0, 24, waterColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(25, 25, 25, 100))
		cam.End3D2D()

	ang:RotateAroundAxis(ang:Up(), 0)
	ang:RotateAroundAxis(ang:Forward(), -90)
	ang:RotateAroundAxis(ang:Right(), 90)		
		cam.Start3D2D(pos+ang:Up()*3.25, ang, 0.1)
			surface.SetDrawColor(0, 0, 0, 200)
			surface.DrawRect(-96, -8, 152, 16)
			
			surface.SetDrawColor(EML_Water_Color)
			surface.DrawRect(-94, -6, math.Round(self:GetAmount()*148) / EML_Water_Amount, 12)
		cam.End3D2D()
	end
		
end
