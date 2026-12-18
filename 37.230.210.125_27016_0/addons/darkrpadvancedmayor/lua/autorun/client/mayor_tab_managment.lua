-- oink.industries
-- lua source: addons/darkrpadvancedmayor/lua/autorun/client/mayor_tab_managment.lua


local function Mayor_Player_menu(pl)
	local wantedpl
	local MAYOR_Player_menu = vgui.Create("ui_frame")
	MAYOR_Player_menu:SetTitle("Экономика")
	MAYOR_Player_menu:SetSize(180, 110)
	MAYOR_Player_menu:Center()
	MAYOR_Player_menu:MakePopup()

	if pl:IsWanted() then 
		wantedpl = "Снять розыск"
	else 
		wantedpl = "Подать в розыск"
	end 
	local MAYOR_wantedpl = vgui.Create("DButton", MAYOR_Player_menu)
	MAYOR_wantedpl:SetPos( 0, 30 )
	MAYOR_wantedpl:SetSize( 180, 40 )
	MAYOR_wantedpl:SetText(wantedpl)
	MAYOR_wantedpl.DoClick = function()
		net.Start( "MAYOR_Wanted", LocalPlayer() )
			net.WriteEntity( pl )
		net.SendToServer()
	end

	if pl:GetNetVar('IsWarranted') then 
		Warrantedpl = "Снять ордер"
	else 
		Warrantedpl = "Выдать ордер"
	end 
	local MAYOR_ApplyTaxes = vgui.Create("DButton", MAYOR_Player_menu)
	MAYOR_ApplyTaxes:SetPos( 0, 70 )
	MAYOR_ApplyTaxes:SetSize( 180, 40 )
	MAYOR_ApplyTaxes:SetText(Warrantedpl)
	MAYOR_ApplyTaxes.DoClick = function()
		net.Start( "MAYOR_Warrent", LocalPlayer() )
			net.WriteEntity( pl )
		net.SendToServer()
	end

end 


local PANEL = {}

function PANEL:Init()
	

	self.MAYOR_PlayerList = vgui.Create( "DPanelList", self )
	self.MAYOR_PlayerList:SetPos( 5, 5 )
	self.MAYOR_PlayerList:SetTall( 440 )
	self.MAYOR_PlayerList:SetWide( 510 )
	self.MAYOR_PlayerList:EnableVerticalScrollbar( true )
	self.MAYOR_PlayerList:EnableHorizontal( true )
	self.MAYOR_PlayerList.Paint = function()
	end

	self.MAYOR_PlayerList = vgui.Create( "ui_playerrequest", self )
	self.MAYOR_PlayerList:SetPos( 5, 5 )
	self.MAYOR_PlayerList:SetTall( 520 )
	self.MAYOR_PlayerList:SetWide( 542 )
	self.MAYOR_PlayerList.OnSelection = function(self, row, pl)
	--	fr:Close()
	--	cback(pl)
		Mayor_Player_menu(pl)
	end

end

function PANEL:PerformLayout()
	
end

vgui.Register('mayor_managment', PANEL, 'ui_panel')

