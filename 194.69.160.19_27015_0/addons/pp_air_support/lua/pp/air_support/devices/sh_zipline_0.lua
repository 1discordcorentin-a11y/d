-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/devices/sh_zipline.lua
local D = PPTabletDevices or include("pp/air_support/devices/sh_devices.lua") or PPTabletDevices
local M = include("pp/air_support/devices/sh_multidevice.lua")

local UP = Vector(0, 0, 1)
local FOOT = Vector(20.9, 0, 0)
local PULLEY = Vector(1.87, 0, 108.4)
local SHAFT_DIAMETER = Vector(7, 7, 7)
local HULL_MIN, HULL_MAX = Vector(-16, -16, 0), Vector(16, 16, 72)
local MIN_DISTANCE, MAX_DISTANCE = 200, 2500
local END_CLEARANCE, REACH = 34, 120
local ARM_TIME, MOUNT_TIME = 0.6, 0.16
local MAX_SPEED, ACCEL_TIME = 700, 0.8
local MOVE_HOOK = "PP.Tablet.ZipRide"
local SURFACE_ERROR = "Les deux pieds doivent reposer sur une surface stable."
local PATH_ERROR = "Le passage de la tyrolienne est obstrué."

local function finiteVector(v)
	return isvector(v) and v.x == v.x and v.y == v.y and v.z == v.z
		and math.abs(v.x) < 32768 and math.abs(v.y) < 32768 and math.abs(v.z) < 32768
end

local function worldContact(tr)
	return tr.Hit and tr.HitWorld and not tr.StartSolid and not tr.HitSky and finiteVector(tr.HitPos)
		and finiteVector(tr.HitNormal)
end

local function placementFilter(ignore)
	local print = PPAirSupport and PPAirSupport.Printing
	if print and print.TraceFilter and IsValid(ignore) and ignore:IsPlayer() then return print.TraceFilter(ignore) end

	return ignore
end

local function traceSolid(a, b, ignore)
	return util.TraceLine({start = a, endpos = b, filter = placementFilter(ignore), mask = MASK_SOLID})
end

local function blocked(a, b, mins, maxs, ignore)
	local tr = util.TraceHull({
		start = a, endpos = b, mins = mins, maxs = maxs, filter = placementFilter(ignore), mask = MASK_PLAYERSOLID,
	})
	return tr.Hit or tr.StartSolid or tr.AllSolid
end

local function makePose(foot, normal, direction)
	local side = direction:Cross(normal)
	if side:LengthSqr() < 0.0001 then side = normal:Cross(Vector(1, 0, 0)) end
	if side:LengthSqr() < 0.0001 then side = normal:Cross(Vector(0, 1, 0)) end
	local ang = side:AngleEx(normal)
	local offset = LocalToWorld(FOOT, angle_zero, vector_origin, ang)
	local pos = foot - offset + normal * 0.4
	local head = LocalToWorld(PULLEY, angle_zero, pos, ang)
	return {foot = foot, normal = normal, pos = pos, ang = ang, head = head}
end

function D.DescribeZipAnchors(aFoot, bFoot, bNormal)
	if not finiteVector(aFoot) or not finiteVector(bFoot) then return end
	bNormal = bNormal or UP
	if not finiteVector(bNormal) or bNormal:LengthSqr() < 0.8 or bNormal:LengthSqr() > 1.2 then return end
	local normal = bNormal:GetNormalized()
	if normal.z >= 0.7 then normal = UP end
	local direction = bFoot + normal * PULLEY.z - aFoot - UP * PULLEY.z
	if direction:LengthSqr() < 1 then return end
	return {start = makePose(aFoot, UP, direction), finish = makePose(bFoot, normal, direction)}
end

local function contactAt(pose, ignore)
	local tr = traceSolid(pose.foot + pose.normal * 6, pose.foot - pose.normal * 6, ignore)
	if not worldContact(tr) or tr.HitPos:DistToSqr(pose.foot) > 16 then return false end
	if pose.normal.z >= 0.7 then return tr.HitNormal.z >= 0.7 end
	return tr.HitNormal:Dot(pose.normal) > 0.93
