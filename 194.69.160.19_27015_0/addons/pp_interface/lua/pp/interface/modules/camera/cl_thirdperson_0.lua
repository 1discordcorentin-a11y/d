-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/camera/cl_thirdperson.lua
if SERVER then return true end

local enabled = CreateClientConVar("pp_thirdperson_enabled", "0", true, false, "Active la caméra à la troisième personne.", 0, 1)
local distance = CreateClientConVar("pp_thirdperson_distance", "100", true, false, "Distance de la caméra à la troisième personne.", 40, 180)

local f1WasDown = false
local CAMERA_HULL_RADIUS = 4
local MIN_VIEWER_DISTANCE_SQR = 20 * 20
local CAMERA_HULL_MINS = Vector(-CAMERA_HULL_RADIUS, -CAMERA_HULL_RADIUS, -CAMERA_HULL_RADIUS)
local CAMERA_HULL_MAXS = Vector(CAMERA_HULL_RADIUS, CAMERA_HULL_RADIUS, CAMERA_HULL_RADIUS)

local function isARC9ScopeActive(ply)
    if not IsValid(ply) then return false end
    local weapon = ply:GetActiveWeapon()
    if not IsValid(weapon) or not weapon.ARC9 then return false end
    if isfunction(weapon.GetInSights) and weapon:GetInSights() then return true end
    if isfunction(weapon.IsScoping) and weapon:IsScoping() then return true end
    return false
end

local function isDynamicSitSeat(vehicle)
    return IsValid(vehicle)
        and vehicle:GetClass() == "prop_vehicle_prisoner_pod"
        and vehicle:GetNWBool("playerdynseat", false)
end

local function buildView(ply, origin, angles, fov, znear, zfar, drawViewer)
	local view = {origin = origin, angles = angles, fov = fov, znear = znear, zfar = zfar, drawviewer = drawViewer}
	if GNarcotics and GNarcotics.ApplyThirdPersonEffects then GNarcotics.ApplyThirdPersonEffects(ply, view) end
	local fog = PPClientPerformance and PPClientPerformance.Fog
	if fog and fog.LimitView then fog.LimitView(view) end
	PP.HUD.ThirdPersonView = {frame = FrameNumber(), origin = view.origin, viewer = drawViewer}

	return view
end

local function finite(n)
	return isnumber(n) and n > -math.huge and n < math.huge
end

local function usablePoint(pos)
	return pos and finite(pos.x) and finite(pos.y) and finite(pos.z)
end

local function cameraFilter(ent)
	local ply = LocalPlayer()
	if ent == ply or ent == ply:GetActiveWeapon() or ent == ply:GetVehicle() then return false end

	if ent:IsRagdoll() then return false end
	local runtime = PPNPCRuntime

	return not (runtime and runtime.IsNPCCorpse and runtime.IsNPCCorpse(ent))
end

local function buildThirdPersonView(ply, origin, angles, fov, znear, zfar)
	if not usablePoint(origin) or not finite(angles.p) or not finite(angles.y) or not finite(angles.r)
		or not finite(fov) or fov <= 0 or fov >= 180 then return end
	local wantedDistance = distance:GetFloat()
	if not finite(wantedDistance) then wantedDistance = 100 end
	wantedDistance = math.Clamp(wantedDistance, 40, 180)

    local trace = util.TraceHull({
        start = origin,
        endpos = origin - angles:Forward() * wantedDistance,
        filter = cameraFilter,
		mins = CAMERA_HULL_MINS,
		maxs = CAMERA_HULL_MAXS,
        mask = MASK_SOLID
    })

	if trace.StartSolid or trace.AllSolid or trace.HitSky or not usablePoint(trace.HitPos) then
		return buildView(ply, origin, angles, fov, znear, zfar, false)
	end
	-- La trace de volume laisse déjà le rayon libre. Reculer sur la trajectoire
	-- évite de décaler la caméra dans le mur voisin à l'angle de deux surfaces.
	local cameraOrigin = trace.HitPos
	if trace.Hit then cameraOrigin = cameraOrigin + angles:Forward() end
	local separation = cameraOrigin:DistToSqr(origin)
	if separation < MIN_VIEWER_DISTANCE_SQR or separation > (wantedDistance + 1) ^ 2
		or bit.band(util.PointContents(cameraOrigin), CONTENTS_SOLID) ~= 0 then
		return buildView(ply, origin, angles, fov, znear, zfar, false)
	end

	return buildView(ply, cameraOrigin, angles, fov, znear, zfar, true)
end

