-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/rp_power_cable/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Power Cable"
ENT.Spawnable = false
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.PhysgunPickup = false
ENT.GravGunPickup = false
ENT.GravGunPunt = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Socket")
	self:NetworkVar("Entity", 1, "Device")
	self:NetworkVar("Vector", 0, "SocketAnchor")
	self:NetworkVar("Vector", 1, "DeviceAnchor")
	self:NetworkVar("Float", 0, "CableLength")
end

if not CLIENT then return end

local cableMaterial = Material("cable/cable2")
local pointCount = 25
local curveSteps = 4
local curveWeights = {}

for step = 1, curveSteps do
	local fraction = step / curveSteps
	local squared, cubed = fraction * fraction, fraction * fraction * fraction
	curveWeights[step] = {3 * squared - 2 * cubed, cubed - 2 * squared + fraction, cubed - squared}
end
local timeStep = 1 / 60
local gravityStep = Vector(0, 0, -600 * timeStep * timeStep)
local maxDistanceSqr = 2048 ^ 2
local buildSafeRoute = include("cl_route.lua")
local noCollision = {}
local hullMins = Vector(-.28, -.28, -.28)
local hullMaxs = Vector(.28, .28, .28)
local collisionTrace = {mins = hullMins, maxs = hullMaxs, mask = MASK_SOLID_BRUSHONLY, output = {}}
local segmentTarget = Vector()
local segmentMidpoint = Vector()
local escapeDistances = {4, 8, 16, 24, 32, 48, 64}
local escapeDirections = {
	Vector(0, 0, 1), Vector(0, 0, -1),
	Vector(1, 0, 0), Vector(-1, 0, 0),
	Vector(0, 1, 0), Vector(0, -1, 0),
}

local function routeMoved(cable, startPos, endPos)
	return cable.plannedRoute and (
		startPos:DistToSqr(cable.routePlanStart) > .25 ^ 2 or endPos:DistToSqr(cable.routePlanEnd) > .25 ^ 2
	)
end

local function escapeSolid(pos, excludedX, excludedY, excludedZ)
	local nearestPos
	local nearestDistance = math.huge
	local nearestNormal

	for _, direction in ipairs(escapeDirections) do
		-- A single large jump can land in the opposite wall of a narrow passage.
		for _, reach in ipairs(escapeDistances) do
			collisionTrace.start = pos + direction * reach
			collisionTrace.endpos = pos
			local trace = util.TraceHull(collisionTrace)

			if not trace.StartSolid then
				local candidate = trace.Hit and trace.HitPos + trace.HitNormal * .1 or pos
				local distance = candidate:DistToSqr(pos)

				local usable = not excludedX or not trace.Hit
					or math.abs(trace.HitNormal.x * excludedX + trace.HitNormal.y * excludedY + trace.HitNormal.z * excludedZ) < .9

				if usable and distance < nearestDistance then
					nearestPos = candidate
					nearestDistance = distance
					nearestNormal = trace.Hit and Vector(trace.HitNormal.x, trace.HitNormal.y, trace.HitNormal.z) or nil
				end

				break
			end
		end
	end

	return nearestPos or pos, nearestNormal
end

function ENT:GetVisualLength(startPos, endPos)
	local count = self.points and #self.points or pointCount
	local distance = startPos:Distance(endPos)
	local routeLength = 0
	local previous = startPos

	for pointId = 2, count - 1 do
		local point = self.points and self.points[pointId]

		if point and point.routePos then
			routeLength = routeLength + previous:Distance(point.routePos)
			previous = point.routePos
		end
	end

	distance = math.max(distance, routeLength + previous:Distance(endPos))
	local slack = math.min(16, distance * .12) * math.max(0, 1 - distance / self:GetCableLength())
	return math.max(1, distance + slack)
end