end

local function shaftBlocked(pose, ignore)
	local start = LocalToWorld(Vector(7, 0, 12), angle_zero, pose.pos, pose.ang)
	local tip = LocalToWorld(Vector(7, 0, 102), angle_zero, pose.pos, pose.ang)
	return blocked(start, tip, -SHAFT_DIAMETER, SHAFT_DIAMETER, ignore)
end

local function hangOffset(direction)
	if direction.z >= 0 then return 72 - 8 * direction.z end
	return 72 - 32 * direction.z
end

local function travelPoint(start, direction, distance)
	return start + direction * distance - UP * hangOffset(direction)
end

function D.CanPlaceZip(ply, aFoot, bFoot, bNormal)
	if not IsValid(ply) then return false, SURFACE_ERROR end
	local zip = D.DescribeZipAnchors(aFoot, bFoot, bNormal)
	if not zip then return false, SURFACE_ERROR end
	local a, b = zip.start, zip.finish
	local delta = b.head - a.head
	local length = delta:Length()
	if length < MIN_DISTANCE or length > MAX_DISTANCE then
		return false, "Distance requise : 200 à 2 500 unités."
	end
	local direction = delta / length
	if math.abs(direction.z) > 0.9 then return false, "Pente trop forte pour cette tyrolienne." end
	if not contactAt(a, ply) or not contactAt(b, ply) then return false, SURFACE_ERROR end
	if shaftBlocked(a, ply) or shaftBlocked(b, ply) then return false, "Un poteau est encombré." end
	local line = traceSolid(a.head, b.head, ply)
	if line.Hit or line.StartSolid then return false, PATH_ERROR end
	local lowA = travelPoint(a.head, direction, END_CLEARANCE)
	local lowB = travelPoint(a.head, direction, length - END_CLEARANCE)
	if blocked(lowA, lowB, HULL_MIN, HULL_MAX, ply) then return false, PATH_ERROR end
	local backA = travelPoint(b.head, -direction, END_CLEARANCE)
	local backB = travelPoint(b.head, -direction, length - END_CLEARANCE)
	if blocked(backA, backB, HULL_MIN, HULL_MAX, ply) then return false, PATH_ERROR end

	return true, nil, zip
end

local function groundBelow(point, down, ignore)
	local tr = traceSolid(point, point - UP * down, ignore)
	if worldContact(tr) and tr.HitNormal.z >= 0.7 then return tr.HitPos end
end

local function aboveLedge(pos, normal, ply)
	for i = 1, 4 do
		local raised = pos + UP * (i * 24)
		local inside = raised - normal * 30
		local across = traceSolid(raised + normal * 12, inside, ply)
		if not across.Hit and not across.StartSolid then
			local land = groundBelow(inside, 50, ply)
			if land and land.z > pos.z + 10 then return land end
		end
	end
end

function D.GetZipStart(ply, finish, finishNormal)
	if not IsValid(ply) or not finiteVector(finish) then return nil, SURFACE_ERROR end
	local feet = ply:GetPos()
	local dir = finish - feet
	dir.z = 0
	if dir:LengthSqr() < 1 then return nil, "Vise le second pied, plus loin devant toi." end
	dir:Normalize()
	local reason
	local chest = feet + UP * 40
	for _, distance in ipairs({46, 28, 62}) do
		local nextPoint = chest + dir * distance
		if not traceSolid(chest, nextPoint, ply).Hit then
			local ground = groundBelow(nextPoint, 105, ply)
			if ground then
				local ok, why, zip = D.CanPlaceZip(ply, ground, finish, finishNormal)
				if ok then return ground, nil, zip end
				reason = why
			end
		end
	end
	return nil, reason or SURFACE_ERROR
end

