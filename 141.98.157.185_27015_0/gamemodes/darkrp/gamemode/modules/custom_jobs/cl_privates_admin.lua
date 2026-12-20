-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/custom_jobs/cl_privates_admin.lua
Jobs.Privates = Jobs.Privates or {}
Jobs.Privates.AdminFrame = Jobs.Privates.AdminFrame or nil

local function isPrivatesAdmin()
	return LocalPlayer():IsSuperAdmin() || (Cloud.QAMode && LocalPlayer():IsSeniorAdmin())
end

local function validateSteamIDInput(steamid)
	return string.StartWith(steamid, "STEAM_") && !string.find(steamid, ";")
end

local function requestAttributeDetail(attribute_id)
	if !isstring(attribute_id) || attribute_id == "" then
		return
	end
	net.Start("Jobs.Privates.AdminAttributeDetail")
		net.WriteString(attribute_id)
	net.SendToServer()
end

local function requestPlayerDetail(steamid)
	if !isstring(steamid) || steamid == "" then
		return
	end
	net.Start("Jobs.Privates.AdminPlayerDetail")
		net.WriteString(steamid)
	net.SendToServer()
end

local function refreshAdminBrowse()
	net.Start("Jobs.Privates.AdminOpen")
	net.SendToServer()
end

local function getWeaponCategories()
	if Jobs.AttributeCatalog && Jobs.AttributeCatalog.WeaponCategories then
		return Jobs.AttributeCatalog.WeaponCategories
	end
	return {"SWEP", "AR", "SMG", "SHOTGUN", "PISTOL", "SNIPER", "CSS", "HL2", "LMG", "OTHER"}
end

local function openAddWeaponAttributeDialog(on_done)
	local dialog = vgui.Create("dank_ui.frame")
	dialog:SetSize(480, 392)
	dialog:SetTitle("Add Weapon Attribute")
	dialog:Center()

	local y = 38
	local function addLabel(text)
		local lbl = DankUI.CreateLabel(dialog, text, "dank_ui.small")
		lbl:SetPos(10, y)
		lbl:SizeToContents()
		y = y + 18
	end

	local function addEntry(placeholder)
		local entry = vgui.Create("DTextEntry", dialog)
		entry:SetPos(10, y)
		entry:SetSize(dialog:GetWide() - 20, 24)
		if placeholder then
			entry:SetPlaceholderText(placeholder)
		end
		y = y + 34
		return entry
	end

	addLabel("Weapon class (SWEP id)")
	local class_entry = addEntry("m9k_an94")

	addLabel("Description")
	local desc_entry = addEntry("Display name (optional)")

	addLabel("Category")
	local category_combo = vgui.Create("DComboBox", dialog)
	category_combo:SetPos(10, y)
	category_combo:SetSize(dialog:GetWide() - 20, 24)
	for _, category_name in ipairs(getWeaponCategories()) do
		category_combo:AddChoice(category_name)
	end
	category_combo:ChooseOptionID(1)
	y = y + 34

	addLabel("Price (job credits, " .. Jobs.AttributeCatalog.AddPriceMin .. "-" .. Jobs.AttributeCatalog.AddPriceMax .. ")")
	local price_entry = addEntry(tostring(Jobs.AttributeCatalog.AddPriceDefault))
	price_entry:SetValue(tostring(Jobs.AttributeCatalog.AddPriceDefault))

	addLabel("Personal slot price (job credits, " .. Jobs.AttributeCatalog.AddPriceMin .. "-" .. Jobs.AttributeCatalog.AddPriceMax .. ")")
	local personal_price_entry = addEntry(tostring(Jobs.AttributeCatalog.AddPriceDefault))
	personal_price_entry:SetValue(tostring(Jobs.AttributeCatalog.AddPriceDefault))

	local private_check = vgui.Create("DCheckBoxLabel", dialog)
	private_check:SetPos(10, y)
	private_check:SetText("Private attribute")
	private_check:SetValue(false)
	private_check:SizeToContents()
	y = y + 28

	local submit = vgui.Create("DButton", dialog)
	submit:SetSize(dialog:GetWide() - 20, 32)
	submit:SetPos(10, dialog:GetTall() - 42)
	submit:SetText("Add to catalog")
	submit.DoClick = function()
		local attribute_id = string.Trim(class_entry:GetValue() or "")
		local description = string.Trim(desc_entry:GetValue() or "")
		local categories = getWeaponCategories()
		local category = category_combo:GetSelected() or categories[1]
		local price = Jobs.AttributeCatalog.ParseAddPrice(price_entry:GetValue())
		local personal_price = Jobs.AttributeCatalog.ParseAddPrice(personal_price_entry:GetValue())
		local is_private = private_check:GetChecked()

		if attribute_id == "" then
			Cloud.Notify("Enter a weapon class.")
			return
		end

		if !price || !personal_price then
			Cloud.Notify(Jobs.AttributeCatalog.AddPriceRangeMessage())
			return
		end

		net.Start("Jobs.Privates.AdminAddAttribute")
			net.WriteString(attribute_id)
			net.WriteString(description)
			net.WriteString(category)
			net.WriteUInt(price, 30)
			net.WriteUInt(personal_price, 30)
			net.WriteBool(is_private)
		net.SendToServer()

		dialog:Remove()
		if on_done then
			on_done(attribute_id)
		end
	end
