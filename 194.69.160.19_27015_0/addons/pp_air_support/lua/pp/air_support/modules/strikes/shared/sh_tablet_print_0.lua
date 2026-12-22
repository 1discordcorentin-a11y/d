-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/shared/sh_tablet_print.lua
local A = PPAirSupport
local P = {}
A.Printing = P

P.request = "pp.tablet.print.request"
P.state = "pp.tablet.print.state"
P.snapshot = "pp.tablet.print.snapshot"
local UP = Vector(0, 0, 1)
local STATICS_ROOT = "models/props/finals_multidevice/"
local WATER_MASK = bit.bor(CONTENTS_WATER, CONTENTS_SLIME)
local SURFACE_MASK = bit.bor(MASK_SOLID, WATER_MASK)
local shapeCache = setmetatable({}, {__mode = "k"})
local LANDING_FOOTPRINT = 0.24
local ROTORCRAFT = {}
for _, row in ipairs(AAS_CONFIG.Entities) do
	if row.Aircraft then ROTORCRAFT[row.Class] = true end
end
P.Rotorcraft = ROTORCRAFT
local DEVICE_FEET = {
	pp_tablet_zipline = true, pp_tablet_barricade = true, pp_tablet_jump_pad = true,
	pp_tablet_heal_emitter = true, pp_tablet_kevlar_emitter = true,
	pp_tablet_medic_companion = true, pp_tablet_maintenance_companion = true,
	pp_tablet_guard_companion = true, pp_tablet_filter_companion = true, pp_tablet_thermal_companion = true,
}

function P.Item(id)
	local row = A.CatalogByID and A.CatalogByID[id]
	if row and (row.DropType == "VEHICLE" or row.DropType == "MATERIAL") then return row end
end

local function modelField(row, class)
	local manual = AAS_CONFIG.PreviewModels or {}
	local model = row.PreviewModel or manual[class] or row.Model
	if not model and scripted_ents.GetMember then
		for _, key in ipairs({"Model", "MDL", "model", "WorldModel", "Mdl"}) do
			local value = scripted_ents.GetMember(class, key)
			if isstring(value) and value:sub(-4):lower() == ".mdl" then model = value break end
		end
	end
	return isstring(model) and model ~= "" and model or nil
end

local function shapeFor(row)
	local cached = shapeCache[row]
	if cached then return cached end
	local class = row.Class
	local registered = class and A.IsConfiguredClassAvailable({Class = class})
	if not registered then
		for _, alternate in ipairs(row.FallbackClasses or {}) do
			if A.IsConfiguredClassAvailable({Class = alternate}) then class, registered = alternate, true break end
		end
	end
	if not registered then return nil, "Cet article n'est pas installé sur ce serveur." end
	local model = modelField(row, class)
	local mounted = model and (CLIENT and file.Exists(model, "GAME") or util.IsValidModel(model))
	if not mounted then
		if model == "models/mw4_combat_drone/drone.mdl" then return nil, "Coque du drone MW4 non montée." end
		if model and string.StartWith(model, STATICS_ROOT) then
			return nil, "Ressources de cet équipement THE FINALS non montées."
		end

		return nil, "Modèle d'impression indisponible."
	end
	local info = util.GetModelInfo(model)
	local lo, hi = info and info.HullMin, info and info.HullMax
	if not A.IsFiniteVector(lo) or not A.IsFiniteVector(hi) or hi.x <= lo.x or hi.y <= lo.y
		or hi.z <= lo.z or math.max(hi.x - lo.x, hi.y - lo.y, hi.z - lo.z) > 4000 then
		return nil, "Modèle ou gabarit d'impression indisponible."
	end
	if class == "pp_tablet_barricade" and model == STATICS_ROOT .. "barricade_base.mdl" then
		lo = Vector(math.min(lo.x, -29), math.min(lo.y, -49), math.min(lo.z, 0))
		hi = Vector(math.max(hi.x, 1), math.max(hi.y, 49), math.max(hi.z, 81))
	end
	-- Le gabarit du C12 commence au torse. Celui du char omet ses appuis arrière.
	if class == "lvs_oblivion_drone" then
		-- Laisser la garde au sol du spawn LVS et vérifier aussi le volume au-dessus.
		local clearance = scripted_ents.GetMember(class, "SpawnNormalOffset") or 15
		lo = Vector(lo.x, lo.y, math.min(lo.z, 1 - clearance))
	elseif class == "lvs_cod_iw_c12_un" then
		lo = Vector(lo.x, lo.y, math.min(lo.z, 0))
	elseif class == "lvs_spidertank_blackout" then
		local offset = scripted_ents.GetMember(class, "SpawnNormalOffset") or 110
		-- Le carénage posé dépasse les pieds arrière et atteint x = -152,54.
		lo = Vector(math.min(lo.x, -154), lo.y, 1 - offset)
	end
	local scale = 1
	local shape = {class = class, model = model, lo = lo * scale, hi = hi * scale, scale = scale,
		deviceFeet = DEVICE_FEET[class], water = row.Water == true, zip = class == "pp_tablet_zipline",
		surfaceMount = class == "pp_tablet_jump_pad" and model == STATICS_ROOT .. "jump_pad.mdl"}
	shapeCache[row] = shape
	return shape
