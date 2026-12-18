-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/bail_machine/cl_init.lua

-----------------------------------------------------
include('shared.lua')


function ENT:Draw()
	if(EyePos():Distance(self:GetPos())<1500)then
		self:DrawModel()

		local pos = self:GetPos()
		local ang = self:GetAngles()
		local dist = pos:Distance(LocalPlayer():GetPos())
		local alpha = 500

		color_white.a = alpha
		color_black.a = alpha

		if dist > 500 then return end

		ang:RotateAroundAxis(ang:Forward(), 90)
		ang:RotateAroundAxis(ang:Right(), -180)
		
		cam.Start3D2D((self:GetPos() + self:GetUp() * self:OBBMaxs().z) + Vector(0, 0, 5), ang, 0.15)
			draw.SimpleTextOutlined('Залог', '3d2d', 0, -150, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)	
		cam.End3D2D()
	end
end

net.Receive('rp.OpenBail', function()
	local fr = ui.Create('ui_frame', function(self)
		self:SetSize(500, 400)
		self:SetTitle('Освободить из тюрьмы за деньги')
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
		local price = net.ReadUInt(16)
		if IsValid(pl) then
			list:AddRow(pl:Name()).Info = {Name = pl:Name(), Price = (LocalPlayer():IsMayor() and 0 or price)}
		end
	end

	if (count == 0) then
		list:AddSpacer('Нет заключённых!')
	end

	local btn = ui.Create('DButton', function(self, p)
		self:SetText('Bail Machine')
		self:SetPos(5, p:GetTall() - 30)
		self:SetSize(p:GetWide() - 10, 25)

		function self:Think()
			if (list:GetSelected() ~= nil) then
				local name 	= list:GetSelected().Info.Name
				local price = list:GetSelected().Info.Price

				if LocalPlayer():IsMayor() or (LocalPlayer():GetMoney() >= price) then
					self:SetText('Освободить ' .. name .. ' за ' .. rp.FormatMoney(price))
					self:SetDisabled(false)
				else
					self:SetText('Insufficient funds!')
					self:SetDisabled(true)
				end
			else
				self:SetText('Не выбран заключённый')
				self:SetDisabled(true)
			end
		end

		function self:DoClick()
			cmd.Run('bail', list:GetSelected().Info.Name)
			fr:Close()
		end
	end, fr)
end)
