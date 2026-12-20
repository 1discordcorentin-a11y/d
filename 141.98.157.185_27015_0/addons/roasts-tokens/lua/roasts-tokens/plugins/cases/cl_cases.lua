-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/cases/cl_cases.lua
local function GetCases(case_type)
	local cases = {}
	for caseID, case in pairs(Tokens.Cases.Items) do
		if case_type and case.Type != case_type then continue end
		table.insert(cases, case)
	end
	return cases
end

local function GetCasePrice(case_id)
	if istable(case_id) then
		return Tokens.Skins.CustomCasePrice, DarkRP.formatMoney(Tokens.Skins.CustomCasePrice), true
	else
		local cases = {}
		for caseID, case in pairs(Tokens.Cases.Items) do
			if case.ID == case_id then
				if case.IsOnlyRPCash then
					return case:GetRPCashPrice(), DarkRP.formatMoney(case:GetRPCashPrice()), true
				else
					return case.Price, case.Price .. ' TKN', false
				end
			end
		end
	end
	return 9999, ""
end

local function GetItem(id)
	for _, item in ipairs(Tokens.CFG.Items) do
		if item:GetID() == id then
			return item
		end
	end

	for _, item in ipairs(Tokens.Permaweps.Items) do
		if item:GetID() == id then
			return item
		end
	end

	for _, item in ipairs(Tokens.Accessories.Items) do
		if item:GetID() == id then
			return item
		end
	end

	for _, item in ipairs(Tokens.Skins.Items) do
		if item:GetID() == id then
			return item
		end
	end
end

local opening_case = false

local map = {
	['blue'] = 1,
	['purple'] = 2,
	['pink'] = 3,
	['red'] = 4,
	['yellow'] = 5,
}

-- Placeholder so spin and item_panel can display "Nothing"; item_panel expects GetModel, GetBoneNumber, etc.
local NothingPlaceholder = {
	GetID = function() return Tokens.Cases.NothingID end,
	GetName = function() return "Nothing" end,
	GetModel = function() return "models/props_junk/cardboard_box001a.mdl" end,
	GetBoneNumber = function() return 0 end,
	GetSkin = function() return nil end,
	OnlyRPCash = function() return true end,
	OnlyTokens = function() return true end,
	Scale = 1,
	IsWeaponSkin = false,
	IsSkinCase = false,
	Rated = false,
}

local function GetCaseContents(caseID)
	local data = istable(caseID) && caseID || table.Copy(Tokens.Cases.Contents[caseID])
	local items = {}
	local keys = table.GetKeys(data)
	table.sort(keys, function(a, b)
		return map[a] < map[b]
	end)
	local nothingAdded = false
	for _, key in pairs(keys) do
		local contents = data[key]
		for _, id in ipairs(contents) do
			if id == Tokens.Cases.NothingID then
				if not nothingAdded then
					table.insert(items, NothingPlaceholder)
					nothingAdded = true
				end
			else
				local item = GetItem(id)
				if item then
					table.insert(items, item)
				end
			end
		end
	end
	return items 
end

local function CreateFrame(w, h, title)
	local frame = vgui.Create("dank_ui.frame")
	frame:SetSize(w, h)
	frame:Center()
	frame:SetTitle(title)
	return frame
end

net.Receive("Tokens.Crates.Open", function()
	local item_id = net.ReadString()
	Tokens.CaseOpeningFrame.Spin:AddItems(item_id)
	Tokens.CaseOpeningFrame.Spin:AlphaTo(255, 0, 0, function()
		Tokens.CaseOpeningFrame.Spin:Spin()
	end)
end)

local function CaseOpening(fr, contents, case_id)
	local spin = vgui.Create("tokens_spin", fr)
	spin:SetWide(fr:GetWide())
	spin:SetPos(0, 29)
	spin:SetRarities(istable(case_id) && case_id || Tokens.Cases.Contents[case_id])
	spin:SetContents(contents)
	return spin
end

