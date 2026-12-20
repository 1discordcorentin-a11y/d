-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/packages/cl_packages.lua
hook.Add("Tokens.Menu.LoadStores", "Tokens.Packages.DrawPanel", function()
	local panel = vgui.Create("DPanel", Tokens.Menu)
	Tokens.AddMenuOption("Packages", panel)

	local cat_list = vgui.Create("dank_ui.categorylist", panel)
	cat_list:SetSize(panel:GetWide(), panel:GetTall())

	for k, v in pairs(Tokens.Packages.Items || {}) do
		local category = cat_list:Add(v:GetName())
		category:SetHeaderHeight(30)
		category:SetExpanded(false)
		local pnl = vgui.Create("DPanel", category)
		pnl:SetSize(cat_list:GetWide(), 200)
		local tkn = Tokens.DrawTokenPrice(pnl, v:GetPrice())
		tkn:SetPos(pnl:GetWide() - tkn:GetWide() - 10, pnl:GetTall() - tkn:GetTall() - 5)
		local included = vgui.Create("dank_ui.scroll", pnl)
		included:SetSize(pnl:GetWide(), pnl:GetTall() - (tkn:GetTall() + 5))
		included:SetPos(0, 0)
		local included_info = Tokens.Packages.Included[v:GetID()]
		local total = 0
		for i, name in pairs(included_info.names) do
			local id = included_info.ids[i]
			local price = Tokens.GetItem(id) && Tokens.GetItem(id):GetPrice() || 0
			total = total + price
			local btn = vgui.Create("DButton", included)
			btn:SetText(name .. " (" .. price .. " TKN)")
			btn:SetHeight(30)
			included:AddItem(btn)
		end
		local tkn = Tokens.DrawTokenPrice(pnl, total, true)
		tkn:SetPos(10, pnl:GetTall() - tkn:GetTall() - 5)
		local hack = vgui.Create("DPanel", pnl)
		hack:SetSize(pnl:GetSize())
		hack:SetCursor("hand")
		hack.OnMousePressed = function()
			Tokens.ConfirmToBuy(v)
		end
		hack.Paint = function(s, w, h) 
			draw.RoundedBox(0, 0, 0, w, h, s:IsHovered() && Color(100, 100, 100, 20) || Color(30, 30, 30, 20))
		end
		category:SetContents(pnl)
	end
end)
