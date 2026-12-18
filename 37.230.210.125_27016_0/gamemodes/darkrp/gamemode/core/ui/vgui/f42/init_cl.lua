-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/ui/vgui/f42/init_cl.lua
local id = 1
local fr
function rp.ToggleF4Menu()
	
	if IsValid(fr) then fr:Close() return end

	local w, h = ScrW() * 0.75, ScrH() * 0.7

	fr = ui.Create('ui_frame', function(self)
		self:SetTitle('FastRP | Меню Сервера')
		self:SetSize(w, h)
		self:MakePopup()
		self:Center()
		local keydown = false
		function self:Think()
			if input.IsKeyDown(KEY_F4) and keydown then
			self:Close()
			elseif (not input.IsKeyDown(KEY_F4)) then
				keydown = true
			end
		end
		function self:OnClose()
			id = self.tabs:GetActiveTabID()
		end
	end)

	fr.tabs = ui.Create('ui_tablist', fr)
	--fr.tabs:DockToFrame()
	fr.tabs:SetSize(fr:GetWide(),fr:GetTall()-25)
	fr.tabs:SetPos(0,30)
	fr.tabs:AddTab('Действия', function(self) return ui.Create ('rp_commandlist',fr) end)
	fr.tabs:AddTab('Профессии', function(self) return ui.Create ('rp_jobslist',fr) end)
	fr.tabs:AddTab('Магазин', function(self) return ui.Create ('rp_shoplist',fr) end)
    fr.tabs:AddTab('Аксессуары', function(self) return ui.Create ('ASAP.Accesories',fr) end) 
	hook.Call('PopulateF4Tabs', GAMEMODE, fr.tabs, fr) -- todo, remove

	fr.tabs:AddTab('Настройки', function(self) return ui.Create 'rp_settings' end)

	local gimmiemoney = fr.tabs:AddButton('Донат', function()
		fr:Close()
		cmd.Run('upgrades')
	end)
	gimmiemoney.TextColor = ui.col.Gold

	local ban = fr.tabs:AddButton('Банлист', function()
		fr:Close()
		gui.OpenURL("https://fastrp.ru/bans")
	end)
	ban.TextColor = ui.col.Red
	
	fr.tabs:AddButton('Правила', function()
		fr:Close()
		gui.OpenURL("https://fastrp.ru/rules")
	end)
	
	fr.tabs:AddButton('STEAM', function()
		fr:Close()
		gui.OpenURL("http://steamcommunity.com/groups/fastgmproject")
	end)
    
	fr.tabs:AddTab('Промокоды', function(self) return ui.Create ('rp_promo',fr) end)
	
	fr.tabs:SetActiveTab(id)
end 

function rp.OpenOrganizationTab()
    if not IsValid(fr) then rp.ToggleF4Menu() end
    if IsValid(fr) and fr.tabs.orgTab then fr.tabs:SetActiveTab(fr.tabs.orgTab.ID) end
end

GM.ShowSpare2 = rp.ToggleF4Menu 

