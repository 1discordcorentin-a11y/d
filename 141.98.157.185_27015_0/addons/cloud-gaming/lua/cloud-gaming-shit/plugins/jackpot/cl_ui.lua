-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/jackpot/cl_ui.lua
local function GroupEntries(entries)
	local grouped = {}
	for ply, amountt in pairs(entries) do
		grouped[ply] = {amount = amountt, color = Color(math.random(0, 255), math.random(0, 255), math.random(0, 255), 100)}
	end
	return grouped
end

function Jackpot.CreateUI(pot, someoneWon, winner, timeStarted, name, id, pages)
	local fr = pages[name].panel
	local entries = DankUI.CreateLabel(fr, Jackpot.FormatMoney(id, pot.total) .. " | " .. pot.entryCount .. "/" .. Jackpot.MaxEntries .. " Entries | ", "DermaLarge")
	entries:SizeToContents()
	entries:SetPos(5, 5)
	table.insert(pages[name].elements, entries)

	if timeStarted != 0 and !someoneWon then
		local timeLeft = vgui.Create("DPanel", fr)
		timeLeft:SetSize(fr:GetWide() - (entries:GetWide() + (fr:GetWide() * 0.25)), entries:GetTall())
		timeLeft:SetPos(entries.x + entries:GetWide(), entries.y)
		timeLeft.Paint = function()
			draw.SimpleText(math.Round(150 - (CurTime() - timeStarted)), "DermaLarge", 0, 0, color_white)
		end
		table.insert(pages[name].elements, timeLeft)
	end

	local deposit = vgui.Create("DButton", fr)
	deposit:SetSize(fr:GetWide() * 0.25, 30)
	deposit:SetPos(fr:GetWide() - deposit:GetWide() - 5, 6)
	deposit:SetText("Deposit")
	deposit.DoClick = function()
		local min = Jackpot.Pots[id].min || 25000
		local max = Jackpot.Pots[id].max || 1000000000
		local entry = vgui.Create("dank_ui.entry")
		entry:SetQuestion("How much? " .. Jackpot.FormatMoney(id, min) .. "-" .. Jackpot.FormatMoney(id, max))
		entry:SetNumeric(true)
		entry.Entry.OnValueChange = function(s, text)
			local amount = text and tonumber(text)
			if amount then
				entry.Yes:SetText("Confirm " .. Jackpot.FormatMoney(id, amount))
			end
		end
		entry.OnYes = function(s, text)
			local amount = text and tonumber(text)
			if amount and amount >= min && amount <= max then
				RunConsoleCommand("say", "!jackpotdeposit " .. amount .. " " .. id)
			else
				Cloud.Notify("Amount must be between " .. Jackpot.FormatMoney(id, min) .. " and " .. Jackpot.FormatMoney(id, max) .. "!")
			end
		end
	end
	table.insert(pages[name].elements, deposit)

	local bar = vgui.Create("DPanel", fr)
	bar:SetSize(fr:GetWide() - 10, fr:GetTall() * 0.15)
	bar:SetPos(5, entries.y + entries:GetTall() + 5)
	local groupedEntries = GroupEntries(pot.entries)
	bar.Paint = function(s, w, h)
		draw.RoundedBox(6, 0, 0, w, h, Color(60, 60, 60))
		local lastX = 0
		for ply, data in pairs(groupedEntries) do
			if someoneWon and ply != winner then continue end
			local width = w / (pot.total / data.amount)
			draw.RoundedBox(6, lastX, 0, width, h, data.color)
			local winnerName = (IsValid(winner) and winner:IsPlayer()) and winner:Nick() or "Disconnected Player"
			local text = someoneWon and winnerName .. " won " .. Jackpot.FormatMoney(id, pot.total) or Jackpot.FormatMoney(id, data.amount)
			surface.SetFont("dank_ui.small")
			local tw, th = surface.GetTextSize(text)
			if tw <= width then
				draw.SimpleText(text, "dank_ui.small", lastX + width/2, h/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			lastX = lastX + width
		end
	end
	table.insert(pages[name].elements, bar)

	local scroll = vgui.Create("DScrollPanel", fr)
	local height, width = fr:GetTall() - (bar:GetTall() + entries:GetTall() + 30 + 20), fr:GetWide() - 40
    scroll:SetPos(20, bar:GetTall() + bar.y + 20)
	scroll:SetSize(fr:GetWide() - 40, height - 20)
	local players = vgui.Create("DIconLayout", scroll)
	players:SetSpaceX(10)
	players:SetSpaceY(10)
	players:Dock(FILL)
	for steamid, data in pairs(groupedEntries) do
		local ply = Cloud.FindPlayer(steamid)
		if someoneWon and ply != winner then continue end
		local plyPanel = players:Add("jackpot_player")
		plyPanel:SetPlayer(ply, data.amount, data.color, 100 / pot.total * data.amount, id)
		plyPanel:SetSize(width / 4 - 10, 74)
	end
	table.insert(pages[name].elements, scroll)
end
