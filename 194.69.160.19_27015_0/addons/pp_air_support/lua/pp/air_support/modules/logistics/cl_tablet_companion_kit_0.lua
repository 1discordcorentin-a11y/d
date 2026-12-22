-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/logistics/cl_tablet_companion_kit.lua
-- Cosmetic kit geometry; shared between instances. No additional content download.
local shellMaterial = CreateMaterial("pp_tablet_companion_service_shell_v1", "UnlitGeneric", {
	["$basetexture"] = "color/white", ["$vertexcolor"] = "1", ["$nocull"] = "1",
})
local ribbon = CreateMaterial("pp_tablet_companion_service_ribbon_v1", "UnlitGeneric", {
	["$basetexture"] = "sprites/laserbeam", ["$additive"] = "1", ["$translucent"] = "1",
	["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$ignorez"] = "0",
})
local glow = Material("particle/particle_glow_04")
local kit = {}
local meshes = {}
local ZERO, UP = Vector(0, 0, 0), Vector(0, 0, 1)
local GRAPHITE, METAL, WHITE = Color(49, 61, 69), Color(104, 119, 124), Color(214, 223, 215)
local MEDICAL, MAINTENANCE = Color(70, 235, 175), Color(105, 200, 247)
local FILTER, THERMAL, AMBER = Color(170, 199, 80), Color(232, 118, 60), Color(244, 179, 73)
local FX_LIFE = 0.78
local MAX_LINK_SQR = 360 * 360
local medicalEmitter, repairEmitter = Vector(0, 0, -13.1), Vector(3.2, 0, -12.7)

