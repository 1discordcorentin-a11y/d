-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/toll/cl_init.lua
include "shared.lua"

local black = Color(0, 0, 0)
local green = Color(50, 150, 50)

function ENT:Draw()
	self:DrawModel()
	local ang = self:GetAngles()

	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)
	local drawFunc
	local owner = self:CPPIGetOwner()
	if self:GetInUse() then
		drawFunc = function()
			draw.SimpleTextOutlined("ENTER", "GModToolName", 0, -40, green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
		end
	else
		drawFunc = function()
			draw.RoundedBox(0, -350, -125, 700, 230, black)
			draw.SimpleText(((IsValid(owner) and owner:IsPlayer()) and self:CPPIGetOwner():Nick() or "Someone") .. "'s Toll", "GModToolName", 0, -120, color_white, TEXT_ALIGN_CENTER)
			draw.SimpleText("Press E to pay fee", "GModToolName", 0, -55, color_white, TEXT_ALIGN_CENTER)
			draw.SimpleText("£" .. self:GetCost() , "GModToolName", 0, 20, green, TEXT_ALIGN_CENTER)
		end
	end

	cam.Start3D2D(self:GetPos() + ang:Up() * 0.65, ang, 0.1)
		drawFunc()
	cam.End3D2D()

	ang:RotateAroundAxis(ang:Up(), 180)
	ang:RotateAroundAxis(ang:Forward(), 180)
	cam.Start3D2D(self:GetPos() + ang:Up() * 1.2, ang, 0.1)
		drawFunc()
	cam.End3D2D()
end
