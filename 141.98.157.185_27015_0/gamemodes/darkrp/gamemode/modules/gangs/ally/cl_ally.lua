-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/ally/cl_ally.lua
net.Receive("Gangs.Ally.EventsPaused", function()
	Gangs.Ally.EventsPaused = net.ReadBool()
end)

net.Receive("Gangs.Ally.IncomingSync", function()
	Gangs.Ally.IncomingRequests = {}
	local count = net.ReadUInt(8)
	for i = 1, count do
		table.insert(Gangs.Ally.IncomingRequests, {
			from_id = net.ReadUInt(16),
			from_name = net.ReadString(),
		})
	end
	if Gangs.Ally._panelRefresh then
		Gangs.Ally._panelRefresh()
	end
end)

net.Receive("Gangs.Ally.PreviewResult", function()
	local ok = net.ReadBool()
	local cb = Gangs.Ally._previewCb
	Gangs.Ally._previewCb = nil
	if ok then
		local targetName = net.ReadString()
		local cost = net.ReadUInt(16)
		if cb then cb(true, targetName, cost) end
	else
		local err = net.ReadString()
		if cb then cb(false, err, 0) end
	end
end)

net.Receive("Gangs.Ally.SubmitResult", function()
	local ok = net.ReadBool()
	local msg = net.ReadString()
	local cb = Gangs.Ally._submitCb
	Gangs.Ally._submitCb = nil
	if cb then cb(ok, msg) end
end)

local allyEspCvar = CreateClientConVar("cg_ally_esp", "0", true, false)
CreateClientConVar("cg_esp_ally_r", "0", true, false)
CreateClientConVar("cg_esp_ally_g", "255", true, false)
CreateClientConVar("cg_esp_ally_b", "0", true, false)
local cvAllyEspR = GetConVar("cg_esp_ally_r")
local cvAllyEspG = GetConVar("cg_esp_ally_g")
local cvAllyEspB = GetConVar("cg_esp_ally_b")
local allyEspHookAdded = false

local function addAllyEspHook()
	if allyEspHookAdded then return end
	allyEspHookAdded = true
	hook.Add("HUDPaint", "Gangs.Ally.ESP", function()
		if !allyEspCvar:GetBool() then return end
		if LocalPlayer():InEvent() then return end
		if LocalPlayer():GetNetVar("inFFA") then return end
		if LocalPlayer():IsCloaked() then return end
		if LocalPlayer():isCP() then return end
		if LocalPlayer().InGangEvent && LocalPlayer():InGangEvent() then return end
		if Turfs && Turfs.HasActive && Turfs.HasActive() then return end
		if Gangs.Ally.EventsPaused then return end

		local myGang = LocalPlayer():GetGang()
		if !myGang then return end
		if !Gangs.Cache.HasItem(myGang, "gang_ally_esp") then return end

		-- Use replicated netvar. Client cache does not contain ally ids for other gangs until reconnect.
		local allyGang = LocalPlayer():GetNetVar("gangAllyName")
		if !allyGang || allyGang == "" then return end

		for _, other in ipairs(player.GetAll()) do
			if other != LocalPlayer() && other:GetGang() == allyGang then
				if other:isCP() then continue end
				if other:Team() == TEAM_ADMIN || other:Team() == TEAM_MOD then continue end
				if other:IsCloaked() then continue end
				if other:GetNetVar("inFFA") then continue end
				Cloud.DrawESP(other, false, true, nil, cvAllyEspR:GetInt(), cvAllyEspG:GetInt(), cvAllyEspB:GetInt())
			end
		end
	end)
end

hook.Add("InitPostEntity", "Gangs.Ally.ESPHook", addAllyEspHook)
timer.Simple(0, addAllyEspHook)

function Gangs.Ally.FetchIncomingRequests()
	net.Start("Gangs.Ally.FetchIncoming")
	net.SendToServer()
end

