-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/weed_box_old/cl_init.lua
include("shared.lua")

local next_use = CurTime()

function ENT:Draw()
    self:DrawModel()

    local pos = self:GetPos()
    local ang = self:GetAngles()

	local dist = pos:DistToSqr(LocalPlayer():GetPos())

	if (dist > 20000) then return end

    local owner = self:Getowning_ent()
    owner = (IsValid(owner) and owner:Nick()) or DarkRP.getPhrase("unknown")

    surface.SetFont("HUDNumber5")
    local TextWidth = surface.GetTextSize(owner)

	ang:RotateAroundAxis(ang:Forward(), 90)
	ang:RotateAroundAxis(ang:Right(), -90)

	local TraceLine = util.TraceLine({start = LocalPlayer():GetShootPos(), endpos = LocalPlayer():GetAimVector() * 128 + LocalPlayer():GetShootPos(), filter = LocalPlayer()})	
	local HitPosition = self:WorldToLocal(TraceLine.HitPos)

	local selection

    cam.Start3D2D(pos + self:GetForward() * (self:OBBMaxs().y - 4), ang, 0.11)
		draw.SimpleTextOutlined(owner, "printR", 0, -10, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
		draw.SimpleTextOutlined(self:GetWeed() .. " ounces", "printR", 0, -10, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
    cam.End3D2D()
	ang:RotateAroundAxis(ang:Right(), 90)
    cam.Start3D2D(pos + self:GetRight() * 13, ang, 0.11)
		local col = color_white
		if TraceLine.Entity == self and HitPosition.x <= 7 and HitPosition.x >= -11.5 and HitPosition.y <= -9 and HitPosition.y >= -13 and HitPosition.z <= 10 and HitPosition.z >= -10 then
			col = Color(255,20,20,250)
			selection = 1
		end
		draw.SimpleTextOutlined("Deposit", "printR", 0, -10, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
    cam.End3D2D()
	ang:RotateAroundAxis(ang:Right(), 180)
    cam.Start3D2D(pos + self:GetRight() * -13, ang, 0.11)
		local col = color_white
		if TraceLine.Entity == self and HitPosition.x <= 7 and HitPosition.x >= -11.5 and HitPosition.y <= 13 and HitPosition.y >= 9 and HitPosition.z <= 10 and HitPosition.z >= -10 then
			col = Color(255,20,20,250)
			selection = 0
		end
		draw.SimpleTextOutlined("Withdraw", "printR", 0, -10, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
    cam.End3D2D()

	if LocalPlayer():KeyDown(IN_USE) && next_use < CurTime() && selection && LocalPlayer():Alive() && TraceLine.Entity == self then
		next_use = CurTime() + 0.5
		net.Start("WeedBox")
			net.WriteBit(selection)
			net.WriteEntity(self)
		net.SendToServer()
	end
end 
