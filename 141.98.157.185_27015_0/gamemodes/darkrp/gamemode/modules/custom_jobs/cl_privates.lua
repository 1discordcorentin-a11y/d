-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/custom_jobs/cl_privates.lua
Jobs.Privates = Jobs.Privates or {}
Jobs.Privates.MenuFrame = Jobs.Privates.MenuFrame or nil
Jobs.Privates.DetailFrame = Jobs.Privates.DetailFrame or nil

local function validateSteamIDInput(steamid)
	return string.StartWith(steamid, "STEAM_") && !string.find(steamid, ";")
end

local function requestPrivatesMenu()
	net.Start("Jobs.Privates.Open")
	net.SendToServer()
end

local function refreshPrivatesMenuIfOpen()
	if !IsValid(Jobs.Privates.MenuFrame) then
		return
	end
	net.Start("Jobs.Privates.RefreshMenu")
	net.SendToServer()
end

local function openSteamIDDialog(title, button_text, confirm_text, on_confirm)
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(420, 150)
	fr:SetTitle(title)
	fr:Center()

	local hint = DankUI.CreateLabel(fr, "SteamID (STEAM_0:x:y)", "dank_ui.small")
	hint:SetPos(10, 40)
	hint:SizeToContents()

	local entry = vgui.Create("DTextEntry", fr)
	entry:SetPos(10, 65)
	entry:SetSize(fr:GetWide() - 20, 28)
	entry:SetPlaceholderText("STEAM_0:1:23456789")

	local action = vgui.Create("DButton", fr)
	action:SetSize(fr:GetWide() - 20, 30)
	action:SetPos(10, fr:GetTall() - 40)
	action:SetText(button_text)
	action.DoClick = function()
		local target_steamid = string.Trim(entry:GetValue() or "")
		if !validateSteamIDInput(target_steamid) then
			Cloud.Notify("Not a valid steamid.")
			return
		end
		local confirm = vgui.Create("dank_ui.confirm")
		confirm:SetQuestion(confirm_text(target_steamid))
		confirm.OnYes = function()
			on_confirm(target_steamid)
			confirm:Remove()
			fr:Remove()
		end
	end
end

local function openOwnerSteamProfile(owner_steamid)
	if !owner_steamid || owner_steamid == "" then
		Cloud.Notify("No owner SteamID for this job.")
		return
	end
	local steamid64 = util.SteamIDTo64(owner_steamid)
	if steamid64 && steamid64 != "0" then
		gui.OpenURL("https://steamcommunity.com/profiles/" .. steamid64 .. "/")
	else
		gui.OpenURL("https://steamid.xyz/" .. owner_steamid)
	end
end

