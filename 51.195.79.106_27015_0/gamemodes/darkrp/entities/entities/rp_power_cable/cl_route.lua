-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/rp_power_cable/cl_route.lua
local nativeTraceHull = util.NativeTraceHull or util.TraceHull
local collisionTrace = {
	mins = Vector(-.28, -.28, -.28),
	maxs = Vector(.28, .28, .28),
	mask = MASK_SOLID_BRUSHONLY,
	output = {},
}
local gridStep = 8
local maxExpansions = 384
local maxSamples = 768
local directions = {
	{1, 0}, {-1, 0}, {0, 1}, {0, -1},
	{1, 1}, {1, -1}, {-1, 1}, {-1, -1},
}

local function traceHull(startPos, endPos)
	collisionTrace.start, collisionTrace.endpos = startPos, endPos
	return nativeTraceHull(collisionTrace)
end

local function isClear(startPos, endPos)
	local trace = traceHull(startPos, endPos)
	return not trace.Hit and not trace.StartSolid and not trace.AllSolid
end

local function simplify(route)
	local result = {route[1]}
	local pointId = 1
	local checks = 0

	while pointId < #route do
		local nextId = pointId + 1

		-- Keep already validated corners when the shortcut trace budget runs out.
		for candidateId = #route, pointId + 2, -1 do
			if checks >= 2048 then break end
			checks = checks + 1

			if isClear(route[pointId], route[candidateId]) then
				nextId = candidateId
				break
			end
		end

		table.insert(result, route[nextId])
		pointId = nextId
	end

	return result
end

local function validateRoute(route, maxLength)
	local length = 0

	for pointId = 2, #route do
		local previous, pos = route[pointId - 1], route[pointId]
		if not isClear(previous, pos) then return false end
		length = length + previous:Distance(pos)
		if length > maxLength then return false end
	end

	return true
end

local function findElevatedRoute(startPos, endPos, planeZ, maxLength)
	local elevatedStart = Vector(startPos.x, startPos.y, planeZ)
	local elevatedGoal = Vector(endPos.x, endPos.y, planeZ)
	if not isClear(startPos, elevatedStart) then return end
	if not isClear(elevatedGoal, endPos) then return end

	local linkLength = startPos:Distance(elevatedStart) + elevatedGoal:Distance(endPos)
	local minX = math.ceil((math.min(startPos.x, endPos.x) - 128 - startPos.x) / gridStep)
	local maxX = math.floor((math.max(startPos.x, endPos.x) + 128 - startPos.x) / gridStep)
	local minY = math.ceil((math.min(startPos.y, endPos.y) - 128 - startPos.y) / gridStep)
	local maxY = math.floor((math.max(startPos.y, endPos.y) + 128 - startPos.y) / gridStep)
	local nodes = {}
	local open = {}

	local function getNode(x, y)
		local key = x .. ":" .. y
		local node = nodes[key]
		if node then return node end

		local pos = Vector(startPos.x + x * gridStep, startPos.y + y * gridStep, planeZ)
		node = {x = x, y = y, pos = pos, clear = isClear(pos, pos), cost = math.huge}
		node.heuristic = pos:Distance(elevatedGoal)
		nodes[key] = node
		return node
	end

	local first = getNode(0, 0)
	if not first.clear then return end
	first.cost = 0
	first.score = first.heuristic * 1.1
	first.open = true
	table.insert(open, first)

	for _ = 1, maxExpansions do
		if #open == 0 then return end
		local bestId = 1

		for nodeId = 2, #open do
			if open[nodeId].score < open[bestId].score then bestId = nodeId end
		end

		local current = table.remove(open, bestId)
		current.open = false
		current.closed = true

		if current.cost + current.heuristic + linkLength <= maxLength
			and isClear(current.pos, elevatedGoal) then
			local reverse = {}
			local node = current

			while node do
				table.insert(reverse, node.pos)
				node = node.parent
			end

			local route = {}

			for nodeId = #reverse, 1, -1 do
				table.insert(route, reverse[nodeId])
			end

			table.insert(route, elevatedGoal)
			route = simplify(route)
			table.insert(route, 1, startPos)
			table.insert(route, endPos)
			return route
		end

		for _, direction in ipairs(directions) do
			local x, y = current.x + direction[1], current.y + direction[2]

			if x >= minX and x <= maxX and y >= minY and y <= maxY then
				local nextNode = getNode(x, y)
				local cost = current.cost + current.pos:Distance(nextNode.pos)

				-- Sweep diagonals too: clear endpoints do not imply a clear corner crossing.
				if nextNode.clear and not nextNode.closed and cost < nextNode.cost
					and cost + nextNode.heuristic + linkLength <= maxLength
					and isClear(current.pos, nextNode.pos) then
					nextNode.cost = cost
					nextNode.score = cost + nextNode.heuristic * 1.1
					nextNode.parent = current

					if not nextNode.open then
						nextNode.open = true
						table.insert(open, nextNode)
					end
				end
			end
		end
	end
end

