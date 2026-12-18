-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/ui/vgui/f42/promo_cl.lua
local PANEL = {}
function PANEL:Init()
	
	self.label = ui.Create('DLabel', function(self, p)
		self:SetText("Найти промокоды можете в нашем дискорде")
		self:SetFont('ui.18')
	end, self)

	
	self.textetry = ui.Create('DTextEntry', function(self, p) 
		self:SetValue('')
		self.OnEnter = function(s)

		end
	end, self)
	local textetry = self.textetry
	self.btn = ui.Create('DButton', function(self, p)
		self:SetText('Активировать')
		function self:DoClick()
		
			RunConsoleCommand('promo', textetry:GetValue())
		end
	end, self)
end

function PANEL:PerformLayout()
	self.btn:SetPos(self:GetWide()/2 - 250/2, self:GetTall()/2)
	self.btn:SetSize(250, 30)
	
	self.textetry:SetPos(self:GetWide()/2 - 250/2, self:GetTall()/2 - 30)
	self.textetry:SetSize(250, 30)
	
	self.label:SetPos(20, 20)
	self.label:SizeToContents()
end


vgui.Register('rp_promo', PANEL, 'Panel')