function Tokens.OpenCase(buy, spin, caseID)
	opening_case = true
	buy:AlphaTo(0, 1, 0)
	spin:AlphaTo(0, 0.5, 1, function()
		spin:ClearItems()
		if !istable(caseID) then
			LocalPlayer():AddItem(caseID)
			RunConsoleCommand("tokens_open_case", caseID)	
		else
			net.Start('Skins.CustomCase')
				net.WriteTable(caseID)
			net.SendToServer()
		end
	end)
end

local function DrawCaseContents(caseID)
	local custom_case = istable(caseID)

	local frame = CreateFrame(ScrW() * 0.75, ScrH() * 0.75, "Case Opening")
	frame.OnClose = function()
		if Tokens.Frame then Tokens.Frame:SetVisible(true) end
	end
	Tokens.CaseOpeningFrame = frame
	local price, formatted_price, rp_cash = GetCasePrice(caseID)
	local caseContents = GetCaseContents(caseID)
	local spin = CaseOpening(frame, caseContents, caseID)
	frame.Spin = spin
	local buy = vgui.Create("DButton", frame)
	buy:SetSize(frame:GetWide() - 10, spin:GetTall() * 0.5)
	buy:SetPos(5, (spin:GetTall() / 2 - (buy:GetTall() / 2)) + spin.y)
	buy:SetText("Open Case (" .. formatted_price .. ")")
	buy.DoClick = function()
		if opening_case then return end
		if !rp_cash && LocalPlayer():GetTokens() >= price || rp_cash && LocalPlayer():canAfford(price) then
			if !istable(caseID) then
				RunConsoleCommand("tokens_buy_case", caseID)
			end
			Tokens.OpenCase(buy, spin, caseID)
		else
			Tokens.Notify("You cannot afford this case.")
		end
	end
	spin.OnEnd = function(s, winning_item)
		opening_case = false
		buy:AlphaTo(255, 1, 0)
		buy:SetText("Spin Again? (" .. formatted_price .. ")")
		buy:SetSize(frame:GetWide() * 0.5, 30)
		buy:SetPos(frame.btnClose.x - buy:GetWide(), 0)

		if winning_item:GetID() == Tokens.Cases.NothingID then
			Tokens.Notify("Better luck next time!")
			return
		end

		Tokens.Notify("You unboxed " .. winning_item:GetName() .. "!")

		if LocalPlayer():OwnsItem(winning_item:GetID()) then
			if rp_cash || winning_item.IsWeaponSkin then
				LocalPlayer():AddItem(winning_item:GetID())
				if IsValid(Tokens.InventoryPanel) && Tokens.InventoryPanel.ItemPanels[winning_item:GetID()] then
					Tokens.InventoryPanel.ItemPanels[winning_item:GetID()]:IncreaseAmount()
				end
			else // old code for rp cash
				local salePrice = rp_cash && winning_item:GetRPCashPrice() * Tokens.CFG.RPCashSellPercent || winning_item:GetPrice() * Tokens.CFG.SellPercent
				local format = rp_cash && DarkRP.formatMoney(salePrice) || salePrice .. " TKN"
				if IsValid(Tokens.Menu) && IsValid(Tokens.Menu.Inventory) then
					Tokens.Menu.Inventory:ResetItems(LocalPlayer():GetOwnedItems())
					Tokens.Menu.Inventory:SetPos(0, 0)
				end
				Tokens.Notify("Duplicate item auto-sold for " .. format .. ".")
			end
		end
	end
	spin:AlphaTo(0, 0, 0)
	local panel = vgui.Create("tokens_items_panel", frame)
	panel:SetColorBasedOnPrice(true)
	panel:SetTitle("Contents")
	panel:ShowOwnedBadge()
	if Cloud.DevMode then
		panel:SetDrawPrice(true)
	else
		panel:SetDrawPrice(false)
	end
	panel:SetSize(frame:GetWide(), frame:GetTall() - (spin:GetTall() + spin.y))
	panel:SetItemsPerRow(5)
	panel.GetColorFunc = function(item_id) return spin:GetRarityColor(item_id) end
	panel.SortFunc = ipairs
	panel:AddItems(caseContents)
	panel:SetPos(0, spin.y + spin:GetTall())
	if ScrW() <= 1024 then
		panel:SetItemsPerRow(3)
	elseif ScrW() <= 1280 then
		panel:SetItemsPerRow(4)
	else
		panel:SetItemsPerRow(5)
	end
	local h = panel.ItemHeight * math.ceil(#caseContents / panel.ItemsPerRow)
	frame:SetTall(math.Clamp(h + panel.y + panel.Title:GetTall() + panel.Title.y + 5, 0, ScrH() - 40))
	panel:SetSize(frame:GetWide(), frame:GetTall() - (spin:GetTall() + spin.y))
	frame:Center()
	return buy, spin
end

local function DrawCaseOptions(caseID)
	if Tokens.Frame then Tokens.Frame:SetVisible(false) end
	local buy, spin = DrawCaseContents(caseID)
	return buy, spin
end
Tokens.DrawCaseUI = DrawCaseOptions

local function DrawCases(panel, case_type)
	opening_case = false
	local cases = vgui.Create("tokens_items_panel", panel)
	cases:SetNonManageable(true)
	cases:SetSize(panel:GetSize())
	cases:SetItemsPerRow(5)
	cases:SetTitle("")
	cases:AddItems(GetCases(case_type))
	cases:SetPos(0, 0)
	cases.OnItemPressed = function(self, caseID)
		if LocalPlayer():IsOwner() then 
			local m = DermaMenu()
			m:AddOption("Open", function()
				DrawCaseOptions(caseID)
			end)
			m:AddOption("Give", function()
				Tokens.Frame:Close()
				local entry = vgui.Create("dank_ui.entry")
				entry:SetQuestion("Who?")
				entry:PlayerAutoComplete(player.GetAll())
				entry.OnYes = function(s, value)
					RunConsoleCommand("_tokens_give_item", isentity(value) && value:SteamID64() || value, caseID)
				end
			end)
			m:Open()
		else
			DrawCaseOptions(caseID)
		end
	end
	cases:SetVisible(false)
	return cases
end

local tabs = {
	[4] = "Skins",
	[3] = "Cosmetics",
	[2] = "Rated",
	[1] = "All"
}

local function DrawOptions(panel, panels)
    for k, v in pairs(tabs) do
        local game = vgui.Create("DButton", panel)
        local w = panel:GetWide() / #tabs
        game:SetSize(w + 1, 25)
        game:SetPos((k - 1) * w, 0)
        game:SetText(v)
		if isfunction(panels[v]) then
        	game.DoClick = panels[v]
		else
			game.DoClick = function()
				panels[v]:SetVisible(true)
				for k, pnl in pairs(panels) do
					if k == v then continue end
					pnl:SetVisible(false)
				end
			end
		end
        if k==1 then
            panels[v]:SetVisible(true)
        end
    end
end

hook.Add("Tokens.Menu.LoadOptions", "Tokens.Cases.DrawPanel", function()
	-- local panel = vgui.Create("DPanel", Tokens.Menu)
	-- Tokens.AddMenuOption("Unbox", panel)
	-- DrawCases(panel)

	local panel = vgui.Create("DPanel", Tokens.Menu)
	Tokens.AddMenuOption("Unbox", panel)
    local panels = {
        ["Skins"] = DrawCases(panel, "Skins"),
        ["Cosmetics"] = DrawCases(panel, "Cosmetics"),
        ["Weapons"] = DrawCases(panel, "Weapons"),
        ["Rated"] = DrawCases(panel, "Rated"),
		["All"] = DrawCases(panel)
    }
	DrawOptions(panel, panels)
end)

net.Receive("Tokens.Unbox", function()
	local frame = vgui.Create("dank_ui.frame")
	frame:SetTitle("Unbox")
	frame:SetSize(ScrW() * 0.5, ScrH() * 0.7)
	frame:Center()
	local panel = vgui.Create("DPanel", frame)
	panel:SetSize(frame:GetWide(), frame:GetTall() - 30)
	panel:SetPos(0, 30)
	DrawCases(panel)
end)
