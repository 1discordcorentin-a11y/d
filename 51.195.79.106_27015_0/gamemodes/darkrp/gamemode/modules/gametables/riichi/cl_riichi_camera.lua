-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/riichi/cl_riichi_camera.lua
RiichiCamera = RiichiCamera or {}

local activeGame, activeVehicle, activeSession
local cursorState = RiichiCamera.cursorState or {}
RiichiCamera.cursorState = cursorState
local cursorGame, cursorWasEnabled = cursorState.game, cursorState.wasEnabled
local traceMins, traceMaxs = Vector(-4, -4, -4), Vector(4, 4, 4)
local blendRate = 18

local function seatedGame(pl)
	if not IsValid(pl) or not pl:Alive() or pl:GetViewEntity() ~= pl then return end
	local vehicle = pl:GetVehicle()
	if not IsValid(vehicle) then return end
	local ent = vehicle:GetParent()
	if not IsValid(ent) or ent:GetClass() ~= "game_table" or ent.clientGameID ~= "riichi" then return end
	local game = ent.game
	if not game or game.removed or game.ent ~= ent then return end
	return game, vehicle
end

local function inputBlocked(pl, game)
	if gui.IsGameUIVisible() or (IsValid(pl) and pl:IsTyping()) or IsValid(vgui.GetKeyboardFocus()) then return true end

	if vgui.CursorVisible() then
		if not game.cursorEnabled then return true end
		local panel = vgui.GetHoveredPanel()
		if IsValid(panel) and panel ~= vgui.GetWorldPanel() and panel:GetName() ~= "CGModBase" then return true end
	end

	return false
end

local function setCursorState(game, wasEnabled)
	cursorGame, cursorWasEnabled = game, wasEnabled
	cursorState.game, cursorState.wasEnabled = game, wasEnabled
end

local function restoreCursor(pl)
	if not cursorGame then return end

	if not cursorWasEnabled and cursorGame.cursorEnabled then
		-- A popup may now own the visible cursor. Wait rather than disable its clicker.
		if inputBlocked(pl, cursorGame) then return end
		cursorGame:setCursor(false)
	end

	setCursorState()
end

-- F3 changes the preference restored after Shift, not the cursor needed during the hold.
function RiichiCamera.toggleCursor(game)
	if cursorGame ~= game or not game.overview then return false end
	setCursorState(cursorGame, not cursorWasEnabled)
	return true
end

function RiichiCamera.releaseCursor(game)
	if cursorGame and cursorGame ~= game then
		game.cursorEnabled = false
		return true
	end

	local pl = LocalPlayer()
	if cursorGame ~= game then
		if not game.cursorEnabled or not inputBlocked(pl, game) then return false end
	end

	setCursorState(game, false)
	restoreCursor(pl)
	return true
end

function RiichiCamera.update()
	local pl = LocalPlayer()
	local game, vehicle = seatedGame(pl)
	local session = game and game.session

	if activeGame ~= game or activeVehicle ~= vehicle or activeSession ~= session then
		restoreCursor(pl)
		if activeGame then activeGame.overview, activeGame.overviewFraction = false, 0 end
		activeGame, activeVehicle, activeSession = game, vehicle, session
		if game then game.overview, game.overviewFraction = false, 0 end
	end

	if not game then restoreCursor(pl) return end
	game.overview = not inputBlocked(pl, game) and (input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT))

	if game.overview then
		if cursorGame ~= game then
			restoreCursor(pl)
			if not cursorGame then setCursorState(game, game.cursorEnabled == true) end
		end

		if cursorGame == game and not game.cursorEnabled then
			-- Also respect legacy F3-off calls made without toggleCursor integration.
			setCursorState(cursorGame, false)
			game:setCursor(true)
		end
	else
		restoreCursor(pl)
	end

	local target = game.overview and 1 or 0
	local fraction = Lerp(1 - math.exp(-blendRate * RealFrameTime()), game.overviewFraction or 0, target)
	if math.abs(fraction - target) < .00001 then fraction = target end
	game.overviewFraction = fraction
end