function Jobs.Privates.OpenGrantJobPicker(settings)
	settings = settings or {}
	local title = settings.title or "Grant Job Access"
	local grant_button_text = settings.grant_button_text or "Grant Access"
	local confirm_text = settings.confirm_text
	local on_grant = settings.on_grant
	local exclude_own_jobs = settings.exclude_own_jobs != false
	local granted_job_ids = settings.granted_job_ids or {}
	local required_attribute_id = settings.required_attribute_id

	if !confirm_text || !on_grant then
		return
	end

	local jobs = Jobs.ListCustomJobsForGrant(exclude_own_jobs)
	if required_attribute_id then
		local function jobHasRequiredAbility(job_id)
			local team_index = Jobs.FindIndex(job_id)
			if team_index then
				if required_attribute_id == "cp" && GAMEMODE.CivilProtection && GAMEMODE.CivilProtection[team_index] then
					return true
				end
				if required_attribute_id == "terrorist" && GAMEMODE.Terrorist && GAMEMODE.Terrorist[team_index] then
					return true
				end
			end
			local job_attributes = DarkRP.CustomJobAttributes[job_id]
			return job_attributes && job_attributes[required_attribute_id] == true
		end
		local filtered = {}
		for _, job in ipairs(jobs) do
			if jobHasRequiredAbility(job.job_id) then
				table.insert(filtered, job)
			end
		end
		jobs = filtered
	end
	local footer_h = 50
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(500, (64 * 8) + 30 + footer_h)
	fr:SetTitle(title)
	fr:Center()

	local list = vgui.Create("dank_ui.searchable_list", fr)
	list:SetPos(0, 30)
	list:SetSize(fr:GetWide(), fr:GetTall() - 30 - footer_h)

	local grant_btn = vgui.Create("DButton", fr)
	grant_btn:SetText(grant_button_text)
	grant_btn:SetSkin("material_dark")
	grant_btn:SetPos(10, fr:GetTall() - footer_h + 5)
	grant_btn:SetSize(fr:GetWide() - 20, 36)

	local selected_job_id
	local row_panels = {}

	local function setSelectedJob(job_id)
		selected_job_id = job_id
		for row_job_id, row_panel in pairs(row_panels) do
			row_panel.selected = row_job_id == job_id
		end
	end

	if #jobs == 0 then
		local empty_text = exclude_own_jobs
			&& "No other players' custom jobs to grant. You can only grant access to jobs owned by someone else."
			|| "No custom jobs found."
		if required_attribute_id then
			empty_text = "No eligible custom jobs found. This model can only be granted to jobs with the " .. Jobs.ModelAttributeRequiredAbilityName(required_attribute_id) .. " ability."
		end
		local empty = DankUI.CreateLabel(fr, empty_text, "dank_ui.small")
		empty:SetPos(10, list.y + 40)
		empty:SetWide(fr:GetWide() - 20)
		empty:SetWrap(true)
		empty:SetAutoStretchVertical(true)
	else
		for _, job in ipairs(jobs) do
			local already_granted = granted_job_ids[job.job_id] == true
			local search_ids = {job.name, tostring(job.job_id), job.owner_steamid}
			local owner_steamid64 = util.SteamIDTo64(job.owner_steamid)
			if owner_steamid64 != "0" then
				table.insert(search_ids, owner_steamid64)
			end
			local row = vgui.Create("DPanel", list)
			row:SetHeight(64)
			row.ID = job.name .. "|" .. tostring(job.job_id)
			row.IDs = search_ids
			row.selected = false
			row.already_granted = already_granted
			row_panels[job.job_id] = row

			row.Paint = function(self, w, h)
				local bg = DankUI.Panel
				if already_granted then
					bg = Color(46, 46, 46, 160)
				elseif self.selected then
					bg = Color(0, 50, 0, 80)
				elseif self.Hovered then
					bg = Color(55, 55, 55, 140)
				end
				draw.RoundedBox(0, 0, 0, w, h, bg)
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawOutlinedRect(0, 0, w, h)
			end

			local icon_panel = vgui.Create("DPanel", row)
			icon_panel:SetSize(64, 64)
			icon_panel:SetPos(0, 0)
			icon_panel.Paint = function(self, w, h)
				draw.RoundedBox(0, 0, 0, w, h, job.color)
				surface.SetDrawColor(DankUI.Outline)
				surface.DrawLine(w - 1, 0, w - 1, h)
			end

			local icon = vgui.Create("SpawnIcon", icon_panel)
			icon:SetSize(64, 64)
			icon:SetPos(0, 0)
			icon:SetModel(isstring(job.model) && job.model || job.model[1])
			icon:SetMouseInputEnabled(false)

			local verify = vgui.Create("DButton", row)
			verify:SetSize(92, 28)
			verify:SetText("Verify Owner")
			verify.DoClick = function()
				openOwnerSteamProfile(job.owner_steamid)
			end

			local job_name = vgui.Create("DLabel", row)
			job_name:SetText(job.name)
			job_name:SetFont("dank_ui.small")
			job_name:SetTextColor(DankUI.TextColor)
			job_name:SizeToContents()
			job_name:SetWide(job_name:GetWide() + 1)

			local job_meta = vgui.Create("DLabel", row)
			job_meta:SetFont("dank_ui.small")
			job_meta:SetTextColor(Color(180, 180, 180))
			local meta_text = "#" .. tostring(job.job_id) .. " | " .. job.owner_steamid
			if already_granted then
				meta_text = meta_text .. " | already granted"
			end
			job_meta:SetText(meta_text)
			job_meta:SizeToContents()
			job_meta:SetWide(job_meta:GetWide() + 1)

			row.PerformLayout = function(self, w, h)
				verify:SetPos(w - verify:GetWide() - 8, h / 2 - verify:GetTall() / 2)
				job_name:SetPos(icon_panel:GetWide() + 5, 14)
				job_meta:SetPos(icon_panel:GetWide() + 5, 36)
			end

			if !already_granted then
				row:SetCursor("hand")
				row.OnMousePressed = function()
					setSelectedJob(job.job_id)
				end
			end

			list:AddItem(row)
		end
	end

	grant_btn.DoClick = function()
		if !selected_job_id then
			Cloud.Notify("Select a job from the list.")
			return
		end
		if granted_job_ids[selected_job_id] then
			Cloud.Notify("That job already has access.")
			return
		end
		local confirm = vgui.Create("dank_ui.confirm")
		confirm:SetQuestion(confirm_text(selected_job_id))
		confirm.OnYes = function()
			on_grant(selected_job_id)
			confirm:Remove()
			fr:Remove()
		end
	end
