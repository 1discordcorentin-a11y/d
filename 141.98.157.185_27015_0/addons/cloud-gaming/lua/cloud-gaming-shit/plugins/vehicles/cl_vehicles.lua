-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/vehicles/cl_vehicles.lua
local w, h = 800, 500

local UNDERGLOW_DRAW_DIST_SQR = 4000000
local UNDERGLOW_TRACE_DEPTH = Vector(0, 0, 160)
local UNDERGLOW_TRACE_MASK = bit.bor(MASK_SOLID_BRUSHONLY, MASK_WATER)
local UNDERGLOW_LIGHT_HEIGHT = 16
local UNDERGLOW_BRIGHTNESS = 6
local UNDERGLOW_LIGHT_SIZE = 260
local UNDERGLOW_GLOW_SIZE = 200
local UNDERGLOW_MATERIAL = Material("sprites/light_glow02_add")
local CHIP_SIZE = 28
local CHIP_GAP = 4
local CHIPS_PER_ROW = 8
local THIRD_PERSON_WALL_OFFSET = 4
local THIRD_PERSON_HULL = Vector(THIRD_PERSON_WALL_OFFSET, THIRD_PERSON_WALL_OFFSET, THIRD_PERSON_WALL_OFFSET)
local SHOWROOM_W, SHOWROOM_H = 480, 360
local COLUMN_X, COLUMN_W = 500, 290
local ROW_TALL = 44
local ROW_HOVER = Color(61, 61, 61)
local DIM_TEXT = Color(250, 250, 250, 150)
local DISABLED_TEXT = Color(120, 120, 120, 180)
local SHOWROOM_FLOOR = Color(133, 212, 250, 22)
local KART_TOP_MPH = 71
local ENGINE_SPEED_SCALE = 1.2
local SPIN_SPEED = 12
local DRAG_SPEED = 0.5
local BUSY_SECONDS = 1.1
local GLOW_FOOTPRINT_SCALE = 1.6
local THIRD_PERSON_DISTANCE = 85
local THIRD_PERSON_RAISE = Vector(0, 0, 7.5)
local THIRD_PERSON_ROOT_DEPTH = 16
local trackedVehicles = {}
local toColor = Cloud.Vehicles.ToColor
local findEquippedColor = Cloud.Vehicles.FindEquippedColor
local garage

local function confirmPurchase(question, onYes)
	local confirm = vgui.Create("dank_ui.confirm")
	confirm:SetQuestion(question)
	confirm.OnYes = function()
		confirm:Remove()
		onYes()
	end
end

local function addColorChip(row, x, color, equipped, onHover, onLeave, onClick)
	local chip = vgui.Create("DButton", row)
	chip:SetText("")
	chip:SetSize(CHIP_SIZE, CHIP_SIZE)
	chip:SetPos(x, 0)
	chip.Paint = function(_, width, height)
		draw.RoundedBox(0, 0, 0, width, height, color)
		surface.SetDrawColor(equipped and DankUI.CloudBlue or DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, width, height, equipped and 2 or 1)
	end
	chip.OnCursorEntered = onHover
	chip.OnCursorExited = onLeave
	chip.DoClick = onClick
end

local function ignoreEntities()
	return false
end

local function drawUnderglow(veh, eyePos)
	local glow = veh:GetNWVector("CloudUnderglow")
	if glow:IsZero() or veh:GetPos():DistToSqr(eyePos) > UNDERGLOW_DRAW_DIST_SQR then return end
	local center = veh:WorldSpaceCenter()
	local tr = util.TraceLine({start = center, endpos = center - UNDERGLOW_TRACE_DEPTH, mask = UNDERGLOW_TRACE_MASK, filter = ignoreEntities})
	if not tr.Hit then return end
	render.DrawQuadEasy(tr.HitPos + tr.HitNormal, tr.HitNormal, UNDERGLOW_GLOW_SIZE, UNDERGLOW_GLOW_SIZE, Color(glow.x, glow.y, glow.z), 0)
	local light = DynamicLight(veh:EntIndex())
	if not light then return end
	light.pos = tr.HitPos + tr.HitNormal * UNDERGLOW_LIGHT_HEIGHT
	light.r = glow.x
	light.g = glow.y
	light.b = glow.z
	light.brightness = UNDERGLOW_BRIGHTNESS
	light.Decay = 1000
	light.Size = UNDERGLOW_LIGHT_SIZE
	light.DieTime = CurTime() + 0.1
