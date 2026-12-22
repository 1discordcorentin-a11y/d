-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/collision_alert/client/cl_scan.lua
return function(context)
local MAX_DISTANCE = context.MAX_DISTANCE
local MIN_SPEED = context.MIN_SPEED
local SCAN_INTERVAL = context.SCAN_INTERVAL
local GROUND_SCAN_INTERVAL = context.GROUND_SCAN_INTERVAL
local GROUND_SCAN_DISTANCE = context.GROUND_SCAN_DISTANCE
local VOICES, state = context.VOICES, context.state
local voiceEnabled, voiceVolume = context.voiceEnabled, context.voiceVolume

-- Le véhicule lié au siège fait foi. Suivre tous les parents jusqu'au dernier
-- transformerait notamment une voiture transportée en aéronef.
local function getVehicleBase(seat)
	if not IsValid(seat) then return end
	local linked = isfunction(seat.lvsGetVehicle) and seat:lvsGetVehicle()
	if IsValid(linked) and linked.LVS then return linked end
	local current = seat
	for _ = 1, 8 do
		if current.LVS or current.LFS or current.isWacAircraft or current.IsGlideVehicle
			or current.GetDriverSeat and current.GetPassengerSeats then return current end
		local parent = current:GetParent()
		if not IsValid(parent) or parent == current then return current end
		current = parent
	end
end

local function belongsToVehicle(ent, root, seat)
	if not IsValid(ent) then return false end
	if ent == root or ent == seat then return true end
	local owner = ent:GetOwner()
	if owner == root or owner == seat then return true end
	for _ = 1, 8 do
		local parent = ent:GetParent()
		if parent == root or parent == seat then return true end
		if not IsValid(parent) or parent == ent then return false end
		ent = parent
	end

	return false
end

-- Le type « repulsorlift » couvre des engins très différents. Seule
-- l'ascendance des VTOL fait de ces variantes des appareils volants.
local airTypes = {plane = true, helicopter = true, starfighter = true, vtol = true, aircraft = true}
local surfaceTypes = {
	car = true, tank = true, bike = true, walker = true, fakehover = true,
	boat = true, lbasetrailer = true, gunner = true, trailer = true
}
local bases = {
	lvs_base_helicopter = true, lvs_dlc_helicopter = true,
	lvs_dlc_vtol_base = true, lvs_dlc_vtol_v2 = true,
	lvs_base_fighterplane = true, lvs_base_starfighter = true,
	lunasflightschool_basescript_heli = true, lunasflightschool_basescript_plane = true,
	lvs_walker_atte_hoverscript = false, lvs_base_fakehover = false, lvs_spidertank = false,
	lvs_tank_wheeldrive = false, lvs_base_wheeldrive = false, lvs_base_powerboat = false,
	lvs_base_wheeldrive_trailer = false, lvs_bike_wheeldrive = false
}
local function isAircraft(root, seat)
	local kind = isfunction(root.GetVehicleType) and root:GetVehicleType()
	kind = isstring(kind) and string.lower(kind) or nil
	if surfaceTypes[kind] then return false end

	local external = hook.Run("PPVehicleCollision.IsAircraft", root, seat)
	if external ~= nil then return external == true end
	local base = root.Base
	for _ = 1, 10 do
		if not base or base == "" then break end
		if bases[base] ~= nil then return bases[base] end
		local stored = scripted_ents.GetStored(base)
		base = stored and stored.t and stored.t.Base
	end
	if airTypes[kind] or root.isWacAircraft == true then return true end
	if isfunction(root.GetIsPlane) and root:GetIsPlane() then return true end
	if isfunction(root.GetIsHelicopter) and root:GetIsHelicopter() then return true end
	if isfunction(root.IsPlane) and root:IsPlane() then return true end
	if isfunction(root.IsHelicopter) and root:IsHelicopter() then return true end

	return root.IsPlane == true or root.IsHelicopter == true
end

local function canPlayVoice(ply, vehicle, seat)
	if not voiceEnabled:GetBool() or voiceVolume:GetFloat() <= 0 then return false end
	if isfunction(vehicle.GetDriverSeat) then
		local driverSeat = vehicle:GetDriverSeat()
		if IsValid(driverSeat) and driverSeat ~= seat then return false end
	end
	if isfunction(vehicle.GetDriver) then
		local pilot = vehicle:GetDriver()
		if IsValid(pilot) and pilot ~= ply then return false end
	end

	return true
end

local function solidObstacle(ent)
	if ent == state.viewer or ent:IsPlayer() or ent:IsNPC() then return false end
	if belongsToVehicle(ent, state.vehicle, state.seat) then return false end
	local class = ent:GetClass()
	return not class:find("missile", 1, true) and not class:find("projectile", 1, true)
end

