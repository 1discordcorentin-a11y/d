-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/marketplace/dupes/cl_dupes.lua
local Dupes = Marketplace.Dupes
Dupes.Previews = Dupes.Previews or {}

local state = {}
local admin = {}
local detailView
local requested = {}
local modelCache, materialCache, thumbnails = {}, {}, {}
local steamNames = {}

local THUMB_SIZE = 256
local ROW_HEIGHT = 36
local HISTORY_HEIGHT = 120
local orange = Color(235, 140, 0)
local star_off = Color(80, 80, 80)
local dim_text = Color(255, 255, 255, 120)

local function NotifyLocal(msg)
	DarkRP.NotifyWithName(msg, "Marketplace")
end

local function DefaultView()
	return {yaw = 45, pitch = 25, zoom = 2.6, pan = Vector(0, 0, 0)}
end

local function SceneModel(model)
	local ent = modelCache[model]
	if !IsValid(ent) then
		ent = ClientsideModel(model, RENDERGROUP_OTHER)
		if !IsValid(ent) then return nil end
		ent:SetNoDraw(true)
		modelCache[model] = ent
	end
	return ent
end

local function SceneMaterial(path)
	materialCache[path] = materialCache[path] or Material(path)
	return materialCache[path]
end

local function PreviewBounds(preview)
	if preview.radius then return preview.center, preview.radius end

	local mins = Vector(math.huge, math.huge, math.huge)
	local maxs = Vector(-math.huge, -math.huge, -math.huge)
	for _, prop in ipairs(preview.props) do
		local ent = SceneModel(preview.models[prop.m])
		local low, high = Vector(-8, -8, -8), Vector(8, 8, 8)
		if ent then
			low, high = ent:GetModelBounds()
		end
		for _, x in ipairs({low.x, high.x}) do
			for _, y in ipairs({low.y, high.y}) do
				for _, z in ipairs({low.z, high.z}) do
					local corner = LocalToWorld(Vector(x, y, z), angle_zero, prop.p, prop.a)
					mins = Vector(math.min(mins.x, corner.x), math.min(mins.y, corner.y), math.min(mins.z, corner.z))
					maxs = Vector(math.max(maxs.x, corner.x), math.max(maxs.y, corner.y), math.max(maxs.z, corner.z))
				end
			end
		end
	end

	if #preview.props == 0 then
		mins, maxs = Vector(-16, -16, -16), Vector(16, 16, 16)
	end
	preview.center = (mins + maxs) / 2
	preview.radius = math.max(mins:Distance(maxs) / 2, 16)
	return preview.center, preview.radius
end

local function DrawProps(preview, origin, angles, alpha)
	for _, prop in ipairs(preview.props) do
		local ent = SceneModel(preview.models[prop.m])
		if ent then
			local pos, ang = LocalToWorld(prop.p, prop.a, origin, angles)
			local colour = prop.c
			ent:SetPos(pos)
			ent:SetAngles(ang)
			ent:SetSkin(prop.s or 0)
			ent:InvalidateBoneCache()
			ent:SetupBones()
			if colour then
				render.SetColorModulation(colour.r / 255, colour.g / 255, colour.b / 255)
			end
			render.SetBlend((colour and colour.a or 255) / 255 * alpha)
			if prop.t then
				render.MaterialOverride(SceneMaterial(prop.t))
			end
			ent:DrawModel()
			if prop.t then
				render.MaterialOverride()
			end
			render.SetColorModulation(1, 1, 1)
		end
	end
	render.SetBlend(1)
end

local function DrawScene(preview, x, y, w, h, view)
	local center, radius = PreviewBounds(preview)
	local angles = Angle(view.pitch, view.yaw, 0)
	local distance = radius * view.zoom
	local target = center + view.pan

	cam.Start3D(target - angles:Forward() * distance, angles, 50, x, y, w, h, 1, distance + radius * 4)
		render.ClearDepth(false)
		render.SuppressEngineLighting(true)
		render.SetLightingOrigin(target)
		render.ResetModelLighting(0.2, 0.2, 0.2)
		render.SetModelLighting(BOX_TOP, 1, 1, 1)
		render.SetModelLighting(BOX_FRONT, 1, 1, 1)
		DrawProps(preview, vector_origin, angle_zero, 1)
		render.SuppressEngineLighting(false)
	cam.End3D()
end

local function Thumbnail(slot)
	if thumbnails[slot] then return thumbnails[slot] end
	local rt = GetRenderTargetEx("cg_dupe_thumb_" .. slot, THUMB_SIZE, THUMB_SIZE, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, bit.bor(4, 8, 256), 0, IMAGE_FORMAT_RGBA8888)
	thumbnails[slot] = {
		rt = rt,
		material = CreateMaterial("cg_dupe_thumb_mat_" .. slot, "UnlitGeneric", {["$basetexture"] = rt:GetName()})
	}
	return thumbnails[slot]
end

local function RenderThumbnail(slot, preview)
	local thumbnail = Thumbnail(slot)
	render.PushRenderTarget(thumbnail.rt)
		render.Clear(DankUI.Panel.r, DankUI.Panel.g, DankUI.Panel.b, 255, true, true)
		DrawScene(preview, 0, 0, THUMB_SIZE, THUMB_SIZE, DefaultView())
	render.PopRenderTarget()
	return thumbnail.material
end

local starShapes = {}
local starVertices = {{}, {}, {}}

local function StarShape(size)
	if starShapes[size] then return starShapes[size] end
	local points = {}
	for i = 0, 9 do
		local angle = math.rad(-90 + i * 36)
		local radius = (i % 2 == 0) and size / 2 or size / 5
		points[i + 1] = {x = size / 2 + math.cos(angle) * radius, y = size / 2 + math.sin(angle) * radius}
	end
	starShapes[size] = points
	return points
end

local function DrawStar(x, y, size, color)
	local points = StarShape(size)
	draw.NoTexture()
	surface.SetDrawColor(color)
	for i = 1, 10 do
		local first, second = points[i], points[i % 10 + 1]
		starVertices[1].x, starVertices[1].y = x + size / 2, y + size / 2
		starVertices[2].x, starVertices[2].y = x + first.x, y + first.y
		starVertices[3].x, starVertices[3].y = x + second.x, y + second.y
		surface.DrawPoly(starVertices)
	end
end

local function DrawStars(x, y, size, rating, gap)
	local filled = math.Round(rating)
	for i = 1, 5 do
		DrawStar(x + (i - 1) * (size + gap), y, size, i <= filled and orange or star_off)
	end
end

local function AverageRating(item)
	if item.rating_count == 0 then return 0 end
	return item.rating_total / item.rating_count
end

