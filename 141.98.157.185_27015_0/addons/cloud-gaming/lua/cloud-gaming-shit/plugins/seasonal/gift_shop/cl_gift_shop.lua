-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/gift_shop/cl_gift_shop.lua
local col1 = Color(20, 20, 20, 160)
local col_hovered = Color(30, 30, 30, 150)
local orange = Color(255, 165, 0, 150)
local seasonButtons = {
	["halloween"] = {text = "Halloween achievements and leaderboard", command = "_halloween_menu"},
	["christmas"] = {text = "Advent calendar", command = "_advent_menu"},
}

local function Menu(amount, total_earned)
	GiftShop.Balance = amount
	GiftShop.TotalEarned = total_earned
	GiftShop.Owned = GiftShop.Owned || {}
	local fr = vgui.Create("dank_ui.frame")
	GiftShop.MenuFrame = fr
	fr:SetSize(ScrW() * 0.5, ScrH() * 0.8)
	fr:Center()
	fr:SetTitle(Cloud.Seasons[Cloud.Season].tag .. " Gift Shop | " .. amount .. " Points | " .. total_earned .. " Total Earned")

	local btn = vgui.Create("DButton", fr)
	btn:SetText("Convert Purge Points")
	btn:SetSize(200, 30)
	btn:SetPos(fr.btnClose.x - btn:GetWide() - 5, 0)
	btn.DoClick = function()
		RunConsoleCommand("convert_purge_points")
	end

	local progressButton = vgui.Create("DButton", fr)
	progressButton:SetText(seasonButtons[Cloud.Season].text)
	progressButton:SetPos(10, fr:GetTall() - 40)
	progressButton:SetSize(fr:GetWide() - 20, 30)
	progressButton.DoClick = function()
		RunConsoleCommand(seasonButtons[Cloud.Season].command)
	end

	local scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - 80)
	scroll:SetPos(0, 30)

	for k, v in pairs(GiftShop.Items[Cloud.Season]) do
		local pnl = vgui.Create("DPanel", scroll)
		pnl:SetSize(scroll:GetWide(), 150)
		scroll:AddItem(pnl)
		scroll:SetPadding(-1)

		local bg = vgui.Create("DPanel", pnl)
		bg:SetSize(pnl:GetTall() - 10, pnl:GetTall() - 10)
		bg:SetPos(5, 5)
		bg:SetMouseInputEnabled(false)

		local mdl = vgui.Create("DModelPanel", bg)
		mdl:SetSize(bg:GetWide(), bg:GetTall())
		mdl:SetModel(v.mdl)
		mdl:SetCamPos(Vector(50, 50, 30))
		mdl:SetLookAt(Vector(0, 0, 0))
		mdl:SetFOV(15)
		mdl:SetMouseInputEnabled(false)

		local title = DankUI.CreateLabel(pnl, v.name, "dank_ui.large")
		local desc = DankUI.CreateLabel(pnl, v.desc, "dank_ui.20")
		local price = DankUI.CreateLabel(pnl, "Price: " .. v.price, "dank_ui.medium")

		local textX = mdl:GetWide() + 20
		local textWidth = pnl:GetWide() - textX - 15
		title:SetFont("dank_ui.medium")
		for _, label in ipairs({title, desc}) do
			label:SetWide(textWidth)
			label:SetWrap(true)
			label:SetAutoStretchVertical(true)
		end
		pnl.PerformLayout = function()
			title:SetPos(textX, 12)
			desc:SetPos(textX, 17 + title:GetTall())
			price:SetPos(textX, 22 + title:GetTall() + desc:GetTall())
			pnl:SetTall(math.max(150, 34 + title:GetTall() + desc:GetTall() + price:GetTall()))
		end
		price.Think = function()
			local owned = GiftShop.Owned[k] == true
			if price.Owned == owned then return end
			price.Owned = owned
			price:SetText(owned && "Owned" || "Price: " .. v.price)
			price:SizeToContents()
		end

		local total_text_height = title:GetTall() + desc:GetTall() + price:GetTall() - 5
		local center = mdl:GetTall() / 2 - total_text_height / 2

		title:SetPos(mdl.x + mdl:GetWide() + 15, center)
		desc:SetPos(mdl.x + mdl:GetWide() + 15, center + title:GetTall() - 5)
		price:SetPos(mdl.x + mdl:GetWide() + 15, center + title:GetTall() + desc:GetTall() - 2.5)
		price:SetColor(orange)

		pnl:SetCursor("hand")
		pnl.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, s.Hovered and col_hovered or col1)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end
		pnl.OnMousePressed = function()
			if GiftShop.Owned[k] then
				DarkRP.NotifyWithID("You already own " .. v.name .. ".")
				return
			end

			local balance = GiftShop.Balance || 0
			if balance < v.price then
				DarkRP.NotifyWithID("You need " .. (v.price - balance) .. " more Gift Shop points to buy " .. v.name .. ". You have " .. balance .. " of " .. v.price .. " points.")
				return
			end

			local confirm = vgui.Create("dank_ui.confirm")
			confirm:SetQuestion("Are you sure you want to buy\n" .. v.name .. " for " .. v.price .. " points?")
			confirm.OnYes = function()
				confirm:Remove()
				RunConsoleCommand("_giftshop_buy", k)
			end
		end
	end
end

net.Receive("GiftShop.Menu", function()
	local amount = net.ReadUInt(32)
	local total_earned = net.ReadUInt(32)
	Menu(amount, total_earned)
end)
net.Receive("GiftShop.Balance", function()
	GiftShop.Balance = net.ReadUInt(32)
	GiftShop.TotalEarned = net.ReadUInt(32)
	GiftShop.Owned = {}
	for _, id in ipairs(net.ReadTable()) do GiftShop.Owned[id] = true end
	if IsValid(GiftShop.MenuFrame) then
		GiftShop.MenuFrame:SetTitle(Cloud.Seasons[Cloud.Season].tag .. " Gift Shop | " .. GiftShop.Balance .. " Points | " .. GiftShop.TotalEarned .. " Total Earned")
	end
end)