function D.ProjectZipPlacement(ply)
	if not IsValid(ply) then return nil, SURFACE_ERROR end
	if not M.ModelMounted(M.Model.zip) then return nil, "Le modèle THE FINALS de la tyrolienne n'est pas monté." end
	local eye = ply:GetShootPos()
	local tr = traceSolid(eye, eye + ply:GetAimVector() * (MAX_DISTANCE + 180), ply)
	if not worldContact(tr) then return nil, "Vise un sol, un mur ou un plafond fixe." end
	local foot, normal = tr.HitPos, tr.HitNormal
	if math.abs(normal.z) < 0.7 then
		local ledge = aboveLedge(foot, normal, ply)
		if ledge then
			local _, _, crest = D.GetZipStart(ply, ledge, UP)
			if crest then return crest end
		end
	end
	local _, reason, zip = D.GetZipStart(ply, foot, normal)
	return zip, reason
end

local function readyPlayer(ply)
	return D.IsAvailablePlayer(ply) and ply:GetMoveType() == MOVETYPE_WALK and not ply:IsFrozen()
		and not ply:GetNWBool("IsRappeling", false) and not ply:GetNWBool("PP_RopeTravel", false)
		and not (PP and ((PP.IsImmobilized and PP.IsImmobilized(ply))
			or (PP.IsStunned and PP.IsStunned(ply)) or (PP.IsCuffed and PP.IsCuffed(ply))))
end

D.ZipRides = D.ZipRides or {}
D.TabletZiplines = D.TabletZiplines or {}
local rides, poles = D.ZipRides, D.TabletZiplines

local function stop(ply)
	local ride = rides[ply]
	if not ride then return end
	rides[ply] = nil
	if ride.loop then ride.loop:Stop() end
	if IsValid(ply) then
		if ply:GetNW2Bool("PPTabletZipActive", false) then ply:SetNW2Bool("PPTabletZipActive", false) end
		ply.PPZipNextUse = CurTime() + 0.45
		if ply:Alive() then
			ply:SetGroundEntity(NULL)
			M.PlayAt(ply:GetShootPos(), "zipClip", 68, 0.85)
		end
	end
	if not next(rides) then
		hook.Remove("Move", MOVE_HOOK)
		timer.Remove(MOVE_HOOK)
	end
end

local function sample(from, to, origin, started, firstSpeed)
	local delta = to - from
	local length = delta:Length()
	if length <= 0 then return from, vector_origin, true end
	local direction = delta / length
	local age = math.max(0, CurTime() - started)
	if age < MOUNT_TIME then return LerpVector(age / MOUNT_TIME, origin, from), vector_origin, false end
	local time = age - MOUNT_TIME
	local ramp = math.min(time, ACCEL_TIME)
	local accel = (MAX_SPEED - firstSpeed) / ACCEL_TIME
	local metres = firstSpeed * ramp + 0.5 * accel * ramp * ramp
		+ math.max(0, time - ACCEL_TIME) * MAX_SPEED
	local velocity = direction * (firstSpeed + accel * ramp)
	return from + direction * math.min(length, metres), velocity, metres >= length
end

local function expired(started, length)
	return started <= 0 or CurTime() > started + MOUNT_TIME + ACCEL_TIME + length / MAX_SPEED + 0.25
end

-- Le bit réseau peut rester actif quelques commandes après une sortie prédite.
local releasedAt
local function endpointsReady(ride)
	return IsValid(ride.pole) and not ride.pole:IsMarkedForDeletion()
		and IsValid(ride.peer) and not ride.peer:IsMarkedForDeletion()
		and not PPGM.EMP.Active(ride.pole) and not PPGM.EMP.Active(ride.peer)
end