end

hook.Add("OnEntityCreated", "Cloud.Vehicles.TrackUnderglow", function(ent)
	if ent:IsVehicle() then
		trackedVehicles[ent] = true
	end
end)

hook.Add("EntityRemoved", "Cloud.Vehicles.TrackUnderglow", function(ent)
	trackedVehicles[ent] = nil
end)

hook.Add("PostDrawTranslucentRenderables", "Cloud.Vehicles.Underglow", function(depth, skybox)
	if depth or skybox then return end
	local eyePos = EyePos()
	render.SetMaterial(UNDERGLOW_MATERIAL)
	for veh in pairs(trackedVehicles) do
		if IsValid(veh) and not veh:IsDormant() then
			drawUnderglow(veh, eyePos)
		end
	end
end)

local function cloudVehicleRoot(veh)
	local current = veh
	for _ = 1, THIRD_PERSON_ROOT_DEPTH do
		if not IsValid(current) then return end
		if IsValid(current:GetNWEntity("CloudSpawnOwner")) then return current end
		current = current:GetParent()
	end
end

local function vehicleThirdPersonOrigin(veh, root, view)
	local mins, maxs = root:GetRenderBounds()
	local distance = (maxs - mins):Length() * (1 + veh:GetCameraDistance())
	local tr = util.TraceHull({
		start = view.origin,
		endpos = view.origin - view.angles:Forward() * distance,
		mins = -THIRD_PERSON_HULL,
		maxs = THIRD_PERSON_HULL,
		mask = MASK_SOLID_BRUSHONLY,
	})
	if tr.Hit and not tr.StartSolid then
		return tr.HitPos + tr.HitNormal * THIRD_PERSON_WALL_OFFSET
	end
	return tr.HitPos
end

local function seatThirdPersonOrigin(veh, ply, view)
	local tr = util.TraceLine({
		start = view.origin,
		endpos = view.origin - view.angles:Forward() * THIRD_PERSON_DISTANCE,
		filter = {ply, veh, veh:GetParent()},
	})
	return tr.HitPos + THIRD_PERSON_RAISE
end

hook.Add("CalcVehicleView", "Cloud.Vehicles.ThirdPerson", function(veh, ply, view)
	local kartView = Cloud.Vehicles.KartCameraView and Cloud.Vehicles.KartCameraView(veh, ply, view)
	if kartView then return kartView end
	if ply:GetViewEntity() ~= ply or veh.sligwolf_entity or veh:GetNWBool("sligwolf_entity") then return end
	local thirdPerson = GetConVar("cg_thirdperson")
	if not thirdPerson or not thirdPerson:GetBool() then return view end
	local root = cloudVehicleRoot(veh)
	view.origin = IsValid(root) and vehicleThirdPersonOrigin(veh, root, view) or seatThirdPersonOrigin(veh, ply, view)
	view.drawviewer = true
	return view
end)

local buildColumn

local function setEnabled(button, enabled)
	button:SetEnabled(enabled)
	if not enabled then
		button:SetTextColor(DISABLED_TEXT)
	end
end

local function createLabel(parent, text, color, font)
	local label = DankUI.CreateLabel(parent, text, font or "dank_ui.small")
	label:SetTextColor(color)
	return label
end

local function wrapText(text, width)
	local lines = {}
	for _, line in ipairs(DankUI.WordWrap("dank_ui.small", text, width)) do
		line = string.Trim(line)
		if line ~= "" then
			table.insert(lines, line)
		end
	end
	return table.concat(lines, "\n")
end

local function isBusy()
	return IsValid(garage) and (garage.busyUntil or 0) > CurTime()
end

local function markBusy()
	if IsValid(garage) then
		garage.busyUntil = CurTime() + BUSY_SECONDS
	end
end

local function isPersonal(data)
	return not data.legacyOnly and not data.prestigeOnly
end

local function getCustomization(key)
	return garage.customizations[key] or {colors = {}}
end

