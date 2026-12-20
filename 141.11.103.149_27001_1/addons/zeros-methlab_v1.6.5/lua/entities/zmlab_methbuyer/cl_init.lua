-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/entities/zmlab_methbuyer/cl_init.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1bbec087da02709c8c9af9e10051a2d4e355eb3eb70aad1a918c94ae3e872bc0

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 628f78fcb4e5dec381ddaf6b2260e358ff7d1f5d3493db30db7a8bb66ae5dd7e

function ENT:Draw()
	self:DrawModel()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 628f78fcb4e5dec381ddaf6b2260e358ff7d1f5d3493db30db7a8bb66ae5dd7e

	if zmlab.f.InDistance(LocalPlayer():GetPos(), self:GetPos(), 250) then
		self:DrawInfo()
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1bbec087da02709c8c9af9e10051a2d4e355eb3eb70aad1a918c94ae3e872bc0

function ENT:DrawInfo()
	local Pos = self:GetPos() + self:GetUp() * 80
	Pos = Pos + self:GetUp() * math.abs(math.sin(CurTime()) * 5)
	local Ang = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)
	cam.Start3D2D(Pos, Ang, 0.1)
		draw.DrawText(zmlab.language.methbuyer_title, "zmlab_npc", 0, 0, zmlab.default_colors["white01"], TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

function ENT:DrawTranslucent()
	self:Draw()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 628f78fcb4e5dec381ddaf6b2260e358ff7d1f5d3493db30db7a8bb66ae5dd7e