local function movePlayer(ply, mv)
	local from, to, origin, started, firstSpeed
	local ride
	if SERVER then
		ride = rides[ply]
		if not ride then return end
		if not endpointsReady(ride) or not readyPlayer(ply) then stop(ply) return end
		from, to, origin, started, firstSpeed = ride.from, ride.to, ride.origin, ride.started, ride.firstSpeed
	else
		if not ply:GetNW2Bool("PPTabletZipActive", false) then return end
		from, to = ply:GetNW2Vector("PPTabletZipFrom"), ply:GetNW2Vector("PPTabletZipTo")
		origin, started = ply:GetNW2Vector("PPTabletZipOrigin"), ply:GetNW2Float("PPTabletZipAt", 0)
		firstSpeed = ply:GetNW2Float("PPTabletZipSpeed", 0)
		if started == releasedAt or from == to or not readyPlayer(ply) or firstSpeed <= 0 or expired(started, from:Distance(to)) then
			return
		end
	end
	local pos, vel, arrived = sample(from, to, origin, started, firstSpeed)
	if CLIENT and (arrived or mv:KeyPressed(IN_JUMP)) then
		releasedAt = started
		return
	end
	if SERVER then
		local lo, hi = ply:GetHull()
		if blocked(mv:GetOrigin(), pos, lo, hi, {ply, ride.pole, ride.peer}) then stop(ply) return end
		if ride.release or mv:KeyPressed(IN_JUMP) or arrived then
			stop(ply)
			mv:SetOrigin(pos)
			mv:SetVelocity(vel * 0.65 + (mv:KeyPressed(IN_JUMP) and UP * 65 or vector_origin))
			return true
		end
	end
	mv:SetOrigin(pos)
	mv:SetVelocity(vector_origin)
	return true
end

hook.Add("CalcMainActivity", MOVE_HOOK, function(ply)
	if not ply:GetNW2Bool("PPTabletZipActive", false) or not ply:Alive() then return end
	local length = ply:GetNW2Vector("PPTabletZipFrom"):Distance(ply:GetNW2Vector("PPTabletZipTo"))
	local started = ply:GetNW2Float("PPTabletZipAt", 0)
	if CLIENT and ply == LocalPlayer() and started == releasedAt then return end
	if length > 0 and not expired(started, length) then return ACT_MP_JUMP, -1 end
end)

if CLIENT then
	hook.Add("Move", MOVE_HOOK, movePlayer)
	return
end

local function findPoint(pole, ply, nearest)
	if not IsValid(pole) or pole:IsMarkedForDeletion() or not IsValid(pole.PPZipPeer)
		or pole.PPZipPeer:IsMarkedForDeletion() or CurTime() - pole:GetZipSpawnedAt() < ARM_TIME then return end
	if PPGM.EMP.Active(pole) or PPGM.EMP.Active(pole.PPZipPeer) then return end
	if not M.CanInteract(ply, pole) then return end
	local a, b = pole:GetZipLineA(), pole:GetZipLineB()
	local length = a:Distance(b)
	if length < MIN_DISTANCE then return end
	local axis, eye = (b - a) / length, ply:GetShootPos()
	local along = math.Clamp((eye - a):Dot(axis), END_CLEARANCE, length - END_CLEARANCE)
	local point = a + axis * along
	local distance = point:DistToSqr(eye)
	if distance > (nearest or REACH^2) then return end
	local trace = traceSolid(eye, point, {ply, pole, pole.PPZipPeer})
	if trace.Hit or trace.StartSolid then return end
	local dir = ply:GetAimVector():Dot(axis) >= 0 and 1 or -1
	if dir > 0 and length - END_CLEARANCE - along < 75 then dir = -1
	elseif dir < 0 and along - END_CLEARANCE < 75 then dir = 1 end
	local from = point - UP * hangOffset(axis * dir)
	local target = dir > 0 and length - END_CLEARANCE or END_CLEARANCE
	local to = a + axis * target - UP * hangOffset(axis * dir)
	return distance, from, to, axis * dir
end

local function watchRides()
	for ply, ride in pairs(rides) do
		if not IsValid(ply) or not readyPlayer(ply) or not endpointsReady(ride)
			or expired(ride.started, ride.from:Distance(ride.to)) then stop(ply) end
	end