local function canCustomize(page)
	return garage.owned[page.key] and isPersonal(page.data)
end

local function equippedLook(page)
	local customization = getCustomization(page.key)
	local paint = findEquippedColor(customization, "paint")
	local glow = findEquippedColor(customization, "underglow")
	return paint and toColor(paint) or page.data.stockColor or color_white, customization.parts or {}, glow and toColor(glow)
end

local function showLook(page, paint, parts, glow)
	local model = page.model
	if not IsValid(model) then return end
	model:SetColor(paint)
	if page.data.kart and IsValid(model.Entity) then
		Cloud.Vehicles.ApplyKartBodygroups(model.Entity, parts)
	end
	page.glow = glow
end

local function resetLook(page)
	showLook(page, equippedLook(page))
end

local function slotText(part)
	local slots = {}
	for _, group in ipairs(Cloud.Vehicles.KartBodygroups) do
		if part.bodygroups[group] then
			table.insert(slots, group)
		end
	end
	local text = table.concat(slots, " + ")
	return string.upper(string.sub(text, 1, 1)) .. string.sub(text, 2)
end

local function statusText(page)
	local key, data = page.key, page.data
	local owned = garage.owned[key]
	local text = DarkRP.formatMoney(data.price or 0)
	if owned and garage.outKey == key then
		text = "Out now"
	elseif owned and data.prestigeOnly then
		text = "Gang prestige unlock"
	elseif owned and data.legacyOnly then
		text = "Legacy reward"
	elseif owned then
		text = "Owned"
	end
	if data.kart then
		local engine = owned and tobool(getCustomization(key).engine)
		text = text .. "  -  top speed " .. math.Round(KART_TOP_MPH * (engine and ENGINE_SPEED_SCALE or 1)) .. " mph"
	end
	return text, owned
end

local function addUpgradeRow(scroll, row)
	local button = vgui.Create("DButton", scroll:GetCanvas())
	button:SetText("")
	button:SetTall(ROW_TALL)
	button:SetCursor(row.onClick and "hand" or "arrow")
	button.Paint = function(self, width, height)
		draw.RoundedBox(0, 0, 0, width, height, row.onClick and self:IsHovered() and ROW_HOVER or DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, width, height)
		if not row.swatch then return end
		draw.RoundedBox(0, width - 32, 11, 22, 22, row.swatch)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(width - 32, 11, 22, 22)
	end
	createLabel(button, row.name, DankUI.TextColor):SetPos(10, 3)
	local state = createLabel(button, row.state, row.stateColor or DIM_TEXT)
	state:SetPos(10, ROW_TALL - state:GetTall() - 3)
	if row.slot then
		local slot = createLabel(button, row.slot, DIM_TEXT)
		button.PerformLayout = function(self, width)
			slot:SetPos(width - slot:GetWide() - 10, 3)
		end
	end
	button.DoClick = function()
		if row.onClick and not isBusy() then
			row.onClick()
		end
	end
	button.OnCursorEntered = row.onEnter
	button.OnCursorExited = row.onLeave
	scroll:AddItem(button)
end

local function addPartRow(scroll, page, part, parts, owned)
	local key, data = page.key, page.data
	local fitted = parts[part.id] == true
	local bought = parts[part.id] ~= nil
	local state = DarkRP.formatMoney(part.price)
	if fitted then
		state = "Fitted - click to remove"
	elseif bought then
		state = "Owned - click to fit"
	end
	addUpgradeRow(scroll, {
		name = part.name,
		slot = slotText(part),
		state = state,
		stateColor = fitted and DankUI.CloudBlue,
		onEnter = function()
			local paint, current, glow = equippedLook(page)
			local preview = table.Copy(current)
			if not fitted then
				for other in pairs(preview) do
					if Cloud.Vehicles.KartPartsClash(part.id, other) then
						preview[other] = false
					end
				end
			end
			preview[part.id] = not fitted
			showLook(page, paint, preview, glow)
		end,
		onLeave = function()
			resetLook(page)
		end,
		onClick = owned and function()
			if bought then
				net.Start("Cloud.Vehicles.EquipPart")
					net.WriteString(key)
					net.WriteString(part.id)
					net.WriteBool(not fitted)
				net.SendToServer()
				markBusy()
				return
			end
			confirmPurchase("Buy " .. part.name .. " for your " .. data.name .. " for " .. DarkRP.formatMoney(part.price) .. "?", function()
				net.Start("Cloud.Vehicles.BuyPart")
					net.WriteString(key)
					net.WriteString(part.id)
				net.SendToServer()
				markBusy()
			end)
		end,
	})