local function roundCorners(route)
	-- Cut progressively smaller chords. Every retained segment is either a
	-- subsegment of the original path or a swept, unobstructed shortcut.
	for _, radius in ipairs({6, 3}) do
		if #route > 13 then break end
		local rounded = {route[1]}

		for i = 2, #route - 1 do
			local corner = route[i]
			local left, right = route[i - 1] - corner, route[i + 1] - corner
			local cut = math.min(radius, left:Length() * .4, right:Length() * .4)
			local entry = corner + left:GetNormalized() * cut
			local exit = corner + right:GetNormalized() * cut

			-- A full cut can cross a tabletop. Shrink it rather than leaving a sharp kink.
			while cut > .15 and not isClear(entry, exit) do
				cut = cut * .5
				entry = LerpVector(.5, corner, entry)
				exit = LerpVector(.5, corner, exit)
			end

			if cut > .15 then
				table.insert(rounded, entry)
				table.insert(rounded, exit)
			else
				table.insert(rounded, corner)
			end
		end

		table.insert(rounded, route[#route])
		route = rounded
	end

	return route
end

local function fitGround(route, planeZ)
	local ground = {route[1]}
	local sampleCount = 0

	local function appendGround(pos)
		local previous = ground[#ground]

		if not isClear(previous, pos) then
			local raised

			if pos.z < previous.z then
				raised = Vector(pos.x, pos.y, previous.z)
			elseif pos.z > previous.z then
				raised = Vector(previous.x, previous.y, pos.z)
			else
				return false
			end

			-- Locate the actual lip between grid samples before pinning the hanging span.
			local upper = pos.z > previous.z and pos or previous
			local lower = pos.z > previous.z and previous or pos
			local down = Vector(0, 0, math.min(1, upper.z - lower.z))
			local hit = traceHull(raised - down, upper - down)

			if hit.Hit and not hit.StartSolid and math.abs(hit.HitNormal.z) < .1 then
				local lip = hit.HitPos + down + hit.HitNormal * .65
				if isClear(lower, lip) and isClear(lip, upper) then raised = lip end
			end

			if not isClear(previous, raised) or not isClear(raised, pos) then return false end
			table.insert(ground, raised)
		end

		if previous:DistToSqr(pos) > 0 then table.insert(ground, pos) end
		return true
	end

	for pointId = 2, #route - 1 do
		local previous, pos = route[pointId - 1], route[pointId]
		local dx, dy = pos.x - previous.x, pos.y - previous.y
		local steps = math.max(1, math.ceil(math.sqrt(dx * dx + dy * dy) / gridStep))
		if sampleCount + steps > maxSamples then return end

		for step = 1, steps do
			local fraction = step / steps
			local sample = Vector(previous.x + dx * fraction, previous.y + dy * fraction, planeZ)
			local trace = traceHull(sample, Vector(sample.x, sample.y, planeZ - 256))
			sampleCount = sampleCount + 1
			if not trace.Hit or trace.StartSolid or trace.AllSolid or trace.HitSky then return end
			if trace.HitNormal.z <= 0 then return end

			-- Hull HitPos is already a hull-center contact; the skin clears the surface.
			local groundPos = trace.HitPos + trace.HitNormal * .05
			if not appendGround(groundPos) then return end
		end
	end

	local floorRoute = {}

	for pointId = 2, #ground do
		table.insert(floorRoute, ground[pointId])
	end

	floorRoute = simplify(floorRoute)
	local result = {route[1]}

	for _, pos in ipairs(floorRoute) do
		table.insert(result, pos)
	end

	-- Endpoint height must not shortcut a ground step that gravity will expose later.
	if not isClear(result[#result], route[#route]) then return end
	table.insert(result, route[#route])
	return roundCorners(result)
end

return function(startPos, endPos, maxLength)
	if not maxLength or maxLength < 0 or maxLength ~= maxLength then return end
	if startPos:Distance(endPos) > maxLength then return end

	-- Both ends can be on the floor after a throw over a counter. Probe the
	-- vertical section first; only the fitted path has to fit the cable budget.
	local top = math.max(startPos.z, endPos.z)

	for _, height in ipairs({4, 24, 48, 72}) do
		local planeZ = top + height
		if 2 * planeZ - startPos.z - endPos.z > maxLength then break end

		local first = Vector(startPos.x, startPos.y, planeZ)
		local last = Vector(endPos.x, endPos.y, planeZ)
		if not isClear(startPos, first) or not isClear(endPos, last) then break end

		if isClear(first, last) then
			local ground = fitGround({startPos, first, last, endPos}, planeZ)
			if ground and validateRoute(ground, maxLength) then return ground end
			break
		end
	end

	for _, height in ipairs({4, 8}) do
		local planeZ = math.max(startPos.z, endPos.z) + height
		local elevated = findElevatedRoute(startPos, endPos, planeZ, maxLength)

		if elevated and validateRoute(elevated, maxLength) then
			local ground = fitGround(elevated, planeZ)
			if ground and validateRoute(ground, maxLength) then return ground end
			return elevated
		end
	end
end