end

function P.Shape(id)
	local row = P.Item(id)
	if not row then return nil, "Article absent du catalogue." end
	return shapeFor(row)
end

local function isWater(trace)
	return bit.band(trace.Contents or 0, WATER_MASK) ~= 0
		or bit.band(util.PointContents(trace.HitPos - UP * 2), WATER_MASK) ~= 0
end

local function stable(trace)
	if trace.HitWorld then return true end
	local ent = trace.Entity
	if not IsValid(ent) then return false end
	local class = ent:GetClass()
	if class == "prop_dynamic" or class == "prop_dynamic_override" then
		-- Un hélipad restauré par PermaProps est un MOVETYPE_PUSH hors BSP.
		-- Ne jamais valider un accessoire parenté ou une plateforme en mouvement.
		local parent = ent:GetParent()
		if IsValid(parent) and not parent:IsWorld() then return false end
		local movement = ent:GetMoveType()
		if movement ~= MOVETYPE_NONE and movement ~= MOVETYPE_PUSH then return false end
		if ent:GetVelocity():LengthSqr() >= 1 then return false end
		if SERVER then
			local phys = ent:GetPhysicsObject()
			if IsValid(phys) and phys:GetAngleVelocity():LengthSqr() >= 1 then return false end
		end
		return true
	end
	if class == "func_brush" then
		return ent:GetMoveType() == MOVETYPE_NONE or ent:CreatedByMap() and ent:GetVelocity():LengthSqr() < 1
	end
	if class ~= "prop_physics" and class ~= "prop_physics_multiplayer" and class ~= "prop_physics_override" then
		return false
	end
	if CLIENT then return ent:GetVelocity():LengthSqr() < 1 end
	local phys = ent:GetPhysicsObject()

	return IsValid(phys) and not phys:IsMotionEnabled()
end

local function surface(trace, water)
	if not trace.Hit or trace.StartSolid or trace.AllSolid or trace.HitSky or not stable(trace) then return false end
	if not A.IsFiniteVector(trace.HitPos) or not isvector(trace.HitNormal) or trace.HitNormal.z < 0.85 then return false end
	return isWater(trace) == water
end

local function poseAt(shape, pos, yaw)
	local lo, hi = shape.lo, shape.hi
	local a = math.rad(yaw)
	local c, s = math.cos(a), math.sin(a)
	local mid, half = (hi + lo) * 0.5, (hi - lo) * 0.5
	local cx, cy = c * mid.x - s * mid.y, s * mid.x + c * mid.y
	local dx = math.abs(c) * half.x + math.abs(s) * half.y
	local dy = math.abs(s) * half.x + math.abs(c) * half.y
	local origin = pos + UP * (1 - lo.z)
	return {pos = pos, modelPos = origin, yaw = yaw, model = shape.model, scale = shape.scale, class = shape.class,
		mins = Vector(cx - dx, cy - dy, 1), maxs = Vector(cx + dx, cy + dy, math.max(2, hi.z - lo.z + 1)),
		spawnPos = shape.deviceFeet and pos or origin, water = shape.water, zip = shape.zip}
