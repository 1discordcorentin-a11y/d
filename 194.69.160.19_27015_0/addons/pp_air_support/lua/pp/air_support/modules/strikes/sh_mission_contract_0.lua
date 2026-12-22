-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/sh_mission_contract.lua
local A = PPAirSupport
-- Dimensions maximales de la vue de sélection au zoom minimal.
local T = {MapHalfWidth = 3600, IndoorHalfWidth = 1800, MinZoom = 0.5, PickHeight = 248, MapWidth = 732}
A.AirTablet = T

-- Portée de déplacement du centre, indépendante du zoom. Le serveur
-- recalcule l'enveloppe maximale sans faire confiance à la caméra cliente.
function T.PanLimit(indoor)
	return indoor and 4096 or 16384
end

local REQUEST = "pp/air-support/request"
local RESULT = "pp/air-support/request-result"
local PROTOCOL = 1
local MODE_AIRCRAFT = 1
local MODE_MAP = 0
local ACTOR_BITS = 133
local MIN_ACTOR_BITS = ACTOR_BITS + 8
local MAX_ACTOR_BITS = ACTOR_BITS + 20 * 8
local HEADER_BITS = 8 + 1
local IDENTITY_BITS = 32 + 8
local POINT_BITS = 9 + 1 + 3 * 32
local MAX_NONCE = 4294967295
local REQUEST_INTERVAL = 0.75
local LOCAL_INTERVAL = 0.80
local MAX_SURFACE_DIFFERENCE = 9

local AIRCRAFT = {
	[43] = {key = "gunship", class = "weapon_mw4_gunship"},
	[44] = {key = "deathstalker", class = "weapon_mw4_deathstalker"},
}

function T.AircraftKey(data, index)
	if not istable(data) or data.DropType ~= "OFFENSIVE" then return end
	local spec = AIRCRAFT[index or data.CatalogID]
	if spec and data.RemoteAircraft == spec.key and data.Class == spec.class then return spec.key end
end

function T.IsAircraftAvailable(data)
	local key = T.AircraftKey(data)
	if not key then return false end
	if CLIENT then
		local caps = A.GetClientCapabilities and A.GetClientCapabilities()
		return caps and caps.aircraft and caps.aircraft[data.CatalogID] == true or false
	end
	local backend = A.MW4Aircraft
	if not backend or not isfunction(backend.Available) or not isfunction(backend.Start) then return false end

	return backend.Available(key) == true
end

local function critical()
	return PP_Core and PP_Core.Critical
end

local function sameActor(ply, actor)
	local core = critical()
	if not core or not IsValid(ply) or not ply:IsPlayer() or not core.ValidActor(actor) then return false end
	if actor.user_id ~= ply:UserID() or actor.steam_id ~= ply:SteamID64() then return false end
	if not core.SameActor(core.Actor(ply), actor) then return false end
	if SERVER then
		local id = Aden_DC and Aden_DC.GetCharacterUniqueID and Aden_DC:GetCharacterUniqueID(ply)
		return (tonumber(id) or ply:GetNWInt("PPChar_CharacterID", 0)) == actor.character_id
	end

	return true
end

local function isTablet(weapon)
	if not IsValid(weapon) then return false end
	local class = weapon:GetClass()

	return class == "weapon_aas_tablet" or class == "weapon_aas_tablet_staff"
end

-- Le relief de la colonne sélectionnée est indépendant de l'étage de
-- l'opérateur. Partir d'un volume réellement ouvert sous le ciel évite de
-- choisir une salle sous une montagne ou le dessous d'un toit.
local WORLD_Z, STEP = 16384, 512
local function column(x, y, z)
	if z <= -WORLD_Z or z >= WORLD_Z then return end
	local probe = Vector(x, y, z)
	if util.IsInWorld and not util.IsInWorld(probe) then return end
	local sky = util.TraceLine({start = probe, endpos = Vector(x, y, WORLD_Z), mask = MASK_SOLID_BRUSHONLY})
	if sky.StartSolid or sky.AllSolid or not sky.HitSky then return end
	local camera = sky.HitPos - Vector(0, 0, 48)
	local hit = util.TraceLine({start = camera, endpos = Vector(x, y, -WORLD_Z), mask = MASK_SOLID_BRUSHONLY})
	if not hit.Hit or hit.HitSky or hit.StartSolid or hit.AllSolid or not A.IsFiniteVector(hit.HitPos) then return end

	return hit.HitPos, camera
end

