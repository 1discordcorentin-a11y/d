-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nx_tow_rope/cl_webbing.lua
-- An immediate mesh has no studio lighting setup of its own. Supply diffuse
-- lighting on the vertices rather than inheriting the last model's light state.
local webbing = CreateMaterial("nx_tow_webbing_diffuse", "UnlitGeneric", {
	["$basetexture"] = "models/nxserv/tow_rope/webbing",
	["$vertexcolor"] = "1",
})
local width, thickness = 1.85, .21
local up, axisX = Vector(0, 0, 1), Vector(1, 0, 0)
local rows = {} -- Bounded scratch shared by successive immediate draws, not per hook.

local function exitDirection(eye)
	-- geometry.py: the main ply goes from (6.47, 0, -.14) to rope_end at (8, 0, 0).
	return (eye.Ang:Forward() * 1.53 + eye.Ang:Up() * .14):GetNormalized()
end

local function rollTo(tangent, from, to)
	-- A rectangular section has no distinguished top. Choose the nearer of the
	-- two equivalent rolls instead of introducing a half-turn at opposing hooks.
	if from:Dot(to) < 0 then to = -to end
	return math.atan2(tangent:Dot(from:Cross(to)), from:Dot(to))
end

local function floorHeight(first, second, sag)
	if sag <= .01 then return end
	local middle = (first + second) * .5
	local trace = util.TraceLine({
		start = middle + up * 2,
		endpos = Vector(middle.x, middle.y, math.min(first.z, second.z) - sag - 2),
		mask = MASK_SOLID_BRUSHONLY,
	})

	-- A single sample represents a flat road, not a vehicle roof, wall or ramp.
	if not trace.Hit or trace.StartSolid or trace.HitNormal.z <= .999 then return end
	if trace.HitPos.z <= math.min(first.z, second.z) then return trace.HitPos.z + .02 end
end

-- Same U charts as the modeled tail: narrow selvage on the two cut edges.
local startU, endU = {0, 1, 1, 0}, {1, .978, 0, .022}

local function vertex(row, face, corner, u)
	local light = row.light[face]
	mesh.Position(row[corner])
	mesh.Normal(row.normals[face])
	mesh.TexCoord(0, u, row.v)
	mesh.Color(light.x, light.y, light.z, 255)
	mesh.AdvanceVertex()
end

