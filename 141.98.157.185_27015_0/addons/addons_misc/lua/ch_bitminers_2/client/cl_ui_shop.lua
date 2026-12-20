-- oink.industries
-- lua source: addons/addons_misc/lua/ch_bitminers_2/client/cl_ui_shop.lua
local menu

net.Receive( "CH_Bitminers_Net_ShopMenu", function()
	local ent = net.ReadEntity()
	local refresh = net.ReadBool()
	local count = net.ReadUInt( 4 )
	local items = {}
	for i = 1, count do
		items[i] = { name = net.ReadString(), price = net.ReadUInt( 32 ), enabled = net.ReadBool() }
	end

	if not IsValid( ent ) then
		return
	end

	if IsValid( menu ) and menu.ShopEnt == ent and #menu.Buttons == count then
		for i, item in ipairs( items ) do
			local btn = menu.Buttons[i]
			btn:SetText( "Buy " .. item.name .. " - " .. DarkRP.formatMoney( item.price ) )
			btn:SetEnabled( item.enabled )
			if not item.enabled then
				btn:SetTextColor( Color( 120, 120, 120, 180 ) )
			end
		end
		return
	end

	if refresh then
		return
	end

	if IsValid( menu ) then
		menu:Remove()
	end

	local fr = vgui.Create( "dank_ui.frame" )
	menu = fr
	fr.ShopEnt = ent
	fr.Buttons = {}
	fr:SetSize( 280, 50 + count * 50 )
	fr:Center()
	fr:SetTitle( ent.PrintName or "Supplies" )
	fr.Think = function()
		if not IsValid( ent ) or LocalPlayer():GetPos():DistToSqr( ent:GetPos() ) > 200 * 200 then
			fr:Close()
			return
		end

		if ( fr.NextRefresh or 0 ) > CurTime() then
			return
		end
		fr.NextRefresh = CurTime() + 1

		net.Start( "CH_Bitminers_Net_ShopRefresh" )
			net.WriteEntity( ent )
		net.SendToServer()
	end

	for i, item in ipairs( items ) do
		local btn = vgui.Create( "DButton", fr )
		fr.Buttons[i] = btn
		btn:SetSize( fr:GetWide() - 20, 40 )
		btn:SetPos( 10, 40 + ( i - 1 ) * 50 )
		btn:SetText( "Buy " .. item.name .. " - " .. DarkRP.formatMoney( item.price ) )
		btn:SetEnabled( item.enabled )
		if not item.enabled then
			btn:SetTextColor( Color( 120, 120, 120, 180 ) )
		end
		btn.DoClick = function()
			net.Start( "CH_Bitminers_Net_ShopBuy" )
			net.WriteEntity( ent )
			net.WriteUInt( i, 4 )
			net.SendToServer()
		end
	end
end )