end

local function mountPose(shape, pos, yaw, normal)
	if not A.IsFiniteVector(normal) or normal:LengthSqr() < 0.9 then return end
	normal = normal:GetNormalized()
	local facing = Angle(0, yaw, 0):Forward()
	local tangent = facing - normal * facing:Dot(normal)
	if tangent:LengthSqr() < 0.01 then tangent = Vector(0, 0, 1) end
	local angles = tangent:AngleEx(normal)
	local forward, left = angles:Forward(), -angles:Right()
	local mins, maxs = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)
	local hullLo, hullHi = shape.lo, shape.hi
	for _, x in ipairs({hullLo.x, hullHi.x}) do
		for _, y in ipairs({hullLo.y, hullHi.y}) do
			local edge = forward * x + left * y
			for _, z in ipairs({1, math.max(2, hullHi.z - hullLo.z + 1)}) do
				local corner = edge + normal * z
				mins.x, maxs.x = math.min(mins.x, corner.x), math.max(maxs.x, corner.x)
				mins.y, maxs.y = math.min(mins.y, corner.y), math.max(maxs.y, corner.y)
				mins.z, maxs.z = math.min(mins.z, corner.z), math.max(maxs.z, corner.z)
			end
		end
	end

	return {
		pos = pos, modelPos = pos + normal * (1 - hullLo.z), yaw = yaw, angles = angles,
		model = shape.model, scale = shape.scale, class = shape.class,
		mins = mins, maxs = maxs, spawnPos = pos, surfaceNormal = normal,
	}
end

local function solidForPrint(ent)
	return not (ent:IsPlayer() and PPStaffSafety and PPStaffSafety.IsProtectedNoClip(ent))
end

function P.TraceFilter(operator, support)
	if not operator and not support then return solidForPrint end

	return function(ent)
		return ent ~= operator and ent ~= support and solidForPrint(ent)
	end
end

local function checkMount(shape, site)
	local normal, origin = site.surfaceNormal, site.pos
	local forward, left = site.angles:Forward(), -site.angles:Right()
	local lo, hi = shape.lo, shape.hi
	local xMin, xMax, yMin, yMax = lo.x * 0.8, hi.x * 0.8, lo.y * 0.8, hi.y * 0.8
	for _, xy in ipairs({{0, 0}, {xMin, yMin}, {xMin, yMax}, {xMax, yMin}, {xMax, yMax}}) do
		local foot = origin + forward * xy[1] + left * xy[2]
		local tr = util.TraceLine({start = foot + normal * 4, endpos = foot - normal * 4, mask = SURFACE_MASK, filter = solidForPrint})
		if not tr.Hit or not stable(tr) or tr.StartSolid or tr.HitSky
			or not isvector(tr.HitNormal) or tr.HitNormal:Dot(normal) < 0.98 or isWater(tr) then
			return false, "Toute la base du tremplin doit reposer sur le même support."
		end
	end
	local axisAligned = math.max(math.abs(normal.x), math.abs(normal.y), math.abs(normal.z)) > 0.9999
	if axisAligned then
		local clearance = util.TraceHull({
			start = origin + normal, endpos = origin + normal * 1.1,
			mins = site.mins, maxs = site.maxs, mask = MASK_PLAYERSOLID, filter = solidForPrint,
		})
		if clearance.Hit or clearance.StartSolid or clearance.AllSolid then
			return false, "Le tremplin n'a pas assez de place."
		end
	else
		-- An axis-aligned hull encloses the inclined support itself. Probe the actual mounting plane.
		local cap = math.max(6, hi.z - lo.z)
		local extent = Vector(1.5, 1.5, 1.5)
		for _, x in ipairs({xMin, xMin * 0.5, 0, xMax * 0.5, xMax}) do
			for _, y in ipairs({yMin, yMin * 0.5, 0, yMax * 0.5, yMax}) do
				local foot = origin + forward * x + left * y
				local clearance = util.TraceHull({
					start = foot + normal * 3, endpos = foot + normal * cap,
					mins = -extent, maxs = extent, mask = MASK_PLAYERSOLID, filter = solidForPrint,
				})
				if clearance.Hit or clearance.StartSolid or clearance.AllSolid then
					return false, "Le tremplin n'a pas assez de place."
				end
			end
		end
	end

	return true