end

local function buildUpgradeList(page, column)
	local key, data = page.key, page.data
	local owned = garage.owned[key]
	local header = createLabel(column, "Upgrades", DankUI.TextColor)
	if not isPersonal(data) then
		local note = createLabel(column, wrapText(data.prestigeOnly and "Gang karts use your gang colour. Upgrades are for your own Go-Kart." or "Legacy vehicles can't be upgraded.", COLUMN_W), DIM_TEXT)
		note:SetPos(0, header:GetTall() + 8)
		return
	end
	local hint = createLabel(column, owned and "hover to preview" or "buy it to unlock", DIM_TEXT)
	hint:SetPos(COLUMN_W - hint:GetWide(), 0)
	local scroll = vgui.Create("dank_ui.scroll", column)
	scroll:SetPos(0, header:GetTall() + 8)
	scroll:SetSize(COLUMN_W, column:GetTall() - scroll.y - (data.kart and 30 or 0))
	scroll:SetSpacing(2)
	local customization = getCustomization(key)
	local paint, parts, glow = equippedLook(page)
	local function openColors(colorType)
		page.mode = colorType
		buildColumn(page)
	end
	addUpgradeRow(scroll, {
		name = "Paint",
		state = findEquippedColor(customization, "paint") and "Custom paint" or "Stock paint",
		swatch = paint,
		onClick = owned and function()
			openColors("paint")
		end,
	})
	addUpgradeRow(scroll, {
		name = "Underglow",
		state = glow and "Fitted" or "Off",
		stateColor = glow and DankUI.CloudBlue,
		swatch = glow,
		onClick = owned and function()
			openColors("underglow")
		end,
	})
	local engine = tobool(customization.engine)
	addUpgradeRow(scroll, {
		name = "Engine +20%",
		state = engine and "Fitted" or DarkRP.formatMoney(Cloud.Vehicles.EngineUpgradePrice),
		stateColor = engine and DankUI.CloudBlue,
		onClick = owned and not engine and function()
			confirmPurchase("Upgrade your " .. data.name .. " engine (+20% top speed) for " .. DarkRP.formatMoney(Cloud.Vehicles.EngineUpgradePrice) .. "?", function()
				net.Start("Cloud.Vehicles.Engine")
					net.WriteString(key)
				net.SendToServer()
				markBusy()
			end)
		end,
	})
	if not data.kart then return end
	for _, part in ipairs(Cloud.Vehicles.KartParts) do
		addPartRow(scroll, page, part, parts, owned)
	end
	local swap = createLabel(column, "Parts on the same spot swap over.", DIM_TEXT)
	swap:SetPos(0, column:GetTall() - swap:GetTall())
end

