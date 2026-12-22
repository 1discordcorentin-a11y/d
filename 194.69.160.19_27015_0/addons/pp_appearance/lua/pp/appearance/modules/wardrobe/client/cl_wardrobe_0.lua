-- oink.industries
-- lua source: addons/pp_appearance/lua/pp/appearance/modules/wardrobe/client/cl_wardrobe.lua
PPChar = PPChar or {}
PPChar.Wardrobe = PPChar.Wardrobe or {}

if not PP or not PP.UI or not PP.UI.Loaded then
	include("darkrp/gamemode/core/bootstrap.lua").RequirePhase("ui")
end

local UI = PP.UI.Modern or PP.UI
local S = UI.Scale
local G = UI.Graphite
local activeFrame, pendingResult, lastView

local gear = UI.Themes.gear
local PALETTE = {
	background = gear.background, edge = gear.line, accent = gear.amber, ink = gear.ink,
	text = gear.text, quiet = gear.secondary, highlight = gear.accent,
}
local LIGHT = {ambient = Color(143, 143, 139), key = Color(248, 231, 212), rim = Color(142, 131, 116)}
local CAMERAS = {
	portrait = {focus = 0.704, distance = 0.865, aspect = 0.72, yaw = -26},
	head = {focus = 0.91, distance = 0.60, aspect = 1.65, yaw = -30, bone = "head", lift = 0.024,
		mainYaw = -20, mainDrop = 0.12},
	headset = {focus = 0.91, distance = 0.52, aspect = 1.65, yaw = 53, bone = "head", mainDrop = 0.09},
	chest = {focus = 0.73, distance = 0.74, aspect = 1.65, yaw = -25, bone = "chest"},
	epaulettes = {focus = 0.83, distance = 0.57, aspect = 1.65, yaw = 0, bone = "neck"},
	ribbons = {focus = 0.78, distance = 0.52, aspect = 1.65, yaw = -16, bone = "upperChest"},
	collar = {focus = 0.85, distance = 0.46, aspect = 1.65, yaw = 0, bone = "neck"},
	pants = {focus = 0.29, distance = 1.95, mainDistance = 1.28, aspect = 1.65, yaw = -12},
	back = {focus = 0.67, distance = 0.83, aspect = 1.65, yaw = 147},
	waist = {focus = 0.51, distance = 0.83, aspect = 1.65, yaw = -33},
	hands = {focus = 0.43, distance = 0.64, aspect = 1.38, yaw = 48, bone = "hand", lift = 0.015},
	forearms = {focus = 0.53, distance = 0.69, aspect = 1.38, yaw = -42, bone = "forearm"},
	leftLeg = {focus = 0.36, distance = 0.72, aspect = 1.38, yaw = -57, bone = "leftLeg"},
	rightLeg = {focus = 0.36, distance = 0.72, aspect = 1.38, yaw = 57, bone = "rightLeg"},
	full = {focus = 0.51, distance = 1.57, aspect = 1.65, yaw = -30},
	dog = {focus = 0.56, distance = 1.36, aspect = 1.45, yaw = -37, horizontal = true},
	dogHead = {focus = 0.82, distance = 0.62, aspect = 1.5, yaw = -30, bone = "dogHead", horizontal = true},
	dogChest = {focus = 0.6, distance = 0.91, aspect = 1.45, yaw = -47, bone = "dogChest", horizontal = true},
	dogLegs = {focus = 0.29, distance = 0.85, aspect = 1.5, yaw = -49, bone = "dogLegs", horizontal = true},
}
local BONES = {
	head = {"ValveBiped.Bip01_Head1"},
	chest = {"ValveBiped.Bip01_Spine2"},
	upperChest = {"ValveBiped.Bip01_Spine4"},
	neck = {"ValveBiped.Bip01_Neck1"},
	hand = {"ValveBiped.Bip01_R_Hand"},
	forearm = {"ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_L_Hand"},
	leftLeg = {"ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_L_Calf"},
	rightLeg = {"ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_R_Calf"},
	dogHead = {"Bip01 Head"},
	dogChest = {"Bip01 Spine", "Bip01 Spine3"},
	dogLegs = {"Bip01 L Calf", "Bip01 L Thigh"},
}
local GROUP_CAMERAS = {
	helmet = "head", helmets = "head", hat = "head", hats = "head", cap = "head", headgear = "head",
	hair = "head", beard = "head", glasses = "head", goggles = "head", mask = "head", masks = "head",
	torso = "chest", chest = "chest", body = "chest", vest = "chest", jacket = "chest", tie = "chest",
	backpack = "back", gloves = "hands", hands = "hands", belt = "waist",
	beret = "head", headset = "headset", pants = "pants", epaulettes = "epaulettes", ribbons = "ribbons", collar = "collar",
}
local CATEGORIES = {
	["casque et chapeaux"] = {1, "Casques et chapeaux", "helmet", "head"},
	["lunettes et masques"] = {2, "Lunettes et masques", "mask", "head"},
	kevlar = {3, "Kevlar", "vest", "chest"},
	["accessoires kevlar"] = {4, "Accessoires de kevlar", "pouches", "chest"},
	["accessoires de kevlar"] = {4, "Accessoires de kevlar", "pouches", "chest"},
	["sacs à dos"] = {5, "Sacs à dos", "backpack", "back"},
	["sac à dos"] = {5, "Sacs à dos", "backpack", "back"},
	balaclava = {6, "Cagoules", "mask", "head"},
	["demi-balaclava"] = {6, "Cagoules", "mask", "head"},
	vestes = {7, "Vestes", "vest", "chest"},
	gants = {8, "Gants", "gloves", "hands"},
	ceinture = {9, "Ceintures", "belt", "waist"},
	["jambe gauche"] = {10, "Jambe gauche", "knee", "leftLeg"},
	["jambe droite"] = {11, "Jambe droite", "knee", "rightLeg"},
	["appareils avant-bras"] = {12, "Appareils d’avant-bras", "forearm", "forearms"},
	["visiere infiltration"] = {13, "Visière d’infiltration", "mask", "head"},
}
local CANINE_CATEGORIES = {
	collier = {1, "Colliers", "dog", "dogHead"},
	harnais = {2, "Harnais", "dog_harness", "dogChest"},
	casques = {3, "Casques", "helmet", "dogHead"},
	["protections des cuisses"] = {4, "Protections des cuisses", "dog_harness", "dogLegs"},
	["protections des pattes"] = {5, "Protections des pattes", "dog_harness", "dogLegs"},
	["sac medical"] = {6, "Sacs médicaux", "backpack", "dogChest"},
	["protection du cou"] = {7, "Protection du cou", "dog_harness", "dogHead"},
}
local ICON_FALLBACKS = {belt = "wardrobe", knee = "leg", forearm = "arm", pouches = "wardrobe", mask = "nvg", vest = "skill_kevlar_mobility", gloves = "wardrobe", backpack = "equipment",
	dog = "person", dog_harness = "equipment", hair = "person"}
local KEVLAR_LABELS = {[0] = "Sans kevlar", "Kevlar léger", "Kevlar moyen", "Kevlar lourd"}
local FADE = Material("vgui/gradient-d")
local HEADGEAR = Material("pp_ui/icons/pack/delapouite_police-officer-head.png", "smooth")
local LAYER_COLUMNS, LAYER_ROWS = {0, 1}, {0, 0.18, 0.4, 0.65, 0.85, 1}
local portraitLayer

