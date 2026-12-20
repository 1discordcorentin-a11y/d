-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/core/cl_ranks.lua
local ranks = {
	["vip"] = "- All jobs (minus custom jobs).\n- Fatman Joe custom job.\n- +5 inventory slots.\n- +5 marketplace listings.\n- Precision tool.\n- VIP Printer Plugin.\n- Faster lock picking.\n- 5% bonus when selling cocaine.\n- £1,000,000.",
	["uvip"] = "- All jobs (minus custom jobs).\n- Fatman Joe custom job.\n- +10 inventory slots.\n- +10 marketplace listings.\n- Precision tool.\n- VIP Printer Plugin.\n- Faster lock picking.\n- 10% bonus when selling cocaine.\n- £2,500,000.\n- Vote ban.\n- Earn tokens faster.\n- Rank on forums/discord.",
	["tmod"] = "- Everything from ultimate vip.\n- Unlock staff commands.\n- Go mod on duty\n- Staff giveaways.\n- Earn tokens by going on duty.",
	["vip_upgrade"] = "- Upgrade from VIP to Ultimate VIP\n- Only pay the difference.\n- You must be VIP to buy this.",
}

local rank_col = {
	["vip"] = Color(100, 100, 200, 75),
	["uvip"] = Color(212, 0, 255, 75),
	["tmod"] = Color(250, 50, 50, 75),
	["vip_upgrade"] = Color(75, 71, 71, 75),
}

surface.CreateFont("roboto.20", {
	font = "Roboto",
	size = 20,
	weight = 300
})

hook.Add("Tokens.Menu.LoadStores", "Tokens.Ranks.DrawPanel", function()
	local panel = vgui.Create("DPanel", Tokens.Menu)
	Tokens.AddMenuOption("Ranks", panel)
	local next_x, next_y = 10,10
	local width = (panel:GetWide() - 30) / 2
	local height = (panel:GetTall() - 30) * 0.5
	local count = 0
	for k, v in SortedPairs(ranks, true) do
		if count == 2 then
			next_x, next_y = 10, height + 20
		end
		local item = Tokens.GetItem(k)
		local pnl = vgui.Create("DPanel", panel)
		pnl:SetSize(width + 1, height)
		pnl:SetPos(next_x, next_y)
		pnl.FadeColor = table.Copy(rank_col[k])
		pnl.FadeMin = 75
		pnl.Style = function(self, w, h, col)
			draw.TopGradient(self, panel, w, h, col)
		end
		pnl:SetCursor("hand")
		pnl.OnMousePressed = function()
			Tokens.ConfirmToBuy(item)
		end

		next_x = next_x + pnl:GetWide() + 9

		local lbl = DankUI.CreateLabel(pnl, item:GetName(), "dank_ui.medium")
		lbl:SetPos(10, 5)

		local divider = vgui.Create("dank_ui.divider", pnl)
		divider:SetPos(10, lbl.y + lbl:GetTall())

		local desc = DankUI.CreateLabel(pnl, v, "roboto.20")
		desc:SetPos(10, divider.y + divider:GetTall() + 5)

		local lbl = DankUI.CreateLabel(pnl, "Permanent Rank", "dank_ui.small")
		lbl:SetPos(pnl:GetWide() - lbl:GetWide() - 10, pnl:GetTall() - lbl:GetTall() - 5)

		local y = lbl.y

		if !item:OnlyTokens() then
			local lbl = DankUI.CreateLabel(pnl, DarkRP.formatMoney(item:GetRPCashPrice()), "dank_ui.20")
			lbl:SetPos(pnl:GetWide() - lbl:GetWide() - 10, y - lbl:GetTall() + 2.5)
			y = y - lbl:GetTall()
		end
		local tkn = Tokens.DrawTokenPrice(pnl, item:GetPrice())
		tkn:SetPos(pnl:GetWide() - tkn:GetWide() - 10, y - tkn:GetTall())
		count = count + 1
	end
end)
