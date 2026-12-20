-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/cocaine/cl_cocaine_shop.lua
local menu

net.Receive( "CocaineShop.Menu", function()
	local ent = net.ReadEntity()
	local count = net.ReadUInt( 3 )
	local items = {}
	for i = 1, count do
		items[i] = { name = net.ReadString(), price = net.ReadUInt( 16 ), enabled = net.ReadBool() }
	end

	if not IsValid( ent ) then
		return
	end

	if IsValid( menu ) then
		menu:Remove()
	end

	local fr = vgui.Create( "dank_ui.frame" )
	menu = fr
	fr:SetSize( 280, 50 + count * 50 )
	fr:Center()
	fr:SetTitle( ent.PrintName or "Supplies" )
	fr.Think = function()
		if not IsValid( ent ) or LocalPlayer():GetPos():DistToSqr( ent:GetPos() ) > 200 * 200 then
			fr:Close()
		end
	end

	for i, item in ipairs( items ) do
		local btn = vgui.Create( "DButton", fr )
		btn:SetSize( fr:GetWide() - 20, 40 )
		btn:SetPos( 10, 40 + ( i - 1 ) * 50 )
		btn:SetText( "Buy " .. item.name .. " - " .. DarkRP.formatMoney( item.price ) )
		btn:SetEnabled( item.enabled )
		btn.DoClick = function()
			net.Start( "CocaineShop.Buy" )
			net.WriteEntity( ent )
			net.WriteUInt( i, 3 )
			net.SendToServer()
		end
	end
end )

