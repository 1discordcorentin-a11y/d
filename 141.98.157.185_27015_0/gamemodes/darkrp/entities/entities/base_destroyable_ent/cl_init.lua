-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/base_destroyable_ent/cl_init.lua
include( 'shared.lua' )

local color_white = Color(250, 250, 250)
local color_black = Color(0, 0, 0)
local math_sin = math.sin
local draw_SimpleTextOutlined = draw.SimpleTextOutlined

function ENT:Draw()
	self:DrawModel()
	if self.DisplayText then
		local Pos = self:GetPos()
		local Ang = self:GetAngles()
		local dist = Pos:DistToSqr(LocalPlayer():GetPos())
		if (dist > 40000) then return end
		color_white.a = (40000 - dist) / 100
		color_black.a = (40000 - dist) / 100
		Ang:RotateAroundAxis(Ang:Up(), 90)
		Ang:RotateAroundAxis(Ang:Forward(), 85)
		cam.Start3D2D((Pos + Ang:Up() * 12.62) + Ang:Right() * 4, Ang, 0.11)
			draw_SimpleTextOutlined(self.DisplayText, "npc_overhead", 0, math_sin(CurTime() * 2) * 20 - 225, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)		
		cam.End3D2D()
	end
end
