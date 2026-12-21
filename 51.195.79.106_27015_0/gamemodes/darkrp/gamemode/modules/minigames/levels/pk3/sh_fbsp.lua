-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/levels/pk3/sh_fbsp.lua
local pk3 = DarkRP.Minigames.PK3 or {}
DarkRP.Minigames.PK3 = pk3

-- Qfusion qfiles.h, FBSP v1 (not IBSP or Source VBSP). Disk indices are zero based.
local strides = {1,72,16,36,48,4,4,40,12,12,80,4,72,148,1,30,1,2}
local limits = {262144,1024,32768,16384,16384,100000,100000,256,8192,64000,65536,200000,256,12000,8388608,65536,2097152,524288}
local function check(ok, reason)
	if not ok then error("FBSP: " .. reason, 0) end
end

local function range(first, count, total)
	check(first >= 0 and count >= 0 and first + count <= total, "bad record range")
end

local function inside(p, mins, maxs, e)
	return p.x >= mins.x-e and p.y >= mins.y-e and p.z >= mins.z-e and p.x <= maxs.x+e and p.y <= maxs.y+e and p.z <= maxs.z+e
end

local function contains(bitfield, mask)
	return bit.band(bitfield, mask) ~= 0
end

local function readLumps(data)
	check(type(data) == "string" and #data >= 152 and #data <= 32*1024*1024, "invalid file size")
	local function uint(p)
		local a,b,c,d = data:byte(p,p+3)
		return a + b*256 + c*65536 + d*16777216
	end
	local function int(p)
		local n = uint(p)
		return n < 2147483648 and n or n-4294967296
	end
	local function float(p)
		local n = uint(p)
		local exponent = math.floor(n/8388608)%256
		check(exponent < 255, "non-finite float")
		local mantissa = n%8388608
		local value = exponent == 0 and mantissa*2^-149 or (8388608+mantissa)*2^(exponent-150)
		return n < 2147483648 and value or -value
	end
	check(data:sub(1,4) == "FBSP" and int(5) == 1, "expected FBSP version 1")
	local starts,counts,ends = {},{},{}
	for id,stride in ipairs(strides) do
		local first,bytes = int(1+id*8),int(5+id*8)
		check(first >= 0 and bytes >= 0 and first+bytes <= #data and (bytes == 0 or first >= 152), "bad lump extent")
		check(bytes%stride == 0 and bytes/stride <= limits[id], "invalid or oversized lump " .. id)
		if bytes > 0 then
			for other,finish in pairs(ends) do check(first >= finish or first+bytes < starts[other], "overlapping lumps") end
			ends[id] = first+bytes
		end
		starts[id],counts[id] = first+1,bytes/stride
	end
	return {
		count = counts, int = int, float = float,
		at = function(id,index) return starts[id]+strides[id]*index end,
		vec = function(p) return Vector(float(p),float(p+4),float(p+8)) end,
		ivec = function(p) return Vector(int(p),int(p+4),int(p+8)) end,
		bytes = function(id) return data:sub(starts[id],starts[id]+counts[id]*strides[id]-1) end
	}
end

local function readTree(map,r)
	local at,int,count = r.at,r.int,r.count
	for index = 0,count[3]-1 do
		local p = at(3,index)
		local normal,dist = r.vec(p),r.float(p+12)
		check(math.abs(normal:LengthSqr()-1) < .005 and math.abs(dist) <= 262144, "invalid plane")
		table.insert(map.planes,{normal = normal,dist = dist})
	end
	if count[17] > 0 then
		local p = at(17,0)
		local clusters,stride = int(p),int(p+4)
		check(clusters > 0 and clusters <= count[5] and stride >= math.ceil(clusters/8) and clusters*stride+8 == count[17], "invalid visibility table")
		map.vis = {count = clusters,stride = stride,data = r.bytes(17):sub(9)}
	end
	local faceRefs = 0
	for index = 0,count[5]-1 do
		local p = at(5,index)
		local leaf = {cluster = int(p),mins = r.ivec(p+8),maxs = r.ivec(p+20),faces = {}}
		check(leaf.cluster >= -1 and (not map.vis or leaf.cluster < map.vis.count), "invalid cluster")
		local first,n = int(p+32),int(p+36)
		range(first,n,count[6])
		range(int(p+40),int(p+44),count[7])
		faceRefs = faceRefs+n
		check(faceRefs <= limits[6], "too many leaf face references")
		for ref = first,first+n-1 do
			local face = int(at(6,ref))
			range(face,1,count[14])
			table.insert(leaf.faces,face+1)
		end
		table.insert(map.leaves,leaf)
	end
	local function child(id)
		check(id >= -count[5] and id < count[4], "invalid BSP child")
		return id >= 0 and id+1 or id
	end
	for index = 0,count[4]-1 do
		local p = at(4,index)
		range(int(p),1,count[3])
		table.insert(map.nodes,{plane = int(p)+1,front = child(int(p+4)),back = child(int(p+8))})
	end
	local seen = {}
	local function visit(id,depth)
		if id < 0 then return end
		check(not seen[id] and depth <= 128, "cyclic or too-deep BSP tree")
		seen[id] = true
		visit(map.nodes[id].front,depth+1)
		visit(map.nodes[id].back,depth+1)
	end
	if #map.nodes > 0 then visit(1,1) end
end

-- Fixed quadratic subdivision keeps neighboring patches watertight and budgets deterministic.
local subdivisions = 4
local function tessellate(face,source,first,width,height)
	local function basis(t) return {(1-t)^2,2*t*(1-t),t*t} end
	for row = 0,height-3,2 do
		for col = 0,width-3,2 do
			local grid = {}
			for y = 0,subdivisions do
				local by = basis(y/subdivisions)
				for x = 0,subdivisions do
					local bx = basis(x/subdivisions)
					local pos,normal = Vector(),Vector()
					local u,v,lu,lv,red,green,blue,alpha = 0,0,0,0,0,0,0,0
					for j = 0,2 do
						for i = 0,2 do
							local control = source[first+(row+j)*width+col+i+1]
							local w = bx[i+1]*by[j+1]
							pos = pos+control.pos*w
							normal = normal+control.normal*w
							u,v = u+control.u*w,v+control.v*w
							lu,lv = lu+control.lu*w,lv+control.lv*w
							local c = control.color
							red,green,blue,alpha = red+c.r*w,green+c.g*w,blue+c.b*w,alpha+c.a*w
						end
					end
					table.insert(grid,{pos=pos,normal=normal:GetNormalized(),u=u,v=v,lu=lu,lv=lv,color=Color(red,green,blue,alpha)})
				end
			end
			local function triangle(a,b,c)
				a,b,c = grid[a],grid[b],grid[c]
				local n = (b.pos-a.pos):Cross(c.pos-a.pos)
				if n:LengthSqr() < .000001 then return end
				-- Qfusion indexed surfaces wind clockwise relative to their normals.
				if n:Dot(a.normal+b.normal+c.normal) > 0 then b,c = c,b end
				table.insert(face.vertices,a)
				table.insert(face.vertices,b)
				table.insert(face.vertices,c)
			end
			for y = 0,subdivisions-1 do
				for x = 0,subdivisions-1 do
					local a = y*(subdivisions+1)+x+1
					triangle(a,a+1,a+subdivisions+2)
					triangle(a,a+subdivisions+2,a+subdivisions+1)
				end
			end
		end
	end
end

local function readFaces(map,r,data)
	local at,int,count = r.at,r.int,r.count
	map.lightmaps = r.bytes(15)
	local lightCount = #map.lightmaps/(512*512*3)
	check(lightCount%1 == 0,"invalid lightmaps")
	for index = 0,count[2]-1 do
		local p = at(2,index)
		local name = data:sub(p,p+63):match("^[^%z]*")
		table.insert(map.shaders,{name=name,flags=int(p+64),contents=int(p+68)})
	end
	local source = {}
	for index = 0,count[11]-1 do
		local p = at(11,index)
		local pos,normal = r.vec(p),r.vec(p+52)
		check(inside(pos,map.mins,map.maxs,1) and normal:LengthSqr() <= 2,"invalid surface vertex")
		local u,v,lu,lv = r.float(p+12),r.float(p+16),r.float(p+20),r.float(p+24)
		check(math.max(math.abs(u),math.abs(v),math.abs(lu),math.abs(lv)) < 1048576,"invalid texture coordinates")
		table.insert(source,{pos=pos,normal=normal,u=u,v=v,lu=lu,lv=lv,color=Color(data:byte(p+64,p+67))})
	end
	local budget = 220000
	for index = 0,count[14]-1 do
		local p = at(14,index)
		local shader,kind,light = int(p),int(p+8),int(p+36)
		range(shader,1,#map.shaders)
		check(light < lightCount,"invalid lightmap reference")
		local first,n,element,indices = int(p+12),int(p+16),int(p+20),int(p+24)
		range(first,n,#source)
		range(element,indices,count[12])
		local face = {type=kind,shader=shader+1,lightmap=light >= 0 and light+1 or nil,vertices={}}
		if kind == 2 then
			local width,height = int(p+140),int(p+144)
			check(width >= 3 and width%2 == 1 and height >= 3 and height%2 == 1 and width*height == n,"invalid patch grid")
			budget = budget-(width-1)*(height-1)/4*subdivisions^2*6
			check(budget >= 0,"tessellation budget exceeded")
			tessellate(face,source,first,width,height)
		elseif kind == 1 or kind == 3 then
			budget = budget-indices
			check(budget >= 0 and indices%3 == 0,"invalid or oversized triangle list")
			for ref = element,element+indices-1 do
				local relative = int(at(12,ref))
				range(relative,1,n)
				table.insert(face.vertices,source[first+relative+1])
			end
		else
			check(kind == 4,"unsupported face type")
		end
		table.insert(map.faces,face)
	end
end

local function entityIterator(r)
	local text = r.bytes(1)
	local terminator = text:find("\0", 1, true)
	if terminator then
		check(not text:find("[^%z]", terminator), "data after entity terminator")
		text = text:sub(1, terminator-1)
	end
	local cursor,entities = 1,0
	local function token()
		local _,last = text:find("^%s*",cursor)
		cursor = last+1
		if cursor > #text then return end
		local c = text:sub(cursor,cursor)
		cursor = cursor+1
		if c == "{" or c == "}" then return c end
		check(c == '"',"invalid entity token")
		local close = text:find('"',cursor,true)
		check(close and close-cursor <= 2048,"invalid entity string")
		local value = text:sub(cursor,close-1)
		cursor = close+1
		return value,true
	end
	return function()
		local start,quoted = token()
		if not start then return end
		entities = entities+1
		check(start == "{" and not quoted and entities <= 2048,"invalid entity list")
		local entity = {}
		while true do
			local key,isKey = token()
			if key == "}" and not isKey then break end
			check(isKey and #key <= 64,"invalid entity key")
			local value,isValue = token()
			check(isValue,"invalid entity value")
			entity[key] = value
		end
		return entity
	end
end

local function readEntities(map,r,models)
	local targets,pads,gridSize = {},{},nil
	local function position(value)
		local x,y,z = (value or ""):match("^%s*(%S+)%s+(%S+)%s+(%S+)%s*$")
		x,y,z = tonumber(x),tonumber(y),tonumber(z)
		check(x and y and z,"invalid entity origin")
		local pos = Vector(x,y,z)
		check(inside(pos,map.mins,map.maxs,0),"entity outside arena")
		return pos
	end
	for entity in entityIterator(r) do
		if entity.classname == "worldspawn" then
			gridSize = entity.gridsize
		elseif entity.classname == "info_player_deathmatch" or entity.classname == "info_player_start" then
			local yaw = tonumber(entity.angle or "0")
			check(yaw and math.abs(yaw) <= 36000 and #map.spawns < 256,"invalid spawn")
			table.insert(map.spawns,{pos=position(entity.origin)+map.offset,ang=Angle(0,yaw,0)})
		elseif entity.classname == "target_position" or entity.classname == "info_notnull" then
			if entity.targetname then targets[entity.targetname] = position(entity.origin) end
		elseif entity.classname == "trigger_push" then
			check(#pads < 64,"too many jump pads")
			table.insert(pads,entity)
		elseif entity.model and entity.model:sub(1,1) == "*" then
			check(false,"unsupported brush entity: " .. tostring(entity.classname))
		end
	end
	for _,pad in ipairs(pads) do
		local id = tonumber((pad.model or ""):match("^%*(%d+)$"))
		local model = id and models[id+1]
		local target = targets[pad.target]
		check(id and id > 0 and model and not model.trigger and model.brushes > 0 and model.brushes <= 16 and target and target.z > model.maxs.z,"invalid jump pad or target")
		local trigger = {mins=model.mins,maxs=model.maxs,target=target,brushes={}}
		model.trigger = trigger
		table.insert(map.triggers,trigger)
	end
	return gridSize
end

-- Qfusion r_q3bsp.c:Mod_Finish operates on padded bounds; our model bounds are raw.
local function gridAxis(low, high, step)
	local first = math.ceil(low / step)
	return first * step, math.max(0, math.floor(high / step) - first) + 1
end

local function readLightGrid(map, r, gridSize)
	if r.count[16] == 0 or r.count[18] == 0 then return false end
	local sx, sy, sz = (gridSize or ""):match("^%s*(%d+)%s+(%d+)%s+(%d+)%s*$")
	sx, sy, sz = tonumber(sx), tonumber(sy), tonumber(sz)
	if not sx or math.min(sx, sy, sz) < 1 or math.max(sx, sy, sz) > 9999 then sx, sy, sz = 64, 64, 128 end
	local ox, nx = gridAxis(map.mins.x, map.maxs.x, sx)
	local oy, ny = gridAxis(map.mins.y, map.maxs.y, sy)
	local oz, nz = gridAxis(map.mins.z, map.maxs.z, sz)
	if nx * ny * nz ~= r.count[18] then return false end
	local cells = r.bytes(18)
	for p = 1, #cells, 2 do
		local lo, hi = cells:byte(p, p + 1)
		if lo + 256 * hi >= r.count[16] then return false end
	end
	return {cells = cells, records = r.bytes(16), origin = Vector(ox, oy, oz), step = Vector(sx, sy, sz), nx = nx, ny = ny, nz = nz}
end

local function recoverLightGrid(map)
	local r = readLumps(map.data)
	for entity in entityIterator(r) do
		if entity.classname == "worldspawn" then return readLightGrid(map, r, entity.gridsize) end
	end
	return readLightGrid(map, r)
end

-- R_LatLongToNorm4 uses the byte sine table and a wrapped quarter-turn for cosine.
local sine = {}
for angle = 0, 255 do sine[angle] = math.sin(angle * 2 * math.pi / 255) end

local function cellAxis(pos, offset, origin, step, count)
	local coord = math.max(0, math.min(count - 1, (pos - offset - origin) / step))
	local low = math.floor(coord)
	return low, coord - low
end

function pk3.SampleModelLight(map, worldPos)
	if not map or not worldPos or not map.offset then return end
	local grid = map.lightGrid
	if grid == nil then
		-- A live pre-lightgrid cache retains the BSP bytes. Never retry a failed upgrade per draw.
		local ok, recovered = pcall(recoverLightGrid, map)
		grid = ok and recovered or false
		map.lightGrid = grid
	end
	if not grid then return end
	local x, fx = cellAxis(worldPos.x, map.offset.x, grid.origin.x, grid.step.x, grid.nx)
	local y, fy = cellAxis(worldPos.y, map.offset.y, grid.origin.y, grid.step.y, grid.ny)
	local z, fz = cellAxis(worldPos.z, map.offset.z, grid.origin.z, grid.step.z, grid.nz)
	local ar, ag, ab, dr, dg, db, dx, dy, dz = 0, 0, 0, 0, 0, 0, 0, 0, 0
	local hasStyle = false
	for corner = 0, 7 do
		local ix, iy, iz = corner % 2, math.floor(corner / 2) % 2, math.floor(corner / 4)
		local weight = (ix == 0 and 1 - fx or fx) * (iy == 0 and 1 - fy or fy) * (iz == 0 and 1 - fz or fz)
		if weight > 0 then
			local cell = x + ix + grid.nx * (y + iy + grid.ny * (z + iz))
			local lo, hi = grid.cells:byte(2 * cell + 1, 2 * cell + 2)
			local p = 1 + (lo + 256 * hi) * 30
			local polar, azimuth = grid.records:byte(p + 28, p + 29)
			-- rdgridlight_t: four ambient RGBs, four diffuse RGBs, styles, direction.
			-- Static sampling: active lightstyles at neutral (white) modulation.
			for slot = 0, 3 do
				if grid.records:byte(p + 24 + slot) == 255 then break end
				hasStyle = true
				local rgb = p + slot * 3
				local r, g, b = grid.records:byte(rgb, rgb + 2)
				ar, ag, ab = ar + weight*r, ag + weight*g, ab + weight*b
				r, g, b = grid.records:byte(rgb + 12, rgb + 14)
				dr, dg, db = dr + weight*r, dg + weight*g, db + weight*b
				dx = dx + weight * sine[polar] * sine[(azimuth + 64) % 256]
				dy = dy + weight * sine[polar] * sine[azimuth]
				dz = dz + weight * sine[(polar + 64) % 256]
			end
		end
	end
	if not hasStyle then return end
	local direction = Vector(dx, dy, dz)
	if direction:LengthSqr() < 1e-12 then direction = Vector(0, 0, 1) else direction = direction:GetNormalized() end
	return Vector(math.min(ar, 255)/255, math.min(ag, 255)/255, math.min(ab, 255)/255),
		Vector(math.min(dr, 255)/255, math.min(dg, 255)/255, math.min(db, 255)/255), direction
end

-- Intersect plane triples, keeping only corners in every half-space. FBSP brushes have
-- six axial bounding planes (including compiler bevels); require them to guarantee closure.
local function brushHull(map,sides)
	local axial,hull = {},{}
	for _,side in ipairs(sides) do
		local n = side.normal
		if math.abs(n.x) == 1 and n.y == 0 and n.z == 0 then axial[1+n.x] = true end
		if math.abs(n.y) == 1 and n.x == 0 and n.z == 0 then axial[4+n.y] = true end
		if math.abs(n.z) == 1 and n.x == 0 and n.y == 0 then axial[7+n.z] = true end
	end
	check(axial[0] and axial[2] and axial[3] and axial[5] and axial[6] and axial[8],"unbounded brush")
	for i = 1,#sides-2 do
		local a = sides[i]
		for j = i+1,#sides-1 do
			local b = sides[j]
			local ab = a.normal:Cross(b.normal)
			for k = j+1,#sides do
				local c = sides[k]
				local det = ab:Dot(c.normal)
				if math.abs(det) > .00001 then
					local point = (b.normal:Cross(c.normal)*a.dist+c.normal:Cross(a.normal)*b.dist+ab*c.dist)/det
					local keep = true
					for _,side in ipairs(sides) do
						if side.normal:Dot(point) > side.dist+.035 then keep = false break end
					end
					if keep then
						for _,old in ipairs(hull) do
							if point:DistToSqr(old) < .01 then keep = false break end
						end
					end
					if keep then
						check(inside(point,map.mins,map.maxs,.125) and #hull < 64,"invalid brush corner")
						table.insert(hull,point)
					end
				end
			end
		end
	end
	check(#hull >= 4,"empty brush")
	return hull
end

-- The host map's PointContents does not include the imported arena.
function pk3.WaterStepHeight(map, pos)
	if not map.waterBrushes then
		local r = readLumps(map.data)
		local model = r.at(8, 0)
		local brushes = {}
		local first = r.int(model + 32)
		for index = first, first + r.int(model + 36) - 1 do
			local brush = r.at(9, index)
			local shader = map.shaders[r.int(brush + 8) + 1]
			if contains(shader.contents, 32) then
				local sides, count = {}, r.int(brush + 4)
				local start = r.int(brush)
				if count >= 4 and count <= 64 and #brushes < 512 then
					for side = start, start + count - 1 do
						local plane = map.planes[r.int(r.at(10, side)) + 1]
						if not plane then break end
						table.insert(sides, plane)
					end
					if #sides == count then table.insert(brushes, sides) end
				end
			end
		end
		map.waterBrushes = brushes
	end

	local point = pos - map.offset
	local highest
	for _, sides in ipairs(map.waterBrushes) do
		local top = math.huge
		for _, side in ipairs(sides) do
			local distance = side.dist - side.normal:Dot(point)
			if distance < -.1 then top = nil break end
			if side.normal.z > .001 then top = math.min(top, distance / side.normal.z) end
		end
		if top and top <= 64 then highest = math.max(highest or 0, top) end
	end
	if highest then return pos.z + highest end
end

local function readCollision(map,r,models)
	local at,int = r.at,r.int
	local buckets = {}
	local function chunk(center,kind)
		local x,y,z = math.floor(center.x/1024),math.floor(center.y/1024),math.floor(center.z/1024)
		local key = kind .. ":" .. x .. ":" .. y .. ":" .. z
		local group = buckets[key]
		if not group or #group.geometry >= (kind == "mesh" and 1500 or 48) then
			check(#map.chunks < 256,"too many physics chunks")
			group = {kind=kind,origin=Vector(x*1024+512,y*1024+512,z*1024+512),geometry={}}
			buckets[key] = group
			table.insert(map.chunks,group)
		end
		return group
	end
	local budget = 16000000
	for index,model in ipairs(models) do
		check(index == 1 or model.trigger,"unsupported inline model")
		for brush = model.firstBrush,model.firstBrush+model.brushes-1 do
			local p = at(9,brush)
			local first,n,shader = int(p),int(p+4),int(p+8)
			range(first,n,r.count[10])
			range(shader,1,#map.shaders)
			local contents = map.shaders[shader+1].contents
			if model.trigger or contains(contents,65537) then
				check(n >= 6 and n <= 32,"unsupported brush complexity")
				budget = budget-n*(n-1)*(n-2)*n/6
				check(budget >= 0,"brush reconstruction budget exceeded")
				local sides = {}
				for side = first,first+n-1 do
					local plane = int(at(10,side))
					range(plane,1,#map.planes)
					table.insert(sides,map.planes[plane+1])
				end
				local hull = brushHull(map,sides)
				if model.trigger then
					for _,point in ipairs(hull) do check(inside(point,model.mins,model.maxs,.125),"bad trigger bounds") end
					table.insert(model.trigger.brushes,sides)
				else
					local center = Vector()
					for _,point in ipairs(hull) do center = center+point end
					local group = chunk(center/#hull,contains(contents,1) and "solid" or "clip")
					for i,point in ipairs(hull) do hull[i] = point-group.origin end
					table.insert(group.geometry,hull)
				end
			end
		end
	end
	for index = models[1].firstFace+1,models[1].firstFace+models[1].faces do
		local face = map.faces[index]
		local shader = map.shaders[face.shader]
		if (face.type == 2 or face.type == 3) and contains(shader.contents,1) and not contains(shader.flags,16384) then
			for first = 1,#face.vertices,3 do
				local a,b,c = face.vertices[first].pos,face.vertices[first+1].pos,face.vertices[first+2].pos
				if (b-a):Cross(c-a):LengthSqr() > .000001 then
					local group = chunk((a+b+c)/3,"mesh")
					for j = first,first+2 do table.insert(group.geometry,{pos=face.vertices[j].pos-group.origin}) end
				end
			end
		end
	end
	check(#map.chunks > 0,"no solid arena geometry")
	-- The entity's placeholder model has unrelated bounds. Give Source broad-phase
	-- collision the bounds of the actual custom geometry in both realms.
	for _, group in ipairs(map.chunks) do
		local mins = Vector(math.huge, math.huge, math.huge)
		local maxs = Vector(-math.huge, -math.huge, -math.huge)
		local function includePoint(p)
			mins.x, mins.y, mins.z = math.min(mins.x,p.x), math.min(mins.y,p.y), math.min(mins.z,p.z)
			maxs.x, maxs.y, maxs.z = math.max(maxs.x,p.x), math.max(maxs.y,p.y), math.max(maxs.z,p.z)
		end
		for _, entry in ipairs(group.geometry) do
			if group.kind == "mesh" then includePoint(entry.pos) else
				for _, point in ipairs(entry) do includePoint(point) end
			end
		end
		group.mins, group.maxs = mins, maxs
	end
end

local function upperArenaOffset(map)
	local center = (map.mins + map.maxs) * .5
	return Vector(-center.x, -center.y, 11000 - map.maxs.z)
end

function pk3.PlaceMap(map, offset)
	local shift = offset - map.offset
	if shift:LengthSqr() == 0 then return map end

	-- Keep the cached archive and prepared renderer at their original placement.
	local placed = setmetatable({offset = offset, spawns = {}}, {__index = map})
	for index, spawn in ipairs(map.spawns) do
		placed.spawns[index] = {pos = spawn.pos + shift, ang = spawn.ang}
	end
	return placed
end

local function parse(data)
	local r = readLumps(data)
	check(r.count[8] > 0,"missing world model")
	local models = {}
	local map = {faces={},shaders={},leaves={},nodes={},planes={},spawns={},triggers={},chunks={}}
	local brushEnd,faceEnd = 0,0
	for index = 0,r.count[8]-1 do
		local p = r.at(8,index)
		local model = {mins=r.vec(p),maxs=r.vec(p+12),firstFace=r.int(p+24),faces=r.int(p+28),firstBrush=r.int(p+32),brushes=r.int(p+36)}
		range(model.firstFace,model.faces,r.count[14])
		range(model.firstBrush,model.brushes,r.count[9])
		check(model.firstBrush == brushEnd and model.firstFace == faceEnd and inside(model.mins,model.mins,model.maxs,0),"invalid model ranges")
		brushEnd,faceEnd = brushEnd+model.brushes,faceEnd+model.faces
		if index == 0 then
			map.mins,map.maxs = model.mins,model.maxs
			local size = map.maxs-map.mins
			check(size.x > 0 and size.y > 0 and size.z > 0 and size.x <= 16000 and size.y <= 16000 and size.z <= 4096 and map.mins:LengthSqr() < 65536^2,"arena outside supported size")
			if game.GetMap():match("^rp_rockford_nx") and size.x <= 15808 and size.y <= 15808 then
				-- mg_room1 in instances/minigame_rooms.vmf (15872 by 15872 by 4288).
				local center = (map.mins + map.maxs) * .5
				map.offset = Vector(-8192, 8192, -14112) - center
				map.upperOffset = upperArenaOffset(map)
			else
				map.offset = upperArenaOffset(map)
			end
		else
			check(inside(model.mins,map.mins,map.maxs,0) and inside(model.maxs,map.mins,map.maxs,0),"inline model outside arena")
		end
		table.insert(models,model)
	end
	check(brushEnd == r.count[9] and faceEnd == r.count[14],"unowned geometry")
	readTree(map,r)
	readFaces(map,r,data)
	local gridSize = readEntities(map,r,models)
	map.lightGrid = readLightGrid(map, r, gridSize)
	readCollision(map,r,models)
	map.metadata = {version=1,faces=#map.faces,brushes=brushEnd,spawns=#map.spawns,triggers=#map.triggers,chunks=#map.chunks}
	return map
end

function pk3.Parse(data)
	local ok,map = pcall(parse,data)
	if not ok then return nil,map end
	return map
end

