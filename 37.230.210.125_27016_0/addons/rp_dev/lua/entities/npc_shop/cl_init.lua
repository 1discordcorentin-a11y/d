-- oink.industries
-- lua source: addons/rp_dev/lua/entities/npc_shop/cl_init.lua
include('shared.lua')

net.Receive( "openItemShop", function( len)
	if IsValid(DermaPanel) then return end 
	local ItelListTable = net.ReadTable()
	local IdShop = net.ReadInt(15)

	local DermaPanel = vgui.Create( "ui_frame" )
	DermaPanel:SetSize( 500, 500 )
	DermaPanel:SetTitle( "" ) 
	DermaPanel:SetDraggable( true )
	DermaPanel:SetPos(ScrW()/2-DermaPanel:GetWide()/2,100)	
	DermaPanel:MakePopup()
	
	local sendpane = vgui.Create( "DPanel", DermaPanel )
	sendpane:Dock(FILL)
	sendpane:SetWide(355)

	
	DermaPanel.OnClose = function()
		if IsValid(inv) then inv:Close() end
	end
		
		
	local Scroll = vgui.Create( "DScrollPanel", sendpane )
	Scroll:DockMargin(5,0,0,0)
	Scroll:Dock(FILL)

	local sbar = Scroll:GetVBar()
	function sbar:Paint( w, h )
		draw.RoundedBox( 0, 5, 0, w-9, h, Color( 0, 0, 0, 0 ) )
	end
	function sbar.btnUp:Paint( w, h )
		draw.RoundedBox( 0, 5, 0, w, h, Color( 200, 100, 0 ,0) )
	end
	function sbar.btnDown:Paint( w, h )
		draw.RoundedBox( 0, 0, 0, w, h, Color( 200, 100, 0 ,0) )
	end
	function sbar.btnGrip:Paint( w, h )
		draw.RoundedBox( 0, 5, 0, w-9, h, Color( 100, 200, 0 ) )
	end

	
	itemlist = vgui.Create( "DIconLayout", Scroll )
	itemlist:Dock(TOP)
	itemlist:DockMargin(0,0,0,0)
	itemlist:SetSpaceY( 0 )
	itemlist:SetSpaceX( 0 )
	
	if ItelListTable then 
		itemlist:Clear()

		for k,v in pairs(ItelListTable) do
			local panel = itemlist:Add( "DPanel" )
			panel:SetSize(201,64)
			panel:Dock(TOP)
			panel:DockMargin(0,0,0,0)
			panel:SetPaintBackgroundEnabled( true )
			panel:SetBackgroundColor(Color(240,240,240, 2))
			function panel:Paint( w, h )
				draw.RoundedBox( 8, 0, 0, w-13, h-3, Color( 47, 48, 66, 220 ) )
			end

			local senditemd = vgui.Create( "DModelPanel", panel ) 
			senditemd:SetSize( 64, 64 )
			senditemd:SetPos(-10,0)
			senditemd:SetModel( v.Model )
			local PrevMins, PrevMaxs = senditemd:GetEntity():GetRenderBounds()
			senditemd:SetCamPos(PrevMins:Distance(PrevMaxs)*Vector(0.55, 0.55, 0.5))
			senditemd:SetLookAt((PrevMaxs + PrevMins)/2)
			
			local EntName = vgui.Create("DLabel", panel)
			EntName:SetPos(70,7)
			EntName:SetColor(Color(255,255,255,255)) 
			EntName:SetFont("Trebuchet18")
			EntName:SetText("Название: "..k) 
			EntName:SizeToContents() 

			local CostMoney = vgui.Create("DLabel", panel)
			CostMoney:SetPos(70,36)
			CostMoney:SetColor(Color(255,255,255,255)) 
			CostMoney:SetFont("Trebuchet18")
			CostMoney:SetText("Цена: "..v.Cost) 
			CostMoney:SizeToContents() 
			
			local SendButt2 = vgui.Create( "DButton", panel)
			SendButt2:SetFont("Trebuchet24")
			SendButt2:SetText( "Купить " )
			SendButt2:SetPos( panel:GetWide()+SendButt2:GetWide()+120, 0 )
			SendButt2:SetSize( 100, 62 )
			SendButt2.DoClick = function (w,h)
				net.Start( "BuyItemFromShop" )
					net.WriteInt(IdShop,15)
					net.WriteString(k)
				net.SendToServer()

				
			end
			SendButt2.Paint = function(w,h)
				draw.RoundedBox( 8, 0, 0, SendButt2:GetWide()-10, SendButt2:GetTall()-3, Color( 44, 255, 66, 120 ) )
			end 
								
		end
	end
	
end)

function ENT:Draw()
	self:DrawModel()
	if FastRP_DrawNPCName then FastRP_DrawNPCName(self, self:GetNWString("ShopName")) end
end
