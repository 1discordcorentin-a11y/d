-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/printr_boost/cl_init.lua
include( 'shared.lua' )

local show_aoe = CreateClientConVar("printer_boost_aoe", 1)

local boost = Color(100, 100, 240, 50)
function ENT:Draw()
    self:DrawModel()

    local Pos = self:GetPos()
    local Ang = self:GetAngles()
	
	local dist = Pos:DistToSqr(LocalPlayer():GetPos())
	if (dist > 200000) then return end

	if self:GetStoredMoney() >= self.MinMoney and show_aoe:GetBool() then
		local size = Vector(256, 256, 1)
		local box_pos = self:GetPos()
		box_pos.z = box_pos.z + box_pos.z * 0.2
		render.SetColorMaterial()
		render.DrawBox(box_pos, self:GetAngles(), -size, size, boost)
	end

	if (dist > 20000) then return end

    local owner = self:Getowning_ent()
    owner = (IsValid(owner) and owner:Nick()) or DarkRP.getPhrase("unknown")

    Ang:RotateAroundAxis(Ang:Right(), 90)
    Ang:RotateAroundAxis(Ang:Up(), -90)

    cam.Start3D2D(Pos + Ang:Up() * 14.3, Ang, 0.11)
		//canvas
		surface.SetDrawColor(40,40,40,250)
		surface.DrawRect(-125, -200, 175, 274)
		//bar backgrounds
		surface.SetDrawColor(90,90,90,250)
		local startX, startY = -125, -200
		local width, height = 175, 30
		surface.DrawRect(startX, startY, width, height)
		surface.SetDrawColor(90,200,90,250)
		surface.DrawRect(startX, startY + height, width, height)
		surface.SetDrawColor(100,180,200,250)
		surface.DrawRect(startX, startY + height * 2, width, height)
		surface.SetDrawColor(100,100,200,250)
		surface.DrawRect(startX, startY + height * 3, width, height)
		surface.SetDrawColor(100,100,220,250)
		surface.DrawRect(startX, startY + height * 4, width, height)
		surface.SetDrawColor(100,100,240,250)
		surface.DrawRect(startX, startY + height * 5, width, height)
		surface.SetDrawColor(100,100,255,250)
		surface.DrawRect(startX, startY + height * 6, width, height)
		surface.SetDrawColor(250,100,100,250)
		surface.DrawRect(startX, startY + height * 7, width, height)
		surface.SetDrawColor(230,220,50,250)
		surface.DrawRect(startX, startY + height * 8, width, height + 5)
        local w, h = draw.SimpleTextOutlined(owner, "printR2", startX + width / 2, startY + height / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        w, h2 = draw.SimpleTextOutlined(DarkRP.formatMoney(self:GetStoredMoney()) .. " Stored", "printR2", startX + width / 2, startY + h + 20, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        draw.SimpleTextOutlined(self:GetBoostPercent() .. "%" .. " Boost", "printR2", startX + width / 2, startY + h + h2 + 25, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)

        draw.SimpleTextOutlined("1M = 1%", "printR2", startX + width / 2, startY + h * 3 + 30, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        draw.SimpleTextOutlined("2.5M = 2.5%", "printR2", startX + width / 2, startY + h * 4 + 35, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        draw.SimpleTextOutlined("5M = 5%", "printR2", startX + width / 2, startY + h * 5 + 40, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        draw.SimpleTextOutlined("7.5M = 7.5%", "printR2", startX + width / 2, startY + h * 6 + 45, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        draw.SimpleTextOutlined("10M = 10%", "printR2", startX + width / 2, startY + h * 7 + 50, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        draw.SimpleTextOutlined("'E' to open menu", "printR2", startX + width / 2, startY + h * 8 + 57.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
    cam.End3D2D()
end

net.Receive("Printer.BoostFail", function()
	DankUI.RemoveLoardingCircle()
end)

net.Receive("Printer.Boost", function()
	local self = net.ReadEntity()
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(500, 200)
	fr:SetTitle("Printer Booster [" .. DarkRP.formatMoney(self:GetStoredMoney()) .. " ]")
	fr:Center()

	local money = self:GetStoredMoney()
	local entry = vgui.Create("DTextEntry", fr)
	entry:SetSize(fr:GetWide() - 10, 30)
	entry:SetPos(5, 35)
	entry:SetNumeric(true)
	entry:SetUpdateOnType(true)
	entry:SetValue(self:GetStoredMoney())
	entry.OnValueChange = function(s, v)
		if LocalPlayer():canAfford(tonumber(v)) then
			money = tonumber(v)
		else
			Cloud.Notify("You cannot afford this!")
			money = 0
		end
    end

	local deposit = vgui.Create("DButton", fr)
	deposit:SetSize(fr:GetWide() * 0.5 - 7.5, 35)
	deposit:SetPos(5, entry.y + entry:GetTall() + 5)
	deposit:SetText("Deposit")
	deposit.DoClick = function()
		if money > 0 and LocalPlayer():canAfford(money) and money <= self.MaxMoney then
			fr:Close()
			net.Start("Printer.Boost")
				net.WriteEntity(self)
				net.WriteBit(0)
				net.WriteUInt(money, 30)
			net.SendToServer()
		end
	end

	local withdraw = vgui.Create("DButton", fr)
	withdraw:SetSize(deposit:GetWide(), 35)
	withdraw:SetPos(fr:GetWide() - withdraw:GetWide() - 5, deposit.y)
	withdraw:SetText("Withdraw")
	withdraw.DoClick = function()
		if money > 0 and self:GetStoredMoney() >= money and money <= self.MaxMoney then
			fr:Close()
			net.Start("Printer.Boost")
				net.WriteEntity(self)
				net.WriteBit(1)
				net.WriteUInt(money, 30)
			net.SendToServer()
			DankUI.LoadingCircle(300)
			RunConsoleCommand("say", "/y I am withdrawing money from the booster!")
		end
	end
	fr:SetTall(withdraw.y + withdraw:GetTall() + 5)
end)
