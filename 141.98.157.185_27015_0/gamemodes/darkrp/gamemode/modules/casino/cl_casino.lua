-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/casino/cl_casino.lua
net.Receive("Casino.EditMachine", function()
	local machine = net.ReadEntity()
	machine.data = nil
end)

local options = {
	["min"] = "Min Bet",
	["max"] = "Max Bet",
	["iteration"] = "Bet Increment",
	["betLimit"] = "Max Total Bet"
}

net.Receive("Casino.EditMachineMenu", function()
	local ent = net.ReadEntity()
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(500, 500)
	fr:SetTitle("Casino Machine Settings")
	fr:Center()
	local warning = DankUI.CreateLabel(fr, "Note: This machine will use the money from your wallet.", "dank_ui.small")
	warning:SetPos(5, 35)
	local divider = vgui.Create("dank_ui.divider", fr)
	divider:SetPos(5, warning.y + warning:GetTall() + 5)
	local next_x = 5
	local next_y = divider.y + divider:GetTall() + 5
	local entries = {}
	for k, v in pairs(options) do
		if ent:GetClass() == "pcasino_blackjack_table" && k == "betLimit" then continue end
		local lbl = DankUI.CreateLabel(fr, v .. ": " .. DarkRP.formatMoney(tonumber(ent.data.bet[k])), "dank_ui.medium")
		lbl:SetPos(next_x, next_y)
		local entry = vgui.Create("DTextEntry", fr)
		entry:SetSize(400, 40)
		entry:SetPos(lbl.x, next_y + lbl:GetTall())
		entry:SetNumeric(true)
		entry:SetValue(ent.data.bet[k])
		entry:SetUpdateOnType(true)
		entry.OnValueChange = function(s, val)
			local num = tonumber(val)
			if !num then return end
			lbl:SetText(v .. ": "  .. DarkRP.formatMoney(num))
			lbl:SizeToContents()
		end
		entries[v] = entry
		next_y = next_y + entry:GetTall() + lbl:GetTall()
	end
	local save = vgui.Create("DButton", fr)
	save:SetSize(400, 50)
	save:SetPos(next_x, next_y + 5)
	save:SetText("Update")
	save.DoClick = function()
		local min = entries["Min Bet"]:GetValue()
		local max = entries["Max Bet"]:GetValue()
		local bet = entries["Bet Increment"]:GetValue()
		local limit = ent:GetClass() == "pcasino_blackjack_table" && 1 || entries["Max Total Bet"]:GetValue()
		net.Start("Casino.EditMachine")
			net.WriteEntity(ent)
			net.WriteUInt(min, 30)
			net.WriteUInt(max, 30)
			net.WriteUInt(bet, 30)
			net.WriteUInt(limit, 30)
		net.SendToServer()
		fr:Close()
	end
	fr:SetSize(save.x + 5 + save:GetWide(), save.y + save:GetTall() + 5)
	fr:Center()
end)

hook.Add("nw.PlayerNewJob", "Casino.Notificaiton", function(ply, newJob, oldJob)
	if ply == LocalPlayer() && newJob == TEAM_CASINOMANAGER then
		PerfectCasino.Core.Msg("Type /editmachine while looking at a casino entity to edit it.")
	end
end)
