-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/shop/cl_shop.lua
return function(S)
	local UI = PP.UI
	local controls = UI.Modern or UI
	local G = UI.Graphite
	local P = S.Preview
	local scale = UI.Scale
	local frame, editor, lastView
	local gold = UI.Themes.menu.warning
	local icons = Material("pp_ui/graphite/shop_icons.png", "smooth noclamp")
	local categories = {
		{key = "all", label = "Tous les articles", icon = "assignment", art = 1},
		{key = "equipment", label = "Équipements", icon = "shield", art = 2},
		{key = "objects", label = "Objets", icon = "equipment", art = 3},
	}
	local categoryByKey = {equipment = categories[2], objects = categories[3]}
	local stateHeaderBits = 73
	local itemFixedBits = 33

	local function sameItem(a, b)
		return a and b and a.name == b.name and a.entity == b.entity and a.class == b.class
			and a.price == b.price and a.preview_model == b.preview_model and a.preview_image == b.preview_image
	end

	local function findItem(items, previous)
		if not previous then return end
		local found
		for index, item in ipairs(items) do
			local matches = previous.class and item.class and previous.class == item.class
				or not (previous.class and item.class) and previous.name == item.name and previous.entity == item.entity
			if matches then
				if found then return end
				found = index
			end
		end
		return found
	end

	local function caption(value, size, weight, x, y, color, ax, ay)
		draw.SimpleText(value, UI.Font(size, weight), x, y, color, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
	end

	local function fit(value, size, minimum, weight, width)
		while size > minimum do
			surface.SetFont(UI.Font(size, weight))
			if surface.GetTextSize(value) <= width then break end
			size = size - 2
		end
		return size
	end

	local function paintIcon(art, fallback, x, y, side, color)
		if icons:IsError() then UI.DrawIcon(fallback, x, y, side, color) return end
		local column, row = (art - 1) % 2, math.floor((art - 1) / 2)
		local u, v = column * .5, row * .5
		local glyphs = UI.Themes.glyphs
		if not UI.PaintGlyph(icons, x, y, side, side, color, glyphs.store, u, v, u + .5, v + .5) then
			UI.DrawIcon(fallback, x, y, side, color)
		end
	end

	local function request(state, action, index, item, bonusOnly)
		net.Start(S.NetAction)
		net.WriteUInt(action, 2)
		net.WriteUInt(state.token, 32)
		net.WriteUInt(state.revision, 32)
		net.WriteUInt(index, 6)
		if action == S.Buy then net.WriteBool(bonusOnly == true) end
		if action == S.Save then
			net.WriteBool(item.entity)
			net.WriteUInt(item.price, 31)
			net.WriteString(item.class)
			net.WriteString(item.name)
			net.WriteUInt(S.PreviewFormat, 8)
			S.WritePreview(item.preview_model)
			S.WritePreview(item.preview_image)
		end
		net.SendToServer()
	end

	local function editorAction(parent, text, callback, kind)
		local button = controls.Button(parent, text, callback, kind)
		button.Paint = function(p, w, h)
			local enabled = p:IsEnabled()
			local hovered = enabled and p:IsHovered()
			local target = hovered and .64 or 0
			if enabled and kind then target = hovered and .88 or 1 end
			p.ShopEmphasis = enabled and controls.Approach(p.ShopEmphasis or 0, target, 24) or 0
			local danger = kind == "danger"
			G.Row(0, 0, w, h, p.ShopEmphasis, danger)
			local ink = enabled and (danger and G.Danger or p.ShopEmphasis > .5 and G.Ink or G.Text) or G.Muted
			draw.SimpleText(p:GetText(), controls.GraphiteFont(21, 700), w / 2, h / 2, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return true
		end
		return button
	end

	local function edit(state, index)
		if IsValid(editor) then editor:Close() end
		local item = state.items[index]
		local title = item and "Modifier l’article" or "Ajouter un article"
		editor = G.Frame("", 620, 740, {icon = "edit"})
		local paintFrame = editor.Paint
		editor.Paint = function(p, w, h)
			paintFrame(p, w, h)
			draw.SimpleText(title, controls.GraphiteFont(30), scale(65), scale(42), G.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		local panel, stale, remove = editor
		local scroll = controls.Scroll(editor)
		scroll:Dock(FILL)
		local form = scroll:GetCanvas()
		local function field(label, default)
			controls.Label(form, label)
			local entry = controls.Entry(form)
			entry:SetText(default or "")
			entry:Dock(TOP)
			entry:DockMargin(0, 0, 0, scale(12))
			return entry
		end
		local kind = controls.Choice(form)
		kind:AddChoice("Arme donnée à l'acheteur", false, not item or not item.entity)
		kind:AddChoice("Entité créée devant le magasin", true, item and item.entity)
		kind:Dock(TOP)
		kind:DockMargin(0, 0, 0, scale(12))
		local class = field("Classe de l'arme ou de l'entité", item and item.class)
		local name = field("Nom affiché", item and item.name)
		local price = field("Prix en PR (0 pour une remise gratuite)", item and tostring(item.price) or "0")
		price:SetNumeric(true)
		local model = field("Modèle installé (facultatif)", item and item.preview_model)
		local image = field("Image Imgur (lien direct ou identifiant)", item and item.preview_image)
		local status = controls.Label(form, "", "caption", "danger")
		local function writable()
			return IsValid(panel) and not UI.IsWindowClosing(panel) and not stale
				and IsValid(frame) and not UI.IsWindowClosing(frame) and frame.ShopState.canConfigure
				and frame.ShopState.token == state.token and frame.ShopState.revision == state.revision
		end
		local save = editorAction(form, "Enregistrer", function()
			if not writable() then return end
			local _, entity = kind:GetSelected()
			local values = {entity = entity == true, name = string.Trim(name:GetValue()),
				class = string.Trim(class:GetValue()), price = tonumber(price:GetValue())}
			local modelPath, imagePath = string.Trim(model:GetValue()), string.Trim(image:GetValue())
			values.preview_model = P.ModelPath(modelPath)
			values.preview_image = P.ImagePath(imagePath)
			if modelPath ~= "" and not values.preview_model or imagePath ~= "" and not values.preview_image then
				status:SetText("Vérifiez le chemin du modèle et le lien direct Imgur.")
				return
			end
			if not S.ValidItem(values) then
				status:SetText("Vérifiez la classe, le nom et le prix entier.")
				return
			end
			request(state, S.Save, index, values)
			panel:Close()
		end, "primary")
		save:Dock(TOP)
		panel.ShopRefresh = function(p, fresh)
			if not fresh.canConfigure or fresh.token ~= state.token then p:Close() return end
			if stale or fresh.revision == state.revision then return end
			local currentIndex = item and findItem(fresh.items, item) or 0
			if item and not sameItem(item, fresh.items[currentIndex]) then
				stale = true
				save:SetEnabled(false)
				if IsValid(remove) then remove:SetEnabled(false) end
				status:SetText("Cet article a changé. Rouvrez l’éditeur pour le modifier.")
				return
			end
			state, index = fresh, currentIndex
		end
		if not item then return end
		remove = editorAction(form, "Retirer du catalogue", function()
			if not writable() then return end
			controls.ConfirmOverlay(panel, "Retirer cet article ?", item.name, "Retirer", function()
				if not writable() then return end
				request(state, S.Remove, index)
				panel:Close()
			end, "danger")
		end, "danger")
		remove:Dock(TOP)
		remove:DockMargin(0, scale(8), 0, 0)
	end

	local function priceText(price)
		return price > 0 and string.Comma(price, " ") .. " PR" or S.Price(price)
	end

	local function categoryFor(item)
		return item.entity and "objects" or "equipment"
	end

	local function deliveryText(item)
		return item.entity and "Remis devant le magasin" or "Reçu en main"
	end

	local function modelFor(item)
		if item.resolvedModel and (not item.preview_model or item.resolvedModel:lower() == item.preview_model:lower()) then
			return item.resolvedModel
		end
		local now = RealTime()
		if now < (item.modelRetry or 0) then return item.resolvedModel end
		item.modelRetry = now + .75
		local model = P.MountedModel(item.preview_model) or P.MountedModel(item.model)
		if not model and item.class then
			model = P.ClassModel(item.class, item.entity)
		end
		item.resolvedModel = model
		return item.resolvedModel
	end

	local function categoryMatches(category, item)
		return category == "all" or category == categoryFor(item)
	end

	local function configurePreview(window, item)
		local model = item and modelFor(item) or nil
		local preview = window.ShopPreview
		if model and not IsValid(preview:GetEntity()) then preview.PPPreviewModel = nil end
		local switched = preview.PPPreviewModel ~= model
		window.ShopHasModel = P.SetModel(preview, model)
		if switched and window.ShopHasModel then
			preview.ViewYaw = 35
			preview:FrameModel(true)
		end
		window.ShopImage:SetSource(item and item.preview_image)
		window.ShopHolder:SetVisible(window.ShopHasModel and not window.ShopImage.PPMaterial)
		window.ShopNoPreview:SetVisible(item ~= nil and not window.ShopHasModel and not window.ShopImage.PPMaterial)
		window.ShopNoPreview.ShopCategory = item and categoryByKey[categoryFor(item)]
	end

	local function refreshPurchase(window)
		local item=window.ShopState.items[window.ShopSelected]
		window.ShopBuy:SetEnabled(window.ShopState.ready and item ~= nil and item.available and not window.ShopPending)
	end

	local function selectItem(window, index, preserveDetails)
		window.ShopSelected = index
		local item = window.ShopState.items[index]
		configurePreview(window, item)
		refreshPurchase(window)
		window.ShopAdminEdit:SetEnabled(item ~= nil)
		local details = window.ShopDetails
		if preserveDetails and window.ShopDetailedItem == item then return end
		local scroll = preserveDetails and details:GetVBar():GetScroll() or 0
		window.ShopDetailedItem = item
		details:Clear()
		window.ShopCard:SetVisible(item ~= nil)
		if not item then return end
		local content = details:GetCanvas()
		local category = UI.Label(content, categoryByKey[categoryFor(item)].label, "caption", "amber")
		category:SetFont(UI.Font(17, 650))
		local headline = UI.Label(content, item.name, "display", "text")
		local titleLayout, titleWidth = headline.PerformLayout
		headline.PerformLayout = function(p, w, h)
			if titleWidth ~= w then
				titleWidth = w
				p:SetFont(UI.Font(fit(item.name, 44, 20, 730, w), 730))
			end
			if titleLayout then titleLayout(p, w, h) end
		end
		local price = UI.Canvas(content)
		price:Dock(TOP)
		price:SetTall(scale(53))
		local label = priceText(item.price)
		local lastWidth, size
		price.Paint = function(_, w, h)
			UI.Divider(0, h - 1, w, 93)
			caption("Prix", 17, 650, 0, h / 2, G.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			if lastWidth ~= w then
				lastWidth = w
				size = fit(label, 29, 17, 700, w - scale(51))
			end
			caption(label, size, 700, w, h / 2, gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		price:DockMargin(0, 0, 0, scale(12))
		local delivery = UI.Label(content, deliveryText(item), "body", "secondary")
		delivery:SetFont(UI.Font(18, 560))
		local availability = UI.Label(content, item.available and "Disponible" or "Indisponible", "caption",
			item.available and "text" or "danger")
		availability:SetFont(UI.Font(17, 510))
		details:InvalidateLayout(true)
		details:GetVBar():SetScroll(scroll)
	end

	local function itemRow(window, index, item)
		local list = window.ShopList
		local row = UI.Button(list:GetCanvas(), "", function(p)
			if window.ShopSelected ~= p.ShopIndex then selectItem(window, p.ShopIndex) end
		end)
		row:Dock(TOP)
		row:DockMargin(0, 0, scale(5), scale(10))
		row.ShopItem, row.ShopIndex, row.ShopOffer = true, index, item
		row:SetTall(math.max(scale(78), math.floor(window:GetTall() * .115)))
		row:SetTooltip(item.name)
		local price = priceText(item.price)
		local category = categoryByKey[categoryFor(item)]
		local icon
		row.PerformLayout = function(p, w, h)
			if IsValid(icon) then
				local size = math.floor(h * .72)
				icon:SetPos((w - size) / 2, 0)
				icon:SetSize(size, size)
			end
		end
		local lastWidth, fontSize, title
		row.Paint = function(p, w, h)
			if not IsValid(icon) and (p.ShopIconRetry or 0) <= RealTime() then
				local y, scroll = p:GetY(), list:GetVBar():GetScroll()
				if y + h <= scroll or y >= scroll + list:GetTall() then return true end
				p.ShopIconRetry = RealTime() + .75
				local model = modelFor(item)
				if model then
					icon = UI.ModelIcon(p, model, 0, scale(66))
					icon:SetMouseInputEnabled(false)
					icon:SetKeyboardInputEnabled(false)
				end
				p:PerformLayout(w, h)
			end
			local selected = window.ShopSelected == p.ShopIndex
			p.ShopFocus = UI.Approach(p.ShopFocus or 0, selected and .82 or p:IsHovered() and .28 or 0, 24)
			G.Row(0, 0, w, h, p.ShopFocus)
			local bright = p.ShopFocus > .5
			local tone = bright and G.Ink or item.available and G.Text or G.Muted
			if not IsValid(icon) then
				local size = h * .72 * .61
				paintIcon(category.art, category.icon, (w - size) / 2, (h * .72 - size) / 2, size, tone)
			end
			local inset = scale(13)
			if lastWidth ~= w then
				lastWidth = w
				surface.SetFont(UI.Font(15,570))
				local available = math.max(1, w - surface.GetTextSize(price) - inset * 3)
				fontSize = fit(item.name, 19, 13, 650, available)
				local theme=UI.HUDTheme
				if theme and theme.FitText then
					title=theme.FitText(item.name,UI.Font(fontSize,650),available)
				else
					local parts = UI.Wrap(item.name, fontSize, math.max(1, available - scale(9)))
					title = #parts > 1 and parts[1] .. "…" or item.name
				end
			end
			caption(title, fontSize, 650, inset, h - scale(8), tone, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			caption(price, 15, 570, w - inset, h - scale(8), bright and G.Ink or gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
			return true
		end
		return row
	end

	local function rowKey(item)
		return (item.entity and "1" or "0") .. "\0" .. (item.class or "") .. "\0" .. item.name
	end

	local function listItems(window, keep, restoredScroll)
		local list = window.ShopList
		local bar = list:GetVBar()
		local scroll = restoredScroll or (keep and bar:GetScroll() or 0)
		local previous, discarded, rows = {}, {}, {}
		for _, row in ipairs(window.ShopRows or {}) do
			if IsValid(row) then
				discarded[row] = true
				previous[rowKey(row.ShopOffer)] = row
			end
		end
		local first, selected
		for index, item in ipairs(window.ShopState.items) do
			if categoryMatches(window.ShopCategory, item) then
				local key = rowKey(item)
				local row = previous[key]
				previous[key] = nil
				local offer = IsValid(row) and row.ShopOffer
				if sameItem(item, offer) and item.available == offer.available and item.model == offer.model then
					discarded[row] = nil
					row.ShopIndex = index
				else
					row = itemRow(window, index, item)
				end
				rows[#rows + 1] = row
				row:SetZPos(#rows)
				first = first or index
				if keep == index then selected = index end
			end
		end
		for row in pairs(discarded) do row:Remove() end
		window.ShopRows = rows
		if IsValid(window.ShopEmpty) then window.ShopEmpty:Remove() end
		if not first and window.ShopState.ready then
			window.ShopEmpty = UI.Empty(list:GetCanvas(), "Aucun article disponible dans le catalogue.")
		end
		if keep == false then selectItem(window, nil)
		else selectItem(window, selected or first, selected ~= nil) end
		list:InvalidateLayout(true)
		bar:SetScroll(scroll)
		G.StylePanel(window)
	end

	local function setCategories(window)
		local counts = {}
		for _, item in ipairs(window.ShopState.items) do counts[categoryFor(item)] = true end
		counts.all = counts.equipment and counts.objects
		local mask = (counts.equipment and 1 or 0) + (counts.objects and 2 or 0)
		if window.ShopCategoryMask == mask then return end
		window.ShopCategoryMask = mask
		window.ShopRail:Clear()
		window.ShopCategoryCount = 0
		if not counts[window.ShopCategory] then
			window.ShopCategory = counts.all and "all" or counts.equipment and "equipment" or counts.objects and "objects" or "all"
		end
		for _, category in ipairs(categories) do
			if counts[category.key] then
				window.ShopCategoryCount = window.ShopCategoryCount + 1
				local button = UI.Button(window.ShopRail, "", function()
					if window.ShopCategory == category.key then return end
					window.ShopCategory = category.key
					listItems(window, false)
				end)
				button:Dock(TOP)
				button:DockMargin(0, 0, 0, scale(10))
				button.ShopCategory = true
				button:SetTall(math.max(scale(42), math.floor(window:GetTall() * .065)))
				local lastWidth, fontSize
				button.Paint = function(p, w, h)
					local active = window.ShopCategory == category.key
					p.ShopFocus = UI.Approach(p.ShopFocus or 0, active and 1 or p:IsHovered() and .28 or 0, 24)
					G.Row(0, 0, w, h, p.ShopFocus)
					local bright = p.ShopFocus > .5
					local color = bright and G.Ink or G.Text
					local side = math.min(scale(32), h * .45)
					local x = scale(29) + side
					paintIcon(category.art, category.icon, scale(15), (h - side) / 2, side, bright and UI.Themes.glyphs.selected or UI.Themes.glyphs.category)
					if lastWidth ~= w then
						lastWidth = w
						fontSize = fit(category.label, 22, 14, 590, w - x - scale(22))
					end
					caption(category.label, fontSize, 590, x, h / 2, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					if active then caption("›", 28, 550, w - scale(12), h / 2, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
					return true
				end
			end
		end
	end

	local function place(panel, x, y, w, h)
		panel:SetPos(x, y)
		panel:SetSize(math.max(1, w), math.max(1, h))
	end

	local function shopLayout(p, w, h)
		local header, footer, backX, backY, backW, backH = G.MenuLayout(w, h)
		local span = math.min(w, h * 2)
		local inset = math.floor((w - span) * .5 + span * .033)
		local right = math.floor(w - (w - span) * .5 - span * .025)
		local railWidth = math.floor(span * .205)
		local categoryHeight = math.max(scale(42), math.floor(h * .065))
		local detailWidth = math.floor(span * (w / h < 1.53 and .327 or .264))
		local railTop = math.max(header + scale(66), math.floor(h * .17))
		local railHeight = p.ShopCategoryCount * (categoryHeight + scale(10))
		local listTop = railTop + railHeight + scale(37)
		local detailX = right - detailWidth
		local previewX = inset + railWidth + scale(19)
		local previewWidth = detailX - previewX - scale(18)
		local previewTop = header + scale(20)
		local actionHeight = math.max(scale(48), math.floor(h * .065))
		local yAction = math.min(math.floor(h * .78), footer - actionHeight - scale(12))
		local detailY = math.max(header + scale(20), math.floor(h * .126))
		p.ShopLayout = {inset = inset, right = right, header = header, footer = footer, railTop = railTop,
			listTop = listTop}
		place(p.ShopRail, inset, railTop, railWidth, railHeight)
		for _, button in ipairs(p.ShopRail:GetChildren()) do
			if button.ShopCategory then button:SetTall(categoryHeight) end
		end
		place(p.ShopList, inset, listTop, railWidth, footer - listTop - scale(16))
		local rowHeight = math.max(scale(78), math.floor(h * .115))
		for _, row in ipairs(p.ShopList:GetCanvas():GetChildren()) do
			if row.ShopItem then row:SetTall(rowHeight) end
		end
		place(p.ShopHolder, previewX, previewTop, previewWidth, footer - previewTop - scale(19))
		place(p.ShopImage, previewX, previewTop, previewWidth, footer - previewTop - scale(19))
		place(p.ShopNoPreview, previewX, (footer + previewTop) / 2 - scale(43), previewWidth, scale(86))
		place(p.ShopCard, detailX, detailY, detailWidth, yAction - detailY - scale(14))
		place(p.ShopBuy, detailX, yAction, detailWidth, actionHeight)
		place(p.ShopBack, backX, backY, backW, backH)
		local half = (detailWidth - scale(8)) / 2
		local adminY = yAction + actionHeight + scale(8)
		place(p.ShopAdminAdd, detailX, adminY, half, scale(40))
		place(p.ShopAdminEdit, detailX + half + scale(8), adminY, half, scale(40))
		place(p.ShopStatus, backX + backW + scale(17), footer, right - backX - backW - scale(17), h - footer)
	end

	local function createWindow(state)
		local window = G.Frame("Magasin", nil, nil, {fullscreen = true})
		window.PPCloseButton:Remove()
		window:DockPadding(0, 0, 0, 0)
		G.WatchWorldMenu(window)
		window.ShopState = state
		window.ShopCategoryCount = 0
		window.ShopCategory = "all"
		window.ShopRail = UI.Canvas(window)
		window.ShopList = UI.Scroll(window)
		window.ShopCard = UI.Canvas(window)
		window.ShopCard:DockPadding(scale(16), scale(18), scale(16), scale(12))
		window.ShopCard.Paint = function(_, w, h) G.Row(0, 0, w, h, 0) end
		window.ShopDetails = UI.Scroll(window.ShopCard)
		window.ShopDetails:Dock(FILL)
		window.ShopStatus = UI.Label(window, "", "caption", "secondary")
		window.ShopStatus:Dock(NODOCK)
		window.ShopStatus:SetAutoStretchVertical(false)
		window.ShopStatus:SetContentAlignment(5)
		window.ShopNoPreview = UI.Canvas(window)
		window.ShopNoPreview.Paint = function(p, w, h)
			local side = scale(46)
			local category = p.ShopCategory
			if category then paintIcon(category.art, category.icon, (w - side) / 2, 0, side, G.Muted) end
			UI.Text("Aperçu indisponible", "body", w / 2, h - scale(13), G.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		window.ShopPreview, window.ShopHolder = P.ModelPanel(UI, window, {yaw = 35, fitPadding = 1.42})
		window.ShopImage = P.ImagePanel(UI, window, function(ready)
			window.ShopHolder:SetVisible(window.ShopHasModel and not ready)
			window.ShopNoPreview:SetVisible(window.ShopSelected ~= nil and not window.ShopHasModel and not ready)
		end)
		local preview = window.ShopPreview
		local layoutEntity = preview.LayoutEntity
		preview.LayoutEntity = function(p, entity)
			if not p.PP_DragMode then p.ViewYaw = (p.ViewYaw + math.min(RealFrameTime(), .1) * 20) % 360 end
			layoutEntity(p, entity)
		end
		window.ShopBuy = UI.Button(window, "", function()
			local current, index = window.ShopState, window.ShopSelected
			local item = current.items[index]
			if UI.IsWindowClosing(window) or window.ShopPending or not current.ready or not item or not item.available then return end
			UI.ChoosePayment(item.price, function(bonusOnly)
				if not IsValid(window) or UI.IsWindowClosing(window) or window.ShopPending
					or current ~= window.ShopState or index ~= window.ShopSelected or current.items[index] ~= item then return end
				window.ShopPending = RealTime() + 20
				refreshPurchase(window)
				window.ShopStatus:SetText("Achat en cours…")
				request(current, S.Buy, index, nil, bonusOnly)
			end)
		end)
		window.ShopBuy.Paint = function(p, w, h)
			local enabled = p:IsEnabled()
			local target = enabled and (p:IsHovered() and 1 or .82) or 0
			p.ShopFocus = UI.Approach(p.ShopFocus or 0, target, 24)
			G.Row(0, 0, w, h, p.ShopFocus)
			local ink = p.ShopFocus > .5 and G.Ink or enabled and G.Text or G.Muted
			local side, gap = math.min(scale(32), h * .45), scale(13)
			surface.SetFont(UI.Font(22, 650))
			local x = (w - surface.GetTextSize("Acheter") - side - gap) / 2
			paintIcon(4, "payment", x, (h - side) / 2, side, UI.Themes.glyphs.actionIcon)
			caption("Acheter", 22, 650, x + side + gap, h / 2, ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			return true
		end
		window.ShopBack = UI.Button(window, "Retour", function() window:Close() end)
		G.MenuBack(window.ShopBack)
		window.ShopAdminAdd = editorAction(window, "Ajouter", function()
			if window.ShopState.canConfigure then edit(window.ShopState, 0) end
		end)
		window.ShopAdminEdit = editorAction(window, "Modifier", function()
			local current, index = window.ShopState, window.ShopSelected
			if current.canConfigure and current.items[index] then edit(current, index) end
		end)
		window.PerformLayout = shopLayout
		window.Paint = function(p, w, h)
			if not p.ShopLayout then shopLayout(p, w, h) end
			local l = p.ShopLayout
			G.Backdrop(w, h, .65)
			G.MenuHeader(w, l.header, "MAGASIN", l.inset, p.ShopBalance)
			caption("Magasin", 44, 730, l.inset, l.header + scale(17), G.Text)
			if p.ShopCategoryCount > 0 then
				caption("Sélection", 17, 650, l.inset, l.listTop - scale(25), G.Amber)
			end
			G.MenuFooter(w, h, l.footer)
		end
		local think = window.Think
		window.Think = function(p)
			if think then think(p) end
			if UI.IsWindowClosing(p) then return end
			local now = RealTime()
			if p.ShopPending and now >= p.ShopPending then
				p.ShopPending = nil
				p.ShopStatus:SetText("Réponse du magasin en attente. Vérifiez vos PR avant de réessayer.")
				refreshPurchase(p)
			end
			if now < (p.ShopBalanceAt or 0) then return end
			p.ShopBalanceAt = now + .25
			local balance = PP.HUD and PP.HUD.GetRequisitionPoints and PP.HUD.GetRequisitionPoints()
			p.ShopBalance = balance ~= nil and string.Comma(balance, " ") .. " PR" or nil
			local item = p.ShopState.items[p.ShopSelected]
			if item and not p.ShopPreview.PP_DragMode and (not p.ShopHasModel or item.preview_model)
				and now >= (p.ShopPreviewRetry or 0) then
				p.ShopPreviewRetry = now + .75
				configurePreview(p, item)
			end
		end
		local function remember(p)
			if IsValid(p.ShopList) then
				lastView = {token = p.ShopToken, category = p.ShopCategory, scroll = p.ShopList:GetVBar():GetScroll(),
					item = p.ShopState.items[p.ShopSelected]}
			end
		end
		local canClose = window.PPCanClose
		window.PPCanClose = function(p)
			if canClose and canClose(p) == false then return false end
			remember(p)
			return true
		end
		local remove = window.OnRemove
		window.OnRemove = function(p)
			if frame == p then
				remember(p)
				frame = nil
				if IsValid(editor) then editor:Close() end
			end
			if remove then remove(p) end
		end
		return window
	end

	local function render(state, open)
		local existing = IsValid(frame) and not UI.IsWindowClosing(frame)
		if not open and (not existing or frame.ShopToken ~= state.token) then return end
		if not existing then
			if IsValid(frame) then frame:Remove() end
			frame = createWindow(state)
		end
		local previous = frame.ShopState
		local sameSession = existing and previous.token == state.token
		if sameSession and state.revision < previous.revision then return end
		if sameSession and not state.ready and #previous.items > 0 then state.items = previous.items end
		local sameOffer = sameSession and previous.revision == state.revision and #previous.items == #state.items
		if sameOffer then
			for index, item in ipairs(state.items) do
				local old = previous.items[index]
				if not sameItem(item, old) or item.available ~= old.available or item.model ~= old.model then
					sameOffer = false
					break
				end
			end
		end
		if IsValid(editor) and not UI.IsWindowClosing(editor) then editor:ShopRefresh(state) end
		local keep, scroll
		if sameSession then
			scroll = frame.ShopList:GetVBar():GetScroll()
			keep = sameOffer and frame.ShopSelected or findItem(state.items, previous.items[frame.ShopSelected])
			if not keep and frame.ShopSelected and state.revision ~= previous.revision then keep = false end
		elseif lastView and lastView.token == state.token then
			frame.ShopCategory = lastView.category
			keep, scroll = findItem(state.items, lastView.item), lastView.scroll
		else
			frame.ShopCategory = "all"
			frame.ShopCategoryMask = nil
		end
		if sameOffer then state.items = previous.items end
		frame.ShopToken, frame.ShopState = state.token, state
		if not sameSession then frame.ShopPending = nil end
		if not state.ready then frame.ShopStatus:SetText("Le magasin est momentanément indisponible.")
		elseif not sameSession or not previous.ready then frame.ShopStatus:SetText("") end
		frame.ShopAdminAdd:SetVisible(state.canConfigure)
		frame.ShopAdminEdit:SetVisible(state.canConfigure)
		if sameOffer and previous.ready == state.ready then return end
		setCategories(frame)
		frame:InvalidateLayout(true)
		listItems(frame, keep, scroll)
	end

	local function readPreviews(state, bits)
		local count = #state.items
		if count == 0 or bits < (1 + count) * 8 then return end
		local format = net.ReadUInt(8)
		if format ~= 1 and format ~= S.PreviewFormat then return end
		bits = bits - 8
		local fields = {}
		for index = 1, count do
			local model, image, override
			model, bits = S.ReadPreview(bits, P.MaxModelPath)
			if not model then return end
			if format == S.PreviewFormat then
				image, bits = S.ReadPreview(bits, P.MaxImagePath)
				if not image then return end
				override, bits = S.ReadPreview(bits, P.MaxModelPath)
				if not override then return end
			end
			fields[index] = {model = P.ModelPath(model), preview_image = P.ImagePath(image), preview_model = P.ModelPath(override)}
		end
		if bits ~= 0 then return end
		for index, item in ipairs(state.items) do
			for key, value in pairs(fields[index]) do item[key] = value end
		end
	end

	net.Receive(S.NetState, function(bits)
		local open = net.ReadBool()
		local state = {token = net.ReadUInt(32), revision = net.ReadUInt(32), ready = net.ReadBool(),
			canConfigure = net.ReadBool(), items = {}}
		local count = net.ReadUInt(6)
		if count > S.MaxItems then return end
		local consumed = stateHeaderBits
		for index = 1, count do
			local item = {name = net.ReadString(), entity = net.ReadBool(), price = net.ReadUInt(31),
				available = net.ReadBool()}
			consumed = consumed + (#item.name + 1) * 8 + itemFixedBits
			if state.canConfigure then
				item.class = net.ReadString()
				consumed = consumed + (#item.class + 1) * 8
			end
			state.items[index] = item
		end
		readPreviews(state, (bits or consumed) - consumed)
		render(state, open)
	end)

	net.Receive(S.NetNotice, function()
		local token, text = net.ReadUInt(32), net.ReadString()
		if IsValid(frame) and not UI.IsWindowClosing(frame) and frame.ShopToken == token and IsValid(frame.ShopStatus) then
			frame.ShopPending = nil
			refreshPurchase(frame)
			frame.ShopStatus:SetText(text)
		else
			chat.AddText(UI.Color("text"), text)
		end
	end)
end