local function text(value, size, weight, x, y, color, alignment)
	draw.SimpleText(value, UI.Font(size, weight), x, y, color or PALETTE.text,
		alignment or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function fitSize(value, size, weight, width)
	while size > 12 do
		surface.SetFont(UI.Font(size, weight))
		if surface.GetTextSize(value) <= width then break end
		size = size - 1
	end
	return size
end

local function field(x, y, w, h)
	G.Glass(x,y,w,h,PALETTE.background,PALETTE.edge,0)
end

local function drawIcon(icon, x, y, size, tint)
	if icon == "back" then G.BackArrow(x, y, size, tint) return end
	if UI.DrawPersonalizationIcon and UI.DrawPersonalizationIcon(icon, x, y, size, tint) then return end
	if icon == "height" then icon = "expand" end
	if icon ~= "helmet" or HEADGEAR:IsError() then
		UI.DrawIcon(icon == "helmet" and "person" or ICON_FALLBACKS[icon] or icon, x, y, size, tint)
		return
	end
	surface.SetMaterial(HEADGEAR)
	surface.SetDrawColor(tint)
	surface.DrawTexturedRect(x, y, size, size)
end

local function cachedSize(cache, value, size, weight, width)
	local scale = S(100)
	if cache.width ~= width or cache.value ~= value or cache.scale ~= scale then
		cache.width, cache.value, cache.scale = width, value, scale
		cache.size = fitSize(value, size, weight, width)
		local theme = UI.HUDTheme
		cache.text = theme and theme.FitText and theme.FitText(value, UI.Font(cache.size, weight), math.max(1, width)) or value
	end
	return cache.size
end

local function title(cache, value, x, y, width)
	surface.SetDrawColor(PALETTE.accent)
	surface.DrawRect(x, y, S(21), math.max(1, S(2)))
	surface.DrawRect(x + S(25), y, S(3), math.max(1, S(2)))
	local size = cachedSize(cache, value, 18, 690, width - S(37))
	text(cache.text, size, 690, x + S(36), y, PALETTE.accent)
    if cache.caption~=cache.text or cache.fontSize~=size then
        cache.caption,cache.fontSize=cache.text,size
        surface.SetFont(UI.Font(size,690))
        cache.widthOnScreen=S(42)+surface.GetTextSize(cache.text)
    end
    cache.x,cache.y=x,y
end

local function iconButton(parent, label, icon, callback, options)
	options = options or {}
	local button = UI.Button(parent, label, callback)
	local measurement = {}
	button.Paint = function(p, w, h)
		local current = p:GetText()
		local enabled = p:IsEnabled()
		local selected = enabled and options.selected and options.selected()
		local hovered = enabled and p:IsHovered()
		p.GraphiteFocus = UI.Approach(p.GraphiteFocus or 0, selected and 1
			or enabled and options.primary and (hovered and 1 or .82) or hovered and .28 or 0, 24)
		local bright = p.GraphiteFocus > .5
		G.Row(0, 0, w, h, p.GraphiteFocus, false, gear)
		local side = math.min(S(options.primary and 32 or 25), h - S(20))
		local fontSize = cachedSize(measurement, current, options.primary and 31 or 20, 690, w - side - S(47))
		local x = S(13)
		if options.primary then
			surface.SetFont(UI.Font(fontSize, 690))
			x = (w - side - S(13) - surface.GetTextSize(measurement.text)) / 2
		end
		local ink = bright and PALETTE.ink or enabled and PALETTE.text or PALETTE.quiet
		drawIcon(icon, x, (h - side) / 2, side, bright and UI.Themes.glyphs.selected or UI.Themes.glyphs.actionIcon)
		text(measurement.text, fontSize, 690, x + side + S(11), h / 2, ink)
		if selected or options.feature then text("›", 24, 690, w - S(12), h / 2, ink, TEXT_ALIGN_RIGHT) end
		return true
	end
	return button
end

local function releasePortraitFade(panel)
	if panel.Layer then panel.Layer.mesh:Destroy() panel.Layer = nil end
end

local function paintPortraitFade(panel, w, h)
	local texture = render.GetScreenEffectTexture(1)
	if not portraitLayer then portraitLayer = UI.CreateLayerMaterial("pp_wardrobe_preview_fade", texture) end
	local x, y = panel:LocalToScreen(0, 0)
	local fadeHeight = math.min(S(310), h)
	y = y + h - fadeHeight
	local sw, sh = texture:Width(), texture:Height()
	if not panel.Layer or panel.LastW ~= w or panel.LastH ~= fadeHeight
		or panel.LastX ~= x or panel.LastY ~= y or panel.LastSW ~= sw or panel.LastSH ~= sh then
		releasePortraitFade(panel)
		panel.LastW, panel.LastH, panel.LastX, panel.LastY = w, fadeHeight, x, y
		panel.LastSW, panel.LastSH = sw, sh
		panel.Layer = UI.CreateGridLayer(portraitLayer, LAYER_COLUMNS, LAYER_ROWS, function(f, t)
			local px, py = x + f * w, y + t * fadeHeight
			local alpha = t * t * (3 - 2 * t) * 255
			return {pos = Vector(px, py, 0), u = px / sw, v = py / sh, color = Color(255, 255, 255, alpha)}
		end)
	end
	cam.Start2D()
	render.SetMaterial(panel.Layer.material)
	panel.Layer.mesh:Draw()
	cam.End2D()
end

local function anchorFor(panel, key)
	if not key then return end
	local anchors = panel.WardrobeAnchors
	if anchors[key] ~= nil then return anchors[key] end
	local entity = panel:GetEntity()
	if not IsValid(entity) then return end
	entity:SetupBones()
	local origin, angles = entity:GetPos(), entity:GetAngles()
	local x, y, z, count = 0, 0, 0, 0
	for _, name in ipairs(BONES[key]) do
		local index = entity:LookupBone(name)
		local matrix = index and entity:GetBoneMatrix(index)
		local point = matrix and matrix:GetTranslation()
		if not point and index then point = entity:GetBonePosition(index) end
		if point and point:DistToSqr(origin) > 0.1 then
			local offset = WorldToLocal(point, angle_zero, origin, angles)
			x, y, z, count = x + offset.x, y + offset.y, z + offset.z, count + 1
		end
	end
	anchors[key] = count > 0 and Vector(x / count, y / count, z / count) or false
	return anchors[key]
end

local function fitCamera(panel)
	local bounds = panel.WardrobeBounds
	if not bounds then return end
	local camera = panel.WardrobeCamera
	local mins, maxs = bounds[1], bounds[2]
	local scale = panel.WardrobeScale
	local height = math.max(8, (maxs.z - mins.z) * scale)
	local extent = camera.horizontal and math.max(height, (maxs.x - mins.x) * scale * 0.62) or height
	local yaw = math.rad(panel.WardrobeFrontYaw + panel.WardrobeYaw)
	local bone = anchorFor(panel, camera.bone)
	local longitudinal = bone and bone.x or (mins.x + maxs.x) * scale * 0.5
	local lateral = bone and bone.y or (mins.y + maxs.y) * scale * 0.5
	local vertical = bone and bone.z + height * (camera.lift or 0) or mins.z * scale + height * camera.focus
	if panel.WardrobeInteractive then vertical = vertical - height * (camera.mainDrop or 0) end
	local center = Vector(longitudinal * math.cos(yaw) - lateral * math.sin(yaw),
		longitudinal * math.sin(yaw) + lateral * math.cos(yaw), vertical)
	local aspect = (panel.PPViewWidth or panel:GetWide()) / math.max(1, panel:GetTall())
	local correction = math.Clamp(camera.aspect / math.max(0.1, aspect), 1, 1.65)
	local zoom = panel.WardrobeZoom or 1
	local distanceRatio = panel.WardrobeInteractive and camera.mainDistance or camera.distance
	local distance = math.max(12, extent * distanceRatio * correction / zoom)
	panel:SetLookAt(center)
	panel:SetCamPos(center + Vector(distance, 0, height * 0.045))
end

local function setPreviewCamera(panel, key)
	local camera = CAMERAS[key]
	if panel.WardrobeCamera ~= camera then
		panel.WardrobeCamera = camera
		panel.WardrobeYaw = panel.WardrobeInteractive and camera.mainYaw or camera.yaw
		panel.WardrobeZoom = 1
		panel.WardrobeAnchorRetry = 3
		if camera.bone and panel.WardrobeAnchors and panel.WardrobeAnchors[camera.bone] == false then
			panel.WardrobeAnchors[camera.bone] = nil
		end
	end
	fitCamera(panel)
end

local function createPreview(parent, interactive, camera)
	local panel = UI.Create("DModelPanel", parent)
	panel:SetFOV(interactive and 30 or 28)
	panel:SetAmbientLight(LIGHT.ambient)
	panel:SetDirectionalLight(BOX_TOP, LIGHT.key)
	panel:SetDirectionalLight(BOX_FRONT, LIGHT.key)
	panel:SetDirectionalLight(BOX_RIGHT, LIGHT.rim)
	panel:SetMouseInputEnabled(interactive)
	panel:SetKeyboardInputEnabled(false)
	panel.WardrobeInteractive, panel.WardrobeFrontYaw = interactive, 0
	panel.WardrobeCamera = camera
	panel.WardrobeYaw = interactive and camera.mainYaw or camera.yaw
	panel.OnSizeChanged = fitCamera
	panel.LayoutEntity = function(p, ent)
		local yaw = p.WardrobeFrontYaw + p.WardrobeYaw
		if yaw ~= p.WardrobeDrawnYaw then
			ent:SetAngles(Angle(0, yaw, 0))
			p.WardrobeDrawnYaw = yaw
		end
		if interactive then p:RunAnimation() end
		local key = p.WardrobeCamera.bone
		if key and p.WardrobeAnchors[key] == false and p.WardrobeAnchorRetry and p.WardrobeAnchorRetry > 0 then
			p.WardrobeAnchorRetry = p.WardrobeAnchorRetry - 1
			p.WardrobeAnchors[key] = nil
			fitCamera(p)
		end
	end
	if not interactive then return panel end
	local paintModel, removeModel = panel.Paint, panel.OnRemove
	panel.Paint = function(p, w, h)
		if w < 1 or h < 1 or not IsValid(p:GetEntity()) then return end
		render.UpdateScreenEffectTexture(1)
		paintModel(p, w, h)
		paintPortraitFade(p, w, h)
	end
	panel.OnRemove = function(p)
		releasePortraitFade(p)
		removeModel(p)
	end
	panel:SetCursor("sizewe")
	panel:SetTooltip("Glisser pour tourner · Molette pour zoomer")
	panel.OnMouseWheeled = function(p, delta)
		if not p.WardrobeBounds then return false end
		p.WardrobeZoom = math.Clamp((p.WardrobeZoom or 1) * 1.16 ^ delta, 0.6, 2.4)
		fitCamera(p)
		return true
	end
	panel.PreDrawModel = function(_, ent)
		if PP_Augmentations and PP_Augmentations.PreDrawCharacterPreview then
			PP_Augmentations.PreDrawCharacterPreview(ent)
		end
	end
	panel.PostDrawModel = function(_, ent)
		if PP_Augmentations and PP_Augmentations.PostDrawCharacterPreview then
			PP_Augmentations.PostDrawCharacterPreview(ent)
		end
	end
	UI.BindHorizontalDrag(panel, function(p, offset)
		p.WardrobeYaw = math.NormalizeAngle(p.WardrobeYaw + offset * 0.55)
		fitCamera(p)
	end, function(p) return IsValid(p:GetEntity()) end)
	return panel
end

local function setPreviewModel(panel, model, scale)
	local previous = panel:GetEntity()
	if panel.WardrobeModel == model and IsValid(previous) then return previous end
	panel.WardrobeBounds, panel.WardrobeDrawnYaw = nil, nil
	if not util.IsValidModel(model) and not (file and file.Exists(model, "GAME")) then
		if IsValid(previous) then previous:Remove() end
		panel:SetEntity(nil)
		return
	end
	local ent = UI.SetPortraitModel(panel, model)
	if not IsValid(ent) then return end
	local sequence = ent:LookupSequence("idle_all_01")
	if sequence < 0 then sequence = ent:SelectWeightedSequence(ACT_HL2MP_IDLE) end
	if sequence >= 0 then ent:ResetSequence(sequence) end
	panel.WardrobeModel = model
	local modelKey = model:lower()
	panel.WardrobeFrontYaw = (modelKey:match("^models/player/scifi_male_%d%d%.mdl$")
		or modelKey:match("^models/player/scifi_female_%d%d%.mdl$")) and 90 or 0
	panel.WardrobeScale = scale
	panel.WardrobeZoom = 1
	local mins, maxs = ent:GetModelRenderBounds()
	if maxs.z - mins.z <= 1 then mins, maxs = ent:GetModelBounds() end
	if maxs.z - mins.z <= 1 then mins, maxs = ent:GetRenderBounds() end
	panel.WardrobeBounds = {mins, maxs}
	panel.WardrobeAnchors = {}
	panel.WardrobeAnchorRetry = 3
	ent:SetModelScale(scale, 0)
	fitCamera(panel)
	return ent
end

local function applyAppearance(context, ent, variedID, variedValue)
	local state = context.state
	ent:SetSkin(state.skin)
	for id, value in pairs(context.renderBodygroups) do
		ent:SetBodygroup(id, id == variedID and variedValue or value)
	end
	PPChar.OutfitEquipment.FitEquipment(ent)
	PPChar.OutfitAppearance.Preview(ent, context.identity)
end

local function groupPresentation(context, name, id)
	local key = name:lower():gsub("\224", "à")
	if not context.canine and (key == "head" or key == "face" or key:find("visage", 1, true)
		or key:find("head mesh", 1, true)) then
		return {id = id, face = true, label = "Visage", camera = "head"}
	end
	local category = (context.canine and CANINE_CATEGORIES or CATEGORIES)[key]
	if not category then
		local camera = context.canine and "dog" or GROUP_CAMERAS[key] or "full"
		return {id = id, order = 100 + id, label = name, icon = "hanger", camera = camera}
	end
	return {id = id, order = category[1], label = category[2], icon = category[3], camera = category[4]}
end

local function describeGroup(context, ent, def)
	local id = def.id
	local count = math.min(32, ent:GetBodygroupCount(id))
	if id > 31 or count <= 1 then return end
	local model = ent:GetModel()
	local current = context.state.bodygroups
	local label = def.name ~= "" and def.name or nil
	local group = groupPresentation(context, label or "Équipement " .. id, id)
	group.values = {}
	local initial = math.Clamp(math.floor(tonumber(current[id] or current[tostring(id)]) or 0), 0, count - 1)
	if context.wardrobe then initial = PPChar.OutfitEquipment.WardrobeValue(model, id, initial) end
	for value = 0, count - 1 do
		if not context.wardrobe or PPChar.OutfitEquipment.WardrobeValue(model, id, value) == value
			and PPChar.WardrobePolicy.Visible(model, id, value) then
			group.values[#group.values + 1] = value
			if value == initial then group.initial = value end
		end
	end
	group.initial = group.initial or group.values[1]
	return group
end

local function refreshModel(context)
	local panel, state = context.shell.preview, context.state
	local previous = panel:GetEntity()
	local ent = setPreviewModel(panel, context.models[state.modelIndex], context.scale)
	context.groups, context.categories, context.faces = {}, {}, {}
	context.previewMissing = not IsValid(ent)
	context.ready = IsValid(ent)
	if not context.ready then return end
	local model = ent:GetModel()
	local uniform = PPChar.Uniform
	local data = uniform.Data()
	context.canine = data and data.k9 and data.k9.models[uniform.CanonicalModel(model)] ~= nil
	context.vip = uniform.CustomColors(LocalPlayer())
	state.colors = uniform.ResolveColors(state.colors,model,context.vip,context.identity.branch_id)
	context.identity.colors = state.colors
	state.skin = math.Clamp(state.skin, 0, math.min(255, math.max(0, ent:SkinCount() - 1)))
	local sanitized = {}
	for _, definition in ipairs(ent:GetBodyGroups() or {}) do
		local group = describeGroup(context, ent, definition)
		if not group then continue end
		context.groups[#context.groups + 1] = group
		if group.initial == nil then
			context.ready = false
			context.blockedGroup = group.label
		else
			sanitized[group.id] = group.initial
			if context.editBodygroups and #group.values > 1 then
				local destination = group.face and context.faces or context.categories
				destination[#destination + 1] = group
			end
		end
	end
	table.sort(context.categories, function(a, b)
		if a.order == b.order then return a.id < b.id end
		return a.order < b.order
	end)
	if context.editBodygroups then state.bodygroups = sanitized end
	context.renderBodygroups = sanitized
	applyAppearance(context, ent)
	if ent ~= previous and context.characterID and PP_Augmentations and PP_Augmentations.AttachCharacterPreview then
		PP_Augmentations.AttachCharacterPreview(ent, context.characterID)
	end
end

local function isFaceSkin(ent)
	local uniform = PPChar.Uniform
	local data = uniform.Data()
	local model = ent:GetModel()
	local definition = data and data.human.models[uniform.CanonicalModel(model)]
	return definition and definition.faceSlot ~= nil
		or PPChar.OutfitEquipment.IsModel(model) and ent:LookupBone("ValveBiped.Bip01_Head1") ~= nil
end

local function addField(parent, label, icon, getValue, step)
	local row = UI.Canvas(parent)
	row:Dock(TOP)
	row:DockMargin(0, 0, S(5), S(10))
	row:SetTall(S(54))
	local back, nextButton
	local labelMetrics, valueMetrics = {}, {}
	if step then
		back = UI.Button(row, "‹", function() step(-1) end)
		nextButton = UI.Button(row, "›", function() step(1) end)
		back:SetTooltip("Précédent")
		nextButton:SetTooltip("Suivant")
	end
	row.PerformLayout = function(_, w, h)
		if not back then return end
		local side = S(29)
		back:SetSize(side, side)
		nextButton:SetSize(side, side)
		back:SetPos(w * 0.44, (h - side) / 2)
		nextButton:SetPos(w - side - S(9), (h - side) / 2)
	end
	row.Paint = function(_, w, h)
		G.Row(0, 0, w, h, 0, false, gear)
		if step then
			local left = w * 0.43
			field(left, S(5), w - left - S(5), h - S(10))
		end
		local value = getValue()
		local side = S(22)
		drawIcon(icon, S(12), (h - side) / 2, side, UI.Themes.glyphs.category)
		text(label, cachedSize(labelMetrics, label, 18, 580, w * 0.44 - S(43)), 580, S(43), h / 2)
		local room = w * 0.56 - S(step and 72 or 17)
		local size = cachedSize(valueMetrics, value, 17, 690, room)
		text(value, size, 690, w * 0.72, h / 2, PALETTE.quiet, TEXT_ALIGN_CENTER)
	end
	return row
end

local function advance(values, value, step)
	local index = table.KeyFromValue(values, value) or 1
	return values[(index - 1 + step) % #values + 1]
end

local function refreshAppearance(context)
	local ent = context.shell.preview:GetEntity()
	if not IsValid(ent) then return end
	local card = context.hoveredCard
	applyAppearance(context, ent, card and card.WardrobeGroup.id, card and card.value)
	context.appearanceVersion = context.appearanceVersion + 1
end

local function buildPersonalization(context, changeModel)
	local detail = context.shell.details
	detail:Clear()
	local parent, state = detail:GetCanvas(), context.state
	if #context.models > 1 then
		addField(parent, "Modèle", "hanger", function()
			return string.format("%02d / %02d", state.modelIndex, #context.models)
		end, changeModel)
	end
	local entity = context.shell.preview:GetEntity()
	if not IsValid(entity) then
		UI.Empty(parent, "Aperçu du modèle indisponible.")
		return
	end
	for _, group in ipairs(context.faces) do
		local function value() return string.format("Visage %02d", state.bodygroups[group.id] + 1) end
		local function step(delta)
			if context.pending then return end
			state.bodygroups[group.id] = advance(group.values, state.bodygroups[group.id], delta)
			setPreviewCamera(context.shell.preview, group.camera)
			refreshAppearance(context)
		end
		addField(parent, group.label, "face", value, #group.values > 1 and step or nil)
	end
	local skins = math.min(256, entity:SkinCount())
	if skins > 1 then
		local face = #context.faces == 0 and isFaceSkin(entity)
		local label = context.canine and "Robe" or face and "Visage" or "Texture"
		local icon = context.canine and "dog" or face and "face" or "hanger"
		addField(parent, label, icon, function()
			return string.format(face and not context.canine and "Visage %02d" or "Variante %02d", state.skin + 1)
		end, function(delta)
			if context.pending then return end
			state.skin = (state.skin + delta) % skins
			refreshAppearance(context)
		end)
	end
	PPChar.Uniform.AddColorFields(parent,entity:GetModel(),context.identity.branch_id,state.colors,function(colors)
		state.colors,context.identity.colors=colors,colors
		refreshAppearance(context)
	end,function() return context.pending end,function(key)
		local where=not key and (context.category and context.category.camera or (context.canine and "dogChest" or "chest"))
			or key=="secondary" and (context.canine and "dogChest" or "chest") or (context.canine and "dogHead" or "head")
		setPreviewCamera(context.shell.preview,where)
	end)
	local function displayScale()
		if context.formatScale then return context.formatScale(context.scale, context.models[state.modelIndex]) end
		local cm = math.Round(context.scale * 175)
		return string.format("%d,%02d m", math.floor(cm / 100), cm % 100)
	end
	addField(parent, "Taille", "height", displayScale):SetTooltip("Taille du personnage")
	if context.blockedGroup then
		UI.Empty(parent, "Aucune variante autorisée pour « " .. context.blockedGroup .. " ».")
	end
end

local function releaseThumbnails(context)
	for _, card in pairs(context.visibleCards) do
		if IsValid(card.thumbnail) then card.thumbnail:Remove() end
		card.thumbnail = nil
	end
	context.visibleCards = {}
	context.lastScroll = nil
end

local function setHoveredVariant(context, card)
	if context.hoveredCard == card then return end
	context.hoveredCard = card
	local preview = context.shell.preview
	local ent = preview:GetEntity()
	if not IsValid(ent) then return end
	if card then setPreviewCamera(preview, card.WardrobeGroup.camera) end
	applyAppearance(context, ent, card and card.WardrobeGroup.id, card and card.value)
end

local function updateHoveredVariant(context)
	if not context.category or context.presetsOpen or context.pending then
		setHoveredVariant(context)
		return
	end
	local hovered = vgui.GetHoveredPanel()
	if IsValid(hovered) and not hovered.WardrobeGroup then hovered = hovered:GetParent() end
	if not IsValid(hovered) or hovered.WardrobeGroup ~= context.category then hovered = nil end
	setHoveredVariant(context, hovered)
end

local function addCard(context, group, value)
	local shell = context.shell
	local outfit, model = PPChar.OutfitEquipment, context.models[context.state.modelIndex]
	local name
	if outfit.UnifiedModels[model] and group.id==3 then
		name=({[0]="Aucune protection","Lunettes de ski","Lunettes balistiques","Masque M50","Masque NRBC","Respirateur","Masque balistique","Masque SPECTRE"})[value]
	end
	if context.canine then
		name = outfit.K9WardrobeLabel and outfit.K9WardrobeLabel(model, group.id, value)
	elseif group.order == 3 and outfit.IsModel(model) then
		name = KEVLAR_LABELS[value]
	end
	name = name or string.format("Variante %02d", value + 1)
	local card = UI.Button(shell.catalogue:GetCanvas(), name, function(clicked)
		if context.pending or value == context.state.bodygroups[group.id] then return end
		local ent = shell.preview:GetEntity()
		if not IsValid(ent) then return end
		context.state.bodygroups[group.id] = value
		if context.refreshGear then context.refreshGear() end
		if context.hoveredCard ~= clicked then context.hoveredCard = nil end
		setPreviewCamera(shell.preview, group.camera)
		refreshAppearance(context)
	end)
	card.value, card.WardrobeGroup = value, group
	card:SetTooltip(name)
	local function selected() return context.state.bodygroups[group.id] == value end
	local measurement = {}
	card.Paint = function(p, w, h)
		local x, y = S(6), S(5)
		local active = selected()
		p.GraphiteFocus = UI.Approach(p.GraphiteFocus or 0, active and .82 or p:IsHovered() and .28 or 0, 24)
		G.Row(x, y, w - x * 2, h - y * 2, p.GraphiteFocus, false, gear)
		return true
	end
	card.PaintOver = function(_, w, h)
		local strip = S(31)
		local size = cachedSize(measurement, name, 16, 640, w - S(43))
		surface.SetMaterial(FADE)
		surface.SetDrawColor(gear.surface.r, gear.surface.g, gear.surface.b, 235)
		surface.DrawTexturedRect(S(9), h - strip - S(7), w - S(18), strip)
		text(measurement.text, size, 640, S(17), h - S(20), selected() and PALETTE.highlight or PALETTE.text)
		if selected() then UI.DrawIcon("checkmark", w - S(33), h - S(28), S(16), PALETTE.accent) end
	end
	return card
end

local function updateThumbnails(context)
	local shell, group = context.shell, context.category
	if not group or context.presetsOpen or UI.IsWindowClosing(shell.frame) then return end
	local scroll = shell.catalogue:GetVBar():GetScroll()
	local width, height = shell.catalogue:GetSize()
	if width <= 1 or height <= 1 then return end
	if scroll == context.lastScroll and width == context.lastWidth and height == context.lastHeight
		and context.appearanceVersion == context.lastAppearance then return end
	context.lastScroll, context.lastWidth, context.lastHeight = scroll, width, height
	context.lastAppearance = context.appearanceVersion
	local pitch = S(146)
	local first = math.max(1, math.floor(scroll / pitch) + 1)
	local last = math.min(#context.cards, math.ceil((scroll + height) / pitch))
	for index, card in pairs(context.visibleCards) do
		if index < first or index > last then
			if IsValid(card.thumbnail) then card.thumbnail:Remove() end
			card.thumbnail = nil
			context.visibleCards[index] = nil
		end
	end
	for index = first, last do
		local card = context.cards[index]
		if not IsValid(card.thumbnail) then
			card.thumbnail = createPreview(card, false, CAMERAS[group.camera])
			card.thumbnail:Dock(FILL)
			card.thumbnail:DockMargin(S(8), S(7), S(8), S(11))
			context.visibleCards[index] = card
		end
		local ent = setPreviewModel(card.thumbnail, context.models[context.state.modelIndex], context.scale)
		if IsValid(ent) and card.thumbnail.appearanceVersion ~= context.appearanceVersion then
			applyAppearance(context, ent, group.id, card.value)
			card.thumbnail.appearanceVersion = context.appearanceVersion
		end
	end
end

local function selectCategory(context, group, scroll)
	local shell = context.shell
	setHoveredVariant(context)
	releaseThumbnails(context)
	shell.catalogue:Clear()
	context.cards, context.category = {}, group
	local camera = group and group.camera or context.canine and "dog" or "portrait"
	setPreviewCamera(shell.preview, camera)
	if not group then
		UI.Empty(shell.catalogue:GetCanvas(), context.previewMissing and "Aperçu de la tenue indisponible."
			or "Aucun équipement à personnaliser.")
		return
	end
	local g=context.state.bodygroups
	local model=context.models[context.state.modelIndex]
	for _, value in ipairs(group.values) do
		if PPChar.OutfitEquipment.WornValue(model,group.id,value,g[1] or 0,g[3] or 0,g[6] or 0,g[2] or 0)~=value then continue end
		local card = addCard(context, group, value)
		card:Dock(TOP)
		card:SetTall(S(146))
		context.cards[#context.cards+1] = card
	end
	shell.catalogue:InvalidateLayout(true)
	shell.catalogue:GetVBar():SetScroll(scroll or 0)
end

local function setPresetsOpen(context, opened)
	local shell = context.shell
	if opened == context.presetsOpen then return end
	context.presetsOpen = opened
	setHoveredVariant(context)
	shell.preview:StopDrag()
	shell.preview:SetVisible(not opened)
	shell.catalogue:SetVisible(not opened)
	shell.details:SetVisible(not opened)
	shell.save:SetVisible(not opened)
	shell.presets:SetVisible(opened)
	if opened then shell.presets:SetAlpha(0) shell.presets:AlphaTo(255, 0.16) end
	shell.presetsButton:SetVisible(not opened)
	if opened then releaseThumbnails(context) end
end

local function writeAppearance(context)
	local state, groups = context.state, {}
	for _, group in ipairs(context.groups) do
		local value = state.bodygroups[group.id]
		if #groups < 31 and value ~= nil then groups[#groups + 1] = {id = group.id, value = value} end
	end
	net.WriteUInt(state.modelIndex, 8)
	net.WriteUInt(state.skin, 8)
	net.WriteUInt(#groups, 5)
	for _, group in ipairs(groups) do
		net.WriteUInt(group.id, 5)
		net.WriteUInt(group.value, 5)
	end
	PPChar.Uniform.WriteColors(state.colors)
end

local function busy(context)
	local now=RealTime()
	if pendingResult and pendingResult.expires <= now then
		local owner=pendingResult.context
		pendingResult=nil
		owner.pending=false
		if owner.wardrobe and IsValid(owner.shell.frame) then
			owner.shell.save:SetEnabled(owner.ready)
			owner.shell.save:SetText("Valider")
		end
	end
	return context.pending or context.wardrobe and pendingResult ~= nil
end

local function saveAppearance(context)
	if busy(context) or not context.ready or not context.shell.save:IsEnabled() then return end
	setHoveredVariant(context)
	if context.onConfirm then
		local state = context.state
		context.onConfirm({modelIndex = state.modelIndex, skin = state.skin, bodygroups = table.Copy(state.bodygroups),
			colors = table.Copy(state.colors),hairColor=state.colors.hair}, context.scale)
		return
	end
	context.pending = true
	pendingResult = {context = context, expires = RealTime()+30}
	context.shell.save:SetEnabled(false)
	context.shell.save:SetText("Enregistrement…")
	net.Start("ADC_PP_Wardrobe_Save")
	net.WriteEntity(context.wardrobe)
	net.WriteUInt(context.characterID, 32)
	writeAppearance(context)
	net.SendToServer()
end

local function buildPresets(context)
	local shell = context.shell
	local scroll = UI.Scroll(shell.presets)
	scroll:Dock(FILL)
	local canvas = scroll:GetCanvas()
	UI.Label(canvas, "Enregistrez une tenue autorisée pour ce personnage ou rechargez une tenue enregistrée.",
		"caption", "secondary")
	local editor = UI.PresetEditor(canvas, {
		frame = shell.frame,
		placeholder = "Nom du preset de tenue",
		busy = function() return busy(context) or (context.presetNext or 0) > RealTime() end,
		action = function(operation, slot, name)
			if not IsValid(shell.frame) then return end
			if operation == 1 and not context.ready then
				notification.AddLegacy("Cette tenue ne peut pas être enregistrée.", NOTIFY_ERROR, 4)
				return
			end
			context.presetNext = RealTime() + 0.5
			if operation == 2 then
				context.pending = true
				pendingResult = {context = context, expires = RealTime()+30, preset = true}
				context.shell.save:SetEnabled(false)
			end
			net.Start("PPChar_OutfitPreset")
			net.WriteEntity(context.wardrobe)
			net.WriteUInt(context.characterID, 32)
			net.WriteUInt(operation, 2)
			net.WriteUInt(slot, 4)
			if operation == 1 then
				net.WriteString(name)
				writeAppearance(context)
			end
			net.SendToServer()
		end,
	})
	context.presetEditor = editor
end

local function buildCatalogue(context, view)
	context.blockedGroup = nil
	refreshModel(context)
	local shell = context.shell
	shell.rail:Clear()
	for _, group in ipairs(context.categories) do
		local button = iconButton(shell.rail:GetCanvas(), group.label, group.icon, function()
			setPresetsOpen(context, false)
			if context.category ~= group then
				selectCategory(context, group)
			else
				setPreviewCamera(shell.preview, group.camera)
			end
		end, {selected = function() return not context.presetsOpen and context.category == group end})
		button:Dock(TOP)
		button:SetTall(S(64))
		button:SetTooltip(group.label)
		group.button=button
	end
	context.refreshGear=function()
		local model=context.models[context.state.modelIndex]
		local g=context.state.bodygroups
		for _,category in ipairs(context.categories) do
			local total=0
			for _,value in ipairs(category.values) do
				if PPChar.OutfitEquipment.WornValue(model,category.id,value,g[1] or 0,g[3] or 0,g[6] or 0,g[2] or 0)==value then total=total+1 end
			end
			category.button:SetVisible(total>1)
		end
		shell.rail:InvalidateLayout(true)
	end
	context.refreshGear()
	local chosen
	for _,group in ipairs(context.categories) do if group.button:IsVisible() then chosen=group break end end
	for _, group in ipairs(context.categories) do
		if view and group.id == view.group and group.button:IsVisible() then chosen = group break end
	end
	selectCategory(context, chosen, view and chosen and chosen.id == view.group and view.scroll or nil)
	buildPersonalization(context, function(delta)
		if context.pending then return end
		local state = context.state
		state.modelIndex = (state.modelIndex - 1 + delta) % #context.models + 1
		state.skin, state.bodygroups = 0, {}
		buildCatalogue(context)
	end)
	shell.details:InvalidateLayout(true)
	shell.details:GetVBar():SetScroll(view and view.details or 0)
	shell.save:SetEnabled(context.ready and not context.pending and context.canSave ~= false)
end

local function currentView(context)
	local shell=context.shell
	return {wardrobe=context.wardrobe,character=context.characterID,model=context.models[context.state.modelIndex],
		group=context.category and context.category.id,scroll=shell.catalogue:GetVBar():GetScroll(),
		details=shell.details:GetVBar():GetScroll(),rail=shell.rail:GetVBar():GetScroll()}
end

local function calculateLayout(w, h)
	local margin = math.floor(w * 0.027)
	local gap = math.max(S(7), math.floor(w * 0.009))
	local header, footer = G.MenuLayout(w, h)
	local rail = math.min(S(324), math.floor(w * 0.176))
	local cards = math.min(S(267), math.floor(w * 0.143))
	local right = math.min(S(462), math.floor(w * 0.261))
	local cardX = margin + rail + gap
	local previewX = cardX + cards + gap
	local rightX = w - margin - right
	local center = math.max(1, rightX - previewX - gap)
	return {margin = margin, gap = gap, header = header, footer = footer, titleY = header + S(40), top = header + S(66),
		bottom = footer - S(49), rail = rail, cardX = cardX, cards = cards, previewX = previewX,
		rightX = rightX, right = right, center = center, centerX = previewX + center * 0.5}
end

local function place(panel, x, y, w, h)
	panel:SetPos(x, y)
	panel:SetSize(math.max(1, w), math.max(1, h))
end

local function attachLayout(context)
	local shell = context.shell
	local frame = shell.frame
	if context.wardrobe then
		local canClose=frame.PPCanClose
		frame.PPCanClose=function(p)
			if canClose and canClose(p)==false then return false end
			lastView=currentView(context)
			return true
		end
	end
	local railMetrics, cardMetrics, detailMetrics = {}, {}, {}
	frame.PerformLayout = function(p, w, h)
		local l = calculateLayout(w, h)
		p.WardrobeLayout = l
		local height = l.bottom - l.top
		local railHeight = height - S(context.canAdmin and 128 or context.wardrobe and 66 or 0)
		local saveWidth = math.min(S(470), w * 0.32)
		local presetWidth = math.min(S(646), w - l.cardX - l.margin)
		local _, _, backX, backY, backW, backH = G.MenuLayout(w, h)
		place(p.PPCloseButton, backX, backY, backW, backH)
		place(shell.rail, l.margin, l.top, l.rail, railHeight)
		if IsValid(shell.presetsButton) then
			place(shell.presetsButton, l.margin + S(6), l.top + railHeight + S(12), l.rail - S(12), S(51))
		end
		if IsValid(shell.admin) then
			place(shell.admin, l.margin + S(6), l.top + railHeight + S(71), l.rail - S(12), S(49))
		end
		place(shell.catalogue, l.cardX, l.top, l.cards, height)
		local previewTop = l.header + S(5)
		UI.PortraitViewport(shell.preview,w,previewTop,l.footer-previewTop,l.previewX,l.center)
		place(shell.details, l.rightX, l.top, l.right, height)
		if IsValid(shell.presets) then
			place(shell.presets, l.cardX + (w - l.margin - l.cardX - presetWidth) / 2, l.top, presetWidth, height)
		end
		place(shell.save, (w - saveWidth) / 2, l.footer - S(78), saveWidth, S(68))
		if IsValid(shell.status) then place(shell.status, w * 0.25, l.footer - S(109), w * 0.5, S(27)) end
	end
	frame.Paint = function(p, w, h)
		if w < 1 or h < 1 then return end
		local l = p.WardrobeLayout or calculateLayout(w, h)
		G.Backdrop(w, h, false, gear)
        shell.titles=shell.titles or {railMetrics,cardMetrics,detailMetrics}
		local caption = context.presetsOpen and "ARMOIRE  /  PRESETS" or "ARMOIRE  /  PERSONNALISATION"
		G.MenuHeader(w, l.header, caption, nil, context.balanceText, gear)
		G.MenuFooter(w, h, l.footer, gear)
		title(railMetrics, "Équipement", l.margin + S(6), l.titleY, l.rail - S(12))
		if not context.presetsOpen then
			local category = context.category
			title(cardMetrics, category and category.label or "Variantes", l.cardX + S(6), l.titleY, l.cards - S(12))
			title(detailMetrics, "Personnalisation", l.rightX, l.titleY, l.right)
		end
	end
end

local function createShell(context, parent)
	local frame
	if IsValid(parent) then
		frame = UI.Canvas(parent)
		frame:Dock(FILL)
		UI.SetCursorSurface(frame, true)
	else
		if IsValid(activeFrame) then activeFrame:Remove() end
		frame = UI.Frame("Armoire", nil, nil, {fullscreen = true})
		activeFrame = frame
		frame.PPCloseButton:Remove()
		frame.PPEscapeNavigate = function()
			if not context.presetsOpen then return false end
			setPresetsOpen(context, false)
			return true
		end
	end
	frame.PPCloseButton = iconButton(frame, "Retour", "back", function()
		if context.presetsOpen then
			setPresetsOpen(context, false)
		elseif IsValid(parent) then
			if context.onBack then context.onBack() end
		else
			frame:Close()
		end
	end)
	G.MenuBack(frame.PPCloseButton)
	G.WatchWorldMenu(frame)
	frame:DockPadding(0, 0, 0, 0)
	frame.PP_WardrobeContext = context
	local shell = {frame = frame}
	shell.preview = createPreview(frame, true, CAMERAS.portrait)
    shell.preview:SetZPos(-2)
	UI.PreviewMask(shell.preview, function(block, rows, area)
        rows(shell.rail)
        block(shell.admin)
        block(shell.presetsButton)
        block(shell.status)
        block(frame.PPCloseButton)
        for _,heading in ipairs(shell.titles or {}) do
            if heading.widthOnScreen then
                local x,y=frame:LocalToScreen(heading.x,heading.y-S(12))
                area(x,y,heading.widthOnScreen,S(24))
            end
        end
		rows(shell.catalogue,S(6),S(5))
		rows(shell.details)
		block(shell.save)
		block(shell.presets)
	end)
	shell.rail = UI.Scroll(frame)
	shell.catalogue = UI.Scroll(frame)
	shell.details = UI.Scroll(frame)
	if context.wardrobe then
		shell.presets = UI.Canvas(frame)
		shell.presets:DockPadding(S(19), S(18), S(19), S(18))
		shell.presets:SetVisible(false)
		shell.presets.Paint = function(_, w, h) G.Row(0, 0, w, h, 0, false, gear) end
		shell.presetsButton = iconButton(frame, "Presets", "save", function()
			setPresetsOpen(context, not context.presetsOpen)
		end, {feature = true})
	else
		shell.status = UI.Label(frame, "", "caption", "secondary")
		shell.status:Dock(NODOCK)
		shell.status:SetAutoStretchVertical(false)
		shell.status:SetContentAlignment(5)
		shell.status:SetZPos(3)
		shell.status:SetVisible(false)
	end
	if context.wardrobe then
		shell.admin = iconButton(frame, "Administration", "settings", function()
			if context.canAdmin and PPChar.WardrobePolicy.OpenAdmin then PPChar.WardrobePolicy.OpenAdmin(context.wardrobe) end
		end)
		shell.admin:SetVisible(context.canAdmin == true)
	end
	shell.save = iconButton(frame, "Valider", "play", function() saveAppearance(context) end, {primary = true})
	shell.save:SetZPos(3)
	frame.PPCloseButton:SetZPos(12)
	return shell
end

local function refreshBalance(context)
	local now = RealTime()
	if now < (context.balanceAt or 0) then return end
	context.balanceAt = now + 0.5
	local balance
	if context.getBalance then
		balance = context.getBalance()
	elseif PP.HUD and PP.HUD.GetRequisitionPoints then
		balance = PP.HUD.GetRequisitionPoints()
	end
	if balance == context.balance then return end
	context.balance = balance
	context.balanceText = balance and string.Comma(balance, " ") .. " PR" or nil
end

local function refreshStatus(context)
	if not context.getStatus then return end
	local ready, pending, message = context.getStatus()
	local shell = context.shell
	context.canSave, context.pending = ready, pending
	local enabled = context.ready and ready == true and not pending
	if shell.save:IsEnabled() ~= enabled then shell.save:SetEnabled(enabled) end
	local label = pending and "Enregistrement…" or "Valider"
	if shell.save:GetText() ~= label then shell.save:SetText(label) end
	if message ~= context.lastStatus then
		context.lastStatus = message
		shell.status:SetText(message or "")
		shell.status:SetVisible(message ~= nil and message ~= "")
	end
end

local function mount(context, parent)
	context.identity = table.Copy(context.identity or {})
	context.identity.colors = context.state.colors
	context.presetsOpen, context.appearanceVersion, context.visibleCards = false, 0, {}
	local shell = createShell(context, parent)
	context.shell = shell
	local frame = shell.frame
	frame.OnRemove = function(self)
		if activeFrame == self then
			if IsValid(shell.catalogue) and IsValid(shell.details) and IsValid(shell.rail) then lastView = currentView(context) end
			activeFrame = nil
		end
		if IsValid(parent) then UI.SetCursorSurface(self, false) end
	end
	frame.Think = function(self)
		if UI.IsWindowClosing(self) then
			setHoveredVariant(context)
			shell.preview:StopDrag()
			return
		end
		if context.isCurrent and not context.isCurrent() then
			shell.preview:StopDrag()
			self:Close()
			return
		end
		shell.preview:CheckDrag()
		if context.wardrobe then
			local locked=busy(context)
			local enabled=context.ready and not locked
			if shell.save:IsEnabled()~=enabled then shell.save:SetEnabled(enabled) end
			local label=locked and "Enregistrement…" or "Valider"
			if shell.save:GetText()~=label then shell.save:SetText(label) end
		end
		if context.vip~=nil and context.vip~=PPChar.Uniform.CustomColors(LocalPlayer()) then
			buildCatalogue(context,currentView(context))
		end
		if context.previewMissing and RealTime() >= (context.previewRetry or 0) then
			context.previewRetry = RealTime()+.75
			if IsValid(setPreviewModel(shell.preview, context.models[context.state.modelIndex],context.scale)) then
				buildCatalogue(context, currentView(context))
			end
		end
		updateThumbnails(context)
		updateHoveredVariant(context)
		refreshBalance(context)
		refreshStatus(context)
	end
	attachLayout(context)
	if context.wardrobe then buildPresets(context) end
	buildCatalogue(context, context.initialView)
	if context.initialView then
		shell.rail:InvalidateLayout(true)
		shell.rail:GetVBar():SetScroll(context.initialView.rail)
		context.initialView=nil
	end
	refreshBalance(context)
	refreshStatus(context)
	frame:InvalidateLayout(true)
	if UI.StylePausePanel then UI.StylePausePanel(frame) end
	return frame
end

function PPChar.Wardrobe.MountCharacter(parent, options)
	if not IsValid(parent) or not options or not istable(options.models) or #options.models == 0 then return end
	if not isfunction(options.onConfirm) then return end
	return mount({
		models = options.models, characterID = options.characterID, identity = options.identity,
		scale = options.scale or 1, formatScale = options.formatScale, editBodygroups = options.editBodygroups ~= false,
		onConfirm = options.onConfirm, onBack = options.onBack,
		getStatus = options.getStatus, getBalance = options.getBalance,
		state = {modelIndex = math.Clamp(options.modelIndex or 1, 1, #options.models), skin = options.skin or 0,
			bodygroups = table.Copy(options.bodygroups or {}), colors = table.Copy(options.colors or {hair=options.hairColor})},
	}, parent)
end

local function sameValues(first,second)
	if first==second then return true end
	if type(first)~="table" or type(second)~="table" then return false end
	for key,value in pairs(first) do if not sameValues(value,second[key]) then return false end end
	for key in pairs(second) do if first[key]==nil then return false end end
	return true
end

local function openWardrobe(wardrobe, models, selectedIndex, skin, bodygroups, characterID, canAdmin, colors, visibleValues)
	if not IsValid(wardrobe) or not istable(models) or #models == 0 then
		notification.AddLegacy("L'armoire ne dispose d'aucune tenue valide.", NOTIFY_ERROR, 4)
		return
	end
	local player = LocalPlayer()
	if not IsValid(player) or PPChar.ReadPlayerState(player, "PPChar_CharacterID", 0) ~= characterID then return end
	local context=IsValid(activeFrame) and not UI.IsWindowClosing(activeFrame) and activeFrame.PP_WardrobeContext
	local priorValues=PPChar.WardrobePolicy.VisibleValues
	PPChar.WardrobePolicy.VisibleValues=visibleValues
	if context and context.wardrobe==wardrobe and context.characterID==characterID then
		if context.canAdmin~=canAdmin then
			local bar=context.shell.rail:GetVBar()
			local scroll=bar:GetScroll()
			context.canAdmin=canAdmin
			context.shell.admin:SetVisible(canAdmin)
			activeFrame:InvalidateLayout(true)
			bar:SetScroll(scroll)
		end
		if sameValues(context.models,models) and sameValues(priorValues,visibleValues) then return end
		local view=currentView(context)
		local modelIndex
		for i,model in ipairs(models) do if model==view.model then modelIndex=i break end end
		context.models=models
		context.state.modelIndex=modelIndex or math.Clamp(selectedIndex,1,#models)
		if not modelIndex then
			context.state.skin,context.state.bodygroups,context.state.colors=skin,bodygroups,colors
		end
		buildCatalogue(context, modelIndex and view or nil)
		context.shell.rail:InvalidateLayout(true)
		context.shell.rail:GetVBar():SetScroll(view.rail)
		return
	end
	local initialView=lastView and lastView.wardrobe==wardrobe and lastView.character==characterID
		and lastView.model==models[selectedIndex] and lastView or nil
	mount({
		wardrobe = wardrobe, models = models, characterID = characterID, canAdmin = canAdmin,
		identity = PPChar.GetPlayerCharacterInfo(player), scale = player:GetModelScale(), editBodygroups = true, initialView=initialView,
		isCurrent = function()
			return IsValid(player) and player:Alive() and IsValid(wardrobe)
				and PPChar.ReadPlayerState(player, "PPChar_CharacterID", 0) == characterID
		end,
		state = {modelIndex = math.Clamp(selectedIndex, 1, #models), skin = skin,
			bodygroups = bodygroups, colors = colors},
	})
	PP_PlayInteractionSound("buttons/button14.wav")
end

net.Receive("ADC_PP_Wardrobe_Open", function()
	local wardrobe = net.ReadEntity()
	local characterID = net.ReadUInt(32)
	local models = {}
	for _ = 1, net.ReadUInt(8) do models[#models + 1] = net.ReadString() end
	local selectedIndex = net.ReadUInt(8)
	local skin = net.ReadUInt(8)
	local bodygroups = {}
	for _ = 1, net.ReadUInt(5) do bodygroups[net.ReadUInt(5)] = net.ReadUInt(5) end
	local canAdmin = net.ReadBool()
	local visibleValues = net.ReadTable() or {}
	local colors = PPChar.Uniform.ReadColors()
	openWardrobe(wardrobe, models, selectedIndex, skin, bodygroups, characterID, canAdmin, colors, visibleValues)
end)

net.Receive("PPChar_OutfitPresets", function()
	local entity, id, names, message = net.ReadEntity(), net.ReadUInt(32), net.ReadTable(), net.ReadString()
	if not IsValid(activeFrame) then return end
	local context = activeFrame.PP_WardrobeContext
	if entity ~= context.wardrobe or id ~= context.characterID then return end
	if PPChar.ReadPlayerState(LocalPlayer(), "PPChar_CharacterID", 0) ~= id then return end
	if pendingResult and pendingResult.context==context and pendingResult.preset and message~="" then
		pendingResult=nil
		context.pending=false
		context.shell.save:SetEnabled(context.ready)
	end
	local editor=context.presetEditor
	names=names or {}
	if not sameValues(editor.PPNames,names) then
		local name=editor.PPName
		local draft=name:GetValue()
		local before=editor.PPNames[editor.PPSlot] or ""
		editor:Refresh(names,true)
		if draft~=before and name:GetValue()~=draft then name:SetValue(draft) end
	end
	if message ~= "" then notification.AddLegacy(message, NOTIFY_GENERIC, 4) end
end)

net.Receive("ADC_PP_Wardrobe_Result", function()
	local success, message = net.ReadBool(), net.ReadString()
	notification.AddLegacy(message, success and NOTIFY_GENERIC or NOTIFY_ERROR, 4)
	PP_PlayInteractionSound(success and "buttons/button15.wav" or "buttons/button10.wav")
	local operation=pendingResult
	pendingResult=nil
	local context=operation and operation.context
	if not IsValid(activeFrame) or not context or activeFrame.PP_WardrobeContext~=context
		or UI.IsWindowClosing(activeFrame) or not context.isCurrent() then return end
	if success then activeFrame:Close() return end
	context.pending = false
	context.shell.save:SetEnabled(context.ready)
	context.shell.save:SetText("Valider")
end)