end

local function getPrivateAddPrice(attribute_id)
	local attr = Jobs.Attributes[attribute_id]
	return attr and attr.price or 0
end

local function openTransferDialog(attribute_id, display_name, on_success)
	local add_price = getPrivateAddPrice(attribute_id)
	local transfer_cost = Jobs.Privates.GetTransferCost(attribute_id)
	openSteamIDDialog(
		"Transfer Ownership",
		"Transfer | " .. transfer_cost .. " credits",
		function(target_steamid)
			return "Transfer ownership of " .. display_name .. " to\n" .. target_steamid .. " for " .. transfer_cost .. " credits?\n\nThe user still will need to pay to add it to their job, " .. add_price .. " job credits."
		end,
		function(target_steamid)
			if !Jobs.CanAfford(LocalPlayer(), transfer_cost) then
				Cloud.Notify("You do not have enough job credits.")
				return
			end
			net.Start("Jobs.Privates.Transfer")
				net.WriteString(attribute_id)
				net.WriteString(target_steamid)
			net.SendToServer()
		end
	)
end

local function buildGrantedJobIdMap(grantees)
	local granted_job_ids = {}
	for _, grant in ipairs(grantees or {}) do
		if grant.job_id then
			granted_job_ids[grant.job_id] = true
		end
	end
	return granted_job_ids
end

local function openGrantDialog(attribute_id, display_name, grantees)
	local add_price = getPrivateAddPrice(attribute_id)
	Jobs.Privates.OpenGrantJobPicker({
		title = "Grant Job Access | " .. display_name,
		grant_button_text = "Grant Access (free)",
		granted_job_ids = buildGrantedJobIdMap(grantees),
		exclude_own_jobs = true,
		required_attribute_id = Jobs.ModelAttributeRequiredAbility(attribute_id),
		confirm_text = function(job_id)
			return "Grant job #" .. job_id .. " access to " .. display_name .. "?\n\nThat job's owner still pays " .. add_price .. " job credits to add it to that job.\n\nThis cannot be revoked."
		end,
		on_grant = function(job_id)
			net.Start("Jobs.Privates.GrantAccess")
				net.WriteString(attribute_id)
				net.WriteUInt(job_id, 11)
			net.SendToServer()
		end,
	})
end

