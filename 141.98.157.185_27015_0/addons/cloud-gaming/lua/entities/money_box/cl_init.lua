-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/money_box/cl_init.lua
include("shared.lua")

function ENT:Draw()
    self:DrawModel()

    local pos = self:GetPos()
    local ang = self:GetAngles()
	
	local dist = pos:Distance(LocalPlayer():GetPos())
	
	if (dist > 200) then return end

    local owner = self:Getowning_ent()
    owner = (IsValid(owner) and owner:Nick()) or DarkRP.getPhrase("unknown")

    surface.SetFont("HUDNumber5")
    local TextWidth = surface.GetTextSize(owner)

	ang:RotateAroundAxis(ang:Forward(), 90)
	ang:RotateAroundAxis(ang:Right(), -90)

    cam.Start3D2D(pos + self:GetForward() * (self:OBBMaxs().y - 4), ang, 0.11)
		draw.SimpleTextOutlined(owner, "printR", 0, -10, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
		draw.SimpleTextOutlined(DarkRP.formatMoney(self:GetMoney()), "printR", 0, -10, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
    cam.End3D2D()
end
