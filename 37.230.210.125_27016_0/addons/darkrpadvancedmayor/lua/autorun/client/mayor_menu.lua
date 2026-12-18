-- oink.industries
-- lua source: addons/darkrpadvancedmayor/lua/autorun/client/mayor_menu.lua
local id = 1
function MAYOR_MayorMenuOpen()
	local MAYOR_MayorMenu = vgui.Create("ui_frame")
	MAYOR_MayorMenu:SetTitle("")
	MAYOR_MayorMenu:SetSize(710, 560)
	MAYOR_MayorMenu:Center()
	MAYOR_MayorMenu:MakePopup()
	function MAYOR_MayorMenu:OnClose()
		id = MAYOR_MayorMenu.tabs:GetActiveTabID()
	end
 
	MAYOR_MayorMenu.tabs = ui.Create('ui_tablist', MAYOR_MayorMenu)
	MAYOR_MayorMenu.tabs:DockToFrame()

	MAYOR_MayorMenu.tabs:AddTab('Экономика', function(self) return ui.Create 'mayor_main' end)
	MAYOR_MayorMenu.tabs:AddTab('Управление игроками', function(self) return ui.Create 'mayor_managment' end)
	MAYOR_MayorMenu.tabs:AddTab('Магазин', function(self) return ui.Create 'mayor_shop' end)

	MAYOR_MayorMenu.tabs:SetActiveTab(id)
