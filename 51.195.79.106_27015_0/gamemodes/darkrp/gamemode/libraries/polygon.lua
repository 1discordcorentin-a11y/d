-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/libraries/polygon.lua
local polygon = {}
local snapshot = {}
snapshot.__index = snapshot

-- World-distance tolerance; parameter and cross-product tolerances derive from it.
local epsilon = 1e-7
polygon.Epsilon = epsilon

local function finite(value)
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function validPoint(pos)
	local kind = type(pos)
	if kind ~= "table" and kind ~= "userdata" and kind ~= "Vector" then return false end

	local ok, valid = pcall(function()
		return finite(pos.x) and finite(pos.y) and finite(pos.z)
	end)

	return ok and valid
end

local function copy(pos)
	return Vector(pos.x, pos.y, pos.z)
end

local function cross(ax, ay, bx, by)
	return ax * by - ay * bx
end

local function clamp(value, low, high)
	return math.max(low, math.min(high, value))
end

local function project(pos, edge)
	local along = ((pos.x - edge.a.x) * edge.dx + (pos.y - edge.a.y) * edge.dy) / edge.length
	local fraction = clamp(along / edge.length, 0, 1)
	local x = edge.a.x + edge.dx * fraction
	local y = edge.a.y + edge.dy * fraction
	local dx, dy = pos.x - x, pos.y - y
	return x, y, dx * dx + dy * dy, fraction
end

local function onEdge(pos, edge)
	local _, _, distanceSquared = project(pos, edge)
	return distanceSquared <= epsilon * epsilon
end

local function edgesIntersect(first, second)
	if onEdge(first.a, second) or onEdge(first.b, second)
		or onEdge(second.a, first) or onEdge(second.b, first) then return true end

	local firstA = cross(first.dx, first.dy, second.a.x - first.a.x, second.a.y - first.a.y)
	local firstB = cross(first.dx, first.dy, second.b.x - first.a.x, second.b.y - first.a.y)
	local secondA = cross(second.dx, second.dy, first.a.x - second.a.x, first.a.y - second.a.y)
	local secondB = cross(second.dx, second.dy, first.b.x - second.a.x, first.b.y - second.a.y)
	return (firstA < 0) ~= (firstB < 0) and (secondA < 0) ~= (secondB < 0)
end

function polygon.Build(vertices, minHeight, maxHeight)
	if type(vertices) ~= "table" then return nil, "vertices must be a dense array" end
	if not finite(minHeight) or not finite(maxHeight) or minHeight >= maxHeight then
		return nil, "heights must be finite with minHeight < maxHeight"
	end

	local count = 0
	for index in pairs(vertices) do
		if not finite(index) or index % 1 ~= 0 or index < 1 then return nil, "vertices must be a dense array" end
		count = count + 1
	end

	if count < 3 then return nil, "at least three vertices are required" end

	local points = {}
	for index = 1, count do
		local pos = vertices[index]
		if not validPoint(pos) then return nil, "vertex " .. index .. " must have finite x, y and z" end

		points[index] = Vector(pos.x, pos.y, 0)
		if not validPoint(points[index]) then return nil, "vertex exceeds vector numeric range" end
	end

	for index, pos in ipairs(points) do
		for otherIndex = index + 1, count do
			local other = points[otherIndex]
			local dx, dy = pos.x - other.x, pos.y - other.y
			if dx * dx + dy * dy <= epsilon * epsilon then return nil, "repeated vertices or zero-length edge" end
		end
	end

	local edges = {}
	local twiceArea, perimeter = 0, 0
	local origin = points[1]
	local mins = Vector(origin.x, origin.y, minHeight)
	local maxs = Vector(origin.x, origin.y, maxHeight)
	if not validPoint(mins) or not validPoint(maxs) then return nil, "heights exceed vector numeric range" end
	if mins.z >= maxs.z then return nil, "height span collapses at vector precision" end

	for index, pos in ipairs(points) do
		local nextPos = points[index % count + 1]
		local dx, dy = nextPos.x - pos.x, nextPos.y - pos.y
		local length = math.sqrt(dx * dx + dy * dy)
		if not finite(length) or length <= epsilon then return nil, "invalid edge length" end

		edges[index] = {a = copy(pos), b = copy(nextPos), dx = dx, dy = dy, length = length}
		twiceArea = twiceArea + cross(pos.x - origin.x, pos.y - origin.y, nextPos.x - origin.x, nextPos.y - origin.y)
		perimeter = perimeter + length
		mins.x, mins.y = math.min(mins.x, pos.x), math.min(mins.y, pos.y)
		maxs.x, maxs.y = math.max(maxs.x, pos.x), math.max(maxs.y, pos.y)
	end

	if not finite(twiceArea) or not finite(perimeter) or math.abs(twiceArea) <= epsilon * perimeter then
		return nil, "degenerate polygon area"
	end

	local orientation = twiceArea > 0 and 1 or -1
	for index, edge in ipairs(edges) do
		local nextEdge = edges[index % count + 1]
		local turn = cross(edge.dx / edge.length, edge.dy / edge.length, nextEdge.dx, nextEdge.dy)
		local dot = edge.dx * nextEdge.dx + edge.dy * nextEdge.dy

		if math.abs(turn) <= epsilon and dot < 0 then
			return nil, "adjacent edges backtrack or overlap"
		end

		edge.normal = Vector(-edge.dy / edge.length * orientation, edge.dx / edge.length * orientation, 0)
		for otherIndex = index + 1, count do
			if otherIndex ~= index + 1 and not (index == 1 and otherIndex == count)
				and edgesIntersect(edge, edges[otherIndex]) then
				return nil, "nonadjacent edges touch or intersect"
			end
		end
	end

	return setmetatable({
		vertices = points,
		edges = edges,
		mins = mins,
		maxs = maxs,
		minHeight = mins.z,
		maxHeight = maxs.z,
	}, snapshot)
