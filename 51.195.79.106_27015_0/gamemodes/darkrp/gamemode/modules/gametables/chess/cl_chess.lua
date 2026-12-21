-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/chess/cl_chess.lua
GameChess = class(GameChessSH) -- cl

local models = {
	[true] = {
		"models/props_phx/games/chess/white_pawn.mdl",
		"models/props_phx/games/chess/white_knight.mdl",
		"models/props_phx/games/chess/white_bishop.mdl",
		"models/props_phx/games/chess/white_rook.mdl",
		"models/props_phx/games/chess/white_queen.mdl",
		"models/props_phx/games/chess/white_king.mdl",
	},
	[false] = {
		"models/props_phx/games/chess/black_pawn.mdl",
		"models/props_phx/games/chess/black_knight.mdl",
		"models/props_phx/games/chess/black_bishop.mdl",
		"models/props_phx/games/chess/black_rook.mdl",
		"models/props_phx/games/chess/black_queen.mdl",
		"models/props_phx/games/chess/black_king.mdl",
	},
}

-- Measured checker mesh after the model's root-bone rotation and .1 scale.
local cellWidth, cellDepth = 25.93743 / 8, 25.67805 / 8
local boardHeight = 34.48068
-- The wooden rim is higher than the checker surface (measured top: 34.81080).
local labelHeight = 34.85
local markerColor = Color(80, 240, 145, 255)
local markerOutline = Color(12, 30, 21, 230)
local promotionClasses = {5, 4, 3, 2}
local ivory, muted = Color(237, 241, 247), Color(168, 183, 203)
local gold = Color(255, 207, 85)
local arrowColor = Color(255, 192, 65, 210)

surface.CreateFont("ChessCoordinate", {font = "Roboto", size = 90, weight = 700})

function GameChess:constructor(ent)
	self.ent = ent
	self.figures = {}
	self.figuresSeq = {}
	self.board = {}
	self:stateUpdated()
end

function GameChess:localVehicle()
	local pl = LocalPlayer()
	if self.removed or not IsValid(self.ent) or not IsValid(pl) then return end
	if not pl:Alive() or pl:GetViewEntity() ~= pl or self.ent.game ~= self then return end
	local vehicle = pl:GetVehicle()
	if IsValid(vehicle) and vehicle:GetParent() == self.ent then return vehicle end
end

function GameChess:inputBlocked()
	local pl = LocalPlayer()
	if gui.IsGameUIVisible() or (IsValid(pl) and pl:IsTyping()) or IsValid(vgui.GetKeyboardFocus()) then return true end
	if IsValid(self.ent) and IsValid(self.ent.settingsFrame) then return true end
	if not vgui.CursorVisible() then return false end
	local panel = vgui.GetHoveredPanel()
	return IsValid(panel) and panel ~= vgui.GetWorldPanel() and panel:GetName() ~= "CGModBase"
end

function GameChess:updateLastMove(from, to)
	if self.lastMoveFrom == from and self.lastMoveTo == to then return end
	self.lastMoveFrom, self.lastMoveTo, self.lastMoveArrow = from, to, nil
	if from == 0 or to == 0 then return end
	local fromX, fromY = self:code2coords(from)
	local toX, toY = self:code2coords(to)
	local x, y = (fromX - 4.5) * cellWidth * 100, (4.5 - fromY) * cellDepth * 100
	local dx, dy = (toX - fromX) * cellWidth * 100, (fromY - toY) * cellDepth * 100
	local length = math.sqrt(dx * dx + dy * dy)
	local ux, uy = dx / length, dy / length
	local tipX, tipY = x + dx - ux * 65, y + dy - uy * 65
	local neckX, neckY = tipX - ux * 145, tipY - uy * 145
	self.lastMoveArrow = {
		{
			{x = x + uy * 30, y = y - ux * 30},
			{x = neckX + uy * 30, y = neckY - ux * 30},
			{x = neckX - uy * 30, y = neckY + ux * 30},
			{x = x - uy * 30, y = y + ux * 30},
		},
		{
			{x = neckX + uy * 100, y = neckY - ux * 100},
			{x = tipX, y = tipY},
			{x = neckX - uy * 100, y = neckY + ux * 100},
		},
	}
end

function GameChess:drawBoardLabels()
	local vehicle = self:localVehicle()
	local reader = vehicle and vehicle:GetLocalPos() or self.ent:WorldToLocal(EyePos())
	local flipped = reader.y > 0
	local angle = self.ent:LocalToWorldAngles(Angle(0, flipped and 180 or 0, 0))
	cam.Start3D2D(self.ent:LocalToWorld(Vector(0, 0, labelHeight)), angle, .01)
		for index = 1, 8 do
			local file = string.char(96 + (flipped and 9 - index or index))
			local rank = tostring(flipped and index or 9 - index)
			local x, y = (index - 4.5) * cellWidth * 100, (index - 4.5) * cellDepth * 100
			for _, side in ipairs({-1, 1}) do
				draw.SimpleTextOutlined(file, "ChessCoordinate", x, side * cellDepth * 425, ivory,
					TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, color_black)
				draw.SimpleTextOutlined(rank, "ChessCoordinate", side * cellWidth * 425, y, ivory,
					TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, color_black)
			end
		end
	cam.End3D2D()
