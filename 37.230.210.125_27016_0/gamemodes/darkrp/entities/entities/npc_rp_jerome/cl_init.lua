-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_rp_jerome/cl_init.lua
plib.IncludeSH 'shared.lua'



function ENT:Draw()
	self:DrawModel()
	if FastRP_DrawNPCName then FastRP_DrawNPCName(self, 'Джером') end
end

local fr
net('rp.DrugBuyerMenu', function()
	if IsValid(fr) then fr:Close() end

	fr = ui.Create('ui_frame', function(self)
		self:SetTitle('')
		self:SetSize(450, 500)
		self:Center()
		self:MakePopup()
	end)

	ui.Create('DLabel', function(self, p)
		self:SetPos(5, 30)
		self:SetText('Здарова дружище!\nТы мне принёс мне чего-нибудь?\nПросто поднеси это поближе Гравити Ганом')
		self:SizeToContents()
	end, fr)

	ui.Create('DLabel', function(self, p)
		self:SetPos(5, 100)
		self:SetText('')
		self:SizeToContents()
	end, fr)

	ui.Create('ui_listview', function(self)
		self:SetPos(5, 125)
		self:SetSize(440, 370)
		self:AddSpacer('Вот что я покупаю:')
		for k, v in pairs(rp.Drugs) do
			self:AddItem(ui.Create('DButton', function(self)
				self:SetText(v.Name)
				self:SetTall(50)

				ui.Create('rp_modelicon', function(self)
					self:SetPos(0, 0)
					self:SetSize(50, 50)
					self:SetModel(v.Model)
					self:SetToolTip(v.Name)
				end, self)
			end, self))
		end
	end, fr)
end)