end

local function openAddModelAttributeDialog(on_done)
	local dialog = vgui.Create("dank_ui.frame")
	dialog:SetSize(480, 462)
	dialog:SetTitle("Add Model Attribute")
	dialog:Center()

	local y = 38
	local function addLabel(text)
		local lbl = DankUI.CreateLabel(dialog, text, "dank_ui.small")
		lbl:SetPos(10, y)
		lbl:SizeToContents()
		y = y + 18
	end

	local function addEntry(placeholder)
		local entry = vgui.Create("DTextEntry", dialog)
		entry:SetPos(10, y)
		entry:SetSize(dialog:GetWide() - 20, 24)
		if placeholder then
			entry:SetPlaceholderText(placeholder)
		end
		y = y + 34
		return entry
	end

	addLabel("Attribute id (no spaces)")
	local id_entry = addEntry("pm_tagilla")

	addLabel("Display name")
	local name_entry = addEntry("Name players will see")

	addLabel("Model path")
	local model_entry = addEntry("models/player/example.mdl")

	local preview = vgui.Create("SpawnIcon", dialog)
	preview:SetSize(64, 64)
	preview:SetPos(10, y)
	preview:SetMouseInputEnabled(false)
	y = y + 74

	model_entry:SetUpdateOnType(true)
	model_entry.OnValueChange = function(self, v)
		v = string.Trim(v or "")
		if table.HasValue(player_manager.AllValidModels(), v) then
			preview:SetModel(v)
		end
	end

	addLabel("Price (job credits, " .. Jobs.AttributeCatalog.AddPriceMin .. "-" .. Jobs.AttributeCatalog.AddPriceMax .. ")")
	local price_entry = addEntry(tostring(Jobs.AttributeCatalog.AddPriceDefault))
	price_entry:SetValue(tostring(Jobs.AttributeCatalog.AddPriceDefault))

	addLabel("Personal slot price (job credits, " .. Jobs.AttributeCatalog.AddPriceMin .. "-" .. Jobs.AttributeCatalog.AddPriceMax .. ")")
	local personal_price_entry = addEntry(tostring(Jobs.AttributeCatalog.AddPriceDefault))
	personal_price_entry:SetValue(tostring(Jobs.AttributeCatalog.AddPriceDefault))

	local submit = vgui.Create("DButton", dialog)
	submit:SetSize(dialog:GetWide() - 20, 32)
	submit:SetPos(10, dialog:GetTall() - 42)
	submit:SetText("Add to catalog")
	submit.DoClick = function()
		local attribute_id = string.Trim(id_entry:GetValue() or "")
		local display_name = string.Trim(name_entry:GetValue() or "")
		local model_path = string.Trim(model_entry:GetValue() or "")
		local price = Jobs.AttributeCatalog.ParseAddPrice(price_entry:GetValue())
		local personal_price = Jobs.AttributeCatalog.ParseAddPrice(personal_price_entry:GetValue())

		if attribute_id == "" then
			DarkRP.NotifyWithID("Enter an attribute id.")
			return
		end

		if !table.HasValue(player_manager.AllValidModels(), model_path) then
			DarkRP.NotifyWithID("Not a registered player model: " .. model_path)
			return
		end

		if !price || !personal_price then
			DarkRP.NotifyWithID(Jobs.AttributeCatalog.AddPriceRangeMessage())
			return
		end

		net.Start("Jobs.Privates.AdminAddModelAttribute")
			net.WriteString(attribute_id)
			net.WriteString(display_name)
			net.WriteString(model_path)
			net.WriteUInt(price, 30)
			net.WriteUInt(personal_price, 30)
		net.SendToServer()

		dialog:Remove()
		if on_done then
			on_done(attribute_id)
		end
	end
end

local function submitAdminAssign(attribute_id, owner_steamid, on_done)
	if attribute_id == "" then
		Cloud.Notify("Enter an attribute id.")
		return
	end
	if !validateSteamIDInput(owner_steamid) then
		Cloud.Notify("Not a valid steamid.")
		return
	end
	local confirm = vgui.Create("dank_ui.confirm")
	confirm:SetQuestion("Assign owner of " .. attribute_id .. " to\n" .. owner_steamid .. "?")
	confirm.OnYes = function()
		net.Start("Jobs.Privates.AdminAssignOwner")
			net.WriteString(attribute_id)
			net.WriteString(owner_steamid)
		net.SendToServer()
		confirm:Remove()
		if on_done then
			on_done(attribute_id)
		end
	end
end

