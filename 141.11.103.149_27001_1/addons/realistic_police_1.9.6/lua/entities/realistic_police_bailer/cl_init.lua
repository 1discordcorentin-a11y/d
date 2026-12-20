-- oink.industries
-- lua source: addons/realistic_police_1.9.6/lua/entities/realistic_police_bailer/cl_init.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: 1.9.6 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0a0c4b63763c6e2371636b05178eeeea74bd9af5300d20527dfb3b5fb1057670
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0a44959cdfc90fd50eb394e27e47f1a3ee73aa3103c6127417360e260f42f9bc
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0ac1303276eb2ecb75b2cc404b27ca3e7a42ac865721061dd7a7545c2af2ab46
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- b3d4dfc5dda1a7be6386a1784a569443ebda3730acf3be1b1261c15969ffa28b

function ENT:Draw()
	self:DrawModel()
	local pos = self:GetPos()
	local ang = self:GetAngles()
	ang:RotateAroundAxis(ang:Up(), 0)
	ang:RotateAroundAxis(ang:Forward(), 85)	
	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) < 200 ^ 2 then
		cam.Start3D2D(pos + ang:Up()*0, Angle(0, LocalPlayer():EyeAngles().y-90, 90), 0.025)
			draw.SimpleTextOutlined(Realistic_Police.BailerName, "rpt_font_22", -50, -3000, Realistic_Police.Colors["white"] , TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 0, Realistic_Police.Colors["white"] );		
		cam.End3D2D()
	end 
end 