end

function GameChess:hudPaint()
	local vehicle = self:localVehicle()
	if not vehicle or self.revision == nil then return end
	local myTurn = self.open and self.whitesGo == (vehicle:GetLocalPos().y < 0)
	local key = self.open and (myTurn and "gametable_chess_your_turn" or "gametable_chess_opponent_turn")
		or "gametable_chess_" .. self.result
	draw.BeautyText(DarkRP.getPhrase(key), "nx_hud", "nx_hud_shadow", ScrW() / 2, yscale(35),
		myTurn and gold or ivory, .5, 0)

	if self.open then
		draw.BeautyText(DarkRP.getPhrase(self.whitesGo and "gametable_chess_white_turn" or "gametable_chess_black_turn"),
			"nx_hud_small", "nx_hud_small_shadow", ScrW() / 2, yscale(66), muted, .5, 0)
	end

	draw.BeautyText(DarkRP.getPhrase("gametable_chess_controls"), "nx_hud_small", "nx_hud_small_shadow",
		ScrW() / 2, ScrH() - yscale(40), ivory, .5, 0)
end

function GameChess:stateUpdated()
	local manager = self.ent.csman
	local ns = {
		board = {
			model = "models/props_phx/games/chess/board.mdl",
			pos = Vector(0, -.11789, 32.5),
			ang = Angle(-90, 0, 0),
			scale = .1,
			speed = 0,
		},
	}
	self.motions = self.motions or {}
	for _, fig in ipairs(self.figuresSeq) do
		local target = fig.isAlive
			and self:getPosForFigure(self:code2coords(fig.pos))
			or self:getPosDeadFigure(fig, fig.captureIndex)
		local angle = Angle(0, fig.isLight and 90 or -90, 0)
		local previous = manager.state[fig.cskey]
		local actor = manager.actors[fig.cskey]
		if not IsValid(actor) then self.motions[fig.cskey] = nil end

		if previous and IsValid(actor) and (previous.targetPos or previous.pos):DistToSqr(target) > .000001 then
			local moved = previous.square ~= nil and previous.square ~= fig.pos
			local taken = previous.alive == true and not fig.isAlive
			self.motions[fig.cskey] = {
				from = actor:GetLocalPos(),
				angle = actor:GetLocalAngles(),
				started = CurTime() + (taken and .18 or 0),
				duration = taken and .58 or moved and .42 or .16,
				height = taken and 3 or moved and (fig.class == 2 and 4 or 1.5) or 0,
				tilt = taken and 32 or moved and (fig.class == 2 and -12 or -5) or 0,
			}
		end

		ns[fig.cskey] = {
			model = models[fig.isLight][fig.class],
			pos = self.motions[fig.cskey] and actor:GetLocalPos() or target,
			ang = self.motions[fig.cskey] and actor:GetLocalAngles() or angle,
			targetPos = target,
			targetAngle = angle,
			square = fig.pos,
			alive = fig.isAlive,
			scale = .1,
			speed = 0,
		}
	end

	if self.pendingPromotion then
		for index, class in ipairs(promotionClasses) do
			ns["promotion" .. index] = {
				model = models[self.pickedFigure.isLight][class],
				pos = Vector((index - 2.5) * cellWidth, 0, boardHeight + 6.025),
				ang = Angle(0, self.pickedFigure.isLight and 90 or -90, 0),
				scale = .1,
			}
		end
	end

	manager:setState(ns)
	manager.actors.board:SetLocalPos(ns.board.pos)
end

function GameChess:think()
	if self.pickedFigure then
		local vehicle = self:localVehicle()

		if not vehicle or self.pickedFigure.isLight ~= (vehicle:GetLocalPos().y < 0) then
			self:clearSelection()
			self:stateUpdated()
		end
	end

	local manager = self.ent.csman

	for key, motion in pairs(self.motions or {}) do
		local actor, data = manager.actors[key], manager.state[key]

		if not IsValid(actor) or not data then
			self.motions[key] = nil
		else
			local fraction = math.Clamp((CurTime() - motion.started) / motion.duration, 0, 1)
			local eased = fraction * fraction * (3 - 2 * fraction)
			local arc = math.sin(math.pi * fraction)
			data.pos = LerpVector(eased, motion.from, data.targetPos) + vector_up * (arc * motion.height)
			data.ang = LerpAngle(eased, motion.angle, data.targetAngle)
			data.ang.r = data.ang.r + arc * motion.tilt
			actor:SetLocalPos(data.pos)
			actor:SetLocalAngles(data.ang)
			if fraction == 1 then self.motions[key] = nil end
		end
	end
