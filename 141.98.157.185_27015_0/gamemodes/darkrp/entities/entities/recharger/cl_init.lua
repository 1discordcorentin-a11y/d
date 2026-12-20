-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/recharger/cl_init.lua
include( "shared.lua" )
local black = Color(40, 40, 40, 240)
local black2 = Color(30, 30, 30, 200)
local red = Color(255, 0, 0)

function ENT:Draw()

	local pos = self:GetPos()
	local ang = self:GetAngles()
	
	self:DrawModel()
	
	local dist = pos:DistToSqr(LocalPlayer():GetPos())
	
	if (dist > 30000) then return end
	
	ang:RotateAroundAxis(ang:Up(), 0)
	local owner = self:CPPIGetOwner()
	local w, x = 175, -110
	local ownerName = IsValid(owner) and owner:Nick() or "Unknown" 
	cam.Start3D2D(pos + ang:Up() * 5.7, ang, .15)
		draw.RoundedBox(0, -121, 30, w, 38, black2)
		draw.RoundedBox(0, -121, 30, self:GetCharge() * 0.35, 38, self.BarColor)
		draw.RoundedBox(0, -121, -69, w, 28, black)
		draw.SimpleTextOutlined(ownerName, "DermaLarge", x + w / 2, -70, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)
		draw.SimpleTextOutlined(self.Name, "DermaLarge", x + w / 2, -37.5, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)
		local cost = self:GetCost() > 0 && DarkRP.formatMoney(self:GetCost()) || "Free"
		draw.SimpleTextOutlined(cost, "DermaLarge", x + w / 2, -7.5, self:GetPriceChanging() && red || color_white, TEXT_ALIGN_CENTER, nil, 1, self:GetPriceChanging() && color_white || color_black)
		draw.SimpleTextOutlined(self:GetPriceChanging() && "DISABLED" || self:GetCharge(), "DermaLarge", x + w / 2, 34, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)
	cam.End3D2D()

	ang:RotateAroundAxis(ang:Right(), 180)
	w, x = 196, -132
	cam.Start3D2D(pos + ang:Forward() * 8.5, ang, .15)
		draw.RoundedBox(0, x, 30, w, 38, black2)
		draw.RoundedBox(0, x, 30, (w / 500) * self:GetCharge(), 38, self.BarColor)
		draw.RoundedBox(0, x, -69, w, 28, black)
		draw.SimpleTextOutlined(ownerName, "DermaLarge", x + w / 2, -70, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)
		draw.SimpleTextOutlined(self.Name, "DermaLarge", x + w / 2, -37.5, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)
		local cost = self:GetCost() > 0 && DarkRP.formatMoney(self:GetCost()) || "Free"
		draw.SimpleTextOutlined(cost, "DermaLarge", x + w / 2, -7.5, self:GetPriceChanging() && red || color_white, TEXT_ALIGN_CENTER, nil, 1, self:GetPriceChanging() && color_white || color_black)
		draw.SimpleTextOutlined(self:GetPriceChanging() && "DISABLED" || self:GetCharge(), "DermaLarge", x + w / 2, 34, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)
	cam.End3D2D()
end

net.Receive("Medic.Station", function()
	local entry = vgui.Create("dank_ui.entry")
	entry:SetNumeric(true)
	entry:SetQuestion("How much do you want to charge? (£1-£5k)")
	local ent = net.ReadEntity()
	entry.OnYes = function(s, value)
		local num = tonumber(value)
		if num > 0 && num <= 5000 then
			net.Start("Medic.Station")
				net.WriteEntity(ent)
				net.WriteUInt(num, 17)
			net.SendToServer()
		else
			LocalPlayer():ChatPrint("Please make sure the number is between £1 and £5k")
		end
	end
end)
