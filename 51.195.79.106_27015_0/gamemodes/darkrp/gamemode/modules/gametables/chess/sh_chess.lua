-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/chess/sh_chess.lua
GameChessSH = class(BaseTableGame) -- sh

function GameChessSH:code2coords(code)
	return (code - 1) % 8 + 1, math.floor((code - 1) / 8) + 1
end

function GameChessSH:coords2code(x, y)
	return (y - 1) * 8 + x
end

local function boundsFailed(x, y)
	return x < 1 or x > 8 or y < 1 or y > 8
end

function GameChessSH:BoundsFailed(x, y)
	return boundsFailed(x, y)
end

-- Board keys, not figure.pos, describe positions in hypothetical boards.
function GameChessSH:isSquareAttacked(square, byLight, board)
	board = board or self.board
	local x, y = self:code2coords(square)

	for from, fig in pairs(board) do
		if fig.isLight == byLight then
			local fx, fy = self:code2coords(from)
			local dx, dy = x - fx, y - fy
			local ax, ay = math.abs(dx), math.abs(dy)

			if fig.class == 1 and ax == 1 and dy == (byLight and 1 or -1) then return true end
			if fig.class == 2 and (ax == 1 and ay == 2 or ax == 2 and ay == 1) then return true end
			if fig.class == 6 and math.max(ax, ay) == 1 then return true end

			local diagonal = ax == ay and ax > 0
			local straight = (dx == 0 or dy == 0) and ax + ay > 0

			if (diagonal and (fig.class == 3 or fig.class == 5))
				or (straight and (fig.class == 4 or fig.class == 5)) then
				local stepX = dx == 0 and 0 or dx / ax
				local stepY = dy == 0 and 0 or dy / ay
				local blocked = false

				for distance = 1, math.max(ax, ay) - 1 do
					if board[self:coords2code(fx + stepX * distance, fy + stepY * distance)] then
						blocked = true
						break
					end
				end

				if not blocked then return true end
			end
		end
	end

	return false
end

function GameChessSH:isInCheck(isLight, board)
	board = board or self.board

	for square, fig in pairs(board) do
		if fig.class == 6 and fig.isLight == isLight then
			return self:isSquareAttacked(square, not isLight, board)
		end
	end

	return false
end

local function hasCastlingRight(game, board, isLight, rookX)
	local row = isLight and 1 or 8
	local king = board[game:coords2code(5, row)]
	local rook = board[game:coords2code(rookX, row)]
	return king and king.class == 6 and king.isLight == isLight and not king.hasEverMoved
		and rook and rook.class == 4 and rook.isLight == isLight and not rook.hasEverMoved
end

function GameChessSH:getPositionKey()
	local parts = {}

	for square = 1, 64 do
		local fig = self.board[square]
		parts[square] = fig and tostring(fig.class + (fig.isLight and 0 or 6)) or "0"
	end

	table.insert(parts, self.whitesGo and "w" or "b")

	for _, isLight in ipairs({true, false}) do
		for _, rookX in ipairs({1, 8}) do
			table.insert(parts, hasCastlingRight(self, self.board, isLight, rookX) and "1" or "0")
		end
	end

	local enPassant = {}

	for square = 1, 64 do
		local fig = self.board[square]

		if fig and fig.class == 1 and fig.isLight == self.whitesGo then
			local x, y = self:code2coords(square)
			local eligible = false

			if y == (fig.isLight and 5 or 4) then
				for _, file in ipairs({x - 1, x + 1}) do
					local adjacent = file >= 1 and file <= 8 and self.board[self:coords2code(file, y)]
					if adjacent and adjacent.class == 1 and adjacent.isLight ~= fig.isLight and adjacent.didDoubleMove then eligible = true end
				end
			end

			if eligible then
				for _, target in ipairs(fig:getMoves()) do
					local targetX = self:code2coords(target)
					if targetX ~= x and not self.board[target] then enPassant[target] = true end
				end
			end
		end
	end

	for square = 1, 64 do
		if enPassant[square] then table.insert(parts, "e" .. square) end
	end

	return table.concat(parts, ":")
end

function GameChessSH:isDeadPosition()
	local minorCount, bishopColor = 0, nil
	local bishopsOnly = true
	local kings = {[true] = 0, [false] = 0}

	for square, fig in pairs(self.board) do
		if fig.class == 6 then
			kings[fig.isLight] = kings[fig.isLight] + 1
		elseif fig.class == 2 or fig.class == 3 then
			minorCount = minorCount + 1

			if fig.class == 2 then
				bishopsOnly = false
			else
				local x, y = self:code2coords(square)
				local color = (x + y) % 2
				if bishopColor ~= nil and bishopColor ~= color then bishopsOnly = false end
				bishopColor = color
			end
		else
			return false
		end
	end

	return kings[true] == 1 and kings[false] == 1 and (minorCount <= 1 or bishopsOnly)
end

ChessFigure = class()

function ChessFigure:constructor(game, class, isLight, pos, id)
	self.game = game
	self.class = class
	self.isLight = isLight
	self.pos = pos
	self.isAlive = true

	if SERVER then
		self.id = self.game.counter
		self.game.counter = self.game.counter + 1
	else
		self.id = id
	end
