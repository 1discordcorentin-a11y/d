-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/devices/sh_field_stations.lua
-- Game-only utility fields for the tablet. No projectile entities or third-party Lua.
local D = PPTabletDevices or include("pp/air_support/devices/sh_devices.lua") or PPTabletDevices
if SERVER then AddCSLuaFile("pp/air_support/devices/cl_field_appearance.lua") end
local APS_CLASS = "pp_tablet_aps"
local GUARDIAN_CLASS = "pp_tablet_guardian"
local PROJECTILE_HOOK = "projetpatate/tablet-trophy/observe"
local ACTIVE_LIMIT = 12
local SCAN_LIMIT = 32
local ARM_DELAY = 1.2
local FIELD_LIFETIME = 15 * 60
local TRACK_LIMIT = 96
local TRACK_BATCH = 32
local TRACK_INTERVAL = 0.045
local TRACK_LIFETIME = 20
local TROPHY_COST = 27
local KNOWN_CAMP = {foundation = true, gi = true, cmo = true, liberateurs = true}

-- Only audited, in-flight entities; never accept an entire prefix or generic base.
local PROJECTILE = {
	npc_grenade_frag = true,
	grenade_ar2 = true,
	obj_vj_grenade = true,
	obj_vj_rocket = true,
	rpg_missile = true,
	crossbow_bolt = true,
	arc9_cod2019_proj_40mm_energy = true,
	arc9_cod2019_proj_40mm_flash = true,
	arc9_cod2019_proj_40mm_gas = true,
	arc9_cod2019_proj_40mm_hel = true,
	arc9_cod2019_proj_40mm_inc = true,
	arc9_cod2019_proj_40mm_mine = true,
	arc9_cod2019_proj_40mm_seeker = true,
	arc9_cod2019_proj_40mm_smoke = true,
	arc9_cod2019_proj_40mm_sticky = true,
	arc9_cod2019_proj_arrow_base = true,
	arc9_cod2019_proj_crossbow_expl = true,
	arc9_cod2019_proj_crossbow_flash = true,
	arc9_cod2019_proj_crossbow_gas = true,
	arc9_cod2019_proj_crossbow_hl2 = true,
	arc9_cod2019_proj_crossbow_locator = true,
	arc9_cod2019_proj_crossbow_locator2 = true,
	arc9_cod2019_proj_crossbow_mine = true,
	arc9_cod2019_proj_crossbow_semtex = true,
	arc9_cod2019_proj_crossbow_smoke = true,
	arc9_cod2019_proj_crossbow_thermite = true,
	arc9_cod2019_proj_jokr_default = true,
	arc9_cod2019_proj_jokr_saclos = true,
	arc9_cod2019_proj_pila_default = true,
	arc9_cod2019_proj_rpg_default = true,
	arc9_cod2019_proj_rpg_harpoon = true,
	arc9_cod2019_proj_rpg_shovel = true,
	arc9_cod2019_proj_slug = true,
	arc9_cod2019_proj_strela_default = true,
	arc9_cod2019_throwndecoy = true,
	arc9_cod2019_thrownflash = true,
	arc9_cod2019_thrownfrag = true,
	arc9_cod2019_throwngas = true,
	arc9_cod2019_throwninc = true,
	arc9_cod2019_thrownknife = true,
	arc9_cod2019_thrownmolotov = true,
	arc9_cod2019_thrownrock = true,
	arc9_cod2019_thrownsemtex = true,
	arc9_cod2019_thrownsmoke = true,
	arc9_cod2019_thrownsnapshot = true,
	arc9_cod2019_thrownstun = true,
	arc9_cod2019_thrownthermite = true,
}
local NATIVE_THROWER = {npc_grenade_frag = true, grenade_ar2 = true}

local GUARD_CYCLE, GUARD_INTERVAL = 0.1, 0.05
local cue = SERVER and file.Exists("sound/pp_tablet/acquisition.wav", "GAME") and "pp_tablet/acquisition.wav" or "buttons/blip1.wav"
local ACQUIRE_TIME, HEAT_TIME, COOL_TIME = 0.48, 10, 3
local DRONE_PIVOT, DRONE_TIP = Vector(-3.728, 0, -4.851), Vector(13.735, 0, -4.181)
local STATION_PIVOT, STATION_TIP = Vector(-0.278, 0, 34.61), Vector(21.93, 0, 1.76)
local STATION_BASE = Vector(0, 0, 19.107)
local STATION_HEAD = STATION_PIVOT - STATION_BASE

