-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/horse_betting/cl_horse_betting.lua
HorseBetting.ClientState = HorseBetting.ClientState or {}
local pages = {}
local lastPage = "RPCash"
local submitting = false
local disabledColor = Color(120, 120, 120)
local terminal = {paid = true, lost = true, rejected = true}

local function StatusText(state)
	if state.phase == "idle" then return "The first bet starts a 20 second countdown. The green button starts the race." end
	if state.phase == "betting" then return "Betting closes in " .. math.max(0, math.ceil(state.endsAt - CurTime())) .. "s, or when the green button is pressed." end
	if state.phase == "running" then return "Racing - watch the Betfred screen." end
	if state.phase == "finished" and HorseBetting.Horses[state.winner] then
		return HorseBetting.Horses[state.winner].name .. " won. Next race shortly."
	end
	if state.phase == "cancelled" then return "Race cancelled. Accepted stakes will be refunded." end
	if state.phase == "locked" or state.phase == "starting" then return "Betting closed. The race is starting." end
	return "The bookmaker is unavailable. Please try again shortly."
end

local function BetText(state)
	local bet = state.bet
	if not bet then return "One bet per race, in either RPCash or TKN." end
	local horse = HorseBetting.Horses[bet.horse]
	local prefix = "Race #" .. bet.raceId .. ": " .. (horse and horse.name or "Horse")
		.. " - " .. HorseBetting.FormatAmount(bet.stake, bet.useTokens)
	if bet.status == "paid" then
		return prefix .. "\n" .. (bet.outcome == "refund" and "Refund paid: " or "Return paid: ")
			.. HorseBetting.FormatAmount(bet.payout, bet.useTokens)
	end
	if bet.status == "lost" then return prefix .. "\nYour horse did not win." end
	if bet.status == "review_debit" or bet.status == "review_credit" then
		return prefix .. "\nPayment needs staff review. Ticket #" .. (bet.id or "?") .. "."
	end
	if bet.status == "due" then return prefix .. "\nPayment waiting for your balance to load or have room." end
	if bet.status == "accepted" then return prefix .. "\nBet accepted. You can close this menu." end
	if bet.status == "rejected" then return prefix .. "\nBet cancelled before payment. Wait for the next race." end
	return prefix .. "\nProcessing payment..."
end

local function CanBet(page)
	local state = HorseBetting.ClientState
	local bet = state.bet
	local open = state.phase == "idle" or (state.phase == "betting" and state.endsAt > CurTime())
	local balance = page.useTokens and state.tokens or state.cash
	local loaded = page.useTokens and state.tokensReady or (not page.useTokens and state.cashReady)
	local minBet, maxBet = HorseBetting.GetLimits(page.useTokens)
	return not submitting and open and loaded and (not bet or (terminal[bet.status] and bet.raceId ~= state.id))
		and HorseBetting.Horses[page.horse] ~= nil and page.amount >= minBet and page.amount <= maxBet
		and page.amount == math.floor(page.amount) and page.amount <= (balance or 0)
end

local function Submit(page)
	if not CanBet(page) then return end
	submitting = true
	net.Start("HorseBetting.Bet")
	net.WriteUInt(HorseBetting.ClientState.id, 32)
	net.WriteUInt(page.horse, 3)
	net.WriteBool(page.useTokens)
	net.WriteUInt(page.amount, 32)
	net.SendToServer()
end

local function UpdatePage(page)
	local state = HorseBetting.ClientState
	page.status:SetText(StatusText(state))
	page.ticket:SetText(BetText(state))
	page.balance:SetText("Balance: " .. HorseBetting.FormatAmount((page.useTokens and state.tokens or state.cash) or 0, page.useTokens))
	local minBet, maxBet = HorseBetting.GetLimits(page.useTokens)
	local validAmount = page.amount >= minBet and page.amount <= maxBet and page.amount == math.floor(page.amount)
	local multiplier = state.multiplier or HorseBetting.Multiplier
	page.preview:SetText(validAmount and ("Total return: " .. HorseBetting.FormatAmount(Gambling.Payout(page.amount, multiplier), page.useTokens)
		.. " (includes stake)") or ("Enter a whole amount from " .. HorseBetting.FormatAmount(minBet, page.useTokens)
		.. " to " .. HorseBetting.FormatAmount(maxBet, page.useTokens) .. "."))
	local enabled = CanBet(page) == true
	page.submit:SetEnabled(enabled)
	page.submit:SetTextColor(enabled and DankUI.TextColor or disabledColor)
	page.submit:SetText(submitting and "Processing..." or "Place bet")
	for index, button in ipairs(page.horses) do
		button:SetText(HorseBetting.Horses[index].name .. (page.horse == index and " (selected)" or ""))
	end
end

