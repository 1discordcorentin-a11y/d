-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/eml_spot/cl_init.lua
include("shared.lua")

function ENT:Initialize()	

end

function ENT:Draw()
	self:DrawModel()
	
	local pos = self:GetPos()
	local ang = self:GetAngles()
	local redpColor = Color(175, 0, 0, 255)
	local ciodineColor = Color(220, 134, 159, 255)
	
	local time = self:GetTime()
	local potTime = "Time: "..time.."s"
	
	if (self:GetStatus() == 0) then
		potTime = "Time: "..time.."s"
	elseif (self:GetStatus() == 1) then	
		potTime = "Ready! Use to extract!"
	end
	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)	
	if LocalPlayer():GetPos():Distance(self:GetPos()) < EML_DrawDistance then
		cam.Start3D2D(pos + ang:Up()*8, ang, 0.10)
			surface.SetDrawColor(Color(0, 0, 0, 200))
			surface.DrawRect(-64, -38, 128, 96)		
		cam.End3D2D()
		cam.Start3D2D(pos + ang:Up()*8, ang, 0.055)
			draw.SimpleTextOutlined("Crystal Meth", "methFont", 0, -56, Color(1, 241, 249, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(25, 25, 25, 100))
			draw.SimpleTextOutlined("______________", "methFont", 0, -54, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(25, 25, 25, 100))

			surface.SetDrawColor(Color(0, 0, 0, 200))
			surface.DrawRect(-104, -32, 204, 24)			
			surface.SetDrawColor(Color(1, 201, 209, 255))
			surface.DrawRect(-101.5, -30, math.Round((time*198)/self:GetMaxTime()), 20)	
			
			draw.SimpleTextOutlined("Ingredients", "methFont", -101, 8, Color(1, 241, 249, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color(25, 25, 25, 100))
			draw.SimpleTextOutlined("______________", "methFont", 0, 10, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(25, 25, 25, 100))

			if (self:GetRedP() ==0) then
				redpColor = Color(100, 100, 100, 255)
			else
				redpColor = Color(175, 0, 0, 255)
			end
			
			if (self:GetCiodine() ==0) then
				ciodineColor = Color(100, 100, 100, 255)
			else
				ciodineColor = Color(220, 134, 159, 255)
			end							
		cam.End3D2D()	
		cam.Start3D2D(pos + ang:Up()*8, ang, 0.040)		
			draw.SimpleTextOutlined("Red Phosphorus ("..self:GetRedP()..")", "methFont", -138, 50, redpColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color(25, 25, 25, 100))
			draw.SimpleTextOutlined("Crystallized Iodine ("..self:GetCiodine()..")", "methFont", -138, 80, ciodineColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color(25, 25, 25, 100))		
		cam.End3D2D()			
		cam.Start3D2D(pos + ang:Up()*8, ang, 0.035)		
			draw.SimpleTextOutlined(potTime, "methFont", -152, -32, Color(255, 255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color(25, 25, 25, 100))		
		cam.End3D2D()		
		
	end
end


