-- oink.industries
-- lua source: addons/cga/lua/d3a/plugins/ban_requests/cl_ban_requests.lua
D3A.BanRequests = D3A.BanRequests or {}
D3A.BanRequests.PendingBans = D3A.BanRequests.PendingBans or {}
D3A.BanRequests.CompletedBans = D3A.BanRequests.CompletedBans or {}

BanRequestFrame = BanRequestFrame or nil
local HISTORY_EXPANDED = false

local valid_reasons = {
    "MRB",
    "MRDM",
    "MRA",
    "Mass Rule Break",
    "Mass RDM",
    "MassRDM",
    "Mass RDA",
    "MassRDA",
    "Mass RA",
    "MassRA",
    "Mass 1.1",
    "Mass1.1",
    "M1.1",
    "Mass Prop Abuse",
    "Mass PA",
    "MPA",
    "Mass NLR",
    "MassNLR",
    "MNLR"
}

local function addRequestToPanel(req, parent, is_history)
    if not req then return end
    local req_panel = parent:Add("DPanel")
    if !is_history then
        BanRequestFrame.PendingRequests[req.id] = req_panel
    end
    req_panel:SetSize(BanRequestFrame:GetWide(), 80)

    local show_reason_warning = false
    local show_signature_warning = false

    local requestorLabel = DankUI.CreateLabel(req_panel, "Requestor: " .. req.requesterName .. " (" .. req.requesterSteam .. ")", "dank_ui.small")
    requestorLabel:SetPos(20, 10)

    local targetLabel = DankUI.CreateLabel(req_panel, "Target: ", "dank_ui.small")
    targetLabel:SetPos(20, 30)
    local targetPlayer = player.GetBySteamID(req.target)
    if IsValid(targetPlayer) then
        targetLabel:SetTextColor(Color(150, 255, 150))
        targetLabel:SetText(targetPlayer:GetName() .. req.target .. " (" .. targetLabel:GetText() .. ")")
    else
        targetLabel:SetTextColor(Color(255, 150, 150))
        targetLabel:SetText(targetLabel:GetText() .. req.target .. " (offline)")
    end
    targetLabel:SizeToContents()
    targetLabel:SetMouseInputEnabled(true)
    targetLabel:SetCursor("hand")
    targetLabel:SetTooltip("Click to view more options")
    function targetLabel:DoClick()
        local rc = DermaMenu()
		rc:AddOption("Open !info",function() RunConsoleCommand("cga","info", req.target) end):SetIcon("icon16/wand.png")
		rc:AddOption("Copy Ban Request",function() SetClipboardText("cga ban " .. req.target .. " " .. req.time .. " " .. req.unit .. " " .. req.reason .. (req.mod_signed and (" - " .. req.mod_signature) or "")) end):SetIcon("icon16/wand.png")
		rc:AddOption("Copy SteamID",function() SetClipboardText(req.target) end):SetIcon("icon16/wand.png")
		rc:Open()
    end

    local timeLabel = DankUI.CreateLabel(req_panel, "Time: " .. os.date("%H:%M:%S", req.created), "dank_ui.small")
    timeLabel:SetPos(20, 50)

    local reasonLabel = DankUI.CreateLabel(req_panel, "Reason: " .. req.reason, "dank_ui.small")
    reasonLabel:SetPos(400, 10)
    reasonLabel:SetWide(reasonLabel:GetWide() + 20)
    if not table.HasValue(valid_reasons, req.reason) then
        reasonLabel:SetTextColor(Color(255, 200, 0))
        reasonLabel:SetTooltip("Warning: Check the reason is valid!")
        reasonLabel:SetMouseInputEnabled(true)
        reasonLabel:SetCursor("hand")
        function reasonLabel:Paint(w, h)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(Material("icon16/error.png"))
            surface.DrawTexturedRect(w - 16, h / 2 - 8, 16, 16)
        end
    end

    local durationLabel = DankUI.CreateLabel(req_panel, "Duration: " .. req.time .. " " .. req.unit, "dank_ui.small")
    durationLabel:SetPos(400, 30)

    local signatureLabel = DankUI.CreateLabel(req_panel, "Mod Signature: " .. (req.mod_signature or "None"), "dank_ui.small")
    signatureLabel:SetWide(signatureLabel:GetWide() + 20)
    signatureLabel:SetPos(400, 50)
    if not req.mod_signed then
        signatureLabel:SetTextColor(Color(255, 200, 0))
        signatureLabel:SetTooltip("Warning: No signature detected!")
        signatureLabel:SetMouseInputEnabled(true)
        signatureLabel:SetCursor("hand")
        function signatureLabel:Paint(w, h)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(Material("icon16/error.png"))
            surface.DrawTexturedRect(w - 16, h / 2 - 8, 16, 16)
        end
    end

    if !is_history then
        local btnHeight = 60
        local executeButton = vgui.Create("DButton", req_panel)
        executeButton:SetText("Execute")
        executeButton:SetPos(BanRequestFrame:GetWide() - 100, 10)
        executeButton:SetSize(80, btnHeight)
        executeButton.DoClick = function()
            local confirm = vgui.Create("dank_ui.confirm")
			confirm:SetQuestion("Are you sure you want to execute this ban?")
			confirm.OnYes = function()
				net.Start("D3A.BanRequests.Execute")
                    net.WriteUInt(req.id, 10)
                net.SendToServer()
                if IsValid(confirm) then confirm:Remove() end
			end
        end

        local rejectButton = vgui.Create("DButton", req_panel)
        rejectButton:SetText("Reject")
        rejectButton:SetPos(BanRequestFrame:GetWide() - 200, 10)
        rejectButton:SetSize(80, btnHeight)
        rejectButton.DoClick = function()
            net.Start("D3A.BanRequests.Reject")
                net.WriteUInt(req.id, 10)
            net.SendToServer()
        end
    else
        local resultLabel = DankUI.CreateLabel(req_panel, (req.result.executed and "Executed" or "Rejected") .. " by\n" .. req.result.name, "dank_ui.small")
        local resultLabelY = 20
        resultLabel:SetPos(BanRequestFrame:GetWide() - 140, resultLabelY)
        if req.result.executed then
            resultLabel:SetTextColor(Color(150, 255, 150))
            function resultLabel:Paint(w, h)
                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(Material("icon16/tick.png"))
                surface.DrawTexturedRect(w - 16, h / 2 - 8, 16, 16)
            end
        else
            resultLabel:SetTextColor(Color(255, 150, 150))
            function resultLabel:Paint(w, h)
                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(Material("icon16/cross.png"))
                surface.DrawTexturedRect(w - 16, h / 2 - 8, 16, 16)
            end
        end
    end
