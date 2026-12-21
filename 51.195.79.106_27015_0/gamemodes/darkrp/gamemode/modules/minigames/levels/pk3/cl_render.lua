-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/levels/pk3/cl_render.lua
local pk3 = DarkRP.Minigames.PK3
local renderer = {}
renderer.__index = renderer
local live = pk3.RenderHandles or {}
pk3.RenderHandles = live

function renderer:Destroy()
	if self.destroyed then return end
	self.destroyed = true
	live[self] = nil
	for _, batch in ipairs(self.batches) do
		if batch.mesh then batch.mesh:Destroy() end
	end
	self.release(self)
	self.batches, self.visible, self.map = nil, nil, nil
end

hook.Add("ShutDown", "Minigames.PK3.Render", function()
	for handle in pairs(live) do handle:Destroy() end
end)

local function memberships(map)
	local members = {}
	if not map.vis then return members end
	local refs = 0
	for _, leaf in ipairs(map.leaves) do
		if leaf.cluster >= 0 then
			for _, faceId in ipairs(leaf.faces) do
				refs = refs + 1
				assert(refs <= 524288, "FBSP leaf face budget exceeded")
				local list = members[faceId] or {}
				members[faceId] = list
				list[leaf.cluster] = true
			end
		end
	end
	return members
end

local function build(handle, archive, map, hash)
	local material, lightmap = pk3.RenderAssets(handle, archive, map, hash)
	local membershipsByFace, groups = memberships(map), {}
	local total = 0
	for faceId, face in ipairs(map.faces) do
		local vertices = face.vertices
		local mat, transparent, drawOverride
		if vertices and #vertices > 0 then mat, transparent, drawOverride = material(face.shader, face.lightmap ~= nil) end
		if mat then
			assert(#vertices % 3 == 0, "Incomplete FBSP triangle")
			total = total + #vertices
			assert(total <= 1200000, "FBSP renderer vertex budget exceeded")
			local clusters = {}
			for cluster in pairs(membershipsByFace[faceId] or {}) do table.insert(clusters, cluster) end
			table.sort(clusters)
			local pos = vertices[1].pos
			local key = table.concat({face.shader, face.lightmap or 0, math.floor(pos.x / 1024),
				math.floor(pos.y / 1024), math.floor(pos.z / 1024), table.concat(clusters, ",")}, ":")
			local batch = groups[key]
			for first = 1, #vertices, 3 do
				if not batch or #batch.vertices >= 32766 then
					assert(#handle.batches < 8192, "FBSP renderer mesh budget exceeded")
					batch = {material = mat, drawOverride = drawOverride, page = lightmap(face.lightmap), vertices = {}, clusters = clusters,
						transparent = transparent, mins = Vector(math.huge, math.huge, math.huge),
						maxs = Vector(-math.huge, -math.huge, -math.huge)}
					groups[key] = batch
					table.insert(handle.batches, batch)
				end

				for i = first, first + 2 do
					local src = vertices[i]
					local point = src.pos + map.offset
					local mins, maxs = batch.mins, batch.maxs
					mins.x, mins.y, mins.z = math.min(mins.x, point.x), math.min(mins.y, point.y), math.min(mins.z, point.z)
					maxs.x, maxs.y, maxs.z = math.max(maxs.x, point.x), math.max(maxs.y, point.y), math.max(maxs.z, point.z)
					table.insert(batch.vertices, {pos = point, normal = src.normal, color = src.color,
						u = src.u, v = src.v, u1 = src.lu, v1 = src.lv})
				end
			end
		end
	end
	assert(total > 0, "FBSP has no drawable surfaces")
	for _, batch in ipairs(handle.batches) do
		batch.mesh = Mesh(batch.material)
		batch.mesh:BuildFromTriangles(batch.vertices)
		batch.vertices = nil
		batch.center = (batch.mins + batch.maxs) * .5
		batch.radius = (batch.maxs - batch.center):Length()
	end
end

function pk3.PrepareRender(archive, map, hash)
	local handle = setmetatable({batches = {}, files = {}, map = map, release = pk3.ReleaseRenderImages}, renderer)
	local ok, err = pcall(build, handle, archive, map, hash)
	if not ok then
		handle:Destroy()
		return nil, tostring(err)
	end
	live[handle] = true
	return handle
end

local function viewCluster(map, origin)
	if not map.vis then return -1 end
	local point = origin - map.offset
	local mins, maxs = map.mins, map.maxs
	if point.x < mins.x or point.x > maxs.x or point.y < mins.y or point.y > maxs.y or point.z < mins.z or point.z > maxs.z then return -1 end
	local index = 1
	for depth = 1, 256 do
		if index < 0 then
			local leaf = map.leaves[-index]
			return leaf and leaf.cluster or -1
		end
		local node = map.nodes[index]
		if not node then break end
		local plane = map.planes[node.plane]
		index = point:Dot(plane.normal) >= plane.dist and node.front or node.back
	end
	return -1
end

local function visible(batch, vis, cluster)
	if cluster < 0 or cluster >= vis.count or #batch.clusters == 0 then return true end
	local row = cluster * vis.stride + 1
	for _, target in ipairs(batch.clusters) do
		if target == cluster then return true end
		local byte = vis.data:byte(row + math.floor(target / 8))
		if not byte or bit.band(byte, 2 ^ (target % 8)) ~= 0 then return true end
	end
	return false
end

local function drawBatch(batch)
	if batch.drawOverride then return batch.drawOverride(batch.mesh, batch.page) end
	render.SetMaterial(batch.material)
	if batch.page then render.SetLightmapTexture(batch.page) end
	batch.mesh:Draw()
end

local function farFirst(left, right)
	return left.distance > right.distance
end

local function draw(self, shift)
	if self.destroyed then return end
	local view = render.GetViewSetup(true)
	local origin = view.origin or EyePos()
	if shift then origin = origin - shift end
	local cluster = viewCluster(self.map, origin)
	if self.cluster ~= cluster then
		self.cluster, self.visible = cluster, {}
		for _, batch in ipairs(self.batches) do
			if visible(batch, self.map.vis, cluster) then table.insert(self.visible, batch) end
		end
	end

	local aspect = view.aspect or view.aspectratio
	if not aspect or aspect <= 0 then aspect = (view.width or ScrW()) / math.max(view.height or ScrH(), 1) end
	local angles = view.angles or EyeAngles()
	local forward, right, up = angles:Forward(), angles:Right(), angles:Up()
	local tanX = math.tan(math.rad(view.fov or 90) * .5)
	local tanY = tanX / aspect
	local normX, normY = math.sqrt(1 + tanX * tanX), math.sqrt(1 + tanY * tanY)
	local transparent = {}
	for _, batch in ipairs(self.visible) do
		local delta = batch.center - origin
		local depth, radius = forward:Dot(delta), batch.radius
		if view.ortho or (depth + radius >= 0 and math.abs(right:Dot(delta)) <= depth * tanX + radius * normX
			and math.abs(up:Dot(delta)) <= depth * tanY + radius * normY) then
			if batch.transparent then
				batch.distance = depth
				table.insert(transparent, batch)
			else
				drawBatch(batch)
			end
		end
	end
	table.sort(transparent, farFirst)
	for _, batch in ipairs(transparent) do drawBatch(batch) end
end

function renderer:Draw(shift, matrix)
	if not matrix then return draw(self) end

	cam.PushModelMatrix(matrix, true)
	local ok, reason = xpcall(draw, debug.traceback, self, shift)
	cam.PopModelMatrix()
	if not ok then error(reason, 0) end
end

