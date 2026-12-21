-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/riichi/cl_riichi.lua
GameRiichi = class(BaseTableGame)

local ivory = Color(246, 238, 218)
local gold = Color(236, 195, 111)
local muted = Color(164, 184, 177)
local tenpaiColor = Color(139, 214, 173)
local noYakuColor = Color(238, 107, 103)
local plateColor = Color(16, 29, 26, 242)
local hoverColor = Color(79, 105, 83, 248)
local buttonColor = Color(37, 58, 49, 248)
local windNames = {"E", "S", "W", "N", "Wh", "G", "R"}
local dealerColor = Color(180, 38, 55)
local doraColors = {
	Color(255, 165, 224), Color(255, 105, 207), Color(255, 55, 190),
	Color(255, 15, 173), Color(255, 0, 155),
}
local hoveredDora = Color(255, 205, 245)
local windGlyphs = {"東", "南", "西", "北"}
local windLabels = {"EAST", "SOUTH", "WEST", "NORTH"}
local centerColor = Color(76, 76, 79)
local centerInset = Color(65, 65, 68)
local ink = Color(35, 35, 38)
local turnColor = Color(177, 216, 0)
local roundColor = Color(20, 35, 103)
local tableTone = Vector(.8, 1, 1)
local hoverLift = .65
local tileLightDirections = {
	Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0),
	Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1),
}
local turnArrow = {{x = -240, y = 240}, {x = 240, y = 240}, {x = 0, y = 320}}
local yinYangShapes = {
	{color = ivory, x = 0, y = 0, radius = 44},
	{color = ink, x = 0, y = 0, radius = 44, start = -math.pi / 2, arc = math.pi},
	{color = ivory, x = 0, y = -22, radius = 22},
	{color = ink, x = 0, y = 22, radius = 22},
	{color = ink, x = 0, y = -22, radius = 6},
	{color = ivory, x = 0, y = 22, radius = 6},
}
for _, shape in ipairs(yinYangShapes) do
	shape.vertices = {}
	for segment = 0, 48 do
		local angle = (shape.start or 0) + (shape.arc or math.pi * 2) * segment / 48
		table.insert(shape.vertices, {x = shape.x + math.cos(angle) * shape.radius,
			y = shape.y + math.sin(angle) * shape.radius})
	end
end
local actionKeys = {
	discard = "riichi_action_discard", riichi = "riichi_action_riichi",
	tsumo = "riichi_action_tsumo", ron = "riichi_action_ron", chi = "riichi_action_chi",
	pon = "riichi_action_pon", kan = "riichi_action_kan", ankan = "riichi_action_ankan",
	kakan = "riichi_action_kakan", pass = "riichi_action_pass", ready = "riichi_action_ready",
	abort = "riichi_action_abort",
}

surface.CreateFont("RiichiTableTitle", {font = "Roboto", size = 38, weight = 700, extended = true})
surface.CreateFont("RiichiTableBody", {font = "Roboto", size = 26, weight = 500, extended = true})
surface.CreateFont("RiichiTableSmall", {font = "Roboto", size = 20, weight = 500, extended = true})
surface.CreateFont("RiichiTableAction", {font = "Roboto", size = 30, weight = 700, extended = true})
surface.CreateFont("RiichiSeatName", {font = "Roboto", size = 44, weight = 500, italic = true, extended = true})
surface.CreateFont("RiichiSeatPoints", {font = "Roboto", size = 64, weight = 500, extended = true})
surface.CreateFont("RiichiSeatPointSymbol", {font = "MS Gothic", size = 64, weight = 500, extended = true})
surface.CreateFont("RiichiResultPoints", {font = "Roboto", size = 68, weight = 700, extended = true})
surface.CreateFont("RiichiWindGlyph", {font = "MS Gothic", size = 78, weight = 500, extended = true})
surface.CreateFont("RiichiRoundGlyph", {font = "MS Gothic", size = 132, weight = 700, extended = true})
surface.CreateFont("RiichiWindLabel", {font = "Roboto Condensed", size = 28, weight = 700})

local function tileShort(tile)
	if not RiichiRules.tileType(tile) then return "?" end
	if RiichiRules.isRed(tile) then return RiichiRules.tileName(tile) end
	if tile >= 28 then return windNames[tile - 27] end
	return tostring((tile - 1) % 9 + 1) .. ({"m", "p", "s"})[math.floor((tile - 1) / 9) + 1]