end

local function BuildRequestList(requests, parent, is_history)
    local pnl = vgui.Create("DIconLayout", parent)
    pnl:SetSpaceX(0)
    pnl:SetSpaceY(0)
    pnl:SetSize(parent:GetWide(), parent:GetTall())

    if is_history then BanRequestFrame.CompletedReqs = pnl end

    local sorted_requests = {}
    for id, req in pairs(requests) do
        if not req then continue end
        table.insert(sorted_requests, req)
    end
    table.sort(sorted_requests, function(a, b) return a.created > b.created end)

    for _, req in pairs(sorted_requests) do
        addRequestToPanel(req, pnl, is_history)
    end

    return pnl
end

local function ReBuildCategories()
    if !IsValid(BanRequestFrame) then return end
    
    if IsValid(BanRequestFrame.CatPending) then BanRequestFrame.CatPending:Remove() end
    if IsValid(BanRequestFrame.CatCompleted) then BanRequestFrame.CatCompleted:Remove() end

    local catlist = vgui.Create("dank_ui.categorylist", BanRequestFrame)
    catlist:SetSize(BanRequestFrame:GetWide(), BanRequestFrame:GetTall() - 30)
    catlist:SetPos(0, 30)
    local pending_requests = catlist:Add("Pending Ban Requests")
    pending_requests:SetHeaderHeight(30)
    local completed_requests = catlist:Add("Completed Ban Requests (Collapsed by default)")
    completed_requests:SetHeaderHeight(30)
    completed_requests:SetExpanded(HISTORY_EXPANDED)
    function completed_requests:OnToggle()
        HISTORY_EXPANDED = self:GetExpanded()
    end

    BanRequestFrame.CatPending = pending_requests
    BanRequestFrame.CatCompleted = completed_requests
    BanRequestFrame.PendingRequests = {}

    pending_requests:SetContents(BuildRequestList(D3A.BanRequests.PendingBans, pending_requests, false))
    completed_requests:SetContents(BuildRequestList(D3A.BanRequests.CompletedBans, completed_requests, true))
