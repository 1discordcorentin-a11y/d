-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/arena/cl_deposit.lua
local function blah(num)
	return num .. " GC"
end

local function Create()
	if IsValid(Arena.LobbyFrame) then
		Arena.LobbyFrame:Close()
	end
	Arena.DepositFrame = vgui.Create("dank_ui.frame")
	Arena.DepositFrame:SetSize(600, 200)
	Arena.DepositFrame:SetTitle("Arena Deposit (45 seconds)")

	local rp_cash = net.ReadBit() == 0
	local amount = rp_cash && net.ReadUInt(30) || net.ReadUInt(6)
	local pot = net.ReadTable()
	local format = rp_cash && DarkRP.formatMoney || blah
	local teams = net.ReadTable()

	local team_key_1, team_key_2 = unpack(table.GetKeys(teams))
	local team_1 = DankUI.CreateLabel(Arena.DepositFrame, isstring(team_key_1) && team_key_1 || team_key_1:Nick(), "dank_ui.medium")
	local quarter = Arena.DepositFrame:GetWide() / 4
	team_1:SetPos(quarter - team_1:GetWide() / 2, 35)
	local amount_1 = DankUI.CreateLabel(Arena.DepositFrame, format(pot[team_key_1] || 0) .. "/" .. format(amount), "dank_ui.20")
	amount_1:SetPos(quarter - amount_1:GetWide() / 2, team_1.y + team_1:GetTall())

	local team_2 = DankUI.CreateLabel(Arena.DepositFrame, isstring(team_key_2) && team_key_2 || team_key_2:Nick(), "dank_ui.medium")
	team_2:SetPos(quarter * 3 - team_2:GetWide() / 2, 35)
	local amount_2 = DankUI.CreateLabel(Arena.DepositFrame, format(pot[team_key_2] || 0) .. "/" .. format(amount), "dank_ui.20")
	amount_2:SetPos(quarter * 3 - amount_2:GetWide() / 2, team_2.y + team_2:GetTall())

	Arena.DepositFrame.UpdatePot = function(s, pot)
		amount_1:SetText(format(pot[team_key_1] || 0) .. "/" .. format(amount))
		amount_1:SizeToContents()
		team_2:SetPos(quarter * 3 - team_2:GetWide() / 2, 35)
		amount_2:SetText(format(pot[team_key_2] || 0) .. "/" .. format(amount))
		amount_2:SizeToContents()
		amount_2:SetPos(quarter * 3 - amount_2:GetWide() / 2, team_2.y + team_2:GetTall())
	end

	local deposit = vgui.Create("DButton", Arena.DepositFrame)
	deposit:SetText("Deposit")
	deposit:SetSize((Arena.DepositFrame:GetWide() - 20) / 3, 40)
	deposit:SetPos(Arena.DepositFrame:GetWide() - deposit:GetWide() - 5, amount_2.y + amount_2:GetTall() + 5)
	deposit:SetEnabled(rp_cash)
	deposit.DoClick = function()
		local entry = vgui.Create("dank_ui.entry")
		entry:SetNumeric(true)
		entry:SetQuestion("How much?")
		entry.OnYes = function(s, val)
			net.Start("Arena.Deposit")
				net.WriteBit(rp_cash && 0 || 1)
				net.WriteBool(false)
				net.WriteUInt(tonumber(val), rp_cash && 30 || 6)
			net.SendToServer()
		end
	end

	local cancel = vgui.Create("DButton", Arena.DepositFrame)
	cancel:SetText("Cancel")
	cancel:SetSize(deposit:GetSize())
	cancel:SetPos(5, deposit.y)
	cancel.DoClick = function()
		RunConsoleCommand("_cancel_arena")
		Arena.DepositFrame:Close()
	end

	local deposit_all = vgui.Create("DButton", Arena.DepositFrame)
	deposit_all:SetSize(deposit:GetSize())
	deposit_all:SetPos(cancel.x + cancel:GetWide() + 5, cancel.y)
	deposit_all:SetText("Deposit All")
	deposit_all.DoClick = function()
		net.Start("Arena.Deposit")
			net.WriteBit(rp_cash && 0 || 1)
			net.WriteBool(true)
		net.SendToServer()
	end

	Arena.DepositFrame:SetHeight(cancel.y + cancel:GetTall() + 5)
	Arena.DepositFrame:Center()
end

net.Receive("Arena.Deposit", function()
	Create()
end)

net.Receive("Arena.NewDeposit", function()
	local pot = net.ReadTable()
	local ply = net.ReadPlayer()
	DarkRP.NotifyWithName(ply:Nick() .. " just deposited.", "Arena")
	if IsValid(Arena.DepositFrame) then
		Arena.DepositFrame:UpdatePot(pot)
	end
end)