end

function P.SiteAppearance(id, pos, yaw, surfaceNormal)
	local shape = P.Shape(id)
	if not shape or not A.IsFiniteVector(pos) or not isnumber(yaw) then return end
	if shape.surfaceMount and surfaceNormal then return mountPose(shape, pos, yaw, surfaceNormal) end

	return poseAt(shape, pos, yaw)
end

function P.DescribeZipSite(site)
	local device = PPTabletDevices
	if not device or not isfunction(device.DescribeZipAnchors) then return end
	if not site or not A.IsFiniteVector(site.zipStart) or not A.IsFiniteVector(site.pos)
		or not A.IsFiniteVector(site.zipNormal) then return end

	return device.DescribeZipAnchors(site.zipStart, site.pos, site.zipNormal)
end

local function getPrintRule(class)
	local def = scripted_ents.GetStored(class)

	return def and def.t and def.t.CanPPPrint or scripted_ents.GetMember(class, "CanPPPrint")
end

local function checkPrintRule(ply, class, withRules, delivery)
	if not withRules then return true end
	local rule = getPrintRule(class)
	if not isfunction(rule) then return true end
	local allowed, reason = rule(ply, delivery)
	if not allowed then return false, reason or "Cet équipement est déjà actif." end

	return true
end

-- Bounds are expressed relative to the ground point, not the model origin.
function P.CheckSite(ply, id, site, withRules, delivery)
	if site.surfaceNormal then
		local shape = P.Shape(id)
		if not shape or not shape.surfaceMount then return false, "Support indisponible." end
		local ok, why = checkMount(shape, site)
		if not ok then return false, why end

		return checkPrintRule(ply, site.class, withRules, delivery)
	end
	if site.zip then
		local device = PPTabletDevices
		if not device or not isfunction(device.CanPlaceZip)
			or not A.IsFiniteVector(site.zipStart) or not A.IsFiniteVector(site.zipNormal) then
			return false, "Les deux ancrages de la tyrolienne sont nécessaires."
		end
		local ok, why = device.CanPlaceZip(ply, site.zipStart, site.pos, site.zipNormal)
		if not ok then return false, why or "Trajet de tyrolienne indisponible." end

		return checkPrintRule(ply, site.class, withRules, delivery)
	end
	-- L'opérateur peut viser sous le débord d'un rotor. La pause de sécurité
	-- reste autoritaire et le contrôle final de livraison garde tous les joueurs.
	local operator = not delivery and IsValid(ply) and ply or nil
	local filter = P.TraceFilter(operator)
	local center = util.TraceLine({start = site.pos + UP * 8, endpos = site.pos - UP * 12, mask = SURFACE_MASK, filter = filter})
	if not surface(center, site.water) or center.HitPos:DistToSqr(site.pos) > 6 * 6 then
		return false, site.water and "La coque doit reposer sur l'eau." or "Posez l'objet sur un sol stable et dégagé."
	end
	local lo, hi = site.mins, site.maxs
	local margin = math.Clamp((hi.z - lo.z) * 0.035, 1, 6)
	local origin = site.pos + UP * margin
	local trace = {start = origin, endpos = origin + UP * 0.1, mins = lo, maxs = hi, mask = MASK_PLAYERSOLID, filter = filter}
	local inside = util.TraceHull(trace)
	if ROTORCRAFT[site.class] and not center.HitWorld and IsValid(center.Entity)
		and (inside.Hit or inside.StartSolid) then
		-- Un rebord du même héliport peut passer sous les extrémités, jamais sous les appuis.
		trace.filter = P.TraceFilter(operator, center.Entity)
		inside = util.TraceHull(trace)
		if inside.Hit or inside.StartSolid or inside.AllSolid then return false, "L'emplacement est occupé." end
		trace.filter = filter
		trace.mins = Vector(lo.x * LANDING_FOOTPRINT, lo.y * LANDING_FOOTPRINT, lo.z)
		trace.maxs = Vector(hi.x * LANDING_FOOTPRINT, hi.y * LANDING_FOOTPRINT, hi.z)
		inside = util.TraceHull(trace)
		if inside.Hit or inside.StartSolid or inside.AllSolid then return false, "Les appuis sont encombrés." end
		trace.mins = Vector(lo.x, lo.y, math.min(hi.z * 0.25, 40))
		trace.maxs = hi
		inside = util.TraceHull(trace)
	end
	if inside.Hit or inside.StartSolid or inside.AllSolid then return false, "L'emplacement est occupé." end
	local span = math.max(hi.x - lo.x, hi.y - lo.y)
	if span >= 32 then
		local shape = P.Shape(id)
		local axis = Angle(0, site.yaw, 0)
		local forward, left = axis:Forward(), -axis:Right()
		-- Les rotors et les porte-à-faux ne constituent pas des appuis.
		local factor = ROTORCRAFT[site.class] and LANDING_FOOTPRINT or P.Item(id).DropType == "VEHICLE" and 0.32 or 0.55
		for _, x in ipairs({shape.lo.x * factor, shape.hi.x * factor}) do
			for _, y in ipairs({shape.lo.y * factor, shape.hi.y * factor}) do
				local foot = site.pos + forward * x + left * y
				local ground = util.TraceLine({start = foot + UP * 12, endpos = foot - UP * 24, mask = SURFACE_MASK, filter = filter})
				if not surface(ground, site.water) then return false, "Une partie du gabarit dépasse du support." end
			end
		end
	end
	return checkPrintRule(ply, site.class, withRules, delivery)