function D.GuardRadius()
	local cfg = PP_Core and PP_Core.Config
	return 50 * (tonumber(cfg and cfg.UnitsPerMeter) or 52.4934)
end

-- Repères locaux des deux squelettes du Workshop. Les angles ne circulent
-- pas par le réseau. Chaque client anime la pose dans son repère interpolé.
function D.GuardPose(drone, point, origin, angles)
	local localPoint = WorldToLocal(point, angle_zero, origin, angles)
	local pivot, tip = drone and DRONE_PIVOT or STATION_PIVOT, drone and DRONE_TIP or STATION_TIP
	local yaw = (localPoint - (drone and pivot or STATION_BASE)):Angle().y
	if not drone then
		pivot = LocalToWorld(STATION_HEAD, angle_zero, STATION_BASE, Angle(0, yaw, 0))
	end
	local offset = localPoint - pivot
	local pitch = offset:Angle().p + math.deg(math.asin(math.Clamp(tip.z / math.max(1, offset:Length()), -1, 1)))
	pitch = math.NormalizeAngle(pitch)
	local localEnd = LocalToWorld(tip, angle_zero, pivot, Angle(pitch, yaw, 0))
	local muzzle = LocalToWorld(localEnd, angle_zero, origin, angles)

	return yaw, pitch, muzzle
end


local SPEC = {
	[APS_CLASS] = {
		label = "APS · système Trophy",
		model = "models/props_lab/powerbox01a.mdl",
		optionalModel = "models/props/finals_multidevice/aps_turret.mdl",
		color = Color(84, 191, 240), health = 500, radius = 150,
		interval = 3, charge = TROPHY_COST * 5,
	},
	[GUARDIAN_CLASS] = {
		label = "Tourelle Gardien",
		model = "models/combine_turrets/floor_turret.mdl",
		optionalModel = "models/props/finals_multidevice/guardian_turret.mdl",
		color = Color(244, 179, 68), health = 130, sweep = 195,
		interval = GUARD_INTERVAL, pulse = 10.5,
	}
}

local ledger, projectileState
if SERVER then
	D.FieldStations = D.FieldStations or {[APS_CLASS] = {}, [GUARDIAN_CLASS] = {}}
	ledger = D.FieldStations
	D.TrophyProjectiles = D.TrophyProjectiles or {list = {}, slots = {}, cursor = 1}
	projectileState = D.TrophyProjectiles
end

local function getCamp(ply)
	local get = PPAirSupport and PPAirSupport.GetSupportCamp
	local camp = get and get(ply)
	if KNOWN_CAMP[camp] then return camp end
end

local function characterID(ply)
	if Aden_DC and Aden_DC.GetCharacterUniqueID then return Aden_DC:GetCharacterUniqueID(ply) end
	return ply:GetNWInt("PPChar_CharacterID", 0)
end

local function currentOwner(record)
	local owner = record.owner
	return IsValid(owner) and owner:IsPlayer() and not owner.MRSCharacterDataLoading
		and characterID(owner) == record.id and getCamp(owner) == record.camp
end

local function canInteract(owner, actor)
	return not PPLimbo or isfunction(PPLimbo.CanInteract) and PPLimbo.CanInteract(owner, actor) == true
end

local function separated(a, b)
	local hit = util.TraceLine({start = a:WorldSpaceCenter(), endpos = b:WorldSpaceCenter(),
		filter = {a, b}, mask = MASK_SOLID_BRUSHONLY})
	return hit.Hit or hit.StartSolid
end

local function relationProvider()
	local provider = PPGM and PPGM.TargetClassification
	if provider and isfunction(provider.GetTargetStatus) and isnumber(provider.STATUS_HOSTILE)
		and isnumber(provider.STATUS_ALLY) and isnumber(provider.STATUS_NEUTRAL) then return provider end
end

local function readDisposition(actor, owner, method, relations)
	if not isfunction(method) then return end
	local ok, value = pcall(method, actor, owner)
	if not ok or not isnumber(value) then return end
	if value == D_HT then return relations.STATUS_HOSTILE end
	if value == D_LI then return relations.STATUS_ALLY end
	if value == D_NU or value == D_FR then return relations.STATUS_NEUTRAL end
end