function ENT:ResetCable(startPos, endPos)
	self.points = {}
	self.accumulator = 0
	self.simulationTime = CurTime()
	self.lastStart = startPos
	self.lastEnd = endPos
	self.curveVersion = 10
	self.plannedRoute = false
	self.routeStart = nil
	self.renderUnsafe = false
	self.routeRebuildAt = 0
	self.routeCheckAt = 0
	self.maxLength = self:GetCableLength()
	self.sleeping = false
	self.restSteps = 0
	self.renderDirty = true
	self.boundsDirty = true
	self.visualLength = self:GetVisualLength(startPos, endPos)

	local delta = endPos - startPos
	local distance = delta:Length()
	local length = math.max(self.visualLength, distance + .001)
	local axis = distance > .0001 and delta / distance or Vector(1, 0, 0)
	local side = Vector(-axis.y, axis.x, 0)
	if side:Length() < .0001 then side = Vector(1, 0, 0) end
	side = side / side:Length()

	-- Seed an equal-length circular arc instead of expanding a compressed straight chain.
	local low, high = .0001, math.pi * 2

	for _ = 1, 20 do
		local angle = (low + high) * .5

		if math.sin(angle * .5) / (angle * .5) > distance / length then
			low = angle
		else
			high = angle
		end
	end

	local angle = (low + high) * .5
	local radius = length / angle
	local center = LerpVector(.5, startPos, endPos)
	local offset = math.cos(angle * .5)

	for pointId = 1, pointCount do
		local arcAngle = ((pointId - 1) / (pointCount - 1) - .5) * angle
		local pos = center + axis * (math.sin(arcAngle) * radius)
			+ side * ((math.cos(arcAngle) - offset) * radius)

		if pointId == 1 then pos = startPos end
		if pointId == pointCount then pos = endPos end

		local safe = pos

		if pointId > 1 and pointId < pointCount then
			collisionTrace.start, collisionTrace.endpos = pos, pos
			local trace = util.TraceHull(collisionTrace)
			if trace.StartSolid then safe = self.points[pointId - 1].safe end
		end

		table.insert(self.points, {pos = pos, previous = Vector(pos.x, pos.y, pos.z), safe = Vector(safe.x, safe.y, safe.z)})
	end

	self.renderUnsafe = not self:IsCableClear()
end

