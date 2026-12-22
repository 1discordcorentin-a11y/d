-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/client/cl_tablet_screen.lua
local A = PPAirSupport
local UI = PP.UI.Modern or PP.UI
local screen = {}
A.TabletScreen = screen

local enabled = CreateClientConVar("pp_tablet_embedded", "1", true, false)
local SCREEN_MATERIAL = "models/tablet_uav/tablet_uav_material/tablet_uav_screen/tablet_uav_screen"
local SCREEN_MODEL = "models/tablet_uav/c_tablet_uav.mdl"
local MATERIAL_INDEX = 1
local WIDTH, HEIGHT = 780, 414
local TARGET_WIDTH, TARGET_HEIGHT = 1024, 512
local POINTER_GAIN = .4
local sensitivity = CreateClientConVar("pp_tablet_sensitivity", "100", true, false,
	"Sensibilité du curseur de la tablette en pourcentage", 20, 300)
local FOCUS_DENSITY = 2
local PAINT_INTERVAL, DATA_INTERVAL, VIEW_GRACE = 1 / 144, .125, .32
local BOOT_DURATION, OFF_DURATION, FOCUS_DURATION = .43, .28, .24
local ROW_X, ROW_Y, ROW_WIDTH, ROW_HEIGHT, ROW_PITCH, ROW_COUNT = 24, 77, WIDTH - 48, 53, 58, 5
local BACK_Y, BACK_HEIGHT = 14, 35
local SCROLL_W, SCROLL_H = 18, (ROW_COUNT - 1) * ROW_PITCH + ROW_HEIGHT
local SCROLL_X = WIDTH - ROW_X - SCROLL_W
local SCROLLED_ROW_WIDTH = SCROLL_X - ROW_X - 6
local CATALOG_ROWS, ACTION_WIDTH, ACTION_STEP, ACTION_Y, ACTION_H = 4, 238, 247, 350, 42
local GEAR_X, GEAR_SIZE, BACK_W = WIDTH - 69, 45, 45
local MAP_X, MAP_Y, MAP_W, MAP_H = ROW_X, ROW_Y, ROW_WIDTH, 288
local mapLimits = A.AirTablet
local MAP = {
	pointHeight = mapLimits.PickHeight, near = 4, depth = 750, rtW = 512, rtH = 256,
	rise = 236, interval = 0.32, moveSqr = 16 * 16, retry = 1.15,
	sampleW = 9, sampleH = 7, ceilingMargin = 8, floorMargin = 24,
	localZoom = 315, roomScale = 2.45, minRoom = 150, maxRoom = 560,
	indoorHalfW = mapLimits.IndoorHalfWidth, outdoorHalfW = mapLimits.MapHalfWidth,
	zoomScales = {mapLimits.MinZoom, 0.75, 1, 1.5, 2}, zoomDefault = 3,
	zoomLabels = {"×0,5", "×0,75", "×1", "×1,5", "×2"},
	zoomPlusX = WIDTH - ROW_X - BACK_W, zoomMinusX = WIDTH - ROW_X - BACK_W * 2 - 6,
	offsets = {{0, 0}, {-0.42, 0}, {0.42, 0}, {0, -0.42}, {0, 0.42}},
	errorAt = 0,
}
local AIR_BUTTON_W, AIR_BUTTON_Y, AIR_ROTATION = 361, 356, 75
local PROJECT_INTERVAL, REQUEST_LIMIT = 1 / 15, 8
local ghost = {}
local BUILD_DISTANCE_SQR, BUILD_LIMIT = 1600 * 1600, 8
local CATALOG_PAGES = {VEHICLE = "Véhicules", MATERIAL = "Matériel"}
local CATALOG_ICONS = {
	obldrone_station = "tablet_equipment_repair_station",
	lvs_oblivion_drone = "tablet_equipment_drone_guard",
	lvs_fnd_turret_repair = "tablet_equipment_repair_station",
	pp_ammo_crate = "tablet_equipment_ammo_crate",
	drivable_wheelchair = "tablet_equipment_wheelchair",
	pp_tablet_zipline = "tablet_equipment_zipline",
	pp_tablet_barricade = "tablet_equipment_barricade",
	pp_tablet_jump_pad = "tablet_equipment_jump_pad",
	pp_tablet_heal_emitter = "tablet_equipment_heal",
	pp_tablet_kevlar_emitter = "tablet_equipment_kevlar",
	pp_tablet_medic_companion = "tablet_equipment_drone_medic",
	pp_tablet_maintenance_companion = "tablet_equipment_drone_repair",
	pp_tablet_aps = "tablet_equipment_trophy",
	pp_tablet_guardian = "tablet_equipment_guardian",
	pp_tablet_guard_companion = "tablet_equipment_drone_guard",
	pp_tablet_filter_companion = "tablet_equipment_drone_filter",
	pp_tablet_thermal_companion = "tablet_equipment_drone_thermal",
}
local CATALOG_DEFAULT_ICONS = {VEHICLE = "tablet_equipment_vehicle", MATERIAL = "tablet_equipment_supply"}
-- Même pictogramme dans la tablette et dans la fiche d'administration.
function A.CatalogIcon(item, group, kind, aircraft)
	local class = item and item.Class
	if group == "OFFENSIVE" then
		return kind == "ORBITAL" and "tablet_admin_satellite" or kind == "STRIKE" and "tablet_admin_area"
			or aircraft == "deathstalker" and "tablet_admin_heli" or "tablet_admin_plane"
	end
	local printing = A.Printing
	return printing and printing.Rotorcraft and printing.Rotorcraft[class] and "helicopter"
		or CATALOG_ICONS[class] or CATALOG_DEFAULT_ICONS[group] or "tablet_admin_supply"
end

-- Screen plane of c_tablet_uav in its idle pose (Source units, facing correction applied).
local FOCUS_PLANE = {
	angle = Angle(-20.757, -0.553, 1.698), center = Vector(24.083, 1.961, 7.023),
	width = 10.651, height = 5.811, idleCycle = 0
}
local palette = UI.Themes.tablet
local AMBER, WHITE, GRAY = palette.amber, palette.text, palette.secondary
local INK, ERROR_TINT = palette.background, palette.danger
function screen.Row(x, y, w, h, selected, disabled)
	return UI.OperationalRow(x, y, w, h, selected, disabled, palette)
end
local mapColors = UI.Themes.extra
local MAP_INK, MAP_GRID = palette.map, palette.grid
local MAP_TONE, MAP_TILE_GRID = mapColors.tone, mapColors.tiles
MAP.Feedback = {
	paused = "Rapprochez la tablette pour afficher la carte.",
	hardware = "Le rendu de la carte est indisponible sur ce client.",
	blocked = "Aucun point de vue dégagé ici. Déplacez-vous de quelques pas.",
	empty = "Aucun décor visible ici. Déplacez-vous de quelques pas.",
	waiting = "Préparation de la vue locale.",
}
local AXIS_UP, AXIS_DOWN = Vector(0, 0, 1), Vector(0, 0, -1)
local ANGLE_ZERO, MAP_ANGLE = Angle(0, 0, 0), Angle(90, 90, 0)
local devices = {}
local target, material, offMaterial, transform
local focusTarget, focusMaterial, focusTransform, textTransform
local triedFocus, paintedMaterial
local focusRoles = {
	worldTitle = "tabletFocusTitle", worldBody = "tabletFocusBody",
	worldCaption = "tabletFocusCaption", worldSmall = "tabletFocusSmall"
}
local textRuns, runCount, collecting = {}, 0, false
local mounted, drawing, painted
local nextPaint, lastView = 0, 0
local dirty, failed, swallowLeft, paintedPointer = true, false, false, false
local identity
local resumeWeapon
local request, ownSite, buildNext
local airPending
local buildViews, buildSerials = {}, {}
local mapRT, mapMaterial, mapOwner, mapDrawing, mapFailed

local function printing()
	local p = A.Printing
	if p and type(p.Project) == "function" and type(p.Confirm) == "function" then return p end
end

local function removeModel(view)
	if IsValid(view.model) then view.model:Remove() end
	view.model, view.pose, view.tint, view.scale = nil, nil, nil, nil
end

local function clearPlacement(state)
	local placement = state.placement
	if not placement then return end
	if ghost.ReleasePreview then ghost.ReleasePreview(placement) end
	state.placement = nil
	state.lowerExitAt = RealTime()
	if IsValid(placement.panel) then placement.panel:Remove() end
	removeModel(placement)
	if placement.firstAnchorView then removeModel(placement.firstAnchorView) end
	swallowLeft = swallowLeft or input.IsMouseDown(MOUSE_LEFT)
	dirty = true
end

local function pilotOwnsView(ply)
	return IsValid(ply) and ply:GetNWBool("PPAC130_Active", false)
end

local function consumeResumeClick(weapon)
	if not resumeWeapon or weapon ~= resumeWeapon then return end
	resumeWeapon = nil
	swallowLeft = input.IsMouseDown(MOUSE_LEFT)
end

local function weaponInView()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() or GetViewEntity() ~= ply
		or ply:ShouldDrawLocalPlayer() or pilotOwnsView(ply) then return end
	local weapon = ply:GetActiveWeapon()
	if IsValid(weapon) and weapon.PPTabletScreen and not A.IsTabletJailed(ply) and not A.IsTabletJammed(ply) then return weapon end
end

local function otherUI()
	return gui.IsGameUIVisible() or gui.IsConsoleVisible() or vgui.CursorVisible() or not system.HasFocus()
end

local function reducedMotion()
	return UI.ReducedMotion and UI.ReducedMotion()
end

local function duration(seconds)
	return reducedMotion() and .07 or seconds
end

local function poseAt(state, now)
	if not state.poseAt then return 0 end
	local time = math.Clamp((now - state.poseAt) / duration(FOCUS_DURATION), 0, 1)
	local amount = time * time * (3 - 2 * time)

	return Lerp(amount, state.poseFrom, state.focus and 1 or 0)
end

local function releaseIdlePose(state)
	local saved = state.idlePose
	if not saved then return end
	state.idlePose = nil
	local vm = saved.vm
	if not IsValid(vm) or string.lower(vm:GetModel() or "") ~= SCREEN_MODEL then return end
	if vm:GetPlaybackRate() == 0 then vm:SetPlaybackRate(saved.rate) end
	if vm:GetSequence() == saved.sequence and vm:GetCycle() == FOCUS_PLANE.idleCycle then
		vm:SetCycle(saved.cycle)
		vm:InvalidateBoneCache()
	end
end

local function stabilizeIdlePose(view)
	local vm, state = view.vm, view.state
	if not state.focus or otherUI() then releaseIdlePose(state) return end
	if not IsValid(vm) then return end
	local idle = view.idleSequence
	if idle == nil then
		idle = vm:LookupSequence("idle") or -1
		view.idleSequence = idle
	end
	if idle < 0 or vm:GetSequence() ~= idle then releaseIdlePose(state) return end
	local cycle, rate = vm:GetCycle(), vm:GetPlaybackRate()
	local saved = state.idlePose
	if not saved then
		state.idlePose = {vm = vm, sequence = idle, rate = rate, cycle = cycle}
	elseif rate ~= 0 then
		saved.rate = rate
	end
	if rate ~= 0 then vm:SetPlaybackRate(0) end
	if cycle ~= FOCUS_PLANE.idleCycle then
		vm:SetCycle(FOCUS_PLANE.idleCycle)
		vm:InvalidateBoneCache()
	end
end

local function setFocus(state, focused, immediate)
	if state.focus == focused and not immediate then return end
	local now = RealTime()
	state.poseFrom = immediate and 0 or poseAt(state, now)
	state.poseAt = now
	state.focus = focused
	state.scrollGrab = nil
	if not focused then releaseIdlePose(state) end
	if not focused and state.page and state.page.map then
		state.page.mapGrab, state.page.nextMapFrame = nil, nil
		state.page.mapEye, state.page.mapFrame, state.page.hoverPoint = nil, nil, nil
		if mapOwner == state.page then mapOwner = nil end
	end
	if focused then state.focusOffset = nil end
	state.left = input.IsMouseDown(MOUSE_LEFT)
	if IsValid(state.panel) then state.panel:Remove() end
	state.panel = focused and UI.OperationalInput(function() setFocus(state, false) end) or nil
	dirty = true
end

local function setDemand(state, needed)
	if state.needed == needed then return end
	state.needed = needed
	if state.demand then state.demand(needed) end
end

local function restoreMaterial()
	if not drawing then return end
	render.MaterialOverrideByIndex(MATERIAL_INDEX, nil)
	drawing = nil
end

local function unmount()
	restoreMaterial()
	local old = mounted
	mounted, painted = nil, nil
	if not old then return end
	clearPlacement(old.state)
	setFocus(old.state, false, true)
	setDemand(old.state, false)
end

local function screenMatrix(density, glyphs)
	local matrix = Matrix()
	matrix:SetTranslation(Vector(122 * density, 69 * density, 0))
	local scale = glyphs and 1 or density
	matrix:SetScale(Vector(782 / WIDTH * scale, 333 / HEIGHT * scale, 1))
	return matrix
end

-- Préparer la cible haute résolution avant la première interaction.
local function focusSurface()
	if triedFocus then return end
	triedFocus = true
	local w, h = TARGET_WIDTH * FOCUS_DENSITY, TARGET_HEIGHT * FOCUS_DENSITY
	if render.MaxTextureWidth() < w or render.MaxTextureHeight() < h then return end
	local rt = GetRenderTargetEx("pp_ui_tablet_panel_focus2x", w, h, RT_SIZE_NO_CHANGE,
		MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_RGBA8888)
	if not rt or rt:Width() ~= w or rt:Height() ~= h then return end
	local mat = CreateMaterial("pp_ui_tablet_panel_focus2x", "UnlitGeneric", {
		["$basetexture"] = rt:GetName(), ["$model"] = "1"
	})
	if mat:IsError() then return end
	mat:SetTexture("$basetexture", rt)
	for role, name in pairs(focusRoles) do
		local spec = UI.Type[role]
		UI.Type[name] = {spec[1] * FOCUS_DENSITY, spec[2], spec[3], true}
	end
	focusTarget, focusMaterial = rt, mat
	focusTransform, textTransform = screenMatrix(FOCUS_DENSITY), screenMatrix(FOCUS_DENSITY, true)
end

local function initialise()
	if target then return end
	target = GetRenderTargetEx("pp_ui_tablet_panel", TARGET_WIDTH, TARGET_HEIGHT, RT_SIZE_NO_CHANGE,
		MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_RGBA8888)
	material = CreateMaterial("pp_ui_tablet_panel", "UnlitGeneric", {
		["$basetexture"] = target:GetName(), ["$model"] = "1"
	})
	material:SetTexture("$basetexture", target)
	-- Source can ignore a zero tint; paint one dedicated black texture, never the active RT in standby.
	local black = GetRenderTargetEx("pp_ui_tablet_panel_off", 16, 16, RT_SIZE_NO_CHANGE,
		MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_RGBA8888)
	render.PushRenderTarget(black)
	render.Clear(0, 0, 0, 255)
	render.PopRenderTarget()
	offMaterial = CreateMaterial("pp_ui_tablet_panel_off", "UnlitGeneric", {
		["$basetexture"] = black:GetName(), ["$model"] = "1"
	})
	offMaterial:SetTexture("$basetexture", black)
	transform = screenMatrix(1)
end

-- Le décodage des deux atlas PNG peut bloquer le premier affichage.
-- Résoudre leurs sources pendant le chargement du module, avant la prise
-- en main. Les lignes qui partagent une feuille réutilisent le même cache.
if enabled:GetBool() and UI.PreloadIcon then
	UI.PreloadIcon("tablet_admin_plane")
	UI.PreloadIcon("tablet_equipment_vehicle")
	UI.PreloadIcon("tablet_admin_heli")
	UI.PreloadIcon("alert")
	UI.PreloadIcon("back")
end

hook.Add("InitPostEntity", "pp/tablet/warmup", function()
	if not enabled:GetBool() then return end
	timer.Simple(1, function()
		if failed or not enabled:GetBool() then return end
		focusSurface()
		for role, name in pairs(focusRoles) do
			UI.Font(role)
			if focusTarget then UI.Font(name) end
		end
	end)
end)

hook.Add("ShouldDisableLegs", "pp/tablet/first-person", function()
	if not enabled:GetBool() then return end
	local ply = LocalPlayer()
	local weapon = IsValid(ply) and ply:GetActiveWeapon()
	if IsValid(weapon) and weapon.PPTabletScreen and GetViewEntity() == ply then return true end
end)

local function mount(weapon, vm)
	if failed or not enabled:GetBool() or not IsValid(weapon) or not IsValid(vm)
		or string.lower(vm:GetModel() or "") ~= SCREEN_MODEL then return end
	if mounted and vm == mounted.vm and weapon == mounted.weapon then return mounted end
	local materials = vm:GetMaterials()
	if string.lower(materials[MATERIAL_INDEX + 1] or "") ~= SCREEN_MATERIAL then return end
	unmount()

	local state = devices[weapon]
	if not state then
		state = {phase = "off", focus = false, needed = false, x = WIDTH / 2, y = HEIGHT / 2, first = 1}
		devices[weapon] = state
	end
	state.nextRefresh = 0
	state.left, state.right = input.IsMouseDown(MOUSE_LEFT), input.IsMouseDown(MOUSE_RIGHT)
	consumeResumeClick(weapon)
	mounted = {vm = vm, weapon = weapon, state = state}
	nextPaint, dirty, lastView = 0, true, RealTime()

	return mounted
end