function Gangs.Ally.OpenManagementPanel(gangName)
	if !gangName || gangName == "" then return end

	local hasPact = Gangs.Cache.HasItem(gangName, "gang_ally_pact")
	local frame = vgui.Create("dank_ui.frame")
	frame:SetTitle("Alliances")
	frame:SetSize(500, 440)
	frame:Center()
	frame:MakePopup()

	function frame:OnRemove()
		if Gangs.Ally._openAllianceFrame == self then
			Gangs.Ally._panelRefresh = nil
			Gangs.Ally._openAllianceFrame = nil
		end
	end

	local body = vgui.Create("DPanel", frame)
	body:SetPos(0, 30)
	body:SetSize(frame:GetWide(), frame:GetTall() - 30)

	local yTop = 8
	local allyStatus = DankUI.CreateLabel(body, "", "dank_ui.small")
	allyStatus:SetPos(10, yTop)

	local reqBtn = vgui.Create("DButton", body)
	reqBtn:SetText("Request or change alliance")
	reqBtn:SetSize(210, 26)
	reqBtn:SetPos(body:GetWide() - reqBtn:GetWide() - 10, yTop - 2)
	reqBtn:SetEnabled(Gangs.Permissions.HasPermission("l") && hasPact)

	local hintNoPact = vgui.Create("DLabel", body)
	hintNoPact:SetSize(body:GetWide() - 20, 42)
	hintNoPact:SetWrap(true)
	hintNoPact:SetTextColor(Color(200, 200, 200))
	local endBtnY = 34
	if hasPact then
		hintNoPact:SetVisible(false)
	else
		hintNoPact:SetPos(10, 30)
		hintNoPact:SetText("Purchase Gang Alliance in the credit store to send requests. You can still accept invites here or end an alliance you joined.")
		endBtnY = 78
	end

	local endBtn = vgui.Create("DButton", body)
	endBtn:SetText("End alliance")
	endBtn:SetSize(180, 26)
	endBtn:SetPos(10, endBtnY)
	endBtn:SetEnabled(Gangs.Permissions.HasPermission("l"))
	endBtn:SetVisible(false)
	local doorRowY = endBtnY + endBtn:GetTall() + 8
	local doorCb = vgui.Create("DCheckBoxLabel", body)
	doorCb:SetText("Allow allied gang members to unlock our gang-owned doors.")
	doorCb:SetFont("dank_ui.small")
	doorCb:SetTextColor(DankUI.TextColor)
	doorCb:SetPos(10, doorRowY)
	doorCb:SetWide(body:GetWide() - 20)
	doorCb:SetEnabled(Gangs.Permissions.HasPermission("l"))
	local doorCbSuppress = false
	local function syncDoorCbFromCache()
		doorCbSuppress = true
		doorCb:SetChecked(Gangs.Cache.GetAllyDoorAccess(gangName))
		doorCbSuppress = false
	end
	function doorCb:OnChange(val)
		if doorCbSuppress then return end
		net.Start("Gangs.AllyDoorAccess.Set")
			net.WriteBool(val)
		net.SendToServer()
	end
	syncDoorCbFromCache()
	local incomingY = doorRowY + 36

	endBtn.DoClick = function()
		local ally = Gangs.Cache.GetAllyGangName(gangName)
		if !ally || ally == "" then return end
		local confirm = vgui.Create("dank_ui.confirm")
		confirm:SetQuestion("End your alliance with " .. ally .. "?")
		confirm.OnYes = function()
			net.Start("Gangs.Ally.Break")
			net.SendToServer()
			confirm:Remove()
		end
	end

	local function refreshAllyLine()
		local ally = Gangs.Cache.GetAllyGangName(gangName)
		allyStatus:SetText(ally && ("Current ally: " .. ally) || "No active alliance.")
		allyStatus:SizeToContents()
		endBtn:SetVisible(ally && ally != "")
	end
	refreshAllyLine()

	reqBtn.DoClick = function()
		local dlg = vgui.Create("dank_ui.frame")
		dlg:SetTitle("Alliance request")
		dlg:SetSize(430, 210)
		dlg:Center()
		dlg:MakePopup()

		local hint = vgui.Create("DLabel", dlg)
		hint:SetPos(10, 36)
		hint:SetSize(dlg:GetWide() - 20, 48)
		hint:SetWrap(true)
		hint:SetText("Any online member of the other gang: SteamID, SteamID64, UserID, or name. Paid changes also need spend-credits permission. Target gang must have no current ally.")

		local entry = vgui.Create("DTextEntry", dlg)
		entry:SetPos(10, 92)
		entry:SetSize(dlg:GetWide() - 20, 24)
		entry:SetPlaceholderText("STEAM_0:1:23456 or nickname")

		local statusLbl = vgui.Create("DLabel", dlg)
		statusLbl:SetPos(10, 122)
		statusLbl:SetSize(dlg:GetWide() - 20, 40)
		statusLbl:SetWrap(true)
		statusLbl:SetText("")

		local lookupBtn = vgui.Create("DButton", dlg)
		lookupBtn:SetPos(10, dlg:GetTall() - 38)
		lookupBtn:SetSize(120, 28)
		lookupBtn:SetText("Look up")

		local sendBtn = vgui.Create("DButton", dlg)
		sendBtn:SetPos(140, dlg:GetTall() - 38)
		sendBtn:SetSize(140, 28)
		sendBtn:SetText("Send request")
		sendBtn:SetEnabled(false)

		local pendingName, pendingCost
		lookupBtn.DoClick = function()
			Gangs.Ally._previewCb = function(ok, a, b)
				if !IsValid(dlg) then return end
				if ok then
					pendingName = a
					pendingCost = b
					local line = "Target gang: " .. pendingName .. "."
					if pendingCost > 0 then
						line = line .. " Cost: " .. pendingCost .. " credits (changing ally)."
					else
						line = line .. " No credit cost (first alliance)."
					end
					statusLbl:SetText(line)
					sendBtn:SetEnabled(true)
				else
					pendingName = nil
					sendBtn:SetEnabled(false)
					statusLbl:SetText(a || "Could not look up.")
				end
			end
			net.Start("Gangs.Ally.Preview")
				net.WriteString(entry:GetValue() || "")
			net.SendToServer()
		end

		sendBtn.DoClick = function()
			if !pendingName then return end
			Gangs.Ally._submitCb = function(ok2, msg)
				if !IsValid(dlg) then return end
				if ok2 then
					if Gangs.Ally._panelRefresh then Gangs.Ally._panelRefresh() end
					dlg:Close()
				else
					Gangs.Notify(msg || "Request failed.")
				end
			end
			net.Start("Gangs.Ally.Submit")
				net.WriteString(entry:GetValue() || "")
			net.SendToServer()
		end
	end

	local incomingTitle = DankUI.CreateLabel(body, "Incoming requests", "dank_ui.medium")
	incomingTitle:SetPos(10, incomingY)
	incomingTitle:SizeToContents()

	local incomingScroll = vgui.Create("DPanel", body)
	local incomingScrollTop = incomingY + incomingTitle:GetTall() + 8
	incomingScroll:SetPos(10, incomingScrollTop)
	incomingScroll:SetSize(body:GetWide() - 20, math.max(100, body:GetTall() - incomingScrollTop - 10))
	incomingScroll.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local function rebuildIncoming()
		for _, ch in pairs(incomingScroll:GetChildren()) do
			ch:Remove()
		end
		local reqs = Gangs.Ally.IncomingRequests || {}
		if #reqs == 0 then
			DankUI.CreateLabel(incomingScroll, "No incoming requests.", "dank_ui.small"):SetPos(10, 8)
			return
		end
		local y = 0
		for _, row in ipairs(reqs) do
			local pnl = vgui.Create("DPanel", incomingScroll)
			pnl:SetPos(0, y)
			pnl:SetSize(incomingScroll:GetWide(), 26)
			DankUI.CreateLabel(pnl, "Request from " .. row.from_name, "dank_ui.small"):SetPos(0, 4)

			local acc = vgui.Create("DButton", pnl)
			acc:SetSize(52, 22)
			acc:SetText("Accept")
			acc:SetEnabled(Gangs.Permissions.HasPermission("l"))
			acc.DoClick = function()
				net.Start("Gangs.Ally.Accept")
					net.WriteUInt(row.from_id, 16)
				net.SendToServer()
			end

			local den = vgui.Create("DButton", pnl)
			den:SetSize(52, 22)
			den:SetText("Deny")
			den:SetEnabled(Gangs.Permissions.HasPermission("l"))
			den.DoClick = function()
				net.Start("Gangs.Ally.Deny")
					net.WriteUInt(row.from_id, 16)
				net.SendToServer()
			end

			pnl.PerformLayout = function(self, w, _)
				acc:SetPos(w - 108, 2)
				den:SetPos(w - 54, 2)
			end
			pnl:InvalidateLayout(true)
			y = y + 28
		end
	end

	Gangs.Ally._openAllianceFrame = frame
	Gangs.Ally._panelRefresh = function()
		if !IsValid(frame) then return end
		refreshAllyLine()
		syncDoorCbFromCache()
		rebuildIncoming()
	end

	rebuildIncoming()
	timer.Simple(0, function()
		if IsValid(frame) then
			Gangs.Ally.FetchIncomingRequests()
		end
	end)
end