end

local function seatName(record, seat)
	return record.name and record.name ~= "" and record.name or DarkRP.getPhrase("riichi_empty_seat", seat)
end

local function wrapText(text, width)
	surface.SetFont("RiichiTableBody")
	local lines = {}

	for paragraph in (text .. "\n"):gmatch("(.-)\n") do
		local line = ""
		for word in paragraph:gmatch("%S+") do
			local nextLine = line == "" and word or line .. " " .. word
			if line ~= "" and surface.GetTextSize(nextLine) > width then
				table.insert(lines, line)
				line = word
			else
				line = nextLine
			end
		end
		table.insert(lines, line)
	end

	return lines
end

function GameRiichi:constructor(ent)
	self.ent = ent
	self.snapshot = {players = {}, hand = {}, actions = {}, doraIndicators = {}, seat = 0, phase = "waiting"}
	self.riichiMode = false
	self.resultPage = 1
	self.poses = {}
	self.controls = {}
	self.readerSeat = 1
	self.oldRenderMins, self.oldRenderMaxs = ent:GetRenderBounds()
	ent:SetRenderBounds(Vector(-48, -48, -4), Vector(48, 48, 84))
	self:rebuildWorld()
end

function GameRiichi:isSeated()
	if self.removed or not IsValid(self.ent) or self.ent.game ~= self then return false end
	local pl = LocalPlayer()
	if not IsValid(pl) then return false end
	local vehicle = pl:GetVehicle()
	return IsValid(vehicle) and vehicle:GetParent() == self.ent
end

function GameRiichi:setCursor(enabled)
	if enabled == self.cursorEnabled then return end
	if enabled then
		if not self:isSeated() or vgui.CursorVisible() then return end
		gui.EnableScreenClicker(true)
		self.cursorEnabled = true
	elseif self.cursorEnabled then
		gui.EnableScreenClicker(false)
		self.cursorEnabled = false
	end
end

function GameRiichi:handAction(tile)
	local wanted = self.riichiMode and "riichi" or "discard"
	for _, action in ipairs(self.snapshot.actions or {}) do
		if action.id == wanted and action.tile == tile then return action end
	end
end

function GameRiichi:actionLabel(action)
	local text = actionKeys[action.id] and DarkRP.getPhrase(actionKeys[action.id]) or action.label or action.id
	local tiles = action.tiles

	if tiles and #tiles > 0 then
		local names = {}
		for _, tile in ipairs(tiles) do table.insert(names, tileShort(tile)) end
		text = text .. " [" .. table.concat(names, " ") .. "]"
	elseif (action.tile or 0) > 0 then
		text = text .. " [" .. tileShort(action.tile) .. "]"
	end

	return text
end

function GameRiichi:sendAction(action)
	if not self:isSeated() or not self.session or self.pendingAt or self.snapshot.paused then return end
	if (self.snapshot.seat or 0) < 1 then return end
	local found = false
	for _, legal in ipairs(self.snapshot.actions or {}) do
		if legal == action then found = true break end
	end

	if not found then return end
	self.pendingAt = CurTime()
	self.hover = nil
	self:RPC("Action")
	net.WriteUInt(self.snapshot.revision, 32)
	net.WriteString(action.id)
	net.WriteUInt(action.tile or 0, 6)
	net.WriteUInt(action.option or 0, 8)
	self:EndRPC()
end

