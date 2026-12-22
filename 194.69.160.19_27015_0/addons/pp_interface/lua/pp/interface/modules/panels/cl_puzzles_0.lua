-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_puzzles.lua
local UI = PP.UI
local colors = UI.Themes.puzzle
local width, height = 840, 500
local line = Material("vgui/gradient-d", "smooth")
local center = TEXT_ALIGN_CENTER
local board = {Colors = colors}

function board:Label(value, x, y, role, tint, align)
	UI.Text(value, role or "worldCaption", x, y, tint or colors.text, align or center, center)
end

function board:Inside(x, y, w, h)
	local px, py = self.px, self.py

	return px and px >= x and py >= y and px < x + w and py < y + h
end

function board:Card(id, label, x, y, w, h, chosen, tint, disabled)
	local hover = not disabled and self:Inside(x, y, w, h)
	if hover then self.hover = id end
	local edge = chosen and colors.cyan or hover and colors.accent or tint or colors.line
	draw.RoundedBox(12, x, y, w, h, edge)
	local inside = chosen and colors.hover or disabled and colors.surface or hover and colors.hover or colors.raised
	draw.RoundedBox(10, x + 2, y + 2, w - 4, h - 4, inside)
	if label then
		local ink = chosen and colors.ink or disabled and colors.muted or tint or colors.text
		self:Label(label, x + w / 2, y + h / 2, "worldBody", ink)
	end
end

function board:Header(title, hint, status)
	self:Label(title, 32, 44, "worldTitle", colors.text, TEXT_ALIGN_LEFT)
	if self.hint ~= hint then
		self.hint, self.shortHint = hint, hint
		if UI.Measure(hint, "worldCaption") > 776 then
			local lines = UI.Wrap(hint, "worldCaption", 748)
			self.shortHint = (lines[1] or "") .. "…"
		end
	end
	self:Label(self.shortHint, 32, 96, "worldCaption", colors.secondary, TEXT_ALIGN_LEFT)
	self:Label(status, width - 32, 44, "worldCaption", colors.amber, TEXT_ALIGN_RIGHT)
end

function board:Footer(label, fraction, tint)
	tint = tint or colors.cyan
	self:Label(label, 32, 449, "worldCaption", colors.secondary, TEXT_ALIGN_LEFT)
	if self.cancel then self:Card("close", "Quitter", 670, 426, 140, 46, false, colors.danger) end
	draw.RoundedBox(3, 32, 478, 776, 5, colors.line)
	draw.RoundedBox(3, 32, 478, math.floor(776 * math.Clamp(fraction or 0, 0, 1)), 5, tint)
end

function board:Wire(x, y, x2, y2, tint)
	local px, py = x, y
	surface.SetDrawColor(tint)
	for n = 1, 24 do
		local t = n / 24
		local nx, ny = Lerp(t, x, x2), Lerp(t * t * (3 - 2 * t), y, y2)
		for j = -2, 2 do surface.DrawLine(px, py + j, nx, ny + j) end
		px, py = nx, ny
	end
end

function board:Anchor(ent, point)
	self.entity = ent
	self.point = point
	self.offset = IsValid(ent) and point and ent:WorldToLocal(point) or nil
end

function UI.WorldChallenge(ent, point, paint)
	local frame = setmetatable({paint = paint}, {__index = board})
	frame:Anchor(ent, point)

	return frame
end

function board:Input(cancel, press, release)
	self.cancel = cancel
	local input = UI.OperationalInput(cancel, not self.gaze)
	self.input = input
	input:SetCursor("arrow")
	input.OnMousePressed = function(_, key)
		if key == MOUSE_RIGHT then cancel() return end
		if key == MOUSE_LEFT and self.hover and self.lastFrame and FrameNumber() - self.lastFrame <= 2 then
			if self.hover == "close" then cancel() return end
			press(self.hover, self)
		end
	end
	input.OnMouseReleased = function(_, key)
		if key == MOUSE_LEFT and release and self.lastFrame and FrameNumber() - self.lastFrame <= 2 then
			release(self.hover, self)
		end
	end
	if self.gaze then
		local left, right = true, true
		hook.Add("CreateMove", input, function(_, cmd)
			local primary, secondary = cmd:KeyDown(IN_ATTACK), cmd:KeyDown(IN_ATTACK2)
			cmd:RemoveKey(IN_ATTACK)
			cmd:RemoveKey(IN_ATTACK2)
			local released = left and not primary
			local click, close = primary and not left, secondary and not right
			left, right = primary, secondary
			if gui.IsGameUIVisible() or vgui.CursorVisible() or LocalPlayer():IsTyping() then return end
			if close then input:OnMousePressed(MOUSE_RIGHT) return end
			if click then input:OnMousePressed(MOUSE_LEFT) end
			if released and IsValid(input) then input:OnMouseReleased(MOUSE_LEFT) end
		end)
	end
	hook.Add("PostDrawTranslucentRenderables", input, function(_, depth, sky, sky3D)
		if depth or sky3D or (sky and sky3D == nil) or render.GetRenderTarget() or gui.IsGameUIVisible() then return end
		self:Draw()
	end)

	return input