local function LayoutPage(page)
	local width, height = page.panel:GetWide(), page.panel:GetTall()
	page.balance:SetPos(10, 10)
	page.balance:SetSize(width - 20, 24)
	page.status:SetPos(10, 39)
	page.status:SetSize(width - 20, 36)
	page.scroll:SetPos(10, 80)
	page.scroll:SetSize(width - 20, math.max(65, height - 225))
	page.ticket:SetPos(10, height - 140)
	page.ticket:SetSize(width - 20, 44)
	page.amountLabel:SetPos(10, height - 90)
	page.amountLabel:SetSize(80, 24)
	page.entry:SetPos(90, height - 92)
	page.entry:SetSize(math.max(80, width / 2 - 100), 36)
	page.submit:SetPos(width / 2, height - 92)
	page.submit:SetSize(width / 2 - 10, 36)
	page.preview:SetPos(10, height - 49)
	page.preview:SetSize(width - 20, 42)
end

local function SetupMenu()
	if IsValid(HorseBetting.Menu) then return end
	pages = {}
	local menu = vgui.Create("dank_ui.top_menu")
	HorseBetting.Menu = menu
	menu:SetSize(math.Clamp(ScrW() * 0.55, 520, 900), math.Clamp(ScrH() * 0.65, 420, 800))
	menu:Center()
	menu:SetTitle("Horse Betting - Betfred")
	menu:SetLastPage(lastPage)
	menu.OnNewPage = function(_, title) lastPage = title end
	menu.OnClose = function()
	if HorseBetting.Menu == menu then HorseBetting.Menu = nil end
		net.Start("HorseBetting.Close")
		net.SendToServer()
	end
	for _, mode in ipairs({{name = "RPCash", useTokens = false}, {name = "TKN", useTokens = true}}) do
		local panel = vgui.Create("DPanel", menu)
		panel:SetSkin("material_dark")
		menu:AddPage(mode.name, panel)
		local page = {panel = panel, useTokens = mode.useTokens, horse = 1,
			amount = HorseBetting.GetLimits(mode.useTokens), horses = {}}
		pages[#pages + 1] = page
		page.balance = DankUI.CreateLabel(panel, "", "dank_ui.medium")
		page.status = DankUI.CreateLabel(panel, "", "dank_ui.small")
		page.status:SetWrap(true)
		page.ticket = DankUI.CreateLabel(panel, "", "dank_ui.small")
		page.ticket:SetWrap(true)
		page.preview = DankUI.CreateLabel(panel, "", "dank_ui.small")
		page.preview:SetWrap(true)
		page.amountLabel = DankUI.CreateLabel(panel, "Amount", "dank_ui.small")
		page.scroll = vgui.Create("dank_ui.scroll", panel)
		for index, horse in ipairs(HorseBetting.Horses) do
			local row = vgui.Create("DPanel")
			row:SetSkin("material_dark")
			row:SetTall(40)
			row.Paint = function(_, w, h)
				draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end
			local button = vgui.Create("DButton", row)
			button:SetText(horse.name)
			button.textColor = horse.color
			button:SetTextColor(horse.color)
			button.DoClick = function() page.horse = index UpdatePage(page) end
			row.PerformLayout = function(_, w) button:SetPos(5, 3) button:SetSize(w - 10, 34) end
			page.horses[index] = button
			page.scroll:AddItem(row)
		end
		page.entry = vgui.Create("DTextEntry", panel)
		page.entry:SetNumeric(true)
		page.entry:SetValue(tostring(page.amount))
		page.entry:SetUpdateOnType(true)
		page.entry.OnValueChange = function(_, value)
			page.amount = string.match(value, "^%d+$") and tonumber(value) or 0
			UpdatePage(page)
		end
		page.entry.OnEnter = function() Submit(page) end
		page.submit = vgui.Create("DButton", panel)
		page.submit:SetText("Place bet")
		page.submit.DoClick = function() Submit(page) end
		panel.PerformLayout = function() LayoutPage(page) end
		UpdatePage(page)
		LayoutPage(page)
	end
end

net.Receive("HorseBetting.State", function()
	local open = net.ReadBool()
	local requestDone = net.ReadBool()
	HorseBetting.ClientState = net.ReadTable()
	if requestDone or open then submitting = false end
	if open then SetupMenu() end
	if not IsValid(HorseBetting.Menu) then return end
	for _, page in ipairs(pages) do UpdatePage(page) end
end)

hook.Add("Think", "HorseBetting.Menu", function()
	if not IsValid(HorseBetting.Menu) then return end
	for _, page in ipairs(pages) do UpdatePage(page) end
end)

if IsValid(HorseBetting.Menu) then
	HorseBetting.Menu:Remove()
	HorseBetting.Menu = nil
	net.Start("HorseBetting.Close")
	net.SendToServer()
end

