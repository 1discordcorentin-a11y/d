-- oink.industries
-- lua source: lua/autorun/client/gmodrp_staff_badge.lua
local Badge = {}
GmodRPStaffBadge = Badge

local cardWidth, cardHeight = 1536, 1024
local photoX, photoY, photoW, photoH = 251, 392, 261, 346
local photoBackground = Color(84, 81, 81)
local targetW, targetH = 256, 512
local viewHeight = math.Round(targetW * photoH / photoW)
local ink = Color(10, 25, 45)
local fonts = {}
local layouts = {}
local layoutCount = 0
local portraitSlots = {}
local popupPortrait = {index = 1}
local revision = 0
local lastRenderFrame
local activeCard
local cardMaterial

local function appearance(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return end
	local model = ply:GetModel()
	if not model or model == '' then return end

	local state = {
		model = model,
		scale = ply:GetModelScale(),
		skin = ply:GetSkin(),
		color = ply:GetColor(),
		playerColor = ply:GetPlayerColor(),
		material = ply:GetMaterial(),
		bodygroups = {},
		submaterials = {},
		apparel = ply.GetApparel and table.Copy(ply:GetApparel()) or {}
	}
	local accessories = vg and vg.accessories
	state.accessories = accessories and accessories.getSlots and table.Copy(accessories.getSlots(ply)) or {}
	local color = state.color
	local key = {model, state.scale, state.skin, color.r, color.g, color.b, tostring(state.playerColor), state.material,
		tostring(accessories and accessories.ready)}

	for i = 0, ply:GetNumBodyGroups() - 1 do
		local value = ply:GetBodygroup(i)
		state.bodygroups[i] = value
		key[#key + 1] = 'b' .. i .. '=' .. value
	end
	for i = 0, #ply:GetMaterials() - 1 do
		local value = ply:GetSubMaterial(i)
		if value and value ~= '' then
			state.submaterials[i] = value
			key[#key + 1] = 'm' .. i .. '=' .. value
		end
	end
	for slot, uid in SortedPairs(state.apparel) do
		key[#key + 1] = 'a' .. slot .. '=' .. uid
	end
	for category, slot in SortedPairs(state.accessories) do
		key[#key + 1] = 'c' .. category .. '=' .. slot.id .. ':' .. tostring(slot.pos)
	end
	state.key = table.concat(key, '|')
	return state
end

local function drawCosmetics(preview, state)
	local hats = rp and rp.hats
	if hats then
		for _, uid in pairs(state.apparel) do
			local hat = hats.List[uid]
			local visible = hat ~= nil
			if visible then
				for category in pairs(hats.VGCategories(hat)) do
					if state.accessories[category] then
						visible = false
						break
					end
				end
			end
			if visible then hats.Render(preview, hat) end
		end
	end

	local accessories = vg and vg.accessories
	if accessories and accessories.drawPreview then accessories.drawPreview(preview, nil, nil, state.accessories) end
end

local function hasHeadwear(state)
	if state.accessories.hats or state.accessories.masks then return true end
	local hats = rp and rp.hats
	if not hats then return false end
	for _, uid in pairs(state.apparel) do
		local hat = hats.List[uid]
		if hat then
			local category = hats.WardrobeCategory(hat)
			if category == 'hats' or category == 'masks' then return true end
		end
	end
	return false
end

local function renderPortrait(slot, state)
	local preview = ClientsideModel(state.model, RENDERGROUP_OTHER)
	if not IsValid(preview) then return false end

	preview:SetNoDraw(true)
	preview:SetIK(false)
	preview:SetPos(vector_origin)
	preview:SetAngles(angle_zero)
	preview:SetModelScale(state.scale, 0)
	preview:SetSkin(state.skin)
	preview:SetMaterial(state.material)
	preview.GetPlayerColor = function() return state.playerColor end
	for index, value in pairs(state.bodygroups) do preview:SetBodygroup(index, value) end
	for index, value in pairs(state.submaterials) do preview:SetSubMaterial(index, value) end

	local sequence = preview:LookupSequence('idle_all_01')
	if sequence < 0 then sequence = preview:SelectWeightedSequence(ACT_HL2MP_IDLE) end
	preview:ResetSequence(math.max(sequence, 0))
	preview:SetCycle(0)
	preview:SetPlaybackRate(0)
	preview:InvalidateBoneCache()
	preview:SetupBones()

	local mins, maxs = preview:GetModelBounds()
	local height = math.max(24, maxs.z - mins.z) * state.scale
	local bone = preview:LookupBone('ValveBiped.Bip01_Head1')
	local matrix = bone and preview:GetBoneMatrix(bone)
	local head = matrix and matrix:GetTranslation()
	if not head or head.z < mins.z * state.scale + height * 0.4 then
		head = Vector(0, 0, mins.z * state.scale + height * 0.86)
	end
	local eyes = preview:LookupAttachment('eyes')
	local eye = eyes and eyes > 0 and preview:GetAttachment(eyes)
	local focus = Vector(head.x, head.y, head.z)
	if eye and math.abs(eye.Pos.z - head.z) < height * 0.2 then
		focus.z = math.max(head.z, eye.Pos.z - height * 0.025)
	end
	local distance = height * 0.37
	if hasHeadwear(state) then
		focus.z = focus.z + height * 0.032
		distance = distance * 1.22
	end
	local camera = focus + Vector(distance, -distance * 0.20, height * 0.02)
	preview:SetEyeTarget(camera)

	if not slot.target then
		local id = 'GmodRP_StaffBadge_Portrait_' .. slot.index
		slot.target = GetRenderTargetEx(id, targetW, targetH, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
			bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_BGRA8888)
		slot.material = CreateMaterial(id .. '_Opaque', 'UnlitGeneric', {
			['$basetexture'] = slot.target:GetName(),
			['$vertexcolor'] = 1
		})
	end

	local r, g, b = render.GetColorModulation()
	local blend = render.GetBlend()
	render.PushRenderTarget(slot.target)
	render.Clear(photoBackground.r, photoBackground.g, photoBackground.b, 255, true, true)
	render.SetWriteDepthToDestAlpha(false)
	cam.Start3D(camera, (focus - camera):Angle(), 26, 0, 0, targetW, viewHeight, 2, 1024)
	render.SuppressEngineLighting(true)
	render.SetLightingOrigin(head)
	render.ResetModelLighting(0.55, 0.53, 0.51)
	render.SetModelLighting(BOX_FRONT, 1.10, 1.06, 1.00)
	render.SetModelLighting(BOX_TOP, 0.96, 0.93, 0.88)
	render.SetModelLighting(BOX_LEFT, 0.72, 0.69, 0.67)
	render.SetModelLighting(BOX_RIGHT, 0.83, 0.85, 0.89)
	render.SetColorModulation(state.color.r / 255, state.color.g / 255, state.color.b / 255)
	render.SetBlend(1)
	local ok, err = pcall(function()
		preview:DrawModel()
		render.SetColorModulation(1, 1, 1)
		drawCosmetics(preview, state)
	end)
	render.SetColorModulation(r, g, b)
	render.SetBlend(blend)
	render.SuppressEngineLighting(false)
	cam.End3D()
	render.SetWriteDepthToDestAlpha(true)
	render.PopRenderTarget()

	local accessories = vg and vg.accessories
	if accessories and accessories.clearPreview then accessories.clearPreview(preview) end
	local hats = rp and rp.hats
	if hats then
		for _, item in pairs(hats.stored[preview] or {}) do
			if IsValid(item) then item:Remove() end
		end
		hats.stored[preview] = nil
	end
	preview:Remove()

	if not ok then ErrorNoHalt('[GmodRP] Ошибка портрета удостоверения: ' .. tostring(err) .. '\n') end
	return ok
end

local function renderQueuedPortrait()
	local frame = FrameNumber()
	if lastRenderFrame == frame then return end
	local slot = popupPortrait.pending and popupPortrait
	if not slot then
		for _, candidate in ipairs(portraitSlots) do
			if candidate.pending then
				slot = candidate
				break
			end
		end
	end
	if not slot then return end

	local state = slot.pending
	slot.pending = nil
	lastRenderFrame = frame
	if renderPortrait(slot, state) then
		revision = revision + 1
		slot.revision = revision
	else
		slot.revision = nil
	end
end

hook.Add('PreDrawEffects', 'GmodRP.StaffBadge.Portrait', renderQueuedPortrait)
hook.Add('PostRender', 'GmodRP.StaffBadge.Portrait', renderQueuedPortrait)

local function acquirePortrait(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return end
	local now = RealTime()
	local slot, oldest
	for _, candidate in ipairs(portraitSlots) do
		if candidate.player == ply then
			slot = candidate
			break
		end
		if not oldest or candidate.used < oldest.used then oldest = candidate end
	end
	if not slot then
		if #portraitSlots < 5 then
			slot = {index = #portraitSlots + 2}
			portraitSlots[#portraitSlots + 1] = slot
		else
			slot = oldest
		end
		slot.player, slot.key, slot.revision, slot.pending, slot.nextCheck = ply, nil, nil, nil, 0
	end

	slot.used = now
	if now >= slot.nextCheck then
		slot.nextCheck = now + 0.75
		local state = appearance(ply)
		if state and state.key ~= slot.key then
			slot.key = state.key
			slot.pending = state
		end
	end
	return slot
end

function Badge.RequestPortrait(ply)
	local slot = acquirePortrait(ply)
	return slot and slot.revision or 0
end

local function badgeFont(size)
	size = math.max(8, math.Round(size))
	if not fonts[size] then
		local font = 'GmodRP.StaffBadge.Serif.' .. size
		surface.CreateFont(font, {font = 'Times New Roman', size = size, weight = 700, extended = true})
		fonts[size] = font
	end
	return fonts[size]
end

local function cutToWidth(value, width, suffix)
	local last = ''
	for index in utf8.codes(value) do
		if index > 1 then
			local prefix = value:sub(1, index - 1)
			if surface.GetTextSize(prefix .. suffix) > width then return last end
			last = prefix
		end
	end
	if surface.GetTextSize(value .. suffix) <= width then return value end
	return last
end

local function layoutName(name, scale)
	local width = math.Round(578 * scale)
	local upperSize = math.max(8, math.Round(38 * scale))
	local lowerSize = math.max(8, math.Round(29 * scale))
	for size = upperSize, lowerSize, -1 do
		local font = badgeFont(size)
		surface.SetFont(font)
		if surface.GetTextSize(name) <= width then return {font = font, name = name} end
	end

	local font = badgeFont(22 * scale)
	surface.SetFont(font)
	if surface.GetTextSize(name) <= width then return {font = font, name = name} end
	local first, second, best
	for space in name:gmatch('() ') do
		local left, right = name:sub(1, space - 1), name:sub(space + 1)
		local leftWidth, rightWidth = surface.GetTextSize(left), surface.GetTextSize(right)
		local widest = math.max(leftWidth, rightWidth)
		if widest <= width and (not best or widest < best) then
			first, second, best = left, right, widest
		end
	end
	if not first then
		first = cutToWidth(name, width, '')
		second = string.Trim(name:sub(#first + 1))
		if surface.GetTextSize(second) > width then
			second = cutToWidth(second, width, '…') .. '…'
		end
	end
	return {font = font, name = first, second = second}
end

local function drawName(name, x, y, sx, sy)
	if not name or name == '' then return end
	local key = tostring(sx) .. '|' .. name
	local layout = layouts[key]
	if not layout then
		if layoutCount >= 32 then
			layouts, layoutCount = {}, 0
		end
		local value = string.Trim((utf8.force(name):gsub('%c', ' '):gsub('%s+', ' ')))
		layout = layoutName(value, sx)
		layouts[key] = layout
		layoutCount = layoutCount + 1
	end

	local centerX, centerY = x + 381 * sx, y + 832 * sy
	if layout.second then
		draw.SimpleText(layout.name, layout.font, centerX, centerY - 12 * sy, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(layout.second, layout.font, centerX, centerY + 12 * sy, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		draw.SimpleText(layout.name, layout.font, centerX, centerY, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function drawFields(slot, name, x, y, w, h)
	local sx, sy = w / cardWidth, h / cardHeight
	local left, top = x + photoX * sx, y + photoY * sy
	if slot and slot.revision then
		surface.SetDrawColor(color_white)
		surface.SetMaterial(slot.material)
		surface.DrawTexturedRectUV(left, top, photoW * sx, photoH * sy, 0, 0, 1, viewHeight / targetH)
	else
		surface.SetDrawColor(photoBackground)
		surface.DrawRect(left, top, photoW * sx, photoH * sy)
	end
	drawName(name, x, y, sx, sy)
	return slot and slot.revision or 0
end

local function drawCard(slot, name, x, y, w, h)
	cardMaterial = cardMaterial or Material('gmodrp_identification/card.png', 'smooth')
	if not cardMaterial:IsError() then
		surface.SetDrawColor(color_white)
		surface.SetMaterial(cardMaterial)
		surface.DrawTexturedRect(x, y, w, h)
	end
	return drawFields(slot, name, x, y, w, h)
end

function Badge.DrawFields(ply, name, x, y, w, h)
	return drawFields(acquirePortrait(ply), name, x, y, w, h)
end

function Badge.DrawCard(ply, name, x, y, w, h)
	return drawCard(acquirePortrait(ply), name, x, y, w, h)
end

local function showCard(name, owner)
	if IsValid(activeCard) then activeCard:Remove() end
	popupPortrait.revision = nil
	popupPortrait.pending = appearance(owner)

	local overlay = vgui.Create('EditablePanel')
	activeCard = overlay
	local card = vgui.Create('Panel', overlay)
	card:SetMouseInputEnabled(false)
	function card:Paint(w, h)
		drawCard(popupPortrait, name, 0, 0, w, h)
	end

	local close = ui.Create('ui_button', overlay)
	close:SetText('Закрыть')
	close:SetFont('ui.12')
	close.DoClick = function() overlay:Remove() end

	function overlay:OnKeyCodePressed(key)
		if key == KEY_ESCAPE then
			gui.HideGameUI()
			self:Remove()
		end
	end
	function close:OnKeyCodePressed(key)
		if key == KEY_ENTER or key == KEY_SPACE then
			self:DoClick()
		else
			overlay:OnKeyCodePressed(key)
		end
	end
	function overlay:Paint(w, h)
		surface.SetDrawColor(5, 5, 5, 186)
		surface.DrawRect(0, 0, w, h)
	end

	function overlay:LayoutCard()
		local sw, sh = ScrW(), ScrH()
		local scale = math.min(sw * 0.92 / cardWidth, sh * 0.82 / cardHeight, 1) * 0.5
		local width, height = math.Round(cardWidth * scale), math.Round(cardHeight * scale)
		local buttonWidth, buttonHeight = 56, 19
		local gap = math.Round(16 * scale)
		local top = math.Round((sh - height - buttonHeight - gap) / 2)
		self:SetSize(sw, sh)
		card:SetSize(width, height)
		card:SetPos(math.Round((sw - width) / 2), top)
		close:SetSize(buttonWidth, buttonHeight)
		close:SetPos(math.Round((sw - buttonWidth) / 2), top + height + gap)
	end

	overlay:LayoutCard()
	overlay:MakePopup()
	close:RequestFocus()
end

hook.Add('OnScreenSizeChanged', 'GmodRP.StaffBadge.Layout', function()
	if IsValid(activeCard) then activeCard:LayoutCard() end
end)

net.Receive('GmodRP.StaffBadge.Show', function()
	local name = net.ReadString()
	local owner = net.ReadEntity()
	showCard(name, owner)
end)