end

-- Les consoles interactives privées restent dans la zone lisible de l’écran.
-- Pour la visée libre, le rayon doit rester indépendant du mouvement du regard.
function board:ReadablePoint(eye, target)
	local client = LocalPlayer()
	if not IsValid(client) then return end
	local angle = EyeAngles()
	local zoom = math.Clamp(math.tan(math.rad(client:GetFOV() * 0.5)), 0.36, 1.17)
	self.zoom = zoom
	self.personal = true
	if self.gaze and target then
		local aim = target - eye
		-- Si le patient passe sous la caméra, le lacet du vecteur vers son
		-- centre n’est plus stable. Conserver le dernier axe de visée lisible.
		if aim:Length2DSqr() > 16 * 16 then
			self.patientAim = aim:Angle()
		elseif not self.patientAim then
			self.patientAim = Angle(angle.p, angle.y, 0)
		end
		-- Même les cibles du bord inférieur restent dans les ±89° du regard.
		self.patientAim.p = math.Clamp(math.NormalizeAngle(self.patientAim.p), -68, 68)

		return eye + self.patientAim:Forward() * 37
	end
	local forward = angle:Forward()
	local offset = target and target - eye
	if offset and offset:Dot(forward) > 0 then
		local direction = offset:GetNormalized()
		local x = math.Clamp(direction:Dot(angle:Right()), -0.14 * zoom, 0.14 * zoom)
		local y = math.Clamp(direction:Dot(angle:Up()), -0.1 * zoom, 0.1 * zoom)
		forward = forward + angle:Right() * x + angle:Up() * y
	end

	return eye + forward * 37
end

function board:Draw()
	local eye = EyePos()
	local width, height = self.width or width, self.height or height
	local target = self.point
	if IsValid(self.entity) then
		target = self.offset and self.entity:LocalToWorld(self.offset) or self.entity:WorldSpaceCenter()
	end
	if self.anchorPoint then target = self:anchorPoint(eye, target) end
	self.hover, self.px, self.py = nil, nil, nil
	if not target then return end
	local ray = target - eye
	local length = ray:Length()
	if length < 2 or length > 400 then return end
	local forward = ray / length
	if forward:Dot(EyeAngles():Forward()) < 0.28 then return end
	local dist = math.max(6, length - math.min(18, length * (self.inset or 0.25)))
	local mid = eye + forward * dist
	local horizontal = forward:Angle():Right()
	if self.personal and not self.gaze then
		local axis = EyeAngles():Right()
		horizontal = (axis - forward * axis:Dot(forward)):GetNormalized()
	end
	local angle = horizontal:AngleEx(-forward)
	local right, down = angle:Forward(), angle:Right()
	local scale = dist * 0.00105 * math.min(1, ScrH() * 1.8 / ScrW())
	if self.zoom then scale = scale * self.zoom end
	local origin = mid - (right * width + down * height) * (scale * 0.5)
	self.origin, self.angle, self.scale = origin, angle, scale
	if IsValid(self.input) then
		local direction
		if self.gaze then
			direction = EyeAngles():Forward()
		else
			local mx, my = gui.MousePos()
			direction = gui.ScreenToVector(mx, my)
		end
		local hit = util.IntersectRayWithPlane(eye, direction, origin, angle:Up())
		if hit then
			local delta = hit - origin
			self.px, self.py = delta:Dot(right) / scale, delta:Dot(down) / scale
		end
	end
	self.lastFrame = FrameNumber()
	if self.personal then cam.IgnoreZ(true) end
	cam.Start3D2D(origin, angle, scale)
		local ok, err = xpcall(self.PaintSurface, debug.traceback, self)
	cam.End3D2D()
	if self.personal then cam.IgnoreZ(false) end
	if ok and self.modelPass then
		ok, err = xpcall(self.modelPass, debug.traceback, self, origin, angle, scale)
	end
	if not ok then
		if self.cancel then self.cancel() end
		ErrorNoHaltWithStack(err)
	end
end

function board:PaintSurface()
	draw.RoundedBox(24, 0, 0, width, height, colors.line)
	draw.RoundedBox(22, 2, 2, width - 4, height - 4, colors.background)
	surface.SetDrawColor(colors.cyan.r, colors.cyan.g, colors.cyan.b, 37)
	surface.SetMaterial(line)
	surface.DrawTexturedRect(16, 5, width - 32, 112)
	surface.SetDrawColor(colors.line)
	surface.DrawRect(32, 72, 776, 2)
	self.paint(self, colors)
end