local function hiddenOperator(ply)
	return ply:GetNWBool("PP_CoreStaffNoClipActive", false)
		or PPStaffSafety and PPStaffSafety.IsProtectedNoClip and PPStaffSafety.IsProtectedNoClip(ply)
end

local function stationaryHostility(actor, record, relations)
	-- FL_NOTARGET masque le staff à VJ. La station appartient toujours au camp
	-- choisi à l'impression. Ne jamais rendre le propriétaire visible à l'IA.
	local owner = record.owner
	local camp = relations.NPCCamp and relations.NPCCamp(actor)
	if camp == record.camp then return false end
	local rules = PPNPCRelationships
	local override = rules and rules.PlayerDisposition and rules.PlayerDisposition(actor, owner)
	if override ~= nil then return override == D_HT end
	-- La mémoire VJ du joueur reçoit D_NU pendant sa protection staff.
	-- Conserver les alliances et hostilités explicites, y compris hors du pack PP.
	local memory = actor.IsVJBaseSNPC and actor.RelationshipMemory and actor.RelationshipMemory[owner]
	local disposition = memory and VJ and memory[VJ.MEM_OVERRIDE_DISPOSITION]
	if disposition == D_HT then return true end
	if disposition == D_LI or disposition == D_FR then return false end
	if camp and relations.CampStatus then
		return relations.CampStatus(record.camp, camp) == relations.STATUS_HOSTILE
	end
	-- Sans camp PP, le classificateur commun connaît aussi les classes Source et VJ.
	return relations.GetTargetStatus(actor, owner) == relations.STATUS_HOSTILE
end

local function confirmedHostile(actor, record, relations, stationary)
	if not IsValid(actor) or actor:IsMarkedForDeletion() or actor == record.owner or actor:Health() <= 0 then
		return false
	end
	if actor:IsPlayer() then
		if not D.IsAvailablePlayer(actor) or characterID(actor) <= 0 or hiddenOperator(actor) then return false end
		local camp = getCamp(actor)
		if not camp or camp == record.camp then return false end
		local squad = record.owner.GetSquad and record.owner:GetSquad()
		if squad and actor.GetSquad and squad == actor:GetSquad() then return false end
		if stationary and relations.CampStatus then
			return relations.CampStatus(record.camp, camp) == relations.STATUS_HOSTILE
		end
		return relations.GetTargetStatus(actor, record.owner) == relations.STATUS_HOSTILE
	end
	if not actor:IsNPC() and not actor:IsNextBot() then return false end
	if actor:IsFlagSet(FL_NOTARGET) then return false end
	if stationary and (hiddenOperator(record.owner) or record.owner:IsFlagSet(FL_NOTARGET)) then
		return stationaryHostility(actor, record, relations)
	end
	local status
	-- The VJ relationship editor uses CheckRelationship for its live override.
	if actor.IsVJBaseSNPC then status = readDisposition(actor, record.owner, actor.CheckRelationship, relations) end
	if not status then status = readDisposition(actor, record.owner, actor.Disposition, relations) end
	if not status then status = readDisposition(actor, record.owner, actor.GetRelationship, relations) end
	local camp = actor:GetNWString("PPOutpost_Camp", "")
	if camp ~= "" then
		if not KNOWN_CAMP[camp] or camp == record.camp then return false end
		if status and status ~= relations.STATUS_HOSTILE then return false end
		return relations.GetTargetStatus(actor, record.owner) == relations.STATUS_HOSTILE
	end
	-- Do not infer hostility from model/class, a stale enemy pointer or an explicit neutral setting.
	return status == relations.STATUS_HOSTILE
end

local function projectileOwner(projectile, class)
	local owner = projectile:GetOwner()
	-- Un renvoi VJ sans propriétaire ne doit pas hériter de l'ancien lanceur.
	if projectile.VJ_ST_Grabbed ~= nil and not IsValid(owner) then return end
	if NATIVE_THROWER[class] and isfunction(projectile.GetInternalVariable) then
		local ok, thrower = pcall(projectile.GetInternalVariable, projectile, "m_hThrower")
		if ok and IsValid(thrower) then
			if IsValid(owner) and owner ~= thrower then return end
			owner = thrower
		end
	end
	if IsValid(owner) and (owner:IsPlayer() or owner:IsNPC() or owner:IsNextBot()) then return owner end
end