return function(firstEye, secondEye, restLength)
	local first, second = firstEye.Pos, secondEye.Pos
	local chord = second - first
	local distance = chord:Length()
	if distance < thickness then return end

	local slack = math.Clamp(restLength - distance, 0, 576)
	local sag = .45 * math.sqrt(slack * (2 * distance + slack))
	local floor = floorHeight(first, second, sag)
	local segments = math.Clamp(math.ceil((distance + slack) / 12), 10, 40)
	local count = segments + 1
	local firstDir, secondDir = exitDirection(firstEye), exitDirection(secondEye)
	local firstWidth, secondWidth = -firstEye.Ang:Right(), -secondEye.Ang:Right()
	local reach = math.min((distance + slack) / 3, 12 + .22 * math.max(0, slack - distance))
	local side = up:Cross(chord)
	local steep = math.abs(chord.z / distance) ^ 4
	-- For a plumb sling gravity alone would retrace the same vertical line.
	local slingSide = Vector(firstWidth.x, firstWidth.y, 0)
	if slingSide:LengthSqr() < .01 then slingSide = axisX else slingSide:Normalize() end
	if side:LengthSqr() < .01 then side = slingSide else side:Normalize() end
	local droop = slingSide * steep - up
	-- Separate the two legs of a deep bight instead of retracing one line
	-- when the vehicles have closed most of the initial distance.
	local spread = side:Cross(up) * math.Clamp((slack - distance) / math.max(slack, 1), 0, 1)

	for index = 1, count do
		local t = (index - 1) / segments
		local s = 1 - t
		local bend = (4 * s * t) ^ 2 * sag
		local center = first + chord * (t * t * (3 - 2 * t))
			+ (firstDir * s + secondDir * t) * (3 * reach * s * t)
			+ (droop + spread * (2 * t - 1)) * bend
		local contact = 0

		if floor and index > 1 and index < count then
			local buried = floor + thickness * .5 - center.z
			contact = math.Clamp(1 + buried / width, 0, 1) * math.min(1, s * distance / 4, t * distance / 4)

			if buried > 0 then
				center = center + side * buried
				center.z = floor + thickness * .5
			end
		end

		local row = rows[index] or {normals = {}, light = {}}
		row.center, row.contact = center, contact
		rows[index] = row
	end

	local length = 0
	for index = 1, count do
		local row, previous = rows[index], rows[index - 1]
		local dir = firstDir
		if index == count then
			dir = -secondDir
		elseif previous then
			dir = rows[index + 1].center - previous.center
			if dir:LengthSqr() < 1e-8 then dir = previous.dir else dir:Normalize() end
		end

		local across = firstWidth
		if previous then
			-- Transport width in the local tangent plane, even through a vertical bend.
			across = previous.across - dir * previous.across:Dot(dir)
			if across:LengthSqr() < 1e-8 then across = previous.dir:Cross(previous.across):Cross(dir) end
			across:Normalize()
			length = length + row.center:Distance(previous.center)
		end

		row.dir, row.across, row.length = dir, across, length
	end

	local twist = rollTo(rows[count].dir, rows[count].across, secondWidth)
	length = 0
	for index = 1, count do
		local row = rows[index]
		local fraction = row.length / rows[count].length
		local roll = twist * fraction
		local flat = up:Cross(row.dir)

		if row.contact > 0 and flat:LengthSqr() > .001 then
			local target = row.across * math.cos(roll) + row.dir:Cross(row.across) * math.sin(roll)
			roll = roll + rollTo(row.dir, target, flat) * row.contact
		end

		local across = row.across * math.cos(roll) + row.dir:Cross(row.across) * math.sin(roll)
		local normal = row.dir:Cross(across)
		local halfWidth, halfHeight = across * (width * .5), normal * (thickness * .5)
		local center = row.center

		if floor and index > 1 and index < count then
			center.z = math.max(center.z, floor + math.abs(halfWidth.z) + math.abs(halfHeight.z))
		end

		row[1], row[2] = center - halfWidth - halfHeight, center + halfWidth - halfHeight
		row[3], row[4] = center + halfWidth + halfHeight, center - halfWidth + halfHeight
		row.normals[1], row.normals[2], row.normals[3], row.normals[4] = -normal, across, normal, -across
		if index > 1 then length = length + center:Distance(rows[index - 1].center) end
		row.v = length / width
	end

	-- Both modeled cut faces start at V=0. Fit the nearest whole number of
	-- weave tiles over the measured arc (avoid stretching a sub-tile span).
	local tiles = rows[count].v
	local scale = tiles >= 1 and math.floor(tiles + .5) / tiles or 1
	for index = 1, count do rows[index].v = rows[index].v * scale end

	-- Probe both ends and every fourth section, then interpolate along each face.
	local last = 1
	for index = 1, count do
		if (index - 1) % 4 == 0 or index == count then
			local row = rows[index]
			for face, normal in ipairs(row.normals) do
				local light = render.ComputeLighting(row.center, normal)
				for channel = 1, 3 do
					light[channel] = 255 * math.Clamp(light[channel], 0, 1) ^ (1 / 2.2)
				end

				row.light[face] = light
				for between = last + 1, index - 1 do
					rows[between].light[face] = LerpVector((between - last) / (index - last), rows[last].light[face], light)
				end
			end

			last = index
		end
	end

	render.SetMaterial(webbing)

	mesh.Begin(MATERIAL_TRIANGLES, 8 * segments)
	for index = 1, segments do
		local a, b = rows[index], rows[index + 1]
		for face = 1, 4 do
			-- Clockwise from outside in Source. Only the four longitudinal faces;
			-- the hook models already close the ends.
			local nextCorner = face % 4 + 1
			vertex(a, face, face, startU[face])
			vertex(b, face, face, startU[face])
			vertex(b, face, nextCorner, endU[face])
			vertex(a, face, face, startU[face])
			vertex(b, face, nextCorner, endU[face])
			vertex(a, face, nextCorner, endU[face])
		end
	end
	mesh.End()
end