-- Local faceted geometry: one cached mesh/draw call per kit, not models or particles per frame.
local function triangle(out, a, b, c, base)
	local n = (b - a):Cross(c - a):GetNormalized()
	local shade = math.Clamp(.76 + n.z * .13 + n.x * .09 + n.y * .04, .53, 1)
	local color = Color(base.r * shade, base.g * shade, base.b * shade)
	out[#out + 1] = {pos = a, normal = n, u = 0, v = 0, color = color}
	out[#out + 1] = {pos = c, normal = n, u = 1, v = 1, color = color}
	out[#out + 1] = {pos = b, normal = n, u = 1, v = 0, color = color}
end

local function plate(out, x, y, z, w, d, h, cut, color, taper)
	local ex, ey = w * .5, d * .5
	cut = math.min(cut, ex * .85, ey * .85)
	local footprint = {{-ex+cut,-ey},{ex-cut,-ey},{ex,-ey+cut},{ex,ey-cut},
		{ex-cut,ey},{-ex+cut,ey},{-ex,ey-cut},{-ex,-ey+cut}}
	local top, low = {}, {}
	for i, p in ipairs(footprint) do
		top[i] = Vector(x + p[1], y + p[2], z + h * .5)
		low[i] = Vector(x + p[1] * (taper or 1), y + p[2] * (taper or 1), z - h * .5)
	end
	for i = 1, 8 do
		local j = i % 8 + 1
		triangle(out, low[i], low[j], top[j], color)
		triangle(out, low[i], top[j], top[i], color)
	end
	for i = 2, 7 do
		triangle(out, top[1], top[i], top[i + 1], color)
		triangle(out, low[1], low[i + 1], low[i], color)
	end
end

local function collar(out, x, y, z, r, h, color, taper)
	local top, low = {}, {}
	for i = 1, 10 do
		local a = i * math.pi * .2
		local u, v = r * math.cos(a), r * math.sin(a)
		top[i] = Vector(x + u, y + v, z + h * .5)
		low[i] = Vector(x + u * (taper or 1), y + v * (taper or 1), z - h * .5)
	end
	for i = 1, 10 do
		local j = i % 10 + 1
		triangle(out, low[i], low[j], top[j], color)
		triangle(out, low[i], top[j], top[i], color)
		triangle(out, Vector(x,y,z+h*.5), top[i], top[j], color)
		triangle(out, Vector(x,y,z-h*.5), low[j], low[i], color)
	end
end

local builders = {}
function builders.medical(v)
	-- Twin pale cartridge housings around a short downward-facing treatment lens.
	plate(v, 0, 0, -5.2, 12, 12, 4, 2, GRAPHITE, .94)
	for _, side in ipairs({-1, 1}) do
		local y = side * 4.4
		plate(v, 0, y, -8.0, 15, 5.2, 4.4, 1.6, WHITE, .87)
		plate(v, 0, y, -10.35, 10.1, 3.9, 1.2, 1.2, MEDICAL, .84)
		-- A raised mint medical cross, visible on either flank; no billboard or text.
		plate(v, 0, side * 6.98, -7.65, 4.45, .34, 1.13, .11, MEDICAL)
		plate(v, 0, side * 6.99, -7.65, 1.18, .35, 3.35, .11, MEDICAL)
	end
	collar(v, 0, 0, -9.1, 3.2, 4, GRAPHITE, .77)
	collar(v, 0, 0, -11.45, 2.45, 1.45, METAL, .86)
	collar(v, 0, 0, -12.55, 1.68, .85, MEDICAL, .78)
end

function builders.maintenance(v)
	-- A broad service yoke with separate grippers and blue inspection contacts.
	plate(v, -.6, 0, -5.25, 11.6, 11.7, 4.3, 1.9, GRAPHITE, .93)
	plate(v, -3.4, 0, -8.85, 6.1, 12.5, 3.5, 1.4, AMBER, .85)
	for _, side in ipairs({-1, 1}) do
		plate(v, 1.25, side * 4.3, -9.25, 12.4, 2.85, 3.3, .92, METAL, .85)
		plate(v, 4.8, side * 3.8, -11.35, 5.6, 2.15, 2.05, .75, GRAPHITE, .78)
		plate(v, 5.1, side * 3.7, -12.5, 3.7, 1.4, .55, .4, MAINTENANCE)
	end
	collar(v, 1.75, 0, -9.8, 2.25, 2.7, GRAPHITE, .72)
	collar(v, 2.15, 0, -11.2, 1.45, .7, MAINTENANCE)
end

function builders.filter(v)
	-- A triangular bank of replaceable filter cartridges, not a forward-facing barrel.
	plate(v, 0, 0, -5.55, 12.1, 12, 4.6, 2.4, GRAPHITE, .92)
	for _, p in ipairs({{-3.1,-3.3},{-3.1,3.3},{3.55,0}}) do
		collar(v, p[1], p[2], -7.5, 3.2, 2.4, METAL)
		collar(v, p[1], p[2], -9.8, 2.95, 2.5, FILTER, .93)
		collar(v, p[1], p[2], -11.65, 2.8, 1.35, GRAPHITE, .8)
		collar(v, p[1], p[2], -12.4, 1.45, .33, METAL)
	end
end

function builders.thermal(v)
	-- Closed heat-exchanger cassette; copper fins form a fourth distinct silhouette.
	plate(v, 0, 0, -5.1, 13.5, 12, 4.0, 2.1, GRAPHITE, .91)
	plate(v, 0, 0, -8.65, 10.9, 8.6, 4.0, 1.4, THERMAL, .9)
	for i = 1, 5 do
		plate(v, (i - 3) * 2.8, 0, -9.4, 1.35, 11.6, 6.8, .52, METAL, .72)
	end
	plate(v, 0, 0, -12.15, 12.1, 4.4, .9, 1.0, GRAPHITE)
end

function kit.prepare(ent, state)
	if not builders[ent.CompanionKitMode] or state.kitBone ~= nil then return end
	local bone = ent:LookupBone("tag_barrel")
	if not bone then return end -- The model can arrive after the scripted entity.
	state.kitBone = bone
	state.kitOldScale = ent:GetManipulateBoneScale(bone)
	-- Verified from the original VVD: every vertex on the native ventral attachment is
	-- rigidly weighted to this one bone. Shrinking it cannot deform the chassis/rotors.
	ent:ManipulateBoneScale(bone, ZERO)
	ent:InvalidateBoneCache()
end

function kit.release(ent, state)
	if state.kitBone and IsValid(ent) and ent:GetModel() == "models/mw4_combat_drone/drone.mdl" then
		ent:ManipulateBoneScale(state.kitBone, state.kitOldScale)
		ent:InvalidateBoneCache()
	end
end

function kit.draw(ent, state)
	local mode = ent.CompanionKitMode
	local build = builders[mode]
	if not build or not state.kitBone then return end
	local m = meshes[mode]
	if not m then
		local vertices = {}
		build(vertices)
		m = Mesh(shellMaterial)
		m:BuildFromTriangles(vertices)
		meshes[mode] = m
	end
	local now = CurTime()
	if not state.kitLightAt or now < state.kitLightAt or now - state.kitLightAt >= .25 then
		local light = render.ComputeLighting(state.origin, UP)
		state.kitLight = Vector(math.Clamp(.29 + light.x * .94, .29, 1.12),
			math.Clamp(.29 + light.y * .94, .29, 1.12), math.Clamp(.29 + light.z * .94, .29, 1.12))
		state.kitLightAt = now
	end
	local matrix = state.kitMatrix or Matrix()
	state.kitMatrix = matrix
	matrix:SetTranslation(state.origin)
	matrix:SetAngles(state.angles)
	shellMaterial:SetVector("$color", state.kitLight)
	render.SetMaterial(shellMaterial)
	cam.PushModelMatrix(matrix)
	m:Draw()
	cam.PopModelMatrix()
end

local function visibleTarget(target)
	return IsValid(target) and not target:IsDormant() and not target:GetNoDraw()
end

local function drawLink(origin, target, progress, alpha, color, medical)
	if not visibleTarget(target) then return false end
	local point = target:WorldSpaceCenter()
	-- Don't draw across the map on a teleport, a stale packet or PVS transition.
	if point:DistToSqr(origin) > MAX_LINK_SQR then return false end
	local bright = Color(color.r, color.g, color.b, alpha)
	local tail = LerpVector(math.max(0, progress - .18), origin, point)
	local head = LerpVector(progress, origin, point)
	render.SetMaterial(ribbon)
	render.DrawBeam(origin, point, medical and 2.2 or 1.4, 0, 1, Color(color.r, color.g, color.b, alpha * .52))
	render.DrawBeam(tail, head, medical and 3.6 or 2.15, 0, 1, bright)
	render.SetMaterial(glow)
	render.DrawSprite(head, 6.3, 6.3, bright)
	local radius = medical and 8 + 5 * progress or 3 + 6 * math.abs(math.sin(progress * 10))
	render.DrawSprite(point, radius, radius, bright)
	return true
end

function kit.drawCare(ent)
	local mode = ent.CompanionKitMode
	if mode ~= "medical" and mode ~= "maintenance" then return end
	local started = ent:GetCareEffectAt()
	local age = CurTime() - started
	if started <= 0 or age < 0 or age >= FX_LIFE or ent:IsDormant() or ent:GetNoDraw() then return end
	local medical = mode == "medical"
	local origin = ent:CompanionPresentationPoint(medical and medicalEmitter or repairEmitter)
	local progress = age / FX_LIFE
	local alpha = 235 * math.min(1, .34 + progress * 9, (1 - progress) * 3.5)
	local tint = medical and MEDICAL or MAINTENANCE
	local first, second = ent:GetCareTargetA(), ent:GetCareTargetB()
	local shown = drawLink(origin, first, progress, alpha, tint, medical)
	if second ~= first and drawLink(origin, second, progress, alpha, tint, medical) then shown = true end
	if not shown then return end
	render.SetMaterial(glow)
	render.DrawSprite(origin, 7, 7, Color(tint.r, tint.g, tint.b, alpha))
end

hook.Add("ShutDown", "projetpatate/tablet-care/release-service-meshes", function()
	for _, m in pairs(meshes) do m:Destroy() end
end)

return kit