function screen.Attach(weapon, vm)
	if render.GetRenderTarget() ~= nil then return end
	restoreMaterial()
	if weapon ~= weaponInView() then return end
	local view = mount(weapon, vm)
	if not view then return end
	lastView = RealTime()
	stabilizeIdlePose(view)
	if not offMaterial then return end
	local lit = view.state.phase ~= "off" and painted == view.state
	render.MaterialOverrideByIndex(MATERIAL_INDEX, lit and paintedMaterial or offMaterial)
	drawing = view
end

function screen.FinishDraw(weapon, vm)
	if drawing and drawing.weapon == weapon and drawing.vm == vm and render.GetRenderTarget() == nil then
		restoreMaterial()
	end
end

local function viewedState()
	if not mounted or failed or not enabled:GetBool() or mounted.weapon ~= weaponInView()
		or RealTime() - lastView > VIEW_GRACE then return end

	return mounted.state
end

local function focusState()
	local state = viewedState()
	if state and state.focus and not otherUI() then return state end
end

local function focusOffset(state, weapon)
	local w, h = ScrW(), math.max(1, ScrH())
	local view = render.GetViewSetup()
	local fov = view and tonumber(view.fovviewmodel or view.viewmodelfov)
	if state.focusOffset and state.focusWidth == w and state.focusHeight == h and state.focusFov == fov then
		return state.focusOffset
	end
	state.focusFov = fov
	local aspect = w / h
	local halfTangent = fov and fov > 10 and fov < 150 and math.tan(math.rad(fov * .5))
	local baseFov = tonumber(weapon.ViewModelFOV) or 62
	halfTangent = halfTangent or math.tan(math.rad(baseFov * .5)) * (aspect * .75)
	local near = view and tonumber(view.znearviewmodel) or 1
	local distance = math.max(near + 1.7, FOCUS_PLANE.width / (2 * halfTangent * .82),
		FOCUS_PLANE.height * aspect / (2 * halfTangent * .76))
	-- LocalToWorld utilise l’axe Y gauche, contrairement à Angle:Right().
	local center = FOCUS_PLANE.center
	state.focusOffset = Vector(distance - center.x, -center.y, -center.z)
	state.focusWidth, state.focusHeight = w, h

	return state.focusOffset
end

function screen.ViewModelPose(weapon, oldPos, oldAng, pos, ang)
	if not mounted or weapon ~= mounted.weapon or not enabled:GetBool() or weapon ~= weaponInView() then return end
	local state, now = mounted.state, RealTime()
	local amount = poseAt(state, now)
	local lower = state.placement and 1
		or state.lowerExitAt and math.Clamp(1 - (now - state.lowerExitAt) / duration(0.18), 0, 1)
	if lower and lower > 0 then
		pos = pos - oldAng:Up() * (lower * 8)
		if amount <= 0 then return pos, ang end
	elseif amount <= 0 then return end

	-- Move only the first-person model, never the player camera or FOV.
	local close, closeAng = LocalToWorld(focusOffset(state, weapon), FOCUS_PLANE.angle, oldPos, oldAng)

	return LerpVector(amount, pos, close), LerpAngle(amount, ang, closeAng)
end

function screen.Close()
	if not mounted then return end
	clearPlacement(mounted.state)
	setFocus(mounted.state, false)
end

function screen.Release(weapon)
	if mounted and mounted.weapon == weapon then unmount() end
end

local function closePageCallback(page)
	if not page.closed then return end
	local closed = page.closed
	page.closed = nil
	closed()
end

local function clearPage(state)
	local page = state.page
	if not page then return end
	state.page, state.scrollGrab = nil, nil
	if mapOwner == page then mapOwner = nil end
	clearPlacement(state)
	closePageCallback(page)
end

function screen.Reset(weapon)
	screen.Release(weapon)
	if resumeWeapon == weapon then resumeWeapon = nil end
	local state = devices[weapon]
	devices[weapon] = nil
	if state then clearPage(state) end
end

local function resetAll()
	unmount()
	for weapon, state in pairs(devices) do
		devices[weapon] = nil
		clearPage(state)
	end
	request, ownSite, mapOwner = nil, nil, nil
	airPending, resumeWeapon = nil, nil
end

-- Existing HUD consumer: the weapon chooser is suppressed only while using the pointer.
function screen.IsOpen()
	return focusState() ~= nil
end

function screen.CoversGameplayHUD()
	local state = focusState()

	return state ~= nil and state.phase == "on"
end

function screen.OpenPage(title, provider, closed)
	local state = focusState()
	if not state or state.phase ~= "on" or state.page then return end
	local page = {title = title, provider = provider, closed = closed, device = state, first = state.first}
	state.page, state.rows, state.message, state.scrollGrab = page, nil, nil, nil
	state.first, state.nextRefresh, dirty = 1, 0, true

	return page
end

function screen.Back(page)
	local state = page and page.device or viewedState()
	if not state or not state.page or page and page ~= state.page then return false end
	if state.page.map or state.page.aircraft then
		local current = state.page
		state.first = current.airFirst or 1
		current.map, current.mapEye, current.mapFrame, mapOwner = nil, nil, nil, nil
		current.nextMapFrame, current.mapGrab = nil, nil
		current.airId, current.aircraft, current.airPick, current.airYaw = nil, nil, nil, nil
		current.airImmediate, current.airNotice, current.hoverPoint = nil, nil, nil
		current.airChoice, current.airSlate, current.mapVisibility = nil, nil, nil
		current.overlay, current.overlayLabel = nil, nil
		state.nextRefresh, dirty = 0, true

		return true
	end
	state.first = state.page.first
	clearPage(state)
	state.rows, state.message, state.nextRefresh, dirty = nil, nil, 0, true

	return true
end

function screen.Open(provider, demand, powerOff)
	local weapon = weaponInView()
	if not IsValid(weapon) then return false end
	local view = mount(weapon, LocalPlayer():GetViewModel())
	if not view then return false end
	local state = view.state
	if state.focus and state.phase ~= "off" or state.placement or request or swallowLeft or otherUI() then
		return true
	end

	local now = RealTime()
	state.provider, state.demand = provider, demand
	if state.phase == "off" or state.phase == "shutdown" then
		clearPage(state)
		state.phase, state.changedAt = "boot", now
		state.x, state.y = WIDTH / 2, HEIGHT / 2
		state.first, state.nextRefresh = 1, 0
		state.rows, state.options, state.message = nil, nil, nil
		state.feedback = nil
		setDemand(state, true)
	else
		state.phase, state.changedAt = "shutdown", now
		if state.page then closePageCallback(state.page) end
		setDemand(state, false)
		if powerOff then powerOff() end
	end
	dirty = true

	return true
end

local function tickPower(state, now)
	local elapsed = now - (state.changedAt or now)
	if state.phase == "boot" and elapsed >= duration(BOOT_DURATION) then
		state.phase, dirty = "on", true
	elseif state.phase == "shutdown" and elapsed >= duration(OFF_DURATION) then
		state.phase, dirty = "off", true
		clearPage(state)
		state.rows, state.options, state.message = nil, nil, nil
	end
end

local function sections(options)
	local function openCatalogue(key)
		local page = screen.OpenPage(CATALOG_PAGES[key], nil, function() end)
		if page then page.catalogue = key end
	end
	local function openAir()
		local page = screen.OpenPage("Soutien aérien", nil, function() end)
		if page then page.air = true end
	end
	local rows = {
		{"tablet_admin_plane", "Soutien aérien", "Choisir un appui disponible.", openAir},
		{"tablet_equipment_vehicle", "Véhicules", "Préparer un emplacement.", function() openCatalogue("VEHICLE") end},
		{"tablet_equipment_tools", "Matériel", "Sélectionner un équipement à imprimer.", function() openCatalogue("MATERIAL") end}
	}
	if options and options.alerts then
		rows[4] = {"alert", "Codes d’alerte", "Consulter et modifier le statut.", options.alerts}
	end

	return rows
end

local function timeLabel(seconds)
	return (string.format("%g", seconds):gsub("%.", ",")) .. " s"
end

local function priceLabel(price)
	return price > 0 and ((string.Comma(price):gsub(",", " ")) .. " PR") or "sans coût"
end

-- Cet appui n'est pas une entrée du catalogue et conserve son canal serveur.
local reinforcement = {
	Name = "Renfort héliporté",
	Description = "Deux soldats et un médecin rejoindront votre position.",
}
local function airChoice(id, immediate, caps)
	if caps == nil and A.GetClientCapabilities then caps = A.GetClientCapabilities() end
	if id == "reinforcements" then
		local reason
		local summary = "Confirmez l’envoi du renfort à votre position."
		if not caps or not caps.reinforcements then
			reason = caps and caps.reinforcementReason or "Renfort indisponible."
		elseif A.IsClientRestricted() then
			reason = "Tablette bloquée."
		elseif not A.IsStaffTablet(LocalPlayer()) then
			local index = A.ReinforcementStockID
			local stock = A.GetClientItemState(index)
			local wait = A.ItemWait(index, stock)
			if not stock.unlimited then
				summary = "Réserve " .. stock.stock .. "/" .. stock.maxStock .. " · Renfort à votre position."
				if stock.maxStock == 0 then reason = "Rupture de stock."
				elseif stock.stock == 0 then reason = "Réserve épuisée." end
			end
			if not reason and wait > 0 then reason = "Recharge · " .. timeLabel(wait) end
		end

		return {id = id, data = reinforcement, remote = true, cost = 0, reason = reason, summary = summary}
	end
	local data = A.CatalogByID and A.CatalogByID[id]
	if not data or data.DropType ~= "OFFENSIVE" or not caps or not caps.air
		or not caps.items or caps.items[id] ~= true then return nil, "Appui indisponible." end
	local service, ply = A.AirTablet, LocalPlayer()
	local remote = data.RemoteAircraft ~= nil
	local available = (remote and service and type(service.RequestAircraft) == "function"
		and caps.aircraft and caps.aircraft[id] == true) or (not remote and service
		and type(service.Confirm) == "function" and (not A.IsConfiguredClassAvailable or A.IsConfiguredClassAvailable(data)))
	immediate = not remote and immediate == true
	local staff = A.IsStaffTablet and A.IsStaffTablet(ply)
	local stock = A.GetClientItemState and A.GetClientItemState(id) or {}
	local count, max = tonumber(stock.stock) or 0, tonumber(stock.maxStock) or 0
	local wait = not staff and A.ItemWait(id, stock) or 0
	local restricted = A.IsClientRestricted and A.IsClientRestricted()
	local cost = A.GetDeliveryPrice and A.GetDeliveryPrice(immediate, false)
	if type(cost) ~= "number" or cost ~= cost or cost < 0 or cost >= math.huge then
		return nil, "Tarif indisponible."
	end
	local budget
	if cost > 0 then
		local hud = PP.HUD
		if hud and hud.GetSpendableRequisitionPoints then
			budget = hud.GetSpendableRequisitionPoints()
		else
			budget = ply:GetNWInt("PP_PR", 0)
		end
	end
	local unavailable = remote and "Appareil indisponible sur ce serveur." or "Indisponible sur ce serveur."
	if remote and not available and A.MW4Aircraft and A.MW4Aircraft.Available then
		local _, why = A.MW4Aircraft.Available(data.RemoteAircraft)
		if isstring(why) and why ~= "" then unavailable = why end
	end
	local reason = not available and unavailable or restricted and "Tablette bloquée."
		or wait > 0 and ("Recharge · " .. timeLabel(wait))
		or not staff and max <= 0 and "Rupture de stock."
		or not staff and count <= 0 and "Réserve épuisée."
		or cost > 0 and type(budget) ~= "number" and "Solde en cours de chargement."
		or cost > 0 and cost > budget and "PR insuffisants."
	local summary = not staff and max > 0 and ("Réserve " .. count .. "/" .. max) or "Disponible"

	return {id = id, data = data, available = available, remote = remote, immediate = immediate,
		cost = cost, reason = reason, summary = summary}
end

local function openAirView(state, page, id, remote, choice)
	if not id then return end
	page.airFirst, page.airId, page.aircraft = state.first, id, remote and id or nil
	page.map, page.mapEye, page.mapFrame, page.mapRetry = not remote, nil, nil, 0
	page.zoomStep, page.nextMapFrame = MAP.zoomDefault, nil
	page.panX, page.panY, page.mapGrab, page.panRefresh = 0, 0, nil, nil
	page.airImmediate, page.airYaw, page.airPick = false, IsValid(LocalPlayer()) and LocalPlayer():EyeAngles().y or 0, nil
	page.airChoice, page.airNotice, page.hoverPoint, page.hoverNext = choice, nil, nil, 0
	page.mapVisibility, page.overlay, page.overlayLabel = nil, nil, nil
	state.rows, state.message, state.scrollGrab, state.nextRefresh, dirty = nil, nil, nil, 0, true
end

