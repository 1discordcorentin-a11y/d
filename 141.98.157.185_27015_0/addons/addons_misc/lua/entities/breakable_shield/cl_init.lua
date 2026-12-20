-- oink.industries
-- lua source: addons/addons_misc/lua/entities/breakable_shield/cl_init.lua
include("shared.lua")

local textColor = Color(255, 255, 255, 230)
local outlineColor = Color(0, 0, 0, 230)

function ENT:Draw()
	self:DrawModel()

	local center = self:LocalToWorld(self:OBBCenter())
	if EyePos():DistToSqr(center) > 250000 then return end

	local text = self:GetShieldHealth() .. " HP"

	for _, side in ipairs({1, -1}) do
		local ang = self:GetAngles()
		if side == -1 then ang:RotateAroundAxis(ang:Up(), 180) end
		local pos = center + ang:Forward() * 3
		ang:RotateAroundAxis(ang:Up(), 90)
		ang:RotateAroundAxis(ang:Forward(), 90)
		cam.Start3D2D(pos, ang, 0.06)
			draw.SimpleTextOutlined(text, "dank_ui.large", 0, 0, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, outlineColor)
		cam.End3D2D()
	end
end

