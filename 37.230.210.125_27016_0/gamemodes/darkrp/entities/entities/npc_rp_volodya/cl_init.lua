-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_rp_volodya/cl_init.lua
plib.IncludeSH 'shared.lua'



function ENT:Draw()
	self:DrawModel()
	if FastRP_DrawNPCName then FastRP_DrawNPCName(self, 'Володя') end
end

local fr
net('rp.HitmanMenu', function()
	if IsValid(fr) then fr:Close() end

	fr = ui.Create('ui_frame', function(self)
		self:SetTitle('')
		self:SetSize(450, 85)
		self:Center()
		self:MakePopup()
	end)

	ui.Create('DLabel', function(self, p)
		self:SetPos(5, 30)
		self:SetText('Здарова '.. LocalPlayer():Name() ..'! Хочешь кого-то заказать?')
		self:SizeToContents()
	end, fr)

	ui.Create('DButton', function(self, p)
		self:Dock(BOTTOM)
		self:SetTall(25)
		self:SetText('Заказать')
		self.DoClick = function()
			ui.PlayerRequest(rp.HitTargetsList(), function(v)
				ui.StringRequest('Заказать убийство', 'Укажите цену за убийство (' .. rp.FormatMoney(rp.cfg.HitMinCost) .. ' - ' .. rp.FormatMoney(rp.cfg.HitMaxCost) .. ')?', '', function(a)
					if IsValid(v) then
						cmd.Run('hit', v:SteamID(), a)
					end
				end)
			end)
		end
	end, fr)
end)
