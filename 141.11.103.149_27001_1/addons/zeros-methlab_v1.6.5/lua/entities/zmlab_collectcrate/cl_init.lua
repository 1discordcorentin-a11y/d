-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/entities/zmlab_collectcrate/cl_init.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864

-- Draw
function ENT:Draw()
	self:DrawModel()

	if zmlab.f.InDistance(LocalPlayer():GetPos(), self:GetPos(), 200) then
		self:DrawInfo()
	end
end

function ENT:DrawTranslucent()
	self:Draw()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

-- UI
function ENT:DrawInfo()
	local meth = self:GetMethAmount()
	if meth <= 0 then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 628f78fcb4e5dec381ddaf6b2260e358ff7d1f5d3493db30db7a8bb66ae5dd7e

	local Pos = self:GetPos() + Vector(0, 0, 30)
	local Ang = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)
	local Text = math.Round(meth) .. zmlab.config.UoW
	cam.Start3D2D(Pos, Ang, 0.1)
		draw.DrawText(Text, "zmlab_font4", 0, 5, zmlab.default_colors["white01"], TEXT_ALIGN_CENTER)
	cam.End3D2D()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7d0e679eb416257b201fd5716db621a352e314e9d80199ccad980b86e54397c6
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 628f78fcb4e5dec381ddaf6b2260e358ff7d1f5d3493db30db7a8bb66ae5dd7e

function ENT:Think()
	self:SetNextClientThink(CurTime())
	return true
end