--[[
	local MAYOR_PropertySheet = vgui.Create("DPropertySheet", MAYOR_MayorMenu)
	MAYOR_PropertySheet:SetPos( 10, 35 )
	MAYOR_PropertySheet:SetSize( 500, 415 )
	MAYOR_PropertySheet.Paint = function(self)
		-- Draw the menu background color.
		--draw.RoundedBox(8,0,0,self:GetWide(),self:GetTall(),Color( 0, 254, 0, 255 ))
	end

	local MAYOR_EconomyPanel = vgui.Create( "DPanel", MAYOR_PropertySheet )
	MAYOR_EconomyPanel:SetPos( 0, 0 )
	MAYOR_EconomyPanel:SetSize( 500, 360 )
	MAYOR_EconomyPanel.Paint = function(self)
	end

	local MAYOR_PMPanel = vgui.Create( "DPanel", MAYOR_PropertySheet )
	MAYOR_PMPanel:SetPos( 0, 0 )
	MAYOR_PMPanel:SetSize( 500, 360 )
	MAYOR_PMPanel.Paint = function(self)
	end

	local MAYOR_CatalogPanel = vgui.Create( "DPanel", MAYOR_PropertySheet )
	MAYOR_CatalogPanel:SetPos( 0, 0 )
	MAYOR_CatalogPanel:SetSize( 500, 360 )
	MAYOR_CatalogPanel.Paint = function(self)
		--draw.RoundedBox(8,0,0,self:GetWide(),self:GetTall(),Color( 255, 0, 0, 255 ))
	end
	

	MAYOR_PropertySheet:AddSheet( "Economy", MAYOR_EconomyPanel, "icon16/star.png", true, true, "Manage the economy and city taxes" )
	MAYOR_PropertySheet:AddSheet( "Player Management", MAYOR_PMPanel, "icon16/group.png", true, true, "Demote/Promote/Warrant" )
	MAYOR_PropertySheet:AddSheet( "Магазин", MAYOR_CatalogPanel, "icon16/cart_add.png", true, true, "Shop entities, police accessories & more" )
	
	for _, panel in pairs( MAYOR_PropertySheet.Items ) do
		panel.Tab:SetAutoStretchVertical(false)
		panel.Tab:SetSize(50,50)
		panel.Tab.Paint = function()
		end
	end

	----------------------------------------------
	---------------- Economy Tab -----------------
	----------------------------------------------

	local MAYOR_EconomyText = vgui.Create("DLabel", MAYOR_EconomyPanel)
	MAYOR_EconomyText:SetColor(Color(255,255,255,255))
	MAYOR_EconomyText:SetFont( "MAYOR_Trebuchet24" )
	MAYOR_EconomyText:SetPos( 15, 10 )
	MAYOR_EconomyText:SetText("Mayor Economy")
	MAYOR_EconomyText:SizeToContents()

	local MAYOR_EconomyRating = vgui.Create("DLabel", MAYOR_EconomyPanel)
	MAYOR_EconomyRating:SetColor( Color( 255, 255, 255, 255) )
	MAYOR_EconomyRating:SetFont("MAYOR_Trebuchet20")
	MAYOR_EconomyRating:SetPos( 30, 35 )
	MAYOR_EconomyRating:SetText("Economy Rating: ".. nw.GetGlobal("MAYOR_EcoPoints") .." / 100")
	MAYOR_EconomyRating:SizeToContents()

	local MAYOR_EconomyBudget = vgui.Create("DLabel", MAYOR_EconomyPanel)
	MAYOR_EconomyBudget:SetColor( Color( 255, 255, 255, 255) )
	MAYOR_EconomyBudget:SetFont("MAYOR_Trebuchet20")
	MAYOR_EconomyBudget:SetText("There is a total of ".. DarkRP.formatMoney( nw.GetGlobal( "MAYOR_Money" ) ).." mayoral funds")
	MAYOR_EconomyBudget:SetPos(30, 55)
	MAYOR_EconomyBudget:SizeToContents()

	local MAYOR_Taxes = vgui.Create("DLabel", MAYOR_EconomyPanel)
	MAYOR_Taxes:SetColor(Color(255,255,255,255))
	MAYOR_Taxes:SetFont( "MAYOR_Trebuchet24" )
	MAYOR_Taxes:SetPos( 15, 85 )
	MAYOR_Taxes:SetText("Taxes")
	MAYOR_Taxes:SizeToContents()

	local MAYOR_TaxesText = vgui.Create("DLabel", MAYOR_EconomyPanel)
	MAYOR_TaxesText:SetColor( Color( 255, 255, 255, 255) )
	MAYOR_TaxesText:SetFont("MAYOR_Trebuchet20")
	MAYOR_TaxesText:SetText("Tax Percentage:")
	MAYOR_TaxesText:SetPos(30, 110)
	MAYOR_TaxesText:SizeToContents()

	local MAYOR_TaxSlider = vgui.Create("DNumSlider", MAYOR_EconomyPanel)
	MAYOR_TaxSlider:SetWide( 480 )
	MAYOR_TaxSlider:SetPos( -170, 122.5 )
	MAYOR_TaxSlider:SetText( "" )
	MAYOR_TaxSlider:SetMin( 0 )
	MAYOR_TaxSlider:SetMax( ADVMayor.Config.MaximumTax )
	MAYOR_TaxSlider:SetValue( nw.GetGlobal("MAYOR_EcoTax") )
	MAYOR_TaxSlider:SetDecimals( 0 )

	local MAYOR_ApplyTaxes = vgui.Create("DButton", MAYOR_EconomyPanel)
	MAYOR_ApplyTaxes:SetPos( 300, 127.5 )
	MAYOR_ApplyTaxes:SetSize( 130, 20 )
	MAYOR_ApplyTaxes:SetText("")
	MAYOR_ApplyTaxes.Paint = function(self)
		draw.RoundedBox(8,0,0,self:GetWide(),self:GetTall(),Color( 60, 60, 60, 155 ))

		local struc = {}
		struc.pos = {}
		struc.pos[1] = 65
		struc.pos[2] = 10 
		struc.color = Color(255,255,255,255)
		struc.text = "Apply Changes"
		struc.font = "MAYOR_Trebuchet20"
		struc.xalign = TEXT_ALIGN_CENTER
		struc.yalign = TEXT_ALIGN_CENTER 
		draw.Text( struc )
	end
	MAYOR_ApplyTaxes.DoClick = function()
		net.Start( "MAYOR_UpdateTaxes", LocalPlayer() )
			net.WriteDouble( math.Clamp( math.Round( tonumber(MAYOR_TaxSlider:GetValue()) ), 0, ADVMayor.Config.MaximumTax ) )
		net.SendToServer()
	end

	----------------------------------------------
	------------- Player Management --------------
	----------------------------------------------
	
	local MAYOR_PlayerList = vgui.Create( "DPanelList", MAYOR_PMPanel )
	MAYOR_PlayerList:SetPos( 5, 5 )
	MAYOR_PlayerList:SetTall( 350 )
	MAYOR_PlayerList:SetWide( 490 )
	MAYOR_PlayerList:EnableVerticalScrollbar( true )
	MAYOR_PlayerList:EnableHorizontal( true )
	MAYOR_PlayerList.Paint = function()
	end

	for k, v in pairs( player.GetAll() ) do
		local MAYOR_PMPlayer = vgui.Create( "DPanelList" )
		MAYOR_PMPlayer:SetPos( 5, 5 )
		MAYOR_PMPlayer:SetTall( 120 )
		MAYOR_PMPlayer:SetWide( 490 )
		MAYOR_PMPlayer:SetSpacing( 5 )
		MAYOR_PMPlayer.Paint = function()
			draw.RoundedBox( 8, 0, 2, MAYOR_PMPlayer:GetWide(), MAYOR_PMPlayer:GetTall(), Color( 20, 20, 20, 180 ))
		end

		local MAYOR_PMPlayerBG = vgui.Create( "DPanel", MAYOR_PMPlayer )
		MAYOR_PMPlayerBG:SetPos( 0, 10 )
		MAYOR_PMPlayerBG:SetSize( 490, 105 )
		MAYOR_PMPlayerBG.Paint = function()
			draw.RoundedBoxEx( 8, 1, 1, MAYOR_PMPlayerBG:GetWide() - 2, MAYOR_PMPlayerBG:GetTall() - 2, Color( 70, 70, 70, 200 ), false, false, false, false)
		end

		local MAYOR_PlayerDisplay = vgui.Create ( "SpawnIcon", MAYOR_PMPlayerBG )
		MAYOR_PlayerDisplay:SetPos( 5, 5 )
		MAYOR_PlayerDisplay:SetModel( v:GetModel() )
		MAYOR_PlayerDisplay:SetSize( 100, 95 )
		MAYOR_PlayerDisplay:SetToolTip ( false )
		MAYOR_PlayerDisplay.PaintOver = function()
			return false
		end

		local MAYOR_PlayerName = vgui.Create( "DLabel", MAYOR_PMPlayerBG )
		MAYOR_PlayerName:SetColor( Color( 255, 255, 255, 255) )
		MAYOR_PlayerName:SetFont( "MAYOR_Trebuchet24" )
		MAYOR_PlayerName:SetText( v:Nick() )
		MAYOR_PlayerName:SetPos( 105, 10 )
		MAYOR_PlayerName:SizeToContents()

		local MAYOR_Team = vgui.Create( "DLabel", MAYOR_PMPlayerBG )
		MAYOR_Team:SetColor( v:GetTeamColor() )
		MAYOR_Team:SetFont( "MAYOR_Trebuchet20" )
		MAYOR_Team:SetText( v:GetTeamName() )
		MAYOR_Team:SetPos( 120, 32.5 )
		MAYOR_Team:SizeToContents()

		local MAYOR_IsWanted = vgui.Create( "DLabel", MAYOR_PMPlayerBG )
		MAYOR_IsWanted:SetColor( Color( 255, 255, 255, 255) )
		MAYOR_IsWanted:SetFont( "MAYOR_Trebuchet20" )
		MAYOR_IsWanted:SetText( "Wanted status: not wanted" )
		if v:IsWanted() then
			MAYOR_IsWanted:SetText( "Wanted status: wanted" )
			MAYOR_IsWanted:SetColor( Color( 150, 0, 0, 255) )
		end
		MAYOR_IsWanted:SetPos( 120, 52.5 )
		MAYOR_IsWanted:SizeToContents()
		
		local MAYOR_MakeWanted = vgui.Create("DImageButton", MAYOR_PMPlayerBG)
		MAYOR_MakeWanted:SetMaterial( "icon16/shield_add.png" )
		MAYOR_MakeWanted:SetPos( 120, 80 )
		MAYOR_MakeWanted:SetSize( 16, 16 )
		MAYOR_MakeWanted:SetToolTip( "Make ".. v:Nick() .." wanted by the police." )
		MAYOR_MakeWanted.DoClick = function()
			MAYOR_MayorMenu:Remove()
			MayorMenuIsOpen = false
			net.Start( "MAYOR_MakeWanted", LocalPlayer() )
				net.WriteEntity( v )
			net.SendToServer()
		end
		
		local MAYOR_MakeUnwanted = vgui.Create("DImageButton", MAYOR_PMPlayerBG)
		MAYOR_MakeUnwanted:SetMaterial( "icon16/shield_delete.png" )
		MAYOR_MakeUnwanted:SetPos( 150, 80 )
		MAYOR_MakeUnwanted:SetSize( 16, 16 )
		MAYOR_MakeUnwanted:SetToolTip( "Make ".. v:Nick() .." un-wanted by the police." )
		MAYOR_MakeUnwanted.DoClick = function()
			MAYOR_MayorMenu:Remove()
			MayorMenuIsOpen = false
			net.Start( "MAYOR_MakeUnwanted", LocalPlayer() )
				net.WriteEntity( v )
			net.SendToServer()
		end
		
		local MAYOR_WarrentPlayer = vgui.Create("DImageButton", MAYOR_PMPlayerBG)
		MAYOR_WarrentPlayer:SetMaterial( "icon16/door_in.png" )
		MAYOR_WarrentPlayer:SetPos( 180, 80 )
		MAYOR_WarrentPlayer:SetSize( 16, 16 )
		MAYOR_WarrentPlayer:SetToolTip( "Put out a search warrant for ".. v:Nick() )
		MAYOR_WarrentPlayer.DoClick = function()
			MAYOR_MayorMenu:Remove()
			MayorMenuIsOpen = false
			net.Start( "MAYOR_WarrentPlayer", LocalPlayer() )
				net.WriteEntity( v )
			net.SendToServer()
		end

		local MAYOR_UnwarrentPlayer = vgui.Create("DImageButton", MAYOR_PMPlayerBG)
		MAYOR_UnwarrentPlayer:SetMaterial( "icon16/door.png" )
		MAYOR_UnwarrentPlayer:SetPos( 210, 80 )
		MAYOR_UnwarrentPlayer:SetSize( 16, 16 )
		MAYOR_UnwarrentPlayer:SetToolTip( "Take back the search warrant for ".. v:Nick() )
		MAYOR_UnwarrentPlayer.DoClick = function()
			MAYOR_MayorMenu:Remove()
			MayorMenuIsOpen = false
			net.Start( "MAYOR_UnwarrentPlayer", LocalPlayer() )
				net.WriteEntity( v )
			net.SendToServer()
		end

			
		MAYOR_PlayerList:AddItem ( MAYOR_PMPlayer )
	end

	----------------------------------------------
	------------------ Catalog -------------------
	----------------------------------------------

	local list = ui.Create('ui_scrollpanel', function(self, p)
		--self:SetSpacing(-1)
		self:SetPos(0,5)
		self:SetTall( 410 )
		self:SetWide( 500 )
	end, MAYOR_CatalogPanel)


	for k, v in pairs( MAYOR_Items ) do
		list:AddItem(ui.Create('rp_shopbutton', function(self)
			self:SetTall(50)
			self:SetInfo(v.Model, v.Name, v.Price, function()
				MAYOR_MayorMenu:Remove()
				MayorMenuIsOpen = false
				net.Start( "MAYOR_BuyItem", LocalPlayer() )
					net.WriteString( k )
				net.SendToServer()
			end)
		end))
	end 
]]
end