end

function snapshot:ContainsXY(pos)
	if not validPoint(pos) then return false end
	if pos.x < self.mins.x - epsilon or pos.x > self.maxs.x + epsilon
		or pos.y < self.mins.y - epsilon or pos.y > self.maxs.y + epsilon then return false end

	local inside = false
	for _, edge in ipairs(self.edges) do
		if onEdge(pos, edge) then return true end

		local a, b = edge.a, edge.b
		if (a.y > pos.y) ~= (b.y > pos.y) then
			local x = a.x + (pos.y - a.y) / (b.y - a.y) * (b.x - a.x)
			if pos.x < x then inside = not inside end
		end
	end

	return inside
end

function snapshot:Contains(pos)
	return validPoint(pos) and pos.z >= self.minHeight - epsilon
		and pos.z <= self.maxHeight + epsilon and self:ContainsXY(pos)
end

function snapshot:GetBounds()
	return copy(self.mins), copy(self.maxs)
end

-- Ear clipping preserves concave contours; a fan or convex hull would fill their notches.
function snapshot:Triangulate()
	local remaining, triangles = {}, {}
	for _, pos in ipairs(self.vertices) do table.insert(remaining, copy(pos)) end
	local edge = self.edges[1]
	local orientation = cross(edge.dx, edge.dy, edge.normal.x, edge.normal.y) > 0 and 1 or -1
	local function side(a, b, pos)
		return cross(b.x - a.x, b.y - a.y, pos.x - a.x, pos.y - a.y) * orientation
	end

	while #remaining > 3 do
		local bestIndex, bestTriangle, bestQuality
		for index, b in ipairs(remaining) do
			local previousId, nextId = (index - 2) % #remaining + 1, index % #remaining + 1
			local a, c = remaining[previousId], remaining[nextId]
			local turn = side(a, b, c)
			local blocked = turn < 0
			if turn > 0 then
				for pointId, pos in ipairs(remaining) do
					if pointId ~= previousId and pointId ~= index and pointId ~= nextId
						and side(a, b, pos) >= 0 and side(b, c, pos) >= 0 and side(c, a, pos) >= 0 then
						blocked = true
						break
					end
				end
			end

			if not blocked then
				-- Prefer broad ears: VPhysics cannot build long, near-collinear slivers.
				local quality = turn == 0 and math.huge or turn / (a:DistToSqr(b) + b:DistToSqr(c) + c:DistToSqr(a))
				if not bestQuality or quality > bestQuality then
					bestIndex, bestQuality = index, quality
					bestTriangle = turn > 0 and {a, b, c} or nil
				end
			end
		end

		if not bestIndex then return nil, "polygon triangulation failed" end
		if bestTriangle then table.insert(triangles, bestTriangle) end
		table.remove(remaining, bestIndex)
	end

	if side(remaining[1], remaining[2], remaining[3]) > 0 then table.insert(triangles, remaining) end
	return triangles
