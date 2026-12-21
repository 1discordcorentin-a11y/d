-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/basecard/cl_camera.lua
local cursorGame

function BaseCardGame:cameraThink(active)
	active = active and self:isSeated() or false
	local overview = active and not self:inputBlocked() and (input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT))
	self.overview = overview
	if cursorGame == self and not overview then
		if self.overviewKeyboardCleanup then
			if gui.IsGameUIVisible() or IsValid(vgui.GetKeyboardFocus()) then return true end
		elseif self:inputBlocked() then
			return true
		end

		gui.EnableScreenClicker(false)
		cursorGame = nil
	end

	if overview and not vgui.CursorVisible() then
		gui.EnableScreenClicker(true)
		cursorGame = self
	end

	return active or cursorGame == self
end

function BaseCardGame:calcVehicleView(vehicle, pl, view)
	if not self:isSeated() or vehicle ~= LocalPlayer():GetVehicle() or not self.overview then return end
	local definition = TableGames[self.ent.clientGameID]
	local yaw = 90 + (self.myPlayer - 1) * 360 / definition.playerCount
	local center = self.ent:LocalToWorld(Vector(0, 0, self.overviewCenter))
	local trace = util.TraceHull({start = center, endpos = center + self.ent:GetUp() * self.overviewHeight,
		mins = Vector(-3, -3, -3), maxs = Vector(3, 3, 3), mask = MASK_SOLID,
		filter = {pl, vehicle, self.ent}})
	if trace.StartSolid then return end
	local base = GAMEMODE:CalcVehicleView(vehicle, pl, view) or view
	base.origin = trace.HitPos
	base.angles = self.ent:LocalToWorldAngles(Angle(90, yaw, 0))
	local height = math.max(1, (base.origin - center):Length())
	local halfSpan = self.overviewSpan / math.min(1, ScrW() / math.max(1, ScrH()))
	base.fov = math.Clamp(math.deg(2 * math.atan(halfSpan / height / .75)), 65, 140)
	base.znear, base.drawviewer = 1, base.origin:DistToSqr(pl:EyePos()) > 24 ^ 2
	return base
end