-- Source FOV is horizontal at 4:3; the vertical tangent stays constant on widescreen.
function RiichiCamera.frame(game, vehicle, fov, aspect)
	local ent = game.ent
	local modelMins, modelMaxs = ent:GetModelBounds()
	local half = RiichiWorld.tableHalf
	local mins = Vector(math.min(modelMins.x, -half), math.min(modelMins.y, -half), modelMins.z)
	local maxs = Vector(math.max(modelMaxs.x, half), math.max(modelMaxs.y, half),
		math.max(modelMaxs.z, RiichiWorld.tableTop + 4))
	local center = ent:LocalToWorld(Vector((mins.x + maxs.x) / 2, (mins.y + maxs.y) / 2, maxs.z))
	local seat = ent:WorldToLocal(vehicle:GetPos())
	local yaw = math.deg(math.atan2(-seat.y, -seat.x))
	local angles = ent:LocalToWorldAngles(Angle(90, yaw, 0))
	local forward, right, up = angles:Forward(), angles:Right(), angles:Up()
	local tanVertical = math.tan(math.rad(fov) / 2) * .75
	local tanHorizontal = tanVertical * aspect
	local distance, corners = 8, {}

	for _, x in ipairs({mins.x, maxs.x}) do
		for _, y in ipairs({mins.y, maxs.y}) do
			for _, z in ipairs({mins.z, maxs.z}) do
				local corner = ent:LocalToWorld(Vector(x, y, z))
				local offset = corner - center
				distance = math.max(distance, math.abs(offset:Dot(right)) * 1.08 / tanHorizontal - offset:Dot(forward),
					math.abs(offset:Dot(up)) * 1.08 / tanVertical - offset:Dot(forward))
				table.insert(corners, corner)
			end
		end
	end

	local origin = center - forward * distance
	local trace = util.TraceHull({start = center, endpos = origin, mins = traceMins, maxs = traceMaxs,
		mask = MASK_SOLID_BRUSHONLY})

	if trace.StartSolid then return end
	if trace.Hit then origin = trace.HitPos end

	-- A low ceiling shortens the boom: widen the lens instead of crossing the ceiling.
	local tangent = tanVertical
	for _, corner in ipairs(corners) do
		local offset = corner - origin
		local depth = math.max(offset:Dot(forward), .1)
		tangent = math.max(tangent, math.abs(offset:Dot(right)) * 1.08 / (depth * aspect),
			math.abs(offset:Dot(up)) * 1.08 / depth)
	end

	return origin, angles, math.min(150, math.deg(2 * math.atan(tangent / .75)))
end

function RiichiCamera.calcVehicleView(vehicle, pl, view)
	local game, seatedVehicle = seatedGame(pl)
	if not game or vehicle ~= seatedVehicle or game ~= activeGame or vehicle ~= activeVehicle then return end
	local fraction = game.overviewFraction or 0
	if fraction <= 0 then return end
	local origin, angles, fov = RiichiCamera.frame(game, vehicle, view.fov, ScrW() / math.max(ScrH(), 1))
	if not origin then return end

	-- Call the gamemode method, not hook.Run: avoid recursively re-entering this hook.
	local base = GAMEMODE:CalcVehicleView(vehicle, pl, view) or view
	local blendedOrigin = LerpVector(fraction, base.origin, origin)
	local trace = util.TraceHull({start = base.origin, endpos = blendedOrigin, mins = traceMins, maxs = traceMaxs,
		mask = MASK_SOLID_BRUSHONLY})
	if not trace.StartSolid then
		base.origin = trace.Hit and trace.HitPos or blendedOrigin
		base.angles = LerpAngle(fraction, base.angles, angles)
		base.fov = Lerp(fraction, base.fov, fov)
		base.znear = Lerp(fraction, base.znear or 4, 2)
		base.drawviewer = true
	end

	-- The final collision-adjusted camera can enter the head before the blend reaches zero.
	if base.origin:DistToSqr(pl:EyePos()) <= 24 * 24 then base.drawviewer = false end
	return base
end

function GameRiichi:cameraThink(active)
	if active and seatedGame(LocalPlayer()) == self then
		RiichiCamera.update()
		return cursorState.game == self
	end

	RiichiCamera.releaseCursor(self)
	self.overview, self.overviewFraction = false, 0
	if activeGame == self then activeGame, activeVehicle, activeSession = nil, nil, nil end
	return cursorState.game == self
end

function GameRiichi:calcVehicleView(vehicle, pl, view)
	if seatedGame(pl) ~= self then return end
	return RiichiCamera.calcVehicleView(vehicle, pl, view)
end