local function buildColorPanel(page, column)
	local key, data, colorType = page.key, page.data, page.mode
	local isPaint = colorType == "paint"
	local price = Cloud.Vehicles.ColorPrices[colorType]
	local customization = getCustomization(key)
	local equipped = findEquippedColor(customization, colorType)
	local paint, parts, glow = equippedLook(page)
	local startColor = equipped and toColor(equipped) or isPaint and paint or color_white

	local function preview(color)
		if isPaint then
			showLook(page, color, parts, glow)
		else
			showLook(page, paint, parts, color)
		end
	end

	local function equip(colorId)
		net.Start("Cloud.Vehicles.EquipColor")
			net.WriteString(key)
			net.WriteString(colorType)
			net.WriteUInt(colorId, 32)
		net.SendToServer()
		markBusy()
	end

	local bar = vgui.Create("DPanel", column)
	bar:SetSize(COLUMN_W, 40)
	bar.Paint = function(_, width, height)
		draw.RoundedBox(0, 0, 0, width, height, DankUI.Panel)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, width, height)
	end
	local back = vgui.Create("DButton", bar)
	back:SetSize(50, 40)
	back:SetText("Back")
	back.DoClick = function()
		page.mode = nil
		resetLook(page)
		buildColumn(page)
	end
	local title = createLabel(bar, isPaint and "Paint" or "Underglow", DankUI.TextColor)
	title:SetPos(62, (bar:GetTall() - title:GetTall()) / 2)
	local cost = createLabel(bar, DarkRP.formatMoney(price) .. " each", DIM_TEXT)
	cost:SetPos(COLUMN_W - cost:GetWide() - 10, (bar:GetTall() - cost:GetTall()) / 2)

	local saved = {}
	for _, savedColor in ipairs(customization.colors) do
		if savedColor.type == colorType then table.insert(saved, savedColor) end
	end
	local savedLabel = createLabel(column, #saved > 0 and "Your colours (click to use)" or "No saved colours yet", DIM_TEXT)
	savedLabel:SetPos(0, bar:GetTall() + 8)

	local chips = vgui.Create("dank_ui.scroll", column)
	chips:SetPos(0, savedLabel.y + savedLabel:GetTall() + 5)
	chips:SetSize(COLUMN_W, CHIP_SIZE * 2 + CHIP_GAP)

	local none = vgui.Create("DButton", column)
	none:SetPos(0, chips.y + chips:GetTall() + 5)
	none:SetSize(COLUMN_W, 25)
	none:SetText(isPaint and "Use stock paint" or "Turn underglow off")
	none.Selected = not equipped
	none.DoClick = function()
		if equipped and not isBusy() then
			equip(0)
		end
	end

	local newLabel = createLabel(column, "New colour", DIM_TEXT)
	newLabel:SetPos(0, none.y + none:GetTall() + 8)

	local buy = vgui.Create("DButton", column)
	buy:SetSize(COLUMN_W, 30)
	buy:SetPos(0, column:GetTall() - buy:GetTall())
	buy:SetText("Buy for " .. DarkRP.formatMoney(price))

	local mixer = vgui.Create("DColorMixer", column)
	mixer:SetPos(0, newLabel.y + newLabel:GetTall() + 5)
	mixer:SetSize(COLUMN_W, buy.y - mixer.y - 10)
	mixer:SetPalette(false)
	mixer:SetAlphaBar(false)
	mixer:SetWangs(true)
	mixer:SetColor(startColor)
	mixer.ValueChanged = function(_, color)
		preview(color)
	end

	local row
	for i, savedColor in ipairs(saved) do
		local slot = (i - 1) % CHIPS_PER_ROW
		if slot == 0 then
			row = vgui.Create("Panel", chips)
			row:SetTall(CHIP_SIZE + CHIP_GAP)
			chips:AddItem(row)
		end
		local color = toColor(savedColor)
		addColorChip(row, slot * (CHIP_SIZE + CHIP_GAP), color, savedColor.equipped, function()
			preview(color)
		end, function()
			preview(mixer:GetColor())
		end, function()
			if not isBusy() then
				equip(savedColor.id)
			end
		end)
	end

	buy.DoClick = function()
		if isBusy() then return end
		local color = mixer:GetColor()
		confirmPurchase((isPaint and "Paint your " or "Underglow for your ") .. data.name .. " for " .. DarkRP.formatMoney(price) .. "?", function()
			net.Start("Cloud.Vehicles.BuyColor")
				net.WriteString(key)
				net.WriteString(colorType)
				net.WriteUInt(color.r, 8)
				net.WriteUInt(color.g, 8)
				net.WriteUInt(color.b, 8)
			net.SendToServer()
			markBusy()
		end)
	end
end

function buildColumn(page)
	if IsValid(page.column) then
		page.column:Remove()
	end
	local column = vgui.Create("Panel", page)
	column:SetPos(COLUMN_X, 10)
	column:SetSize(COLUMN_W, page:GetTall() - 20)
	page.column = column
	page.previewLabel:SetVisible(page.mode ~= nil)
	if page.mode then
		buildColorPanel(page, column)
	else
		buildUpgradeList(page, column)
	end
end

local function addActionButton(page)
	local key, data = page.key, page.data
	if IsValid(page.action) then page.action:Remove() end
	if IsValid(page.sell) then page.sell:Remove() end
	local owned = garage.owned[key]
	local canSell = owned and isPersonal(data) and not data.noSell
	local button = vgui.Create("DButton", page)
	button:SetPos(10, SHOWROOM_H + 20)
	button:SetSize(canSell and SHOWROOM_W - 100 or SHOWROOM_W, 50)
	page.action = button
	if not owned then
		button:SetText("Buy for " .. DarkRP.formatMoney(data.price or 0))
		setEnabled(button, data.price ~= nil and LocalPlayer():canAfford(data.price))
		button.DoClick = function()
			if isBusy() then return end
			confirmPurchase("Buy the " .. data.name .. " for " .. DarkRP.formatMoney(data.price) .. "?", function()
				RunConsoleCommand("_cloud_buy_vehicle", key)
				markBusy()
			end)
		end
	elseif garage.outKey ~= "" then
		local out = Cloud.Vehicles.ToBuy[garage.outKey]
		button:SetText(garage.outKey == key and "Store" or "Store your " .. (out and out.name or "vehicle") .. " first")
		button.DoClick = function()
			RunConsoleCommand("_cloud_store_vehicle")
			garage:Close()
		end
	else
		button:SetText("Spawn")
		button.DoClick = function()
			RunConsoleCommand("_cloud_spawn_vehicle", key)
			garage:Close()
		end
	end
	if not canSell then return end
	local sell = vgui.Create("DButton", page)
	sell:SetPos(button.x + button:GetWide() + 10, button.y)
	sell:SetSize(90, 50)
	sell:SetText("Sell")
	sell.DoClick = function()
		if isBusy() then return end
		confirmPurchase("Sell your " .. data.name .. " for " .. DarkRP.formatMoney(data.price / 2) .. "?", function()
			RunConsoleCommand("_cloud_sell_vehicle", key)
			markBusy()
		end)
	end
	page.sell = sell
end

local function refreshPage(page)
	if page.mode and not canCustomize(page) then
		page.mode = nil
	end
	local text, owned = statusText(page)
	page.status:SetText(text)
	page.status:SizeToContents()
	page.status:SetTextColor(owned and DankUI.CloudBlue or DankUI.TextColor)
	addActionButton(page)
	buildColumn(page)
	resetLook(page)
end

local function addShowroom(page)
	local data = page.data
	local showroom = vgui.Create("DPanel", page)
	showroom:SetPos(10, 10)
	showroom:SetSize(SHOWROOM_W, SHOWROOM_H)
	showroom.Paint = function(self, width, height)
		draw.RoundedBox(0, 0, 0, width, height, DankUI.Panel)
		draw.BottomGradient(self, page, width, height, SHOWROOM_FLOOR, 0.45)
		surface.SetDrawColor(DankUI.Outline)
		surface.DrawOutlinedRect(0, 0, width, height)
	end

	local model = vgui.Create("DModelPanel", showroom)
	model:SetPos(1, 1)
	model:SetSize(SHOWROOM_W - 2, SHOWROOM_H - 2)
	model:SetModel(data.model)
	model:SetCursor("sizewe")
	model.yaw = 0
	local entity = model.Entity
	if IsValid(entity) then
		local mins, maxs = entity:GetRenderBounds()
		model:SetCamPos(Vector(0.55, 0.55, 0.55) * mins:Distance(maxs))
		model:SetLookAt((mins + maxs) / 2)
		model.floor = Vector(0, 0, mins.z + 0.5)
		model.glowSize = math.max(maxs.x - mins.x, maxs.y - mins.y) * GLOW_FOOTPRINT_SCALE
	end
	model.LayoutEntity = function(self, ent)
		if self.dragX then
			self.yaw = self.dragYaw + (gui.MouseX() - self.dragX) * DRAG_SPEED
		else
			self.yaw = (self.yaw + FrameTime() * SPIN_SPEED) % 360
		end
		ent:SetAngles(Angle(0, self.yaw, 0))
	end
	model.OnMousePressed = function(self, code)
		if code ~= MOUSE_LEFT then return end
		self.dragX, self.dragYaw = gui.MouseX(), self.yaw
		self:MouseCapture(true)
	end
	model.OnMouseReleased = function(self)
		self.dragX = nil
		self:MouseCapture(false)
	end
	model.PreDrawModel = function(self)
		if not page.glow or not self.floor then return end
		local color = self:GetColor()
		render.SetColorModulation(1, 1, 1)
		render.SetMaterial(UNDERGLOW_MATERIAL)
		render.DrawQuadEasy(self.floor, vector_up, self.glowSize, self.glowSize, page.glow, 0)
		render.SetColorModulation(color.r / 255, color.g / 255, color.b / 255)
	end
	page.model = model

	local name = createLabel(showroom, data.name, DankUI.TextColor, "dank_ui.medium")
	name:SetPos(12, 8)
	page.status = createLabel(showroom, "", DankUI.TextColor)
	page.status:SetPos(13, name.y + name:GetTall())
	page.previewLabel = createLabel(showroom, "Preview", DankUI.CloudBlue)
	page.previewLabel:SetPos(SHOWROOM_W - page.previewLabel:GetWide() - 12, 14)
	page.previewLabel:SetVisible(false)
	local tip = createLabel(showroom, wrapText((data.tip and data.tip .. "  " or "") .. "Drag to spin.", SHOWROOM_W - 26), DIM_TEXT)
	tip:SetPos(13, SHOWROOM_H - tip:GetTall() - 8)
end

local function buildPage(page, key)
	page.key, page.data = key, Cloud.Vehicles.ToBuy[key]
	addShowroom(page)
	refreshPage(page)
end

local function vehicleKeys(owned)
	local keys = {}
	for key, data in pairs(Cloud.Vehicles.ToBuy) do
		if isPersonal(data) or owned[key] then
			table.insert(keys, key)
		end
	end
	table.sort(keys, function(a, b)
		local orderA, orderB = Cloud.Vehicles.ToBuy[a].order or 99, Cloud.Vehicles.ToBuy[b].order or 99
		if orderA == orderB then
			return a < b
		end
		return orderA < orderB
	end)
	return keys
end

local function defaultKey(keys, owned)
	for _, key in ipairs(keys) do
		if Cloud.Vehicles.ToBuy[key].kart and owned[key] then
			return key
		end
	end
	return keys[1]
end

local function openGarage(owned, customizations, outKey, selectedKey)
	if IsValid(garage) then
		garage:Remove()
	end
	local keys = vehicleKeys(owned)
	if #keys == 0 then return end
	if not table.HasValue(keys, selectedKey) then
		selectedKey = defaultKey(keys, owned)
	end
	garage = vgui.Create("dank_ui.top_menu")
	garage:SetTitle("Vinny's Garage")
	garage:SetSize(w, h)
	garage:Center()
	garage:SetLastPage(Cloud.Vehicles.ToBuy[selectedKey].name)
	garage.owned, garage.customizations, garage.outKey = owned, customizations, outKey
	garage.keys, garage.pages, garage.selectedKey = keys, {}, selectedKey
	local keyByTitle = {}
	garage.OnNewPage = function(self, title)
		self.selectedKey = keyByTitle[title]
		for _, page in pairs(self.pages) do
			if page.mode then
				page.mode = nil
				buildColumn(page)
			end
			resetLook(page)
		end
	end
	for _, key in ipairs(keys) do
		local data = Cloud.Vehicles.ToBuy[key]
		keyByTitle[data.name] = key
		local page = vgui.Create("DPanel", garage)
		garage:AddPage(data.name, page)
		buildPage(page, key)
		garage.pages[key] = page
	end
end

net.Receive("Cloud.Vehicles.Menu", function()
	local owned = net.ReadTable()
	local customizations = net.ReadTable()
	local outKey = net.ReadString()
	if net.ReadBool() then
		openGarage(owned, customizations, outKey)
		return
	end
	if not IsValid(garage) then return end
	if table.concat(vehicleKeys(owned), ",") ~= table.concat(garage.keys, ",") then
		openGarage(owned, customizations, outKey, garage.selectedKey)
		return
	end
	garage.owned, garage.customizations, garage.outKey = owned, customizations, outKey
	for _, page in pairs(garage.pages) do
		refreshPage(page)
	end
end)