local function submitAdminGrantPersonal(attribute_id, target_steamid, on_done)
	if attribute_id == "" then
		DarkRP.NotifyWithID("Enter an attribute id.")
		return
	end
	if !validateSteamIDInput(target_steamid) then
		DarkRP.NotifyWithID("Not a valid steamid.")
		return
	end
	local confirm = vgui.Create("dank_ui.confirm")
	confirm:SetQuestion("Grant a personal slot for " .. attribute_id .. " to\n" .. target_steamid .. "?")
	confirm.OnYes = function()
		net.Start("Jobs.Privates.AdminGrantPersonal")
			net.WriteString(attribute_id)
			net.WriteString(target_steamid)
		net.SendToServer()
		confirm:Remove()
		if on_done then
			on_done(attribute_id)
		end
	end
end

local function openAdminGrantPicker(attribute_id, on_done)
	if attribute_id == "" then
		Cloud.Notify("Enter an attribute id.")
		return
	end
	Jobs.Privates.OpenGrantJobPicker({
		title = "Admin Grant Job | " .. attribute_id,
		grant_button_text = "Grant Access",
		exclude_own_jobs = false,
		required_attribute_id = Jobs.ModelAttributeRequiredAbility(attribute_id),
		confirm_text = function(job_id)
			return "Grant job #" .. job_id .. " access to " .. attribute_id .. "?"
		end,
		on_grant = function(job_id)
			net.Start("Jobs.Privates.AdminGrantAccess")
				net.WriteString(attribute_id)
				net.WriteUInt(job_id, 11)
			net.SendToServer()
			if on_done then
				on_done(attribute_id)
			end
		end,
	})
end

local function openAdminTransferDialog(attribute_id, display_name, current_owner, on_done)
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(440, 170)
	fr:SetTitle("Force Transfer Ownership")
	fr:Center()

	local label = DankUI.CreateLabel(fr, display_name, "dank_ui.medium")
	label:SetPos(10, 38)
	label:SizeToContents()

	local owner = DankUI.CreateLabel(fr, "Current owner: " .. (current_owner != "" && current_owner || "Unassigned"), "dank_ui.small")
	owner:SetPos(10, 62)
	owner:SizeToContents()

	local entry = vgui.Create("DTextEntry", fr)
	entry:SetPos(10, 88)
	entry:SetSize(fr:GetWide() - 20, 28)
	entry:SetPlaceholderText("New owner SteamID")

	local transfer = vgui.Create("DButton", fr)
	transfer:SetSize(fr:GetWide() - 20, 30)
	transfer:SetPos(10, fr:GetTall() - 40)
	transfer:SetText("Force Transfer")
	transfer.DoClick = function()
		local new_steamid = string.Trim(entry:GetValue() or "")
		if !validateSteamIDInput(new_steamid) then
			Cloud.Notify("Not a valid steamid.")
			return
		end
		local confirm = vgui.Create("dank_ui.confirm")
		confirm:SetQuestion("Force transfer ownership of " .. display_name .. " to\n" .. new_steamid .. "?")
		confirm.OnYes = function()
			net.Start("Jobs.Privates.AdminTransfer")
				net.WriteString(attribute_id)
				net.WriteString(new_steamid)
			net.SendToServer()
			confirm:Remove()
			fr:Remove()
			if on_done then
				on_done(attribute_id)
			end
		end
	end
end

local function openEditWeaponAttributeDialog(row)
	local dialog = vgui.Create("dank_ui.frame")
	dialog:SetSize(480, 360)
	dialog:SetTitle("Edit Weapon Attribute")
	dialog:Center()

	local y = 38
	local function addLabel(text)
		local lbl = DankUI.CreateLabel(dialog, text, "dank_ui.small")
		lbl:SetPos(10, y)
		lbl:SizeToContents()
		y = y + 18
	end

	local function addEntry(placeholder)
		local entry = vgui.Create("DTextEntry", dialog)
		entry:SetPos(10, y)
		entry:SetSize(dialog:GetWide() - 20, 24)
		if placeholder then
			entry:SetPlaceholderText(placeholder)
		end
		y = y + 34
		return entry
	end

	addLabel("Weapon class (cannot change)")
	local class_entry = addEntry()
	class_entry:SetValue(row.id)
	class_entry:SetEnabled(false)

	addLabel("Description")
	local desc_entry = addEntry("Display name")
	desc_entry:SetValue(row.name or "")

	addLabel("Category")
	local category_combo = vgui.Create("DComboBox", dialog)
	category_combo:SetPos(10, y)
	category_combo:SetSize(dialog:GetWide() - 20, 24)
	local selected_category = 1
	for i, category_name in ipairs(getWeaponCategories()) do
		category_combo:AddChoice(category_name)
		if category_name == row.category then
			selected_category = i
		end
	end
	category_combo:ChooseOptionID(selected_category)
	y = y + 34

	addLabel("Price (job credits, " .. Jobs.AttributeCatalog.AddPriceMin .. "-" .. Jobs.AttributeCatalog.AddPriceMax .. ")")
	local price_entry = addEntry(tostring(Jobs.AttributeCatalog.AddPriceDefault))
	price_entry:SetValue(tostring(row.price or Jobs.AttributeCatalog.AddPriceDefault))

	addLabel("Personal slot price (job credits, " .. Jobs.AttributeCatalog.AddPriceMin .. "-" .. Jobs.AttributeCatalog.AddPriceMax .. ")")
	local personal_price_entry = addEntry(tostring(Jobs.AttributeCatalog.AddPriceDefault))
	personal_price_entry:SetValue(tostring(row.personal_price or Jobs.AttributeCatalog.AddPriceDefault))

	local submit = vgui.Create("DButton", dialog)
	submit:SetSize(dialog:GetWide() - 20, 32)
	submit:SetPos(10, dialog:GetTall() - 42)
	submit:SetText("Save changes")
	submit.DoClick = function()
		local description = string.Trim(desc_entry:GetValue() or "")
		local categories = getWeaponCategories()
		local category = category_combo:GetSelected() or categories[1]
		local price = Jobs.AttributeCatalog.ParseAddPrice(price_entry:GetValue())
		local personal_price = Jobs.AttributeCatalog.ParseAddPrice(personal_price_entry:GetValue())

		if !price || !personal_price then
			DarkRP.NotifyWithID(Jobs.AttributeCatalog.AddPriceRangeMessage())
			return
		end

		net.Start("Jobs.Privates.AdminEditAttribute")
			net.WriteString(row.id)
			net.WriteString(description)
			net.WriteString(category)
			net.WriteUInt(price, 30)
			net.WriteUInt(personal_price, 30)
		net.SendToServer()

		dialog:Remove()
		if IsValid(Jobs.Privates.AdminFrame) then
			Jobs.Privates.AdminFrame.SelectedAttributeId = row.id
		end
	end
