-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/core/cl_trading.lua
local bought_with_rp_cash = {}

local function GetTradeableItems()
	local items = {}
	for k, v in pairs(LocalPlayer():GetOwnedItems()) do
		if v.IsOnlyRPCash || v.IsWeaponSkin && bought_with_rp_cash[v:GetID()] then
			table.insert(items, v)
		end
	end
	return items
end

local function OpenInventory()
	local w, h = 0.8 * ScrW(), 0.8 * ScrH()
	if ScrW() < 1280 then
		w = ScrW()
		h = ScrH()
	end
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSkin("material_dark")
	fr:SetSize(w / 2, h)
	fr:Center()
	fr:SetTitle('Choose Item')

	local offering = vgui.Create('tokens_items_panel', fr)
	offering:SetSize(fr:GetWide() - 20, fr:GetTall() - 30)
	offering:SetPos(10, 30)
	offering:SetDrawPrice(false)
	offering:AddItems(GetTradeableItems())
	offering:SetTitle('Pick Tradeable Item')
	offering.OnItemPressed = function(self, itemID)
		net.Start('Tokens.TradeItem')
			net.WriteString(itemID)
			net.WriteBit(1)
		net.SendToServer()
		fr:Close()
	end
end

local offering
local receiving
local accept_btn
local btn
local fr
local money_btn
local offering_cash
local receiving_cash 
local function Menu(target)
	local w, h = 0.8 * ScrW(), 0.8 * ScrH()
	if ScrW() < 1280 then
		w = ScrW()
		h = ScrH()
	end
	fr = vgui.Create("dank_ui.frame")
	fr:SetSkin("material_dark")
	fr:SetSize(w, h)
	fr:Center()
	fr:SetTitle('Trade (' .. target:Nick() .. ')')
	fr.OnClose = function()
		RunConsoleCommand('_cancel_trade')
	end

	offering = vgui.Create('tokens_items_panel', fr)
	offering:SetSize(fr:GetWide() / 2 - 15, fr:GetTall() - (30 + 40 + 45))
	offering:SetPos(10, 30)
	offering:SetDrawPrice(false)
	offering:SetTitle('Offering')
	offering.OnItemPressed = function(self, itemID)
		net.Start('Tokens.TradeItem')
			net.WriteString(itemID)
			net.WriteBit(0)
		net.SendToServer()
	end

	local bg = vgui.Create('DPanel', fr)
	bg:SetPos(offering.x, offering.y + offering:GetTall())
	bg:SetSize(offering:GetWide(), 30)

	offering_cash = DankUI.CreateLabel(bg, '£0', 'dank_ui.medium')
	offering_cash:Center()

	receiving = vgui.Create('tokens_items_panel', fr)
	receiving:SetSize(offering:GetSize())
	receiving:SetPos(offering.x + offering:GetWide() + 10, offering.y)
	receiving:SetTitle('Receiving')

	local bg = vgui.Create('DPanel', fr)
	bg:SetPos(receiving.x, receiving.y + receiving:GetTall())
	bg:SetSize(receiving:GetWide(), 30)

	receiving_cash = DankUI.CreateLabel(bg, '£0', 'dank_ui.medium')
	receiving_cash:Center()

	btn = vgui.Create('DButton', fr)
	btn:SetSize(offering:GetWide() / 2 - 5, 40)
	btn:SetPos(10, fr:GetTall() - btn:GetTall() - 10)
	btn:SetText('Add Item')
	btn.DoClick = function() OpenInventory() end

	money_btn = vgui.Create('DButton', fr)
	money_btn:SetSize(btn:GetWide(), 40)
	money_btn:SetPos(btn.x + btn:GetWide() + 10, fr:GetTall() - money_btn:GetTall() - 10)
	money_btn:SetText('Add Money')
	money_btn.DoClick = function() 
		local entry = vgui.Create('dank_ui.entry')
		entry:SetNumeric(true)
		entry:SetQuestion('£0')
		entry.Entry.OnValueChange = function(s, v)
			local num = v && tonumber(v)
			if num then
				entry:SetQuestion(DarkRP.formatMoney(num))
			end
		end
		entry.OnYes = function(s, v)
			local num = v && tonumber(v)
			if num then
				net.Start('Tokens.TradeRPCash')
					if num <= 0 then
						net.WriteBit(0)
					else
						net.WriteBit(1)
						net.WriteUInt(num, 30)
					end
				net.SendToServer()
			end
		end
	end

	local btn2 = vgui.Create('DButton', fr)
	btn2:SetSize(offering:GetWide(), 40)
	btn2:SetPos(receiving.x, btn.y)
	btn2:SetText('Accept')
	btn2.DoClick = function()
		RunConsoleCommand('_accept_trade')
	end
	accept_btn = btn2
