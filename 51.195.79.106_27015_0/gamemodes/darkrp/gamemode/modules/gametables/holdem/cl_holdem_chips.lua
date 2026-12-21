-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/holdem/cl_holdem_chips.lua
local values = {1, 5, 25, 100, 500}
local tableTop, spacing = 32.665, 1.5

local function amount(chips)
	local total = 0
	for index, value in ipairs(values) do total = total + (chips[index] or 0) * value end
	return total
end

local function inventory(total, change)
	local chips = {0, 0, 0, 0, 0}
	if change then
		for index, value in ipairs(values) do
			local count = math.floor(total / value)
			if values[index + 1] and total >= values[index + 1] then
				count = math.floor(total % values[index + 1] / value)
				if count == 0 then count = values[index + 1] / value end
			end
			chips[index], total = count, total - count * value
		end
	else
		for index = #values, 1, -1 do
			chips[index] = math.floor(total / values[index])
			total = total % values[index]
		end
	end
	return chips
end

local function zones(state)
	local result, bets = {}, 0
	for seat = 1, 6 do
		local player = state.players[seat] or {}
		result["bank:" .. seat] = player.stack or 0
		local bet = state.phase ~= "showdown" and (player.bet or 0) or 0
		result["bet:" .. seat] = bet
		bets = bets + bet
	end
	result.pot = math.max(0, (state.pot or 0) - bets)
	return result
end

