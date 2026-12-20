-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/pages/cl_recruitment.lua
local function FetchListing(id)
	net.Start("Gangs.GetListing")
		net.WriteUInt(id, 13)
	net.SendToServer()
end

local panel
local function Menu(listing, requests_data)
	local txt = "Current Listing"
	if listing then
		txt = txt .. " [Active]"
	else
		txt = txt .. " [None]"
	end

	local title1 = DankUI.CreateLabel(panel, txt, "dank_ui.20")
	title1:SetPos(panel:GetWide() / 2 - title1:GetWide() / 2, 5)

	local current_listing = vgui.Create("DPanel", panel)
	current_listing:SetSize(panel:GetWide(), 130)
	current_listing:SetPos(0, title1.y + title1:GetTall() + 10)

	if listing then
		local h = Gangs.Recruitment.CreatePanel(listing, current_listing, true)
		current_listing:SetTall(h)
	end

	local button = Gangs.CreateCommandButton("Remove Listing", "r", panel, function(self)
		RunConsoleCommand("gw_remove_listing")
	end)
	if !listing then button:SetEnabled(false) end
	button:SetSize(current_listing:GetWide() / 2 - 15, 50)
	button:SetPos(10, current_listing.y + current_listing:GetTall() + 10)

	local word = listing && "Boost" || "Create"

	local button2 = Gangs.CreateCommandButton(word .. " Listing (" .. DarkRP.formatMoney(Gangs.Recruitment.ListingCost) .. ")", "r", panel, function(self)
		local fr = vgui.Create("dank_ui.frame")
		fr:SetSize(400, 100)
		fr:SetTitle("Recruitment Listing")
		fr:Center()

		local entry = vgui.Create("DTextEntry", fr)
		entry:SetSize(fr:GetWide() - 10, 25)
		entry:SetPos(5, 35)
		entry:SetPlaceholderText("Enter a message for your listing e.g. join my awesome gang")
		entry:SetUpdateOnType(true)

		local check = vgui.Create("DCheckBoxLabel", fr)
		check:SetPos(5, entry.y + entry:GetTall() + 5)
		check:SetText("Allow instant joining (if not checked, players will request to join)")
		check:SetValue(true)

		local btn = vgui.Create("DButton", fr)
		btn:SetSize(fr:GetWide() - 10, 30)
		btn:SetPos(entry.x, check.y + check:GetTall() + 5)
		btn:SetText("Purchase (" .. DarkRP.formatMoney(Gangs.Recruitment.ListingCost) .. ")")
		btn.DoClick = function(s)
			local v = string.Trim(entry:GetValue())

			if !v || !Gangs.Recruitment.IsValidMessage(v) then
				Gangs.Notify("Message must be between 5 and 80 characters and not contain any bad words.")
				return
			end

			if !LocalPlayer():canAfford(Gangs.Recruitment.ListingCost) then
				Gangs.Notify("You cannot afford this")
				return
			end

			RunConsoleCommand("gw_create_listing", check:GetChecked() && 2 || 1, v)
			fr:Close()
		end
		fr:SetTall(btn.y + btn:GetTall() + 5)
	end)
	button2:SetSize(button:GetSize())
	button2:SetPos(button.x + button:GetWide() + 10, button.y)

	local requests = vgui.Create("DPanel", panel)
	requests:SetSize(panel:GetWide(), panel:GetTall() - current_listing:GetTall() - button:GetTall() - 30)
	requests:SetPos(0, button:GetTall() + button.y + 15)

	local title = DankUI.CreateLabel(requests, "Requests", "dank_ui.20")
	title:SetPos(requests:GetWide() / 2 - title:GetWide() / 2, 5)

	local scroll = vgui.Create("dank_ui.scroll", requests)
	scroll:SetSize(requests:GetWide() - 10, requests:GetTall() - title:GetTall() - 10)
	scroll:SetPos(5, title.y + title:GetTall() + 5)

	for k, v in pairs(requests_data) do
		if !IsValid(v) then continue end
		local pnl = vgui.Create("DPanel", scroll)
		pnl:SetHeight(50)
		scroll:AddItem(pnl)

		local name = DankUI.CreateLabel(pnl, v:NameID(), "dank_ui.small")
		name:SetPos(10, pnl:GetTall() / 2 - name:GetTall() / 2)

		local decline = vgui.Create("DButton", pnl)
		decline:SetText("Decline")
		decline:SetSize(pnl:GetWide() / 5, pnl:GetTall() - 10)
		decline:SetPos(pnl:GetWide() - decline:GetWide() - 5, pnl:GetTall() / 2 - decline:GetTall() / 2)
		decline.DoClick = function()
			net.Start("Gangs.DeclineRequest")
				net.WritePlayer(v)
			net.SendToServer()
			pnl:Remove()
			scroll:InvalidateLayout()
		end

		local accept = vgui.Create("DButton", pnl)
		accept:SetText("Invite")
		accept:SetSize(pnl:GetWide() / 5, pnl:GetTall() - 10)
		accept:SetPos(decline.x - accept:GetWide() - 5, decline.y)
		accept.DoClick = function()
			net.Start("Gangs.Invite")
				net.WritePlayer(v)
			net.SendToServer()
			Gangs.Notify("You invited " .. v:Nick() .. " to your gang.")
		end
	end
end

net.Receive("Gangs.GetListing", function()
	local has_listing = net.ReadBit() == 1
	local listing = has_listing && net.ReadTable()
	local requests = net.ReadTable()
	Menu(listing, requests)
end)

function Gangs.CreateRecruitmentPage(frame, panel1)
	panel = panel1
	FetchListing(LocalPlayer():GetGangID())
end
