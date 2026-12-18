-- oink.industries
-- lua source: addons/darkrpadvancedmayor/lua/autorun/client/mayor_event.lua
net.Receive("MAYOR_EventResults", function( length, ply )
	local answer = net.ReadBool()
	local event = net.ReadString()
	local choice = net.ReadString()

	for _, data in pairs( MAYOR_Events[event].Choices ) do
		if data.Name == choice then
			if answer then
				MAYOR_EventResultsMenu( data.Name, data.RewardText )
			else
				MAYOR_EventResultsMenu( data.Name, data.FailText )
			end
		end
	end
end)

net.Receive("MAYOR_StartEvent", function( length, ply )
	local event = net.ReadString()
	
	MAYOR_EventMenu = vgui.Create( "ui_frame" )
	MAYOR_EventMenu:SetTitle( "Проблемы города" )
	MAYOR_EventMenu:SetSize( 445, 325 )
	MAYOR_EventMenu:Center()

	MAYOR_EventMenu:MakePopup()
	MAYOR_EventMenu:ShowCloseButton( false )
	
	local MAYOR_EventPanel = vgui.Create( "DPanel", MAYOR_EventMenu )
	MAYOR_EventPanel:SetSize( 425, 180 )
	MAYOR_EventPanel:SetPos( 10, 35 )
	MAYOR_EventPanel.Paint = function( self ) 
	end	
											
	local MAYOR_EventName = vgui.Create("DLabel", MAYOR_EventPanel)	
	MAYOR_EventName:SetFont( "MAYOR_Trebuchet24" )
	MAYOR_EventName:SetColor(Color( 255, 255, 255, 200))
	MAYOR_EventName:SetPos( 15, 10 )
	MAYOR_EventName:SetText(MAYOR_Events[event].Name)
	MAYOR_EventName:SizeToContents()
	
	if MAYOR_Events[event].EventFunction != nil then
		local MAYOR_RealEventWarning = vgui.Create("DButton", MAYOR_EventPanel)
		MAYOR_RealEventWarning:SetSize(16,16)
		MAYOR_RealEventWarning:SetPos( 15, 5 )
		MAYOR_EventName:SetPos( 35, 10 )
		--MAYOR_RealEventWarning:SetTooltip( "hey ho real event yo" )
		MAYOR_RealEventWarning:SetText("")
		MAYOR_RealEventWarning.Paint = function()
			surface.SetMaterial( Material( "icon16/error.png" ) )
			surface.SetDrawColor(200,200,0,200)
			surface.DrawTexturedRect( 0, 0, MAYOR_RealEventWarning:GetWide(), MAYOR_RealEventWarning:GetTall() )
		end
		MAYOR_RealEventWarning.DoClick = function()
			-- open a panel to explain what a real event is
		end
	end
	
	MAYOR_EventDesc = vgui.Create("DLabel", MAYOR_EventPanel)	
	MAYOR_EventDesc:SetSize( 400, 150 )
	MAYOR_EventDesc:SetColor(Color( 255, 255, 255, 255))
	MAYOR_EventDesc:SetFont( "MAYOR_UiBoldBig" )
	MAYOR_EventDesc:SetPos( 15, 15 )
	MAYOR_EventDesc:SetText( MAYOR_Events[event].Desc )
	MAYOR_EventDesc:SetWrap( true )

	local MAYOR_BudgetText = vgui.Create("DLabel", MAYOR_EventPanel)
	MAYOR_BudgetText:SetPos( 15, 195 )
	MAYOR_BudgetText:SetSize( 400, 20 )
	MAYOR_BudgetText:SetColor( Color( 0, 153, 0, 255) )
	MAYOR_BudgetText:SetFont( "MAYOR_UiBoldBig" )
	MAYOR_BudgetText:SetText( "В казне города - "..DarkRP.formatMoney( nw.GetGlobal( "MAYOR_Money" ) ).."денежных средств." )
	MAYOR_BudgetText:SizeToContents()

	local MAYOR_ChoicePanel = vgui.Create("DPanelList", MAYOR_EventMenu)
	MAYOR_ChoicePanel:SetSize( 425, 55 )
	MAYOR_ChoicePanel:SetPos( 10, 260 )
	MAYOR_ChoicePanel:SetPadding( 5 )
	MAYOR_ChoicePanel:SetSpacing( 5 )

	for _,data in pairs(MAYOR_Events[event].Choices) do
		local MAYOR_ChoiceButton = vgui.Create("DButton", MAYOR_ChoicePanel)	
		MAYOR_ChoiceButton:SetFont( "MAYOR_UiBoldBig" )
		MAYOR_ChoiceButton:SetText( "" )
		MAYOR_ChoiceButton:SetSize( 400, 20 )
		if data.Price != nil then
			if nw.GetGlobal( "MAYOR_Money" ) < data.Price then
				MAYOR_ChoiceButton:SetDisabled( true )
			end
		end
		MAYOR_ChoiceButton.Paint = function(self)
			-- Draw the menu background color.
		
			surface.SetDrawColor(0,0,0,255)
			surface.DrawOutlinedRect(0, 0, self:GetWide(), self:GetTall())

			local struc = {}
			struc.pos = {}
			struc.pos[1] = 212.5 -- x pos
			struc.pos[2] = 10
			if data.Price != nil then
				if nw.GetGlobal( "MAYOR_Money" ) >= data.Price then
					struc.text = data.Name.." - Price: "..DarkRP.formatMoney( data.Price )
					struc.color = Color( 255, 255, 255,200 )
				else
					struc.text = "Город не может позволить это"
					struc.color = Color( 153, 0 ,0, 200 )
				end
			else
				struc.text = data.Name
			end
			struc.font = "MAYOR_UiBoldBig"
			struc.xalign = TEXT_ALIGN_CENTER
			struc.yalign = TEXT_ALIGN_CENTER
			draw.Text( struc )
		end		
		MAYOR_ChoiceButton.DoClick = function()
			if data.Price != nil then
				if nw.GetGlobal( "MAYOR_Money" ) < data.Price then
					MAYOR_EventMenu:Remove()
					
					net.Start( "MAYOR_CloseEventMenu", LocalPlayer() )
					net.SendToServer()
					return 
				end
			end
						
			net.Start( "MAYOR_EventChoice", LocalPlayer() )
				net.WriteString( event )
				net.WriteString( data.Name )
			net.SendToServer()

			for _,v in pairs(MAYOR_ChoicePanel:GetItems()) do
				v:Remove()
			end
			MAYOR_EventMenu:Remove()
			
			net.Start( "MAYOR_CloseEventMenu", LocalPlayer() )
			net.SendToServer()
		end
		MAYOR_ChoicePanel:AddItem(MAYOR_ChoiceButton)						
	end
end)

