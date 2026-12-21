-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/rp_planter_3x1/cl_bushes.lua
-- Planter crops drawn by a custom shader instead of clientside models.
-- One draw call per row of three slots; bone growth, age tint and lighting are computed on the GPU.
-- Per-draw data (planter position, rotation, three ages, three fruit counts) travels in the model matrix, see src/nxpl_vs.hlsli.
-- A row is drawn right after the planter's own DrawModel, so the shader registers still hold the planter's
-- ambient cube and lights from the engine. Flashlights get one additive pass per light (nxpl_<crop>_light).
-- Shaders ship in shaders/fxc; without them, or with nx_planter_shader 0, every crop falls back to models.

if RPPlanterBushes then RPPlanterBushes.Unload() end
local Bushes = {}
RPPlanterBushes = Bushes

-- scale: baked into src/nxpl_<crop>_bones.hlsli, same as the model scale in cl_init.
-- thinLeaves, thinRipe: vertex share kept at the far level for foliage and for the parts only a ripe plant has
-- (flowers, fruit); nil keeps them whole. ripeBurst: leaves fly up when the plant matures.
-- cull: 1 when the model's material culls back faces. The orange leaves are two layers a hair apart, top and
-- bottom; drawn two-sided, the shaded bottom shows through the top.
local CROPS = {
	weed = {
		model = "models/grinchfox/rp/weed.mdl", scale = 0.85,
		vs = "nxpl_weed_v4_vs30", ps = "nxpl_weed_v2_ps30", psLight = "nxpl_weed_light_v6_ps30",
		base = "models/grinchfox/rp/weed", detail = "models/grinchfox/rp/weed_detail", detailLinear = 1,
		cull = 0, thinLeaves = 0.5, thinRipe = 0.35, ripeBurst = true,
	},
	orange = {
		model = "models/grinchfox/rp/orangetree.mdl", scale = 0.52,
		vs = "nxpl_orange_v1_vs30", ps = "nxpl_orange_v1_ps30", psLight = "nxpl_orange_light_v1_ps30",
		base = "models/grinchfox/rp/orangetree", detail = "models/grinchfox/rp/orangetree_detail", detailLinear = 0,
		cull = 1, thinLeaves = 0.5,
	},
}
local SOIL_DROP = 2   -- plants sit 2 units below the slot, same as in cl_init
local HOOK = "rp_planter_bushes"
local sin, cos, min, max, sqrt = math.sin, math.cos, math.min, math.max, math.sqrt

local cv = CreateClientConVar("nx_planter_shader", "1", true, false, "Draw planter crops with the plant shader instead of models")

local MATERIAL_REV = 2 -- materials are cached by name: bump when their parameters change
local shadersPresent = true
for name, crop in pairs(CROPS) do
	crop.name = name
	for _, shader in ipairs({ crop.vs, crop.ps, crop.psLight }) do
		shadersPresent = shadersPresent and file.Exists("shaders/fxc/" .. shader .. ".vcs", "GAME")
	end
	local params = {
		["$vertexshader"] = crop.vs, ["$pixshader"] = crop.ps,
		["$basetexture"] = crop.base, ["$texture1"] = crop.detail, ["$linearread_texture1"] = crop.detailLinear,
		["$vertextransform"] = 1, ["$depthtest"] = 1, ["$writedepth"] = 0, ["$cull"] = crop.cull,
		["$tcsize0"] = 2, ["$tcsize1"] = 2, ["$tcsize2"] = 2, ["$tcsize3"] = 2, ["$tcsize4"] = 2, ["$tcsize5"] = 2, ["$tcsize6"] = 2,
	}
	crop.mat = CreateMaterial(crop.ps .. "_m" .. MATERIAL_REV, "screenspace_general", params)
	params["$pixshader"], params["$texture2"] = crop.psLight, "effects/flashlight001"
	crop.matLight = CreateMaterial(crop.psLight .. "_m" .. MATERIAL_REV, "screenspace_general", params)
end

-- Geometry ---------------------------------------------------------------------------------------------------------