end

net.Receive('Tokens.TradeItem', function()
	local ply = net.ReadPlayer()
	local item_ids = net.ReadTable()

	local items = {}	
	for k, v in pairs(item_ids) do
		local item = Tokens.GetItem(v)
		table.insert(items, item)
	end

	if IsValid(offering) && IsValid(receiving) then
		if ply == LocalPlayer() then
			offering:ResetItems(items)
		else
			receiving:ResetItems(items)
		end
	end
end)

net.Receive('Tokens.TradeRPCash', function()
	local ply = net.ReadPlayer()
	local remove = net.ReadBit() == 0

	if !IsValid(receiving_cash) || !IsValid(offering_cash) then return end

	if !remove then
		local amount = net.ReadUInt(30)
		if ply == LocalPlayer() then
			offering_cash:SetText(DarkRP.formatMoney(amount))
			offering_cash:SetColor(DankUI.TextColor)
		else
			receiving_cash:SetText(DarkRP.formatMoney(amount))
			receiving_cash:SetColor(DankUI.TextColor)
		end
	else
		if ply == LocalPlayer() then
			offering_cash:SetText('£0')
			offering_cash:SetColor(DankUI.Red)
		else
			receiving_cash:SetText('£0')
			receiving_cash:SetColor(DankUI.Red)
		end
	end
	receiving_cash:SizeToContents()
	receiving_cash:Center()

	offering_cash:SizeToContents()
	offering_cash:Center()
end)

net.Receive('Tokens.TradeComplete', function()
	if net.ReadBit() == 0 then
		if IsValid(offering) && IsValid(receiving) then
			offering:Remove()
			receiving:Remove()
			accept_btn:Remove()
			btn:Remove()
			local lbl = DankUI.CreateLabel(fr, '[Trade Accepted]', 'dank_ui.medium')
			lbl:Center()
			lbl:SetPos(lbl.x, lbl.y - 50)

			local lbl2 = DankUI.CreateLabel(fr, 'Loading...', 'dank_ui.medium')
			lbl2:Center()
			lbl2:SetPos(lbl2.x, lbl.y + 30)
		end
	else
		Tokens.Notify('Trade complete.')
		if IsValid(fr) then
			fr:Close()
		end
	end
end)

net.Receive('Tokens.TradeAccept', function()
	local ply = net.ReadPlayer()
	local accepted = net.ReadBool()

	if IsValid(offering) && IsValid(receiving) then
		if ply == LocalPlayer() then
			offering:SetTitle(accepted && '[ACCEPTED]' || 'Offering')
			offering.Title:SizeToContents()
			accept_btn:SetText(accepted && 'Un-accept' || 'Accept')
		else
			receiving:SetTitle(accepted && '[ACCEPTED]' || 'Receiving')
			receiving.Title:SizeToContents()
		end
	end
end)

net.Receive('Tokens.TradeMenu', function()
	local target = net.ReadPlayer()
	bought_with_rp_cash = net.ReadTable()
	Menu(target)
end)