local function airRows(state, page)
	local options = state.options
	local rows = {}
	if options then
		local label = options.reinforcements and "Deux soldats et un médecin."
			or options.reinforcementReason or "Renfort indisponible pour ce personnage."
		local activate
		if options.reinforcements then
			local details = airChoice("reinforcements")
			label = details.reason or label
			activate = function()
				openAirView(state, page, "reinforcements", true, airChoice("reinforcements"))
			end
		end
		rows[#rows + 1] = {"tablet_admin_heli", reinforcement.Name, label, activate}
	end
	local caps = A.GetClientCapabilities and A.GetClientCapabilities()
	if not caps or not caps.air then return rows end
	for _, id in ipairs(A.CatalogIDs or {}) do
		local entry = airChoice(id, false, caps)
		if entry then
			local activate
			if entry.available then activate = function() openAirView(state, page, id, entry.remote, entry) end end
			local kind = entry.data.OffensiveType
			local icon = A.CatalogIcon(entry.data, "OFFENSIVE", kind, entry.data.RemoteAircraft)
			rows[#rows + 1] = {icon, entry.data.Name, entry.reason or entry.summary, activate}
		end
	end

	return rows
end

local function visibleItem(p, id, key, caps)
	local item = p.Item and p.Item(id)
	if not item or item.DropType ~= key or item.OffensiveType or not caps or not caps.items or not caps.items[id] then
		return
	end

	return item
end

local function catalogueRows(page, p, caps)
	if not p then return nil, "Fabrication indisponible." end
	if not caps then return nil, "Synchronisation des autorisations…" end
	if page.rows and page.source == A.CatalogByID and page.caps == caps then return page.rows, page.empty end
	local rows = {}
	for _, id in ipairs(A.CatalogIDs or {}) do
		local item = visibleItem(p, id, page.catalogue, caps)
		if item and (not A.IsConfiguredClassAvailable or A.IsConfiguredClassAvailable(item)) then
			local seconds = p.PrintSeconds and p.PrintSeconds(item, false)
			local icon = A.CatalogIcon(item, page.catalogue)
			rows[#rows + 1] = {icon, item.Name, seconds and ("Impression · " .. timeLabel(seconds))
				or "Durée indisponible.", nil, nil, true, id}
		end
	end
	page.rows, page.source, page.caps = rows, A.CatalogByID, caps
	page.empty = #rows == 0 and "Aucun article disponible dans cette catégorie." or nil

	return rows, page.empty
end

local function getPrintOptions(p, page, id, accelerated, horsReserve)
	local caps = A.GetClientCapabilities and A.GetClientCapabilities()
	local item = visibleItem(p, id, page.catalogue, caps)
	if not item or A.IsConfiguredClassAvailable and not A.IsConfiguredClassAvailable(item) then
		return nil, "Article indisponible."
	end
	local seconds = p.PrintSeconds and p.PrintSeconds(item, accelerated)
	if not seconds then return nil, "Durée indisponible." end
	local ply = LocalPlayer()
	local staff = A.IsStaffTablet and A.IsStaffTablet(ply)
	local stock = A.GetClientItemState and A.GetClientItemState(id) or {}
	local max = tonumber(stock.maxStock) or 0
	local count = tonumber(stock.stock) or 0
	local empty = not staff and max > 0 and count <= 0
	local outside = empty and horsReserve == true
	local cost = A.GetDeliveryPrice and A.GetDeliveryPrice(accelerated, outside)
	if type(cost) ~= "number" or cost ~= cost or cost < 0 or cost >= math.huge then
		return nil, "Tarif indisponible."
	end
	local wait = A.ItemWait(id, stock)
	local budget
	if cost > 0 then
		local hud = PP.HUD
		if hud and hud.GetSpendableRequisitionPoints then
			budget = hud.GetSpendableRequisitionPoints()
		else
			budget = ply:GetNWInt("PP_PR", 0)
		end
	end
	local restricted = A.IsClientRestricted and A.IsClientRestricted()
	local reason = restricted and "Tablette bloquée." or wait > 0 and ("Recharge · " .. timeLabel(wait))
		or not staff and max <= 0 and "Rupture de stock."
		or empty and not outside and "Réserve épuisée. Option hors réserve disponible."
		or cost > 0 and type(budget) ~= "number" and "Solde en cours de chargement."
		or cost > 0 and cost > budget and "PR insuffisants."
	if not reason and p.Shape then
		local shape, unavailable = p.Shape(id)
		if not shape then reason = unavailable or "Gabarit d'impression indisponible." end
	end
	local summary = timeLabel(seconds) .. "  ·  " .. priceLabel(cost)
	if not staff and max > 0 then summary = summary .. "  ·  Réserve " .. count .. "/" .. max end

	return {id = id, cost = cost, seconds = seconds, outside = outside, canOutside = empty,
		accelerated = accelerated == true, name = item.Name, summary = summary, reason = reason}
end

local function printFeedback(state, line, now, tint)
	state.feedback, state.feedbackUntil, state.feedbackTint = line, now + 5, tint or ERROR_TINT
	state.nextRefresh, dirty = 0, true
end

do
	local GHOST_MAX_MOVE_SQR, GHOST_MAX_RISE, GHOST_MAX_TURN = 24 * 24, 8, 24
	local GHOST_POSITION_EPSILON_SQR = 0.0001
	local UTILITY_PREVIEWS = {
		pp_tablet_zipline = true,
		pp_tablet_jump_pad = true,
		pp_tablet_barricade = true,
		pp_tablet_heal_emitter = true,
		pp_tablet_kevlar_emitter = true,
		pp_tablet_medic_companion = true,
		pp_tablet_maintenance_companion = true,
		pp_tablet_guard_companion = true,
		pp_tablet_filter_companion = true,
		pp_tablet_thermal_companion = true,
		lvs_fnd_turret_repair = true,
		pp_ammo_crate = true,
		drivable_wheelchair = true,
	}
	local TRANSPORT_PREVIEWS = {
		lvs_cr2_blackops_ltv = true,
		lvs_cr_asian_truck_opt3_mg = true,
		lvs_c1_vtol_cargo_h = true,
		lvs_c2_vtol_cargo = true,
	}

	local WIRE_ROOT = "models/props/finals_multidevice/"
	local WIRE_ASSETS = {
		pp_tablet_zipline = WIRE_ROOT .. "zipline_wire.mdl",
		pp_tablet_jump_pad = WIRE_ROOT .. "jump_pad_wire.mdl",
		pp_tablet_heal_emitter = WIRE_ROOT .. "healing_emitter_wire.mdl",
		pp_tablet_kevlar_emitter = WIRE_ROOT .. "healing_emitter_wire.mdl",
		pp_tablet_barricade = WIRE_ROOT .. "barricade_wire.mdl",
		pp_tablet_aps = WIRE_ROOT .. "aps_turret_wire.mdl",
		pp_tablet_guardian = WIRE_ROOT .. "guardian_turret_wire.mdl",
	}

	function ghost.UsesSmoothing(p, id)
		local item = p.Item(id)
		if not item then return false end
		if item.DropType == "MATERIAL" then return UTILITY_PREVIEWS[item.Class] == true end
		if item.DropType ~= "VEHICLE" or item.LVSLoadout then return false end

		return TRANSPORT_PREVIEWS[item.Class] == true
	end

	local function nearbyGhostPoints(a, b)
		return math.abs(a.z - b.z) <= GHOST_MAX_RISE and a:DistToSqr(b) <= GHOST_MAX_MOVE_SQR
	end

	local function nearbyGhostAngles(a, b)
		return math.abs(math.AngleDifference(a.p, b.p)) <= GHOST_MAX_TURN
			and math.abs(math.AngleDifference(a.y, b.y)) <= GHOST_MAX_TURN
			and math.abs(math.AngleDifference(a.r, b.r)) <= GHOST_MAX_TURN
	end

	local function nearbyGhostAnchors(a, b)
		return nearbyGhostPoints(a.foot, b.foot) and nearbyGhostAngles(a.ang, b.ang)
	end

	function ghost.IsNearby(a, b)
		if not a or not b or a.model ~= b.model or not nearbyGhostPoints(a.pos, b.pos) then return false end
		if math.abs(math.AngleDifference(a.yaw, b.yaw)) > GHOST_MAX_TURN then return false end
		if a.angles or b.angles then
			if not a.angles or not b.angles or not nearbyGhostAngles(a.angles, b.angles) then return false end
		end
		local zipA, zipB = a.zipPlacement, b.zipPlacement
		if zipA or zipB then
			return zipA and zipB and nearbyGhostAnchors(zipA.start, zipB.start)
				and nearbyGhostAnchors(zipA.finish, zipB.finish) or false
		end
		if a.zipStart or b.zipStart then return a.zipStart and b.zipStart and nearbyGhostPoints(a.zipStart, b.zipStart) end

		return true
	end

	local function lerpGhostAnchor(amount, a, b)
		return {
			foot = LerpVector(amount, a.foot, b.foot),
			pos = LerpVector(amount, a.pos, b.pos),
			ang = LerpAngle(amount, a.ang, b.ang),
			head = LerpVector(amount, a.head, b.head),
		}
	end

	local function lerpGhostPose(fraction, from, target)
		local appearance = {
			pos = LerpVector(fraction, from.pos, target.pos),
			modelPos = LerpVector(fraction, from.modelPos, target.modelPos),
			yaw = from.yaw + math.AngleDifference(target.yaw, from.yaw) * fraction,
			mins = LerpVector(fraction, from.mins, target.mins),
			maxs = LerpVector(fraction, from.maxs, target.maxs),
			model = target.model,
			class = target.class,
			scale = target.scale,
		}
		if target.angles then appearance.angles = LerpAngle(fraction, from.angles, target.angles) end
		if target.zipPlacement then
			appearance.zipPlacement = {
				start = lerpGhostAnchor(fraction, from.zipPlacement.start, target.zipPlacement.start),
				finish = lerpGhostAnchor(fraction, from.zipPlacement.finish, target.zipPlacement.finish),
			}
		elseif target.zipStart then
			appearance.zipStart = LerpVector(fraction, from.zipStart, target.zipStart)
		end

		return appearance
	end

	function ghost.RenderPose(placement, now)
		local frame = FrameNumber()
		if placement.renderFrame == frame then return placement.renderPose end
		local target, from = placement.display, placement.visualFrom
		local appearance = target
		if from and target and not reducedMotion() and now < placement.visualAt + PROJECT_INTERVAL then
			local fraction = math.Clamp((now - placement.visualAt) / PROJECT_INTERVAL, 0, 1)
			appearance = lerpGhostPose(fraction, from, target)
		else
			placement.visualFrom = nil
		end
		placement.renderFrame, placement.renderPose = frame, appearance

		return appearance
	end

	local function ghostAnchorMoved(a, b)
		return a.head:DistToSqr(b.head) > GHOST_POSITION_EPSILON_SQR
			or a.pos:DistToSqr(b.pos) > GHOST_POSITION_EPSILON_SQR
			or a.ang ~= b.ang
	end

	local function ghostPoseMoved(a, b)
		if a.modelPos:DistToSqr(b.modelPos) > GHOST_POSITION_EPSILON_SQR then return true end
		if a.yaw ~= b.yaw or a.angles ~= b.angles then return true end
		local zip = b.zipPlacement
		if zip then
			return ghostAnchorMoved(a.zipPlacement.start, zip.start)
				or ghostAnchorMoved(a.zipPlacement.finish, zip.finish)
		end

		return b.zipStart ~= nil and a.zipStart:DistToSqr(b.zipStart) > GHOST_POSITION_EPSILON_SQR
	end

	function ghost.SetTarget(placement, pose, valid, now)
		local previous = placement.display
		local sameTarget = placement.valid == valid and ghost.IsNearby(previous, pose) and not ghostPoseMoved(previous, pose)
		if not sameTarget then
			local shown = placement.shown
			placement.visualAt, placement.visualFrom = now, nil
			-- Never interpolate authority or blend through a sudden change of plane or clearance.
			if placement.smoothPreview and placement.shownValid == valid and ghost.IsNearby(shown, pose) then
				if ghostPoseMoved(shown, pose) then placement.visualFrom = shown end
			end
		end
		placement.display, placement.valid, placement.renderFrame = pose, valid, nil
	end


	function ghost.WireAsset(p, id)
		local row = p.Item(id)
		local asset = row and row.DropType == "MATERIAL" and WIRE_ASSETS[row.Class]
		if asset and file.Exists(asset, "GAME") then return asset end
	end
end

local function startPlacement(state, now, bonusOnly)
	local p, page = printing(), state.page
	if not p or not page or not page.selected or request or ownSite then return end
	local choice, why = getPrintOptions(p, page, page.selected, page.accelerated, page.outside)
	if not choice or choice.reason then printFeedback(state, why or choice.reason, now) return end
	setFocus(state, false)
	choice.bonusOnly = bonusOnly
	choice.readyAt, choice.nextPose = now + duration(FOCUS_DURATION), now
	choice.smoothPreview = ghost.UsesSmoothing(p, choice.id)
	choice.wireModel = ghost.WireAsset(p, choice.id)
	state.placement, state.feedback = choice, nil
	choice.panel = UI.OperationalInput(function() clearPlacement(state) end)
	state.left, dirty = true, true
end

local function tickPlacement(state, now, pressed)
	local p, placement = printing(), state.placement
	if not p then clearPlacement(state) return end
	if not pressed and now < placement.nextPose then return end
	local nextPose = placement.nextPose + PROJECT_INTERVAL
	placement.nextPose = nextPose > now and nextPose or now + PROJECT_INTERVAL
	local previous = placement.valid and placement.display
	local shown = placement.shownValid and placement.shown
	local rotation = placement.rotation or 0
	local elapsed = math.Clamp(now - (placement.lastRotation or now), 0, 0.15)
	placement.lastRotation = now
	if input.IsKeyDown(KEY_R) and not pressed then
		rotation = (rotation + elapsed * 75) % 360
		placement.rotation = rotation
	end
	local degrees = math.floor(rotation + 0.5) % 360
	local pose, why, invalid = p.Project(LocalPlayer(), placement.id, degrees)
	ghost.SetTarget(placement, pose or invalid, pose ~= nil, now)
	placement.hint = why or (now < (placement.adjustedUntil or 0) and "Emplacement déplacé. Confirmez à nouveau.")
		or (pose and pose.zip and "Clic gauche pour placer" or "Clic gauche pour placer   ·   Maintenir R pour tourner")
	if not pressed or not pose then return end
	local shifted = not previous or pose.pos:DistToSqr(previous.pos) > 24 * 24
	if placement.smoothPreview and not ghost.IsNearby(shown, pose) then shifted = true end
	if shifted then
		placement.adjustedUntil = now + 1.3
		placement.hint = "Emplacement déplacé. Confirmez à nouveau."
		return
	end
	local choice, reason = getPrintOptions(p, state.page, placement.id, placement.accelerated, placement.outside)
	if not choice or choice.reason or choice.cost ~= placement.cost or choice.outside ~= placement.outside
		or choice.seconds ~= placement.seconds then
		clearPlacement(state)
		printFeedback(state, reason or (choice and choice.reason) or "L’offre a changé. Vérifiez le tarif et la durée.", now)
		return
	end
	request = {state = state, id = placement.id, untilTime = now + REQUEST_LIMIT, at = CurTime(), pos = pose.pos}
	clearPlacement(state)
	if not p.Confirm(choice.id, choice.accelerated, choice.outside, pose.pos, degrees, placement.bonusOnly) then
		request = nil
		printFeedback(state, "Demande non envoyée. Réessayez.", now)
	end
end

local function rowsChanged(rows, previous)
	if not rows or not previous then return rows ~= previous end
	if #rows ~= #previous then return true end
	for index, row in ipairs(rows) do
		local old = previous[index]
		if row[1] ~= old[1] or row[2] ~= old[2] or row[3] ~= old[3] or (row[4] ~= nil) ~= (old[4] ~= nil)
			or row[5] ~= old[5] or row[6] ~= old[6] or row[7] ~= old[7] then return true end
	end

	return false
end

local function fitRowText(text, role, width)
	if UI.Measure(text, role) <= width then return text end
	local lines = UI.Wrap(text, role, width - UI.Measure("…", role))

	return (lines[1] or "") .. "…"
end

local function rowLimit(state)
	return state.page and state.page.catalogue and CATALOG_ROWS or ROW_COUNT
end

local function refreshRows(state, now)
	if now < (state.nextRefresh or 0) then return end
	state.nextRefresh = now + DATA_INTERVAL
	local rows, message
	local p = printing()
	if state.page and state.page.catalogue then
		local page = state.page
		local caps = A.GetClientCapabilities and A.GetClientCapabilities()
		rows, message = catalogueRows(page, p, caps)
		local choice, reason
		if p and page.selected then
			choice, reason = getPrintOptions(p, page, page.selected, page.accelerated, page.outside)
			if choice and page.outside and not choice.canOutside then page.outside = false end
		end
		page.choice, page.choiceReason = choice, reason
		local summary = choice and (choice.reason or choice.summary) or reason
		if page.lastSummary ~= summary then page.lastSummary, dirty = summary, true end
	elseif state.page and state.page.air then
		local page = state.page
		state.options = state.provider()
		if page.airId then
			local choice, reason = airChoice(page.airId, page.airImmediate)
			local slate = choice and (choice.reason or (priceLabel(choice.cost) .. choice.summary)) or reason
			if page.airSlate ~= slate then page.airSlate, dirty = slate, true end
			page.airChoice = choice
			if page.map then
				page.overlay, page.overlayLabel = MAP.OverlayInfo(choice and choice.data)
			end
		else
			rows = airRows(state, page)
		end
	elseif state.page then
		rows, message = state.page.provider()
	else
		state.options, message = state.provider()
		rows = state.options and sections(state.options)
	end
	local selected = state.page and (state.page.selected or state.page.airId)
	local timerLabel = A.RestockLabel(selected) or A.RestockLabel()
	if state.restock ~= timerLabel then state.restock, dirty = timerLabel, true end
	local limit = rowLimit(state)
	if rows ~= state.rows and rowsChanged(rows, state.rows) then
		dirty = true
		state.clippedRows = nil
		if rows then
			local width = (#rows > limit and SCROLL_X or (WIDTH - ROW_X)) - 110
			local clipped = {}
			for index, row in ipairs(rows) do
				clipped[index] = {
					fitRowText(row[2], "worldCaption", width),
					fitRowText(row[3] or "", "worldSmall", width)
				}
			end
			state.clippedRows = clipped
		end
	end
	if message ~= state.message then dirty = true end
	state.rows, state.message = rows, message
	if rows then state.first = math.Clamp(state.first, 1, math.max(1, #rows - limit + 1)) end
	if not rows or #rows <= limit or message then state.scrollGrab = nil end
end

local function within(x, y, left, top, w, h)
	return x >= left and y >= top and x < left + w and y < top + h
end

local function mapHeight(page)
	return page.airId and MAP.pointHeight or MAP_H
end

function MAP.ZoomControlAt(x, y)
	if within(x, y, MAP.zoomMinusX, BACK_Y, BACK_W, BACK_HEIGHT) then return "zoomMinus" end
	if within(x, y, MAP.zoomPlusX, BACK_Y, BACK_W, BACK_HEIGHT) then return "zoomPlus" end
end

function MAP.StepZoom(page, delta)
	local step = page.zoomStep or MAP.zoomDefault
	local nextStep = math.Clamp(step + delta, 1, #MAP.zoomScales)
	if nextStep == step then return end
	page.zoomStep, page.mapEye, page.mapRetry = nextStep, nil, 0
	page.nextMapFrame, page.mapGrab = nil, nil
	dirty = true
end

function MAP.SizeView(frame, page)
	local base = frame.indoor and MAP.indoorHalfW or MAP.outdoorHalfW
	frame.zoomStep = page.zoomStep or MAP.zoomDefault
	local halfW = base / MAP.zoomScales[frame.zoomStep]
	frame.halfW, frame.halfH = halfW, halfW * frame.height / MAP_W
end

function MAP.PresentFrame(page)
	if page.nextMapFrame then
		page.mapFrame, page.nextMapFrame, mapOwner = page.nextMapFrame, nil, page
	end
	if mapOwner == page then return page.mapFrame end
end

local function mapScreenPoint(frame, point)
	return MAP_X + ((point.x - frame.origin.x) / frame.halfW + 1) * MAP_W / 2,
		MAP_Y + (1 - (point.y - frame.origin.y) / frame.halfH) * frame.height / 2
end

local function mapGamePoint(page, x, y)
	local frame = mapOwner == page and page.mapFrame
	if not frame or not within(x, y, MAP_X, MAP_Y, MAP_W, frame.height) then return end
	local wx = frame.origin.x + (2 * (x - MAP_X) / MAP_W - 1) * frame.halfW
	local wy = frame.origin.y + (1 - 2 * (y - MAP_Y) / frame.height) * frame.halfH
	if frame.terrain then return mapLimits.TerrainAt(wx, wy, frame.origin.z - MAP.near) end
	local start = Vector(wx, wy, frame.origin.z - MAP.near)
	local tr = util.TraceLine({start = start, endpos = Vector(wx, wy, frame.origin.z - frame.depth),
		mask = MASK_SOLID_BRUSHONLY})
	if tr.Hit and not tr.StartSolid and not tr.AllSolid and not tr.HitSky and isvector(tr.HitPos) then return tr.HitPos end
end

function MAP.BeginPan(page, x, y)
	local frame = mapOwner == page and page.mapFrame
	if not frame or airPending then return end
	page.mapGrab = {x = x, y = y, dx = 0, dy = 0, fromX = frame.panX or 0, fromY = frame.panY or 0,
		scale = 2 * frame.halfW / MAP_W, limit = mapLimits.PanLimit(frame.indoor)}
end

function MAP.Drag(page, dx, dy)
	local grab = page.mapGrab
	grab.dx, grab.dy = grab.dx + dx, grab.dy + dy
	if not grab.moved and grab.dx ^ 2 + grab.dy ^ 2 < 25 then return end
	grab.moved = true
	local x = math.Clamp(grab.fromX - grab.dx * grab.scale, -grab.limit, grab.limit)
	local y = math.Clamp(grab.fromY + grab.dy * grab.scale, -grab.limit, grab.limit)
	if page.panX == x and page.panY == y then return end
	page.panX, page.panY, page.mapEye = x, y, nil
	page.hoverPoint, page.airNotice, page.panRefresh = nil, nil, true
	page.mapRetry = math.min(page.mapRetry, page.panNext or 0)
	dirty = true
end

local function selectedMapPoint(page)
	local frame = mapOwner == page and page.mapFrame
	if not frame or not page.airPick then return end
	local x, y = mapScreenPoint(frame, page.airPick)
	local pos = mapGamePoint(page, x, y)
	if pos and page.airPick:DistToSqr(pos) <= 16 then return pos end
end

local function airNotice(page, message, warning, now)
	page.airNotice, page.airWarning, page.airUntil = message, warning, now + 5.5
	dirty = true
end

local function confirmAir(page, now, bonusOnly)
	if airPending then return end
	local choice, why = airChoice(page.airId, page.airImmediate)
	if not choice or choice.reason then
		airNotice(page, why or choice.reason, true, now)
		return
	end
	if not page.airChoice or choice.cost ~= page.airChoice.cost then
		airNotice(page, "Le tarif a changé. Vérifiez le montant.", true, now)
		return
	end
	if choice.id == "reinforcements" then
		local options = page.device.provider()
		if options and options.reinforcements and options.reinforcements() then
			-- Le serveur annonce le résultat via AAS_Notify. Aucune validation locale.
			screen.Back(page)
		else
			airNotice(page, "Demande non envoyée.", true, now)
		end
		return
	end
	local service = A.AirTablet
	local point
	if not choice.remote then
		point = selectedMapPoint(page)
		if not point then airNotice(page, "Choisissez un point visible sur la carte.", true, now) return end
	end
	airPending = {page = page, id = choice.id, expires = now + 9}
	page.airNotice, dirty = nil, true
	local sent
	if choice.remote then
		sent = service.RequestAircraft(choice.id)
	else
		sent = service.Confirm(choice.id, point, math.floor(page.airYaw + .5) % 360, choice.immediate, bonusOnly)
	end
	if not sent then
		airPending = nil
		airNotice(page, "Demande non envoyée.", true, now)
	end
end

local function pointerVisible(state, now)
	return state.focus and state.phase == "on" and poseAt(state, now) >= .78
end

local function rowTop(slot)
	return ROW_Y + (slot - 1) * ROW_PITCH
end

local function scrollGeometry(state)
	local total = not state.message and state.rows and #state.rows or 0
	local limit = rowLimit(state)
	if total <= limit then return end
	local last = total - limit + 1
	local height = limit == ROW_COUNT and SCROLL_H or (limit - 1) * ROW_PITCH + ROW_HEIGHT
	local size = math.max(20, height * limit / total)
	local top = ROW_Y + (height - size) * (state.first - 1) / (last - 1)

	return last, size, top, height
end

local function scrollToPointer(state)
	local last, size, _, height = scrollGeometry(state)
	if not last then state.scrollGrab = nil return end
	local inset = math.min(state.scrollGrab, size)
	local fraction = math.Clamp((state.y - ROW_Y - inset) / (height - size), 0, 1)
	local first = math.floor(fraction * (last - 1) + .5) + 1
	if first == state.first then return end
	state.first, dirty = first, true
end

local function startScroll(state)
	local _, size, top = scrollGeometry(state)
	if not size then return end
	state.scrollGrab = state.y >= top and state.y < top + size and state.y - top or size * .5
	scrollToPointer(state)
	dirty = true
end

local function hit(state, now)
	if not pointerVisible(state, now) then return end
	local x, y = state.x, state.y
	local page = state.page
	if page and within(x, y, ROW_X, BACK_Y, BACK_W, BACK_HEIGHT) then return "back" end
	if not page and state.options and state.options.settings
		and within(x, y, GEAR_X, BACK_Y, GEAR_SIZE, BACK_HEIGHT) then return "settings" end
	if page and page.map and not state.message then
		local control = MAP.ZoomControlAt(x, y)
		if control then return control end
	end
	if page and page.airId then
		if page.map and within(x, y, MAP_X, MAP_Y, MAP_W, mapHeight(page)) then return "mapPoint" end
		if page.map and within(x, y, ROW_X, AIR_BUTTON_Y, AIR_BUTTON_W, ACTION_H) then return "airImmediate" end
		if within(x, y, WIDTH - ROW_X - AIR_BUTTON_W, AIR_BUTTON_Y, AIR_BUTTON_W, ACTION_H) then return "airConfirm" end
	end
	if state.message or not state.rows then return end
	if page and page.catalogue and page.choice then
		for slot = 1, 3 do
			if within(x, y, ROW_X + (slot - 1) * ACTION_STEP, ACTION_Y, ACTION_WIDTH, ACTION_H) then
				if slot == 1 then return "accelerated" end
				if slot == 2 then return "outside" end

				return "place"
			end
		end
	end
	local scroll, _, _, height = scrollGeometry(state)
	if scroll and within(x, y, SCROLL_X, ROW_Y, SCROLL_W, height) then return "scroll" end
	local rowWidth = scroll and SCROLLED_ROW_WIDTH or ROW_WIDTH
	for slot = 1, rowLimit(state) do
		local index = state.first + slot - 1
		if not state.rows[index] then break end
		if within(x, y, ROW_X, rowTop(slot), rowWidth, ROW_HEIGHT) then return index end
	end
end

local function glyphScale(value)
	return value * .8
end

local function drawSurface(now)
	UI.OperationalPanel(2, 2, WIDTH - 4, HEIGHT - 4, "tablet")
	if reducedMotion() then return end
	local y = 15 + (now * .22 % 1) * (HEIGHT - 32)
	surface.SetDrawColor(AMBER.r, AMBER.g, AMBER.b, 30)
	surface.DrawLine(15, y, WIDTH - 15, y)
end

-- A single text pass per focused frame. Scaling old glyphs along with the panel would keep them blurry.
local function tabletText(value, role, x, y, color, ax, ay, width)
	if not collecting then
		if width then return UI.World.Text(value, role, x, y, width, color, true) end
		return UI.Text(value, role, x, y, color, ax, ay)
	end
	runCount = runCount + 1
	local run = textRuns[runCount]
	if not run then run = {} textRuns[runCount] = run end
	run.value, run.role, run.x, run.y = value, focusRoles[role], x * FOCUS_DENSITY, y * FOCUS_DENSITY
	run.color, run.ax, run.ay, run.width = color, ax, ay, width and width * FOCUS_DENSITY
end

local function drawFocusedText()
	for i = 1, runCount do
		local run = textRuns[i]
		if run.width then
			UI.World.Text(run.value, run.role, run.x, run.y, run.width, run.color, true)
		else
			UI.Text(run.value, run.role, run.x, run.y, run.color, run.ax, run.ay)
		end
	end
end

local function drawRows(state, hovered)
	local rows = state.rows or {}
	local track, size, thumbTop, height = scrollGeometry(state)
	local rowWidth = track and SCROLLED_ROW_WIDTH or ROW_WIDTH
	local page = state.page
	for slot = 1, rowLimit(state) do
		local index = state.first + slot - 1
		local row = rows[index]
		if not row then break end
		local top = rowTop(slot)
		local selected = (not state.scrollGrab and index == hovered)
			or (page and row[7] ~= nil and page.selected == row[7])
		if not page and slot == 4 then
			surface.SetDrawColor(AMBER.r, AMBER.g, AMBER.b, 130)
			surface.DrawLine(ROW_X, top - 4, ROW_X + rowWidth, top - 4)
		end
		local tint = screen.Row(ROW_X, top, rowWidth, ROW_HEIGHT, selected, not row[4] and not row[6])
		if row[1] == "alert" then
			UI.PaintAlertGlyph(38, top + 9, row[5] or AMBER, 255, glyphScale)
		else
			local icon = row[1]
			local size = 36
			UI.DrawIcon(icon, 53 - size / 2, top + 25 - size / 2, size,
				not row[4] and not row[6] and palette.muted or selected and palette.accent or palette.white)
		end
		local clipped = state.clippedRows and state.clippedRows[index]
		tabletText(clipped and clipped[1] or row[2], "worldCaption", 96, top + 3, tint)
		tabletText(clipped and clipped[2] or row[3] or "", "worldSmall", 96, top + 28,
			row[6] and not row[7] and AMBER or GRAY)
	end
	if not track then return end
	local activeTrack = hovered == "scroll" or state.scrollGrab ~= nil
	surface.SetDrawColor(AMBER.r, AMBER.g, AMBER.b, activeTrack and 98 or 64)
	surface.DrawRect(SCROLL_X + 2, ROW_Y, SCROLL_W - 4, height)
	surface.SetDrawColor(activeTrack and WHITE or AMBER)
	surface.DrawRect(SCROLL_X + 4, thumbTop, SCROLL_W - 8, size)
end

local function progress(site)
	local remaining = math.max(0, site.ends - (site.pausedAt or CurTime()))
	return math.Clamp(1 - remaining / math.max(.01, site.ends - site.started), 0, 1), remaining
end

local function progressLine(remaining)
	if ownSite and ownSite.pausedAt then
		if ownSite.pauseReason == 1 then return "Vérification de l’autorisation de livraison" end
		if ownSite.pauseReason == 3 then return "Impression terminée · En attente du porteur" end
		if ownSite.pauseReason == 2 then return "En pause  ·  Emplacement ou matériel indisponible" end

		return "En pause  ·  Dégagez la zone d’impression"
	end
	return remaining > 0 and ("Impression en cours  ·  " .. timeLabel(math.ceil(remaining))) or "Finalisation…"
end

local function drawProgress(x, y, w, fraction)
	local tint = ownSite and ownSite.pausedAt and (ownSite.pauseReason or 0) == 0 and ERROR_TINT or AMBER
	surface.SetDrawColor(tint.r, tint.g, tint.b, 64)
	surface.DrawRect(x, y, w, 3)
	surface.SetDrawColor(tint)
	surface.DrawRect(x, y, w * fraction, 3)
end

local function drawCatalogue(state, hovered)
	local page = state.page
	local choice = page.choice
	local line = state.feedback or (choice and (choice.reason or choice.summary)) or page.choiceReason
	local tint = state.feedback and state.feedbackTint or ((choice and choice.reason) or page.choiceReason)
		and ERROR_TINT or GRAY
	local fraction
	if ownSite then
		local remaining
		fraction, remaining = progress(ownSite)
		line, tint = progressLine(remaining), ownSite.pausedAt and (ownSite.pauseReason or 0) == 0 and ERROR_TINT or AMBER
	elseif request then
		line, tint = "Demande en cours de validation…", AMBER
	end
	tabletText(fitRowText(line or "Sélectionnez un article.", "worldSmall", ROW_WIDTH),
		"worldSmall", ROW_X, 317, tint)
	if fraction then drawProgress(ROW_X, 341, ROW_WIDTH, fraction) end
	if not choice then return end
	for slot = 1, 3 do
		local x = ROW_X + (slot - 1) * ACTION_STEP
		local key, label, active, disabled
		if slot == 1 then
			key, active = "accelerated", page.accelerated
			label = active and "Impression accélérée" or "Accélérer l’impression"
		elseif slot == 2 then
			key, active, disabled = "outside", page.outside, not choice.canOutside
			label = active and "Hors réserve : oui" or "Hors réserve"
		else
			key, label, disabled = "place", "Placer", choice.reason or request or ownSite
		end
		local color = screen.Row(x, ACTION_Y, ACTION_WIDTH, ACTION_H, active or (not disabled and hovered == key),
			disabled ~= nil and disabled ~= false)
		tabletText(label, "worldSmall", x + ACTION_WIDTH / 2, ACTION_Y + ACTION_H / 2, color,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

function MAP.Message(state, page)
	if not state.focus then return MAP.Feedback.paused end
	if mapFailed then return MAP.Feedback.hardware end

	return MAP.Feedback[page.mapVisibility] or MAP.Feedback.waiting
end

local function drawAirControls(state, page, hovered)
	local choice = page.airChoice
	local text = page.airNotice
	local color = page.airWarning and ERROR_TINT or AMBER
	if airPending then
		text, color = "Demande en cours de validation…", AMBER
	elseif not text and (not choice or choice.reason) then
		text, color = choice and choice.reason or "Appui indisponible.", ERROR_TINT
	elseif not text and page.map then
		if not page.mapFrame then
			text, color = MAP.Message(state, page), GRAY
		elseif page.airPick then
			text, color = (page.overlayLabel or "Repère") .. " · Maintenez R pour orienter.", GRAY
		else
			text, color = "Clic gauche pour placer · Maintenez et glissez pour déplacer la carte.", GRAY
		end
	elseif not text then
		text, color = choice.summary, GRAY
	end
	tabletText(fitRowText(text, "worldSmall", MAP_W), "worldSmall", ROW_X, 328, color)
	if not choice then return end
	if page.map then
		local immediatePrice = A.GetDeliveryPrice and A.GetDeliveryPrice(true, false) or 0
		local label = choice.immediate and "Appui immédiat activé" or "Appui immédiat"
		if type(immediatePrice) == "number" and immediatePrice > 0 then label = label .. " · " .. priceLabel(immediatePrice) end
		local tint = screen.Row(ROW_X, AIR_BUTTON_Y, AIR_BUTTON_W, ACTION_H,
			choice.immediate or hovered == "airImmediate", airPending ~= nil)
		tabletText(fitRowText(label, "worldSmall", AIR_BUTTON_W - 24), "worldSmall", ROW_X + AIR_BUTTON_W / 2,
			AIR_BUTTON_Y + ACTION_H / 2, tint, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	local buttonX = WIDTH - ROW_X - AIR_BUTTON_W
	local locked = airPending or choice.reason or page.map and (not page.airPick or not page.mapFrame)
	local tint = screen.Row(buttonX, AIR_BUTTON_Y, AIR_BUTTON_W, ACTION_H, not locked and hovered == "airConfirm",
		locked ~= nil and locked ~= false)
	tabletText(page.aircraft and "Demander" or "Confirmer l’appui", "worldSmall", buttonX + AIR_BUTTON_W / 2,
		AIR_BUTTON_Y + ACTION_H / 2, tint, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function MAP.OverlayInfo(data)
	if not data then return end
	local kind = data.OffensiveType
	local info = {data = data, kind = kind, rx = 0, ry = 0, count = 1, step = 0, start = 0}
	if kind == "STRIKE" then
		info.rx, info.ry = A.GetArtillerySpread(data, true)
		local cfg = KMAS and KMAS.Config or {}
		local profile = data.Class == "artillery_he" and cfg.artilleryHE or data.Class == "mortar_bomb_shell" and cfg.mortarHE
		local registered = scripted_ents.GetStored(data.Class or "")
		local entity = registered and registered.t or {}
		info.radius = math.max(0, tonumber(profile and profile.explosionRadius or entity.GasRadius or entity.explosionRadius) or 0)
		return info, info.radius > 0 and "Dispersion + effets possibles" or "Zone de dispersion"
	elseif kind == "ORBITAL" then
		info.radius = A.OrbitalRadius(data.RadiusMultiplier)
		return info, "Zone d’effet"
	elseif kind == "BOMB" then
		info.radius, info.blast, info.outer = A.BombRadii(data, data.BombClass ~= nil)
		return info, "Passage estimé"
	end
	return nil, "Repère seul"
end

-- Le passage finit à la limite du monde. Sa première marque ne coïncide
-- généralement pas avec le clic. L’altitude est celle de la colonne sélectionnée.
function MAP.ProjectRun(info, marker, yaw)
	if info.kind ~= "BOMB" then return true end
	if info.point ~= marker then
		info.point, info.yaw = Vector(marker), nil
		local clear, _, _, height = A.ValidateOpenSkyColumn(marker)
		info.clear = clear
		if not clear then return false end
		-- Approximation locale du décalage VPhysics, sur le plan de la sélection.
		-- Les collisions futures et les déplacements de props restent imprévisibles.
		local gravity = math.max(1, -physenv.GetGravity().z)
		info.drift = (math.sqrt(250 ^ 2 + 2 * gravity * math.max(0, height - 550)) - 250) / gravity
	end
	if not info.clear then return false end
	if info.yaw ~= yaw then
		info.yaw = yaw
		local fraction, speed, distance, duration, first = A.PlaneRoute(info.data, marker, Angle(0, yaw, 0):Forward())
		local count, delay = A.RunSchedule(info.data)
		info.count = distance >= 256 and math.min(count, math.floor(duration * (1 - first) / delay + 0.00001)) or 0
		info.step = speed * delay
		info.start = distance * (first - fraction) + info.step + speed * info.drift
	end
	return info.count > 0
end

do
	local material2D, geometry, model
	local translation, stretch, orientation = Vector(), Vector(1, 1, 1), Angle()
	local clipBoxes, cache = {}, {}
	local function buildOverlay(info, tint)
		if not material2D then
			material2D = CreateMaterial("pp_tablet_sector_overlay_v2", "UnlitGeneric", {
				["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
				["$translucent"] = "1", ["$nocull"] = "1", ["$ignorez"] = "1",
			})
			model = Matrix()
		end
		if geometry then geometry:Destroy() end
		geometry = Mesh(material2D)
		cache.rx, cache.ry, cache.radius = info.rx, info.ry, info.radius
		cache.step, cache.count, cache.blast, cache.outer = info.step, info.count, info.blast, info.outer
		cache.r, cache.g, cache.b = tint.r, tint.g, tint.b
		local position = Vector()
		local function vert(x, y, alpha)
			position.x, position.y = x, y
			mesh.Position(position)
			mesh.Color(tint.r, tint.g, tint.b, alpha)
			mesh.TexCoord(0, 0, 0)
			mesh.AdvanceVertex()
		end
		-- Le contour extérieur d’une ellipse élargie suit sa normale. Pour
		-- une série de disques, découper chaque disque aux demi-distances
		-- donne l’union sans multiplier l’opacité aux intersections.
		local tris = 0
		local function layer(emit, rx, ry, radius, fill, rim)
			if not radius or (radius <= 0 and rx <= 0) then return end
			local cut = radius > 0 and math.acos(math.min(1, info.step * 0.5 / radius)) or 0
			local half = info.step * 0.5
			local breadth = math.max(1, radius + ry)
			local inset = math.Clamp(25 / breadth, 0.008, 0.085)
			for index = 1, info.count do
				local cx = (index - 1) * info.step
				local a = index < info.count and cut or 0
				local b = math.pi - (index > 1 and cut or 0)
				local steps = math.max(3, math.ceil((b - a) * (info.count == 1 and 36 or 18) / math.pi))
				if not emit then
					tris = tris + steps * 6 + (a > 0 and 1 or 0) + (b < math.pi and 1 or 0)
					continue
				end
				local lastX, lastY, lastU, lastV
				-- Inclure le sommet exact même sur les petits arcs des disques superposés.
				local peak = math.Clamp(math.floor((math.pi * 0.5 - a) * steps / (b - a) + 0.5), 1, steps - 1)
				for i = 0, steps do
					local angle = i == peak and math.pi * 0.5 or a + (b - a) * i / steps
					local co, si = math.cos(angle), math.sin(angle)
					local base = math.max(1e-6, math.sqrt((rx * co) ^ 2 + (ry * si) ^ 2))
					local x, y = co * (rx * rx / base + radius), si * (ry * ry / base + radius)
					local u, v = x * (1 - inset), y * (1 - inset)
					if (i == 0 and a > 0) or (i == steps and b < math.pi) then
						u = i == 0 and half or -half
						vert(cx, 0, fill)
						vert(cx + u, v, fill)
						vert(cx + u, -v, fill)
					end
					if i > 0 then
						for sign = -1, 1, 2 do
							vert(cx, 0, fill)
							vert(cx + lastU, sign * lastV, fill)
							vert(cx + u, sign * v, fill)
							vert(cx + lastU, sign * lastV, fill)
							vert(cx + lastX, sign * lastY, rim)
							vert(cx + x, sign * y, rim)
							vert(cx + lastU, sign * lastV, fill)
							vert(cx + x, sign * y, rim)
							vert(cx + u, sign * v, fill)
						end
					end
					lastX, lastY, lastU, lastV = x, y, u, v
				end
			end
		end
		local function layers(emit)
			if info.kind == "STRIKE" then
				if info.radius > 0 then layer(emit, info.rx, info.ry, info.radius, 27, 207) end
				layer(emit, info.rx, info.ry, 0, 40, 235)
			else
				layer(emit, 0, 0, info.outer, 18, 163)
				layer(emit, 0, 0, info.blast, 21, 129)
				layer(emit, 0, 0, info.radius, 43, 232)
			end
		end
		layers(false)
		mesh.Begin(geometry, MATERIAL_TRIANGLES, tris)
		layers(true)
		mesh.End()
	end

	function MAP.DrawOverlay(page, x, y)
		local frame, info = page.mapFrame, page.overlay
		local point = page.airPick or page.hoverPoint
		if not frame or not info or not point then return end
		local rt = render.GetRenderTarget()
		if not rt then return end
		local width = rt:Width()
		local layout = width == TARGET_WIDTH * FOCUS_DENSITY and focusTransform or transform
		if not layout then return end
		local yaw = math.floor(page.airYaw + .5) % 360
		if not MAP.ProjectRun(info, point, yaw) then
			page.overlayLabel = info.clear and "Passage trop court" or "Ciel obstrué"
			return
		end
		if info.kind == "BOMB" then page.overlayLabel = "Passage estimé × " .. info.count end
		if info.radius <= 0 and info.rx <= 0 then return end
		local tint = mapColors.mark
		if not geometry or cache.rx ~= info.rx or cache.ry ~= info.ry or cache.radius ~= info.radius
			or cache.count ~= info.count or cache.step ~= info.step or cache.blast ~= info.blast or cache.outer ~= info.outer
			or cache.r ~= tint.r or cache.g ~= tint.g or cache.b ~= tint.b then
			buildOverlay(info, tint)
		end
		local clip = clipBoxes[width]
		if not clip or clip.height ~= frame.height then
			local o, s = layout:GetTranslation(), layout:GetScale()
			clip = {math.ceil(o.x + MAP_X * s.x), math.ceil(o.y + MAP_Y * s.y),
				math.floor(o.x + (MAP_X + MAP_W) * s.x), math.floor(o.y + (MAP_Y + frame.height) * s.y), height = frame.height}
			clipBoxes[width] = clip
		end
		local scale = MAP_W / (frame.halfW * 2)
		local heading = math.rad(yaw)
		translation.x = x + math.cos(heading) * info.start * scale
		translation.y = y - math.sin(heading) * info.start * scale
		orientation.y = -yaw
		stretch.x, stretch.y = scale, scale
		model:Identity()
		model:Rotate(orientation)
		model:Scale(stretch)
		model:SetTranslation(translation)
		render.SetScissorRect(clip[1], clip[2], clip[3], clip[4], true)
		render.SetMaterial(material2D)
		cam.PushModelMatrix(model, true)
		local ok, err = pcall(geometry.Draw, geometry)
		cam.PopModelMatrix()
		render.SetScissorRect(0, 0, 0, 0, false)
		if not ok then error(err, 0) end
	end
end

local function drawMapArrow(page, x, y)
	local heading = math.rad(math.floor(page.airYaw + .5) % 360)
	local dx, dy = math.cos(heading), -math.sin(heading)
	local length = 28
	if not within(x, y, MAP_X + length, MAP_Y + length, MAP_W - length * 2,
		mapHeight(page) - length * 2) then length = 0 end
	surface.SetDrawColor(INK)
	surface.DrawRect(x - 7, y - 7, 15, 15)
	surface.SetDrawColor(AMBER)
	surface.DrawOutlinedRect(x - 6, y - 6, 13, 13, 2)
	if length == 0 then return end
	local tipX, tipY = x + dx * length, y + dy * length
	surface.DrawLine(x + dx * 8, y + dy * 8, tipX, tipY)
	surface.DrawLine(tipX, tipY, tipX - dx * 8 + dy * 5, tipY - dy * 8 - dx * 5)
	surface.DrawLine(tipX, tipY, tipX - dx * 8 - dy * 5, tipY - dy * 8 + dx * 5)
end

function MAP.PaintTexture(height, boost)
	surface.SetDrawColor(WHITE)
	surface.SetMaterial(mapMaterial)
	-- The world renderer does not guarantee opaque alpha on a color target. Copy RGB as opaque UI pixels.
	render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD)
	local ok, err = pcall(surface.DrawTexturedRect, MAP_X, MAP_Y, MAP_W, height)
	if ok and boost then
		render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD)
		ok, err = pcall(surface.DrawTexturedRect, MAP_X, MAP_Y, MAP_W, height)
	end
	render.OverrideBlend(false)
	if not ok then error(err, 0) end
end

local function drawLocalMap(state, page, hovered)
	local frame = MAP.PresentFrame(page)
	local height = mapHeight(page)
	if frame then
		MAP.PaintTexture(height, frame.boost)
		if frame.tone > 0 then
			surface.SetDrawColor(MAP_TONE.r, MAP_TONE.g, MAP_TONE.b, frame.tone)
			surface.DrawRect(MAP_X, MAP_Y, MAP_W, height)
		end
		surface.SetDrawColor(MAP_TILE_GRID)
	else
		surface.SetDrawColor(MAP_INK)
		surface.DrawRect(MAP_X, MAP_Y, MAP_W, height)
		surface.SetDrawColor(MAP_GRID)
	end
	for x = MAP_X + 18, MAP_X + MAP_W - 10, 38 do surface.DrawLine(x, MAP_Y, x, MAP_Y + height) end
	for y = MAP_Y + 18, MAP_Y + height - 10, 38 do surface.DrawLine(MAP_X, y, MAP_X + MAP_W, y) end
	surface.SetDrawColor(AMBER.r, AMBER.g, AMBER.b, 104)
	surface.DrawOutlinedRect(MAP_X, MAP_Y, MAP_W, height)
	if frame then
		local x, y = mapScreenPoint(frame, LocalPlayer():GetPos())
		x = math.Clamp(x, MAP_X + 10, MAP_X + MAP_W - 70)
		y = math.Clamp(y, MAP_Y + 15, MAP_Y + height - 15)
		surface.SetDrawColor(INK)
		surface.DrawRect(x - 5, y - 5, 11, 11)
		surface.DrawRect(x + 13, y - 12, 57, 25)
		surface.SetDrawColor(AMBER)
		surface.DrawRect(x - 3, y - 3, 7, 7)
		tabletText("Vous", "worldSmall", x + 43, y, WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		local message = fitRowText(MAP.Message(state, page), "worldSmall", MAP_W - 28)
		tabletText(message, "worldSmall", MAP_X + MAP_W / 2, MAP_Y + height / 2,
			GRAY, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	local marker = frame and (page.airPick or page.hoverPoint)
	if marker then
		local mx, my = mapScreenPoint(frame, marker)
		MAP.DrawOverlay(page, mx, my)
		if within(mx, my, MAP_X + 7, MAP_Y + 7, MAP_W - 14, height - 14) then drawMapArrow(page, mx, my) end
	end
	drawAirControls(state, page, hovered)
end

local function drawAircraft(state, page, hovered)
	local choice = page.airChoice
	local heli = choice and (choice.data == reinforcement or choice.data.RemoteAircraft == "deathstalker")
	UI.DrawIcon(heli and "tablet_admin_heli" or "tablet_admin_plane", ROW_X + 14, 102, 62, palette.white)
	tabletText("Appui aérien", "worldBody", ROW_X + 94, 109, WHITE)
	local description = choice and choice.data.Description or "Appareil indisponible sur ce serveur."
	tabletText(description, "worldSmall", ROW_X + 94, 151, GRAY, nil, nil, ROW_WIDTH - 114)
	drawAirControls(state, page, hovered)
end

function MAP.DrawZoomButton(x, sign, hovered, disabled)
	local tint = screen.Row(x, BACK_Y, BACK_W, BACK_HEIGHT, hovered and not disabled, disabled)
	UI.DrawIcon("search", x + 5, BACK_Y + 7, 21, tint)
	tabletText(sign, "worldSmall", x + 34, BACK_Y + BACK_HEIGHT * 0.5, tint, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawTablet(state, now)
	surface.SetDrawColor(INK)
	surface.DrawRect(0, 0, WIDTH, HEIGHT)
	drawSurface(now)
	if state.phase == "boot" then
		local amount = math.Clamp((now - state.changedAt) / duration(BOOT_DURATION), 0, 1)
		UI.DrawIcon("tablet_admin_plane", WIDTH / 2 - 25, 122, 50, palette.white)
		tabletText("Initialisation", "worldBody", WIDTH / 2, 190, WHITE, TEXT_ALIGN_CENTER)
		surface.SetDrawColor(AMBER.r, AMBER.g, AMBER.b, 52)
		surface.DrawRect(WIDTH / 2 - 104, 242, 208, 4)
		surface.SetDrawColor(AMBER)
		surface.DrawRect(WIDTH / 2 - 104, 242, 208 * amount, 4)
		return
	end
	local hovered = hit(state, now)
	local page = state.page
	local title, titleWidth = "Tablette de terrain", WIDTH - 120
	if page then
		local data = page.airChoice and page.airChoice.data
		title = page.airId and (data and data.Name or "Appui indisponible") or page.title
		if page.map and not state.message then
			local step = page.zoomStep or MAP.zoomDefault
			local frame = page.nextMapFrame or page.mapFrame
			titleWidth = MAP.zoomMinusX - 84 - 78
			tabletText(MAP.zoomLabels[frame and frame.zoomStep or step], "worldSmall", MAP.zoomMinusX - 9, BACK_Y + BACK_HEIGHT * 0.5,
				GRAY, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			MAP.DrawZoomButton(MAP.zoomMinusX, "−", hovered == "zoomMinus", step <= 1)
			MAP.DrawZoomButton(MAP.zoomPlusX, "+", hovered == "zoomPlus", step >= #MAP.zoomScales)
		end
		local tint = screen.Row(ROW_X, BACK_Y, BACK_W, BACK_HEIGHT, hovered == "back")
		UI.Graphite.BackArrow(ROW_X + 10, BACK_Y + 5, 25, tint)
	elseif state.options and state.options.settings then
		local tint = screen.Row(GEAR_X, BACK_Y, GEAR_SIZE, BACK_HEIGHT, hovered == "settings")
		UI.DrawIcon("tablet_admin_settings", GEAR_X + 7, BACK_Y + 2, 31, tint)
	end
	if state.restock then
		local right = page and page.map and MAP.zoomMinusX - 93 or not page and state.options and state.options.settings and GEAR_X - 12 or WIDTH - ROW_X
		surface.SetFont(UI.Font("worldSmall"))
		local textWidth = surface.GetTextSize(state.restock)
		local left = page and 84 or ROW_X
		titleWidth = math.min(titleWidth, math.max(80, right - left - textWidth - 14))
		tabletText(state.restock, "worldSmall", right, BACK_Y + BACK_HEIGHT * .5, AMBER, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
	tabletText(fitRowText(title, "worldTitle", titleWidth), "worldTitle", page and 84 or ROW_X, 13, WHITE)
	surface.SetDrawColor(AMBER)
	surface.DrawLine(24, 64, WIDTH - 24, 64)
	if state.message then
		tabletText(state.message, "worldBody", 36, 174, GRAY, nil, nil, WIDTH - 72)
	elseif page and page.map then
		drawLocalMap(state, page, hovered)
	elseif page and page.aircraft then
		drawAircraft(state, page, hovered)
	else
		drawRows(state, hovered)
		if page and page.catalogue then drawCatalogue(state, hovered) end
	end
end

local function drawOverlay(state, now)
	if pointerVisible(state, now) then UI.DrawPointer(state.x, state.y, "arrow", 25) end
	if state.phase == "shutdown" then
		local alpha = math.Clamp((now - state.changedAt) / duration(OFF_DURATION), 0, 1)
		surface.SetDrawColor(0, 0, 0, 255 * alpha)
		surface.DrawRect(0, 0, WIDTH, HEIGHT)
	end
end

do
	local function prepareMap()
		if mapRT then return true end
		if render.MaxTextureWidth() < MAP.rtW or render.MaxTextureHeight() < MAP.rtH then return false end
		local rt = GetRenderTargetEx("pp_ui_tablet_local_map", MAP.rtW, MAP.rtH, RT_SIZE_NO_CHANGE,
			MATERIAL_RT_DEPTH_SEPARATE, 0, 0, IMAGE_FORMAT_RGBA8888)
		if not rt or rt:Width() ~= MAP.rtW or rt:Height() ~= MAP.rtH then return false end
		local mat = CreateMaterial("pp_ui_tablet_local_map_opaque", "UnlitGeneric", {
			["$basetexture"] = rt:GetName(), ["$vertexcolor"] = "1",
			["$vertexalpha"] = "0", ["$translucent"] = "0",
		})
		if mat:IsError() then return false end
		mat:SetTexture("$basetexture", rt)
		mapRT, mapMaterial = rt, mat

		return true
	end

	local function worldSurface(hit)
		return hit and hit.Hit and not hit.HitSky and not hit.StartSolid and not hit.AllSolid and isvector(hit.HitPos)
	end

	local function mapViewFor(ply, page, eye)
		local feet = ply:GetPos()
		-- Start in the player's own room, then keep the camera below a real ceiling, even in a short corridor.
		local probe = Vector(eye.x, eye.y, math.min(eye.z, feet.z + MAP.floorMargin))
		local up = util.TraceLine({start = probe, endpos = eye + AXIS_UP * MAP.rise, mask = MASK_SOLID_BRUSHONLY})
		if not up or up.StartSolid or up.AllSolid or not isvector(up.HitPos) then return end
		local origin = up.HitPos - AXIS_UP * MAP.ceilingMargin
		local roomHeight = origin.z - feet.z
		if roomHeight <= MAP.floorMargin or util.IsInWorld and not util.IsInWorld(origin) then return end

		local indoor = up.Hit and not up.HitSky
		local halfW, probeDepth = MAP.localZoom, MAP.rise + 132
		local depth = MAP.depth
		if indoor then
			halfW = math.min(halfW, math.Clamp(roomHeight * MAP.roomScale, MAP.minRoom, MAP.maxRoom))
			depth = math.min(depth, roomHeight + 112)
			probeDepth = math.min(probeDepth, roomHeight + 112)
		end
		local height = mapHeight(page)
		local shift = mapLimits.PanLimit(indoor)
		local panX = math.Clamp(page.panX or 0, -shift, shift)
		local panY = math.Clamp(page.panY or 0, -shift, shift)
		origin.x, origin.y = origin.x + panX, origin.y + panY
		if page.airId or not indoor then
			local ground, sky = mapLimits.TerrainAt(origin.x, origin.y, eye.z)
			if not ground then
				-- Une tentative de glisser hors de la carte ne doit pas faire
				-- disparaître la dernière image exploitable.
				if page.mapFrame then
					page.panX, page.panY = page.mapFrame.panX, page.mapFrame.panY

					return page.mapFrame
				end

				return
			end
			origin = sky
			depth, probeDepth = origin.z + 16384, origin.z + 16384
		end

		return {terrain = page.airId ~= nil or not indoor, origin = origin, panX = panX, panY = panY, halfW = halfW, halfH = halfW * MAP_H / MAP_W, depth = depth,
			probeDepth = probeDepth, height = height, indoor = indoor}
	end

	local function reachableMapSurface(frame)
		local origin = frame.origin
		for _, offset in ipairs(MAP.offsets) do
			local x = origin.x + offset[1] * frame.halfW
			local y = origin.y + offset[2] * frame.halfH
			local probe = util.TraceLine({
				start = Vector(x, y, origin.z - MAP.near),
				endpos = Vector(x, y, origin.z - frame.probeDepth),
				mask = MASK_SOLID_BRUSHONLY,
			})
			if worldSurface(probe) then return true end
		end

		return false
	end

	local function readMapTone()
		-- A successful RenderView can paint only a solid background. Check real pixels before marking the map usable.
		render.CapturePixels()
		local low, high, sum = 255, 0, 0
		for y = 1, MAP.sampleH do
			local row = math.floor((y - 0.5) * MAP.rtH / MAP.sampleH)
			for x = 1, MAP.sampleW do
				local col = math.floor((x - 0.5) * MAP.rtW / MAP.sampleW)
				local red, green, blue = render.ReadPixel(col, row)
				local luma = (red * 54 + green * 183 + blue * 19) / 256
				low, high = math.min(low, luma), math.max(high, luma)
				sum = sum + luma
			end
		end
		if high < 9 or high - low < 3 then return end
		local mean = sum / (MAP.sampleW * MAP.sampleH)

		return math.floor(math.Clamp((mean - 85) * 0.9, 0, 139)), mean < 46
	end

	local function paintWorldMap(frame)
		local origin = frame.origin
		render.Clear(0, 0, 0, 255, true, true)
		render.RenderView({
			origin = origin, angles = MAP_ANGLE, x = 0, y = 0, w = MAP.rtW, h = MAP.rtH,
			ortho = {left = -frame.halfW, right = frame.halfW, top = -frame.halfH, bottom = frame.halfH},
			drawhud = false, drawviewmodel = false, drawmonitors = false, drawviewer = false,
			dopostprocess = false, bloomtone = false, znear = MAP.near, zfar = frame.depth,
		})

		if frame.reuseTone then return frame.reuseTone, frame.reuseBoost end
		return readMapTone()
	end

	local function hideLocalMap(page, visibility, now)
		page.mapFrame, page.hoverPoint = nil, nil
		page.nextMapFrame = nil
		page.mapVisibility, page.mapRetry = visibility, now + MAP.retry
		mapOwner, dirty = nil, true
	end

	hook.Add("PostRender", "PP.AirSupport.TabletLocalMap", function()
		if mapDrawing or mapFailed or render.GetRenderTarget() ~= nil then return end
		local state = focusState()
		if not state or state.phase ~= "on" or not state.page or not state.page.map then return end
		local page, now = state.page, RealTime()
		if not pointerVisible(state, now) or now < page.mapRetry then return end
		local ply = LocalPlayer()
		local eye = ply:EyePos()
		if (page.mapFrame or page.nextMapFrame) and page.mapEye and page.mapEye:DistToSqr(eye) < MAP.moveSqr then return end
		page.mapEye, page.mapRetry = eye, now + MAP.interval
		local frame = mapViewFor(ply, page, eye)
		if not frame then hideLocalMap(page, "blocked", now) return end
		if frame == page.mapFrame then page.panRefresh = nil return end
		MAP.SizeView(frame, page)
		local last = page.mapFrame
		if (util.IsInWorld and not util.IsInWorld(frame.origin)) or not reachableMapSurface(frame) then
			if last and (frame.panX ~= 0 or frame.panY ~= 0) then
				page.panX, page.panY = last.panX, last.panY
				page.panRefresh, page.panNext = nil, now + .08
				return
			end
			if frame.panX ~= 0 or frame.panY ~= 0 then page.panX, page.panY, page.mapEye = 0, 0, nil end
			hideLocalMap(page, "empty", now)
			return
		end
		if page.panRefresh then
			page.panNext, page.panRefresh = now + .08, nil
			if last and page.mapGrab then
				-- Pas de relecture synchrone de la cible GPU pendant le glisser.
				frame.reuseTone, frame.reuseBoost = last.tone, last.boost
			end
		end
		if not prepareMap() then mapFailed, dirty = true, true return end

		mapDrawing = true
		render.PushRenderTarget(mapRT)
		cam.Start2D()
		local ok, tone, boost = pcall(paintWorldMap, frame)
		cam.End2D()
		render.PopRenderTarget()
		mapDrawing, dirty = false, true
		if ok and tone ~= nil then
			frame.tone, frame.boost = tone, boost
			page.nextMapFrame, page.mapVisibility = frame, nil
			return
		end
		if frame.panX ~= 0 or frame.panY ~= 0 then
			page.panX, page.panY, page.mapEye = 0, 0, nil
		end
		hideLocalMap(page, "empty", now)
		if not ok and now >= MAP.errorAt then
			MAP.errorAt = now + 15
			ErrorNoHaltWithStack(tone)
		end
	end)
end

do
	local model = "models/blr/mech/6legv3.mdl"
	-- Les 27 os du MDL brut n'ont pas la pose que le marcheur applique après apparition.
	local function buildSpiderBones(ent, count)
		local matrices = ent.PPTabletRestBones
		for i = 0, count - 1 do
			if matrices[i] then ent:SetBoneMatrix(i, matrices[i]) end
		end
	end

	function ghost.ApplyRestPose(ent, pose)
		if pose.model ~= model then return end
		local rig = SPIDERTANK
		if not rig or not rig.Bones or not rig.Legs then return end
		local matrices = ent.PPTabletRestBones
		if not matrices then
			-- Un client dont le modèle est manquant ou remplacé ne doit pas recevoir ces matrices.
			ent:SetupBones()
			for index, bone in pairs(rig.Bones) do
				if ent:GetBoneName(index) ~= bone.name then return end
			end
			matrices = {}
			ent.PPTabletRestBones = matrices
			ent:AddCallback("BuildBonePositions", buildSpiderBones)
			ent:SetRenderBounds(Vector(-154, -179, -102), Vector(219, 179, 174))
		end

		local ang = ent:GetAngles()
		local offset = scripted_ents.GetMember("lvs_spidertank_blackout", "SpawnNormalOffset") or 110
		local origin = pose.modelPos - ang:Up() * (offset + rig.Legs[1].F.z)
		ent:SetPos(origin)
		for index, bone in pairs(rig.Bones) do
			local pos, rotation = LocalToWorld(bone.pos, bone.ang, origin, ang)
			local matrix = matrices[index] or Matrix()
			matrix:SetTranslation(pos)
			matrix:SetAngles(rotation)
			matrices[index] = matrix
		end
		ent:InvalidateBoneCache()
		ent:SetupBones()
	end
end

local function ensureBuildModel(display, pose, tint)
	if display.source ~= pose.model then
		removeModel(display)
		display.source, display.tryAt = pose.model, 0
	end
	local entity = display.model
	if not IsValid(entity) then
		local now = RealTime()
		if now < display.tryAt then return end
		display.tryAt = now + 1
		entity = ClientsideModel(pose.model, RENDERGROUP_OTHER)
		if not IsValid(entity) then return end
		entity:SetNoDraw(true)
		entity:SetRenderMode(RENDERMODE_TRANSALPHA)
		-- Le même MDL peut servir à deux configurations différentes du catalogue.
		local groups = pose.class and scripted_ents.GetMember(pose.class, "PPDefaultBodygroups")
		if groups then
			for group, value in pairs(groups) do entity:SetBodygroup(group, value) end
		end
		if pose.skin and pose.skin > 0 and pose.skin < 3 and entity:SkinCount() == 3 then entity:SetSkin(pose.skin) end
		display.model, display.pose, display.tint, display.scale = entity, nil, nil, nil
	end
	if display.pose ~= pose then
		entity:SetPos(pose.modelPos)
		entity:SetAngles(pose.ang or pose.angles or Angle(0, pose.yaw, 0))
		if display.scale ~= pose.scale then
			display.scale = pose.scale
			entity:SetModelScale(pose.scale or 1, 0)
		end
		ghost.ApplyRestPose(entity, pose)
		display.pose = pose
	end
	if display.tint ~= tint then entity:SetColor(tint) display.tint = tint end

	return entity
end

do
	local BLUE, RED = Vector(), Vector()
	local CABLE_BLUE, CABLE_RED = UI.Themes.print.blue, UI.Themes.print.warning
	local function updateGhostColors()
		BLUE.x, BLUE.y, BLUE.z = CABLE_BLUE.r / 255, CABLE_BLUE.g / 255, CABLE_BLUE.b / 255
		RED.x, RED.y, RED.z = CABLE_RED.r / 255, CABLE_RED.g / 255, CABLE_RED.b / 255
	end
	updateGhostColors()
	hook.Add("PP.UI.ThemeChanged", "pp/tablet/print-colors", function(group)
		if group == "print" then updateGhostColors() end
	end)
	local BAND_SCALES = {1, 0.66, 0.33}
	local BAND_PERIOD, BAND_HEIGHT = 1.8, 0.30
	local BARRICADE_PREFIX = "models/props/finals_multidevice/barricade_panel_"
	local flatMaterial

	local function getModel(view, model, pos, ang, scale, class)
		local pose = view.previewPose or {}
		if pose.model ~= model or pose.modelPos ~= pos or pose.ang ~= ang or pose.scale ~= scale then
			pose = {model = model, modelPos = pos, ang = ang, scale = scale, class = class}
			view.previewPose = pose
		end
		local ent = ensureBuildModel(view, pose, WHITE)
		if IsValid(ent) and view.unshadowed ~= ent then
			ent:DrawShadow(false)
			view.unshadowed = ent
		end

		return ent
	end

	local function drawBand(ent, pos, ang, color)
		if reducedMotion() then return end
		local lo, hi = ent:GetModelBounds()
		if not lo or not hi then return end
		local height = math.max(1, hi.z - lo.z) * ent:GetModelScale()
		local half = math.max(1.5, height * BAND_HEIGHT) / 2
		local centre = lo.z * ent:GetModelScale() - half + (RealTime() / BAND_PERIOD % 1) * (height + half * 2)
		local up = ang:Up()
		local base = up:Dot(pos) + centre
		local clip = render.EnableClipping(true)
		render.SetColorModulation(color.x * 2 / 3, color.y * 2 / 3, color.z * 2 / 3)
		for _, slice in ipairs(BAND_SCALES) do
			render.PushCustomClipPlane(up, base - half * slice)
			render.PushCustomClipPlane(-up, -base - half * slice)
			local ok, why = pcall(ent.DrawModel, ent)
			render.PopCustomClipPlane()
			render.PopCustomClipPlane()
			if not ok then
				render.EnableClipping(clip)
				error(why, 0)
			end
		end
		render.EnableClipping(clip)
	end

	-- Roues visibles que LVS crée séparément de la caisse. Les essieux masqués
	-- de chenilles et les roues déjà incluses dans le modèle restent intacts.
	local wheelsets = {
		["models/sw/ground/jaguar/jaguar.mdl"] = {
			model="models/sw/ground/jaguar/wheel.mdl", x={74.42,-26,-93.2}, y=53, z=25.7,
		},
		["models/sw/ground/m1151/m1151.mdl"] = {
			model="models/sw/ground/m1151/wheel.mdl", x={74.15,-68.4}, y=43, z=20.8,
		},
	}
	local function wheelLayout(model)
		local set=wheelsets[model]
		if not set then return end
		if set.parts then return set.parts end
		if not file.Exists(set.model,"GAME") then return end
		local parts={}
		for _,x in ipairs(set.x) do
			for side=-1,1,2 do
				parts[#parts+1]={model=set.model,offset=Vector(x,set.y*side,set.z),ang=Angle(0,90*side,0)}
			end
		end
		set.parts=parts
		return parts
	end
	local function wheelPose(part,pos,ang,scale)
		return LocalToWorld(part.offset*(scale or 1),part.ang,pos,ang)
	end
	local function drawPart(view, model, wire, pos, ang, scale, color, barricade, class)
		view.body = view.body or {}
		view.wire = view.wire or {}
		local body = getModel(view.body, model, pos, ang, scale, class)
		local lines = wire and getModel(view.wire, wire, pos, ang, scale)
		local gain = IsValid(lines) and 0.176 or 0.32
		render.SetColorModulation(color.x * gain, color.y * gain, color.z * gain)
		render.MaterialOverride(flatMaterial)
		if IsValid(body) then body:DrawModel() end
		local wheels=wheelLayout(model)
		if wheels then
			view.wheels=view.wheels or {}
			for i,spec in ipairs(wheels) do
				local part=view.wheels[i] or {}
				view.wheels[i]=part
				local where,rotation=wheelPose(spec,pos,ang,scale)
				local wheel=getModel(part,spec.model,where,rotation,scale)
				if IsValid(wheel) then wheel:DrawModel() end
			end
		end
		if barricade then
			view.panels = view.panels or {}
			for i = 1, 5 do
				local panel = view.panels[i] or {}
				if not view.panels[i] then
					panel.path = BARRICADE_PREFIX .. i .. ".mdl"
					panel.mounted = file.Exists(panel.path, "GAME")
					view.panels[i] = panel
				end
				if panel.mounted then
					local ent = getModel(panel, panel.path, pos, ang, scale)
					if IsValid(ent) then ent:DrawModel() end
				end
			end
		end
		render.MaterialOverride(nil)
		if not IsValid(lines) then return end
		render.SetColorModulation(color.x, color.y, color.z)
		lines:DrawModel()
		drawBand(lines, pos, ang, color)
	end

	function ghost.ReleasePreview(placement)
		for _, view in ipairs(placement.previewParts or {}) do
			if view.body then removeModel(view.body) end
			if view.wire then removeModel(view.wire) end
			for _, panel in ipairs(view.panels or {}) do removeModel(panel) end
			if view.wheels then for _,wheel in ipairs(view.wheels) do removeModel(wheel) end end
		end
		placement.previewParts = nil
	end

	function ghost.HologramMaterial()
		if not flatMaterial then
			flatMaterial = CreateMaterial("pp_tablet_placement_hologram", "UnlitGeneric", {
				["$basetexture"] = "color/white", ["$additive"] = "1", ["$nocull"] = "1", ["$model"] = "1",
			})
		end

		return flatMaterial
	end

	local function drawPreview(placement, pose, color)
		ghost.HologramMaterial()
		placement.previewParts = placement.previewParts or {{}, {}}
		local views, wire = placement.previewParts, placement.wireModel
		local zip = pose.zipPlacement
		if zip then
			local first, last = zip.start, zip.finish
			drawPart(views[1], pose.model, wire, first.pos, first.ang, pose.scale, color)
			drawPart(views[2], pose.model, wire, last.pos, last.ang, pose.scale, color)
			render.DrawLine(first.head, last.head, placement.valid and CABLE_BLUE or CABLE_RED, true)
		else
			local model = pose.model
			local barricade = model == "models/props/finals_multidevice/barricade_base.mdl"
			drawPart(views[1], model, wire, pose.modelPos, pose.ang or pose.angles or Angle(0, pose.yaw, 0),
				pose.scale, color, barricade, pose.class)
		end
	end

	function ghost.Draw(placement)
		local pose = ghost.RenderPose(placement, RealTime())
		if pose then
			local red, green, blue = render.GetColorModulation()
			render.SuppressEngineLighting(true)
			local ok, why = pcall(drawPreview, placement, pose, placement.valid and BLUE or RED)
			render.MaterialOverride(nil)
			render.SetColorModulation(red, green, blue)
			render.SuppressEngineLighting(false)
			if not ok and not placement.previewError then
				placement.previewError = true
				ErrorNoHaltWithStack(why)
			end
		end
		placement.shown, placement.shownValid = pose, pose ~= nil and placement.valid
	end

	;(function()
		local function printGroup(pose, origin, angle, wire)
			local group = {parts = {}}
			local function part(model, skin, class)
				return {spec = {model = model, modelPos = origin, ang = angle, scale = pose.scale,
					skin = skin, class = class}}
			end
			group.parts[1] = part(pose.model, pose.skin, pose.class)
			local wheels=wheelLayout(pose.model)
			if wheels then
				for _,spec in ipairs(wheels) do
					local where,rotation=wheelPose(spec,origin,angle,pose.scale)
					group.parts[#group.parts+1]={spec={model=spec.model,modelPos=where,ang=rotation,scale=pose.scale}}
				end
			end
			if wire then group.wire = part(wire) end
			if pose.model == "models/props/finals_multidevice/barricade_base.mdl" then
				for i = 1, 5 do
					local path = BARRICADE_PREFIX .. i .. ".mdl"
					if file.Exists(path, "GAME") then group.parts[#group.parts + 1] = part(path, pose.skin) end
				end
			end

			return group
		end

		-- Project the actual render box onto world up, including pitch/roll, scale and model origin.
		-- Collision bounds are often much larger or smaller than the visible model (vehicles in particular).
		local function worldHeights(ent, spec)
			if ent.PPTabletRestBones then
				local lo, hi = ent:GetRenderBounds()
				local z = ent:GetPos().z

				return z + lo.z, z + hi.z
			end
			local lo, hi = ent:GetModelRenderBounds()
			if not lo or not hi or lo == hi then lo, hi = ent:GetModelBounds() end
			local x, y, z = spec.ang:Forward().z, -spec.ang:Right().z, spec.ang:Up().z
			local ax, bx, ay, by, az, bz = x * lo.x, x * hi.x, y * lo.y, y * hi.y, z * lo.z, z * hi.z
			local base, scale = spec.modelPos.z, spec.scale or 1
			local low = base + scale * (math.min(ax, bx) + math.min(ay, by) + math.min(az, bz))
			local high = base + scale * (math.max(ax, bx) + math.max(ay, by) + math.max(az, bz))

			return low, math.max(low + .01, high)
		end

		local function prepareGroup(group)
			local low, high = math.huge, -math.huge
			for _, part in ipairs(group.parts) do
				local ent = ensureBuildModel(part, part.spec, color_white)
				if IsValid(ent) then
					if part.measured ~= ent then
						part.low, part.high = worldHeights(ent, part.spec)
						ent:DrawShadow(false)
						ent:SetRenderMode(RENDERMODE_NORMAL)
						part.measured = ent
					end
					low, high = math.min(low, part.low), math.max(high, part.high)
				end
			end
			local wire = group.wire
			if wire then
				local ent = ensureBuildModel(wire, wire.spec, color_white)
				if IsValid(ent) and wire.unshadowed ~= ent then ent:DrawShadow(false) wire.unshadowed = ent end
			end

			return low, high
		end

		local function drawBodies(group)
			for _, part in ipairs(group.parts) do
				if IsValid(part.model) then part.model:DrawModel() end
			end
		end

		local function pushPlane(view, normal, distance)
			render.PushCustomClipPlane(normal, distance)
			view.printClips = view.printClips + 1
		end

		local function popPlane(view)
			render.PopCustomClipPlane()
			view.printClips = view.printClips - 1
		end

		local function printLayer(view, group, fraction, low, high)
			local level = Lerp(fraction, low, high)
			local partial = fraction > 0 and fraction < 1
			if fraction > 0 then
				if partial then pushPlane(view, AXIS_DOWN, -level) end
				render.MaterialOverride(nil)
				render.SetColorModulation(1, 1, 1)
				drawBodies(group)
				if partial then popPlane(view) end
			end
			if fraction >= 1 then return end
			-- The unprinted part stays in the same blue material as the accepted placement preview.
			if partial then pushPlane(view, AXIS_UP, level) end
			local lines = group.wire and group.wire.model
			local hasWire = IsValid(lines)
			local gain = hasWire and .176 or .32
			render.MaterialOverride(ghost.HologramMaterial())
			render.SetColorModulation(BLUE.x * gain, BLUE.y * gain, BLUE.z * gain)
			drawBodies(group)
			if hasWire then
				render.MaterialOverride(nil)
				render.SetColorModulation(BLUE.x, BLUE.y, BLUE.z)
				lines:DrawModel()
			end
			if partial then
				if not reducedMotion() then
					local thickness = math.Clamp((high - low) * .025, .7, 3.5)
					pushPlane(view, AXIS_DOWN, -(level + thickness))
					render.MaterialOverride(ghost.HologramMaterial())
					render.SetColorModulation(.22, .72, 1)
					drawBodies(group)
					popPlane(view)
				end
				popPlane(view)
			end
			render.MaterialOverride(nil)
		end

		local function drawConstruction(view, fraction)
			local pose, zip = view.appearance, view.appearance.zipPlacement
			if not view.printGroups then
				local p = printing()
				local wire = p and p.Item and ghost.WireAsset(p, view.site.id)
				if zip then
					view.printGroups = {
						printGroup(pose, zip.start.pos, zip.start.ang, wire),
						printGroup(pose, zip.finish.pos, zip.finish.ang, wire),
					}
				else
					local angle = pose.ang or pose.angles or Angle(0, pose.yaw, 0)
					view.printGroups = {printGroup(pose, pose.modelPos, angle, wire)}
				end
			end
			for _, group in ipairs(view.printGroups) do
				local low, high = prepareGroup(group)
				if low <= high then printLayer(view, group, fraction, low, high) end
			end
			if zip then
				local a, b = zip.start.head, zip.finish.head
				if a.z > b.z then a, b = b, a end
				local endPoint = LerpVector(fraction, a, b)
				render.SetColorModulation(1, 1, 1)
				if fraction < 1 then render.DrawLine(endPoint, b, CABLE_BLUE, true) end
				if fraction > 0 then
					if not view.cable then view.cable = Material("finals_zipline/zipline_rope") end
					if view.cable:IsError() then
						render.DrawLine(a, endPoint, color_white, true)
					else
						render.SetMaterial(view.cable)
						render.DrawBeam(a, endPoint, 1.5, 0, a:Distance(endPoint) / (1.5 * math.pi), color_white)
					end
				end
			end
		end

		function ghost.DrawBuildView(view, fraction)
			if not view.appearance or view.printError then return end
			local r, g, b = render.GetColorModulation()
			local blend, clipped = render.GetBlend(), render.EnableClipping(true)
			view.printClips = 0
			render.SetBlend(1)
			local ok, why = pcall(drawConstruction, view, math.Clamp(fraction, 0, 1))
			while view.printClips > 0 do popPlane(view) end
			render.EnableClipping(clipped)
			render.MaterialOverride(nil)
			render.SetColorModulation(r, g, b)
			render.SetBlend(blend)
			if not ok then
				view.printError = true
				ghost.RemoveBuildView(view)
				ErrorNoHaltWithStack(why)
			end
		end

		function ghost.RemoveBuildView(view, finished)
			ghost.ReleaseSound(view, finished)
			if not view.printGroups then return end
			for _, group in ipairs(view.printGroups) do
				for _, part in ipairs(group.parts) do removeModel(part) end
				if group.wire then removeModel(group.wire) end
			end
			view.printGroups = nil
		end
	end)()
end

local function clearBuildViews()
	for serial, view in pairs(buildViews) do
		ghost.RemoveBuildView(view)
		buildViews[serial] = nil
	end
	buildSerials, buildNext = {}, nil
end

do
	local amber, red = UI.Themes.print.amber, UI.Themes.print.danger
	local tape = CreateMaterial("pp_tablet_print_band_v2", "UnlitGeneric", {
		["$basetexture"] = "color/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
		["$translucent"] = "1", ["$nocull"] = "1", ["$additive"] = "1",
	})
	-- Un PNG dynamique ne se résout pas comme un chemin VTF dans CreateMaterial.
	local danger = Material("pp_ui/graphite/danger.png", "smooth mips nocull")
	local texture = not danger:IsError() and danger:GetTexture("$basetexture")
	if not texture or (texture.IsErrorTexture and texture:IsErrorTexture()) then danger = nil end
	local function textLabel(label, side, front, tint)
		local font = UI.Font("title")
		surface.SetFont(font)
		local w, h = surface.GetTextSize("DANGER")
		local scale = math.min(side.span * .80 / math.max(w, 1), 9 / math.max(h, 1))
		cam.Start3D2D(label.center, front and side.face or side.back, scale)
		draw.SimpleText("DANGER", font, 0, 0, tint, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
	local glow = Material("sprites/light_glow02_add")
	local fill, beam, ink, echo = Color(0,0,0), Color(0,0,0), Color(0,0,0), Color(0,0,0)
	local function shade(color, tint, alpha)
		color.r, color.g, color.b, color.a = tint.r, tint.g, tint.b, alpha
	end

	local function outline(zone)
		local a, b = zone.low, zone.high
		local z = a.z + 24
		local points = {Vector(a.x, a.y, z), Vector(b.x, a.y, z), Vector(b.x, b.y, z), Vector(a.x, b.y, z)}
		local sides = {}
		for n = 1, 4 do
			local left, right = points[n], points[n % 4 + 1]
			local delta = right - left
			local width = delta:Length()
			local count = math.Clamp(math.floor(width / 84 + 0.5), 1, 12)
			local cell = delta / count
			local span = math.min(76, width / count * 0.86)
			local across, rise = delta:GetNormalized() * (span / 2), AXIS_UP * (span / 6)
			local side = {
				left, right, right + AXIS_UP * 12, left + AXIS_UP * 12,
				base = left - AXIS_UP * 24, bottom = right - AXIS_UP * 24,
				topLeft = left + AXIS_UP * 22, topRight = right + AXIS_UP * 22,
				normal = Vector(delta.y, -delta.x, 0), labels = {},
				span = span, face = Angle(0, delta:Angle().y, 90), back = Angle(0, delta:Angle().y + 180, 90),
				scanA = Vector(left), scanB = Vector(right), shift = delta:GetNormalized() * 1.6 + AXIS_UP * 0.65,
			}
			for i = 1, count do
				local center = left + cell * (i - 0.5) + AXIS_UP * 6
				side.labels[i] = {center - across + rise, center + across + rise,
					center + across - rise, center - across - rise, center = center}
			end
			sides[n] = side
		end
		return sides
	end

	-- Un bit par face. Le ruban proche est testé contre le décor seul.
	-- Le ruban opposé est testé après le dépôt de la partie solide.
	local function visibleFaces(view, eye, frontPass)
		if not view.edges then
			view.edges = {}
			for _, zone in ipairs(A.Printing.WorkZones(view.appearance)) do
				view.edges[#view.edges + 1] = outline(zone)
			end
		end
		render.SetStencilEnable(true)
		render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
		render.SetStencilFailOperation(STENCILOPERATION_KEEP)
		render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
		render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
		render.SetStencilReferenceValue(255)
		render.OverrideDepthEnable(true, false)
		render.OverrideColorWriteEnable(true, false)
		render.OverrideAlphaWriteEnable(true, false)
		if tape and not tape:IsError() then render.SetMaterial(tape) else render.SetColorMaterial() end
		local mask = 1
		for _, sides in ipairs(view.edges) do
			for _, side in ipairs(sides) do
				side.mask = mask
				mask = mask * 2
				if frontPass then
					side.near = (eye - side[1]):Dot(side.normal) >= 0
				end
				if side.near ~= frontPass then continue end
				render.SetStencilWriteMask(side.mask)
				render.DrawQuad(side.base, side.bottom, side.topRight, side.topLeft, color_white)
			end
		end
		render.OverrideAlphaWriteEnable(false)
		render.OverrideColorWriteEnable(false)
		render.OverrideDepthEnable(false, false)
		render.SetStencilEnable(false)
	end

	local function perimeter(view)
		local now, paused = CurTime(), view.site.pausedAt and (view.site.pauseReason or 0) == 0
		local tint = paused and red or amber
		local animate = not reducedMotion()
		local phase = now + (view.site.serial or 0) * 0.37
		local flicker = animate and (0.91 + 0.055 * math.sin(phase * 9) + 0.035 * math.sin(phase * 27)) or 1
		local glitch = animate and (phase % 3.47 < 0.085 or (phase + 0.41) % 5.19 < 0.064)
		local detail = view.distance == nil or view.distance < 980 ^ 2
		shade(fill, tint, (paused and 77 or 45) * flicker)
		shade(beam, tint, 196 * flicker)
		shade(ink, tint, (glitch and 160 or 255) * flicker)
		shade(echo, tint, (glitch and 122 or 54) * flicker)
		for _, sides in ipairs(view.edges) do
			if tape and not tape:IsError() then render.SetMaterial(tape)
			else render.SetColorMaterial() end
			for index, side in ipairs(sides) do
				render.SetStencilTestMask(side.mask)
				local a, b, c, d = side[1], side[2], side[3], side[4]
				render.DrawQuad(a, b, c, d, fill)
				render.DrawBeam(a, b, 0.52, 0, 1, beam)
				render.DrawBeam(d, c, 0.52, 0, 1, beam)
				if detail then
					render.DrawBeam(side.base, d, 0.42, 0, 1, echo)
					render.DrawBeam(a, b, 2.8, 0, 1, fill)
					if animate then
						local height = a.z + ((phase * 0.62 + index * 0.25) % 1) * 12
						side.scanA.z, side.scanB.z = height, height
						render.DrawBeam(side.scanA, side.scanB, glitch and 1.05 or 0.25, 0, 1, echo)
					end
				end
			end
			if detail then
				render.SetMaterial(glow)
				for _, side in ipairs(sides) do
					render.SetStencilTestMask(side.mask)
					render.DrawSprite(side[1], 9, 9, beam)
				end
			end
			if danger then render.SetMaterial(danger) end
			for _, side in ipairs(sides) do
				render.SetStencilTestMask(side.mask)
				local front = side.near
				for _, label in ipairs(side.labels) do
					if not danger then textLabel(label, side, front, ink) continue end
					-- Lisible depuis les deux côtés du ruban, même en pause.
					local a, b, c, d = label[1], label[2], label[3], label[4]
					if not front then a, b, c, d = b, a, d, c end
					render.DrawQuad(a, b, c, d, ink)
					if glitch and detail then
						local offset = side.shift
						render.DrawQuad(a + offset, b + offset, c + offset, d + offset, echo)
					end
				end
			end
		end
	end

	local function paintSite(view, fraction)
		local eye = EyePos()
		visibleFaces(view, eye, true)
		ghost.DrawBuildView(view, fraction)
		visibleFaces(view, eye, false)
		render.SetStencilEnable(true)
		render.SetStencilWriteMask(0)
		render.SetStencilReferenceValue(255)
		render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
		render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
		render.SetStencilPassOperation(STENCILOPERATION_KEEP)
		render.OverrideDepthEnable(true, false)
		cam.IgnoreZ(true)
		perimeter(view)
	end

	function ghost.DrawSite(view, fraction)
		if not view.appearance or view.bandError then return end
		local ok, why = pcall(paintSite, view, fraction)
		cam.IgnoreZ(false)
		render.OverrideDepthEnable(false, false)
		render.OverrideAlphaWriteEnable(false)
		render.OverrideColorWriteEnable(false)
		render.SetStencilTestMask(255)
		render.SetStencilWriteMask(255)
		render.SetStencilReferenceValue(0)
		render.SetStencilEnable(false)
		if not ok then
			view.bandError = true
			ErrorNoHaltWithStack(why)
		end
	end
end


do
	local root = "pp_tablet/"
	local loop = "sound/" .. root .. "impression.wav"
	local hasLoop = file.Exists(loop, "GAME")
	local hasPause = file.Exists("sound/" .. root .. "suspension.wav", "GAME")
	local hasEnd = file.Exists("sound/" .. root .. "termine.wav", "GAME")
	local function valid(channel)
		return channel and channel:IsValid()
	end
	function ghost.ReleaseSound(view, finished)
		if finished and view.audible then
			sound.Play(hasEnd and root .. "termine.wav" or "buttons/button14.wav", view.soundPos or view.site.pos, 71, 100, 0.6)
		end
		view.audioTicket, view.audible, view.soundPaused = nil, nil, nil
		if valid(view.channel) then view.channel:Stop() end
		view.channel = nil
	end
	function ghost.PrintSound(view)
		local now, site = CurTime(), view.site
		if not view.audible then return end
		if not site.pausedAt and now >= site.ends then
			if valid(view.channel) then view.channel:Pause() end
			return
		end
		if site.pausedAt then
			if view.soundPaused then return end
			if valid(view.channel) then view.channel:Pause() end
			if view.soundPaused == false then
				sound.Play(hasPause and root .. "suspension.wav" or "ambient/gas/steam2.wav", view.soundPos, 71, 100, 0.46)
			end
			view.soundPaused = true
			return
		end
		local resume = view.soundPaused
		view.soundPaused = false
		if valid(view.channel) then
			if resume then view.channel:Play() end
			return
		end
		if view.audioTicket then return end
		if not hasLoop or view.audioFailed then
			if not resume and now < (view.nextSound or 0) then return end
			view.nextSound = now + 1.24
			view.motorBeat = not view.motorBeat
			sound.Play(view.motorBeat and "ambient/machines/thumper_top.wav" or "ambient/energy/weld2.wav",
				view.soundPos, 67, view.motorBeat and 130 or 86, 0.3)
			return
		end
		-- PCM mono sans métadonnées de boucle. Le canal 3D assure la répétition.
		local ticket = {}
		view.audioTicket = ticket
		sound.PlayFile(loop, "3d noblock noplay", function(channel)
			if view.audioTicket ~= ticket then
				if valid(channel) then channel:Stop() end
				return
			end
			view.audioTicket = nil
			if not valid(channel) then view.audioFailed = true return end
			view.channel = channel
			channel:SetPos(view.soundPos)
			channel:Set3DFadeDistance(105, 1170)
			channel:SetVolume(0.39)
			channel:EnableLooping(true)
			-- Les impressions voisines ne démarrent pas toutes sur le même bruit de rail.
			local duration = channel:GetLength()
			if duration > 1 then
				local elapsed = math.max(0, CurTime() - (site.started or CurTime()))
				channel:SetTime((elapsed + (site.serial or 0) * 7.319) % duration)
			end
			if not site.pausedAt and CurTime() < site.ends then channel:Play() end
		end)
	end
end


local function closestSites(p, ply, now)
	if buildNext and now < buildNext then return end
	buildNext = now + .25
	local list, playerPos, gameTime = {}, ply:GetPos(), CurTime()
	for serial, site in pairs(p.Sites) do
		local distance = site.pos:DistToSqr(playerPos)
		if site.zipStart then distance = math.min(distance, site.zipStart:DistToSqr(playerPos)) end
		if distance <= BUILD_DISTANCE_SQR and (site.pausedAt or gameTime <= site.ends + .7) then
			list[#list + 1] = {serial = serial, site = site, distance = distance}
		end
	end
	table.sort(list, function(a, b) return a.distance < b.distance end)
	local chosen = {}
	for index = 1, math.min(BUILD_LIMIT, #list) do
		local entry = list[index]
		local view = buildViews[entry.serial]
		if not view or view.site ~= entry.site then
			if view then ghost.RemoveBuildView(view) end
			local site = entry.site
			local appearance = p.SiteAppearance(site.id, site.pos, site.yaw, site.surfaceNormal)
			if appearance and site.zipStart then
				appearance.zipPlacement = site.zipPlacement or p.DescribeZipSite and p.DescribeZipSite(site)
			end
			if appearance then
				appearance.zipStart = site.zipStart
				if appearance.class and scripted_ents.GetMember(appearance.class, "PPLVSLiveries") then
					appearance.skin = site.skin
				end
			end
			view = {site = site, appearance = appearance}
			buildViews[entry.serial] = view
		end
		view.distance = entry.distance
		if index <= 3 and entry.distance <= 1170 ^ 2 then
			local site = view.site
			local nearest = site.zipStart and site.zipStart:DistToSqr(playerPos) < site.pos:DistToSqr(playerPos)
				and site.zipStart or site.pos
			if nearest ~= view.soundPos and view.channel and view.channel:IsValid() then view.channel:SetPos(nearest) end
			view.audible, view.soundPos = true, nearest
			ghost.PrintSound(view)
		elseif view.audible then
			ghost.ReleaseSound(view)
		end
		chosen[entry.serial] = true
	end
	for serial, view in pairs(buildViews) do
		if not chosen[serial] then ghost.RemoveBuildView(view) buildViews[serial] = nil end
	end
	buildSerials = chosen
end

-- Les canaux doivent aussi être libérés si le rendu 3D est interrompu.
hook.Add("Think", "PP.AirSupport.TabletAudio", function()
	if buildNext and RealTime() < buildNext then return end
	local p, ply = A.Printing, LocalPlayer()
	if not p or not p.Sites or not IsValid(ply) then
		if next(buildViews) then clearBuildViews() end
		return
	end
	if next(p.Sites) or next(buildSerials) then closestSites(p, ply, RealTime()) end
end)

hook.Add("PostDrawTranslucentRenderables", "PP.AirSupport.TabletPrinting", function(depth, sky, sky3D)
	if depth or sky3D or (sky and sky3D == nil) or render.GetRenderTarget() ~= nil then return end
	local p = printing()
	if not p then return end
	local state = viewedState()
	if state and state.placement and not otherUI() then
		ghost.Draw(state.placement)
	end
	local ply = LocalPlayer()
	if not IsValid(ply) or not p.Sites or not p.SiteAppearance then return end
	if not next(p.Sites) and not next(buildSerials) then return end
	closestSites(p, ply, RealTime())
	for serial in pairs(buildSerials) do
		local site, view = p.Sites[serial], buildViews[serial]
		if site and view and site == view.site and (site.pausedAt or CurTime() <= site.ends + .7) then
			ghost.DrawSite(view, progress(site))
		end
	end
end)

hook.Add("PP_TabletPrintState", "PP.AirSupport.TabletPrinting", function(kind, site)
	dirty, buildNext = true, nil
	if kind == "update" then
		local view = buildViews[site.serial]
		if view then ghost.PrintSound(view) end
		if site.owner == LocalPlayer() and not ownSite then ownSite = site end
		return
	end
	if kind ~= "start" and buildViews[site.serial] then
		ghost.RemoveBuildView(buildViews[site.serial], kind == "done")
		buildViews[site.serial], buildSerials[site.serial] = nil, nil
	end
	if site.owner ~= LocalPlayer() then return end
	if kind == "start" then
		if not ownSite or site.started >= ownSite.started then ownSite = site end
		if request and request.id == site.id and site.started >= request.at - 1
			and site.pos:DistToSqr(request.pos) <= 24 * 24 then
			request.state.feedback, request = nil, nil
		end
	elseif ownSite and ownSite.serial == site.serial then
		ownSite = nil
		local state = viewedState()
		if state then
			local done = kind == "done"
			local label = done and "Impression terminée." or "Impression annulée."
			printFeedback(state, label, RealTime(), done and AMBER or ERROR_TINT)
		end
	end
end)

hook.Add("PP_TabletPrintRejected", "PP.AirSupport.TabletPrinting", function(id, why)
	if not request or request.id ~= id then return end
	printFeedback(request.state, type(why) == "string" and why or "Impression refusée.", RealTime())
	request = nil
end)

hook.Add("HUDPaint", "PP.AirSupport.TabletPrinting", function()
	local state = viewedState()
	if not state or state.phase ~= "on" or state.focus or otherUI() then return end
	local placement = state.placement
	local line, fraction, tint
	if placement then
		line = placement.hint or "Aperçu en cours…"
		tint = placement.valid and AMBER or ERROR_TINT
	elseif ownSite then
		local remaining
		fraction, remaining = progress(ownSite)
		line, tint = progressLine(remaining), ownSite.pausedAt and (ownSite.pauseReason or 0) == 0 and ERROR_TINT or AMBER
	elseif request then
		line, tint = "Demande en cours de validation…", AMBER
	elseif state.feedback then
		line, tint = state.feedback, state.feedbackTint
	end
	if not line then return end
	local w, y = math.min(ScrW() - 48, 490), math.floor(ScrH() * .64)
	local x = (ScrW() - w) * .5
	screen.Row(x, y, w, 44, false, false)
	UI.Text(fitRowText(line, "worldSmall", w - 24), "worldSmall", x + 12, y + 11, tint)
	if fraction then drawProgress(x + 12, y + 32, w - 24, fraction) end
end)

local function paintFrame(matrix, fn, state, now)
	cam.PushModelMatrix(matrix, true)
	local ok, err = pcall(fn, state, now)
	cam.PopModelMatrix()
	return ok, err
end

hook.Add("PreRender", "PP.AirSupport.TabletScreen", function()
	if render.GetRenderTarget() ~= nil then return end
	restoreMaterial()
	-- Allocate and clear the tablet textures before drawing the world, not inside the player's viewmodel pass.
	if not target then
		local ply = LocalPlayer()
		local weapon = IsValid(ply) and ply:GetActiveWeapon()
		if failed or not enabled:GetBool() or not IsValid(weapon) or not weapon.PPTabletScreen then return end
		initialise()
		if material:IsError() or offMaterial:IsError() then failed = true return end
	end
	local state = viewedState()
	if not state or state.phase == "off" then return end
	local now = RealTime()
	local pointer = pointerVisible(state, now)
	local changed = dirty or pointer ~= paintedPointer or state ~= painted
	if now < nextPaint or reducedMotion() and state.phase == "on" and not changed then return end
	-- Keep the phase of the cap through frame jitter without accumulating missed repaints.
	nextPaint = math.max(now, nextPaint + PAINT_INTERVAL)
	if state.focus then focusSurface() end
	local high = state.focus and focusTarget ~= nil
	local matrix = high and focusTransform or transform
	render.PushRenderTarget(high and focusTarget or target)
	cam.Start2D()
	local clipping = DisableClipping(true)
	render.Clear(0, 0, 0, 255)
	collecting, runCount = high, 0
	local ok, err = paintFrame(matrix, drawTablet, state, now)
	collecting = false
	if ok and runCount > 0 then ok, err = paintFrame(textTransform, drawFocusedText) end
	if ok and (pointer or state.phase == "shutdown") then ok, err = paintFrame(matrix, drawOverlay, state, now) end
	DisableClipping(clipping)
	cam.End2D()
	render.PopRenderTarget()
	if not ok then
		failed = true
		unmount()
		ErrorNoHaltWithStack(err)
		return
	end
	painted, dirty, paintedPointer = state, false, pointer
	paintedMaterial = high and focusMaterial or material
end)

hook.Add("PreDrawPlayerHands", "PP.AirSupport.TabletRestoreMaterial", function(_, vm, _, weapon)
	screen.FinishDraw(weapon, vm)
end)

local function activatePointer(state, now)
	swallowLeft = true
	local hitPart = hit(state, now)
	local page = state.page
	if hitPart == "back" then
		screen.Back()
	elseif hitPart == "settings" then
		state.options.settings()
	elseif hitPart == "scroll" then
		startScroll(state)
	elseif hitPart == "zoomMinus" or hitPart == "zoomPlus" then
		MAP.StepZoom(page, hitPart == "zoomPlus" and 1 or -1)
	elseif hitPart == "mapPoint" then
		MAP.BeginPan(page, state.x, state.y)
	elseif hitPart == "airImmediate" then
		if not airPending then
			page.airImmediate, page.airNotice, state.nextRefresh, dirty = not page.airImmediate, nil, 0, true
		end
	elseif hitPart == "airConfirm" or hitPart == "place" then
		local air = hitPart == "airConfirm"
		local choice = air and page.airChoice or page.choice
		if not choice or choice.reason then return end
		local id, cost = choice.id, choice.cost
		UI.ChoosePayment(cost, function(bonusOnly)
			if viewedState() ~= state or state.page ~= page or state.phase ~= "on" then return end
			local current = air and page.airChoice or page.choice
			if not current or current.id ~= id or current.cost ~= cost or current.reason then return end
			if air then confirmAir(page, RealTime(), bonusOnly)
			else startPlacement(state, RealTime(), bonusOnly) end
		end)
	elseif hitPart == "accelerated" then
		page.accelerated, state.feedback, state.nextRefresh, dirty = not page.accelerated, nil, 0, true
	elseif hitPart == "outside" then
		if page.choice.canOutside then
			page.outside, state.feedback, state.nextRefresh, dirty = not page.outside, nil, 0, true
		end
	elseif hitPart then
		local row = state.rows[hitPart]
		if row[4] then
			row[4]()
		elseif page and page.catalogue and row[7] then
			if page.selected ~= row[7] then page.accelerated, page.outside = false, false end
			page.selected, state.feedback, state.nextRefresh, dirty = row[7], nil, 0, true
		end
	end
end

function MAP.ReleasePan(state, now)
	local page = state.page
	local grab = page.mapGrab
	page.mapGrab = nil
	if grab.moved then
		page.mapEye, page.mapRetry, page.panRefresh = nil, 0, true
		return
	end
	if airPending or hit(state, now) ~= "mapPoint" then return end
	local point = mapGamePoint(page, grab.x, grab.y)
	page.airPick, page.airNotice, dirty = point, nil, true
	if not point then airNotice(page, "Point hors de portée ou sans surface visible.", true, now) end
end

local function tickAirView(state, now)
	local page = state.page
	if not page or not page.airId then return end
	if page.airNotice and now >= page.airUntil then page.airNotice, dirty = nil, true end
	if not page.map or not pointerVisible(state, now) or otherUI() or not page.mapFrame then return end
	if not airPending and input.IsKeyDown(KEY_R) then
		page.airYaw = (page.airYaw - RealFrameTime() * AIR_ROTATION) % 360
		dirty = true
	end
	if page.airPick or page.mapGrab or now < page.hoverNext then return end
	if page.hoverX == state.x and page.hoverY == state.y and page.hoverFrame == page.mapFrame then return end
	page.hoverNext, page.hoverX, page.hoverY = now + .05, state.x, state.y
	page.hoverPoint, page.hoverFrame = mapGamePoint(page, state.x, state.y), page.mapFrame
	dirty = true
end

hook.Add("pp/air-support/request-result", "PP.AirSupport.TabletScreen", function(id, served, message)
	if not airPending or airPending.id ~= id then return end
	local page = airPending.page
	airPending = nil
	if page.airId ~= id then dirty = true return end
	if served then page.airPick = nil end
	local status = type(message) == "string" and message ~= "" and message
		or (served and "Appui confirmé." or "Appui refusé.")
	airNotice(page, status, not served, RealTime())
end)

hook.Add("Think", "PP.AirSupport.TabletScreen", function()
	if swallowLeft and not input.IsMouseDown(MOUSE_LEFT) then swallowLeft = false end
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() or (next(devices) and A.IsTabletJailed(ply)) then
		if next(devices) then resetAll() end
		return
	end
	if pilotOwnsView(ply) or mounted and A.IsTabletJammed(ply) then
		if mounted then
			resumeWeapon = mounted.weapon
			unmount()
		end
		swallowLeft = false
	end
	local now = RealTime()
	if airPending and now >= airPending.expires then
		local page = airPending.page
		airPending = nil
		airNotice(page, "Réponse non reçue. Vérifiez le statut de l’appui.", true, now)
	end
	if request and now >= request.untilTime then
		printFeedback(request.state, "Réponse non reçue. Vérifiez le chantier avant de réessayer.", now)
		request = nil
	end
	if ownSite and not ownSite.pausedAt and CurTime() > ownSite.ends + 15 then
		ownSite, dirty = nil, true
		local state = viewedState()
		if state then printFeedback(state, "Résultat de l’impression non confirmé.", now) end
	end
	if not mounted then return end
	local state = viewedState()
	if not state then unmount() return end
	tickPower(state, now)
	local left, right = input.IsMouseDown(MOUSE_LEFT), input.IsMouseDown(MOUSE_RIGHT)
	if state.scrollGrab and not left then state.scrollGrab, dirty = nil, true end
	if state.feedback and now >= state.feedbackUntil then state.feedback, dirty = nil, true end
	if ownSite and state.page and state.page.catalogue then
		local step = math.floor(CurTime() * 4)
		if state.progressStep ~= step then state.progressStep, dirty = step, true end
	end
	if UI.IsChoosingPayment() then
		state.left, state.right = left, right
		return
	end
	if state.placement then
		if otherUI() then
			clearPlacement(state)
		elseif right and not state.right then
			clearPlacement(state)
			setFocus(state, true)
		else
			local clicked = left and not state.left and now >= state.placement.readyAt and not request
			tickPlacement(state, now, clicked)
		end
	elseif otherUI() then
		setFocus(state, false)
	else
		if right and not state.right then setFocus(state, not state.focus) end
		if state.page and state.page.mapGrab and not left then MAP.ReleasePan(state, now) end
		if left and not state.left and state.focus and state.phase == "on" then activatePointer(state, now) end
	end
	state.left, state.right = left, right
	local needed = state.phase == "boot" or state.phase == "on"
	if needed and not state.needed then setDemand(state, true) end
	if state.phase == "on" then
		refreshRows(state, now)
		tickAirView(state, now)
	end
end)

hook.Add("InputMouseApply", "PP.AirSupport.TabletPointer", function(cmd, dx, dy, angle)
	local state = focusState()
	if not state then return end
	if state.phase == "on" then
		local gain = POINTER_GAIN * sensitivity:GetInt() * 0.01
		local x = math.Clamp(state.x + dx * gain, 17, WIDTH - 24)
		local y = math.Clamp(state.y + dy * gain, 17, HEIGHT - 27)
		if x ~= state.x or y ~= state.y then dirty = true end
		state.x, state.y = x, y
		if state.page and state.page.mapGrab and input.IsMouseDown(MOUSE_LEFT) then
			MAP.Drag(state.page, dx * gain, dy * gain)
		elseif state.scrollGrab and input.IsMouseDown(MOUSE_LEFT) then
			scrollToPointer(state)
		end
	end
	cmd:SetViewAngles(angle)

	return true
end)

hook.Add("CreateMove", "PP.AirSupport.TabletInput", function(command)
	if pilotOwnsView(LocalPlayer()) then
		swallowLeft = false
		return
	end
	local state = viewedState()
	local left = input.IsMouseDown(MOUSE_LEFT)
	if not left then swallowLeft = false end
	if resumeWeapon then consumeResumeClick(weaponInView()) end
	if state and not otherUI() then
		command:RemoveKey(IN_ATTACK2)
		if state.focus and state.phase ~= "off" or state.placement or request then
			if left then swallowLeft = true end
			command:RemoveKey(IN_ATTACK)
		end
		if state.placement or state.focus and state.page and state.page.map and state.page.airId then
			command:RemoveKey(IN_RELOAD)
		end
	end
	if swallowLeft then command:RemoveKey(IN_ATTACK) end
end)

hook.Add("PlayerBindPress", "PP.AirSupport.TabletScroll", function(_, bind, pressed)
	local state = focusState()
	if not pressed or not state or not pointerVisible(state, RealTime()) then return end
	if state.page and state.page.map and state.page.airId and bind == "+reload" then return true end
	local last, _, _, height = scrollGeometry(state)
	if not last or not within(state.x, state.y, ROW_X, ROW_Y, ROW_WIDTH, height) then return end
	local delta = bind == "invnext" and 1 or bind == "invprev" and -1
	if not delta then return end
	if not state.scrollGrab then
		local first = math.Clamp(state.first + delta, 1, last)
		if first ~= state.first then state.first, dirty = first, true end
	end

	return true
end)

hook.Add("PPChar_IdentityUpdated", "PP.AirSupport.TabletIdentity", function(ply, current)
	if ply ~= LocalPlayer() then return end
	local key = tostring(current.id) .. ":" .. tostring(current.epoch) .. ":" .. tostring(current.selection)
	if identity and identity ~= key then resetAll() end
	identity = key
end)

gameevent.Listen("entity_killed")
hook.Add("entity_killed", "PP.AirSupport.TabletDeath", function(event)
	local ply = LocalPlayer()
	if IsValid(ply) and event.entindex_killed == ply:EntIndex() then resetAll() end
end)

hook.Add("PPChar_CharacterMenuOpened", "PP.AirSupport.TabletScreenClose", screen.Close)
hook.Add("PreCleanupMap", "PP.AirSupport.TabletScreenReset", resetAll)
hook.Add("ShutDown", "PP.AirSupport.TabletScreenReset", resetAll)
hook.Add("PreCleanupMap", "PP.AirSupport.TabletBuildsReset", clearBuildViews)
hook.Add("ShutDown", "PP.AirSupport.TabletBuildsReset", clearBuildViews)

return true