end

local function openEditModelAttributeDialog(row)
	local dialog = vgui.Create("dank_ui.frame")
	dialog:SetSize(480, 300)
	dialog:SetTitle("Edit Model Attribute")
	dialog:Center()

	local y = 38
	local function addLabel(text)
		local lbl = DankUI.CreateLabel(dialog, text, "dank_ui.small")
		lbl:SetPos(10, y)
		lbl:SizeToContents()
		y = y + 18
	end

	local function addEntry(placeholder)
		local entry = vgui.Create("DTextEntry", dialog)
		entry:SetPos(10, y)
		entry:SetSize(dialog:GetWide() - 20, 24)
		if placeholder then
			entry:SetPlaceholderText(placeholder)
		end
		y = y + 34
		return entry
	end

	local attr = Jobs.Attributes[row.id]
	addLabel("Model (cannot change)")
	local model_entry = addEntry()
	model_entry:SetValue(attr && attr.model || row.id)
	model_entry:SetEnabled(false)

	addLabel("Display name")
	local name_entry = addEntry("Name players will see")
	name_entry:SetValue(row.name or "")

	addLabel("Price (job credits, " .. Jobs.AttributeCatalog.AddPriceMin .. "-" .. Jobs.AttributeCatalog.AddPriceMax .. ")")
	local price_entry = addEntry(tostring(Jobs.AttributeCatalog.AddPriceDefault))
	price_entry:SetValue(tostring(row.price or Jobs.AttributeCatalog.AddPriceDefault))

	addLabel("Personal slot price (job credits, " .. Jobs.AttributeCatalog.AddPriceMin .. "-" .. Jobs.AttributeCatalog.AddPriceMax .. ")")
	local personal_price_entry = addEntry(tostring(Jobs.AttributeCatalog.AddPriceDefault))
	personal_price_entry:SetValue(tostring(row.personal_price or Jobs.AttributeCatalog.AddPriceDefault))

	local submit = vgui.Create("DButton", dialog)
	submit:SetSize(dialog:GetWide() - 20, 32)
	submit:SetPos(10, dialog:GetTall() - 42)
	submit:SetText("Save changes")
	submit.DoClick = function()
		local display_name = string.Trim(name_entry:GetValue() or "")
		local price = Jobs.AttributeCatalog.ParseAddPrice(price_entry:GetValue())
		local personal_price = Jobs.AttributeCatalog.ParseAddPrice(personal_price_entry:GetValue())

		if !price || !personal_price then
			DarkRP.NotifyWithID(Jobs.AttributeCatalog.AddPriceRangeMessage())
			return
		end

		net.Start("Jobs.Privates.AdminEditAttribute")
			net.WriteString(row.id)
			net.WriteString(display_name)
			net.WriteString("MODEL")
			net.WriteUInt(price, 30)
			net.WriteUInt(personal_price, 30)
		net.SendToServer()

		dialog:Remove()
		if IsValid(Jobs.Privates.AdminFrame) then
			Jobs.Privates.AdminFrame.SelectedAttributeId = row.id
		end
	end
end

