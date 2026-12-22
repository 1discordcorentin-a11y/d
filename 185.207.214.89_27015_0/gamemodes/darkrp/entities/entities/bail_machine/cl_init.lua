-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/bail_machine/cl_init.lua
﻿plib.IncludeSH 'shared.lua'

local mat = WebMaterial("sup/entities/npcs/advokat.png")
local color_white = ui.col.White:Copy()
local color_black = ui.col.Black:Copy()
local complex_off = Vector(0, 0, 9)
local simple_off = Vector(0, 0, 75)
local ang = Angle(0, 90, 90)

function ENT:Draw()
	self:DrawModel()
	local pos
	local bone = self:LookupBone('ValveBiped.Bip01_Head1')
	if bone then
		pos = self:GetBonePosition(bone) + complex_off
	else
		pos = self:GetPos() + simple_off
	end
	ang.y = (LocalPlayer():EyeAngles().y - 90)
	local inView, dist = self:InDistance(150000)
	if (not inView) then return end
	local alpha = 255 - (dist/590)
	color_white.a = alpha
	color_black.a = alpha
	local x = math.sin(CurTime() * math.pi) * 30
	cam.Start3D2D(pos, ang, 0.03)
		surface.SetDrawColor(255, 255, 255, alpha)
		surface.SetMaterial(mat)
		surface.DrawTexturedRect(-64, -246 + x, 128, 128)
		draw.SimpleTextOutlined('Адвокат', '3d2d', 0, x, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
	cam.End3D2D()
end


net.Receive('rp.OpenBail', function()
	local fr = ui.Create('ui_frame', function(self)
		self:SetSize(500, 400)
		self:SetTitle('Освобдить заключнных за деньги')
		self:Center()
		self:MakePopup()
	end)

	local list = ui.Create('ui_listview', function(self, p)
		local x, y = p:GetDockPos()
		self:SetPos(x, y)
		self:SetSize(p:GetWide() - 10, p:GetTall() - y - 35)
	end, fr)

	local tbl 	= {}
	local count = net.ReadUInt(8)

	for i=1, count do
		local pl 	= net.ReadEntity()
		local price = net.ReadUInt(19)
		if IsValid(pl) then
			list:AddPlayer(pl).Info = {Name = pl:Name(), Price = (LocalPlayer():IsMayor() and 0 or price), SteamID = pl:SteamID()}
		end
	end

	if (count == 0) then
		list:AddSpacer('Нет заключенных!')
	end

	local btn = ui.Create('ui_button', function(self, p)
		self:SetText('Список Заключенных')
		self:SetPos(5, p:GetTall() - 30)
		self:SetSize(p:GetWide() - 10, 25)

		function self:Think()
			if (list:GetSelected() ~= nil) then
				local name 	= list:GetSelected().Info.Name
				local price = list:GetSelected().Info.Price

				if LocalPlayer():IsMayor() or (LocalPlayer():GetMoney() >= price) then
					self:SetText('Заплатить залог за ' .. name .. ' (' .. rp.FormatMoney(price) .. ')')
					self:SetDisabled(false)
				else
					self:SetText('Недостаточно средств!')
					self:SetDisabled(true)
				end
			else
				self:SetText('Заключенный не выбран')
				self:SetDisabled(true)
			end
		end

		function self:DoClick()
			cmd.Run('bail', list:GetSelected().Info.Name)
			fr:Close()
		end
	end, fr)
end)