end

local function OpenBanRequestsMenu()
    if IsValid(BanRequestFrame) then
        BanRequestFrame:Close()
    end
    local fr = vgui.Create("dank_ui.frame")
    fr:SetTitle("Ban Requests")
    fr:SetSize(900, 700)
    fr:Center()
    BanRequestFrame = fr

    local refresh = vgui.Create("DButton", fr)
	refresh:SetSize(120, 30)
	refresh:SetPos(fr.btnClose.x - refresh:GetWide(), 0)
	refresh:SetText("Refresh")
    refresh:SetEnabled(false)
	refresh.DoClick = function()  
        ReBuildCategories()
        refresh:SetEnabled(false)
	end
    BanRequestFrame.RefreshButton = refresh
    local clear_history = vgui.Create("DButton", fr)
    clear_history:SetSize(120, 30)
    clear_history:SetPos(refresh.x - clear_history:GetWide(), 0)
    clear_history:SetText("Clear History")
    clear_history.DoClick = function()
        D3A.BanRequests.CompletedBans = {}
        ReBuildCategories()
    end
    local resync = vgui.Create("DButton", fr)
    resync:SetSize(120, 30)
    resync:SetPos(clear_history.x - resync:GetWide(), 0)
    resync:SetText("Resync")
    resync:SetTooltip("Resyncs the pending ban requests from the server.")
    resync.DoClick = function()
        net.Start("D3A.BanRequests.RefreshPending")
        net.SendToServer()
    end

    ReBuildCategories()
end

local function EnableRefreshButton()
    if IsValid(BanRequestFrame) and IsValid(BanRequestFrame.RefreshButton) then
        BanRequestFrame.RefreshButton:SetEnabled(true)
    end
end

net.Receive("D3A.BanRequests.New", function()
    local req = net.ReadTable()
    D3A.BanRequests.PendingBans[req.id] = req
    D3A.Chat.Add("A new ban request has been submitted by " .. req.requesterName .. ".")
    EnableRefreshButton()
end)

local function moveRequestToCompleted(reqid, plySteamID, plyName, is_executed)
    local req = D3A.BanRequests.PendingBans[reqid]
    if not req then return end
    D3A.BanRequests.CompletedBans[reqid] = req
    D3A.BanRequests.PendingBans[reqid] = nil

    D3A.BanRequests.CompletedBans[reqid].result = { name = plyName, steamid = plySteamID, executed = is_executed }

    if IsValid(BanRequestFrame) then
        EnableRefreshButton()
        if BanRequestFrame.PendingRequests[reqid] then
            BanRequestFrame.PendingRequests[reqid]:SetAlpha(5 / 100 * 255)
            BanRequestFrame.PendingRequests[reqid]:SetMouseInputEnabled(false)
        end
    end
end

net.Receive("D3A.BanRequests.Executed", function()
    local plyName = net.ReadString()
    local plySteamID = net.ReadString()
    local reqid = net.ReadUInt(10)
    moveRequestToCompleted(reqid, plySteamID, plyName, true)
end)

net.Receive("D3A.BanRequests.Rejected", function()
    local plyName = net.ReadString()
    local plySteamID = net.ReadString()
    local reqid = net.ReadUInt(10)
    moveRequestToCompleted(reqid, plySteamID, plyName, false)
end)

net.Receive("D3A.BanRequests.RefreshPending", function()
    local pendingbans = net.ReadTable()
    D3A.BanRequests.PendingBans = {}
    for _, req in pairs(pendingbans) do
        D3A.BanRequests.PendingBans[req.id] = req
    end
    if IsValid(BanRequestFrame) then
        BanRequestFrame:Close()
        D3A.Chat.Add("Synced pending ban requests.")
    end
end)

net.Receive("D3A.BanRequests.OpenMenu", function()
    OpenBanRequestsMenu()
end)

hook.Add("InitPostEntity", "D3A.BanRequests.Load", function()
	net.Start("D3A.BanRequests.RefreshPending")
	net.SendToServer()
end)
