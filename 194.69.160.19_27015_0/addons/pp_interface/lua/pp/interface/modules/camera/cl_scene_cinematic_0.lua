-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/camera/cl_scene_cinematic.lua
local HUD = PP.HUD
local G = PP.UI.Graphite
local PREVIEW_MESSAGE = "ADC_PP_SpawnPreview"
local PREVIEW_REFRESH = 2.4
local PREVIEW_TIMEOUT = 4.8
local PREVIEW_MIN_INTERVAL = .30
local previewPanel, previewID, previewOrigin, previewYaw, previewReceived
local previewPreset, transition
local FADE_OUT, FADE_IN = .14, .42
-- Wait briefly for the new PVS to settle, not for an impossible "all props loaded" flag.
local PVS_QUIET, PVS_LIMIT = .13, 1
local PVS_HOOK = "PP.HUD.CharacterPreviewTransit"
local nextPreview, previewToken = 0, 0
local lastPreviewRequest, previewAnswered = -math.huge, false
local SHOTS = {
	{ends = 13, radius = 138, height = 30, fov = 74},
	{ends = 26, radius = 72, height = 157, fov = 68},
	{ends = 44, radius = 165, height = 48, fov = 79},
}
local ORBIT_SECONDS = SHOTS[#SHOTS].ends
local TRANSITION_SECONDS = 3.2
local ALTERNATE_ANGLES = {60, -60, 120, -120, 180}
local ALTERNATE_INTERVAL = 0.30
local MINIMUM_DISTANCE = 42
local MINIMUM_BODY_DISTANCE = 34
local WALL_CLEARANCE = 2
local NEAR_PLANE = 3
local traceResult = {}
local hull = {mins = Vector(-7, -7, -7), maxs = Vector(7, 7, 7), mask = MASK_SOLID, output = traceResult}
local direction = Vector()
local wanted = Vector()
local cameraPosition = Vector()
local cameraAngle = Angle()
local view = {origin = cameraPosition, angles = cameraAngle, znear = NEAR_PLANE,
	drawhud = false, drawviewmodel = false, drawmonitors = true, dopostprocess = true}
local frameID, frameMode, currentMode, renderedFrame, renderingMode, faulted
local started, startYaw, nextSearch, alternateYaw, lastLength, lastYaw

local function endTransition()
	transition = nil
	hook.Remove("NotifyShouldTransmit", PVS_HOOK)
end

local function beginTransition(now, from)
	transition = {stage = from < 1 and "out" or "wait", alpha = from, from = from, start = now,
		quietUntil = now + PVS_QUIET, deadline = now + PVS_LIMIT, frames = 0}
	hook.Add("NotifyShouldTransmit", PVS_HOOK, function(ent, transmitting)
		local t = transition
		if t and transmitting and IsValid(ent)
			and string.sub(ent:GetClass(), 1, 5) == "prop_" then
			local now = RealTime()
			if t.stage == "in" and now < t.deadline and t.alpha > .2 then
				-- Stretch the current opacity instead of flashing black again for a late PVS batch.
				t.pauseUntil = math.min(t.deadline, now + PVS_QUIET)
			end
			t.quietUntil = now + PVS_QUIET
		end
	end)
end

local function ease(t)
	t = math.Clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

local function closeSpawnPreview()
	if previewID == nil then return end
	if util.NetworkStringToID(PREVIEW_MESSAGE) ~= 0 then
		net.Start(PREVIEW_MESSAGE)
		net.WriteBool(false)
		net.SendToServer()
	end
	previewPanel, previewID, previewOrigin, previewReceived = nil, nil, nil, nil
	previewAnswered, previewPreset = false, nil
	endTransition()
end

local function differentShot(origin, yaw, actual, angle)
	return not actual or origin:DistToSqr(actual) > .015625 or math.abs(math.AngleDifference(yaw, angle)) > .01
end

local function setSpawnShot(origin, yaw, now, acknowledged)
	local t = transition
	if not t and differentShot(origin, yaw, previewOrigin, previewYaw) then
		beginTransition(now, previewOrigin and 0 or 1)
		t = transition
	elseif t and t.stage == "in" and differentShot(origin, yaw, previewOrigin, previewYaw) then
		beginTransition(now, t.alpha)
		t = transition
	end
	if t and t.stage ~= "in" then
		t.origin, t.yaw, t.received = origin, yaw, now
		if acknowledged and not t.ack then t.ack, t.quietUntil = true, math.max(t.quietUntil, now + PVS_QUIET) end
	else
		previewOrigin, previewYaw, previewReceived = origin, yaw, now
	end
end

local function advanceTransition(now)
	local t = transition
	if not t then return end
	if t.stage == "out" then
		t.alpha = Lerp(ease((now - t.start) / FADE_OUT), t.from, 1)
		if t.alpha < 1 then return end
		t.stage = "wait"
	end
	if t.stage == "wait" then
		if not t.origin then
			previewOrigin, previewReceived, started = nil, nil, nil
			if now >= t.deadline then endTransition() end
			return
		end
		if differentShot(t.origin, t.yaw, previewOrigin, previewYaw) then started, t.frames = nil, 0 end
		previewOrigin, previewYaw, previewReceived = t.origin, t.yaw, t.received
		if now < t.deadline and (t.frames < 2 or not t.ack or now < t.quietUntil) then return end
		t.stage, t.last, t.elapsed = "in", now, 0
	end
	local resumesAt = math.max(t.last, t.pauseUntil or 0)
	t.elapsed = t.elapsed + math.max(0, now - resumesAt)
	t.last = now
	t.alpha = 1 - ease(t.elapsed / FADE_IN)
	if t.alpha <= 0 then endTransition() end
end

local function updateSpawnPreview(panel, id, preset)
	local now = RealTime()
	if panel ~= previewPanel or id ~= previewID then
		local previousAlpha = transition and transition.alpha or 0
		if panel ~= previewPanel then
			previewOrigin, previewReceived, started = nil, nil, nil
		end
		beginTransition(now, previewOrigin and previousAlpha or 1)
		previewPanel, previewID, previewAnswered, previewPreset = panel, id, false, nil
		previewToken = (previewToken + 1) % 65536
		nextPreview = math.max(now, lastPreviewRequest + PREVIEW_MIN_INTERVAL)
	end
	if not previewAnswered and preset and previewPreset ~= preset then
		previewPreset = preset
		setSpawnShot(preset.origin, preset.yaw, now)
	end
	if now < nextPreview or util.NetworkStringToID(PREVIEW_MESSAGE) == 0 then return end
	lastPreviewRequest = now
	nextPreview = now + (previewAnswered and PREVIEW_REFRESH or .6)
	net.Start(PREVIEW_MESSAGE)
	net.WriteBool(true)
	net.WriteUInt(id, 32)
	net.WriteUInt(previewToken, 16)
	net.SendToServer()
end

net.Receive(PREVIEW_MESSAGE, function()
	local id, token = net.ReadUInt(32), net.ReadUInt(16)
	if id ~= previewID or token ~= previewToken then return end
	local now = RealTime()
	previewAnswered = true
	nextPreview = now + PREVIEW_REFRESH
	if not net.ReadBool() then
		previewOrigin, previewReceived = nil, now
		endTransition()
		return
	end
	local origin, yaw = net.ReadVector(), net.ReadFloat()
	setSpawnShot(origin, yaw, now, true)
end)

local function canOrbit(ply)
	if not ply:Alive() or ply:GetViewEntity() ~= ply then return false end
	if PPChar.ReadPlayerState(ply, "PPChar_NoActiveCharacter", false) then return false end
	if ply:GetNWBool("PPAC130_Active", false) or ply:GetNWBool("ksus_plySatelCameraIsActive", false)
		or IsValid(ply:GetNWEntity("AAS_CurrentSatCam")) then return false end
	if PPReprint and PPReprint.IsPrinting and PPReprint.IsPrinting(ply) then return false end
	if PPAngelReturn and PPAngelReturn.IsActive and PPAngelReturn.IsActive(ply) then return false end
	if PP_SquadView and PP_SquadView.AudioPlayer and PP_SquadView.AudioPlayer(ply) then return false end
	if PPRaven and PPRaven.InDimension and PPRaven.InDimension(ply) then return false end
	return true
end

local function presentation(ply)
	if not IsValid(ply) or gui.IsGameUIVisible() or gui.IsConsoleVisible() then return end
	if PPIntroduction and PPIntroduction.IsActive and PPIntroduction.IsActive() then return end
	if BLACKWALL and BLACKWALL.IsEnabled and BLACKWALL.IsEnabled() then return end
	local characters = PPChar and PPChar.NativeCharacters
	local panel, id, preset
	if characters and characters.GetSceneCharacter then panel, id, preset = characters.GetSceneCharacter() end
	if panel then
		if not faulted or currentMode ~= "character" then updateSpawnPreview(panel, id, preset) end
		return "character"
	end
	if G and G.HasWorldMenu() then return "pause" end
	if HUD.IsPauseCinematicVisible() then return "pause" end
	if not ply:GetNW2Bool("PP_AFK", false) or HUD.IsPauseMenuOpen() then return end
	if canOrbit(ply) then return "afk" end
end

function HUD.GetScenePresentation(ply)
	if ply and ply ~= LocalPlayer() then return end
	local frame = FrameNumber()
	if frame ~= frameID then
		frameID = frame
		frameMode = presentation(ply or LocalPlayer())
		if frameMode ~= "character" then closeSpawnPreview() end
		if frameMode ~= currentMode then
			currentMode, started, faulted = frameMode, nil, nil
		end
	end
	if not faulted then return frameMode end
end

local function shotAt(elapsed)
	local time = elapsed % ORBIT_SECONDS
	local previous = SHOTS[#SHOTS]
	for index, shot in ipairs(SHOTS) do
		if time < shot.ends then
			local age = time - (index == 1 and 0 or previous.ends)
			local fraction = elapsed < TRANSITION_SECONDS and 1 or math.min(age / TRANSITION_SECONDS, 1)
			local blend = fraction * fraction * (3 - 2 * fraction)
			return Lerp(blend, previous.radius, shot.radius), Lerp(blend, previous.height, shot.height),
				Lerp(blend, previous.fov, shot.fov)
		end
		previous = shot
	end
end

local function setDirection(yaw, radius, height)
	local angle = math.rad(yaw)
	direction.x, direction.y, direction.z = math.cos(angle) * radius, math.sin(angle) * radius, height
end

local function measurePath(origin, yaw, radius, height)
	setDirection(yaw, radius, height)
	wanted:Set(origin)
	wanted:Add(direction)
	hull.start, hull.endpos = origin, wanted
	util.TraceHull(hull)
	if traceResult.StartSolid or traceResult.AllSolid then return nil end
	local length = direction:Length()
	if traceResult.Hit then return math.max(0, length * traceResult.Fraction - WALL_CLEARANCE) end
	return length
end

local function selectPath(origin, yaw, radius, height, now, drawable)
	local length = measurePath(origin, yaw, radius, height)
	if not length then return end
	local threshold = drawable and MINIMUM_DISTANCE or 22
	if length >= threshold + (alternateYaw and 9 or 0) then
		alternateYaw = nil
		return length, yaw, height
	end
	local closeHeight = math.min(height, 18)
	local bestYaw, bestLength, bestElevation = yaw, length, height
	if alternateYaw then
		local alternateLength = measurePath(origin, alternateYaw, radius, closeHeight)
		if alternateLength and alternateLength > bestLength then
			bestYaw, bestLength, bestElevation = alternateYaw, alternateLength, closeHeight
		end
	end
	if bestLength < threshold and now >= nextSearch then
		nextSearch = now + ALTERNATE_INTERVAL
		local levelLength = measurePath(origin, yaw, radius, closeHeight)
		if levelLength and levelLength > bestLength then bestLength, bestElevation = levelLength, closeHeight end
		for _, offset in ipairs(ALTERNATE_ANGLES) do
			local candidate = yaw + offset
			local clear = measurePath(origin, candidate, radius, closeHeight)
			if clear and clear > bestLength + 1 then bestYaw, bestLength, bestElevation = candidate, clear, closeHeight end
		end
		alternateYaw = bestYaw
	end
	return bestLength, bestYaw, bestElevation
end

local function positionCamera(ply, mode)
	local now = RealTime()
	if not started then
		local yaw = mode == "character" and previewYaw or ply:EyeAngles().y
		started, startYaw, nextSearch = now, yaw + 180, now
		alternateYaw, lastLength, lastYaw = nil, nil, nil
	end
	local elapsed = now - started
	local radius, height, fov = shotAt(elapsed)
	local yaw = startYaw + (elapsed % ORBIT_SECONDS) * (360 / ORBIT_SECONDS)
	local drawable = mode == "afk"
	hull.filter = ply
	local origin = mode == "character" and previewOrigin or ply:WorldSpaceCenter()
	local length, solvedYaw, elevation = selectPath(origin, yaw, radius, height, now, drawable)
	if not length and mode ~= "character" then
		origin = ply:EyePos()
		length, solvedYaw, elevation = selectPath(origin, yaw, radius, height, now, drawable)
	end
	if not length or length < 9 then return end
	if lastLength and math.abs(math.AngleDifference(solvedYaw, lastYaw)) < 22 then
		length = math.min(length, lastLength + RealFrameTime() * 100)
	end
	lastLength, lastYaw = length, solvedYaw
	setDirection(solvedYaw, radius, elevation)
	direction:Normalize()
	direction:Mul(length)
	cameraPosition:Set(origin)
	cameraPosition:Add(direction)
	if bit.band(util.PointContents(cameraPosition), CONTENTS_SOLID) ~= 0 then return end
	direction:Mul(-1)
	cameraAngle:Set(direction:Angle())
	view.fov = Lerp(math.Clamp((length - 35) / 65, 0, 1), 91, fov)
	return not drawable or length >= MINIMUM_BODY_DISTANCE
end

local function drawWorld(ply, mode, origin, angles, fov)
	local solved
	if mode == "character" then
		if previewOrigin and previewReceived and RealTime() - previewReceived < PREVIEW_TIMEOUT then
			solved = positionCamera(ply, mode)
			if not solved and bit.band(util.PointContents(previewOrigin), CONTENTS_SOLID) == 0 then
				cameraPosition:Set(previewOrigin)
				cameraAngle.p, cameraAngle.y, cameraAngle.r = 0, previewYaw, 0
				view.fov = 82
				solved = true
			end
		end
		if not solved then
			render.Clear(17, 16, 15, 255, true, true)
			return
		end
	else
		solved = canOrbit(ply) and positionCamera(ply, mode)
	end
	if not solved then
		cameraPosition:Set(origin)
		cameraAngle:Set(angles)
		view.fov = fov
	end
	view.drawviewer = mode == "afk" and solved == true
	local fog = PPClientPerformance and PPClientPerformance.Fog
	local distance = fog and fog.Distance and fog.Distance()
	view.zfar = distance and distance + fog.Margin or nil
	local cyber = PP.CyberPsychosis
	if cyber and cyber.DrawCinematic and (mode ~= "character" or canOrbit(ply))
		and cyber.DrawCinematic(view, mode) then return true end
	render.RenderView(view)
	return true
end

local function drawLetterbox()
	local w, h = ScrW(), ScrH()
	local elapsed = started and RealTime() - started or 0
	local thickness = math.floor(h * 0.105 * math.min(elapsed / 0.38, 1))
	cam.Start2D()
	surface.SetDrawColor(0, 0, 0, 255)
	surface.DrawRect(0, 0, w, thickness)
	surface.DrawRect(0, h - thickness, w, thickness)
	cam.End2D()
end

hook.Add("RenderScene", "PP.HUD.CinematicScene", function(origin, angles, fov)
	if renderingMode or render.GetRenderTarget() ~= nil then return end
	local ply = LocalPlayer()
	local mode = HUD.GetScenePresentation(ply)
	if not mode then return end
	if renderedFrame == FrameNumber() then return true end
	if mode == "character" then advanceTransition(RealTime()) end
	renderingMode = mode
	local ok, err = xpcall(drawWorld, debug.traceback, ply, mode, origin, angles, fov)
	renderingMode = nil
	if not ok then
		faulted = true
		if mode == "character" then closeSpawnPreview() end
		ErrorNoHalt("[PP] Caméra cinématique : " .. tostring(err) .. "\n")
		return
	end
	renderedFrame = FrameNumber()
	if mode == "character" and transition then
		if err and transition.stage == "wait" then transition.frames = transition.frames + 1 end
		cam.Start2D()
		surface.SetDrawColor(17, 16, 15, math.floor(transition.alpha * 255 + .5))
		surface.DrawRect(0, 0, ScrW(), ScrH())
		cam.End2D()
	elseif mode == "afk" then
		drawLetterbox()
	end
	return true
end)

hook.Add("HUDShouldDraw", "PP.HUD.CinematicWorldOnly", function()
	if HUD.GetScenePresentation() then return false end
end)

hook.Add("PreDrawViewModel", "PP.HUD.CinematicWorldOnly", function()
	if renderingMode then return true end
end)

hook.Add("ShouldDisableLegs", "PP.HUD.CinematicWorldOnly", function()
	if renderingMode then return true end
end)

hook.Add("ShouldDrawLocalPlayer", "PP.HUD.CinematicBody", function()
	if renderingMode then return view.drawviewer end
end)

hook.Add("PrePlayerDraw", "PP.HUD.CinematicPauseBody", function(ply)
	if renderingMode and renderingMode ~= "afk" and ply == LocalPlayer() then return true end
end)

return true