end

function GameChess:drawTranslucent()
	if self.ent:GetPos():DistToSqr(EyePos()) > 512 ^ 2 then return end
	self:drawBoardLabels()
	if self.pendingPromotion then
		if not self:localVehicle() then return end
		local width, depth = cellWidth * 100, cellDepth * 100
		local x, y = self:getCursor(boardHeight + 6)
		local choice = x and math.abs(x) < cellWidth * 2 and math.abs(y) < cellDepth and math.floor(x / cellWidth + 2) + 1
		cam.Start3D2D(self.ent:LocalToWorld(Vector(0, 0, boardHeight + 6)), self.ent:GetAngles(), .01)
			surface.SetDrawColor(16, 25, 34, 245)
			surface.DrawRect(-width * 2, -depth, width * 4, depth * 2)
			if choice then
				surface.SetDrawColor(100, 205, 255, 255)
				surface.DrawOutlinedRect((choice - 3) * width + 10, -depth + 10, width - 20, depth * 2 - 20, 20)
			end
			draw.SimpleText(DarkRP.getPhrase("gametable_chess_promotion"), "DermaLarge", 0, -depth + 20, color_white, TEXT_ALIGN_CENTER)
		cam.End3D2D()
		return
	end

	-- Surface coordinates are integers; use a fine grid to avoid asymmetric cell rounding.
	local width, depth = cellWidth * 100, cellDepth * 100
	cam.Start3D2D(self.ent:LocalToWorld(Vector(0, 0, boardHeight + .025)), self.ent:GetAngles(), .01)
		if self.lastMoveArrow and not next(self.motions or {}) then
			draw.NoTexture()
			surface.SetDrawColor(arrowColor)
			for _, polygon in ipairs(self.lastMoveArrow) do surface.DrawPoly(polygon) end
		end

		if self.pickFrom then
			local x, y = self:code2coords(self.pickFrom)
			surface.SetDrawColor(255, 192, 65, 145)
			surface.DrawRect((x - 5) * width, (4 - y) * depth, width, depth)
			surface.SetDrawColor(255, 207, 85, 255)
			surface.DrawOutlinedRect((x - 5) * width + 10, (4 - y) * depth + 10, width - 20, depth - 20, 20)
		end

		for _, square in ipairs(self.displayMoves or {}) do
			local x, y = self:code2coords(square)
			local px, py = (x - 4.5) * width, (4.5 - y) * depth

			if self.board[square] then
				surface.SetDrawColor(255, 85, 65, 100)
				surface.DrawRect(px - width / 2, py - depth / 2, width, depth)
				surface.SetDrawColor(255, 105, 75, 255)
				surface.DrawOutlinedRect(px - width / 2 + 10, py - depth / 2 + 10, width - 20, depth - 20, 30)
			else
				draw.RoundedBox(70, px - 70, py - 70, 140, 140, markerOutline)
				draw.RoundedBox(50, px - 50, py - 50, 100, 100, markerColor)
			end
		end

		local x, y = self:getHighlight()

		if x then
			surface.SetDrawColor(65, 175, 255, 100)
			surface.DrawRect((x - 5) * width, (4 - y) * depth, width, depth)
			surface.SetDrawColor(100, 205, 255, 255)
			surface.DrawOutlinedRect((x - 5) * width + 10, (4 - y) * depth + 10, width - 20, depth - 20, 20)
		end
	cam.End3D2D()
end

function GameChess:getCursor(height)
	local aim = EyeVector()
	if vgui.CursorVisible() then aim = gui.ScreenToVector(gui.MousePos()) end
	local origin = EyePos()
	local hit = util.IntersectRayWithPlane(origin, aim, self.ent:LocalToWorld(Vector(0, 0, height or boardHeight)), self.ent:GetUp())
	if not hit or origin:DistToSqr(hit) > 256 ^ 2 then return end

	local pos = self.ent:WorldToLocal(hit)
	if not height and (math.abs(pos.x) >= cellWidth * 4 or math.abs(pos.y) >= cellDepth * 4) then return end
	if util.TraceLine({start = origin, endpos = hit, filter = {LocalPlayer(), self.ent}}).Hit then return end

	return pos.x, pos.y
end

function GameChess:getHighlight()
	local x, y = self:getCursor()

	if x then
		return math.floor(x / cellWidth + 4) + 1, math.floor(y / cellDepth + 4) + 1
	end
end

