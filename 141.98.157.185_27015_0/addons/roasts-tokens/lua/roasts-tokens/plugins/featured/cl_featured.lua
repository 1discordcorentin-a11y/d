-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/featured/cl_featured.lua
local item = item or nil

local function Draw(panel, items)
	local itemsPnl = vgui.Create("tokens_items_panel", panel)
	itemsPnl:SetSize(panel:GetSize())
	itemsPnl:SetItemsPerRow(5)
	itemsPnl:AddItems(items)
	itemsPnl:SetPos(0, 0)
	itemsPnl:SetTitle("Sales & Limited Edition")
	itemsPnl:SetPreview(Tokens.Preview)
end

hook.Add("Tokens.Menu.LoadOptions", "Tokens.Featured.MenuOption", function()
	local panel = vgui.Create("DPanel", Tokens.Menu)
	local items = {}
	table.Add(items, Tokens.SaleItems)
	if item then
		table.insert(items, Tokens.Accessories.Get(item))
	end
	Tokens.AddMenuOption("Featured", panel, function()
		Draw(panel, items)
	end)
end)

net.Receive("Tokens.Featured.Items", function()
	item = net.ReadString()
	local saleItemIndexs = net.ReadTable()
	Tokens.PickSaleItems(saleItemIndexs)
end)
