-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/player/government/mayor/lockdown_cl.lua
local function lockdown()
	if (not LocalPlayer():IsMayor()) then return end
	local fr = ui.Create('ui_frame', function(self)
		self:SetSize(230, 243)
		self:SetTitle('Выберите причину')
		self:Center()
		self:MakePopup()
	end)

	ui.Create("DButton", function(fuck)
		fuck:SetSize(226, 30)
		fuck:SetPos(2.1, 31)
		fuck:SetText("Повышенная преступность")
		fuck.DoClick = function(fuck)
			cmd.Run("lockdown", "Повышенная преступность")
			fr:Remove()
		end
	end, fr)

	ui.Create("DButton", function(self)
		self:SetSize(226, 30)
		self:SetPos(2.1, 63)
		self:SetText("Массовые беспорядки")
		self.DoClick = function(self)
			cmd.Run("lockdown", "Массовые беспорядки")
			fr:Remove()
		end
	end, fr)

	ui.Create("DButton", function(self)
		self:SetSize(226, 30)
		self:SetPos(2.1, 95)
		self:SetText("Рейд мэрии")
		self.DoClick = function(self)
			cmd.Run("lockdown", "Рейд мэрии")
			fr:Remove()
		end
	end, fr)

	ui.Create("DButton", function(self)
		self:SetSize(226, 30)
		self:SetPos(2.1, 127)
		self:SetText("Военное положение")
		self.DoClick = function(self)
			cmd.Run("lockdown", "Военное положение")
			fr:Remove()
		end
	end, fr)

	ui.Create("DButton", function(self)
		self:SetSize(226, 30)
		self:SetPos(2.1, 159)
		self:SetText("Своя причина")
		self.DoClick = function(self)
			
			ui.StringRequest('Комендантский час', 'Укажите причину ком. часа', '', function(a)
		cmd.Run('lockdown', tostring(a))
	end)
			fr:Remove()
		end
	end, fr)

	ui.Create("DButton", function(self)
		self:SetSize(226, 30)
		self:SetPos(2.1, 210)
		self:SetText("Отменить ком. час")
		self.DoClick = function(self)
			cmd.Run("unlockdown")
			fr:Remove()
		end
	end, fr)
end


concommand.Add('lockdown', lockdown)
