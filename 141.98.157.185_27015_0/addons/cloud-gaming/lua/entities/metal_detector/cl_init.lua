-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/metal_detector/cl_init.lua
include "shared.lua"

local colors = {
	[1] = color_black,
	[2] = Color(50, 200, 50),
	[3] = Color(200, 50, 50)
}

function ENT:Draw()
	self:DrawModel()

	local ang = self:GetAngles()

	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)

	cam.Start3D2D(self:GetPos() + ang:Up() * 0.65, ang, 0.1)
		draw.RoundedBox(0, -225, -606, 460, 144, colors[self:GetMode()])
	cam.End3D2D()
end
