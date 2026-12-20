-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/custom_jobs/cl_rentals.lua
local hover_bg = Color(55, 55, 55, 140)
local disabled_bg = Color(46, 46, 46, 180)
local subtitle_color = Color(180, 180, 180)
local detail_bg = Color(38, 38, 38, 220)

local function formatTimeLeft(seconds)
	if seconds >= 3600 then
		return math.floor(seconds / 3600) .. "h " .. math.floor(seconds % 3600 / 60) .. "m"
	end
	return math.max(math.floor(seconds / 60), 1) .. "m"
end

local function addListButton(scroll, text, subtitle, clickable, on_click)
	local btn = vgui.Create("DButton", scroll)
	btn:SetText("")
	btn:SetHeight(subtitle && 48 || 36)
	btn.Paint = function(self, w, h)
		local bg = DankUI.Panel
		if clickable && self.Hovered then
			bg = hover_bg
		elseif !clickable then
			bg = disabled_bg
		end
		draw.RoundedBox(0, 0, 0, w, h, bg)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	btn.PaintOver = function(self, w, h)
		draw.SimpleText(text, "dank_ui.small", 8, 6, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		if subtitle then
			draw.SimpleText(subtitle, "dank_ui.small", 8, 24, subtitle_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end
	if clickable then
		btn:SetCursor("hand")
		btn.DoClick = on_click
	end
	scroll:AddItem(btn)
	return btn
end

local next_menu_request = 0
function Jobs.Rentals.RequestMenu()
	if CurTime() < next_menu_request then
		return
	end
	next_menu_request = CurTime() + 1
	net.Start("Jobs.Rentals.Menu")
	net.SendToServer()
end

function Jobs.Rentals.RequestConfig(job_id)
	net.Start("Jobs.Rentals.OpenConfig")
		net.WriteUInt(job_id, 11)
	net.SendToServer()
end

local last_rent_request = 0

local function confirmRent(listing)
	local confirm = vgui.Create("dank_ui.confirm")
	confirm:SetQuestion("Rent " .. listing.name .. " for " .. listing.hours .. " hours\nfor " .. DarkRP.formatMoney(listing.price) .. "?")
	confirm.OnYes = function()
		if CurTime() < last_rent_request then
			Cloud.Notify("Please wait before renting again.")
			return
		end
		last_rent_request = CurTime() + 2
		net.Start("Jobs.Rentals.Rent")
			net.WriteUInt(listing.id, 11)
			net.WriteUInt(listing.price, 30)
			net.WriteUInt(listing.hours, 8)
		net.SendToServer()
		confirm:Remove()
	end
end

local function buildAttributeLines(listing, wrap_width)
	local known = {}
	for attribute_id in pairs(listing.attributes or {}) do
		if Jobs.Attributes[attribute_id] then
			known[attribute_id] = true
		end
	end
	local weps, abilities, entities, shipments = Jobs.SortAttributes(known)
	local parts = {}
	if #weps > 0 then table.insert(parts, "Weapons: " .. table.concat(weps, ", ")) end
	if #abilities > 0 then table.insert(parts, "Abilities: " .. table.concat(abilities, ", ")) end
	if #entities > 0 then table.insert(parts, "Entities: " .. table.concat(entities, ", ")) end
	if #shipments > 0 then table.insert(parts, "Shipments: " .. table.concat(shipments, ", ")) end
	if #parts == 0 then
		return {"Nothing is on this job yet."}
	end
	local lines = {}
	for _, part in ipairs(parts) do
		for _, line in ipairs(DankUI.WordWrap("dank_ui.small", part, wrap_width)) do
			table.insert(lines, line)
		end
	end
	return lines
end

local function addDetailPanel(scroll, listing, rentable)
	local wrap_width = math.max(scroll:GetWide() - 30, 200)
	local lines = buildAttributeLines(listing, wrap_width)
	local text_y = 8
	local buttons = (rentable || listing.can_configure) && 34 || 8
	local attributes_y = listing.server_job && 80 || 98
	local detail = vgui.Create("DPanel", scroll)
	detail:SetHeight(attributes_y + #lines * 18 + buttons)
	detail.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, detail_bg)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	detail.PaintOver = function(self, w, h)
		local owner_line
		if listing.server_job then
			owner_line = "Owner: Server"
		else
			owner_line = "Owner: " .. (listing.owner_name != "" && listing.owner_name .. " " || "") .. "(" .. listing.owner_steamid .. ")"
		end
		local line_y = text_y
		draw.SimpleText(owner_line, "dank_ui.small", 84, line_y, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		line_y = line_y + 18
		if !listing.server_job then
			local listed_line = "Listed by: Nobody yet"
			if listing.listed_by_steamid != "" then
				listed_line = "Listed by: " .. listing.listed_by_name .. " (" .. listing.listed_by_steamid .. ")"
			end
			draw.SimpleText(listed_line, "dank_ui.small", 84, line_y, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			line_y = line_y + 18
		end
		if listing.enabled then
			draw.SimpleText(DarkRP.formatMoney(listing.price) .. " for " .. listing.hours .. " hours | " .. listing.free .. (listing.free == 1 && " slot" || " slots") .. " available", "dank_ui.small", 84, line_y, subtitle_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		else
			draw.SimpleText("Not listed for rent", "dank_ui.small", 84, line_y, subtitle_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
		line_y = line_y + 18
		local total_rentals = listing.total_rentals || 0
		local rented_line = "Rented " .. total_rentals .. (total_rentals == 1 && " time" || " times") .. " in total"
		if listing.can_configure && listing.rentals_left != nil then
			rented_line = rented_line .. " | " .. listing.rentals_left .. " of " .. Jobs.Rentals.RentalsPerCreditBlock .. " paid rentals left"
		end
		draw.SimpleText(rented_line, "dank_ui.small", 84, line_y, subtitle_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		for i, line in ipairs(lines) do
			draw.SimpleText(line, "dank_ui.small", 10, attributes_y + (i - 1) * 18, subtitle_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end
	local icon = vgui.Create("SpawnIcon", detail)
	icon:SetSize(64, 64)
	icon:SetPos(8, 8)
	icon:SetModel(listing.model || "models/error.mdl")
	icon:SetMouseInputEnabled(false)
	if rentable then
		local rent = vgui.Create("DButton", detail)
		rent:SetText("Rent")
		rent:SetSize(120, 26)
		rent:SetPos(10, detail:GetTall() - 32)
		rent.DoClick = function()
			confirmRent(listing)
		end
	end
	if listing.can_configure then
		local configure = vgui.Create("DButton", detail)
		configure:SetText("Configure")
		configure:SetSize(120, 26)
		configure:SetPos(rentable && 140 || 10, detail:GetTall() - 32)
		configure.DoClick = function()
			Jobs.Rentals.RequestConfig(listing.id)
		end
	end
	scroll:AddItem(detail)
end

local function populateListings(pnl, listings)
	local scroll = pnl.RentScroll
	if !IsValid(scroll) then
		return
	end
	pnl.Listings = listings
	scroll:Reset()
	if #listings == 0 then
		addListButton(scroll, "No jobs are listed for rent right now.", nil, false)
		return
	end
	for _, listing in ipairs(listings) do
		local subtitle
		if listing.enabled then
			subtitle = DarkRP.formatMoney(listing.price) .. " for " .. listing.hours .. " hours | " .. listing.free .. (listing.free == 1 && " slot" || " slots") .. " available"
		else
			subtitle = "Not listed for rent"
		end
		local status
		if listing.my_expires_in then
			status = "Renting, " .. formatTimeLeft(listing.my_expires_in) .. " left"
		elseif listing.my_cooldown_in then
			status = "Cooldown, " .. formatTimeLeft(listing.my_cooldown_in) .. " left"
		elseif listing.has_slot then
			status = "You have a slot"
		elseif listing.enabled && !listing.pricing_available then
			status = "Rental pricing unavailable"
		elseif listing.enabled && listing.payment_pending then
			status = "Awaiting owner credits"
		elseif listing.enabled && listing.rentals_left == 0 then
			status = "Out of rentals"
		elseif listing.enabled && listing.free <= 0 then
			status = "Full"
		end
		local expanded = pnl.ExpandedID == listing.id
		addListButton(scroll, (expanded && "- " || "+ ") .. listing.name .. (status && " | " .. status || ""), subtitle, true, function()
			pnl.ExpandedID = pnl.ExpandedID != listing.id && listing.id || nil
			populateListings(pnl, pnl.Listings)
		end)
		if expanded then
			addDetailPanel(scroll, listing, listing.enabled && status == nil)
		end
	end
end

local function openCreateListingPicker()
	local eligible = {}
	local sid = LocalPlayer():SteamID()
	local is_manager = Jobs.Rentals.IsManager(LocalPlayer())
	for _, v in pairs(Jobs.GetAllCustomJobs()) do
		if Jobs.IsGangCJ(v.id) then continue end
		if v.owner_steamid == sid || is_manager && Jobs.IsServerJob(v) then
			table.insert(eligible, v)
		end
	end
	if #eligible == 0 then
		Cloud.Notify("You do not own a custom job you can rent out.")
		return
	end
	table.sort(eligible, function(a, b) return a.name < b.name end)
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(500, (64 * 8) + 30)
	fr:SetTitle("Select a job to list for rent...")
	fr:Center()

	local rest_seconds = Jobs.Rentals.SlotCooldownSeconds
	local rest_text = rest_seconds >= 3600 && math.floor(rest_seconds / 3600) .. " hours" || math.floor(rest_seconds / 60) .. " minutes"
	local guide_lines = {
		"Each weapon or ability on your job counts as 1.",
		"Each entity or shipment pack counts as 1 item.",
		"Example: 3 weapons + Mug + Bitminers = 5 items.",
		"Owner pays job credits per " .. Jobs.Rentals.RentalsPerCreditBlock .. " successful rentals:",
		"0-5 items: 2 credits | 6-11 items: 5 credits.",
		"12-19 items: 8 credits | 20+ items: 10 credits.",
		DarkRP.formatMoney(Jobs.Rentals.ListingFee) .. " per listing | Owner keeps " .. math.floor((1 - Jobs.Rentals.TaxPercent) * 100) .. "% of rent.",
		"Rent: " .. Jobs.Rentals.MinHours .. "-" .. Jobs.Rentals.MaxHours .. " hours | Slot cooldown: " .. rest_text .. ".",
	}
	local guide_height = 34 + #guide_lines * 18 + 8
	local guide = vgui.Create("DPanel", fr)
	guide:SetPos(10, 36)
	guide:SetSize(fr:GetWide() - 20, guide_height)
	guide.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, detail_bg)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
		draw.SimpleText("Listing Guidelines", "dank_ui.small", 10, 6, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		surface.DrawLine(10, 28, w - 10, 28)
		for i, line in ipairs(guide_lines) do
			draw.SimpleText(line, "dank_ui.small", 10, 34 + (i - 1) * 18, subtitle_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end

	local list_y = 36 + guide_height + 6
	local scroll = vgui.Create("dank_ui.searchable_list", fr)
	scroll:SetPos(0, list_y)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - list_y)
	for _, v in ipairs(eligible) do
		local pnl = vgui.Create("DPanel", scroll)
		pnl:SetHeight(64)
		pnl.ID = v.name
		pnl.IDs = {v.name, tostring(v.id)}
		scroll:AddItem(pnl)
		local iconPanel = vgui.Create("DPanel", pnl)
		iconPanel:SetSize(64, 64)
		iconPanel:SetPos(0, 0)
		iconPanel.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, v.color or color_white)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawLine(w - 1, 0, w - 1, h)
		end
		local icon = vgui.Create("SpawnIcon", iconPanel)
		icon:SetSize(64, 64)
		icon:SetPos(0, 0)
		icon:SetModel(v.model)
		icon:SetMouseInputEnabled(false)
		local jobName = DankUI.CreateLabel(pnl, v.name .. (Jobs.IsServerJob(v) && " (Server Job)" || ""), "dank_ui.small")
		jobName:SetPos(iconPanel:GetWide() + 5, iconPanel:GetTall() / 2 - jobName:GetTall() / 2)
		pnl:SetCursor("hand")
		pnl.OnMousePressed = function()
			fr:Remove()
			Jobs.Rentals.RequestConfig(v.id)
		end
	end
end

local function openRentalInfo()
	if IsValid(Jobs.Rentals.InfoFrame) then
		Jobs.Rentals.InfoFrame:Remove()
	end
	local fr = vgui.Create("dank_ui.frame")
	Jobs.Rentals.InfoFrame = fr
	fr:SetSize(math.Clamp(ScrW() * 0.55, 520, 900), math.Clamp(ScrH() * 0.65, 420, 800))
	fr:SetTitle("How rentals work")

	local scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetPos(10, 40)
	scroll:SetSize(fr:GetWide() - 20, fr:GetTall() - 50)
	scroll:SetPadding(10)

	local tiers = {}
	local minimum = 0
	for _, tier in ipairs(Jobs.Rentals.CreditTiers) do
		local bracket = tier.maximum && minimum .. "-" .. tier.maximum || minimum .. "+"
		tiers[#tiers + 1] = bracket .. " items: " .. tier.cost .. " job credits"
		if tier.maximum then
			minimum = tier.maximum + 1
		end
	end
	local rest_seconds = Jobs.Rentals.SlotCooldownSeconds
	local rest_text = rest_seconds >= 3600 && math.floor(rest_seconds / 3600) .. " hours" || math.floor(rest_seconds / 60) .. " minutes"
	local sections = {
		{"What counts as a job item?", "Each different weapon, ability, entity pack or shipment pack added to your job counts once, including restricted items. Bitminers counts as one pack even though it includes several entities.\n\nExample: 3 weapons + Mug + Bitminers = 5 items.\nModels, skins and slot purchases do not count."},
		{"Job credit costs", "The owner pays job credits for each block of " .. Jobs.Rentals.RentalsPerCreditBlock .. " successful rentals. The bracket depends on the number of job items:\n\n" .. table.concat(tiers, "\n")},
		{"Listing fees and rental slots", "Listing a job costs " .. DarkRP.formatMoney(Jobs.Rentals.ListingFee) .. ". The owner receives " .. math.floor((1 - Jobs.Rentals.TaxPercent) * 100) .. "% of each rental payment; the server keeps " .. math.floor(Jobs.Rentals.TaxPercent * 100) .. "%.\n\nRentals last " .. Jobs.Rentals.MinHours .. " to " .. Jobs.Rentals.MaxHours .. " hours. Each slot rests for " .. rest_text .. " between rentals. Only spare slots can be rented out; you keep your ownership slot."},
		{"Changing credit brackets", "If your job moves above the bracket already paid for, pay the difference in job credits before further rentals. Your remaining rentals are kept.\n\nMoving to a lower bracket does not refund credits. Your current block keeps the higher bracket already paid for until it is used up."},
	}
	local content_height = 0
	for _, section in ipairs(sections) do
		local title = DankUI.CreateLabel(scroll, section[1], "dank_ui.medium")
		scroll:AddItem(title)
		local lines = DankUI.WordWrap("dank_ui.small", section[2], scroll:GetWide() - 20)
		local body = DankUI.CreateLabel(scroll, string.Trim(table.concat(lines, "\n")), "dank_ui.small")
		body:SetTextColor(subtitle_color)
		scroll:AddItem(body)
		content_height = body.y + body:GetTall()
	end
	fr:SetTall(math.min(fr:GetTall(), content_height + 50))
	scroll:SetTall(fr:GetTall() - 50)
	scroll:InvalidateLayout(true)
	fr:Center()
end

function Jobs.Rentals.SetupBrowsePage(pnl, fr)
	local header = DankUI.CreateLabel(pnl, "Job Rentals", "dank_ui.medium")
	header:SetPos(10, 5)
	local info = DankUI.CreateLabel(pnl, "Rent temporary access to a custom job. Click a listing for details.", "dank_ui.small")
	info:SetPos(10, header.y + header:GetTall() + 2)

	local refresh = vgui.Create("DButton", pnl)
	refresh:SetText("Refresh")
	refresh:SetSize(100, 30)
	refresh.DoClick = function()
		Jobs.Rentals.RequestMenu()
	end

	local create = vgui.Create("DButton", pnl)
	create:SetText("Create Listing")
	create:SetSize(110, 30)
	create.DoClick = function()
		openCreateListingPicker()
	end

	local rental_info = vgui.Create("DButton", pnl)
	rental_info:SetText("Rental info")
	rental_info:SetSize(100, 30)
	rental_info.DoClick = openRentalInfo

	local scroll = vgui.Create("dank_ui.scroll", pnl)
	pnl.PerformLayout = function(s, w, h)
		refresh:SetPos(w - refresh:GetWide() - 10, 5)
		create:SetPos(refresh.x - create:GetWide() - 5, 5)
		rental_info:SetPos(create.x - rental_info:GetWide() - 5, 5)
		scroll:SetPos(10, 60)
		scroll:SetSize(w - 20, h - 70)
	end
	pnl.RentScroll = scroll
	pnl.Think = function(s)
		if s:IsVisible() && !s.WasVisible then
			s.WasVisible = true
			Jobs.Rentals.RequestMenu()
		elseif !s:IsVisible() && s.WasVisible then
			s.WasVisible = false
		end
	end
	Jobs.Rentals.BrowsePanel = pnl
	pnl.OnRemove = function()
		if Jobs.Rentals.BrowsePanel == pnl then
			Jobs.Rentals.BrowsePanel = nil
		end
	end
end

net.Receive("Jobs.Rentals.Menu", function()
	local listings = net.ReadTable()
	local pnl = Jobs.Rentals.BrowsePanel
	if IsValid(pnl) then
		populateListings(pnl, listings)
	end
end)

function Jobs.Rentals.OpenConfigDialog(data)
	if IsValid(Jobs.Rentals.ConfigFrame) then
		Jobs.Rentals.ConfigFrame:Remove()
	end
	local fr = vgui.Create("dank_ui.frame")
	Jobs.Rentals.ConfigFrame = fr
	fr:SetSize(470, 400)
	fr:SetTitle("Rental Settings | " .. data.name)
	fr.OnRemove = function()
		if Jobs.Rentals.ConfigFrame == fr then
			Jobs.Rentals.ConfigFrame = nil
		end
	end

	local y = 40
	local function addSettingRow(label_text, hint_text, default_value)
		local row = vgui.Create("DPanel", fr)
		row:SetSize(fr:GetWide() - 20, 44)
		row:SetPos(10, y)
		row.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end
		local lbl = DankUI.CreateLabel(row, label_text, "dank_ui.small")
		lbl:SetPos(10, 4)
		local hint = DankUI.CreateLabel(row, hint_text, "dank_ui.small")
		hint:SetPos(10, 22)
		hint:SetTextColor(subtitle_color)
		local entry = vgui.Create("DTextEntry", row)
		entry:SetSize(130, 26)
		entry:SetPos(row:GetWide() - entry:GetWide() - 10, 9)
		entry:SetNumeric(true)
		entry:SetUpdateOnType(true)
		entry:SetValue(tostring(default_value))
		y = y + 50
		return entry
	end

	local price_entry = addSettingRow("Rental price", "What a renter pays for one rental", data.price > 0 && data.price || Jobs.Rentals.MinPrice)
	local hours_entry = addSettingRow("Rental length", Jobs.Rentals.MinHours .. " to " .. Jobs.Rentals.MaxHours .. " hours", data.hours)
	local slots_entry = addSettingRow("Slots for rent", "Spare slots available to rent out: " .. data.spare_slots, math.max(data.max_renters, 1))

	local summary = vgui.Create("DPanel", fr)
	summary:SetSize(fr:GetWide() - 20, 122)
	summary:SetPos(10, y)
	y = y + 128
	local line1, line2 = "", ""
	local rest_text = Jobs.Rentals.SlotCooldownSeconds >= 3600 && math.floor(Jobs.Rentals.SlotCooldownSeconds / 3600) .. " hours" || math.floor(Jobs.Rentals.SlotCooldownSeconds / 60) .. " minutes"
	local line3 = "Slots rest " .. rest_text .. " between rentals."
	local line4 = ""
	local line5
	local credit_cost = data.can_list && data.credit_cost || 0
	local rentals_left = data.rentals_left || 0
	local total_text = "Rented " .. data.total_rentals .. (data.total_rentals == 1 && " time" || " times") .. " in total"
	if data.server_job then
		line5 = total_text .. "."
	elseif !data.pricing_available then
		line5 = "Rental pricing unavailable. Reopen this menu shortly."
	else
		line5 = data.feature_count .. " job items | " .. data.tier_cost .. " credits per " .. Jobs.Rentals.RentalsPerCreditBlock .. " rentals | " .. rentals_left .. " left"
	end
	summary.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, detail_bg)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
		draw.SimpleText(line1, "dank_ui.small", 10, 8, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(line2, "dank_ui.small", 10, 30, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(line3, "dank_ui.small", 10, 52, subtitle_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(line4, "dank_ui.small", 10, 74, subtitle_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(line5, "dank_ui.small", 10, 96, subtitle_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	local function updateSummary()
		local price = math.floor(tonumber(price_entry:GetValue()) || 0)
		local hours = math.floor(tonumber(hours_entry:GetValue()) || 0)
		line1 = "Renter pays " .. DarkRP.formatMoney(price) .. " for " .. hours .. " hours."
		if data.server_job then
			line2 = "All rent goes to the server."
		else
			local tax = math.ceil(price * Jobs.Rentals.TaxPercent)
			line2 = "You receive " .. DarkRP.formatMoney(price - tax) .. " per rental after the " .. math.floor(Jobs.Rentals.TaxPercent * 100) .. "% server cut."
		end
		local status = data.enabled && "Listed" || "Not listed"
		if data.enabled && data.payment_pending then
			status = "Paused: owner credits needed"
		end
		line4 = status .. " | Occupied slots: " .. data.occupied
	end
	updateSummary()
	price_entry.OnValueChange = updateSummary
	hours_entry.OnValueChange = updateSummary

	if !data.server_job && (!data.enabled || credit_cost > 0) then
		local fee_text
		if !data.pricing_available then
			fee_text = "Pricing unavailable; reopen this menu shortly"
		else
			fee_text = "Due now: " .. DarkRP.formatMoney(data.enabled && 0 || Jobs.Rentals.ListingFee) .. " + " .. credit_cost .. " job credits"
		end
		local fee = DankUI.CreateLabel(fr, fee_text .. ".", "dank_ui.small")
		fee:SetPos(15, y)
		fee:SetTextColor(subtitle_color)
		y = y + 26
	end

	fr:SetTall(y + 46)
	fr:Center()

	local function readValues(enabling)
		local price = math.floor(tonumber(price_entry:GetValue()) || 0)
		local hours = math.floor(tonumber(hours_entry:GetValue()) || 0)
		local max_renters = math.floor(tonumber(slots_entry:GetValue()) || 0)
		if price < Jobs.Rentals.MinPrice then
			Cloud.Notify("Price must be at least " .. DarkRP.formatMoney(Jobs.Rentals.MinPrice) .. ".")
			return
		end
		if price > Jobs.Rentals.MaxPrice then
			Cloud.Notify("Price cannot be more than " .. DarkRP.formatMoney(Jobs.Rentals.MaxPrice) .. ".")
			return
		end
		if hours < Jobs.Rentals.MinHours || hours > Jobs.Rentals.MaxHours then
			Cloud.Notify("Length must be between " .. Jobs.Rentals.MinHours .. " and " .. Jobs.Rentals.MaxHours .. " hours.")
			return
		end
		if max_renters < 1 || max_renters > Jobs.Rentals.MaxRentersCap || (enabling && max_renters > data.spare_slots) then
			Cloud.Notify("Slots to rent out must be between 1 and " .. math.max(data.spare_slots, 1) .. ".")
			return
		end
		return price, hours, max_renters
	end

	local function sendConfig(enabled)
		local price, hours, max_renters = readValues(enabled)
		if !price then
			return
		end
		net.Start("Jobs.Rentals.SetConfig")
			net.WriteUInt(data.id, 11)
			net.WriteUInt(price, 30)
			net.WriteUInt(hours, 8)
			net.WriteUInt(max_renters, 5)
			net.WriteBool(enabled)
			net.WriteString(data.credit_quote || "")
			net.WriteBool(data.enabled || false)
		net.SendToServer()
		fr:Remove()
	end

	local list = vgui.Create("DButton", fr)
	list:SetSize(fr:GetWide() / 2 - 15, 30)
	list:SetPos(10, fr:GetTall() - 40)
	list:SetText(data.enabled && "Update Listing" || "List for Rent")
	if data.enabled && credit_cost > 0 then
		list:SetText(data.credit_operation == "topup" && "Pay Difference" || "Renew Rentals")
	end
	if !data.enabled && !data.can_list || !data.pricing_available && data.can_list then
		list:SetEnabled(false)
		list:SetTextColor(subtitle_color)
	end
	list.DoClick = function()
		if data.enabled && credit_cost == 0 then
			sendConfig(true)
			return
		end
		local price = readValues(true)
		if !price then
			return
		end
		local question = "List " .. data.name .. " for rent?"
		if !data.server_job then
			local payment = data.enabled && "" || DarkRP.formatMoney(Jobs.Rentals.ListingFee)
			if credit_cost > 0 then
				payment = payment .. (payment != "" && " + " || "") .. credit_cost .. " job credits"
			end
			question = "Pay " .. payment .. " to " .. (data.enabled && "update" || "list") .. "?"
			if data.credit_operation == "topup" then
				question = question .. "\nTier difference; " .. rentals_left .. " rentals remain."
			elseif data.credit_operation == "first" then
				question = question .. "\nBuys your first " .. Jobs.Rentals.RentalsPerCreditBlock .. " rentals."
			elseif data.credit_operation == "renewal" then
				question = question .. "\nRenews your allowance to " .. Jobs.Rentals.RentalsPerCreditBlock .. " rentals."
			else
				question = question .. "\nKeeps your current rental allowance."
			end
		end
		local confirm = vgui.Create("dank_ui.confirm")
		confirm:SetQuestion(question)
		confirm.OnYes = function()
			confirm:Remove()
			sendConfig(true)
		end
	end

	local unlist = vgui.Create("DButton", fr)
	unlist:SetSize(list:GetSize())
	unlist:SetPos(fr:GetWide() - unlist:GetWide() - 10, fr:GetTall() - 40)
	unlist:SetText("Unlist")
	unlist:SetEnabled(data.enabled)
	unlist.DoClick = function()
		sendConfig(false)
	end
end

net.Receive("Jobs.Rentals.OpenConfig", function()
	Jobs.Rentals.OpenConfigDialog(net.ReadTable())
end)