local function buildDynamicSeatView(vehicle, ply, origin, angles, fov, znear, zfar)
	if enabled:GetBool() then
		angles = Angle(angles.p, angles.y, 0)
		return buildThirdPersonView(ply, origin, angles, fov, znear, zfar)
	end

	return buildView(ply, origin, angles, fov, znear, zfar, false)
end

local function SetThirdPerson(state)
    RunConsoleCommand("pp_thirdperson_enabled", state and "1" or "0")
end

local function ToggleThirdPerson()
	SetThirdPerson(not enabled:GetBool())
end

concommand.Add("pp_thirdperson", ToggleThirdPerson, nil, "Active ou désactive la caméra à la troisième personne.")

hook.Add("InitPostEntity", "PP.SimpleThirdPerson.DefaultFirstPerson", function()
    timer.Simple(0, function() SetThirdPerson(false) end)
end)

hook.Add("Think", "PP.SimpleThirdPerson.Input", function()
    local down = input.IsKeyDown(KEY_F1)
    local keyboardFocus = vgui.GetKeyboardFocus()

    if down and not f1WasDown and not gui.IsGameUIVisible() and not IsValid(keyboardFocus) then
        ToggleThirdPerson()
    end

    f1WasDown = down
end)

hook.Add("CalcView", "PP.SimpleThirdPerson.Camera", function(ply, origin, angles, fov, znear, zfar)
    if PP_SquadView and PP_SquadView.AudioPlayer(ply) then return end
    if PPRaven and PPRaven.InDimension(ply) and PPRaven.RefugeCamera then
        return PPRaven.RefugeCamera(ply,angles,fov)
    end
    if PPReprint and PPReprint.IsPrinting(ply) then return end
	if not IsValid(ply) or not ply:Alive() or ply:GetViewEntity() ~= ply then return end
	local vehicle = ply:GetVehicle()
	if isDynamicSitSeat(vehicle) then
		return buildDynamicSeatView(vehicle, ply, origin, angles, fov, znear, zfar)
	end
	if not enabled:GetBool() or ply:InVehicle() then return end
    if MW4Killstreaks and MW4Killstreaks.IsRemoteControlling and MW4Killstreaks.IsRemoteControlling(ply) then return end

    return buildThirdPersonView(ply, origin, angles, fov, znear, zfar)
end)

hook.Add("CalcVehicleView", "PP.SimpleThirdPerson.DynamicSitSeatCamera", function(vehicle, ply, view)
    if PP_SquadView and PP_SquadView.AudioPlayer(ply) then return end
    if PPReprint and PPReprint.IsPrinting(ply) then return end
	if not IsValid(ply) or not ply:Alive() or ply:GetViewEntity() ~= ply or not isDynamicSitSeat(vehicle) then return end
	return buildDynamicSeatView(vehicle, ply, view.origin, view.angles, view.fov, view.znear, view.zfar)
end)

hook.Remove("ShouldDrawLocalPlayer", "PP.SimpleThirdPerson.DrawPlayer")

PP_SimpleThirdPerson = PP_SimpleThirdPerson or {}
PP_SimpleThirdPerson.IsEnabled = function() return enabled:GetBool() end
PP_SimpleThirdPerson.GetDistance = function() return math.Clamp(distance:GetFloat(),40,180) end
PP_SimpleThirdPerson.IsARC9ScopeActive = isARC9ScopeActive
PP_SimpleThirdPerson.IsDynamicSitSeat = isDynamicSitSeat

-- Catalyst redessine lui-même le joueur avec un roulis et un tangage.
-- En vue F1, laisser le moteur poser le corps et la caméra PP définir la vue.
local third = PP_SimpleThirdPerson
third.FreefallAdapters = third.FreefallAdapters or setmetatable({}, {__mode = "k"})
local function adaptFreefall(event, id)
	local callbacks = hook.GetTable()[event]
	local original = callbacks and callbacks[id]
	if not isfunction(original) or third.FreefallAdapters[original] then return end

	local function adapted(ply, ...)
		if ply == LocalPlayer() and enabled:GetBool() then return end
		return original(ply, ...)
	end

	third.FreefallAdapters[adapted] = true
	hook.Add(event, id, adapted)
end

local function bindFreefall()
	adaptFreefall("PrePlayerDraw", "ME_FreefallPlayerDraw")
	adaptFreefall("CalcView", "ME_FreefallView")
end

hook.Add("InitPostEntity", "PP.SimpleThirdPerson.Freefall", bindFreefall)
hook.Add("OnReloaded", "PP.SimpleThirdPerson.Freefall", bindFreefall)
bindFreefall()
return true