local function FitText(text, font, width)
	surface.SetFont(font)
	if surface.GetTextSize(text) <= width then return text end
	while #text > 1 && surface.GetTextSize(text .. "...") > width do
		text = string.sub(text, 1, -2)
	end
	return text .. "..."
end

local function DateText(stamp)
	return os.date("%d %b %Y %H:%M", stamp)
end

local function ShowSteamName(label, steamid, width, prefix)
	local function Apply(name)
		if !IsValid(label) then return end
		label:SetText(FitText((prefix or "") .. name, "dank_ui.small", width))
		label:SizeToContents()
	end

	Apply(steamNames[steamid] or steamid)
	if steamNames[steamid] || !Dupes.IsSteamID64(steamid) then return end
	steamworks.RequestPlayerInfo(steamid, function(name)
		if !name || name == "" then return end
		steamNames[steamid] = name
		Apply(name)
	end)
end

local function ReasonRule()
	return "Reasons must be " .. Dupes.MinReasonLength .. " to " .. Dupes.MaxReasonLength .. " characters long."
end

local function RequestPage()
	net.Start("Marketplace.Dupes.Page")
		net.WriteString(state.mode)
		net.WriteUInt(state.page, 16)
		net.WriteString(state.term)
	net.SendToServer()
end

local function RequestAdmin()
	net.Start("Marketplace.Dupes.Admin")
		net.WriteString(admin.view)
		net.WriteString(admin.status)
		net.WriteString(admin.term)
		net.WriteUInt(admin.page, 16)
	net.SendToServer()
end