local function addScrollButton(scroll, text, subtitle, on_click)
	local btn = vgui.Create("DButton", scroll)
	btn:SetText("")
	btn:SetHeight(subtitle && 48 || 32)
	btn.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, self.Hovered and Color(55, 55, 55, 140) or DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	btn.PaintOver = function(self, w, h)
		draw.SimpleText(text, "dank_ui.small", 8, 6, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		if subtitle then
			draw.SimpleText(subtitle, "dank_ui.small", 8, 24, Color(180, 180, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end
	btn.DoClick = on_click
	scroll:AddItem(btn)
	return btn
end

local function addGranteeRow(scroll, attribute_id, grant)
	local row = vgui.Create("DPanel", scroll)
	row:SetTall(48)
	row.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local title = "Job #" .. tostring(grant.job_id)
	local subtitle = (grant.job_name or "") .. " | " .. (grant.owner_steamid != "" && grant.owner_steamid || "Unknown")

	local info = vgui.Create("DButton", row)
	info:SetText("")
	info.Paint = function() end
	info.PaintOver = function(self, w, h)
		draw.SimpleText(title, "dank_ui.small", 8, 6, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(subtitle, "dank_ui.small", 8, 24, Color(180, 180, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	info.DoClick = function()
		if grant.owner_steamid && grant.owner_steamid != "" then
			requestPlayerDetail(grant.owner_steamid)
		end
	end

	local revoke = vgui.Create("DButton", row)
	revoke:SetText("Revoke")
	revoke:SetSize(72, 28)
	revoke.DoClick = function()
		local confirm = vgui.Create("dank_ui.confirm")
		confirm:SetQuestion(
			"Revoke grant for job #" .. tostring(grant.job_id) .. " (" .. (grant.job_name or "Unknown") .. ")?\n\nThat job will lose shop access. If they already added this private to the job, it will be removed live."
		)
		confirm.OnYes = function()
			net.Start("Jobs.Privates.AdminRevokeGrant")
				net.WriteString(attribute_id)
				net.WriteUInt(grant.job_id, 11)
			net.SendToServer()
			confirm:Remove()
		end
	end

	row.PerformLayout = function(self, w, h)
		revoke:SetPos(w - revoke:GetWide() - 8, h / 2 - revoke:GetTall() / 2)
		info:SetPos(0, 0)
		info:SetSize(w - revoke:GetWide() - 16, h)
	end

	scroll:AddItem(row)
	return row
end

local function addPersonalRow(scroll, attribute_id, entry)
	local row = vgui.Create("DPanel", scroll)
	row:SetTall(48)
	row.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local title = entry.steamid
	local subtitle = entry.claimed && "Claimed" || "Not claimed yet"

	local info = vgui.Create("DButton", row)
	info:SetText("")
	info.Paint = function() end
	info.PaintOver = function(self, w, h)
		draw.SimpleText(title, "dank_ui.small", 8, 6, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(subtitle, "dank_ui.small", 8, 24, Color(180, 180, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	info.DoClick = function()
		requestPlayerDetail(entry.steamid)
	end

	local revoke = vgui.Create("DButton", row)
	revoke:SetText("Revoke")
	revoke:SetSize(72, 28)
	revoke.DoClick = function()
		local question = "Revoke the personal slot for\n" .. entry.steamid .. "?"
		if entry.claimed then
			question = question .. "\n\nThe weapon will be taken from them."
		end
		local confirm = vgui.Create("dank_ui.confirm")
		confirm:SetQuestion(question)
		confirm.OnYes = function()
			net.Start("Jobs.Privates.AdminRevokePersonal")
				net.WriteString(attribute_id)
				net.WriteString(entry.steamid)
			net.SendToServer()
			confirm:Remove()
		end
	end

	row.PerformLayout = function(self, w, h)
		revoke:SetPos(w - revoke:GetWide() - 8, h / 2 - revoke:GetTall() / 2)
		info:SetPos(0, 0)
		info:SetSize(w - revoke:GetWide() - 16, h)
	end

	scroll:AddItem(row)
	return row
end

local function addAttributeRow(scroll, row, owner_text, on_select)
	local panel = vgui.Create("DPanel", scroll)
	panel:SetTall(48)
	panel.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local info = vgui.Create("DButton", panel)
	info:SetText("")
	info.Paint = function() end
	info.PaintOver = function(self, w, h)
		draw.SimpleText(row.name, "dank_ui.small", 8, 6, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(row.id .. " | " .. owner_text, "dank_ui.small", 8, 24, Color(180, 180, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	info.DoClick = function()
		on_select(row.id)
	end

	local edit = vgui.Create("DButton", panel)
	edit:SetText("Edit")
	edit:SetSize(72, 28)
	edit.DoClick = function()
		if row.type == "model" then
			openEditModelAttributeDialog(row)
		else
			openEditWeaponAttributeDialog(row)
		end
	end

	panel.PerformLayout = function(self, w, h)
		edit:SetPos(w - edit:GetWide() - 8, h / 2 - edit:GetTall() / 2)
		info:SetPos(0, 0)
		info:SetSize(w - edit:GetWide() - 16, h)
	end

	scroll:AddItem(panel)
	return panel
end

local function populateAttributeScroll(scroll, attributes, on_select)
	scroll:Reset()
	local header = DankUI.CreateLabel(scroll, "Private attributes (" .. #attributes .. ")", "dank_ui.medium")
	scroll:AddItem(header)
	for _, row in ipairs(attributes) do
		local owner_text = row.owner_steamid != "" && row.owner_steamid || "No owner"
		if row.type == "weapon" || row.type == "model" then
			addAttributeRow(scroll, row, owner_text, on_select)
		else
			addScrollButton(scroll, row.name, row.id .. " | " .. owner_text, function()
				on_select(row.id)
			end)
		end
	end
end

local function populatePlayerScroll(scroll, players, on_select)
	scroll:Reset()
	local header = DankUI.CreateLabel(scroll, "Players (" .. #players .. ")", "dank_ui.medium")
	scroll:AddItem(header)
	for _, row in ipairs(players) do
		local subtitle = "Owns " .. row.owned_count .. " | Access " .. row.granted_count
		addScrollButton(scroll, row.steamid, subtitle, function()
			on_select(row.steamid)
		end)
	end
end

local function textMatchesQuery(text, query)
	if query == "" then
		return true
	end
	text = string.lower(tostring(text or ""))
	return string.find(text, query, 1, true) != nil
end

local function filterBrowseLists(browse_data, query)
	query = string.lower(string.Trim(query or ""))
	local all_attributes = browse_data.attributes or {}
	local all_players = browse_data.players or {}
	if query == "" then
		return all_attributes, all_players
	end

	local filtered_attributes = {}
	for _, row in ipairs(all_attributes) do
		if textMatchesQuery(row.id, query) || textMatchesQuery(row.name, query) || textMatchesQuery(row.owner_steamid, query) then
			table.insert(filtered_attributes, row)
		end
	end

	local filtered_players = {}
	for _, row in ipairs(all_players) do
		if textMatchesQuery(row.steamid, query) then
			table.insert(filtered_players, row)
		end
	end

	return filtered_attributes, filtered_players
end

local function showAttributeDetail(detail_scroll, detail, on_refresh_attribute)
	detail_scroll:Reset()

	if !detail.id then
		local empty = DankUI.CreateLabel(detail_scroll, "Select an attribute or player.", "dank_ui.medium")
		detail_scroll:AddItem(empty)
		return
	end

	local title = DankUI.CreateLabel(detail_scroll, detail.name, "dank_ui.medium")
	detail_scroll:AddItem(title)

	local id_lbl = DankUI.CreateLabel(detail_scroll, detail.id .. " | " .. detail.category .. " | " .. detail.price .. " credits to add", "dank_ui.small")
	detail_scroll:AddItem(id_lbl)

	local owner_text = detail.owner_steamid != "" && detail.owner_steamid || "Unassigned"
	local owner_lbl = DankUI.CreateLabel(detail_scroll, "Owner: " .. owner_text, "dank_ui.small")
	detail_scroll:AddItem(owner_lbl)

	local transfer = vgui.Create("DButton", detail_scroll)
	transfer:SetText("Force Transfer Ownership")
	transfer:SetHeight(30)
	transfer.DoClick = function()
		openAdminTransferDialog(detail.id, detail.name, detail.owner_steamid or "", on_refresh_attribute)
	end
	detail_scroll:AddItem(transfer)

	local grantees = detail.grantees or {}
	local grants_header = DankUI.CreateLabel(detail_scroll, "Granted access (" .. #grantees .. ")", "dank_ui.small")
	detail_scroll:AddItem(grants_header)
	if #grantees == 0 then
		local none = DankUI.CreateLabel(detail_scroll, "None", "dank_ui.small")
		detail_scroll:AddItem(none)
	else
		for _, grant in ipairs(grantees) do
			addGranteeRow(detail_scroll, detail.id, grant)
		end
	end

	if Jobs.Privates.CanHavePersonalSlot(detail.id) then
		local personal = detail.personal or {}
		local personal_header = DankUI.CreateLabel(detail_scroll, "Personal slots (" .. #personal .. ")", "dank_ui.small")
		detail_scroll:AddItem(personal_header)
		if #personal == 0 then
			local none = DankUI.CreateLabel(detail_scroll, "None", "dank_ui.small")
			detail_scroll:AddItem(none)
		else
			for _, entry in ipairs(personal) do
				addPersonalRow(detail_scroll, detail.id, entry)
			end
		end
	end

	local jobs = detail.jobs or {}
	local jobs_header = DankUI.CreateLabel(detail_scroll, "On custom jobs (" .. #jobs .. ")", "dank_ui.small")
	detail_scroll:AddItem(jobs_header)
	if #jobs == 0 then
		local none = DankUI.CreateLabel(detail_scroll, "Not on any job", "dank_ui.small")
		detail_scroll:AddItem(none)
	else
		for _, job in ipairs(jobs) do
			addScrollButton(detail_scroll, job.name, "Job owner: " .. job.owner_steamid, function() end)
		end
	end
end

local function showPlayerDetail(detail_scroll, detail, on_select_attribute)
	detail_scroll:Reset()

	if !detail.steamid then
		local empty = DankUI.CreateLabel(detail_scroll, "Select an attribute or player.", "dank_ui.medium")
		detail_scroll:AddItem(empty)
		return
	end

	local title = DankUI.CreateLabel(detail_scroll, detail.steamid, "dank_ui.medium")
	detail_scroll:AddItem(title)

	local owned = detail.owned or {}
	local owned_header = DankUI.CreateLabel(detail_scroll, "Owns (" .. #owned .. ")", "dank_ui.small")
	detail_scroll:AddItem(owned_header)
	if #owned == 0 then
		local none = DankUI.CreateLabel(detail_scroll, "None", "dank_ui.small")
		detail_scroll:AddItem(none)
	else
		for _, row in ipairs(owned) do
			addScrollButton(detail_scroll, row.name, row.id, function()
				on_select_attribute(row.id)
			end)
		end
	end

	local granted = detail.granted or {}
	local granted_header = DankUI.CreateLabel(detail_scroll, "Granted access (" .. #granted .. ")", "dank_ui.small")
	detail_scroll:AddItem(granted_header)
	if #granted == 0 then
		local none = DankUI.CreateLabel(detail_scroll, "None", "dank_ui.small")
		detail_scroll:AddItem(none)
	else
		for _, row in ipairs(granted) do
			local job_label = row.job_name || ("Job #" .. tostring(row.job_id or "?"))
			addScrollButton(detail_scroll, row.name, job_label .. " | owner " .. (row.owner_steamid or ""), function()
				on_select_attribute(row.id)
			end)
		end
	end

	local personal = detail.personal or {}
	local personal_header = DankUI.CreateLabel(detail_scroll, "Personal slots (" .. #personal .. ")", "dank_ui.small")
	detail_scroll:AddItem(personal_header)
	if #personal == 0 then
		local none = DankUI.CreateLabel(detail_scroll, "None", "dank_ui.small")
		detail_scroll:AddItem(none)
	else
		for _, row in ipairs(personal) do
			local status = row.claimed && "Claimed" || "Not claimed yet"
			addScrollButton(detail_scroll, row.name, status .. " | owner " .. (row.owner_steamid or ""), function()
				on_select_attribute(row.id)
			end)
		end
	end
end

local function openAdminMenu(browse_data)
	if IsValid(Jobs.Privates.AdminFrame) then
		Jobs.Privates.AdminFrame:Remove()
	end

	local fr = vgui.Create("dank_ui.frame")
	Jobs.Privates.AdminFrame = fr
	fr:SetSize(ScrW() * 0.92, ScrH() * 0.85)
	fr:SetTitle("Custom Jobs | Private Admin")
	fr:Center()
	fr.OnRemove = function()
		if Jobs.Privates.AdminFrame == fr then
			Jobs.Privates.AdminFrame = nil
		end
	end

	local top = vgui.Create("DPanel", fr)
	top:SetPos(0, 30)
	top:SetSize(fr:GetWide(), 72)
	top.Paint = function() end

	local attribute_entry = vgui.Create("DTextEntry", top)
	attribute_entry:SetPos(10, 26)
	attribute_entry:SetSize(180, 24)
	attribute_entry:SetPlaceholderText("attribute_id")

	local steam_entry = vgui.Create("DTextEntry", top)
	steam_entry:SetPos(200, 26)
	steam_entry:SetSize(180, 24)
	steam_entry:SetPlaceholderText("SteamID")

	local assign_owner = vgui.Create("DButton", top)
	assign_owner:SetPos(390, 24)
	assign_owner:SetSize(110, 28)
	assign_owner:SetText("Assign Owner")
	local function refreshDetailPanels(attribute_id)
		if attribute_id then
			requestAttributeDetail(attribute_id)
		end
		if fr.SelectedPlayerSteamid then
			requestPlayerDetail(fr.SelectedPlayerSteamid)
		end
	end

	assign_owner.DoClick = function()
		submitAdminAssign(string.Trim(attribute_entry:GetValue() or ""), string.Trim(steam_entry:GetValue() or ""), function(attribute_id)
			fr.SelectedAttributeId = attribute_id
			refreshAdminBrowse()
			refreshDetailPanels(attribute_id)
		end)
	end

	local grant_access = vgui.Create("DButton", top)
	grant_access:SetPos(505, 24)
	grant_access:SetSize(95, 28)
	grant_access:SetText("Grant Job")
	grant_access.DoClick = function()
		openAdminGrantPicker(string.Trim(attribute_entry:GetValue() or ""), function(attribute_id)
			fr.SelectedAttributeId = attribute_id
			refreshAdminBrowse()
			refreshDetailPanels(attribute_id)
		end)
	end

	local grant_personal = vgui.Create("DButton", top)
	grant_personal:SetPos(605, 24)
	grant_personal:SetSize(115, 28)
	grant_personal:SetText("Grant Personal")
	grant_personal.DoClick = function()
		submitAdminGrantPersonal(string.Trim(attribute_entry:GetValue() or ""), string.Trim(steam_entry:GetValue() or ""), function(attribute_id)
			fr.SelectedAttributeId = attribute_id
			refreshAdminBrowse()
			refreshDetailPanels(attribute_id)
		end)
	end

	local add_model_btn = vgui.Create("DButton", top)
	add_model_btn:SetPos(fr:GetWide() - 330, 24)
	add_model_btn:SetSize(100, 28)
	add_model_btn:SetText("Add Model")
	add_model_btn.DoClick = function()
		openAddModelAttributeDialog(function(attribute_id)
			fr.SelectedAttributeId = attribute_id
		end)
	end

	local add_weapon_btn = vgui.Create("DButton", top)
	add_weapon_btn:SetPos(fr:GetWide() - 220, 24)
	add_weapon_btn:SetSize(100, 28)
	add_weapon_btn:SetText("Add Weapon")
	add_weapon_btn.DoClick = function()
		openAddWeaponAttributeDialog(function(attribute_id)
			fr.SelectedAttributeId = attribute_id
		end)
	end

	local refresh_btn = vgui.Create("DButton", top)
	refresh_btn:SetPos(fr:GetWide() - 110, 24)
	refresh_btn:SetSize(100, 28)
	refresh_btn:SetText("Refresh")
	refresh_btn.DoClick = refreshAdminBrowse

	local gap = 8
	local col_w = math.floor((fr:GetWide() - gap * 4) / 3)
	local filter_y = 102
	local filter_h = 28
	local scroll_y = filter_y + filter_h + 6
	local scroll_h = fr:GetTall() - scroll_y

	local search_entry = vgui.Create("DTextEntry", fr)
	search_entry:SetPos(gap, filter_y + 2)
	search_entry:SetSize(col_w * 2 + gap, filter_h - 4)
	search_entry:SetPlaceholderText("Search attribute id, name, owner SteamID, or player SteamID")
	search_entry:SetUpdateOnType(true)

	local attr_scroll = vgui.Create("dank_ui.scroll", fr)
	attr_scroll:SetPos(gap, scroll_y)
	attr_scroll:SetSize(col_w, scroll_h)

	local player_scroll = vgui.Create("dank_ui.scroll", fr)
	player_scroll:SetPos(gap * 2 + col_w, scroll_y)
	player_scroll:SetSize(col_w, scroll_h)

	local detail_scroll = vgui.Create("dank_ui.scroll", fr)
	detail_scroll:SetPos(gap * 3 + col_w * 2, scroll_y)
	detail_scroll:SetSize(col_w, scroll_h)

	fr.AttributeScroll = attr_scroll
	fr.PlayerScroll = player_scroll
	fr.DetailScroll = detail_scroll
	fr.SearchEntry = search_entry
	fr.BrowseData = browse_data

	local function on_select_attribute(attribute_id)
		fr.SelectedAttributeId = attribute_id
		requestAttributeDetail(attribute_id)
	end

	local function on_select_player(steamid)
		fr.SelectedPlayerSteamid = steamid
		requestPlayerDetail(steamid)
	end

	fr.OnSelectAttribute = on_select_attribute
	fr.OnSelectPlayer = on_select_player

	fr.ApplyBrowseFilter = function()
		local filtered_attributes, filtered_players = filterBrowseLists(fr.BrowseData or {}, search_entry:GetValue() or "")
		populateAttributeScroll(attr_scroll, filtered_attributes, on_select_attribute)
		populatePlayerScroll(player_scroll, filtered_players, on_select_player)
	end

	search_entry.OnChange = function()
		fr.ApplyBrowseFilter()
	end

	fr.RefreshAttributeDetail = function(attribute_id)
		refreshDetailPanels(attribute_id or fr.SelectedAttributeId)
	end

	fr.ApplyBrowseFilter()
	showAttributeDetail(detail_scroll, {}, on_select_attribute)
end

net.Receive("Jobs.Privates.AdminOpen", function()
	local browse_data = net.ReadTable() or {}
	if IsValid(Jobs.Privates.AdminFrame) then
		local fr = Jobs.Privates.AdminFrame
		fr.BrowseData = browse_data
		if fr.ApplyBrowseFilter then
			fr.ApplyBrowseFilter()
		end
		if fr.SelectedAttributeId then
			requestAttributeDetail(fr.SelectedAttributeId)
		end
		if fr.SelectedPlayerSteamid then
			requestPlayerDetail(fr.SelectedPlayerSteamid)
		end
	else
		openAdminMenu(browse_data)
	end
end)

net.Receive("Jobs.Privates.AdminAttributeDetail", function()
	local detail = net.ReadTable() or {}
	if !IsValid(Jobs.Privates.AdminFrame) then
		return
	end
	local fr = Jobs.Privates.AdminFrame
	showAttributeDetail(fr.DetailScroll, detail, function(attribute_id)
		fr.SelectedAttributeId = attribute_id
		fr.RefreshAttributeDetail(attribute_id)
	end)
end)

net.Receive("Jobs.Privates.AdminPlayerDetail", function()
	local detail = net.ReadTable() or {}
	if !IsValid(Jobs.Privates.AdminFrame) then
		return
	end
	local fr = Jobs.Privates.AdminFrame
	showPlayerDetail(fr.DetailScroll, detail, function(attribute_id)
		fr.SelectedAttributeId = attribute_id
		requestAttributeDetail(attribute_id)
	end)
end)

local function openAdminRequest()
	if !isPrivatesAdmin() then
		return
	end
	refreshAdminBrowse()
end