local hiddenSurfaces = bit.bor(SURF_SKY, SURF_SKY2D, SURF_NODRAW)
local invisibleTextures = {
	["tools/toolsskybox"] = true, ["tools/toolsskybox2d"] = true,
	["tools/toolsnodraw"] = true, ["tools/toolsinvisible"] = true,
	["tools/toolsinvisibleladder"] = true, ["tools/toolsclip"] = true,
	["tools/toolsplayerclip"] = true, ["tools/toolsblockbullets"] = true
}
-- Le rayon fin conserve la matière de la face et sa position exacte.
-- Un volume de collision peut renvoyer **empty** même sur une paroi visible.
local function hiddenSurface(tr)
	if not tr.Hit or tr.StartSolid or tr.AllSolid then return false end
	if tr.HitSky or tr.HitNoDraw or bit.band(tr.SurfaceFlags or 0, hiddenSurfaces) ~= 0 then return true end
	local name = tr.HitTexture
	if name and invisibleTextures[string.lower(name)] then return true end
	local ent = tr.Entity
	if tr.HitWorld or not IsValid(ent) or ent:IsWorld() then return false end
	return ent:GetNoDraw() or ent:GetColor().a <= 4 or ent:GetClass() == "func_clip_vphysics"
		or invisibleTextures[string.lower(ent:GetMaterial())] == true
end

local forwardRay = {mask = MASK_SOLID, filter = solidObstacle}
local forwardHull = {mask = MASK_SOLID, filter = solidObstacle, mins = Vector(), maxs = Vector()}
local function projectedSize(veh, half, axis)
	return math.abs(veh:GetForward():Dot(axis)) * half.x
		+ math.abs(veh:GetRight():Dot(axis)) * half.y
		+ math.abs(veh:GetUp():Dot(axis)) * half.z
end

local function boundaryContact(ray, dir, speed, half, hull, radius)
	if not hiddenSurface(ray) then return end
	local normal = ray.HitNormal
	local approach = -normal:Dot(dir)
	if approach < .03 then return end
	local length = forwardRay.start:Distance(ray.HitPos)
	local gap = math.max(0, length - projectedSize(state.vehicle, half, normal) / approach)
	if hull and hull.Hit and not hull.StartSolid then
		-- L'obstacle proche ne doit pas être masqué par un ciel plus éloigné.
		local front = forwardRay.start:Distance(hull.HitPos)
		if front + radius * 1.8 + 14 < length and not hull.HitSky then return end
	end
	local seconds = gap / math.max(speed, 1)
	local near = 1 - math.Clamp(gap / 1050, 0, 1)
	local soon = 1 - math.Clamp(seconds / 3.2, 0, 1)
	local risk = math.max(near, soon)
	local strength = .08 + .85 * risk * risk * (3 - 2 * risk)

	-- Borner la tache sur les petits volumes invisibles. Le deuxième axe
	-- par taille est le plus petit côté de la face d'une plaque mince.
	local limit = 390
	local ent = ray.Entity
	if not ray.HitWorld and IsValid(ent) and not ent:IsWorld() then
		local box = ent:OBBMaxs() - ent:OBBMins()
		local edge = box.x + box.y + box.z - math.max(box.x, box.y, box.z) - math.min(box.x, box.y, box.z)
		limit = math.Clamp(edge * .33, 6, limit)
	end

	return gap, strength, limit
end

local function moreUrgent(best, candidate)
    if not candidate then return best end
    if not best or VOICES[candidate].priority > VOICES[best].priority then
        return candidate
    end
    return best
end

local function isVehicleObstacle(ent)
    if not IsValid(ent) then return false end
    if ent:IsVehicle() then return true end
    local name = string.lower(tostring(ent:GetClass() or ""))
    return string.find(name, "lvs_", 1, true) ~= nil
        or string.find(name, "lunasflightschool", 1, true) ~= nil
        or string.find(name, "aircraft", 1, true) ~= nil
end

local function updateGroundClearance(now, origin, hullRadius, vehicle)
    if now < state.nextGroundScan then return end
    state.nextGroundScan = now + GROUND_SCAN_INTERVAL

    -- Trace sur la geometrie de la carte, sans elements dynamiques.
    local tr = util.TraceLine({
        start = origin,
        endpos = origin - Vector(0, 0, GROUND_SCAN_DISTANCE),
        mask = MASK_SOLID_BRUSHONLY,
        filter = vehicle
    })

    if not tr.Hit or tr.StartSolid then
        state.groundClearance = math.huge
        return
    end

    -- Approximation conservatrice de la garde au sol de l'appareil.
    state.groundClearance = math.max(0, origin.z - tr.HitPos.z - hullRadius * 0.7)
end

local function assessDescent(velocity)
    local clearance = state.groundClearance
    local descentSpeed = -velocity.z
    if descentSpeed <= 160 or clearance == math.huge then return nil end

    local timeToGround = clearance / math.max(1, descentSpeed)
    if clearance < 650 and timeToGround <= 1.25 then
        return "pull_up"
    end

    if clearance < 390 and timeToGround <= 3.6 then
        return "too_low_terrain"
    end

    if descentSpeed >= 370 and clearance < 1250 and timeToGround <= 4 then
        return "sink_rate"
    end

    return nil
end