end

local function prepareRide(pole, ply, from, to, direction)
	local lo, hi = ply:GetHull()
	local current = ply:GetPos()
	local filter = {ply, pole, pole.PPZipPeer}
	if blocked(current + UP, from, lo, hi, filter) or blocked(from, to, lo, hi, filter) then return false end
	local started = CurTime()
	if not next(rides) then timer.Create(MOVE_HOOK, 0.2, 0, watchRides) end
	local speed = math.Clamp(ply:GetVelocity():Dot(direction), MAX_SPEED * 0.4, MAX_SPEED)
	rides[ply] = {pole = pole, peer = pole.PPZipPeer, from = from, to = to, origin = current,
		started = started, firstSpeed = speed, loop = M.PlayLoop(ply, "zipTravel", 0.55)}
	if pole.PPTabletUsed then pole:PPTabletUsed() end
	ply:SetNW2Vector("PPTabletZipFrom", from)
	ply:SetNW2Vector("PPTabletZipTo", to)
	ply:SetNW2Vector("PPTabletZipOrigin", current)
	ply:SetNW2Float("PPTabletZipAt", started)
	ply:SetNW2Float("PPTabletZipSpeed", speed)
	ply:SetNW2Bool("PPTabletZipActive", true)
	ply:SetGroundEntity(NULL)
	hook.Add("Move", MOVE_HOOK, movePlayer)
	M.PlayAt(ply:GetShootPos(), "zipClip", 70)
	return true
end

function D.BeginZip(pole, ply)
	if not readyPlayer(ply) or rides[ply] or (ply.PPZipNextUse or 0) > CurTime() then return false end
	local distance, from, to, direction = findPoint(pole, ply)
	if not distance then return false end
	return prepareRide(pole, ply, from, to, direction)
end

local function zipUse(ply, key)
	if key ~= IN_USE or not readyPlayer(ply) then return end
	local ride = rides[ply]
	if ride then
		if CurTime() - ride.started > 0.3 then ride.release = true end
		return
	end
	if (ply.PPZipNextUse or 0) > CurTime() then return end
	local best, range, origin, finish, axis
	for pole in pairs(poles) do
		local d, from, to, direction = findPoint(pole, ply, range)
		if d then best, range, origin, finish, axis = pole, d, from, to, direction end
	end
	if best then prepareRide(best, ply, origin, finish, axis) end
end

function D.RegisterZip(pole)
	poles[pole] = true
	hook.Add("KeyPress", MOVE_HOOK, zipUse)
end

function D.StopPole(pole)
	poles[pole] = nil
	local remove = {}
	for ply, ride in pairs(rides) do
		if ride.pole == pole or ride.peer == pole then remove[#remove + 1] = ply end
	end
	for _, ply in ipairs(remove) do stop(ply) end
	if not next(poles) then hook.Remove("KeyPress", MOVE_HOOK) end
end

hook.Add("PlayerDeath", MOVE_HOOK, stop)
hook.Add("PlayerSilentDeath", MOVE_HOOK, stop)
hook.Add("PlayerSpawn", MOVE_HOOK, function(ply)
	stop(ply)
	if ply:GetNW2Bool("PPTabletZipActive", false) then ply:SetNW2Bool("PPTabletZipActive", false) end
end)
hook.Add("PlayerDisconnected", MOVE_HOOK, stop)
hook.Add("PlayerNoClip", MOVE_HOOK, function(ply, entering) if entering then stop(ply) end end)
hook.Add("PreCleanupMap", MOVE_HOOK, function()
	local remove = {}
	for ply in pairs(rides) do remove[#remove + 1] = ply end
	for _, ply in ipairs(remove) do stop(ply) end
end)
if next(rides) then
	hook.Add("Move", MOVE_HOOK, movePlayer)
	timer.Create(MOVE_HOOK, 0.2, 0, watchRides)
end
if next(poles) then hook.Add("KeyPress", MOVE_HOOK, zipUse) end