end

local function figureSquare(fig, board)
	if board[fig.pos] == fig then return fig.pos end

	for square, occupant in pairs(board) do
		if occupant == fig then return square end
	end
end

local function futureBoard(fig, from, to, board)
	local game = fig.game
	local future = table.CopyShallow(board)
	local x, y = game:code2coords(from)
	local targetX, targetY = game:code2coords(to)
	future[from] = nil
	future[to] = fig

	if fig.class == 1 and x ~= targetX and not board[to] then
		future[game:coords2code(targetX, y)] = nil
	elseif fig.class == 6 and math.abs(targetX - x) == 2 then
		local rookFrom = game:coords2code(targetX == 3 and 1 or 8, targetY)
		future[game:coords2code(targetX == 3 and 4 or 6, targetY)] = board[rookFrom]
		future[rookFrom] = nil
	end

	return future
end

function ChessFigure:CheckIfMoveOpensKing(nextPos, board)
	board = board or self.game.board
	local from = figureSquare(self, board)
	if not from then return false end
	return self.game:isInCheck(self.isLight, futureBoard(self, from, nextPos, board))
end

function ChessFigure:getMoves(dontCheckKing, board)
	board = board or self.game.board
	local from = figureSquare(self, board)
	local moves = {}
	if not from then return moves end

	local game = self.game
	local x, y = game:code2coords(from)

	local function add(targetX, targetY)
		if boundsFailed(targetX, targetY) then return end
		local target = game:coords2code(targetX, targetY)
		local occupant = board[target]
		if occupant and (occupant.isLight == self.isLight or occupant.class == 6) then return end

		if dontCheckKing or not game:isInCheck(self.isLight, futureBoard(self, from, target, board)) then
			table.insert(moves, target)
		end
	end

	local function addLine(stepX, stepY)
		for distance = 1, 7 do
			local targetX, targetY = x + distance * stepX, y + distance * stepY
			if boundsFailed(targetX, targetY) then break end
			add(targetX, targetY)
			if board[game:coords2code(targetX, targetY)] then break end
		end
	end

	if self.class == 1 then
		local direction = self.isLight and 1 or -1
		local startRow = self.isLight and 2 or 7

		if not boundsFailed(x, y + direction) and not board[game:coords2code(x, y + direction)] then
			add(x, y + direction)
			if y == startRow and not board[game:coords2code(x, y + direction * 2)] then add(x, y + direction * 2) end
		end

		for _, stepX in ipairs({-1, 1}) do
			local targetX, targetY = x + stepX, y + direction

			if not boundsFailed(targetX, targetY) then
				local occupant = board[game:coords2code(targetX, targetY)]
				local adjacent = board[game:coords2code(targetX, y)]

				if occupant and occupant.isLight ~= self.isLight then
					add(targetX, targetY)
				elseif not occupant and y == (self.isLight and 5 or 4)
					and adjacent and adjacent.class == 1 and adjacent.isLight ~= self.isLight and adjacent.didDoubleMove then
					add(targetX, targetY)
				end
			end
		end
	elseif self.class == 2 then
		for _, stepX in ipairs({-2, -1, 1, 2}) do
			local stepY = 3 - math.abs(stepX)
			add(x + stepX, y + stepY)
			add(x + stepX, y - stepY)
		end
	elseif self.class == 3 or self.class == 4 or self.class == 5 then
		if self.class ~= 4 then
			addLine(1, 1)
			addLine(1, -1)
			addLine(-1, 1)
			addLine(-1, -1)
		end

		if self.class ~= 3 then
			addLine(1, 0)
			addLine(-1, 0)
			addLine(0, 1)
			addLine(0, -1)
		end
	elseif self.class == 6 then
		for stepX = -1, 1 do
			for stepY = -1, 1 do
				if stepX ~= 0 or stepY ~= 0 then add(x + stepX, y + stepY) end
			end
		end

		if x == 5 and y == (self.isLight and 1 or 8) and not game:isInCheck(self.isLight, board) then
			for _, rookX in ipairs({1, 8}) do
				local clear = hasCastlingRight(game, board, self.isLight, rookX)
				local stepX = rookX == 1 and -1 or 1

				for file = math.min(5, rookX) + 1, math.max(5, rookX) - 1 do
					if board[game:coords2code(file, y)] then clear = false end
				end

				local transit = game:coords2code(x + stepX, y)
				local target = game:coords2code(x + stepX * 2, y)

				if clear and not game:isInCheck(self.isLight, futureBoard(self, from, transit, board))
					and not game:isInCheck(self.isLight, futureBoard(self, from, target, board)) then
					table.insert(moves, target)
				end
			end
		end
	end

	return moves
end

function ChessFigure:kill()
	if not self.isAlive then return end

	self.game.captureCounts[self.isLight] = self.game.captureCounts[self.isLight] + 1
	self.captureIndex = self.game.captureCounts[self.isLight]
	self.isAlive = false
	self.game.board[self.pos] = nil
	self.pos = 0
end

