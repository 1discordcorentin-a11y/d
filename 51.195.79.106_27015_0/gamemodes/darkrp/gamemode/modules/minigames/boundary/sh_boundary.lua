-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/boundary/sh_boundary.lua
local minigames = DarkRP.Minigames
minigames.ArenaBoundary = minigames.ArenaBoundary or {}
local boundary = minigames.ArenaBoundary
boundary.VisualFields = {drawFloor = true, drawCeiling = true}
boundary.VisualInspector = {
	drawFloor = {label = "Draw Floor", default = true},
	drawCeiling = {label = "Draw Ceiling", default = false},
}

function boundary.GetPolygonCaps(data)
	return data.drawFloor ~= false, data.drawCeiling == true
end

function boundary.CompileVisuals(data, path)
	assert(data.drawFloor == nil or type(data.drawFloor) == "boolean", path .. ".drawFloor: expected boolean")
	assert(data.drawCeiling == nil or type(data.drawCeiling) == "boolean", path .. ".drawCeiling: expected boolean")
	local drawFloor, drawCeiling = boundary.GetPolygonCaps(data)
	return {drawFloor = drawFloor, drawCeiling = drawCeiling}
end

local function firstExit(arena, startPos, endPos)
	for _, contact in ipairs(arena:Intersections(startPos, endPos)) do
		if contact.kind == "exit" then return contact end
	end
end

function boundary.GetPush(arena, pos, velocity)
	local projected = pos + velocity * .25
	local crossing = firstExit(arena, pos, projected)
	local nearest = arena:Nearest(projected)
	if not crossing and nearest.distance >= 32 then return end
	local edgeId = crossing and crossing.edge or nearest.edge
	local point = crossing and crossing.pos or nearest.point
	local edge = arena.edges[edgeId]
	local normal = Vector(edge.normal)
	for _, endpoint in ipairs({{edge.a, (edgeId - 2) % #arena.edges + 1},
		{edge.b, edgeId % #arena.edges + 1}}) do
		if (point.x - endpoint[1].x) ^ 2 + (point.y - endpoint[1].y) ^ 2 <= .000001 then
			normal = normal + arena.edges[endpoint[2]].normal
		end
	end

	normal:Normalize()
	local probeExit = firstExit(arena, point, point + normal * 64)
	local probeDistance = probeExit and 32 * probeExit.fraction or 64
	if probeDistance <= 0 or not arena:ContainsXY(point + normal * probeDistance) then normal = Vector(edge.normal) end
	local amount = math.max(400 - velocity:Dot(normal), 0)
	if amount == 0 then return end
	local corrected = velocity + normal * amount
	-- A narrow corridor may have no room for a safe impulse; actual escapes use a safe spawn instead.
	if firstExit(arena, pos, pos + corrected * .25) then return end

	return corrected - velocity
end

if SERVER then
	local function createPiece(match, pos, edgeEnd, outward, corner, height, triangular, textureOffset, drawCap, ceiling)
		local ent = ents.Create("match_boundary")
		if not IsValid(ent) then return false end
		match:TrackEntity(ent)
		table.insert(match.boundaryWalls, ent)
		-- Keep large map-spanning pieces centered instead of placing their entity origin at a map edge.
		local center = (edgeEnd + outward) * (triangular and 1 / 3 or .5) + Vector(0, 0, height * .5)
		ent:SetPos(pos + center)
		ent:SetAnchor(-center)
		ent:SetEdgeEnd(edgeEnd)
		ent:SetOutward(outward)
		ent:SetCorner(corner)
		ent:SetWallHeight(height)
		ent:SetTriangular(triangular)
		ent:SetTextureOffset(textureOffset or 0)
		ent:SetDrawCap(drawCap == true)
		ent:SetCeiling(ceiling == true)
		ent:Spawn()
		return IsValid(ent) and IsValid(ent:GetPhysicsObject())
	end

	function boundary.Start(match, arena, visuals)
		if match.boundaryStarted then return true end
		if match.boundaryWalls then return false, "start_failed" end

		match.boundaryWalls = {}
		local triangles = arena:Triangulate()
		if not triangles then return false, "start_failed" end

		local textureOffset = 0
		for index, edge in ipairs(arena.edges) do
			local direction = edge.b - edge.a
			local previous = arena.edges[(index - 2) % #arena.edges + 1]
			local corner = previous.normal * -16
			-- Bevel convex corners outside the contour; concave joins already overlap.
			if corner:Dot(direction) >= -.000001 then corner = Vector() end
			if not createPiece(match, Vector(edge.a.x, edge.a.y, arena.mins.z), direction,
				edge.normal * -16, corner, arena.maxs.z - arena.mins.z, false, textureOffset) then
				return false, "start_failed"
			end
			textureOffset = textureOffset + math.sqrt(direction:LengthSqr())
		end

		for _, triangle in ipairs(triangles) do
			for index, height in ipairs({arena.mins.z - 16, arena.maxs.z}) do
				local ceiling = index == 2
				local drawCap = not ceiling and (not visuals or visuals.drawFloor ~= false)
					or ceiling and visuals ~= nil and visuals.drawCeiling == true
				if not createPiece(match, Vector(triangle[1].x, triangle[1].y, height),
					triangle[2] - triangle[1], triangle[3] - triangle[1], Vector(), 16, true, nil, drawCap, ceiling) then
					return false, "start_failed"
				end
			end
		end

		match.boundaryStarted = true
		return true
	end

end