-- Les roquettes VJ parcourent environ 113 unités en 45 ms. À proximité
-- contrôler chaque tick et tester aussi le segment réellement parcouru.
local FAST = {obj_vj_rocket = true, rpg_missile = true, grenade_ar2 = true, crossbow_bolt = true}
local radius = SPEC[APS_CLASS].radius
local radiusSqr, nearSqr = radius * radius, (radius * 3) ^ 2
local function enteringProjectile(projectile, observed, now, relations)
	local class = observed.class
	local previous = observed.last
	observed.last = nil
	if IsValid(projectile:GetParent()) or projectile:GetMoveType() == MOVETYPE_NONE
		or projectile.Stuck == true or projectile.Detonated == true or projectile.isPinned == true
		or projectile.VJ_ST_Grabbed or projectile.Dead == true then return end

	local owner = projectileOwner(projectile, class)
	if not owner then return end
	local id = owner:IsPlayer() and characterID(owner) or nil
	if observed.source and (observed.source ~= owner or observed.character ~= id) then return end
	if not observed.source then observed.source, observed.character = owner, id end

	local center = projectile:WorldSpaceCenter()
	local best, distance = nil, radiusSqr
	for station, record in pairs(ledger[APS_CLASS]) do
		local d2 = record.center:DistToSqr(center)
		if d2 <= nearSqr and now < record.expires and IsValid(station) and not station:IsMarkedForDeletion()
			and station:GetFieldActive() and station:GetFieldCharge() >= TROPHY_COST then
			if FAST[class] then
				observed.nextCheck = now
				observed.last = center
				if previous and d2 > radiusSqr and previous:DistToSqr(record.center) > radiusSqr
					and previous:DistToSqr(center) <= nearSqr and previous ~= center then
					local _, point = util.DistanceToLine(previous, center, record.center)
					d2 = point:DistToSqr(record.center)
				end
			end
			if d2 <= distance and currentOwner(record) and confirmedHostile(owner, record, relations, true)
				and canInteract(record.owner, owner) and canInteract(record.owner, projectile)
				and not separated(station, projectile) then
				best, distance = station, d2
			end
		end
	end
	if not best then return end

	-- L’APS intercepte la charge physique. L’impulsion se déclenche au point d’interception.
	if class == "arc9_cod2019_proj_40mm_energy" and projectile.ReleaseEMP then projectile:ReleaseEMP() end
	projectile:Remove()
	if IsValid(projectile) and not projectile:IsMarkedForDeletion() then return end
	if IsValid(best) and not best:IsMarkedForDeletion() then
		local remaining = best:GetFieldCharge() - TROPHY_COST
		best:SetFieldCharge(remaining)
		if remaining < TROPHY_COST then best:SetFieldActive(false) end
		best:SetFieldPulseAt(now)
	end
	return true
end

local function stopProjectileObserver()
	hook.Remove("OnEntityCreated", PROJECTILE_HOOK)
	hook.Remove("Think", PROJECTILE_HOOK)
	projectileState.list, projectileState.slots, projectileState.cursor = {}, {}, 1
end

local function hasTrophyReserve(now)
	for station, record in pairs(ledger[APS_CLASS]) do
		if IsValid(station) and not station:IsMarkedForDeletion() and now < record.expires
			and station:GetFieldCharge() >= TROPHY_COST then return true end
	end
	return false
end