function T.TerrainAt(x, y, hint)
	if math.abs(x) >= WORLD_Z or math.abs(y) >= WORLD_Z then return end
	local ground, camera = column(x, y, hint)
	if ground then return ground, camera end
	-- Au pied d'une falaise, l'altitude initiale peut se trouver dans la roche.
	-- Depuis un sommet, elle peut dépasser le ciel d'une vallée adjacente.
	for dz = STEP, WORLD_Z * 2, STEP do
		ground, camera = column(x, y, hint + dz)
		if ground then return ground, camera end
		ground, camera = column(x, y, hint - dz)
		if ground then return ground, camera end
		if hint + dz >= WORLD_Z and hint - dz <= -WORLD_Z then break end
	end
end

local function insideMap(ply, point)
	if not A.IsFiniteVector(point) then return false end
	local at = ply:GetPos()
	local dx, dy = point.x - at.x, point.y - at.y

	local eye = ply:GetShootPos()
	local probe = Vector(eye.x, eye.y, math.min(eye.z, at.z + 24))
	local up = util.TraceLine({start = probe, endpos = eye + Vector(0, 0, 236), mask = MASK_SOLID_BRUSHONLY})
	if up.StartSolid or up.AllSolid then return false end
	local indoor = up.Hit and not up.HitSky
	local halfW = (indoor and T.IndoorHalfWidth or T.MapHalfWidth) / T.MinZoom
	local shift = T.PanLimit(indoor)
	return math.abs(dx) <= shift + halfW + 4 and math.abs(dy) <= shift + halfW * T.PickHeight / T.MapWidth + 4
		and math.abs(point.z) < WORLD_Z
end

if CLIENT then
	local nextRequest, latestRequest = 0, nil
	local function submit(mode, id, point, orientation, immediate, bonusOnly)
		local core = critical()
		local ply = LocalPlayer()
		if RealTime() < nextRequest or not core or not IsValid(ply) or not ply:Alive() then return false end
		if not isTablet(ply:GetActiveWeapon()) or not core.UInt(id) or id < 1 or id > 255 then return false end
		local actor = core.Actor(ply)
		if not sameActor(ply, actor) then return false end
		local data = A.CatalogByID and A.CatalogByID[id]
		local caps = A.GetClientCapabilities and A.GetClientCapabilities()
		if not data or data.DropType ~= "OFFENSIVE" or not caps or not caps.air
			or not caps.items or caps.items[id] ~= true then return false end
		if A.IsClientRestricted and A.IsClientRestricted() then return false end
		if mode == MODE_MAP then
			if data.RemoteAircraft or not insideMap(ply, point) then return false end
			if not core.UInt(orientation) or orientation > 359 then return false end
		elseif not T.IsAircraftAvailable(data) then
			return false
		end

		local nonce = (A.AirTabletNonce or 0) + 1
		if nonce > MAX_NONCE then return false end
		A.AirTabletNonce = nonce
		nextRequest = RealTime() + LOCAL_INTERVAL
		latestRequest = {id = id, nonce = nonce, actor = table.Copy(actor)}
		net.Start(REQUEST)
			net.WriteUInt(PROTOCOL, 8)
			net.WriteUInt(mode, 1)
			core.WriteActor(actor)
			net.WriteUInt(nonce, 32)
			net.WriteUInt(id, 8)
			if mode == MODE_MAP then
				net.WriteUInt(orientation, 9)
				net.WriteBool(immediate == true)
				net.WriteFloat(point.x)
				net.WriteFloat(point.y)
				net.WriteFloat(point.z)
			net.WriteBool(bonusOnly == true)
			end
		net.SendToServer()

		return true
	end

	function T.Confirm(id, mapPos, orientation, immediate, bonusOnly)
		return submit(MODE_MAP, id, mapPos, orientation, immediate, bonusOnly)
	end

	function T.RequestAircraft(id)
		return submit(MODE_AIRCRAFT, id)
	end

	net.Receive(RESULT, function(bits)
		if not latestRequest or bits < 49 or bits > 4096 then return end
		local nonce = net.ReadUInt(32)
		local id = net.ReadUInt(8)
		if nonce ~= latestRequest.nonce or id ~= latestRequest.id then return end
		if not sameActor(LocalPlayer(), latestRequest.actor) then return end
		latestRequest = nil
		local ok = net.ReadBool()
		local reason = net.ReadString()
		hook.Run(RESULT, id, ok, reason)
	end)
	return true
end

local connections = setmetatable({}, {__mode = "k"})

function T.InvalidateRequest(ply)
	local connection = connections[ply]
	if connection then connection.revision = connection.revision + 1 end
end