function GameHoldem:chipSlot(key, index)
	local kind, seat = key:match("(%a+):(%d+)")
	local pos, yaw
	if key == "pot" then
		pos, yaw = Vector(-3, 7, tableTop), 0
	else
		seat = tonumber(seat)
		pos = self:seatPosition(seat, kind == "bank" and 5.5 or -3, kind == "bank" and -21 or -14, tableTop)
		yaw = (seat - 1) * 60
	end
	local offset = Vector((#values - index) * spacing, 0, 0)
	offset:Rotate(Angle(0, yaw, 0))
	return pos + offset, yaw
end

local function crossesBoard(from, destination)
	local first, last = 0, 1
	for _, axis in ipairs({{"x", 12.6}, {"y", 3.9}}) do
		local origin, delta = from[axis[1]], destination[axis[1]] - from[axis[1]]
		if math.abs(delta) < .00001 then
			if math.abs(origin) > axis[2] then return false end
		else
			local enter, leave = (-axis[2] - origin) / delta, (axis[2] - origin) / delta
			first, last = math.max(first, math.min(enter, leave)), math.min(last, math.max(enter, leave))
			if first > last then return false end
		end
	end
	return true
end

local function path(from, destination, board)
	local points = {from}
	if board and crossesBoard(from, destination) then
		local side = from.x + destination.x >= 0 and 14.5 or -14.5
		table.insert(points, Vector(side, from.y < 0 and -5 or 5, tableTop))
		table.insert(points, Vector(side, destination.y < 0 and -5 or 5, tableTop))
	end
	table.insert(points, destination)
	local length = 0
	for index = 2, #points do length = length + (points[index] - points[index - 1]):Length() end
	return {points = points, length = length}
end

function GameHoldem:resetChipPresentation(state, target)
	self.chipInventories, self.chipFlights, self.chipChanges = {}, {}, {}
	for key, total in pairs(target or zones(state)) do
		self.chipInventories[key] = inventory(total, key:sub(1, 4) == "bank")
	end
	self.chipSnapshot, self.chipTarget = state, target or zones(state)
end

function GameHoldem:updateChipPresentation(state, animate, fresh)
	local target, before = zones(state), self.chipTarget
	local previous, now = self.chipSnapshot, SysTime()
	local reset = not animate or not previous or not before or not self.chipInventories
	local oldTotal, newTotal = 0, 0
	for key, total in pairs(target) do
		newTotal = newTotal + total
		oldTotal = oldTotal + (before and before[key] or 0)
	end
	-- Arrivals and departures are not transfers from another pile.
	if oldTotal ~= newTotal then reset = true end
	if previous then
		for seat = 1, 6 do
			local old, current = previous.players[seat] or {}, state.players[seat] or {}
			if old.occupied ~= current.occupied or old.bot ~= current.bot or old.name ~= current.name then reset = true end
		end
	end
	if reset then self:resetChipPresentation(state, target) return end
	if fresh then self.chipFlights, self.chipChanges = {}, {} end
	self:updateChipMotion(now)
	local delta = {}
	for key, total in pairs(target) do delta[key] = total - before[key] end
	local firstFlight = #self.chipFlights + 1

	local function readyAt(key)
		local ready = now
		for _, flight in ipairs(self.chipFlights) do
			if flight.toKey == key then ready = math.max(ready, flight.finish) end
		end
		for _, change in ipairs(self.chipChanges) do
			if change.key == key then ready = math.max(ready, change.time) end
		end
		return ready
	end

	local function transfer(fromKey, toKey, total, pause)
		if total <= 0 then return true end
		local source = self.chipInventories[fromKey]
		if amount(source) < total then return false end
		local start = readyAt(fromKey) + (pause or 0)
		local chips, remaining = {0, 0, 0, 0, 0}, total
		while remaining > 0 do
			for index = #values, 1, -1 do
				local count = math.min(source[index], math.floor(remaining / values[index]))
				source[index] = source[index] - count
				chips[index] = chips[index] + count
				remaining = remaining - count * values[index]
			end
			if remaining > 0 then
				for index = 2, #values do
					if source[index] > 0 then
						local count = values[index] / values[index - 1]
						source[index], source[index - 1] = source[index] - 1, source[index - 1] + count
						table.insert(self.chipChanges, {key = fromKey, high = index, count = count, time = start})
						break
					end
				end
			end
		end

		local paths, duration = {}, .24
		for index, count in ipairs(chips) do
			self.chipInventories[toKey][index] = self.chipInventories[toKey][index] + count
			if count > 0 then
				local from, fromYaw = self:chipSlot(fromKey, index)
				local destination, toYaw = self:chipSlot(toKey, index)
				paths[index] = path(from, destination, #(state.board or {}) > 0)
				paths[index].fromYaw, paths[index].toYaw = fromYaw, toYaw
				duration = math.max(duration, math.Clamp(paths[index].length / 42, .24, .9))
			end
		end
		table.insert(self.chipFlights, {fromKey = fromKey, toKey = toKey, amount = total, chips = chips,
			paths = paths, start = start, duration = duration, finish = start + duration})
		delta[fromKey], delta[toKey] = delta[fromKey] + total, delta[toKey] - total
		return true
	end

	local valid = true
	for seat = 1, 6 do
		local bank = "bank:" .. seat
		if delta[bank] < 0 then valid = transfer(bank, "bet:" .. seat, -delta[bank]) and valid end
	end
	local awards = {}
	if state.phase == "showdown" and previous.phase ~= "showdown" then
		for _, result in ipairs(state.results or {}) do awards[result.seat] = (awards[result.seat] or 0) + result.amount end
	end
	for seat = 1, 6 do
		local bank, bet = "bank:" .. seat, "bet:" .. seat
		local refund = math.min(math.max(0, delta[bank] - (awards[seat] or 0)), math.max(0, -delta[bet]))
		valid = transfer(bet, bank, refund) and valid
	end
	for seat = 1, 6 do
		local bet = "bet:" .. seat
		if delta[bet] < 0 then valid = transfer(bet, "pot", -delta[bet], .04) and valid end
	end
	for seat = 1, 6 do
		local bank = "bank:" .. seat
		if delta[bank] > 0 then valid = transfer("pot", bank, delta[bank], .1) and valid end
	end
	for _, remaining in pairs(delta) do
		if remaining ~= 0 then valid = false end
	end
	-- Coalesced lifecycle changes with no matching cash flow must snap, not invent a flight.
	if not valid then self:resetChipPresentation(state, target) return end
	self.chipTarget, self.chipSnapshot = target, state
	for index = firstFlight, #self.chipFlights do
		local flight = self.chipFlights[index]
		self:queueCardSound("chips", flight.finish - now)
	end
end

function GameHoldem:updateChipMotion(now)
	for index, flight in backipairs(self.chipFlights or {}) do
		if now >= flight.finish then table.remove(self.chipFlights, index) end
	end
	for index, change in backipairs(self.chipChanges or {}) do
		if now >= change.time then table.remove(self.chipChanges, index) end
	end
end

function GameHoldem:visibleChipInventory(key, now)
	local result = {unpack(self.chipInventories[key])}
	for _, flight in ipairs(self.chipFlights) do
		for index, count in ipairs(flight.chips) do
			if flight.toKey == key and now < flight.finish then result[index] = result[index] - count end
			if flight.fromKey == key and now < flight.start then result[index] = result[index] + count end
		end
	end
	for _, change in ipairs(self.chipChanges) do
		if change.key == key and now < change.time then
			result[change.high] = result[change.high] + 1
			result[change.high - 1] = result[change.high - 1] - change.count
		end
	end
	return result
end

function GameHoldem:chipBetLabels(now)
	local labels = {}
	if not self.chipInventories then return labels end
	for seat = 1, 6 do
		local key = "bet:" .. seat
		local chips = self:visibleChipInventory(key, now)
		local total, center, columns, height = amount(chips), Vector(), 0, 0
		local topCorners = {}
		if total > 0 then
			for index, count in ipairs(chips) do
				if count > 0 then
					local slot = self:chipSlot(key, index)
					local top = math.min(count, 10) * .16
					center = center + slot
					columns = columns + 1
					height = math.max(height, top)
					for _, x in ipairs({-.65, .65}) do
						for _, y in ipairs({-.65, .65}) do table.insert(topCorners, slot + Vector(x, y, top)) end
					end
				end
			end
			center = center / columns
			table.insert(labels, {seat = seat, amount = total, pos = center + Vector(0, 0, height + .6), topCorners = topCorners})
		end
	end
	return labels
end

local function positionOnPath(route, progress)
	local distance = route.length * progress
	for index = 2, #route.points do
		local from, destination = route.points[index - 1], route.points[index]
		local length = (destination - from):Length()
		if distance <= length then return LerpVector(length > 0 and distance / length or 0, from, destination) end
		distance = distance - length
	end
	return route.points[#route.points]
end

function GameHoldem:drawChipColumn(index, count, pos, yaw)
	local actor = self.chipModel
	local ang = self.ent:LocalToWorldAngles(Angle(0, yaw, 0))
	for layer = 1, math.min(count, 10) do
		actor:SetPos(self.ent:LocalToWorld(pos + Vector(0, 0, (layer - 1) * .16)))
		actor:SetAngles(ang)
		actor:SetSkin(index - 1)
		actor:InvalidateBoneCache()
		actor:SetupBones()
		actor:DrawModel()
	end
end

function GameHoldem:drawChipPresentation(now)
	if not IsValid(self.chipModel) or not self.chipInventories then return end
	for key in pairs(self.chipInventories) do
		for index, count in ipairs(self:visibleChipInventory(key, now)) do
			if count > 0 then
				local pos, yaw = self:chipSlot(key, index)
				self:drawChipColumn(index, count, pos, yaw)
			end
		end
	end
	for _, flight in ipairs(self.chipFlights) do
		if now >= flight.start and now < flight.finish then
			local progress = math.Clamp((now - flight.start) / flight.duration, 0, 1)
			local fraction = progress * progress * (3 - 2 * progress)
			for index, count in ipairs(flight.chips) do
				if count > 0 then
					local route = flight.paths[index]
					self:drawChipColumn(index, count, positionOnPath(route, fraction),
						Lerp(fraction, route.fromYaw, route.toYaw))
				end
			end
		end
	end
end