end

-- No server entity, placement authority or payment is created by a preview.
function P.Project(ply, id, rotation)
	local shape, reason = P.Shape(id)
	if not shape then return nil, reason end
	if not IsValid(ply) or not ply:IsPlayer() then return nil, "Opérateur absent." end
	if shape.zip then
		local device = PPTabletDevices
		if not device or not isfunction(device.ProjectZipPlacement) then
			return nil, "Module tyrolienne indisponible."
		end
		local placement, why = device.ProjectZipPlacement(ply)
		if not placement then return nil, why or "Aucun ancrage valide." end
		local first, finish = placement.start, placement.finish
		local site = poseAt(shape, finish.foot, math.floor(finish.ang.y + 0.5) % 360)
		site.modelPos, site.spawnPos = finish.pos, finish.foot
		site.zipStart, site.zipNormal, site.zipPlacement = first.foot, finish.normal, placement
		local ok, reason = checkPrintRule(ply, site.class, true)
		if not ok then return nil, reason, site end

		return site
	end
	local eye = ply:GetShootPos()
	local range = P.Item(id).DropType == "VEHICLE" and 1400 or 320
	local tr = util.TraceLine({start = eye, endpos = eye + ply:GetAimVector() * range, mask = SURFACE_MASK, filter = P.TraceFilter(ply)})
	local yaw = math.floor(ply:EyeAngles().y + (rotation or 0) + 0.5) % 360
	if shape.surfaceMount then
		if not tr.Hit or tr.StartSolid or tr.AllSolid or tr.HitSky or not stable(tr)
			or not A.IsFiniteVector(tr.HitPos) or not A.IsFiniteVector(tr.HitNormal) or isWater(tr)
			or SERVER and not util.IsInWorld(tr.HitPos + tr.HitNormal * 2) then
			return nil, "Visez une surface stable à portée."
		end
		local site = mountPose(shape, tr.HitPos, yaw, tr.HitNormal)
		if not site then return nil, "La surface est indisponible." end
		local ok, why = P.CheckSite(ply, id, site, true)
		if not ok then return nil, why, site end

		return site
	end
	local site = A.IsFiniteVector(tr.HitPos) and poseAt(shape, tr.HitPos, yaw)
	if not site or not surface(tr, shape.water) or SERVER and not util.IsInWorld(tr.HitPos + UP) then
		return nil, shape.water and "Visez une surface d'eau proche." or "Visez un sol plat à portée.", site
	end
	local ok, why = P.CheckSite(ply, id, site, true)
	if not ok then return nil, why, site end
	return site