local function RequestPreviews(ids)
	local missing = {}
	for _, id in ipairs(ids) do
		if !Dupes.Previews[id] && (!requested[id] || requested[id] < CurTime()) then
			requested[id] = CurTime() + 2
			table.insert(missing, id)
		end
	end
	if #missing == 0 then return end

	net.Start("Marketplace.Dupes.Preview")
		net.WriteUInt(#missing, 5)
		for _, id in ipairs(missing) do
			net.WriteUInt(id, 32)
		end
	net.SendToServer()
end

local function RequestDetail(view, id)
	detailView = view
	net.Start("Marketplace.Dupes.Detail")
		net.WriteUInt(id, 32)
	net.SendToServer()
end

local function OpenViewer(item)
	local preview = Dupes.Previews[item.id]
	if !preview then return end

	local frame = vgui.Create("dank_ui.frame")
	frame:SetSize(ScrW() * 0.6, ScrH() * 0.7)
	frame:SetTitle("Dupe Preview - " .. item.name)
	frame:Center()

	local view = DefaultView()
	local canvas = vgui.Create("DPanel", frame)
	canvas:SetPos(10, 40)
	canvas:SetSize(frame:GetWide() - 20, frame:GetTall() - 80)
	canvas.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		local x, y = s:LocalToScreen(0, 0)
		DrawScene(preview, x, y, w, h, view)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	canvas.OnMousePressed = function(s, code)
		s.Dragging = code
		s.LastX, s.LastY = input.GetCursorPos()
		s:MouseCapture(true)
	end
	canvas.OnMouseReleased = function(s)
		s.Dragging = nil
		s:MouseCapture(false)
	end
	canvas.OnMouseWheeled = function(s, delta)
		view.zoom = math.Clamp(view.zoom * (delta > 0 and 0.9 or 1.1), 0.5, 8)
		return true
	end
	canvas.Think = function(s)
		if !s.Dragging then return end
		local x, y = input.GetCursorPos()
		local dx, dy = x - s.LastX, y - s.LastY
		s.LastX, s.LastY = x, y
		if s.Dragging == MOUSE_LEFT then
			view.yaw = view.yaw - dx * 0.5
			view.pitch = math.Clamp(view.pitch + dy * 0.5, -89, 89)
		elseif s.Dragging == MOUSE_RIGHT then
			local _, radius = PreviewBounds(preview)
			local angles = Angle(view.pitch, view.yaw, 0)
			local scale = radius * view.zoom / s:GetTall()
			view.pan = view.pan - angles:Right() * dx * scale + angles:Up() * dy * scale
		end
	end

	local hint = DankUI.CreateLabel(frame, "Left mouse: Orbit     Right mouse: Pan     Scroll: Zoom", "dank_ui.small")
	hint:SetPos(frame:GetWide() / 2 - hint:GetWide() / 2, frame:GetTall() - 30)
end

local function OpenReviewForm(item)
	local frame = vgui.Create("dank_ui.frame")
	frame:SetSize(ScrW() * 0.25, 200)
	frame:SetTitle("Review " .. item.name)
	frame:Center()

	local rating = 5
	local stars = vgui.Create("DPanel", frame)
	stars:SetSize(5 * 34, 32)
	stars:SetPos(frame:GetWide() / 2 - stars:GetWide() / 2, 45)
	stars:SetCursor("hand")
	stars.Paint = function(s)
		local hovered = s:IsHovered() and math.Clamp(math.ceil(s:LocalCursorPos() / 34), 1, 5)
		DrawStars(0, 0, 32, hovered or rating, 2)
	end
	stars.OnMousePressed = function(s)
		rating = math.Clamp(math.ceil(s:LocalCursorPos() / 34), 1, 5)
	end

	local comment = vgui.Create("DTextEntry", frame)
	comment:SetSize(frame:GetWide() - 20, 30)
	comment:SetPos(10, stars.y + stars:GetTall() + 15)
	comment:SetPlaceholderText("Comment (optional, up to " .. Dupes.MaxCommentLength .. " characters)...")

	local submit = vgui.Create("DButton", frame)
	submit:SetSize(frame:GetWide() - 20, 50)
	submit:SetPos(10, comment.y + comment:GetTall() + 10)
	submit:SetText("Post Review")
	submit.DoClick = function()
		local text = string.Trim(comment:GetValue())
		if #text > Dupes.MaxCommentLength then
			NotifyLocal("Reviews can be at most " .. Dupes.MaxCommentLength .. " characters long.")
			return
		end
		if Cloud.ContainsBadWord(text) then
			NotifyLocal("That review is not allowed.")
			return
		end
		net.Start("Marketplace.Dupes.Review")
			net.WriteUInt(item.id, 32)
			net.WriteUInt(rating, 3)
			net.WriteString(text)
		net.SendToServer()
		frame:Close()
	end

	frame:SetTall(submit.y + submit:GetTall() + 10)
end

local function OpenListForm(preview, prop_count, constraint_count)
	local frame = vgui.Create("dank_ui.frame")
	local size = ScrW() * 0.25
	frame:SetSize(size, ScrH() * 0.7)
	frame:SetTitle("List Dupe")
	frame:Center()

	local info = DankUI.CreateLabel(frame, prop_count .. " props, " .. constraint_count .. " constraints", "dank_ui.small")
	info:SetPos(frame:GetWide() / 2 - info:GetWide() / 2, 40)

	local view = DefaultView()
	local scene = vgui.Create("DPanel", frame)
	scene:SetSize(size - 20, size - 20)
	scene:SetPos(10, info.y + info:GetTall() + 10)
	scene.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		view.yaw = 45 + RealTime() * 10 % 360
		local x, y = s:LocalToScreen(0, 0)
		DrawScene(preview, x, y, w, h, view)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local function AddEntry(placeholder, numeric, y)
		local entry = vgui.Create("DTextEntry", frame)
		entry:SetSize(frame:GetWide() - 20, 30)
		entry:SetPos(10, y)
		entry:SetNumeric(numeric)
		entry:SetUpdateOnType(true)
		entry:SetPlaceholderText(placeholder)
		return entry
	end

	local name_entry = AddEntry("Dupe name...", false, scene.y + scene:GetTall() + 10)
	local description_entry = AddEntry("Description (optional, up to " .. Dupes.MaxDescriptionLength .. " characters)...", false, name_entry.y + 40)
	local price_entry = AddEntry("Price...", true, description_entry.y + 40)

	local function EnteredPrice()
		return math.floor(tonumber(price_entry:GetValue()) or 0)
	end

	local fee_label = DankUI.CreateLabel(frame, "Listing Fee: " .. DarkRP.formatMoney(0), "dank_ui.small")
	local function UpdateFee()
		fee_label:SetText("Listing Fee: " .. DarkRP.formatMoney(Dupes.ListingFee(math.max(EnteredPrice(), 0))))
		fee_label:SizeToContents()
		fee_label:SetPos(frame:GetWide() / 2 - fee_label:GetWide() / 2, price_entry.y + 40)
	end
	price_entry.OnValueChange = UpdateFee
	UpdateFee()

	local share = DankUI.CreateLabel(frame, "You get " .. math.Round(Dupes.SellerShare * 100) .. "% of every sale.", "dank_ui.small")
	share:SetPos(frame:GetWide() / 2 - share:GetWide() / 2, fee_label.y + fee_label:GetTall() + 5)

	local list_button = vgui.Create("DButton", frame)
	list_button:SetSize(frame:GetWide() - 20, 50)
	local approval = DankUI.CreateLabel(frame, "Staff check every dupe before it goes on sale.", "dank_ui.small")
	approval:SetPos(frame:GetWide() / 2 - approval:GetWide() / 2, share.y + share:GetTall() + 5)

	list_button:SetPos(10, approval.y + approval:GetTall() + 10)
	list_button:SetText("List Dupe")
	list_button.DoClick = function()
		local name = string.Trim(name_entry:GetValue())
		local description = string.Trim(description_entry:GetValue())
		local price = EnteredPrice()
		if #name < Dupes.MinNameLength || #name > Dupes.MaxNameLength then
			NotifyLocal("Dupe names must be " .. Dupes.MinNameLength .. " to " .. Dupes.MaxNameLength .. " characters long.")
			return
		end
		if Cloud.ContainsBadWord(name) then
			NotifyLocal("That dupe name is not allowed.")
			return
		end
		if #description > Dupes.MaxDescriptionLength then
			NotifyLocal("Descriptions can be at most " .. Dupes.MaxDescriptionLength .. " characters long.")
			return
		end
		if Cloud.ContainsBadWord(description) then
			NotifyLocal("That description is not allowed.")
			return
		end
		if !Dupes.ValidPrice(price) then
			NotifyLocal("The price must be between " .. DarkRP.formatMoney(Marketplace.MinPrice) .. " and " .. DarkRP.formatMoney(Marketplace.MaxPrice) .. ".")
			return
		end

		local confirm = vgui.Create("dank_ui.confirm")
		confirm:SetQuestion("Are you sure you would like to list " .. name .. "\nfor a " .. DarkRP.formatMoney(Dupes.ListingFee(price)) .. " listing fee?")
		confirm.OnYes = function()
			net.Start("Marketplace.Dupes.Sell")
				net.WriteString(name)
				net.WriteUInt(price, 30)
				net.WriteString(description)
			net.SendToServer()
			confirm:Remove()
			frame:Close()
		end
	end

	frame:SetTall(list_button.y + list_button:GetTall() + 10)
end

local function Confirm(question, onYes)
	local confirm = vgui.Create("dank_ui.confirm")
	confirm:SetQuestion(question)
	confirm.OnYes = function()
		onYes()
		confirm:Remove()
	end
end

local function SendDupeAction(message, id)
	net.Start(message)
		net.WriteUInt(id, 32)
	net.SendToServer()
end

local takeDownForms = {
	Deny = {placeholder = "Why is this dupe being denied?", button = "Deny Dupe", message = "Marketplace.Dupes.Deny"},
	Remove = {placeholder = "Why is this listing being removed?", button = "Remove Listing", message = "Marketplace.Dupes.Remove"}
}

local function OpenTakeDownForm(item, action)
	local form = takeDownForms[action]
	local frame = vgui.Create("dank_ui.frame")
	frame:SetSize(ScrW() * 0.25, 250)
	frame:SetTitle(action .. " " .. item.name)
	frame:Center()

	local reason_label = DankUI.CreateLabel(frame, "Reason (shown to the seller and kept in the logs)", "dank_ui.small")
	reason_label:SetPos(10, 40)

	local reason = vgui.Create("DTextEntry", frame)
	reason:SetSize(frame:GetWide() - 20, 30)
	reason:SetPos(10, reason_label.y + reason_label:GetTall() + 5)
	reason:SetPlaceholderText(form.placeholder)

	local ban_label = DankUI.CreateLabel(frame, "Also ban the seller from listing dupes", "dank_ui.small")
	ban_label:SetPos(10, reason.y + reason:GetTall() + 10)

	local ban = vgui.Create("DComboBox", frame)
	ban:SetSize(frame:GetWide() - 20, 30)
	ban:SetPos(10, ban_label.y + ban_label:GetTall() + 5)
	ban:SetSortItems(false)
	for index, option in ipairs(Dupes.BanLengths) do
		ban:AddChoice(option.name, index, index == 1)
	end

	local submit = vgui.Create("DButton", frame)
	submit:SetSize(frame:GetWide() - 20, 50)
	submit:SetPos(10, ban.y + ban:GetTall() + 15)
	submit:SetText(form.button)
	submit.DoClick = function()
		local text = string.Trim(reason:GetValue())
		if !Dupes.ValidReason(text) then
			NotifyLocal(ReasonRule())
			return
		end
		local _, ban_index = ban:GetSelected()
		net.Start(form.message)
			net.WriteUInt(item.id, 32)
			net.WriteString(text)
			net.WriteUInt(ban_index or 1, 3)
		net.SendToServer()
		frame:Close()
	end

	frame:SetTall(submit.y + submit:GetTall() + 10)
end

local function OpenBanForm(steamid)
	local frame = vgui.Create("dank_ui.frame")
	frame:SetSize(ScrW() * 0.25, 330)
	frame:SetTitle("Ban Player")
	frame:Center()

	local y = 40
	local function AddLabel(text)
		local label = DankUI.CreateLabel(frame, text, "dank_ui.small")
		label:SetPos(10, y)
		y = y + label:GetTall() + 5
	end
	local function AddField(class)
		local field = vgui.Create(class, frame)
		field:SetSize(frame:GetWide() - 20, 30)
		field:SetPos(10, y)
		y = y + field:GetTall() + 10
		return field
	end

	AddLabel("Online player")
	local player_box = AddField("DComboBox")
	player_box:SetValue("Select an online player")
	for _, target in ipairs(player.GetAll()) do
		local target_steamid = target:SteamID64() or ""
		if Dupes.IsSteamID64(target_steamid) then
			player_box:AddChoice(target:Nick() .. " (" .. target_steamid .. ")", target_steamid)
		end
	end

	AddLabel("Or SteamID64 for an offline player")
	local steamid_entry = AddField("DTextEntry")
	steamid_entry:SetPlaceholderText("7656119...")
	steamid_entry:SetValue(steamid or "")

	AddLabel("Length")
	local length_box = AddField("DComboBox")
	length_box:SetSortItems(false)
	local first_choice = true
	for index, option in ipairs(Dupes.BanLengths) do
		if option.length then
			length_box:AddChoice(option.name, index, first_choice)
			first_choice = false
		end
	end

	local reason = AddField("DTextEntry")
	reason:SetPlaceholderText("Reason (shown to the player and kept in the logs)")

	local submit = vgui.Create("DButton", frame)
	submit:SetSize(frame:GetWide() - 20, 50)
	submit:SetPos(10, y + 5)
	submit:SetText("Ban Player")
	submit.DoClick = function()
		local target = string.Trim(steamid_entry:GetValue())
		if target == "" then
			local _, picked = player_box:GetSelected()
			target = picked or ""
		end
		if !Dupes.IsSteamID64(target) then
			NotifyLocal("Select an online player or enter a SteamID64.")
			return
		end
		local text = string.Trim(reason:GetValue())
		if !Dupes.ValidReason(text) then
			NotifyLocal(ReasonRule())
			return
		end
		local _, length_index = length_box:GetSelected()
		net.Start("Marketplace.Dupes.Ban")
			net.WriteString(target)
			net.WriteUInt(length_index, 3)
			net.WriteString(text)
		net.SendToServer()
		frame:Close()
	end

	frame:SetTall(submit.y + submit:GetTall() + 10)
end

local function DetailActions(item)
	local actions = {}
	local ply = LocalPlayer()
	local staff = ply:IsAdminPlus()
	local can_review = staff && (!item.is_seller || ply:IsOwner() || ply:IsManager())
	if can_review && item.status == "Pending" then
		table.insert(actions, {"Approve", function()
			Confirm("Approve " .. item.name .. "?\nIt goes on sale straight away.", function()
				SendDupeAction("Marketplace.Dupes.Approve", item.id)
			end)
		end})
		table.insert(actions, {"Deny", function() OpenTakeDownForm(item, "Deny") end})
	end

	if item.is_seller then
		if item.active then
			table.insert(actions, {"Unlist Dupe", function()
				Confirm("Are you sure you would like to unlist " .. item.name .. "?\nPlayers who bought it keep it.", function()
					SendDupeAction("Marketplace.Dupes.Unlist", item.id)
				end)
			end})
		end
		return actions
	end
	if item.owned then
		table.insert(actions, {"Load into Dupe Tool", function()
			Confirm("Load " .. item.name .. " into your Advanced Duplicator?\nThis replaces whatever is in it now.", function()
				SendDupeAction("Marketplace.Dupes.Load", item.id)
			end)
		end})
	end
	if item.status == "Live" && !item.owned then
		table.insert(actions, {"Buy for " .. DarkRP.formatMoney(item.price), function()
			Confirm("Buy " .. item.name .. " for " .. DarkRP.formatMoney(item.price) .. "?\nIt loads straight into your Advanced Duplicator.", function()
				SendDupeAction("Marketplace.Dupes.Buy", item.id)
			end)
		end})
	end
	if staff && item.active && !item.owned then
		table.insert(actions, {"Load into Dupe Tool", function()
			Confirm("Load " .. item.name .. " into your Advanced Duplicator?\nThis replaces whatever is in it now.", function()
				SendDupeAction("Marketplace.Dupes.StaffLoad", item.id)
			end)
		end})
	end
	if staff && item.status == "Live" then
		table.insert(actions, {"Remove Listing", function() OpenTakeDownForm(item, "Remove") end})
	end
	if staff then
		table.insert(actions, {"Ban Seller", function() OpenBanForm(item.seller_steamid) end})
	end
	return actions
end

local warningStatuses = {Pending = true, Denied = true, Removed = true}

local function DetailStatus(item)
	if item.status == "Denied" then return "Denied: " .. item.staff_reason end
	if item.status == "Removed" then return "Removed by staff: " .. item.staff_reason end
	if item.status == "Pending" then return "Waiting for staff approval  -  listed " .. string.NiceTime(item.listed_ago) .. " ago" end
	if item.is_seller then
		return item.active and "This is your dupe." or "This dupe is no longer listed."
	end
	if item.owned then return "Owned, yours to keep" end
	if !item.active then return "This dupe is no longer listed." end
	return ""
end

local function AddReviewRows(scroll, reviews)
	if #reviews == 0 then
		local empty = vgui.Create("DPanel", scroll)
		empty:SetSize(scroll:GetWide() - 10, 40)
		local label = DankUI.CreateLabel(empty, "No reviews yet.", "dank_ui.small")
		label:SetPos(10, 10)
		scroll:AddItem(empty)
		return
	end

	local line_height = draw.GetFontHeight("dank_ui.20")
	for _, review in ipairs(reviews) do
		local lines = review.comment != "" and DankUI.WordWrap("dank_ui.20", review.comment, scroll:GetWide() - 40) or {}
		local row = vgui.Create("DPanel", scroll)
		row:SetSize(scroll:GetWide() - 10, 36 + #lines * line_height)

		local name = DankUI.CreateLabel(row, FitText(review.name, "dank_ui.small", row:GetWide() * 0.45), "dank_ui.small")
		name:SetPos(10, 8)
		local date = DankUI.CreateLabel(row, review.date, "dank_ui.small")
		date:SetPos(row:GetWide() - date:GetWide() - 10, 8)
		date:SetTextColor(dim_text)
		if #lines > 0 then
			local comment = DankUI.CreateLabel(row, table.concat(lines, "\n"), "dank_ui.20")
			comment:SetPos(10, 30)
		end

		row.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			DrawStars(name.x + name:GetWide() + 10, 11, 12, review.rating, 2)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
		end
		scroll:AddItem(row)
	end
end

local historyWords = {approve = "Approved", deny = "Denied", staff_remove = "Removed", staff_load = "Loaded into Dupe Tool", unlist = "Unlisted"}

local function AddHistoryRow(scroll, text, stamp)
	local row = vgui.Create("DPanel", scroll)
	row:SetSize(scroll:GetWide() - 10, 30)
	row.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	local date = DankUI.CreateLabel(row, DateText(stamp), "dank_ui.small")
	date:SetPos(row:GetWide() - date:GetWide() - 10, 15 - date:GetTall() / 2)
	date:SetTextColor(dim_text)

	local width = date.x - 20
	local label = DankUI.CreateLabel(row, FitText(text, "dank_ui.small", width), "dank_ui.small")
	label:SetPos(10, 15 - label:GetTall() / 2)
	scroll:AddItem(row)
	return label, width
end

local function AddHistoryRows(scroll, item, history)
	for i = #history, 1, -1 do
		local entry = history[i]
		local label, width = AddHistoryRow(scroll, "", entry.acted_at)
		ShowSteamName(label, entry.steamid, width, (historyWords[entry.action] or entry.action) .. " by ")
	end
	AddHistoryRow(scroll, "Listed by " .. item.seller_name, item.listed_at)
end

local function BackToBrowse(view)
	if IsValid(view.detail) then
		view.detail:Remove()
	end
	view.browse:SetVisible(true)
	view.refresh()
end

local function OpenDetail(view, item, reviews, can_review, history)
	if IsValid(view.detail) then
		view.detail:Remove()
	end
	view.browse:SetVisible(false)

	local detail = vgui.Create("Panel", view.root)
	detail:SetSize(view.root:GetWide(), view.root:GetTall())
	view.detail = detail

	local w, h = detail:GetWide(), detail:GetTall()
	local back = vgui.Create("DButton", detail)
	back:SetSize(50, 40)
	back:SetPos(0, 0)
	back:SetText("<-")
	back.DoClick = function() BackToBrowse(view) end

	local title = DankUI.CreateLabel(detail, FitText(item.name, "dank_ui.medium", w - 120), "dank_ui.medium")
	title:SetPos(w / 2 - title:GetWide() / 2, 20 - title:GetTall() / 2)

	local left_w = math.floor(w * 0.55) - 15
	local scene_view = DefaultView()
	local scene = vgui.Create("DPanel", detail)
	scene:SetPos(10, 50)
	scene:SetSize(left_w, h - 130)
	scene.Paint = function(s, sw, sh)
		draw.RoundedBox(0, 0, 0, sw, sh, DankUI.Panel)
		local preview = Dupes.Previews[item.id]
		if preview then
			scene_view.yaw = 45 + RealTime() * 10 % 360
			local x, y = s:LocalToScreen(0, 0)
			DrawScene(preview, x, y, sw, sh, scene_view)
		else
			draw.SimpleText("Loading preview...", "dank_ui.small", sw / 2, sh / 2, DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, sw, sh)
	end

	local viewer = vgui.Create("DButton", scene)
	viewer:SetSize(150, 30)
	viewer:SetPos(scene:GetWide() - 160, scene:GetTall() - 40)
	viewer:SetText("Open 3D Viewer")
	viewer.DoClick = function() OpenViewer(item) end

	local stats = {
		{"PROPS", item.prop_count},
		{"CONSTRAINTS", item.constraint_count},
		{"SALES", string.Comma(item.sales)},
		{"SPAWNED", string.Comma(item.spawns)}
	}
	local stats_bg = vgui.Create("DPanel", detail)
	stats_bg:SetPos(10, h - 70)
	stats_bg:SetSize(left_w, 60)
	stats_bg.Paint = function(s, sw, sh)
		draw.RoundedBox(0, 0, 0, sw, sh, DankUI.Panel)
		local cell = sw / #stats
		for i, stat in ipairs(stats) do
			draw.SimpleText(stat[1], "dank_ui.small", cell * (i - 0.5), 8, dim_text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			draw.SimpleText(stat[2], "dank_ui.medium", cell * (i - 0.5), sh - 6, DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		end
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, sw, sh)
	end

	local right_x = left_w + 20
	local right_w = w - right_x - 10

	local seller = DankUI.CreateLabel(detail, FitText("by " .. item.seller_name .. "  -  Listing #" .. item.id, "dank_ui.small", right_w), "dank_ui.small")
	seller:SetPos(right_x, 50)

	local average = AverageRating(item)
	local rating = vgui.Create("DPanel", detail)
	rating:SetPos(right_x, 75)
	rating:SetSize(right_w, 20)
	rating.Paint = function(s, rw, rh)
		DrawStars(0, 2, 16, average, 3)
		draw.SimpleText(string.format("%.1f  (%d reviews)", average, item.rating_count), "dank_ui.small", 5 * 19 + 8, rh / 2, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local reviews_top = 105
	if item.description != "" then
		local description = DankUI.CreateLabel(detail, table.concat(DankUI.WordWrap("dank_ui.20", item.description, right_w), "\n"), "dank_ui.20")
		description:SetPos(right_x, reviews_top)
		reviews_top = description.y + description:GetTall() + 10
	end
	if LocalPlayer():IsAdminPlus() then
		local history_label = DankUI.CreateLabel(detail, "History", "dank_ui.medium")
		history_label:SetPos(right_x, reviews_top)
		local history_scroll = vgui.Create("dank_ui.scroll", detail)
		history_scroll:SetPos(right_x, reviews_top + 40)
		history_scroll:SetSize(right_w, HISTORY_HEIGHT)
		AddHistoryRows(history_scroll, item, history)
		reviews_top = history_scroll.y + HISTORY_HEIGHT + 10
	end

	local reviews_label = DankUI.CreateLabel(detail, "Reviews", "dank_ui.medium")
	reviews_label:SetPos(right_x, reviews_top)
	if can_review then
		local write = vgui.Create("DButton", detail)
		write:SetSize(140, 30)
		write:SetPos(right_x + right_w - 140, reviews_top)
		write:SetText("Write a Review")
		write.DoClick = function() OpenReviewForm(item) end
	end

	local actions = DetailActions(item)
	local status_text = DetailStatus(item)
	local actions_top = h - 60 - (#actions > 2 and 60 or 0)
	local status_lines = status_text != "" and DankUI.WordWrap("dank_ui.20", status_text, right_w - 20) or {}
	local status_h = #status_lines * draw.GetFontHeight("dank_ui.20")
	local scroll_top = reviews_top + 40
	local scroll_bottom = actions_top - (status_h > 0 and status_h + 15 or 10)

	local scroll = vgui.Create("dank_ui.scroll", detail)
	scroll:SetPos(right_x, scroll_top)
	scroll:SetSize(right_w, math.max(scroll_bottom - scroll_top, 40))
	AddReviewRows(scroll, reviews)

	if #status_lines > 0 then
		local status = DankUI.CreateLabel(detail, table.concat(status_lines, "\n"), "dank_ui.20")
		status:SetPos(right_x + right_w / 2 - status:GetWide() / 2, actions_top - status_h - 8)
		if warningStatuses[item.status] then
			status:SetTextColor(orange)
		end
	end

	local per_row = math.min(#actions, 2)
	for i, action in ipairs(actions) do
		local column, row = (i - 1) % 2, math.floor((i - 1) / 2)
		local button_w = (right_w - (per_row - 1) * 10) / per_row
		local button = vgui.Create("DButton", detail)
		button:SetSize((i == #actions && column == 0) and right_w or button_w, 50)
		button:SetPos(right_x + column * (button_w + 10), actions_top + row * 60)
		button:SetText(action[1])
		button.DoClick = action[2]
	end
end

local function BuildCard(card, item, slot)
	card:SetCursor("hand")
	card.OnMousePressed = function() RequestDetail(state, item.id) end

	local w, h = card:GetWide(), card:GetTall()
	local name = DankUI.CreateLabel(card, FitText(item.name, "dank_ui.small", w - 16), "dank_ui.small")
	name:SetPos(8, 6)

	local seller = DankUI.CreateLabel(card, FitText(item.seller_name, "dank_ui.small", w - 110), "dank_ui.small")
	seller:SetPos(w - seller:GetWide() - 8, 28)
	seller:SetTextColor(dim_text)

	local average = AverageRating(item)
	card.Paint = function(s, cw, ch)
		draw.RoundedBox(0, 0, 0, cw, ch, DankUI.Panel)
		local preview = Dupes.Previews[item.id]
		if preview then
			if s.ThumbnailFor != preview then
				s.ThumbnailMaterial = RenderThumbnail(slot, preview)
				s.ThumbnailFor = preview
			end
			local image = ch - 90
			surface.SetMaterial(s.ThumbnailMaterial)
			surface.SetDrawColor(255, 255, 255)
			surface.DrawTexturedRect(cw / 2 - image / 2, 52, image, image)
		end
		DrawStars(8, 32, 12, average, 2)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, cw, ch)
	end

	local price_bg = vgui.Create("DPanel", card)
	price_bg:SetSize(w, 30)
	price_bg:SetPos(0, h - 30)
	price_bg:SetMouseInputEnabled(false)

	local left_text = DarkRP.formatMoney(item.price)
	if state.mode == "Purchases" then
		left_text = "Owned"
	elseif state.mode == "My Dupes" && item.status != "Live" then
		left_text = item.status
	end
	local price = DankUI.CreateLabel(price_bg, left_text, "dank_ui.small")
	price:SetPos(5, 5)
	local right = DankUI.CreateLabel(price_bg, item.prop_count .. " props", "dank_ui.small")
	right:SetPos(price_bg:GetWide() - right:GetWide() - 5, 5)
end

local function UpdatePageLabel(view)
	local label = view.page_label
	label:SetText("Page " .. view.page .. " / " .. view.page_count)
	label:SizeToContents()
	label:SetPos(label:GetParent():GetWide() / 2 - label:GetWide() / 2, label:GetParent():GetTall() / 2 - label:GetTall() / 2)
end

local function FillGrid(items)
	local layout = state.layout
	layout:Clear()

	local columns = math.Round(layout:GetWide() / 250)
	local size = (layout:GetWide() - (columns * 10)) / columns
	local ids = {}
	for slot, item in ipairs(items) do
		local card = layout:Add("DPanel")
		card:SetSize(size, size)
		BuildCard(card, item, slot)
		table.insert(ids, item.id)
	end

	if #items == 0 then
		local empty = layout:Add("DPanel")
		empty:SetSize(layout:GetWide() - 10, 40)
		local label = DankUI.CreateLabel(empty, state.mode == "Purchases" and "You do not own any dupes yet." or "No dupes found.", "dank_ui.small")
		label:SetPos(10, 10)
	end

	UpdatePageLabel(state)
	RequestPreviews(ids)
end

local function AddPagination(parent, view, request)
	local bar = vgui.Create("DPanel", parent)
	bar:SetSize(parent:GetWide(), 30)
	bar:SetPos(0, parent:GetTall() - bar:GetTall())

	local back = vgui.Create("DButton", bar)
	back:SetSize(80, bar:GetTall())
	back:SetPos(0, 0)
	back:SetText("Previous")
	back.DoClick = function()
		if view.page <= 1 then return end
		view.page = view.page - 1
		request()
	end

	view.page_label = DankUI.CreateLabel(bar, "Page 1 / 1", "dank_ui.small")
	view.page_label:SetPos(bar:GetWide() / 2 - view.page_label:GetWide() / 2, bar:GetTall() / 2 - view.page_label:GetTall() / 2)

	local next_button = vgui.Create("DButton", bar)
	next_button:SetSize(80, bar:GetTall())
	next_button:SetPos(bar:GetWide() - next_button:GetWide(), 0)
	next_button:SetText("Next")
	next_button.DoClick = function()
		if view.page >= view.page_count then return end
		view.page = view.page + 1
		request()
	end
end

function Dupes.DrawPage(panel)
	state = {root = panel, mode = "Popular", page = 1, page_count = 1, term = "", refresh = RequestPage}
	detailView = state
	panel.PaintOver = function(s)
		if s.DupesRequested then return end
		s.DupesRequested = true
		RequestPage()
	end

	local browse = vgui.Create("Panel", panel)
	browse:SetSize(panel:GetWide(), panel:GetTall())
	state.browse = browse

	local buttons = {}
	local labels = table.Copy(Dupes.Modes)
	table.insert(labels, "List Dupe")
	local button_w = browse:GetWide() / #labels
	for i, label in ipairs(labels) do
		local btn = vgui.Create("DButton", browse)
		btn:SetSize(button_w, 30)
		btn:SetPos((i - 1) * button_w, 0)
		btn:SetText(label)
		btn.Selected = label == state.mode
		btn.DoClick = function()
			if label == "List Dupe" then
				detailView = state
				net.Start("Marketplace.Dupes.Prepare")
				net.SendToServer()
				return
			end
			for _, other in ipairs(buttons) do
				other.Selected = other == btn
			end
			state.mode = label
			state.page = 1
			RequestPage()
		end
		table.insert(buttons, btn)
	end

	local search_bar = vgui.Create("DTextEntry", browse)
	search_bar:SetSize(browse:GetWide() / 2 - 15, 30)
	search_bar:SetPos(10, 40)
	search_bar:SetPlaceholderText("Search by dupe, seller or SteamID64...")

	local search_button = vgui.Create("DButton", browse)
	search_button:SetSize(100, 30)
	search_button:SetPos(search_bar.x + search_bar:GetWide() + 10, 40)
	search_button:SetText("Search")
	search_button.DoClick = function()
		state.term = search_bar:GetValue()
		state.page = 1
		RequestPage()
	end

	local scroll = vgui.Create("dank_ui.scroll", browse)
	scroll:SetSize(browse:GetWide() - 10, browse:GetTall() - 120)
	scroll:SetPos(10, 80)

	local layout = vgui.Create("DIconLayout", scroll)
	layout:SetSize(scroll:GetWide(), scroll:GetTall())
	layout:SetSpaceX(10)
	layout:SetSpaceY(10)
	scroll:AddItem(layout)
	layout.OnSizeChanged = function() scroll:InvalidateLayout() end
	state.layout = layout

	AddPagination(browse, state, RequestPage)
end

local function StatusColor(status)
	if status == "Pending" then return orange end
	if status == "Denied" || status == "Removed" then return DankUI.Red end
	if status == "Unlisted" then return dim_text end
end

local function BanEndsText(ends_at)
	if ends_at == 0 then return "Permanent", DankUI.Red end
	return DateText(ends_at)
end

local listingColumns = {
	{title = "#", x = 0, text = function(row) return tostring(row.id) end},
	{title = "Dupe", x = 0.04, text = function(row) return row.name end},
	{title = "Seller", x = 0.18, text = function(row) return row.seller_name end},
	{title = "SteamID64", x = 0.31, text = function(row) return row.seller_steamid end},
	{title = "Price", x = 0.44, text = function(row) return DarkRP.formatMoney(row.price) end},
	{title = "Status", x = 0.54, text = function(row) return row.status, StatusColor(row.status) end},
	{title = "Sales", x = 0.62, text = function(row) return string.Comma(row.sales) end},
	{title = "Reviewed by", x = 0.68, text = function(row)
		if row.reviewed_by == "" then return "-", dim_text end
		return "", nil, row.reviewed_by
	end},
	{title = "Listed", x = 0.83, text = function(row) return DateText(row.listed_at) end}
}

local sellerColumns = {
	{title = "Seller", x = 0, text = function(row) return row.name end},
	{title = "SteamID64", x = 0.17, text = function(row) return row.steamid end},
	{title = "Dupes", x = 0.33, text = function(row) return tostring(row.dupes) end},
	{title = "Live", x = 0.40, text = function(row) return tostring(row.live) end},
	{title = "Pending", x = 0.47, text = function(row) return tostring(row.pending) end},
	{title = "Denied", x = 0.55, text = function(row) return tostring(row.denied) end},
	{title = "Removed", x = 0.63, text = function(row) return tostring(row.removed) end},
	{title = "Sales", x = 0.72, text = function(row) return string.Comma(row.sales) end},
	{title = "Banned", x = 0.80, text = function(row)
		if !row.banned then return "No", dim_text end
		local ends, color = BanEndsText(row.ban_ends)
		return ends, color or orange
	end}
}

local banColumns = {
	{title = "Player", x = 0, text = function(row)
		if row.name != "" then return row.name end
		return "", nil, row.steamid
	end},
	{title = "SteamID64", x = 0.17, text = function(row) return row.steamid end},
	{title = "Reason", x = 0.33, text = function(row) return row.reason end},
	{title = "Ends", x = 0.66, text = function(row) return BanEndsText(row.ends_at) end},
	{title = "Banned by", x = 0.82, text = function(row) return "", nil, row.staff_steamid end}
}

local adminViews = {
	Pending = {columns = listingColumns, buttons = 1, search = "Search by dupe, seller or SteamID64...", empty = "No dupes are waiting for approval."},
	Listings = {columns = listingColumns, buttons = 1, search = "Search by dupe, seller or SteamID64...", empty = "No dupes found."},
	Sellers = {columns = sellerColumns, buttons = 2, search = "Search by name or SteamID64...", empty = "No sellers found."},
	Bans = {columns = banColumns, buttons = 1, search = "Search by name or SteamID64...", empty = "Nobody is banned from listing dupes."}
}

local function ColumnSpans(columns, width)
	local spans = {}
	for i, column in ipairs(columns) do
		local x = 10 + math.floor(column.x * width)
		local next_x = columns[i + 1] and 10 + math.floor(columns[i + 1].x * width) or width
		spans[i] = {x = x, w = next_x - x - 10}
	end
	return spans
end

local function AdminTextWidth()
	return admin.scroll:GetWide() - adminViews[admin.view].buttons * 120 - 10
end

local function AddAdminMessage(text)
	local panel = vgui.Create("DPanel")
	panel:SetSize(admin.scroll:GetWide(), 40)
	local label = DankUI.CreateLabel(panel, text, "dank_ui.small")
	label:SetPos(10, 10)
	admin.scroll:AddItem(panel)
end

local function BuildAdminHeader()
	admin.header:Clear()
	local columns = adminViews[admin.view].columns
	for i, span in ipairs(ColumnSpans(columns, AdminTextWidth())) do
		local label = DankUI.CreateLabel(admin.header, columns[i].title, "dank_ui.small")
		label:SetPos(span.x, admin.header:GetTall() / 2 - label:GetTall() / 2)
		label:SetTextColor(dim_text)
	end
end

local function ShowAdminView(view, term)
	admin.view, admin.term, admin.status, admin.page = view, term, "", 1
	for label, button in pairs(admin.buttons) do
		button.Selected = label == view
	end
	admin.search:SetValue(term)
	admin.search:SetPlaceholderText(adminViews[view].search)
	admin.status_box:SetValue("All statuses")
	admin.status_box:SetVisible(view == "Listings")
	BuildAdminHeader()
	admin.scroll:Reset()
	AddAdminMessage("Loading...")
	RequestAdmin()
end

local function ConfirmUnban(row)
	Confirm("Lift the dupe listing ban on " .. (row.name != "" and row.name or row.steamid) .. "?", function()
		net.Start("Marketplace.Dupes.Unban")
			net.WriteString(row.steamid)
		net.SendToServer()
	end)
end

local function AdminRowButtons(row)
	if admin.view == "Sellers" then
		local ban_action = row.banned and {"Unban", function() ConfirmUnban(row) end} or {"Ban", function() OpenBanForm(row.steamid) end}
		return {{"Listings", function() ShowAdminView("Listings", row.steamid) end}, ban_action}
	end
	if admin.view == "Bans" then
		return {{"Unban", function() ConfirmUnban(row) end}}
	end
	return {{"Open", function() RequestDetail(admin, row.id) end}}
end

local function AddAdminRow(row)
	local columns = adminViews[admin.view].columns
	local panel = vgui.Create("DPanel")
	panel:SetSize(admin.scroll:GetWide(), ROW_HEIGHT)
	panel.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, w, h)
	end

	for i, span in ipairs(ColumnSpans(columns, AdminTextWidth())) do
		local text, color, steamid = columns[i].text(row)
		local label = DankUI.CreateLabel(panel, FitText(text, "dank_ui.small", span.w), "dank_ui.small")
		label:SetPos(span.x, ROW_HEIGHT / 2 - label:GetTall() / 2)
		if color then
			label:SetTextColor(color)
		end
		if steamid then
			ShowSteamName(label, steamid, span.w)
		end
	end

	local buttons = AdminRowButtons(row)
	for i, action in ipairs(buttons) do
		local button = vgui.Create("DButton", panel)
		button:SetSize(110, ROW_HEIGHT - 8)
		button:SetPos(panel:GetWide() - (#buttons - i + 1) * 120, 4)
		button:SetText(action[1])
		button.DoClick = action[2]
	end
	admin.scroll:AddItem(panel)
end

local function FillAdminList(rows)
	admin.scroll:Reset()
	if #rows == 0 then
		AddAdminMessage(adminViews[admin.view].empty)
	end
	for _, row in ipairs(rows) do
		AddAdminRow(row)
	end
	UpdatePageLabel(admin)
end

function Dupes.DrawAdminPage(panel)
	admin = {root = panel, view = "Pending", status = "", term = "", page = 1, page_count = 1, buttons = {}, refresh = RequestAdmin}
	panel.PaintOver = function(s)
		if s.AdminRequested then return end
		s.AdminRequested = true
		RequestAdmin()
	end

	local browse = vgui.Create("Panel", panel)
	browse:SetSize(panel:GetWide(), panel:GetTall())
	admin.browse = browse

	local labels = table.Copy(Dupes.AdminViews)
	table.insert(labels, "Ban Player")
	local button_w = browse:GetWide() / #labels
	for i, label in ipairs(labels) do
		local button = vgui.Create("DButton", browse)
		button:SetSize(button_w, 30)
		button:SetPos((i - 1) * button_w, 0)
		button:SetText(label)
		button.Selected = label == admin.view
		button.DoClick = function()
			if label == "Ban Player" then
				OpenBanForm()
				return
			end
			ShowAdminView(label, "")
		end
		admin.buttons[label] = button
	end

	local search = vgui.Create("DTextEntry", browse)
	search:SetSize(browse:GetWide() / 2 - 15, 30)
	search:SetPos(10, 40)
	search:SetPlaceholderText(adminViews[admin.view].search)
	admin.search = search

	local search_button = vgui.Create("DButton", browse)
	search_button:SetSize(100, 30)
	search_button:SetPos(search.x + search:GetWide() + 10, 40)
	search_button:SetText("Search")
	search_button.DoClick = function()
		admin.term = search:GetValue()
		admin.page = 1
		RequestAdmin()
	end

	local status_box = vgui.Create("DComboBox", browse)
	status_box:SetSize(200, 30)
	status_box:SetPos(search_button.x + search_button:GetWide() + 10, 40)
	status_box:SetSortItems(false)
	status_box:AddChoice("All statuses", "", true)
	for _, status in ipairs(Dupes.Statuses) do
		status_box:AddChoice(status, status)
	end
	status_box.OnSelect = function(s, index, value, data)
		admin.status = data
		admin.page = 1
		RequestAdmin()
	end
	status_box:SetVisible(false)
	admin.status_box = status_box

	local header = vgui.Create("Panel", browse)
	header:SetPos(10, 80)
	header:SetSize(browse:GetWide() - 10, 24)
	admin.header = header

	local scroll = vgui.Create("dank_ui.scroll", browse)
	scroll:SetPos(10, 105)
	scroll:SetSize(browse:GetWide() - 10, browse:GetTall() - 145)
	scroll:SetSpacing(2)
	admin.scroll = scroll

	AddPagination(browse, admin, RequestAdmin)
	BuildAdminHeader()
	AddAdminMessage("Loading...")
end

net.Receive("Marketplace.Dupes.Page", function()
	local mode = net.ReadString()
	local items = net.ReadTable()
	local page = net.ReadUInt(16)
	local page_count = net.ReadUInt(16)
	if !IsValid(state.layout) || mode != state.mode then return end

	state.page, state.page_count = page, page_count
	FillGrid(items)
end)

net.Receive("Marketplace.Dupes.Admin", function()
	local view = net.ReadString()
	local rows = net.ReadTable()
	local page = net.ReadUInt(16)
	local page_count = net.ReadUInt(16)
	local pending_count = net.ReadUInt(16)
	if !IsValid(admin.root) then return end

	admin.buttons.Pending:SetText("Pending (" .. pending_count .. ")")
	if view != admin.view then return end
	admin.page, admin.page_count = page, page_count
	FillAdminList(rows)
end)

net.Receive("Marketplace.Dupes.Preview", function()
	local id = net.ReadUInt(32)
	Dupes.Previews[id] = net.ReadTable()
end)

net.Receive("Marketplace.Dupes.Detail", function()
	local item = net.ReadTable()
	local reviews = net.ReadTable()
	local can_review = net.ReadBool()
	local history = net.ReadTable()
	if !detailView || !IsValid(detailView.root) then return end

	OpenDetail(detailView, item, reviews, can_review, history)
	RequestPreviews({item.id})
end)

net.Receive("Marketplace.Dupes.Prepare", function()
	local preview = net.ReadTable()
	local prop_count = net.ReadUInt(16)
	local constraint_count = net.ReadUInt(16)
	OpenListForm(preview, prop_count, constraint_count)
end)