function MAYOR_EventResultsMenu( name, text )
	local MAYOR_ResultsFrame = vgui.Create( "ui_frame" )
	MAYOR_ResultsFrame:SetTitle( "Mayoral Event Result" )
	MAYOR_ResultsFrame:SetSize( 445, 225 )
	MAYOR_ResultsFrame:Center()
	
	MAYOR_ResultsFrame:MakePopup()

	local MAYOR_Background = vgui.Create("DPanel", MAYOR_ResultsFrame)
	MAYOR_Background:SetSize(425,180)
	MAYOR_Background:SetPos(11,35)
MAYOR_Background.Paint = function( self ) 
	end	
							
	local MAYOR_ResultsName = vgui.Create( "DLabel", MAYOR_Background )	
	MAYOR_ResultsName:SetFont( "MAYOR_Trebuchet24" )
	MAYOR_ResultsName:SetColor( Color( 255, 255, 255, 255 ) )
	MAYOR_ResultsName:SetPos( 15, 10 )
	MAYOR_ResultsName:SetText( name )
	MAYOR_ResultsName:SizeToContents()
	
	MAYOR_ResultsDescription = vgui.Create( "DLabel", MAYOR_Background )	
	MAYOR_ResultsDescription:SetSize( 400, 150 )
	MAYOR_ResultsDescription:SetColor(Color( 255, 255, 255, 255) )
	MAYOR_ResultsDescription:SetFont( "MAYOR_UiBoldBig" )
	MAYOR_ResultsDescription:SetPos( 15, 15 )
	MAYOR_ResultsDescription:SetText( text )
	MAYOR_ResultsDescription:SetWrap( true )

	local MAYOR_Money = vgui.Create( "DLabel", MAYOR_Background )
	MAYOR_Money:SetColor( Color( 0, 153, 0, 255) )
	MAYOR_Money:SetFont( "MAYOR_UiBoldBig" )
	MAYOR_Money:SetText( "Your city now has a total of ".. DarkRP.formatMoney( nw.GetGlobal( "MAYOR_Money" ) ) .." in the mayoral safe." )
	MAYOR_Money:SetPos( 15, 155 )
	MAYOR_Money:SizeToContents()						
end