local function detect(ply, seat, vehicle, now)
	local measured = vehicle:GetVelocity()
	local dt = now - (state.sampleAt or now)
	state.sampleAt = now
	if dt <= 0 or dt > .18 or state.velocity:Dot(measured) <= 0 then
		state.velocity = measured
	else
		state.velocity = LerpVector(math.min(1, dt * 16), state.velocity, measured)
	end
	local speed = state.velocity:Length()
	context.resetAlert(false)
	if speed < 10 or measured:LengthSqr() < 100 then
		context.stopVoice()
		return
	end

	local dir = state.velocity / speed
	local origin = vehicle:LocalToWorld(vehicle:OBBCenter())
	local half = (vehicle:OBBMaxs() - vehicle:OBBMins()) * .5
	local radius = math.Clamp(math.max(half.x, half.y) * .55, 48, 240)
	local fast = speed >= MIN_SPEED
	local extent = projectedSize(vehicle, half, dir)
	local reach = math.Clamp(speed * 3, 500, MAX_DISTANCE)
	forwardRay.start = origin
	forwardRay.endpos = origin + dir * (reach + extent)
	local ray = util.TraceLine(forwardRay)
	local trace
	if fast then
		local height = math.Clamp(half.z * .72, 18, radius)
		forwardHull.start = origin + dir * math.min(radius, 140)
		forwardHull.endpos = origin + dir * (reach + math.min(radius, 140))
		forwardHull.mins:SetUnpacked(-radius, -radius, -height)
		forwardHull.maxs:SetUnpacked(radius, radius, height)
		trace = util.TraceHull(forwardHull)
		if trace.Hit and not trace.StartSolid and not trace.AllSolid then
			state.active = true
			state.obstacle = trace.HitPos
			state.distance = forwardHull.start:Distance(trace.HitPos)
		end
	end

	local gap, strength, limit = boundaryContact(ray, dir, speed, half, trace, radius)
	if gap then
		state.boundary = ray.HitPos
		state.planeNormal = ray.HitNormal
		state.intensity = strength
		state.radiusLimit = limit
		state.obstacle = ray.HitPos
		state.distance = gap
		state.active = true
		trace = ray
	end
	-- Le voile de proximité reste utilisable à vitesse réduite. Les sons
	-- conservent le seuil de vol précédent pour les manœuvres lentes.
	if not fast then
		context.stopVoice()
		return
	end

	local candidate
	if state.active then
		local delay = state.distance / speed
		if delay <= 1.25 or state.distance < 115 then
			candidate = "pull_up"
		elseif delay <= 4 then
			if gap then candidate = "obstacle"
			elseif trace.HitWorld and trace.HitNormal.z > .5 then candidate = "terrain"
			elseif isVehicleObstacle(trace.Entity) then candidate = "traffic"
			else candidate = "obstacle" end
		end
	end
	if canPlayVoice(ply, vehicle, seat) then
		updateGroundClearance(now, origin, math.min(radius, half.z), vehicle)
		candidate = moreUrgent(candidate, assessDescent(state.velocity))
		if speed >= 650 and state.groundClearance < 900 and math.abs(math.NormalizeAngle(vehicle:GetAngles().r)) >= 65 then
			candidate = moreUrgent(candidate, "bank_angle")
		end
		if candidate then context.playVoice(candidate, now, false) end
		context.updatePendingVoice(now)
	else
		context.stopVoice()
	end
	if state.active and now >= state.nextBeep then
		local f = math.Clamp((state.distance - 100) / (MAX_DISTANCE - 100), 0, 1)
		if now >= state.voiceUntil then
			ply:EmitSound(context.SOUND_FILE, 72, math.floor(Lerp(f, 142, 100)), PPLVSAudio.Volume(.72), CHAN_AUTO)
		end
		state.nextBeep = now + Lerp(f, .11, .62)
	end
end

hook.Add("Think", "PPVehicleCollision.Scan", function()
	local now = CurTime()
	if now < state.nextScan then return end
	state.nextScan = now + SCAN_INTERVAL
	local ply = LocalPlayer()
	local seat = IsValid(ply) and ply:Alive() and ply:GetVehicle()
	local root = seat and not PPGM.EMP.LocalActive() and getVehicleBase(seat)
	if not IsValid(root) then
		if state.vehicle then context.resetAlert(true) end
		return
	end
	if root ~= state.vehicle or seat ~= state.seat or ply ~= state.viewer then
		context.resetAlert(true)
		state.vehicle, state.seat, state.viewer = root, seat, ply
		state.nextBeep, state.classifyAt = 0, 0
	end
	-- Revalider aussi si le type n’était pas prêt lors de la montée.
	if now >= state.classifyAt then
		local previous = state.aircraft
		state.aircraft = isAircraft(root, seat)
		state.classifyAt = now + .5
		if previous and not state.aircraft then
			context.resetAlert(false)
			context.resetVoiceState()
			state.velocity, state.sampleAt = vector_origin, nil
		end
	end
	if state.aircraft then detect(ply, seat, root, now) end
end)

return true
end