local function openPersonalGrantDialog(attribute_id, display_name, claim_price)
	openSteamIDDialog(
		"Grant Personal Slot",
		"Grant Personal Slot (free)",
		function(target_steamid)
			return "Grant a personal slot for " .. display_name .. " to\n" .. target_steamid .. "?\n\nThey still pay " .. claim_price .. " job credits to claim it in My Privates.\n\nThis cannot be revoked."
		end,
		function(target_steamid)
			net.Start("Jobs.Privates.GrantPersonal")
				net.WriteString(attribute_id)
				net.WriteString(target_steamid)
			net.SendToServer()
		end
	)
end

local function findOwnedRow(payload, attribute_id)
	for _, row in ipairs(payload.owned or {}) do
		if row.id == attribute_id then
			return row
		end
	end
end

local function addListButton(scroll, text, subtitle, clickable, on_click)
	local btn = vgui.Create("DButton", scroll)
	btn:SetText("")
	btn:SetHeight(subtitle && 48 || 36)
	btn.Paint = function(self, w, h)
		local bg = DankUI.Panel
		if clickable && self.Hovered then
			bg = Color(55, 55, 55, 140)
		elseif !clickable then
			bg = Color(46, 46, 46, 180)
		end
		draw.RoundedBox(0, 0, 0, w, h, bg)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	btn.PaintOver = function(self, w, h)
		draw.SimpleText(text, "dank_ui.small", 8, 6, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		if subtitle then
			draw.SimpleText(subtitle, "dank_ui.small", 8, 24, Color(180, 180, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end
	if clickable then
		btn:SetCursor("hand")
		btn.DoClick = on_click
	end
	scroll:AddItem(btn)
	return btn
end

local function openOwnedDetailMenu(row, on_refresh)
	if IsValid(Jobs.Privates.DetailFrame) then
		Jobs.Privates.DetailFrame:Remove()
	end

	local fr = vgui.Create("dank_ui.frame")
	Jobs.Privates.DetailFrame = fr
	fr:SetSize(ScrW() * 0.38, ScrH() * 0.62)
	fr:SetTitle(row.name)
	fr:Center()
	fr.OnRemove = function()
		if Jobs.Privates.DetailFrame == fr then
			Jobs.Privates.DetailFrame = nil
		end
	end

	local scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetPos(0, 30)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - 80)

	local meta = DankUI.CreateLabel(scroll, row.id .. " | " .. row.category .. " | add to a job: " .. row.price .. " credits", "dank_ui.small")
	scroll:AddItem(meta)

	local jobs = row.jobs or {}
	local jobs_header = DankUI.CreateLabel(scroll, "Jobs (" .. #jobs .. ")", "dank_ui.medium")
	scroll:AddItem(jobs_header)
	if #jobs == 0 then
		local none = DankUI.CreateLabel(scroll, "Not on any custom jobs yet.", "dank_ui.small")
		scroll:AddItem(none)
	else
		for _, job in ipairs(jobs) do
			local job_subtitle = job.is_yours && "Your job" || ("Owner: " .. (job.owner_steamid != "" && job.owner_steamid || "Unknown"))
			addListButton(scroll, job.name, job_subtitle, false)
		end
	end

	local grantees = row.grantees or {}
	local grants_header = DankUI.CreateLabel(scroll, "Granted jobs (" .. #grantees .. ")", "dank_ui.medium")
	scroll:AddItem(grants_header)
	if #grantees == 0 then
		local none = DankUI.CreateLabel(scroll, "No jobs have been granted access yet.", "dank_ui.small")
		scroll:AddItem(none)
	else
		for _, grant in ipairs(grantees) do
			local subtitle = grant.job_name .. " | " .. (grant.owner_steamid != "" && grant.owner_steamid || "Unknown owner")
			addListButton(scroll, "Job #" .. tostring(grant.job_id), subtitle, false)
		end
	end

	if Jobs.Privates.CanHavePersonalSlot(row.id) then
		local personal = row.personal or {}
		local personal_header = DankUI.CreateLabel(scroll, "Personal slots (" .. #personal .. ")", "dank_ui.medium")
		scroll:AddItem(personal_header)
		if #personal == 0 then
			local none = DankUI.CreateLabel(scroll, "No personal slots granted yet.", "dank_ui.small")
			scroll:AddItem(none)
		else
			for _, entry in ipairs(personal) do
				local subtitle = entry.claimed && "Claimed" || "Not claimed yet"
				addListButton(scroll, entry.steamid, subtitle, false)
			end
		end

		local personal_grant = vgui.Create("DButton", scroll)
		personal_grant:SetText("Grant Personal Slot")
		personal_grant:SetHeight(30)
		personal_grant.DoClick = function()
			if IsValid(Jobs.Privates.MenuFrame) then
				Jobs.Privates.MenuFrame.PendingOwnedDetailId = row.id
			end
			openPersonalGrantDialog(row.id, row.name, row.personal_price or 0)
		end
		scroll:AddItem(personal_grant)
	end

	local grant = vgui.Create("DButton", fr)
	grant:SetSize(fr:GetWide() / 2 - 15, 40)
	grant:SetPos(10, fr:GetTall() - 50)
	grant:SetText("Grant Access")
	grant.DoClick = function()
		if IsValid(Jobs.Privates.MenuFrame) then
			Jobs.Privates.MenuFrame.PendingOwnedDetailId = row.id
		end
		openGrantDialog(row.id, row.name, row.grantees)
	end

	if Jobs.Privates.ClientOwns(row.id) then
		local transfer = vgui.Create("DButton", fr)
		transfer:SetSize(fr:GetWide() / 2 - 15, 40)
		transfer:SetPos(fr:GetWide() / 2 + 5, fr:GetTall() - 50)
		transfer:SetText("Transfer Ownership")
		transfer.DoClick = function()
			if IsValid(Jobs.Privates.MenuFrame) then
				Jobs.Privates.MenuFrame.PendingOwnedDetailId = nil
			end
			openTransferDialog(row.id, row.name)
		end
	end
end

local function populateOwnedScroll(scroll, owned, on_select)
	scroll:Reset()
	local header = DankUI.CreateLabel(scroll, "Owned (" .. #owned .. ")", "dank_ui.medium")
	scroll:AddItem(header)
	if #owned == 0 then
		local empty = DankUI.CreateLabel(scroll, "You do not own any private items.", "dank_ui.small")
		scroll:AddItem(empty)
		return
	end
	for _, row in ipairs(owned) do
		local job_count = #(row.jobs or {})
		local grant_count = #(row.grantees or {})
		local subtitle = row.id .. " | on " .. job_count .. " job(s) | " .. grant_count .. " job grant(s)"
		addListButton(scroll, row.name, subtitle, true, function()
			on_select(row)
		end)
	end
end

local function openGrantedRowMenu(row)
	local owner_steamid = row.owner_steamid != "" && row.owner_steamid || "Unknown"
	local job_label = row.job_name || ("Job #" .. tostring(row.job_id or "?"))
	local menu = DermaMenu()
	menu:AddOption("Copy owner SteamID", function()
		SetClipboardText(owner_steamid)
		Cloud.Notify("Copied owner SteamID.")
	end):SetIcon("icon16/page_copy.png")
	if row.job_id then
		menu:AddOption("Copy job id", function()
			SetClipboardText(tostring(row.job_id))
			Cloud.Notify("Copied job id.")
		end):SetIcon("icon16/page_copy.png")
	end
	menu:Open()
end

local function openPersonalClaimConfirm(row)
	local claim_price = row.personal_price or 0
	if !Jobs.CanAfford(LocalPlayer(), claim_price) then
		DarkRP.NotifyWithID("You do not have enough job credits.")
		return
	end
	local confirm = vgui.Create("dank_ui.confirm")
	local usage_text = row.type == "model" && "You can wear it on any job except CP, terrorist, staff and mutant jobs." || "The weapon will be given to you on every spawn."
	confirm:SetQuestion("Claim your personal slot for " .. row.name .. " for " .. claim_price .. " job credits?\n\n" .. usage_text)
	confirm.OnYes = function()
		net.Start("Jobs.Privates.ClaimPersonal")
			net.WriteString(row.id)
		net.SendToServer()
		confirm:Remove()
	end
end

local function openPersonalTransferDialog(row)
	openSteamIDDialog(
		"Transfer Personal Slot",
		"Transfer | " .. Jobs.PersonalSlotTransferCost .. " credits",
		function(target_steamid)
			local claim_price = row.claimed && Jobs.PersonalSlotReclaimCost || (row.personal_price or 0)
			return "Transfer your personal slot for " .. row.name .. " to\n" .. target_steamid .. " for " .. Jobs.PersonalSlotTransferCost .. " credits?\n\nThey pay " .. claim_price .. " job credits to claim it before they can use it."
		end,
		function(target_steamid)
			if !Jobs.CanAfford(LocalPlayer(), Jobs.PersonalSlotTransferCost) then
				DarkRP.NotifyWithID("You do not have enough job credits.")
				return
			end
			net.Start("Jobs.Privates.TransferPersonal")
				net.WriteString(row.id)
				net.WriteString(target_steamid)
			net.SendToServer()
		end
	)
end

local function openPersonalRowMenu(row)
	local owner_steamid = row.owner_steamid != "" && row.owner_steamid || "Unknown"
	local menu = DermaMenu()
	if !row.claimed then
		menu:AddOption("Claim | " .. (row.personal_price or 0) .. " credits", function()
			openPersonalClaimConfirm(row)
		end):SetIcon("icon16/money_add.png")
	elseif row.type == "model" then
		menu:AddOption("Wear", function()
			net.Start("Jobs.Privates.WearPersonalModel")
				net.WriteString(row.id)
			net.SendToServer()
		end):SetIcon("icon16/user_suit.png")
		menu:AddOption("Take off", function()
			net.Start("Jobs.Privates.TakeOffPersonalModel")
				net.WriteString(row.id)
			net.SendToServer()
		end):SetIcon("icon16/user_delete.png")
	end
	menu:AddOption("Transfer | " .. Jobs.PersonalSlotTransferCost .. " credits", function()
		openPersonalTransferDialog(row)
	end):SetIcon("icon16/arrow_right.png")
	menu:AddOption("Copy owner SteamID", function()
		SetClipboardText(owner_steamid)
		DarkRP.NotifyWithID("Copied owner SteamID.")
	end):SetIcon("icon16/page_copy.png")
	menu:Open()
end

local function populateGrantedScroll(scroll, granted, personal)
	scroll:Reset()
	local header = DankUI.CreateLabel(scroll, "Granted access (" .. #granted .. ")", "dank_ui.medium")
	scroll:AddItem(header)
	if #granted == 0 then
		local empty = DankUI.CreateLabel(scroll, "No private access granted by other players.", "dank_ui.small")
		scroll:AddItem(empty)
	else
		for _, row in ipairs(granted) do
			local owner_steamid = row.owner_steamid != "" && row.owner_steamid || "Unknown"
			local job_label = row.job_name || ("Job #" .. tostring(row.job_id or "?"))
			addListButton(scroll, row.name, job_label .. " | owner " .. owner_steamid, true, function()
				openGrantedRowMenu(row)
			end)
		end
	end

	personal = personal or {}
	local personal_header = DankUI.CreateLabel(scroll, "Personal slots (" .. #personal .. ")", "dank_ui.medium")
	scroll:AddItem(personal_header)
	if #personal == 0 then
		local empty = DankUI.CreateLabel(scroll, "No personal slots granted to you.", "dank_ui.small")
		scroll:AddItem(empty)
		return
	end
	for _, row in ipairs(personal) do
		local owner_steamid = row.owner_steamid != "" && row.owner_steamid || "Unknown"
		local status = row.claimed && "Claimed" || "Claim for " .. (row.personal_price or 0) .. " credits"
		addListButton(scroll, row.name, status .. " | owner " .. owner_steamid, true, function()
			openPersonalRowMenu(row)
		end)
	end
end

local function applyPrivateMenuPayload(payload, open_menu)
	if IsValid(Jobs.Privates.DetailFrame) then
		Jobs.Privates.DetailFrame:Remove()
	end

	if !IsValid(Jobs.Privates.MenuFrame) then
		if open_menu then
			Jobs.Privates.OpenMenu(payload)
		end
		return
	end

	local fr = Jobs.Privates.MenuFrame
	fr.MenuPayload = payload
	populateOwnedScroll(fr.OwnedScroll, payload.owned or {}, function(row)
		openOwnedDetailMenu(row, requestPrivatesMenu)
	end)
	populateGrantedScroll(fr.GrantedScroll, payload.granted or {}, payload.personal or {})

	if fr.PendingOwnedDetailId then
		local detail_row = findOwnedRow(payload, fr.PendingOwnedDetailId)
		fr.PendingOwnedDetailId = nil
		if detail_row then
			openOwnedDetailMenu(detail_row, requestPrivatesMenu)
		end
	end
end

function Jobs.Privates.OpenMenu(payload)
	payload = payload or {}
	local owned = payload.owned or {}
	local granted = payload.granted or {}
	local personal = payload.personal or {}

	if IsValid(Jobs.Privates.DetailFrame) then
		Jobs.Privates.DetailFrame:Remove()
	end

	if IsValid(Jobs.Privates.MenuFrame) then
		Jobs.Privates.MenuFrame:Remove()
	end

	local fr = vgui.Create("dank_ui.frame")
	Jobs.Privates.MenuFrame = fr
	fr:SetSize(ScrW() * 0.55, ScrH() * 0.7)
	fr:SetTitle("My Privates | " .. (Jobs.Credits or 0) .. " Credits")
	fr:Center()
	fr.OnRemove = function()
		if Jobs.Privates.MenuFrame == fr then
			Jobs.Privates.MenuFrame = nil
		end
	end

	local refresh = function()
		requestPrivatesMenu()
	end

	fr.UpdateCredits = function(self, amount)
		fr:SetTitle("My Privates | " .. ((Jobs.Credits or 0) + amount) .. " Credits")
	end

	local body_y = 30
	local body_h = fr:GetTall() - body_y
	local gap = 10
	local col_w = math.floor((fr:GetWide() - gap * 3) / 2)

	local owned_scroll = vgui.Create("dank_ui.scroll", fr)
	owned_scroll:SetPos(gap, body_y)
	owned_scroll:SetSize(col_w, body_h)

	local granted_scroll = vgui.Create("dank_ui.scroll", fr)
	granted_scroll:SetPos(gap * 2 + col_w, body_y)
	granted_scroll:SetSize(col_w, body_h)

	fr.OwnedScroll = owned_scroll
	fr.GrantedScroll = granted_scroll
	fr.MenuPayload = payload

	local function on_select_owned(row)
		openOwnedDetailMenu(row, function()
			refresh()
		end)
	end

	populateOwnedScroll(owned_scroll, owned, on_select_owned)
	populateGrantedScroll(granted_scroll, granted, personal)
end

net.Receive("Jobs.Privates.Sync", function()
	Jobs.Privates.Owned = net.ReadTable() or {}
	Jobs.Privates.JobGrants = net.ReadTable() or {}
	Jobs.Privates.ClaimedWeapons = net.ReadTable() or {}
	refreshPrivatesMenuIfOpen()
end)

net.Receive("Jobs.Privates.MenuUpdate", function()
	local payload = net.ReadTable() or {}
	applyPrivateMenuPayload(payload, false)
end)

net.Receive("Jobs.Privates.Open", function()
	local open_menu = net.ReadBool()
	local payload = net.ReadTable() or {}
	applyPrivateMenuPayload(payload, open_menu)
end)

concommand.Add("privates", requestPrivatesMenu)
concommand.Add("myprivates", requestPrivatesMenu)