-- Foliage thinning for the far level: split a mesh into islands (a leaf, a bud), keep the ones with the most
-- area per vertex and stretch them around their centres so the total area stays. keep is the vertex share.
local function thin(list, keep)
	local nTri = #list / 3
	local parent, byPos = {}, {}
	local function find(a)
		while parent[a] ~= a do
			parent[a] = parent[parent[a]]
			a = parent[a]
		end
		return a
	end
	for t = 1, nTri do
		parent[t] = t
		for i = t * 3 - 2, t * 3 do
			local v = list[i]
			local key = math.Round(v[1] * 50) .. " " .. math.Round(v[2] * 50) .. " " .. math.Round(v[3] * 50)
			local other = byPos[key]
			if other then parent[find(t)] = find(other) else byPos[key] = t end
		end
	end

	local islands, order, total = {}, {}, 0
	for t = 1, nTri do
		local a, b, c = list[t * 3 - 2], list[t * 3 - 1], list[t * 3]
		local area = Vector(b[1] - a[1], b[2] - a[2], b[3] - a[3]):Cross(Vector(c[1] - a[1], c[2] - a[2], c[3] - a[3])):Length() / 2
		local root = find(t)
		local island = islands[root]
		if not island then
			island = { tris = {}, area = 0 }
			islands[root] = island
			order[#order + 1] = island
		end
		island.tris[#island.tris + 1], island.area = t, island.area + area
		total = total + area
	end
	table.sort(order, function(x, y) return x.area / #x.tris > y.area / #y.tris end)

	local kept, keptArea, used = {}, 0, 0
	for _, island in ipairs(order) do
		if used > 0 and used + #island.tris > nTri * keep then break end
		kept[#kept + 1], keptArea, used = island, keptArea + island.area, used + #island.tris
	end

	local stretch = min(sqrt(total / keptArea), 1.6)
	local out = {}
	for _, island in ipairs(kept) do
		local cx, cy, cz, n = 0, 0, 0, #island.tris * 3
		for _, t in ipairs(island.tris) do
			for i = t * 3 - 2, t * 3 do
				local v = list[i]
				cx, cy, cz = cx + v[1], cy + v[2], cz + v[3]
			end
		end
		cx, cy, cz = cx / n, cy / n, cz / n
		for _, t in ipairs(island.tris) do
			for i = t * 3 - 2, t * 3 do
				local v = table.Copy(list[i])
				v[1], v[2], v[3] = cx + (v[1] - cx) * stretch, cy + (v[2] - cy) * stretch, cz + (v[3] - cz) * stretch
				out[#out + 1] = v
			end
		end
	end
	return out
end

-- Plant vertices in model space, bind pose:
-- { x, y, z, u, v, boneA + 16 * boneB, boneC, weightA, weightB, ripeOnly, nx, ny, nz }.
-- Levels 0 and 1 are the model's own LODs, level 2 is level 1 with thinned foliage.
local MODEL_LODS = 1
local geoRetry = 0
local function loadGeometry(crop)
	if crop.geo then return true end
	if not shadersPresent or geoRetry > RealTime() then return false end
	geoRetry = RealTime() + 1

	local base, full, binds = {}, {}, nil
	for lod = 0, MODEL_LODS do
		base[lod] = util.GetModelMeshes(crop.model, lod, 0)
		full[lod], binds = util.GetModelMeshes(crop.model, lod, 1) -- bodygroup mask 1 adds the flowers or the fruit
		if not base[lod] or not full[lod] then return false end
	end

	-- util.GetModelMeshes returns vertices in the root bone's bind space; bring them into model space
	local probe = ClientsideModel(crop.model)
	if not IsValid(probe) then return false end
	probe:SetNoDraw(true)
	probe:SetupBones()
	local boneMatrix = probe:GetBoneMatrix(0)
	local toModel = boneMatrix and probe:GetWorldTransformMatrix():GetInverse() * boneMatrix * binds[0].matrix
	local _, maxs = probe:GetModelBounds()
	probe:Remove()
	if not toModel or toModel:GetTranslation():Length() > 0.01 or math.abs(toModel:GetForward():Length() - 1) > 0.001 then return false end

	local levels = {}
	for lod = 0, MODEL_LODS + 1 do
		local source = min(lod, MODEL_LODS)
		local list = {}
		for index, part in ipairs(full[source]) do
			local ripeOnly = index > #base[source]
			local verts = {}
			for _, v in ipairs(part.triangles) do
				local p, n, w = toModel * v.pos, toModel * v.normal, v.weights or {}
				local boneA = w[1] and w[1].bone or 0
				verts[#verts + 1] = {
					p.x, p.y, p.z, v.u or 0, v.v or 0,
					boneA + 16 * (w[2] and w[2].bone or boneA), w[3] and w[3].bone or boneA, w[2] and w[1].weight or 1, w[2] and w[2].weight or 0,
					ripeOnly and 1 or 0, n.x, n.y, n.z,
				}
			end
			-- the first mesh is the stem, it stays whole
			local keep = ripeOnly and crop.thinRipe or crop.thinLeaves
			if lod > MODEL_LODS and index > 1 and keep then verts = thin(verts, keep) end
			for _, v in ipairs(verts) do list[#list + 1] = v end
		end
		levels[lod] = list
	end
	crop.geo, crop.height = levels, maxs.z * crop.scale
	return true
end

-- Row meshes per planter model and crop: rows[lod][row], three slots per row, slot offsets baked into the vertices.
-- All planters of one model share them.
local rowMeshes, allMeshes = {}, {}
local function rowsFor(ent, crop)
	local key = ent:GetModel() .. crop.name
	local rows = rowMeshes[key]
	if rows ~= nil then return rows end

	local slots = {}
	for i = 1, ent.SlotCount do
		local pos = ent:GetSlotPos(i)
		if pos == vector_origin then return end -- attachments are not set up yet
		slots[i] = pos
	end

	rows = {}
	local Position, TexCoord, Advance = mesh.Position, mesh.TexCoord, mesh.AdvanceVertex
	for lod = 0, MODEL_LODS + 1 do
		local verts = crop.geo[lod]
		rows[lod] = {}
		for row = 1, math.floor(ent.SlotCount / 3) do
			local im = Mesh(crop.mat)
			allMeshes[#allMeshes + 1] = im
			mesh.Begin(im, MATERIAL_TRIANGLES, #verts)
			local ok, err = pcall(function()
				for k = 0, 2 do
					local slot = slots[(row - 1) * 3 + k + 1]
					local sx, sy, sz = slot.x, slot.y, slot.z - SOIL_DROP
					for i = 1, #verts do
						local v = verts[i]
						Position(v[1], v[2], v[3])
						TexCoord(0, v[4], v[5])
						TexCoord(1, v[6], v[7])
						TexCoord(2, v[8], v[9])
						TexCoord(3, sx, sy)
						TexCoord(4, sz, k + 4 * v[10])
						TexCoord(5, v[11], v[12])
						TexCoord(6, v[13], 0)
						Advance()
					end
				end
			end)
			mesh.End()
			if not ok then
				ErrorNoHalt("rp_planter bushes: " .. tostring(err) .. "\n")
				rowMeshes[key] = false
				return false
			end
			rows[lod][row] = im
		end
	end
	rowMeshes[key] = rows
	return rows
end

-- Planter state ----------------------------------------------------------------------------------------------------

local states = setmetatable({}, { __mode = "k" })

-- Ten light green leaves over a bush that has just matured, same as the weed UpdateModel does for models.
local matRipe = Material("sprites/weed")
local function ripeBurst(ent, slot)
	local emitter = ParticleEmitter(ent:GetPos())
	if not emitter then return end
	local base = ent:GetSlotPos(slot)
	for _ = 1, 10 do
		local p = emitter:Add(matRipe, ent:LocalToWorld(base + Vector(math.random(10) - 5, math.random(10) - 5, math.random(30) + 20 - SOIL_DROP)))
		if not p then break end
		p:SetStartSize(3)
		p:SetStartAlpha(255)
		p:SetLifeTime(0)
		p:SetGravity(Vector(0, 0, math.random(5) + 5))
		p:SetDieTime(math.random() * 3 + 2)
	end
	emitter:Finish()
end

-- True when this crop is drawn by the shader; the planter then keeps no model for it.
function Bushes.Handles(name)
	local crop = CROPS[name]
	return crop ~= nil and cv:GetBool() and loadGeometry(crop)
end

-- Height of a grown plant above its slot, for the tooltip.
function Bushes.Height(name)
	return CROPS[name].height
end

-- Called from the planter's Think: picks up planted, grown and harvested slots.
function Bushes.Sync(ent)
	local st = states[ent]
	local now = CurTime()
	for i = 1, ent.SlotCount do
		local name = ent:GetCrop(i)
		local crop = Bushes.Handles(name) and CROPS[name] or nil
		if not st then
			if not crop then continue end
			st = { rows = math.floor(ent.SlotCount / 3), parts = {}, crop = {}, age = {}, ageFrom = {}, ageTo = {}, fruit = {}, fruitFrom = {}, fruitTo = {}, t0 = {} }
			for slot = 1, ent.SlotCount do
				st.age[slot], st.ageFrom[slot], st.ageTo[slot], st.fruit[slot], st.fruitFrom[slot], st.fruitTo[slot], st.t0[slot] = -1, -1, -1, 0, 0, 0, 0
			end
			states[ent] = st
		end
		local age, fruit = crop and ent:GetSlotAge(i) or -1, crop and ent:GetSlotFruit(i) or 0
		local old = st.ageTo[i]
		if age ~= old or fruit ~= st.fruitTo[i] or crop ~= st.crop[i] then
			-- planting and harvesting show at once, growth eases over a second like the models do
			if old < 0 or age < 0 or crop ~= st.crop[i] then
				st.age[i], st.fruit[i] = age, fruit
			elseif crop.ripeBurst and age >= 1 and old < 1 then
				ripeBurst(ent, i)
			end
			if crop and not st.parts[crop] then
				local part = { crop = crop, matrix = {}, live = {} }
				for row = 1, st.rows do part.matrix[row] = Matrix() end
				st.parts[crop] = part
			end
			st.crop[i] = crop
			st.ageFrom[i], st.ageTo[i], st.fruitFrom[i], st.fruitTo[i], st.t0[i] = st.age[i], age, st.fruit[i], fruit, now
			st.anim, st.dirty = true, true
		end
	end
end

-- The planter went dormant or was removed: the next Sync starts from scratch, without easing or leaves.
function Bushes.Clear(ent)
	states[ent] = nil
end

local function update(st, ent, now)
	if st.anim then
		local busy = false
		for i = 1, ent.SlotCount do
			local f = min(1, now - st.t0[i])
			st.age[i] = st.ageFrom[i] + (st.ageTo[i] - st.ageFrom[i]) * f
			st.fruit[i] = st.fruitFrom[i] + (st.fruitTo[i] - st.fruitFrom[i]) * f
			busy = busy or f < 1
		end
		st.anim, st.dirty = busy, true
	end

	local p, a = ent:GetPos(), ent:GetAngles()
	if p.x ~= st.px or p.y ~= st.py or p.z ~= st.pz or a.p ~= st.ap or a.y ~= st.ay or a.r ~= st.ar then
		st.px, st.py, st.pz, st.ap, st.ay, st.ar = p.x, p.y, p.z, a.p, a.y, a.r
		local hp, hy, hr = a.p * math.pi / 360, a.y * math.pi / 360, a.r * math.pi / 360
		local sp, cp, sy, cy, sr, cr = sin(hp), cos(hp), sin(hy), cos(hy), sin(hr), cos(hr)
		-- the shader restores w, so it must not be negative
		local sign = cr * cp * cy + sr * sp * sy < 0 and -1 or 1
		st.qx, st.qy, st.qz = sign * (sr * cp * cy - cr * sp * sy), sign * (cr * sp * cy + sr * cp * sy), sign * (cr * cp * sy - sr * sp * cy)
		st.dirty = true
	end

	if st.dirty then
		st.dirty = false
		local slotCrop, age, fruit = st.crop, st.age, st.fruit
		st.any = false
		for crop, part in pairs(st.parts) do
			part.any = false
			for row = 1, st.rows do
				local i = row * 3 - 2
				local a0 = slotCrop[i] == crop and age[i] or -1
				local a1 = slotCrop[i + 1] == crop and age[i + 1] or -1
				local a2 = slotCrop[i + 2] == crop and age[i + 2] or -1
				part.live[row] = a0 >= 0 or a1 >= 0 or a2 >= 0
				part.any = part.any or part.live[row]
				-- not a transform: twelve floats for the vertex shader (position, quaternion, three ages, three fruit counts)
				part.matrix[row]:SetUnpacked(st.px, st.py, st.pz, st.qx, st.qy, st.qz, a0, a1, a2, fruit[i], fruit[i + 1], fruit[i + 2], 0, 0, 0, 1)
			end
			st.any = st.any or part.any
		end
	end
end

-- Drawing ----------------------------------------------------------------------------------------------------------

-- The depth pass redraws the scene with an override material, a custom shader has no place there.
-- drawn lists the planters drawn in the current view, for the flashlight pass.
local depthPass, drawn, nDrawn = false, {}, 0
-- Level 1 starts where the model's own LOD does: switch point 50 in its .vtx, which is 2 screen pixels per unit.
-- Level 2 starts at twice that distance.
local LOD_PIXELS = 2
local eye, lodDistSqr = Vector(), 0
hook.Add("PreDrawOpaqueRenderables", HOOK, function(depth)
	depthPass, nDrawn = depth, 0
	local view = render.GetViewSetup()
	local dist = view.width / (2 * LOD_PIXELS * math.tan(math.rad(view.fov) / 2))
	eye, lodDistSqr = view.origin, dist * dist
end)

-- Called from the planter's Draw, right after its DrawModel.
function Bushes.Draw(ent)
	local st = states[ent]
	if not st or depthPass then return end
	update(st, ent, CurTime())
	if not st.any then return end

	local distSqr = ent:GetPos():DistToSqr(eye)
	local lod = distSqr > lodDistSqr * 4 and 2 or distSqr > lodDistSqr and 1 or 0
	render.OverrideDepthEnable(true, true)
	for crop, part in pairs(st.parts) do
		local rows = part.any and rowsFor(ent, crop)
		part.mesh = rows and rows[lod]
		if rows then
			render.SetMaterial(crop.mat)
			for row = 1, st.rows do
				if part.live[row] then
					cam.PushModelMatrix(part.matrix[row])
					part.mesh[row]:Draw()
					cam.PopModelMatrix()
				end
			end
		end
	end
	render.OverrideDepthEnable(false, false)

	nDrawn = nDrawn + 1
	drawn[nDrawn] = st
end

-- Projected lights: player flashlights, env_projectedtexture and Lua ProjectedTexture objects.
-- The latter cannot be enumerated, so they are remembered on Update.
local PT = FindMetaTable("ProjectedTexture")
local ptUpdate = PT.Update
local projected = setmetatable({}, { __mode = "k" })
local function ptHook(self, ...)
	projected[self] = true
	return ptUpdate(self, ...)
end
PT.Update = ptHook

local MAX_LIGHTS, REACH = 4, 110 -- REACH: radius of a planter with grown plants
local flFov, flFar, flLinear, flConst = GetConVar("r_flashlightfov"), GetConVar("r_flashlightfar"), GetConVar("r_flashlightlinear"), GetConVar("r_flashlightconstant")
local lights, lightsFrame = {}, -1
local function addLight(pos, ang, fov, far, linear, constant, r, g, b)
	lights[#lights + 1] = {
		pos = pos, dir = ang:Forward(), up = ang:Up(), tan = math.tan(math.rad(math.Clamp(fov, 1, 170)) / 2),
		far = far, linear = linear, constant = constant, r = r, g = g, b = b,
	}
end

local function gatherLights()
	lights = {}
	local lp = LocalPlayer()
	for _, ply in ipairs(player.GetAll()) do
		if ply:FlashlightIsOn() and not ply:IsDormant() then
			local first = ply == lp and not ply:ShouldDrawLocalPlayer()
			addLight(first and EyePos() or ply:EyePos(), first and EyeAngles() or ply:EyeAngles(), flFov:GetFloat(), flFar:GetFloat(), flLinear:GetFloat(), flConst:GetFloat(), 1, 1, 1)
		end
	end
	for _, ent in ipairs(ents.FindByClass("env_projectedtexture")) do
		if not ent:IsDormant() then
			addLight(ent:GetPos(), ent:GetAngles(), tonumber(ent:GetInternalVariable("m_flLightFOV")) or 90, tonumber(ent:GetInternalVariable("m_flFarZ")) or 750, 100, 0, 1, 1, 1)
		end
	end
	for pt in pairs(projected) do
		if pt:IsValid() then
			local c, brightness = pt:GetColor(), pt:GetBrightness()
			addLight(pt:GetPos(), pt:GetAngles(), max(pt:GetHorizontalFOV(), pt:GetVerticalFOV()), pt:GetFarZ(), pt:GetLinearAttenuation(), pt:GetConstantAttenuation(),
				(c.r / 255) ^ 2.2 * brightness, (c.g / 255) ^ 2.2 * brightness, (c.b / 255) ^ 2.2 * brightness)
		else
			projected[pt] = nil
		end
	end
end

hook.Add("PostDrawOpaqueRenderables", HOOK, function(depth, sky, sky3d)
	-- the 3D skybox pass has both flags set; with r_3dsky 0 the world pass itself comes with sky = true
	if depth or (sky and sky3d) or nDrawn == 0 then return end
	if lightsFrame ~= FrameNumber() then
		lightsFrame = FrameNumber()
		gatherLights()
	end
	if #lights == 0 then return end
	if #lights > MAX_LIGHTS then
		for _, l in ipairs(lights) do l.distSqr = l.pos:DistToSqr(eye) end
		table.sort(lights, function(a, b) return a.distSqr < b.distSqr end)
	end

	render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD)
	for index = 1, min(#lights, MAX_LIGHTS) do
		local l = lights[index]
		local lx, ly, lz, dx, dy, dz = l.pos.x, l.pos.y, l.pos.z, l.dir.x, l.dir.y, l.dir.z
		-- a planter is lit when its sphere crosses the light cone (taken along the diagonal of the spot)
		local coneCos = 1 / sqrt(1 + 2 * l.tan * l.tan)
		local coneSin = sqrt(1 - coneCos * coneCos)
		local set = false
		for i = 1, nDrawn do
			local st = drawn[i]
			local x, y, z = st.px - lx, st.py - ly, st.pz - lz
			local along = x * dx + y * dy + z * dz
			if along > -REACH and along < l.far + REACH then
				local off = sqrt(max(x * x + y * y + z * z - along * along, 0))
				if off * coneCos - along * coneSin < REACH then
					if not set then
						set = true
						for _, crop in pairs(CROPS) do
							local m = crop.matLight
							m:SetFloat("$c0_x", lx) m:SetFloat("$c0_y", ly) m:SetFloat("$c0_z", lz) m:SetFloat("$c0_w", l.far)
							m:SetFloat("$c1_x", dx) m:SetFloat("$c1_y", dy) m:SetFloat("$c1_z", dz) m:SetFloat("$c1_w", l.tan)
							m:SetFloat("$c2_x", l.up.x) m:SetFloat("$c2_y", l.up.y) m:SetFloat("$c2_z", l.up.z) m:SetFloat("$c2_w", l.linear)
							m:SetFloat("$c3_x", l.r) m:SetFloat("$c3_y", l.g) m:SetFloat("$c3_z", l.b) m:SetFloat("$c3_w", l.constant)
						end
					end
					for crop, part in pairs(st.parts) do
						if part.any and part.mesh then
							render.SetMaterial(crop.matLight)
							for row = 1, st.rows do
								if part.live[row] then
									cam.PushModelMatrix(part.matrix[row])
									part.mesh[row]:Draw()
									cam.PopModelMatrix()
								end
							end
						end
					end
				end
			end
		end
	end
	render.OverrideBlend(false)
end)

-- Lua refresh of the entity loads this file again: drop the hooks and meshes of the previous copy.
function Bushes.Unload()
	hook.Remove("PreDrawOpaqueRenderables", HOOK)
	hook.Remove("PostDrawOpaqueRenderables", HOOK)
	if PT.Update == ptHook then PT.Update = ptUpdate end
	local dead = allMeshes
	-- a mesh may still sit in the render queue of the current frame
	timer.Simple(1, function()
		for _, im in ipairs(dead) do
			if im:IsValid() then im:Destroy() end
		end
	end)
end

return Bushes