end

function P.PrintSeconds(row, accelerated)
	local base = tonumber(row.PrintTime)
	if not base or base ~= base or base ~= math.floor(base) or base < 1 or base > 180 then return end
	return accelerated and base * 0.5 or base
end

function P.WorkZones(site)
	local zones = {}
	local function add(pos, lo, hi)
		zones[#zones + 1] = {
			low = pos + Vector(math.min(lo.x - 6, -20), math.min(lo.y - 6, -20), lo.z - 3),
			high = pos + Vector(math.max(hi.x + 6, 20), math.max(hi.y + 6, 20), math.max(hi.z, lo.z + 44)),
		}
	end
	if site.zipStart then
		local lo, hi = Vector(-18, -18, 0), Vector(18, 18, 110)
		add(site.pos, lo, hi)
		add(site.zipStart, lo, hi)
	else
		add(site.pos, site.mins, site.maxs)
	end

	return zones
end

if SERVER then
	for _, name in ipairs({"impression", "suspension", "termine", "acquisition", "surchauffe"}) do
		local path = "sound/pp_tablet/" .. name .. ".wav"
		if file.Exists(path, "GAME") then resource.AddSingleFile(path) end
	end
	return true
end

function P.Confirm(id, accelerated, outsideStock, previewPos, rotation, bonusOnly)
	local C = PP_Core and PP_Core.Critical
	local actor = C and C.Actor(LocalPlayer())
	if not C or not C.ValidActor(actor) or not P.Item(id) or not A.IsFiniteVector(previewPos) then return false end
	local nonce = (A.TabletPrintNonce or 0) + 1
	if nonce > 4294967295 then return false end
	A.TabletPrintNonce = nonce
	net.Start(P.request)
		net.WriteUInt(id, 8)
		net.WriteUInt(nonce, 32)
		net.WriteBool(accelerated == true)
		net.WriteBool(outsideStock == true)
		net.WriteFloat(previewPos.x)
		net.WriteFloat(previewPos.y)
		net.WriteFloat(previewPos.z)
		net.WriteUInt(rotation or 0, 9)
		C.WriteActor(actor)
	net.WriteBool(bonusOnly == true)
	net.SendToServer()
	return true
end

P.Sites = {}
net.Receive(P.state, function()
	local event = net.ReadUInt(2)
	if event == 0 then
		local id, reason = net.ReadUInt(8), net.ReadString()
		hook.Run("PP_TabletPrintRejected", id, reason)
		return
	end
	local serial = net.ReadUInt(32)
	if event == 1 then
		local site = {serial = serial, id = net.ReadUInt(8), pos = net.ReadVector(), yaw = net.ReadUInt(9),
			started = net.ReadFloat(), ends = net.ReadFloat(), owner = net.ReadEntity()}
		if net.ReadBool() then site.pausedAt, site.pauseReason = net.ReadFloat(), net.ReadUInt(2) end
		if net.ReadBool() then
			site.zipStart, site.zipNormal = net.ReadVector(), net.ReadNormal()
			site.zipPlacement = P.DescribeZipSite(site)
		end
		if net.ReadBool() then site.surfaceNormal = net.ReadNormal() end
		site.skin = net.ReadUInt(2)
		local current = P.Sites[serial]
		if current then
			current.started, current.ends = site.started, site.ends
			current.pausedAt, current.pauseReason = site.pausedAt, site.pauseReason
			hook.Run("PP_TabletPrintState", "update", current)
			return
		end
		P.Sites[serial] = site
		hook.Run("PP_TabletPrintState", "start", site)
	else
		local site = P.Sites[serial]
		P.Sites[serial] = nil
		if site then hook.Run("PP_TabletPrintState", event == 2 and "done" or "cancel", site) end
	end
end)
hook.Add("InitPostEntity", "pp.tablet-print.sync", function()
	net.Start(P.snapshot)
	net.SendToServer()
end)

return true