local function scanProjectiles()
	local now = CurTime()
	if now < projectileState.wake then return end
	local relations = relationProvider()
	local list, slots = projectileState.list, projectileState.slots
	local wake = now + TRACK_INTERVAL
	local spent = false
	for _ = 1, math.min(#list, TRACK_BATCH) do
		local index = projectileState.cursor
		if index > #list then index = 1 end
		local seen = list[index]
		if not seen then break end
		local ent = seen.entity
		local drop = now >= seen.untilAt or not IsValid(ent) or ent:IsMarkedForDeletion()
		if not drop and now >= seen.nextCheck then
			-- La classe, le propriétaire et les flags peuvent manquer à la création.
			if not seen.class then
				seen.class = ent:GetClass()
				drop = not PROJECTILE[seen.class] or ent:CreatedByMap()
			end
			seen.nextCheck = now + TRACK_INTERVAL
			if not drop and relations and enteringProjectile(ent, seen, now, relations) then
				drop, spent = true, true
			end
		end
		if drop then
			slots[ent] = nil
			list[index] = list[#list]
			list[#list] = nil
			projectileState.cursor = index
		else
			if seen.nextCheck < wake then wake = seen.nextCheck end
			projectileState.cursor = index + 1
		end
	end
	projectileState.wake = #list > TRACK_BATCH and now or wake
	if spent and not hasTrophyReserve(now) then
		stopProjectileObserver()
	elseif #list == 0 then
		hook.Remove("Think", PROJECTILE_HOOK)
	end
end

local function observeProjectile(ent)
	if not IsValid(ent) or projectileState.slots[ent] or #projectileState.list >= TRACK_LIMIT then return end
	local class = ent:GetClass()
	if class ~= "" and not PROJECTILE[class] then return end
	local slot = {entity = ent, untilAt = CurTime() + TRACK_LIFETIME, nextCheck = 0}
	projectileState.slots[ent] = slot
	projectileState.list[#projectileState.list + 1] = slot
	projectileState.wake = 0
	if #projectileState.list == 1 then hook.Add("Think", PROJECTILE_HOOK, scanProjectiles) end
end

local function seedProjectiles(record, spec)
	-- Recover live projectiles predating this APS or not yet classified by the creation hook.
	local extent = Vector(spec.radius, spec.radius, spec.radius)
	local nearby = ents.FindInBox(record.center - extent, record.center + extent)
	if #nearby == 0 then return end
	local i = (record.cursor or 0) % #nearby
	for _ = 1, math.min(#nearby, SCAN_LIMIT) do
		i = i % #nearby + 1
		observeProjectile(nearby[i])
	end
	record.cursor = i
end

local function canDamage(owner, station, actor)
	if PPLimbo and isfunction(PPLimbo.BlockDamage) and PPLimbo.BlockDamage(actor, owner, station) then return false end
	if not actor:IsPlayer() then return true end
	if actor:HasGodMode() or PPTraining and PPTraining.IsDown and PPTraining.IsDown(actor) then return false end
	return hook.Run("PlayerShouldTakeDamage", actor, owner) ~= false
end

-- Les appareils armés sont des cibles réelles. Le moteur gère la vue et le
-- choix de l'ennemi. VJ utilise en plus sa propre liste de relations.
local function withdraw(station, npc, contact)
	if not IsValid(npc) then return end
	if contact.list then
		if contact.inserted then table.RemoveByValue(contact.list, station) end
		local memory = npc.RelationshipMemory and npc.RelationshipMemory[station]
		if memory and memory[contact.key] == D_HT then
			memory[contact.key] = contact.previous
			if contact.created and contact.inserted and not next(memory) then npc.RelationshipMemory[station] = nil end
		end
	end
	if not IsValid(station) then return end
	if npc.AddEntityRelationship then npc:AddEntityRelationship(station, D_NU, 0) end
	if npc.GetEnemy and npc:GetEnemy() == station then
		if npc.ClearEnemyMemory then npc:ClearEnemyMemory(station) end
		if npc.ResetEnemy then npc:ResetEnemy(true, false) elseif npc.SetEnemy then npc:SetEnemy(NULL) end
	end
end

local function clearContacts(station, record)
	if not record.contacts then return end
	for npc, contact in pairs(record.contacts) do withdraw(station, npc, contact) end
	record.contacts, record.reviewAt = nil, nil
end

local function expose(station, npc, contact)
	if npc.IsVJBaseSNPC and npc.SetRelationshipMemory and VJ and VJ.MEM_OVERRIDE_DISPOSITION
		and istable(npc.RelationshipMemory) and istable(npc.RelationshipEnts) then
		local list, key = npc.RelationshipEnts, VJ.MEM_OVERRIDE_DISPOSITION
		local memory = npc.RelationshipMemory[station]
		contact.key, contact.list = key, list
		contact.created = memory == nil
		contact.previous = memory and memory[key]
		contact.inserted = not table.HasValue(list, station)
		npc:SetRelationshipMemory(station, key, D_HT)
		if contact.inserted then list[#list + 1] = station end
	end
	npc:AddEntityRelationship(station, D_HT, 0)
end

local function reviewContacts(station, record, nearby, origin, limit, relations, now)
	record.reviewAt = now + .85
	local contacts = record.contacts
	if not contacts then
		contacts = {}
		record.contacts = contacts
	end
	local index, checked = record.aiCursor or 0, 0
	for _ = 1, #nearby do
		index = index % #nearby + 1
		local npc = nearby[index]
		if not IsValid(npc) or not npc:IsNPC() or not npc.AddEntityRelationship then continue end
		local contact = contacts[npc]
		if npc:WorldSpaceCenter():DistToSqr(origin) <= limit and canInteract(station, npc)
			and confirmedHostile(npc, record, relations, record.stationary) then
			if not contact then
				contact = {}
				contacts[npc] = contact
				expose(station, npc, contact)
			elseif npc.IsVJBaseSNPC and contact.list ~= npc.RelationshipEnts then
				expose(station, npc, contact)
			end
			contact.untilTime = now + math.ceil(#nearby / SCAN_LIMIT) + 1
		elseif contact then
			withdraw(station, npc, contact)
			contacts[npc] = nil
		end
		checked = checked + 1
		if checked == SCAN_LIMIT then break end
	end
	record.aiCursor = index
	for npc, contact in pairs(contacts) do
		if not IsValid(npc) or now > contact.untilTime or npc:GetPos():DistToSqr(origin) > limit * 1.15
			or not canInteract(station, npc) then
			withdraw(station, npc, contact)
			contacts[npc] = nil
		end
	end
end

local function candidate(station, actor, record, relations, origin, distance)
	if not IsValid(actor) or actor == station or actor == record.owner then return end
	if not actor:IsPlayer() and not actor:IsNPC() and not actor:IsNextBot() then return end
	local point = actor:WorldSpaceCenter()
	local d = point:DistToSqr(origin)
	if d > distance or not confirmedHostile(actor, record, relations, record.stationary) then return end
	if not canInteract(station, actor) or not canDamage(record.owner, station, actor) then return end
	if PPStaffSafety and PPStaffSafety.HasStatusImmunity and actor:IsPlayer()
		and PPStaffSafety.HasStatusImmunity(actor) then return end
	local trace = util.TraceLine({start = origin, endpos = point, filter = record.traceFilter or station, mask = MASK_SHOT})
	if trace.StartSolid or trace.Hit and trace.Entity ~= actor then return end

	return d
end

local function selectActor(station, record, origin, now)
	local relations = relationProvider()
	if not relations then return end
	local radius = D.GuardRadius()
	local best, distance = nil, radius * radius
	local review = now >= (record.reviewAt or 0)
	local retained = candidate(station, record.target, record, relations, origin, distance)
	if not review and retained then return record.target end
	if not review and now < (record.scanAt or 0) then return end
	-- Partager la recherche spatiale, y compris si une cible est déjà verrouillée.
	local box = Vector(radius, radius, radius)
	local nearby = ents.FindInBox(origin - box, origin + box)
	if review then reviewContacts(station, record, nearby, origin, distance, relations, now) end
	if retained then return record.target end
	record.scanAt = now + 0.2
	local index, checked = record.cursor or 0, 0
	for _ = 1, #nearby do
		index = index % #nearby + 1
		local actor = nearby[index]
		if not actor:IsPlayer() and not actor:IsNPC() and not actor:IsNextBot() then continue end
		checked = checked + 1
		local d = candidate(station, actor, record, relations, origin, distance)
		if d then best, distance = actor, d end
		if checked == SCAN_LIMIT then break end
	end
	record.cursor = index
	return best
end

local function track(station, record, target, now)
	if record.target == target then return end
	record.target, record.readyAt = target, now + ACQUIRE_TIME
	-- L’état thermique appartient à l’appareil, même si la cible change.
	record.nextHit = nil
	if not target then record.started, record.lastHit = nil, nil end
	station:SetGuardTarget(target or NULL)
	station:SetGuardLocked(false)
	if target and now >= (record.alarmAt or 0) and now >= (record.coolUntil or 0) then
		record.alarmAt = now + 0.75
		station:EmitSound(cue, 73, 100, 0.52, CHAN_ITEM)
	end
end

local function emitPulse(station, record, drone, now)
	-- La même échéance absolue pilote les deux modèles, le son et le rendu.
	-- Une cible perdue ou un nouvel enregistrement ne raccourcit pas ce délai.
	local coolUntil = math.max(record.coolUntil or 0, station:GetGuardCoolUntil())
	record.coolUntil = coolUntil
	if now < coolUntil then
		if station:GetGuardLocked() then station:SetGuardLocked(false) end
		if record.target and not IsValid(record.target) then track(station, record, nil, now) end
		return
	end
	if record.stationary and hiddenOperator(record.owner) then
		record.traceFilter = record.traceFilter or {station, record.owner}
	else
		record.traceFilter = nil
	end
	local pos, angles = station:GetPos(), station:GetAngles()
	local origin = station:LocalToWorld(drone and DRONE_PIVOT or STATION_PIVOT)
	local target = selectActor(station, record, origin, now)
	track(station, record, target, now)
	if not target then return end

	local point = target:WorldSpaceCenter()
	local yaw, pitch, muzzle = D.GuardPose(drone, point, pos, angles)
	local step = math.Clamp(now - (record.aimAt or now), 0, 0.15) * 240
	record.aimAt = now
	record.yaw = math.ApproachAngle(record.yaw or 0, yaw, step)
	record.pitch = math.ApproachAngle(record.pitch or 0, pitch, step)
	local facing = math.abs(math.AngleDifference(record.yaw, yaw)) <= 5
		and math.abs(math.AngleDifference(record.pitch, pitch)) <= 5
	local locked = facing and now >= record.readyAt
	if locked ~= station:GetGuardLocked() then station:SetGuardLocked(locked) end
	if not locked then
		if record.lastHit and now - record.lastHit > GUARD_CYCLE * 2.5 then
			record.started, record.lastHit, record.nextHit = nil, nil, nil
		end
		return
	end
	if record.started and now + 0.0001 >= record.started + HEAT_TIME then
		record.started, record.nextHit, record.lastHit = nil, nil, nil
		record.coolUntil = now + COOL_TIME
		station:SetGuardCoolUntil(record.coolUntil)
		station:SetGuardLocked(false)
		return
	end
	if record.nextHit and now + 0.0001 < record.nextHit then return end
	-- Contrôle final au point de sortie de l'effet, après le contrôle au pivot.
	local trace = util.TraceLine({start = muzzle, endpos = point, filter = record.traceFilter or station, mask = MASK_SHOT})
	if trace.StartSolid or trace.Hit and trace.Entity ~= target then
		track(station, record, nil, now)
		return
	end
	record.started, record.lastHit = record.started or now, now
	record.nextHit = math.max(now + GUARD_INTERVAL, (record.nextHit or now) + GUARD_CYCLE)
	station:SetFieldPulseAt(now)
	-- Une impulsion sonore native par événement de jeu. Les instantanés réseau
	-- de FieldPulseAt peuvent se regrouper, ils ne pilotent que la lumière.
	-- Chaque appareil émet sur son propre index. Deux coups rapprochés
	-- peuvent se chevaucher sans réutiliser le canal statique du monde.
	EmitSound("weapons/smg1/smg1_fire1.wav", muzzle, station:EntIndex(), CHAN_AUTO, drone and .42 or .70,
		drone and 71 or 78, 0, drone and 108 or 100)
	local hit = DamageInfo()
	hit:SetDamage(SPEC[GUARDIAN_CLASS].pulse)
	hit:SetDamageType(DMG_BULLET)
	hit:SetAttacker(record.owner)
	hit:SetInflictor(station)
	hit:SetReportedPosition(muzzle)
	hit:SetDamagePosition(trace.HitPos or point)
	target:TakeDamageInfo(hit)
end

if SERVER then
	function D.GuardCompanion(ent, ply, now)
		local record = ent.PPGuardState
		if not record then
			record = {owner = ply}
			ent.PPGuardState = record
			ent:CallOnRemove("PP.Tablet.ContactCleanup", function(removed) clearContacts(removed, record) end)
		end
		record.camp = getCamp(ply)
		if PPGM.EMP.Active(ent) or PPGM.EMP.Active(ply) or not record.camp or ent:GetNoDraw()
			or not D.IsAvailablePlayer(ply, true) or ply:GetNoDraw() or hiddenOperator(ply)
			or not canInteract(ply, ent) then
			clearContacts(ent, record)
			track(ent, record, nil, now)
			return
		end
		emitPulse(ent, record, true, now)
	end
end


local function setupStation(ent, class)
	local spec = SPEC[class]
	local aps = class == APS_CLASS
	D.FixedDefinition(ent, spec.label)
	ent.Model = spec.model
	ent.PPLVSLiveries = true
	ent.RenderGroup = RENDERGROUP_BOTH

	function ent:SetupDataTables()
		self:NetworkVar("Bool", 0, "FieldActive")
		self:NetworkVar("Float", 0, "FieldPulseAt")
		self:NetworkVar("Float", 1, "FieldCharge")
		if not aps then
			self:NetworkVar("Entity", 0, "GuardTarget")
			self:NetworkVar("Bool", 1, "GuardLocked")
			self:NetworkVar("Float", 2, "GuardCoolUntil")
			if CLIENT and D.BindGuardFX then D.BindGuardFX(self) end
		end
	end

	if CLIENT then
		include("pp/air_support/devices/cl_field_appearance.lua")(ent, aps, spec.radius or spec.sweep)
		return
	end

	local records = ledger[class]

	function ent:PPOnEMPStart()
		local record = records[self]
		if not record then return end
		self:SetFieldActive(false)
		if not aps then track(self, record, nil, CurTime()) end
	end

	function ent:PPOnEMPEnd()
		local record = records[self]
		if not record then return end
		record.nextThink = math.max(record.armAt or 0, CurTime())
		self:NextThink(CurTime())
	end

	function ent.CanPPPrint(ply, delivery)
		if not IsValid(ply) or not ply:IsPlayer() or (not delivery and not D.IsAvailablePlayer(ply))
			or characterID(ply) <= 0 or not getCamp(ply) then
			return false, "Votre personnage doit appartenir à un camp actif pour déployer cet appareil."
		end
		local existing = D.Owned[ply] and D.Owned[ply][class]
		if IsValid(existing) and records[existing] then return true end
		local n = 0
		for other in pairs(records) do
			if IsValid(other) and not other:IsMarkedForDeletion() then n = n + 1 end
		end
		if n >= ACTIVE_LIMIT then return false, "Le plafond de ce type d'appareil est atteint." end
		return true
	end

	function ent:Initialize()
		local owner = self:GetCreator()
		if not self.CanPPPrint(owner, self.PPTabletDelivery == true) then self:Remove() return end
		local models = AAS_CONFIG and AAS_CONFIG.PreviewModels
		local model = models and models[class] or spec.model
		if (model ~= spec.model and model ~= spec.optionalModel) or not util.IsValidModel(model) then
			self:Remove()
			return
		end
		-- The printing service already uses the model origin, not the feet.
		if not D.InitFixed(self, model, 0, spec.health) or not D.Track(self) then return end
		self:SetColor(model == spec.optionalModel and color_white or spec.color)
		-- L'inscription aux sens de l'IA Source se fait pendant Spawn.
		if not aps then self:AddFlags(FL_OBJECT) end
		self:SetFieldCharge(spec.charge or 0)
		local now = CurTime()
		local armAt = now + ARM_DELAY + (self:EntIndex() % 9) * 0.03
		records[self] = {owner = owner, id = characterID(owner), camp = getCamp(owner), stationary = not aps,
			armAt = armAt, nextThink = armAt, expires = now + FIELD_LIFETIME, center = self:WorldSpaceCenter()}
		self:CallOnRemove("PP.Tablet.FieldLedger", function(removed)
			if records[removed] then clearContacts(removed, records[removed]) end
			records[removed] = nil
			if aps and not hasTrophyReserve(CurTime()) then stopProjectileObserver() end
		end)
		if aps then hook.Add("OnEntityCreated", PROJECTILE_HOOK, observeProjectile) end
		self:NextThink(armAt)
	end

	function ent:Think()
		local record = records[self]
		local now = CurTime()
		if not record or now >= record.expires or not currentOwner(record) then self:Remove() return end
		if PPGM.EMP.Active(self) then
			self:NextThink(math.min(PPGM.EMP.Until(self), record.expires))
			return true
		end
		if now < record.nextThink then self:NextThink(record.nextThink) return true end

		local active = not aps or self:GetFieldCharge() >= TROPHY_COST
		if self:GetFieldActive() ~= active then self:SetFieldActive(active) end
		if aps then
			if active then seedProjectiles(record, spec) end
		else
			emitPulse(self, record, false, now)
		end
		if IsValid(self) and not self:IsMarkedForDeletion() then
			local interval = not aps and not record.target and 0.2 or spec.interval
			record.nextThink = math.min(now + interval, record.expires)
			self:NextThink(record.nextThink)
		end
		return true
	end

	ent.OnTakeDamage = D.DamageFixed
end

return setupStation