function GameRiichi:rebuildWorld()
	local seat = self:isSeated() and self.snapshot.seat or 0
	self.localSeat = seat
	self.shanten = nil
	self.waitDiscardTile, self.riichiWaits = nil, nil
	self.waitPreviewKeys = {}

	if seat > 0 and (self.snapshot.phase == "discard" or self.snapshot.phase == "response") then
		local record = (self.snapshot.players or {})[seat] or {}
		self.shanten = RiichiRules.shanten(self.snapshot.hand or {}, record.melds or {})
	end

	self.poses = RiichiWorld.build(self.snapshot, seat)
	self.hoveredKey = nil
	self.poseOverviewFraction = nil
	self.tileColors = {}
	local state = {}
	for _, pose in ipairs(self.poses) do
		self.tileColors[pose.key] = doraColors[math.min(pose.dora or 0, #doraColors)] or color_white
		state[pose.key] = {
			model = pose.model, pos = pose.pos, ang = pose.ang,
			bodygroups = {[0] = pose.bodygroup}, speed = 12,
		}
	end
	self.ent.csman:setState(state)
	for key, color in pairs(self.tileColors) do
		local actor = self.ent.csman.actors[key]

		if IsValid(actor) then
			actor:SetColor(color)
			actor:SetNoDraw(true)
		end
	end
	self.hover = nil
	self.controls = {}
	local actions = {}
	local hasRiichi = false

	if seat > 0 then
		for _, action in ipairs(self.snapshot.actions or {}) do
			if action.id == "riichi" then hasRiichi = true end
			if action.id ~= "discard" and action.id ~= "riichi" then
				table.insert(actions, {label = self:actionLabel(action), action = action})
			end
		end
	end

	if hasRiichi then
		table.insert(actions, 1, {
			label = DarkRP.getPhrase(self.riichiMode and "riichi_cancel_riichi" or "riichi_action_riichi"),
			ui = "riichi",
		})
	else
		self.riichiMode = false
	end

	local result = self.snapshot.result
	local text = ""
	if result then
		text = tostring(result.detail or "")
		for seatNum, delta in ipairs(result.delta or {}) do
			local record = (self.snapshot.players or {})[seatNum] or {}
			text = text .. "\n" .. seatName(record, seatNum) .. ": " .. (delta > 0 and "+" or "") .. delta
		end
		if result.uraIndicators and #result.uraIndicators > 0 then
			local indicators = {}
			for _, tile in ipairs(result.uraIndicators) do table.insert(indicators, tileShort(tile)) end
			text = text .. "\n" .. DarkRP.getPhrase("riichi_ura", table.concat(indicators, " "))
		end
	end

	self.centerLines = wrapText(text, 584)
	self.pageCount = math.max(1, math.ceil(#self.centerLines / 11))
	self.resultPage = math.Clamp(self.resultPage, 1, self.pageCount)
	if self.pageCount > 1 then
		table.insert(actions, {
			label = DarkRP.getPhrase("riichi_previous"), ui = "previous"})
		table.insert(actions, {
			label = DarkRP.getPhrase("riichi_next"), ui = "next"})
	end

	local width = #actions > 0 and (1600 - (#actions - 1) * 12) / #actions or 0
	for index, control in ipairs(actions) do
		control.plate, control.x, control.y = "actions", (index - 1) * (width + 12), 8
		control.w, control.h = width, 124
		table.insert(self.controls, control)
	end
end

function GameRiichi:plateTransform(plate)
	local seat = self.localSeat > 0 and self.localSeat or self.readerSeat
	local ang = Angle(0, (seat - 1) * 90, 0)
	local pos = plate == "actions" and Vector(-20, -39.6, 32.14) or Vector(-8, 8, 32.16)
	pos:Rotate(ang)
	return self.ent:LocalToWorld(pos), self.ent:LocalToWorldAngles(ang), .025
end

function GameRiichi:modelTransform(pose)
	local actor = self.ent.csman.actors[pose.key]
	if IsValid(actor) then return actor:GetPos(), actor:GetAngles() end
	return self.ent:LocalToWorld(pose.pos), self.ent:LocalToWorldAngles(pose.ang)
end

function GameRiichi:pickTarget(aim)
	if not self:isSeated() or (self.snapshot.seat or 0) < 1 or gui.IsGameUIVisible() then return end
	local hoveredPanel = vgui.GetHoveredPanel()
	if vgui.CursorVisible() and IsValid(hoveredPanel) and hoveredPanel ~= vgui.GetWorldPanel()
		and hoveredPanel:GetName() ~= "CGModBase" then return end
	local origin = EyePos()
	local direction = aim or (self.cursorEnabled and gui.ScreenToVector(gui.MousePos()) or EyeVector())
	local ray = direction * 256
	local best, target, hitPosition = 1, nil, nil

	for _, pose in ipairs(self.poses) do
		local pos, ang = self:modelTransform(pose)
		local mins, maxs = RiichiWorld.tileMins, RiichiWorld.tileMaxs

		if pose.key == self.hoveredKey then
			-- Include the hover animation's swept volume so the lift cannot cancel its own selection.
			local offset = WorldToLocal(pos - self.ent:GetAngles():Up() * hoverLift, angle_zero, pos, ang)
			mins = Vector(mins.x + math.min(0, offset.x), mins.y + math.min(0, offset.y), mins.z + math.min(0, offset.z))
			maxs = Vector(maxs.x + math.max(0, offset.x), maxs.y + math.max(0, offset.y), maxs.z + math.max(0, offset.z))
		end

		local hit, _, fraction = util.IntersectRayWithOBB(origin, ray, pos, ang, mins, maxs)
		if hit and fraction < best then
			best, hitPosition, target = fraction, hit, nil
			local action = pose.clickable and self:handAction(pose.tile)
			if action then target = {pose = pose, action = action} end
		end
	end

	for _, plate in ipairs({"actions"}) do
		local pos, ang, scale = self:plateTransform(plate)
		if direction:Dot(ang:Up()) < -.001 then
			local hit = util.IntersectRayWithPlane(origin, direction, pos, ang:Up())
			if hit then
				local fraction = origin:Distance(hit) / 256
				if fraction < best then
					local localPos = WorldToLocal(hit, angle_zero, pos, ang)
					local x, y = localPos.x / scale, -localPos.y / scale
					for _, control in ipairs(self.controls) do
						if control.plate == plate and x >= control.x and x <= control.x + control.w
							and y >= control.y and y <= control.y + control.h then
							best, hitPosition, target = fraction, hit, {control = control}
						end
					end
				end
			end
		end
	end

	if not target then return end
	local pl = LocalPlayer()
	local trace = util.TraceLine({start = origin, endpos = hitPosition, filter = {pl, pl:GetVehicle()}, mask = MASK_SOLID})
	if trace.Hit and trace.Fraction < .99 then return end
	return target
end

function GameRiichi:activateAt(aim)
	local target = self:pickTarget(aim)
	if not target then return end
	if target.action then self:sendAction(target.action) return end
	local control = target.control
	if control.action then self:sendAction(control.action) return end
	if control.ui == "riichi" then
		if self.pendingAt or self.snapshot.paused then return end
		self.riichiMode = not self.riichiMode
	elseif control.ui == "previous" then
		self.resultPage = math.max(1, self.resultPage - 1)
	elseif control.ui == "next" then
		self.resultPage = math.min(self.pageCount, self.resultPage + 1)
	end

	self:rebuildWorld()
end

function GameRiichi:keyPress(key)
	if key == KEY_F3 then
		if RiichiCamera and RiichiCamera.toggleCursor and RiichiCamera.toggleCursor(self) then return end
		self:setCursor(not self.cursorEnabled)
	end

	if key == MOUSE_LEFT and not self.cursorEnabled and not vgui.CursorVisible() then self:activateAt() end
end

function GameRiichi:mousePress(key, aim)
	if key == MOUSE_LEFT and self.cursorEnabled then self:activateAt(aim) end
end

function GameRiichi:waitPreviewPose(index, count)
	local key = self.hover and self.hover.pose and self.hover.pose.key
	local actor = self.ent.csman.actors[key]
	if not IsValid(actor) then return end
	local fraction = self.overviewFraction or 0
	local offset = Vector((index - (count + 1) / 2) * 2.15, 4.25 * fraction,
		(RiichiWorld.tileMaxs.z + 1) * (1 - fraction) + .7 * fraction)
	offset:Rotate(Angle(0, (self.localSeat - 1) * 90, 0))
	return actor:GetLocalPos() + offset, actor:GetLocalAngles()
end

function GameRiichi:updateWaitPreview(discardTile)
	if self.waitDiscardTile == discardTile then return end
	local state = table.CopyShallow(self.ent.csman.state)
	for _, key in ipairs(self.waitPreviewKeys) do state[key] = nil end
	self.waitDiscardTile, self.riichiWaits = discardTile, nil
	self.waitPreviewKeys = {}

	if discardTile then
		local hand = table.iCopyShallow(self.snapshot.hand or {})
		table.iRemoveByValue(hand, discardTile)
		local record = (self.snapshot.players or {})[self.localSeat] or {}
		self.riichiWaits = RiichiRules.waits(hand, record.melds or {})
		for index, tile in ipairs(self.riichiWaits) do
			local pos, ang = self:waitPreviewPose(index, #self.riichiWaits)
			local key = "wait:" .. tile
			state[key] = {model = RiichiWorld.tileModel, pos = pos, ang = ang, speed = 20,
				bodygroups = {[0] = RiichiRules.tileBodygroup(tile)}}
			table.insert(self.waitPreviewKeys, key)
		end
	end

	self.ent.csman:setState(state)
	for index, key in ipairs(self.waitPreviewKeys) do
		local actor = self.ent.csman.actors[key]
		local dora = 0
		for _, indicator in ipairs(self.snapshot.doraIndicators or {}) do
			if RiichiRules.indicatorDora(indicator) == self.riichiWaits[index] then dora = dora + 1 end
		end
		actor:SetNoDraw(true)
		actor:SetColor(doraColors[math.min(dora, #doraColors)] or color_white)
	end
end

function GameRiichi:think()
	if self.removed then return end
	if not IsValid(self.ent) or self.ent.game ~= self then self:onRemove() return end
	local seat = self:isSeated() and self.snapshot.seat or 0
	if seat ~= self.localSeat then self:rebuildWorld() end
	RiichiAudio.update(self)
	if seat == 0 then
		if not (RiichiCamera and RiichiCamera.releaseCursor and RiichiCamera.releaseCursor(self)) then self:setCursor(false) end
		self.pendingAt = nil
		self.riichiMode = false
		self.hover = nil
		local eye = self.ent:WorldToLocal(EyePos())
		if math.abs(eye.x) > math.abs(eye.y) then
			self.readerSeat = eye.x > 0 and 2 or 4
		else
			self.readerSeat = eye.y > 0 and 3 or 1
		end
		return
	end

	if self.pendingAt and CurTime() - self.pendingAt >= 3 then
		self.pendingAt = nil
		self.ent:RequestGameSync()
	end

	self.hover = self:pickTarget()
	local waitTile = self.riichiMode and not self.pendingAt and self.hover and self.hover.pose
		and self.hover.action and self.hover.action.id == "riichi" and self.hover.pose.tile or nil
	self:updateWaitPreview(waitTile)
	local hoveredKey = self.hover and self.hover.pose and self.hover.pose.key
	local hoverChanged = self.hoveredKey ~= hoveredKey
	if hoverChanged then
		local selectedTile = self.hover and self.hover.pose and RiichiRules.tileType(self.hover.pose.tile)
		for _, pose in ipairs(self.poses) do
			local actor = self.ent.csman.actors[pose.key]

			if IsValid(actor) then
				local highlighted = pose.key == hoveredKey
					or selectedTile and pose.kind == "discard" and RiichiRules.tileType(pose.tile) == selectedTile
				actor:SetColor(highlighted and ((pose.dora or 0) > 0 and hoveredDora or gold)
					or self.tileColors[pose.key] or color_white)
			end
		end
		self.hoveredKey = hoveredKey
	end

	local manager = self.ent.csman
	local fraction = self.overviewFraction or 0
	if hoverChanged or self.poseOverviewFraction ~= fraction then
		self.poseOverviewFraction = fraction
		for _, pose in ipairs(self.poses) do
			local pos, ang = pose.pos, pose.ang
			if hoveredKey == pose.key then pos = pos + vector_up * hoverLift end

			if pose.kind == "hand" and pose.seat == self.localSeat and not pose.hidden and pose.ang.r == 0 then
				local offset = Vector(0, -RiichiWorld.tileMaxs.z / 2, .5)
				offset:Rotate(Angle(0, (pose.seat - 1) * 90, 0))
				pos = pos + offset * fraction
				ang = Angle(pose.ang.p, pose.ang.y, -90 * fraction)
			end

			manager:setPose(pose.key, pos, ang)
		end
	end

	for index, key in ipairs(self.waitPreviewKeys) do
		local pos, ang = self:waitPreviewPose(index, #self.waitPreviewKeys)
		if pos then manager:setPose(key, pos, ang) end
	end
end

function GameRiichi:banner()
	local snapshot = self.snapshot
	local active = snapshot.turn and (snapshot.players or {})[snapshot.turn]
	if self.pendingAt then return DarkRP.getPhrase("riichi_sending") end
	if snapshot.paused then return DarkRP.getPhrase("riichi_paused") end
	local text = DarkRP.getPhrase("riichi_phase_" .. (snapshot.phase or "waiting"))
	if snapshot.phase == "discard" and active then text = DarkRP.getPhrase("riichi_turn", seatName(active, snapshot.turn)) end
	if snapshot.deadline then text = DarkRP.getPhrase("riichi_deadline", text, math.max(0, math.ceil(snapshot.deadline - CurTime()))) end
	return text
end

function GameRiichi:drawControls(plate)
	for _, control in ipairs(self.controls) do
		if control.plate == plate then
			local hovered = self.hover and self.hover.control == control
			local disabled = self.localSeat == 0 or (control.action or control.ui == "riichi") and (self.pendingAt or self.snapshot.paused)
			draw.RoundedBox(7, control.x, control.y, control.w, control.h, hovered and not disabled and hoverColor or buttonColor)
			draw.SimpleText(control.label, "RiichiTableAction", control.x + control.w / 2, control.y + control.h / 2,
				disabled and muted or ivory, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

function GameRiichi:drawCenter()
	cam.Start3D2D(self.ent:LocalToWorld(Vector(0, 0, RiichiWorld.tableTop + .14)), self.ent:GetAngles(), .025)
		surface.SetDrawColor(centerColor)
		surface.DrawRect(-240, -240, 480, 480)
		surface.SetDrawColor(centerInset)
		surface.DrawRect(-200, -200, 400, 400)
		surface.SetDrawColor(ink)
		surface.DrawOutlinedRect(-200, -200, 400, 400, 2)
		draw.NoTexture()
		for _, shape in ipairs(yinYangShapes) do
			surface.SetDrawColor(shape.color)
			surface.DrawPoly(shape.vertices)
		end
	cam.End3D2D()

	for seat = 1, 4 do
		local record = (self.snapshot.players or {})[seat] or {}
		local wind = record.seatWind or (28 + (seat - (self.snapshot.dealer or 1)) % 4)
		local windIndex = wind - 27
		local dealer = seat == (self.snapshot.dealer or 1)
		local ang = Angle(0, (seat - 1) * 90, 0)
		local pos = Vector(0, 0, RiichiWorld.tableTop + .16)
		cam.Start3D2D(self.ent:LocalToWorld(pos), self.ent:LocalToWorldAngles(ang), .025)
			if self.snapshot.turn == seat then
				draw.NoTexture()
				surface.SetDrawColor(turnColor)
				surface.DrawPoly(turnArrow)
			end

			surface.SetDrawColor(dealer and dealerColor or ivory)
			surface.DrawRect(-44, 78, 88, 88)
			draw.SimpleText(windGlyphs[windIndex] or "?", "RiichiWindGlyph", 0, 122,
				dealer and ivory or ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(windLabels[windIndex] or "?", "RiichiWindLabel", 0, 220, ivory, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			if record.riichi then
				draw.RoundedBox(3, -100, 176, 200, 16, ivory)
				draw.RoundedBox(7, -7, 177, 14, 14, dealerColor)
			end
		cam.End3D2D()
	end
end

function GameRiichi:drawRound()
	local windIndex = (self.snapshot.roundWind or 28) - 27
	local windName = windLabels[windIndex] or "?"
	local pos = self.ent:LocalToWorld(Vector(19, 19, RiichiWorld.tableTop + .16))
	cam.Start3D2D(pos, self.ent:LocalToWorldAngles(Angle(0, 90, 0)), .025)
		surface.SetDrawColor(ivory)
		surface.DrawRect(-190, -90, 380, 180)
		surface.SetDrawColor(roundColor)
		surface.DrawRect(-182, -82, 364, 164)
		draw.SimpleText(windName:sub(1, 1) .. windName:sub(2):lower() .. " " .. (self.snapshot.round or 1),
			"RiichiTableTitle", 70, -42, ivory, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		surface.SetDrawColor(ivory)
		surface.DrawRect(-12, 8, 16, 38)
		surface.DrawRect(90, 8, 16, 38)
		draw.RoundedBox(5, -9, 21, 10, 10, dealerColor)
		for row = 0, 2 do
			for column = 0, 1 do draw.RoundedBox(1, 93 + column * 6, 13 + row * 10, 4, 4, ink) end
		end
		draw.SimpleText(tostring(self.snapshot.sticks or 0), "RiichiTableTitle", 36, 28, ivory, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(tostring(self.snapshot.honba or 0), "RiichiTableTitle", 142, 28, ivory, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(windGlyphs[windIndex] or "?", "RiichiRoundGlyph", -110, 0, ivory, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

function GameRiichi:drawTranslucent()
	if self.removed or not IsValid(self.ent) then return end
	if EyePos():DistToSqr(self.ent:GetPos()) > 1024 ^ 2 then return end
	if self.overview or (self.overviewFraction or 0) > .01 then return end
	local result = self.snapshot.result
	if not result then return end
	local pos = self.ent:LocalToWorld(Vector(0, 0, RiichiWorld.tableTop + 30))
	local delta = EyePos() - pos
	local ang = Angle(0, math.deg(math.atan2(delta.y, delta.x)) + 90, 90)
	local points = 0
	for _, amount in ipairs(result.delta or {}) do points = points + math.max(0, amount) end
	local tone = render.GetToneMappingScaleLinear()
	render.SetToneMappingScaleLinear(tableTone)

	cam.Start3D2D(pos, ang, .05)
		surface.SetDrawColor(plateColor)
		surface.DrawRect(-320, -260, 640, 520)
		draw.SimpleText(result.title or "", "RiichiTableTitle", 0, -240, ivory, TEXT_ALIGN_CENTER)
		local firstLine = (self.resultPage - 1) * 11 + 1
		for index = firstLine, math.min(#self.centerLines, firstLine + 10) do
			draw.SimpleText(self.centerLines[index], "RiichiTableBody", -292, -180 + (index - firstLine) * 29, ivory)
		end
		if self.pageCount > 1 then
			draw.SimpleText(self.resultPage .. " / " .. self.pageCount, "RiichiTableSmall", 0, 150, muted, TEXT_ALIGN_CENTER)
		end
		draw.SimpleText(DarkRP.getPhrase("riichi_result_points", points), "RiichiResultPoints", 0, 180, ivory, TEXT_ALIGN_CENTER)
	cam.End3D2D()
	render.SetToneMappingScaleLinear(tone)
end

function GameRiichi:draw()
	if self.removed then return end
	if EyePos():DistToSqr(self.ent:GetPos()) > 1024 ^ 2 then return end

	local tone = render.GetToneMappingScaleLinear()
	local oldRed, oldGreen, oldBlue = render.GetColorModulation()
	local daylight = tod and math.Clamp(tod.GetLight(), 0, 1) or 1
	local sideLight = .12 + .06 * daylight
	local faceLight = .48 + .42 * daylight
	render.SetToneMappingScaleLinear(tableTone)
	-- Follow daylight gently without inheriting map lights, glare or HDR exposure.
	render.SuppressEngineLighting(true)
	render.SetLocalModelLights()
	for _, actor in pairs(self.ent.csman.actors) do
		if IsValid(actor) then
			local faceNormal = actor:GetAngles():Right()
			for direction, normal in ipairs(tileLightDirections) do
				local light = sideLight + (faceLight - sideLight) * math.abs(faceNormal:Dot(normal))
				render.SetModelLighting(direction - 1, light, light, light)
			end

			local color = actor:GetColor()
			render.SetColorModulation(color.r / 255, color.g / 255, color.b / 255)
			actor:DrawModel()
		end
	end

	render.SetColorModulation(oldRed, oldGreen, oldBlue)
	render.ResetModelLighting(0, 0, 0)
	render.SuppressEngineLighting(false)

	for seat = 1, 4 do
		local record = (self.snapshot.players or {})[seat] or {}
		local name, points = seatName(record, seat), tostring(record.points or 25000)
		surface.SetFont("RiichiSeatName")
		local nameWidth, nameHeight = surface.GetTextSize(name)
		surface.SetFont("RiichiSeatPoints")
		local pointsWidth, pointsHeight = surface.GetTextSize(points)
		surface.SetFont("RiichiSeatPointSymbol")
		local symbolWidth, symbolHeight = surface.GetTextSize("点")
		local lineHeight = math.max(pointsHeight, symbolHeight)
		local scale = math.min(.035, 16.5 / math.max(1, nameWidth, pointsWidth + symbolWidth),
			3.5 / math.max(1, nameHeight + 6 + lineHeight))
		local ang = Angle(0, (seat - 1) * 90, 0)
		local pos = Vector(-31.75, -38.75, 32.14)
		pos:Rotate(ang)
		cam.Start3D2D(self.ent:LocalToWorld(pos), self.ent:LocalToWorldAngles(ang), scale)
			draw.SimpleText(name, "RiichiSeatName", 0, 0, ivory, TEXT_ALIGN_CENTER)
			local x, y = -(pointsWidth + symbolWidth) / 2, nameHeight + 6 + lineHeight / 2
			draw.SimpleText(points, "RiichiSeatPoints", x, y, ivory, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText("点", "RiichiSeatPointSymbol", x + pointsWidth, y, ivory, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end

	self:drawCenter()
	self:drawRound()
	if self.localSeat > 0 then
		local pos, ang, scale = self:plateTransform("actions")
		cam.Start3D2D(pos, ang, scale)
			self:drawControls("actions")
		cam.End3D2D()
	end
	render.SetToneMappingScaleLinear(tone)
end

function GameRiichi:hudPaint()
	if not self:isSeated() then return end
	draw.BeautyText(self:banner(), "nx_hud", "nx_hud_shadow", ScrW() / 2, yscale(32), gold, .5, 0)
	local roundKey = self.snapshot.roundWind == 29 and "riichi_south_round" or "riichi_round"
	draw.BeautyText(DarkRP.getPhrase(roundKey, self.snapshot.round or 1, self.snapshot.honba or 0, self.snapshot.sticks or 0)
		.. " | " .. DarkRP.getPhrase("riichi_wall", self.snapshot.wallCount or 0),
		"nx_hud_small", "nx_hud_small_shadow", ScrW() / 2, yscale(64), ivory, .5, 0)

	if self.shanten ~= nil then
		local noYaku = self.shanten < 0 and self.snapshot.noYaku == true
		local key = self.shanten < 0 and (noYaku and "riichi_no_yaku" or "riichi_hand_complete")
			or self.shanten == 0 and "riichi_tenpai" or "riichi_shanten"
		draw.BeautyText(DarkRP.getPhrase(key, self.shanten), "nx_hud", "nx_hud_shadow", ScrW() / 2, ScrH() - yscale(108),
			noYaku and noYakuColor or self.shanten <= 0 and tenpaiColor or ivory, .5, 0)
	end

	draw.BeautyText(DarkRP.getPhrase(self.cursorEnabled and "riichi_cursor_hint" or "riichi_aim_hint"),
		"nx_hud_small", "nx_hud_small_shadow", ScrW() / 2, ScrH() - yscale(64), ivory, .5, 0)
	if self.hover and self.hover.pose then
		local x, y = ScrW() / 2, ScrH() / 2
		if self.cursorEnabled then x, y = gui.MousePos() end
		draw.BeautyText(tileShort(self.hover.pose.tile), "nx_hud", "nx_hud_shadow", x, y + yscale(22), gold, .5, 0)
	end
end

function GameRiichi:onRemove()
	if self.removed then return end
	if not (RiichiCamera and RiichiCamera.releaseCursor and RiichiCamera.releaseCursor(self)) then self:setCursor(false) end
	RiichiAudio.stop(self)
	if IsValid(self.ent) and self.ent.game == self then
		self.ent.csman:setState({})
		self.ent:SetRenderBounds(self.oldRenderMins, self.oldRenderMaxs)
	end
	self.removed = true
	self.hover = nil
	self.pendingAt = nil
end

function GameRiichi:RPC_State()
	local snapshot = net.ReadTable()
	if not istable(snapshot) then return end
	self.snapshot = snapshot
	self.pendingAt = nil
	self.riichiMode = false
	self.resultPage = 1
	-- Responses may change legal actions without changing the shared revision.
	self:rebuildWorld()
	RiichiAudio.update(self)
end

function GameRiichi:RPC_Sound()
	local event, seat, voice = net.ReadString(), net.ReadUInt(3), net.ReadUInt(3)
	if seat < 1 or seat > 4 or event == "join" or event == "turn" or event == "prompt" then return end
	RiichiAudio.play(self, event, seat, voice)
end

function GameRiichi:RPC_RonImpact()
	local from, kind, index, tile = net.ReadUInt(3), net.ReadUInt(2), net.ReadUInt(8), net.ReadUInt(6)
	if self.removed or self.snapshot.phase ~= "result" then return end
	if from < 1 or from > 4 or kind > 2 or index < 1 or not RiichiRules.tileType(tile) then return end
	if tile > 34 and self.snapshot.rulesVersion ~= 2 then return end
	local target
	for _, pose in ipairs(self.poses) do
		if pose.seat == from then
			if kind == 0 and pose.kind == "discard" and pose.index == index and pose.tile == tile
				or kind > 0 and pose.kind == "hand" and pose.index == index and (pose.hidden or pose.tile == tile) then
				target = pose
				break
			end
		end
	end
	if not target then return end
	local pos, ang = self:modelTransform(target)
	RiichiRon.play(pos + ang:Right() * .5 + ang:Up() * (RiichiWorld.tileMaxs.z / 2), ang:Right())
end

