-- oink.industries
-- lua source: addons/darkrpadvancedmayor/lua/autorun/client/mayor_tab_shop.lua

local PANEL = {}

function PANEL:Init()
	
	local list = ui.Create('ui_scrollpanel', function(self, p)
		self:SetPos(0,5)
		self:SetTall( 460 )
		self:SetWide( 540 )
	end, self)


	for k, v in pairs( MAYOR_Items ) do

		if istable(nw.GetGlobal( "MAYOR_Purshased"))  then 
			if nw.GetGlobal( "MAYOR_Purshased")[k] == true then continue end 
		end  
		list:AddItem(ui.Create('rp_shopbutton', function(self)
			self:SetTall(50)
			self:SetInfo(v.Model, v.Name, v.Price, function()
				
				local itemprice = MAYOR_Items[k].Price
				local mayormoney = nw.GetGlobal( "MAYOR_Money" )
				if itemprice <= mayormoney then
					self:Remove()
				end 
				net.Start( "MAYOR_BuyItem", LocalPlayer() )
					net.WriteString( k )
				net.SendToServer()
			end)
		end))

	end 
end

function PANEL:PerformLayout()
	
end

vgui.Register('mayor_shop', PANEL, 'ui_panel')