function ENT:SeedSafeRoute(route)
	local count = math.max(pointCount, #route)
	if count > 65 then return false end

	local divisions = {}
	local totalLength = 0

	for segmentId = 1, #route - 1 do
		local length = route[segmentId]:Distance(route[segmentId + 1])
		divisions[segmentId] = {length = length, parts = 1}
		totalLength = totalLength + length
	end

	for _ = #route + 1, count do
		local longest, selected = 0, 1

		for segmentId, segment in ipairs(divisions) do
			local length = segment.length / segment.parts

			if length > longest then
				longest = length
				selected = segmentId
			end
		end

		divisions[selected].parts = divisions[selected].parts + 1
	end

	local points = {}
	local function append(pos, fixed, length)
		local pin = fixed and Vector(pos.x, pos.y, pos.z) or nil
		table.insert(points, {
			pos = Vector(pos.x, pos.y, pos.z), previous = Vector(pos.x, pos.y, pos.z),
			safe = Vector(pos.x, pos.y, pos.z), pin = pin, routePos = pin, linkLength = length,
		})
	end

	append(route[1], false)

	for segmentId, segment in ipairs(divisions) do
		for part = 1, segment.parts do
			local pos = LerpVector(part / segment.parts, route[segmentId], route[segmentId + 1])
			append(pos, part == segment.parts and segmentId < #route - 1, segment.length / segment.parts)
		end
	end

	self.points = points
	self.plannedRoute = true
	self.routePlanStart, self.routePlanEnd = route[1], route[#route]
	self.routeRestLength = math.max(1, totalLength)
	self.visualLength = self:GetVisualLength(route[1], route[#route])
	self.renderUnsafe = false
	self.segmentBlocked = false
	self.sleeping = false
	self.restSteps = 0
	self.renderDirty = true
	return true
end

function ENT:RebuildSafeRoute(startPos, endPos)
	if not buildSafeRoute or CurTime() < self.routeRebuildAt then return false end

	self.routeRebuildAt = CurTime() + .25
	local route

	-- Preserve the settled end when the far end falls behind an obstacle.
	if self.leadExit and self.points[2].x and self.points[1].pos:DistToSqr(startPos) < .01 then
		local prefix = {startPos}
		local length = 0

		for index = 2, math.floor(#self.points / 3) do
			local point = self.points[index]
			if point.pos.z > startPos.z then break end

			collisionTrace.start, collisionTrace.endpos = prefix[#prefix], point.pos
			if util.TraceHull(collisionTrace).Hit then break end

			length = length + prefix[#prefix]:Distance(point.pos)
			table.insert(prefix, point.pos)
		end

		if #prefix > 1 and length > 0 then
			local tail = buildSafeRoute(prefix[#prefix], endPos, self:GetCableLength() - length)
			if tail and #prefix + #tail - 1 <= 65 then
				for index = 2, #tail do table.insert(prefix, tail[index]) end
				route = prefix
			end
		end
	end

	route = route or buildSafeRoute(startPos, endPos, self:GetCableLength())
	if not route or not self:SeedSafeRoute(route) then return false end

	self.routePlanStart, self.routePlanEnd = startPos, endPos
	return self:IsCableClear()
end

local function projectSegmentPoint(point, hx, hy, hz, nx, ny, nz)
	if point.pin then return end
	local distance = (hx - point.x) * nx + (hy - point.y) * ny + (hz - point.z) * nz + .1
	segmentTarget.x, segmentTarget.y, segmentTarget.z = point.x + nx * distance, point.y + ny * distance, point.z + nz * distance
	collisionTrace.start, collisionTrace.endpos = point.safe, segmentTarget
	local trace = util.TraceHull(collisionTrace)

	if trace.StartSolid then
		local escaped = escapeSolid(point.safe)
		point.x, point.y, point.z = escaped.x, escaped.y, escaped.z
	elseif trace.Hit then
		point.x = trace.HitPos.x + trace.HitNormal.x * .1
		point.y = trace.HitPos.y + trace.HitNormal.y * .1
		point.z = trace.HitPos.z + trace.HitNormal.z * .1
	else
		point.x, point.y, point.z = segmentTarget.x, segmentTarget.y, segmentTarget.z
	end

	point.px, point.py, point.pz = point.x, point.y, point.z
	point.pos.x, point.pos.y, point.pos.z = point.x, point.y, point.z
	point.safe.x, point.safe.y, point.safe.z = point.x, point.y, point.z
	point.contact = true
	point.routePos = point.routePos or Vector()
	point.routePos.x, point.routePos.y, point.routePos.z = point.x, point.y, point.z
end

function ENT:TrimRoute()
	local count = #self.points
	local previous = self.points[1].pos

	for pointId = 2, count - 1 do
		local point = self.points[pointId]

		if point.routePos then
			local nextPos = self.points[count].pos

			for nextId = pointId + 1, count - 1 do
				if self.points[nextId].routePos then
					nextPos = self.points[nextId].routePos
					break
				end
			end

			collisionTrace.start, collisionTrace.endpos = previous, nextPos
			local trace = util.TraceHull(collisionTrace)

			if not trace.Hit and not trace.StartSolid then
				point.routePos = nil
			else
				previous = point.routePos
			end
		end
	end
end

function ENT:ResolveSegments()
	local count = #self.points
	self.segmentBlocked = false
	local changed = false

	for segmentId = 1, count - 1 do
		local first, second = self.points[segmentId], self.points[segmentId + 1]
		collisionTrace.start, collisionTrace.endpos = first.pos, second.pos
		local trace = util.TraceHull(collisionTrace)
		if trace.StartSolid then self.segmentBlocked = true end

		if trace.Hit and not trace.StartSolid then
			changed = true
			local point = second

			if segmentId == count - 1 then
				point = first
				collisionTrace.start, collisionTrace.endpos = second.pos, first.pos
				trace = util.TraceHull(collisionTrace)
			end

			if trace.Hit and not trace.StartSolid then
				projectSegmentPoint(point, trace.HitPos.x, trace.HitPos.y, trace.HitPos.z, trace.HitNormal.x, trace.HitNormal.y, trace.HitNormal.z)
			end

			collisionTrace.start, collisionTrace.endpos = first.pos, second.pos
			trace = util.TraceHull(collisionTrace)

			if trace.Hit and not trace.StartSolid and segmentId > 1 and point ~= first then
				collisionTrace.start, collisionTrace.endpos = second.pos, first.pos
				trace = util.TraceHull(collisionTrace)

				if trace.Hit and not trace.StartSolid then
					projectSegmentPoint(first, trace.HitPos.x, trace.HitPos.y, trace.HitPos.z, trace.HitNormal.x, trace.HitNormal.y, trace.HitNormal.z)
				end

				collisionTrace.start, collisionTrace.endpos = first.pos, second.pos
				trace = util.TraceHull(collisionTrace)
			end

			if trace.Hit and not trace.StartSolid then
				-- Opposite-face contacts need a side detour, not projection through the solid.
				segmentMidpoint.x = (first.x + second.x) * .5
				segmentMidpoint.y = (first.y + second.y) * .5
				-- A corner can also straddle a curb; search above both ends rather than inside the raised floor.
				segmentMidpoint.z = math.max(first.z, second.z) + 2
				local corner, normal = escapeSolid(segmentMidpoint, trace.HitNormal.x, trace.HitNormal.y, trace.HitNormal.z)

				if normal then
					if segmentId > 1 then projectSegmentPoint(first, corner.x, corner.y, corner.z, normal.x, normal.y, normal.z) end
					if segmentId < count - 1 then projectSegmentPoint(second, corner.x, corner.y, corner.z, normal.x, normal.y, normal.z) end
				end

				collisionTrace.start, collisionTrace.endpos = first.pos, second.pos
				trace = util.TraceHull(collisionTrace)
			end

			if trace.Hit or trace.StartSolid then self.segmentBlocked = true end
		end
	end

	if changed then self:TrimRoute() end
end

function ENT:SimulateCable(startPos, endPos)
	local points = self.points
	local count = #points

	if CurTime() >= self.routeCheckAt or not self.routeStart
		or startPos:DistToSqr(self.routeStart) > .000001 or endPos:DistToSqr(self.routeEnd) > .000001 then
		collisionTrace.start, collisionTrace.endpos = startPos, endPos
		local trace = util.TraceHull(collisionTrace)
		self.routeBlocked = trace.Hit or trace.StartSolid

		if self.plannedRoute and (not self.routeBlocked or routeMoved(self, startPos, endPos)) then
			-- Release the detour without replacing the chain or its Verlet history.
			self.plannedRoute = false

			for pointId = 2, count - 1 do
				points[pointId].routePos = nil
				points[pointId].pin = nil
			end
		end

		local firstCheck = not self.routeStart
		self.routeStart, self.routeEnd = startPos, endPos
		self.routeCheckAt = CurTime() + 1

		if firstCheck and self.routeBlocked then
			self:RebuildSafeRoute(startPos, endPos)
			if self.points ~= points then return end
		end
	end

	local targetLength = self:GetVisualLength(startPos, endPos)
	self.visualLength = math.max(startPos:Distance(endPos), self.visualLength + (targetLength - self.visualLength) * .15)
	local segmentLength = self.visualLength / (count - 1)
	local minimumSpan = segmentLength * 1.85
	local minimumSpanSqr = minimumSpan * minimumSpan
	points[1].pos = startPos
	points[count].pos = endPos

	-- Numeric working coordinates avoid allocating vectors inside the constraint solver.
	for pointId = 1, count do
		local point = points[pointId]
		local pos = point.pos
		point.x, point.y, point.z = pos.x, pos.y, pos.z
		point.contact = false

		-- Gradually redistribute the short links left around released corners.
		if not self.plannedRoute and point.linkLength then
			point.linkLength = Lerp(.1, point.linkLength, self.routeRestLength / (count - 1))
		end

		if pointId > 1 and pointId < count then
			local previous = point.previous
			point.px, point.py, point.pz = point.x, point.y, point.z

			if not point.pin then
				point.x = point.x + (point.x - previous.x) * .985
				point.y = point.y + (point.y - previous.y) * .985
				point.z = point.z + (point.z - previous.z) * .985 + gravityStep.z
			end
		end
	end

	-- Verlet integration followed by length constraints and world collision projection.
	for iteration = 1, 24 do
		for pointId = 2, count - 1 do
			local first = points[pointId - 1]
			local last = points[pointId + 1]
			local dx, dy, dz = last.x - first.x, last.y - first.y, last.z - first.z
			local spanSqr = dx * dx + dy * dy + dz * dz

			if not points[pointId].pin and spanSqr < minimumSpanSqr then
				local point = points[pointId]
				local stiffness = .1 * (1 - math.sqrt(spanSqr) / minimumSpan)
				dx = ((first.x + last.x) * .5 - point.x) * stiffness
				dy = ((first.y + last.y) * .5 - point.y) * stiffness
				dz = ((first.z + last.z) * .5 - point.z) * stiffness
				point.x, point.y, point.z = point.x + dx, point.y + dy, point.z + dz
				point.px, point.py, point.pz = point.px + dx, point.py + dy, point.pz + dz
			end
		end

		for segmentIndex = 1, count - 1 do
			local segmentId = iteration % 2 == 0 and count - segmentIndex or segmentIndex
			local first = points[segmentId]
			local second = points[segmentId + 1]
			local dx, dy, dz = second.x - first.x, second.y - first.y, second.z - first.z
			local distance = math.sqrt(dx * dx + dy * dy + dz * dz)

			-- A rope resists stretching, not compression; pushing short links apart creates floor zigzags.
			local limit = second.linkLength and second.linkLength * self.visualLength / self.routeRestLength or segmentLength

			if distance > limit then
				local correction = (distance - limit) / distance
				dx, dy, dz = dx * correction, dy * correction, dz * correction

				if segmentId == 1 or first.pin then
					if segmentId < count - 1 and not second.pin then
						second.x, second.y, second.z = second.x - dx, second.y - dy, second.z - dz
					end
				elseif segmentId == count - 1 or second.pin then
					first.x, first.y, first.z = first.x + dx, first.y + dy, first.z + dz
				else
					dx, dy, dz = dx * .5, dy * .5, dz * .5
					first.x, first.y, first.z = first.x + dx, first.y + dy, first.z + dz
					second.x, second.y, second.z = second.x - dx, second.y - dy, second.z - dz
				end
			end
		end

		if iteration % 12 == 0 then
			for pointId = 2, count - 1 do
				local point = points[pointId]
				point.pos.x, point.pos.y, point.pos.z = point.x, point.y, point.z
				point.previous.x, point.previous.y, point.previous.z = point.px, point.py, point.pz
				-- Verlet history includes bend corrections; it is not a collision-safe starting position.
				collisionTrace.start = point.safe
				collisionTrace.endpos = point.pos
				local trace = not point.pin and util.TraceHull(collisionTrace) or noCollision

				if trace.StartSolid then
					local escaped = escapeSolid(point.safe)
					point.x, point.y, point.z = escaped.x, escaped.y, escaped.z
					point.px, point.py, point.pz = point.x, point.y, point.z
					point.contact = true
				elseif trace.Hit then
					point.x = trace.HitPos.x + trace.HitNormal.x * .1
					point.y = trace.HitPos.y + trace.HitNormal.y * .1
					point.z = trace.HitPos.z + trace.HitNormal.z * .1
					point.px, point.py, point.pz = point.x, point.y, point.z
					point.contact = true
				end

				point.safe.x, point.safe.y, point.safe.z = point.x, point.y, point.z
			end
		end
	end

	local touching = self.routeBlocked

	for pointId = 2, count - 1 do
		local point = points[pointId]
		point.pos.x, point.pos.y, point.pos.z = point.x, point.y, point.z
		if point.contact then touching = true end
	end

	if touching and not self.plannedRoute then self:ResolveSegments() else self.segmentBlocked = false end
	local stable = not self.segmentBlocked and math.abs(self.visualLength - targetLength) < .01

	for pointId = 2, count - 1 do
		local point = points[pointId]

		if self.restSteps == 0 then
			point.restX, point.restY, point.restZ = point.x, point.y, point.z
		end

		-- A rest envelope tolerates tiny contact jitter without sleeping a drifting cable.
		local dx, dy, dz = point.x - point.restX, point.y - point.restY, point.z - point.restZ
		if dx * dx + dy * dy + dz * dz > .0625 then stable = false end

		point.pos.x, point.pos.y, point.pos.z = point.x, point.y, point.z
		point.previous.x, point.previous.y, point.previous.z = point.px, point.py, point.pz
	end

	self.renderDirty = true

	if self.segmentBlocked or self.routeBlocked and not self:IsCableClear() then
		if self:RebuildSafeRoute(startPos, endPos) then return end
		self.renderUnsafe = true
	else
		self.renderUnsafe = false
	end

	self.restSteps = stable and self.restSteps + 1 or 0
	self.sleeping = self.restSteps >= 30 and self:IsCableClear()

	if self.sleeping then
		self.sleepCheckAt = CurTime() + 1
	elseif self.restSteps >= 30 then
		self.restSteps = 0
		self.segmentBlocked = true
	end
end

local function stripLead(socket, origin, target)
	local up = socket:GetUp()
	local direction = target - origin
	local lateral = direction - up * direction:Dot(up)
	if lateral:LengthSqr() < 8 ^ 2 then return end

	-- Clear the housing before gravity pulls the free span down.
	local tip = origin + up * 2.5
	local exit = origin + lateral:GetNormalized() * 4.5 + up * .5
	for _, pos in ipairs({origin, exit}) do
		collisionTrace.start, collisionTrace.endpos = pos, tip
		if util.TraceHull(collisionTrace).Hit then return end
	end

	return exit, tip
end

function ENT:Think()
	local socket = self:GetSocket()
	local device = self:GetDevice()
	local now = CurTime()
	local maxLength = self:GetCableLength()
	self:SetNextClientThink(now)

	if not IsValid(socket) or not IsValid(device) or maxLength <= 0 then
		self.points = nil
		self.renderPoints = nil
		self:SetNextClientThink(now + .1)
		return true
	end

	local startPos = socket:LocalToWorld(self:GetSocketAnchor())
	local endPos = device:LocalToWorld(self:GetDeviceAnchor())

	local eyePos = EyePos()

	if eyePos:DistToSqr(startPos) > maxDistanceSqr and eyePos:DistToSqr(endPos) > maxDistanceSqr then
		self.points = nil
		self.renderPoints = nil
		self:SetNextClientThink(now + .25)
		return true
	end

	if socket.IsPowerStrip then
		if startPos ~= self.leadOrigin or endPos ~= self.lastEnd then
			self.leadOrigin = startPos
			self.leadExit, self.leadTip = stripLead(socket, startPos, endPos)
			self.renderDirty = true
		end

		startPos = self.leadExit or startPos
	end

	if not self.points or self.curveVersion ~= 10
		or startPos:DistToSqr(self.lastStart) > 128 ^ 2 or endPos:DistToSqr(self.lastEnd) > 128 ^ 2 then
		self:ResetCable(startPos, endPos)
	end

	local moved = startPos:DistToSqr(self.lastStart) > .000001 or endPos:DistToSqr(self.lastEnd) > .000001
	local lengthChanged = self.maxLength ~= maxLength
	local planMoved = routeMoved(self, startPos, endPos)

	if self.sleeping and not moved and not lengthChanged and not planMoved then
		if now < self.sleepCheckAt then
			self.simulationTime = now
			self.accumulator = 0
			return true
		end

		-- Validate resting geometry without injecting another gravity/bend step into a stationary cable.
		if self:IsCableClear() then
			self.sleepCheckAt = now + 1
			self.simulationTime = now
			self.accumulator = 0
			return true
		end

		self.sleeping = false
		self.restSteps = 0
		self.simulationTime = now
		self.accumulator = timeStep
	elseif moved or lengthChanged or planMoved then
		self.sleeping = false
		self.restSteps = 0
		self.boundsDirty = true
		self.renderDirty = true
	end

	self.maxLength = maxLength
	self.visualLength = math.max(self.visualLength, startPos:Distance(endPos))
	self.accumulator = math.min(self.accumulator + math.max(0, now - self.simulationTime), timeStep * 3)
	self.simulationTime = now

	while self.accumulator >= timeStep do
		self:SimulateCable(startPos, endPos)
		self.accumulator = self.accumulator - timeStep

		if self.sleeping then
			self.accumulator = 0
			break
		end
	end

	self.points[1].pos = startPos
	self.points[#self.points].pos = endPos
	self.lastStart = startPos
	self.lastEnd = endPos

	if self.boundsDirty then
		local padding = Vector(maxLength, maxLength, maxLength)
		self:SetRenderBoundsWS(
			Vector(math.min(startPos.x, endPos.x), math.min(startPos.y, endPos.y), math.min(startPos.z, endPos.z)) - padding,
			Vector(math.max(startPos.x, endPos.x), math.max(startPos.y, endPos.y), math.max(startPos.z, endPos.z)) + padding
		)
		self.boundsDirty = false
	end

	return true
end

local function smoothContacts(points, leadExit)
	local first = 2
	if leadExit then
		-- Floor contact toggles between steps. Keep the low span on the simulated curve.
		while first < #points and points[first].pos.z <= leadExit.z do first = first + 1 end
	end

	-- Slide bends along the supporting surface without changing Verlet history.
	for pass = 1, 3 do
		for index = first, #points - 1 do
			local point = points[index]
			if not point.contact and not point.routePos then continue end

			local left, right = points[index - 1].drawPos, points[index + 1].drawPos
			local pos = point.drawPos
			local target = LerpVector(.5, left, right)
			if (pos - left):Dot(right - pos) > 0 then target = LerpVector(.5, pos, target) end
			if pos:DistToSqr(target) < .0025 then continue end

			collisionTrace.start, collisionTrace.endpos = pos, target
			local trace = util.TraceHull(collisionTrace)
			if trace.StartSolid then continue end

			if trace.Hit then
				local normal = trace.HitNormal
				target = target - normal * (target - pos):Dot(normal)
			end

			collisionTrace.start, collisionTrace.endpos = left, target
			if util.TraceHull(collisionTrace).Hit then continue end
			collisionTrace.start = right
			if not util.TraceHull(collisionTrace).Hit then point.drawPos = target end
		end
	end
end

function ENT:BuildRenderCurve()
	local count = #self.points
	for _, point in ipairs(self.points) do point.drawPos = point.pos end
	if self.routeBlocked then smoothContacts(self.points, self.leadExit) end

	local nodes = self.renderPoints or {}
	self.renderPoints = nodes
	local textureOffset = 0
	local firstPos = self.leadTip and self.leadOrigin or self.points[1].pos
	local previousX, previousY, previousZ = firstPos.x, firstPos.y, firstPos.z
	local nodeId = 1
	if not nodes[1] then nodes[1] = {pos = Vector(), offset = 0} end
	nodes[1].pos.x, nodes[1].pos.y, nodes[1].pos.z = previousX, previousY, previousZ

	if self.leadTip then
		for step = 1, 8 do
			local t = step / 8
			local pos = firstPos * ((1 - t) ^ 2) + self.leadTip * (2 * t * (1 - t)) + self.leadExit * (t * t)
			textureOffset = textureOffset + nodes[nodeId].pos:Distance(pos) / 16
			nodeId = nodeId + 1
			nodes[nodeId] = {pos = pos, offset = textureOffset}
			previousX, previousY, previousZ = pos.x, pos.y, pos.z
		end
	end

	for segmentId = 1, count - 1 do
		local first = self.points[math.max(1, segmentId - 1)].drawPos
		local startPos = self.points[segmentId].drawPos
		local endPos = self.points[segmentId + 1].drawPos
		local last = self.points[math.min(count, segmentId + 2)].drawPos
		local sx, sy, sz = startPos.x, startPos.y, startPos.z
		local dx, dy, dz = endPos.x - sx, endPos.y - sy, endPos.z - sz
		local tx, ty, tz = (endPos.x - first.x) * .5, (endPos.y - first.y) * .5, (endPos.z - first.z) * .5
		local ex, ey, ez = (last.x - sx) * .5, (last.y - sy) * .5, (last.z - sz) * .5
		local firstPoint = self.points[math.max(1, segmentId - 1)]
		local startPoint, endPoint = self.points[segmentId], self.points[segmentId + 1]
		local lastPoint = self.points[math.min(count, segmentId + 2)]
		local linear = firstPoint.contact or firstPoint.routePos or startPoint.contact or startPoint.routePos
			or endPoint.contact or endPoint.routePos or lastPoint.contact or lastPoint.routePos

		for step = 1, curveSteps do
			local weights = curveWeights[step]
			local x = sx + dx * weights[1] + tx * weights[2] + ex * weights[3]
			local y = sy + dy * weights[1] + ty * weights[2] + ey * weights[3]
			local z = sz + dz * weights[1] + tz * weights[2] + ez * weights[3]

			if linear then
				local fraction = step / curveSteps
				x, y, z = sx + dx * fraction, sy + dy * fraction, sz + dz * fraction
			end

			local ux, uy, uz = x - previousX, y - previousY, z - previousZ
			textureOffset = textureOffset + math.sqrt(ux * ux + uy * uy + uz * uz) / 16
			nodeId = nodeId + 1
			if not nodes[nodeId] then nodes[nodeId] = {pos = Vector()} end
			local node = nodes[nodeId]
			node.pos.x, node.pos.y, node.pos.z = x, y, z
			node.offset = textureOffset
			node.linear = not not linear
			previousX, previousY, previousZ = x, y, z
		end
	end

	while #nodes > nodeId do table.remove(nodes) end

	self.renderDirty = false
end

function ENT:IsCableClear()
	for pointId = 2, #self.points do
		collisionTrace.start, collisionTrace.endpos = self.points[pointId - 1].pos, self.points[pointId].pos
		local trace = util.TraceHull(collisionTrace)
		if trace.Hit or trace.StartSolid then return false end
	end

	if self.renderDirty or not self.renderPoints then self:BuildRenderCurve() end

	for nodeId = 2, #self.renderPoints do
		local node = self.renderPoints[nodeId]

		if not node.linear then
			collisionTrace.start, collisionTrace.endpos = self.renderPoints[nodeId - 1].pos, node.pos
			local trace = util.TraceHull(collisionTrace)
			if trace.Hit or trace.StartSolid then return false end
		end
	end

	return true
end

function ENT:DrawTranslucent()
	if not self.points then return end
	if self.renderUnsafe then return end
	if not IsValid(self:GetSocket()) or not IsValid(self:GetDevice()) then return end
	if self.renderDirty or not self.renderPoints then self:BuildRenderCurve() end

	render.SetMaterial(cableMaterial)
	render.StartBeam(#self.renderPoints)

	for _, node in ipairs(self.renderPoints) do
		render.AddBeam(node.pos, .56, node.offset, color_white)
	end

	render.EndBeam()
end

