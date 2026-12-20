-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/portal/cl_init.lua
include("shared.lua")

local outline_color = Color(30, 30, 30, 250)

local dark_bg = Color(20,20,20,220)
local color_white = Color(255, 255, 255)

function ENT:Draw()
    self:DrawModel()

    local Pos = self:GetPos()
    local Ang = self:GetAngles()
	
	local dist = Pos:DistToSqr(LocalPlayer():GetPos())
	if (dist > 140000) then return end


    Ang:RotateAroundAxis(Ang:Right(), 90)
    Ang:RotateAroundAxis(Ang:Up(), 90)
    Ang:RotateAroundAxis(Ang:Forward(), 180)

    cam.Start3D2D(Pos + Ang:Up() * 10, Ang, 0.11)
		draw.SimpleTextOutlined("FFA Portal", "gang_credit_printer", -150, -600, color_white, nil, nil, 1, color_black)
    cam.End3D2D()
end