end

-- Nearest lateral edge in XY, not the nearest point on the closed prism surface.
function snapshot:Nearest(pos)
	if not validPoint(pos) then return nil, "position must have finite x, y and z" end

	local nearest
	for index, edge in ipairs(self.edges) do
		local x, y, distanceSquared, fraction = project(pos, edge)
		if not nearest or distanceSquared < nearest.distanceSquared then
			nearest = {
				edge = index,
				edgeFraction = fraction,
				point = Vector(x, y, pos.z),
				distanceSquared = distanceSquared,
				distance = math.sqrt(distanceSquared),
				inwardNormal = copy(edge.normal),
			}
		end
	end

	return nearest
end

-- XY boundary contacts of a finite segment; Z is interpolated, not clipped to heights.
-- Boundary intervals count as inside. Segment endpoints use their inclusive state.
function snapshot:Intersections(startPos, endPos)
	if not validPoint(startPos) or not validPoint(endPos) then return nil, "segment endpoints must be finite positions" end

	local dx, dy = endPos.x - startPos.x, endPos.y - startPos.y
	local length = math.sqrt(dx * dx + dy * dy)
	if not finite(length) then return nil, "segment exceeds numeric range" end
	if length <= epsilon then return {} end

	local parameterEpsilon = epsilon / length
	local contacts = {}
	local function add(fraction, edgeIndex)
		if fraction < -parameterEpsilon or fraction > 1 + parameterEpsilon then return end
		table.insert(contacts, {fraction = clamp(fraction, 0, 1), edge = edgeIndex})
	end

	for index, edge in ipairs(self.edges) do
		local signedStart = cross(edge.dx / edge.length, edge.dy / edge.length, startPos.x - edge.a.x, startPos.y - edge.a.y)
		local signedEnd = cross(edge.dx / edge.length, edge.dy / edge.length, endPos.x - edge.a.x, endPos.y - edge.a.y)

		if math.abs(signedStart) <= epsilon and math.abs(signedEnd) <= epsilon then
			local first = ((edge.a.x - startPos.x) * (dx / length) + (edge.a.y - startPos.y) * (dy / length)) / length
			local last = ((edge.b.x - startPos.x) * (dx / length) + (edge.b.y - startPos.y) * (dy / length)) / length
			local low, high = math.max(0, math.min(first, last)), math.min(1, math.max(first, last))

			if low <= high + parameterEpsilon then
				add(low, index)
				add(high, index)
			end
		elseif signedStart ~= signedEnd then
			local fraction = signedStart / (signedStart - signedEnd)
			if fraction >= -parameterEpsilon and fraction <= 1 + parameterEpsilon then
				local pos = {x = startPos.x + dx * fraction, y = startPos.y + dy * fraction, z = 0}
				if onEdge(pos, edge) then add(fraction, index) end
			end
		end
	end

	table.sort(contacts, function(first, second)
		if first.fraction == second.fraction then return first.edge < second.edge end
		return first.fraction < second.fraction
	end)

	local unique = {}
	for _, contact in ipairs(contacts) do
		local previous = unique[#unique]
		if not previous or contact.fraction - previous.fraction > parameterEpsilon then
			table.insert(unique, contact)
		elseif contact.edge < previous.edge then
			previous.edge = contact.edge
		end
	end

	local function insideAt(fraction)
		return self:ContainsXY({x = startPos.x + dx * fraction, y = startPos.y + dy * fraction, z = 0})
	end

	for index, contact in ipairs(unique) do
		local before = index == 1 and 0 or unique[index - 1].fraction
		local after = index == #unique and 1 or unique[index + 1].fraction
		local insideBefore = insideAt((before + contact.fraction) * .5)
		local insideAfter = insideAt((after + contact.fraction) * .5)
		contact.kind = insideBefore == insideAfter and "touch" or (insideAfter and "enter" or "exit")
		contact.pos = Vector(startPos.x + dx * contact.fraction, startPos.y + dy * contact.fraction,
			startPos.z * (1 - contact.fraction) + endPos.z * contact.fraction)
		contact.inwardNormal = copy(self.edges[contact.edge].normal)
	end

	return unique
end

return polygon

