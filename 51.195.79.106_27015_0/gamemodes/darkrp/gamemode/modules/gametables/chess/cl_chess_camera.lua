-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/chess/cl_chess_camera.lua
local traceMins, traceMaxs = Vector(-3, -3, -3), Vector(3, 3, 3)
local boardHeight = 34.48068

function GameChess:worldClickShouldClose()
	if self.overview and self:localVehicle() and not self:inputBlocked() then return false end
end

function GameChess:cameraThink(active)
	local seated = active and not self.removed and self:localVehicle() ~= nil
	self.overview = seated and not self:inputBlocked()
		and (input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)) or false

	if self.overview then
		-- A visible cursor belongs to its previous user, not to this hold.
		if not vgui.CursorVisible() then
			gui.EnableScreenClicker(true)
			self.overviewCursorOwned = true
		end
	elseif self.overviewCursorOwned and not self:inputBlocked() then
		gui.EnableScreenClicker(false)
		self.overviewCursorOwned = nil
	end

	if seated then
		local target = self.overview and 1 or 0
		local fraction = Lerp(1 - math.exp(-18 * RealFrameTime()), self.overviewFraction or 0, target)
		if math.abs(fraction - target) < .00001 then fraction = target end
		self.overviewFraction = fraction
	else
		self.overviewFraction = 0
	end

	-- The adapter keeps removed games alive until a foreign popup releases input.
	return self.overviewCursorOwned == true
end

local function overviewFrame(game, vehicle, fov)
	local ent = game.ent
	local center = ent:LocalToWorld(Vector(0, 0, boardHeight + 5))
	local angles = ent:LocalToWorldAngles(Angle(90, vehicle:GetLocalPos().y < 0 and 90 or 270, 0))
	local forward, right, up = angles:Forward(), angles:Right(), angles:Up()
	local aspect = math.max(ScrW(), 1) / math.max(ScrH(), 1)
	-- Source's FOV is horizontal at 4:3, not at the current screen aspect.
	local tanVertical = math.tan(math.rad(fov) / 2) * .75
	local distance, corners = 8, {}

	for _, x in ipairs({-24, 24}) do
		for _, y in ipairs({-16, 16}) do
			for _, z in ipairs({32.55, boardHeight + 5}) do
				local corner = ent:LocalToWorld(Vector(x, y, z))
				local offset = corner - center
				distance = math.max(distance,
					math.abs(offset:Dot(right)) * 1.08 / (tanVertical * aspect) - offset:Dot(forward),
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

	-- Widen the lens under ceilings; extreme obstructions can still prevent full framing.
	local tangent = tanVertical

	for _, corner in ipairs(corners) do
		local offset = corner - origin
		local depth = math.max(offset:Dot(forward), .1)
		tangent = math.max(tangent, math.abs(offset:Dot(right)) * 1.08 / (depth * aspect),
			math.abs(offset:Dot(up)) * 1.08 / depth)
	end

	return origin, angles, math.min(150, math.deg(2 * math.atan(tangent / .75)))
end

function GameChess:calcVehicleView(vehicle, pl, view)
	if self.removed or pl ~= LocalPlayer() or vehicle ~= self:localVehicle() then return end
	local fraction = self.overviewFraction or 0
	if fraction <= 0 then return end

	-- Compose the gamemode baseline directly without re-entering the adapter hook.
	local base = GAMEMODE:CalcVehicleView(vehicle, pl, view) or view
	local origin, angles, fov = overviewFrame(self, vehicle, base.fov)
	if not origin then return base end
	local blendedOrigin = LerpVector(fraction, base.origin, origin)
	local trace = util.TraceHull({start = base.origin, endpos = blendedOrigin, mins = traceMins, maxs = traceMaxs,
		mask = MASK_SOLID_BRUSHONLY})
	if trace.StartSolid then return base end

	base.origin = trace.Hit and trace.HitPos or blendedOrigin
	base.angles = LerpAngle(fraction, base.angles, angles)
	base.fov = Lerp(fraction, base.fov, fov)
	base.znear = Lerp(fraction, base.znear or 4, 2)
	base.drawviewer = base.origin:DistToSqr(pl:EyePos()) > 24 ^ 2
	return base
end

function GameChess:onRemove()
	self.removed = true
	self:cameraThink(false)
end