function T.IsCurrentRequest(ctx)
	if A.AirTablet ~= T or not istable(ctx) or ctx.module ~= T or ctx.core ~= critical() then return false end
	if ctx.instance ~= A.MissionStateInstance then return false end
	local ply, weapon = ctx.player, ctx.weapon
	if not sameActor(ply, ctx.actor) or not ply:Alive() or A.IsTabletJailed(ply) then return false end
	if connections[ply] ~= ctx.connection or ply:GetCreationID() ~= ctx.connection.creation then return false end
	if ctx.connection.revision ~= ctx.revision then return false end

	return isTablet(weapon) and weapon == ply:GetActiveWeapon() and weapon:GetOwner() == ply
		and weapon:GetCreationID() == ctx.weaponCreation
end

function T.MatchMapSurface(ply, point)
	if not insideMap(ply, point) then return nil, "Le repère n’est plus dans la zone de la tablette." end
	local ground = T.TerrainAt(point.x, point.y, ply:GetShootPos().z)
	if not ground or ground:DistToSqr(point) > MAX_SURFACE_DIFFERENCE then
		return nil, "Ce repère ne correspond plus à une surface à ciel ouvert."
	end

	return ground
end

local function capture(ply, actor, nonce, id)
	if not sameActor(ply, actor) or not ply:Alive() or not A.HasEquippedTablet(ply) then return end
	local weapon = ply:GetActiveWeapon()
	if not isTablet(weapon) or weapon:GetOwner() ~= ply then return end
	local creation = ply:GetCreationID()
	local connection = connections[ply]
	if not connection or connection.creation ~= creation then
		connection = {creation = creation, nonce = 0, revision = 0}
		connections[ply] = connection
	end
	if nonce <= connection.nonce then return end
	connection.nonce = nonce
	local ctx = {
		module = T,
		core = critical(),
		instance = A.MissionStateInstance,
		player = ply,
		actor = actor,
		connection = connection,
		revision = connection.revision,
		weapon = weapon,
		weaponCreation = weapon:GetCreationID(),
	}
	local sent = false
	function ctx.Report(ok, reason)
		-- An onPaid callback may change the equipped item. Deliver a receipt to the same player and identity only.
		if sent or not sameActor(ply, actor) or not ply:Alive() or ply:GetCreationID() ~= creation then return end
		sent = true
		net.Start(RESULT)
			net.WriteUInt(nonce, 32)
			net.WriteUInt(id, 8)
			net.WriteBool(ok == true)
			net.WriteString(string.sub(reason or "", 1, 450))
		net.Send(ply)
	end

	return ctx
end

local function receive(bits, ply)
	local core = critical()
	local baseBits = HEADER_BITS + IDENTITY_BITS
	local minBits = baseBits + MIN_ACTOR_BITS
	local maxBits = baseBits + MAX_ACTOR_BITS + POINT_BITS + 7
	if not core or not IsValid(ply) or not ply:Alive() or not A.CheckNetRateLimit then return end
	if not core.UInt(bits) or bits < minBits or bits > maxBits then return end
	if not A.CheckNetRateLimit(ply, "air-tablet", REQUEST_INTERVAL) then return end
	if net.ReadUInt(8) ~= PROTOCOL then return end
	local mode = net.ReadUInt(1)
	local extra = mode == MODE_MAP and POINT_BITS or 0
	local actor = core.ReadActor(bits - baseBits - extra)
	if not actor then return end
	local payloadBits = baseBits + actor.steam_id:len() * 8 + ACTOR_BITS + extra
	if bits < payloadBits or bits > payloadBits + 7 then return end
	local nonce, id = net.ReadUInt(32), net.ReadUInt(8)
	if not core.UInt(nonce) or nonce < 1 or not core.UInt(id) or id < 1 or id > 255 then return end
	local options = {aircraft = mode == MODE_AIRCRAFT}
	if not options.aircraft then
		options.heading = net.ReadUInt(9)
		options.immediate = net.ReadBool()
		options.mapPos = Vector(net.ReadFloat(), net.ReadFloat(), net.ReadFloat())
		if not core.UInt(options.heading) or options.heading > 359 or not A.IsFiniteVector(options.mapPos) then return end
	end
	local ctx = capture(ply, actor, nonce, id)
	if ctx and not options.aircraft then ctx.bonusOnly = bits == payloadBits + 1 and net.ReadBool() end
	if not ctx or not T.IsCurrentRequest(ctx) or not isfunction(A.RequestMission) then return end
	local ok, reason = A.RequestMission(ply, id, ctx, options)
	if ok == false then ctx.Report(false, reason or "Demande non admise.") end
end

util.AddNetworkString(REQUEST)
util.AddNetworkString(RESULT)
net.Receive(REQUEST, receive)
hook.Add("PlayerDisconnected", "projetpatate/air-tablet/release-request", function(ply)
	connections[ply] = nil
end)

return true