function GameChess:getPosForFigure(x, y)
	return Vector((x - 4.5) * cellWidth, (y - 4.5) * cellDepth, boardHeight)
end

function GameChess:getPosDeadFigure(fig, index)
	local slot = (index or 1) - 1
	return Vector((17 + math.floor(slot / 8) * 3.5) * (fig.isLight and -1 or 1), (slot % 8 - 3.5) * 3.2, 32.55)
end

function GameChess:clearSelection()
	if self.pickedFigure then self.pickedFigure.picked = nil end
	self.pickFrom, self.pickedFigure, self.displayMoves, self.pendingPromotion = nil, nil, nil, nil
end

function GameChess:submitMove(to, promotion)
	self:RPC("Move")
		net.WriteUInt(self.pickFrom, 8)
		net.WriteUInt(to, 8)
		net.WriteUInt(self.revision, 32)
		net.WriteUInt(promotion or 0, 3)
	self:EndRPC()
	self:clearSelection()
	self:stateUpdated()
end

function GameChess:mousePress(key)
	self:keyPress(key)
end

function GameChess:keyPress(key)
	if key ~= MOUSE_LEFT and key ~= MOUSE_RIGHT then return end
	if self.lastClickFrame == FrameNumber() then return end
	self.lastClickFrame = FrameNumber()
	local vehicle = self:localVehicle()
	if not vehicle then return end
	if self:inputBlocked() then return end

	local isLight = vehicle:GetLocalPos().y < 0
	if not self.open or self.revision == nil or isLight ~= self.whitesGo then return end

	if key == MOUSE_RIGHT then
		self:clearSelection()
		self:stateUpdated()
		return
	end

	if self.pendingPromotion then
		local x, y = self:getCursor(boardHeight + 6)
		if not x or math.abs(x) >= cellWidth * 2 or math.abs(y) >= cellDepth then return end
		self:submitMove(self.pendingPromotion, promotionClasses[math.floor(x / cellWidth + 2) + 1])
		return
	end

	local x, y = self:getHighlight()
	if not x then return end
	local pos = self:coords2code(x, y)
	local fig = self.board[pos]

	if fig and fig.isLight == isLight and pos ~= self.pickFrom then
		self:clearSelection()
		self.pickFrom, self.pickedFigure = pos, fig
		fig.picked = true
		self.displayMoves = fig:getMoves()
	elseif self.pickedFigure and table.iHasValue(self.displayMoves, pos) then
		if self.pickedFigure.class == 1 and y == (isLight and 8 or 1) then
			self.pendingPromotion = pos
		else
			self:submitMove(pos)
			return
		end
	else
		self:clearSelection()
	end

	self:stateUpdated()
end

function GameChess:RPC_State()
	local revision, whitesGo, open, result = net.ReadUInt(32), net.ReadBool(), net.ReadBool(), net.ReadString()
	local lastMoveFrom, lastMoveTo = net.ReadUInt(7), net.ReadUInt(7)
	local figures, sequence, board = {}, {}, {}
	local valid = lastMoveFrom <= 64 and lastMoveTo <= 64
		and (lastMoveFrom == 0 and lastMoveTo == 0 or lastMoveFrom > 0 and lastMoveTo > 0 and lastMoveFrom ~= lastMoveTo)

	ray.ReadList(function()
		local id = net.ReadUInt(8)
		local class = net.ReadUInt(8)
		local isLight = net.ReadBool()
		local isAlive = net.ReadBool()
		local pos = net.ReadUInt(7)
		local captureIndex
		if not isAlive then captureIndex = net.ReadUInt(5) end

		local didDoubleMove
		local hasEverMoved

		if class == 1 then
			didDoubleMove = net.ReadBool()
		end

		if class == 4 or class == 6 then
			hasEverMoved = net.ReadBool()
		end

		if not models[isLight][class] or figures[id] or (isAlive and (pos < 1 or pos > 64 or board[pos]))
			or (not isAlive and (pos ~= 0 or captureIndex < 1 or captureIndex > 16)) then
			valid = false
			return true
		end

		local ex = ChessFigure(self, class, isLight, pos, id)
		ex.isAlive, ex.captureIndex, ex.didDoubleMove, ex.hasEverMoved = isAlive, captureIndex, didDoubleMove, hasEverMoved
		ex.cskey = "fig" .. id
		figures[id] = ex
		table.insert(sequence, ex)
		if isAlive then board[pos] = ex end

		return true
	end)

	if not valid or self.revision and revision < self.revision then return end
	self:clearSelection()
	self.revision, self.whitesGo, self.open, self.result = revision, whitesGo, open, result
	self.figures, self.figuresSeq, self.board = figures, sequence, board
	self:updateLastMove(lastMoveFrom, lastMoveTo)
	self:stateUpdated()
end

