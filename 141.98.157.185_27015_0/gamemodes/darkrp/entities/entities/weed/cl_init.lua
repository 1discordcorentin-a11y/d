-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/weed/cl_init.lua
include( 'shared.lua' )

local color_white = Color(255, 255, 255)
local color_black = Color(0, 0, 0)

function ENT:Draw()
	self:DrawModel()

	local amount = self:GetAmount()
	if amount <= 1 then return end

	local pos = self:GetPos()
	local distance = pos:Distance(LocalPlayer():GetPos())
	if distance > 400 then return end

	color_white.a = 400 - distance
	color_black.a = 400 - distance

	local ang = LocalPlayer():EyeAngles()
	local min, max = self:GetModelBounds()
	cam.Start3D2D(pos + ang:Up() * (max.z + 10), Angle(0, ang.y - 90, 70), 0.1)
		draw.SimpleTextOutlined("x" .. amount, "npc_overhead", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_LEFT, 1, color_black)
	cam.End3D2D()
end

