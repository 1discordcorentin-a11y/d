-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_rp_sasha/cl_init.lua
plib.IncludeSH 'shared.lua'



function ENT:Draw()
	self:DrawModel()
	if FastRP_DrawNPCName then FastRP_DrawNPCName(self, 'Саша') end
end

local fr
net('rp.GunBuyerMenu', function()
	if IsValid(fr) then fr:Close() end

	local hasLicense = LocalPlayer():HasLicense()

	fr = ui.Create('ui_frame', function(self)
		self:SetTitle('')
		if hasLicense then
			self:SetSize(450, 500)
		else
			self:SetSize(370, 80)
		end

		self:Center()
		self:MakePopup()
	end)

	ui.Create('DLabel', function(self, p)
		self:SetPos(5, 30)
		self:SetText(hasLicense and ('Я покупаю оружие.\nУ тебя есть оружие?\nПросто поднеси это поближе Гравити Ганом.') or 'Тебе нужна лицензия на оружие.\nТы пытаешься отправить меня за решетку?')
		self:SizeToContents()
	end, fr)

	if (not hasLicense) then return end

	ui.Create('DLabel', function(self, p)
		self:SetPos(5, 100)
		self:SetText('Вот мои цены:')
		self:SizeToContents()
	end, fr)

	ui.Create('ui_listview', function(self)
		self:SetPos(5, 125)
		self:SetSize(440, 370)
		self:AddSpacer('Цены:')
		for k, v in ipairs(rp.Weapons) do

			self:AddItem(ui.Create('DButton', function(self)
				self:SetText(v.Name .. ' - ' .. rp.FormatMoney(v.BuyPrice))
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
