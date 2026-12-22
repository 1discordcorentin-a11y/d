-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/hud/shared/sh_pp_staff_npc_positions.lua
if SERVER then AddCSLuaFile("pp/interface/modules/hud/shared/sh_pp_staff_npc_positions.lua") end
PP = PP or {}
PP.HUD = PP.HUD or {}
local MESSAGE = "PP.HUD.StaffNPCPositions"
local VERSION = 2
local NPC, PLAYER, CYBER = 1, 2, 3
local HEADER_BITS = 98
local ROW_LIMITS = {[NPC] = 128, [PLAYER] = 32, [CYBER] = 32}
local TTL = 3
local POSITION_LIMIT = 10000000
local HEIGHT_LIMIT = 4111

local function staffFinite(value)
    return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function staffVector(pos)
    return isvector(pos) and staffFinite(pos.x) and staffFinite(pos.y) and staffFinite(pos.z)
        and math.abs(pos.x) <= POSITION_LIMIT and math.abs(pos.y) <= POSITION_LIMIT and math.abs(pos.z) <= POSITION_LIMIT
end

local function staffMarker(pos, height)
    if not staffVector(pos) or not staffFinite(height) or height < 0 or height > HEIGHT_LIMIT then return end
    local marker = Vector(pos.x, pos.y, pos.z + height)
    if staffVector(marker) then return marker end
end

function PP.HUD.GetStaffBodyMarker(ent, padding)
    if not IsValid(ent) then return end
    padding = padding or 15
    if not staffFinite(padding) or padding < 0 or padding > 15 then return end
    local pos, bounds = ent:GetPos(), ent:OBBMaxs()
    if not staffVector(pos) or not isvector(bounds) or not staffFinite(bounds.z) then return end
    local height = math.Clamp(bounds.z, 0, 4096) + padding
    local marker = staffMarker(pos, height)
    if marker then return marker, Vector(pos.x, pos.y, pos.z), height end
end

-- Une ligne de joueur mort représente exclusivement le corps de sa vie courante.
-- Sa caméra de spectateur peut se trouver à l’autre bout de la carte.
function PP.HUD.GetStaffCorpseMarker(ply)
	if not IsValid(ply) or ply:Alive() then return end
	local body = ply:GetNW2Entity("CH_AdvMedic_Ragdoll")
	if not IsValid(body) or body:GetClass() ~= "prop_ragdoll" then return end
	if SERVER then
		if ply.CH_AdvMedic_CorpseConsumed or ply.CH_AdvMedic_Disintegrated then return end
		if not body.CH_AdvMedic_ManagedCorpse or body.CH_AdvMedic_Victim ~= ply
			or body.CH_AdvMedic_DeathGeneration ~= ply.CH_AdvMedic_CorpseGeneration then return end
	elseif body:IsDormant() or body:GetNW2Entity("CH_AdvMedic_Victim") ~= ply
		or not body:GetNW2Bool("CH_AdvMedic_ManagedCorpse", false) then
		return
	end

	local low, high = body:WorldSpaceAABB()
	if not staffVector(low) or not staffVector(high) then return end
	local pos = (low + high) * 0.5
	local height = math.Clamp(high.z - pos.z, 0, 4096) + 15

	return staffMarker(pos, height), pos, height
end

local function staffNewer(a, b)
    if b == nil then return true end
    local delta = (a - b) % 4294967296
    return delta > 0 and delta < 2147483648
end

local function staffChunkShape(kind, part, parts, total, count, bits)
    local limit = ROW_LIMITS[kind]
    if not limit or bits < HEADER_BITS or bits > 4096 * 8 then return false end
    if part < 1 or parts ~= math.max(1, math.ceil(total / limit)) or part > parts then return false end
    return count == math.min(limit, math.max(0, total - (part - 1) * limit))
end

local function staffAcceptChunk(state, packet, now)
    if state.series ~= nil and not staffNewer(packet.series, state.series) then return end
    local pending = state.pending
    if pending and now - pending.started > TTL then pending = nil state.pending = nil end
    if pending and packet.series ~= pending.series and not staffNewer(packet.series, pending.series) then return end
    if not pending or packet.series ~= pending.series then
        pending = {series = packet.series, parts = packet.parts, total = packet.total, chunks = {}, received = 0, started = now}
        state.pending = pending
    end
    if pending.parts ~= packet.parts or pending.total ~= packet.total or pending.chunks[packet.part] then return end
    pending.chunks[packet.part] = packet.rows
    pending.received = pending.received + 1
    if pending.received ~= pending.parts then return end
    local complete = {}
    for part = 1, pending.parts do
        for _, row in ipairs(pending.chunks[part]) do complete[#complete + 1] = row end
    end
    if #complete ~= pending.total then state.pending = nil return end
    state.series, state.pending = pending.series, nil
    return complete
end

if SERVER then
    util.AddNetworkString(MESSAGE)

    local function unsigned(value, fallback)
        value = tonumber(value)
        if not staffFinite(value) then value = fallback or 0 end
        return math.Clamp(math.floor(value), 0, 2147483647)
    end

    local function maxArmor(ply)
        local maximum = 0
        if ply.GetMaxArmor then
            local ok, value = pcall(ply.GetMaxArmor, ply)
            if ok then maximum = tonumber(value) or 0 end
        end
        if maximum <= 0 and ply.GetNW2Int then maximum = ply:GetNW2Int("PP_MaxArmor", 0) end
        return math.max(100, unsigned(maximum))
    end

    local function sendSnapshot(kind, rows, recipients, series)
        local total, limit = #rows, ROW_LIMITS[kind]
        if total > 65535 then return end
        local parts = math.max(1, math.ceil(total / limit))
        for part = 1, parts do
            local first = (part - 1) * limit + 1
            local count = math.min(limit, math.max(0, total - first + 1))
            net.Start(MESSAGE)
            net.WriteUInt(VERSION, 8)
            net.WriteUInt(kind, 2)
            net.WriteUInt(series, 32)
            net.WriteUInt(part, 16)
            net.WriteUInt(parts, 16)
            net.WriteUInt(total, 16)
            net.WriteUInt(count, 8)
            for index = first, first + count - 1 do
                local entry = rows[index]
                if kind == NPC then
                    net.WriteUInt(entry.index, 16)
                    net.WriteUInt(entry.serial, 32)
                else
                    net.WriteUInt(entry.user, 32)
                    net.WriteString(entry.steam)
                    net.WriteUInt(entry.epoch, 32)
                    net.WriteUInt(entry.selection, 32)
                    net.WriteUInt(entry.character, 32)
                end
                if kind == CYBER then
                    net.WriteFloat(entry.cyberUntil)
                else
                    net.WriteFloat(entry.height)
                    net.WriteFloat(entry.pos.x)
                    net.WriteFloat(entry.pos.y)
                    net.WriteFloat(entry.pos.z)
                end
                if kind == PLAYER then
                    net.WriteBool(entry.alive)
                    net.WriteUInt(entry.health, 32)
                    net.WriteUInt(entry.maxHealth, 32)
                    net.WriteUInt(entry.armor, 32)
                    net.WriteUInt(entry.maxArmor, 32)
                    net.WriteBool(entry.afk)
                    net.WriteFloat(entry.afkSince)
                end
            end
            net.Send(recipients)
        end
    end

    local lastRecipients, lastRows, lastSent = {}, {}, {}
    local cachedEntities, cachedNPCs
    local heartbeat = 1.2 -- less than half the client TTL (3 s)
    local function sameRows(kind, a, b)
        if not a or #a ~= #b then return false end
        for i=1,#b do
            local x,y=a[i],b[i]
            if kind ~= CYBER and (x.height ~= y.height or x.pos.x ~= y.pos.x
                or x.pos.y ~= y.pos.y or x.pos.z ~= y.pos.z) then return false end
            if kind==NPC then
                if x.index~=y.index or x.serial~=y.serial then return false end
            elseif x.user ~= y.user or x.steam ~= y.steam or x.epoch ~= y.epoch or x.selection ~= y.selection
                or x.character ~= y.character then return false
            elseif kind == CYBER then
                if x.cyberUntil ~= y.cyberUntil then return false end
            elseif x.alive ~= y.alive or x.health ~= y.health or x.maxHealth ~= y.maxHealth
                or x.armor ~= y.armor or x.maxArmor ~= y.maxArmor or x.afk ~= y.afk
                or x.afkSince ~= y.afkSince then return false end
        end
        return true
    end

    local function npcCandidates()
        local iterate, entities, first, identity
        if isfunction(ents.Iterator) then
            iterate, entities, first = ents.Iterator()
            identity = entities
            if identity == cachedEntities then return cachedNPCs end
        else
            iterate, entities, first = ipairs(ents.GetAll())
        end
        local candidates = {}
        for _, ent in iterate, entities, first do
            if IsValid(ent) and (ent:IsNPC() or ent:IsNextBot()) then candidates[#candidates + 1] = ent end
        end
        cachedEntities, cachedNPCs = identity, identity and candidates or nil
        return candidates
    end

    timer.Create(MESSAGE, 0.3, 0, function()
        local cfg = PP.HUD.Config and PP.HUD.Config.StaffNoClipOverlay or {}
        if cfg.Enabled == false then
            lastRecipients,lastRows,lastSent={},{},{}
            cachedEntities,cachedNPCs=nil,nil
            return
        end
        local humans, recipients = player.GetHumans(), {}
        local currentRecipients, newcomer = {}, false
        for _, ply in ipairs(humans) do
            if ply:GetMoveType() == MOVETYPE_NOCLIP and not ply:InVehicle()
                and PP_Core and PP_Core.HasSAMPermission and PP_Core.HasSAMPermission(ply, "Staff") then
                recipients[#recipients + 1] = ply
                currentRecipients[ply]=true
                if not lastRecipients[ply] then newcomer=true end
            end
        end
        lastRecipients=currentRecipients
        if #recipients == 0 then
            lastRows,lastSent={},{}
            cachedEntities,cachedNPCs=nil,nil
            return
        end
        local positions, players = {}, {}
        for _, ent in ipairs(npcCandidates()) do
            if IsValid(ent) and ent:Health() > 0 then
                local marker, pos, height = PP.HUD.GetStaffBodyMarker(ent, 14)
                if marker then
                    positions[#positions + 1] = {
                        index = ent:EntIndex(), serial = ent:GetCreationID(), height = height, pos = pos
                    }
                end
            end
        end
        local critical = PP_Core and PP_Core.Critical
        local cyber, episodes = PP.CyberPsychosis
        local states = cyber and cyber.Active and cyber.States
        if critical then
            for _, ply in ipairs(humans) do
                local actor = critical.Actor(ply)
				local alive = ply:Alive()
				local locate = alive and PP.HUD.GetStaffBodyMarker or PP.HUD.GetStaffCorpseMarker
				local marker, pos, height = locate(ply)
                if actor and critical.ValidActor(actor) and marker then
                    local afk, since = ply:GetNW2Bool("PP_AFK", false), 0
                    if afk then
                        local now = CurTime()
                        since = tonumber(ply:GetNW2Float("PP_AFKSince", now)) or now
                        since = staffFinite(since) and math.max(0, since) or now
                    end
                    players[#players + 1] = {
                        user = actor.user_id, steam = actor.steam_id, epoch = actor.epoch,
                        selection = actor.selection, character = actor.character_id,
                        pos = pos, height = height,
                        alive = alive, health = alive and unsigned(ply:Health()) or 0,
						maxHealth = math.max(1, unsigned(ply:GetMaxHealth(), 1)),
                        armor = unsigned(ply:Armor()), maxArmor = maxArmor(ply), afk = afk, afkSince = since
                    }
                    -- Le type 3 ne contient que les crises, sans modifier les lignes joueur et PNJ v2.
                    local state = states and states[ply]
                    if alive and state and state.ends and state.character == actor.character_id
                        and state.ends > CurTime() and cyber.Active(ply) then
                        local row = players[#players]
                        row.cyberUntil = state.ends
                        episodes = episodes or {}
                        episodes[#episodes + 1] = row
                    end
                end
            end
        end
        local now=RealTime()
        local function due(kind, rows)
            return newcomer or not lastSent[kind] or now-lastSent[kind]>=heartbeat or not sameRows(kind,lastRows[kind],rows)
        end
        local sendNPC,sendPlayers=due(NPC,positions),due(PLAYER,players)
        -- Mémoriser le retrait même si la vue est fermée ou le module rechargé entre deux relevés.
        local sendEpisodes = episodes and due(CYBER, episodes) or not episodes and PP.HUD.StaffEpisodesSent
        if not sendNPC and not sendPlayers and not sendEpisodes then return end
        PP.HUD.StaffPositionSeries = ((PP.HUD.StaffPositionSeries or 0) + 1) % 4294967296
        local series=PP.HUD.StaffPositionSeries
        if sendNPC then
            sendSnapshot(NPC,positions,recipients,series)
            lastRows[NPC],lastSent[NPC]=positions,now
        end
        if sendPlayers then
            sendSnapshot(PLAYER,players,recipients,series)
            lastRows[PLAYER],lastSent[PLAYER]=players,now
        end
        if sendEpisodes then
            sendSnapshot(CYBER, episodes or {}, recipients, series)
            PP.HUD.StaffEpisodesSent = episodes ~= nil
            lastRows[CYBER], lastSent[CYBER] = episodes, now
        end
    end)
else
    local states = {[NPC] = {}, [PLAYER] = {}, [CYBER] = {}}
    local episodes, expires = {}, 0
    local trackedNPC, trackedPlayers = {}, {}

    local function playerKey(entry)
        return entry.user .. ":" .. entry.steam .. ":" .. entry.epoch .. ":" .. entry.selection .. ":" .. entry.character
    end

    local function snapshotPosition(entry, now)
        return LerpVector(math.Clamp((now - entry.time) / entry.interval, 0, 1), entry.from, entry.pos)
    end

    function PP.HUD.GetStaffNPCMarkerPosition(entry, now)
        local ent = Entity(entry.index)
        local pos
        if IsValid(ent) and ent:GetCreationID() == entry.serial and not ent:IsDormant() and (ent:IsNPC() or ent:IsNextBot())
            and staffMarker(ent:GetPos(), entry.height) then
            pos = ent:GetPos()
        else
            pos = snapshotPosition(entry, now)
        end
        return staffMarker(pos, entry.height)
    end

    function PP.HUD.GetStaffPlayerTelemetry(ply)
        local now = RealTime()
        if not IsValid(ply) or now - (PP.HUD.StaffPlayersUpdatedAt or -math.huge) > TTL then return end
        local critical = PP_Core and PP_Core.Critical
        local actor = critical and critical.Actor(ply)
        if not actor then return end
        local key = actor.user_id .. ":" .. actor.steam_id .. ":" .. actor.epoch .. ":" .. actor.selection .. ":" .. actor.character_id
        local entry = trackedPlayers[key]
        local deadline = entry and entry.alive and now < expires and episodes[key]

        return entry, deadline and deadline > CurTime() or false
    end

    function PP.HUD.ClearStaffEpisodes()
        if expires == 0 and not states[CYBER].pending then return end
        states[CYBER].pending = nil
        episodes, expires = {}, 0
    end

    function PP.HUD.GetStaffPlayerMarkerPosition(entry, now)
        return staffMarker(snapshotPosition(entry, now), entry.height)
    end

    local function publish(kind, rows, now)
        if kind == CYBER then
            local current = {}
            for _, row in ipairs(rows) do
                local key = playerKey(row)
                if current[key] then return end
                current[key] = row.cyberUntil
            end
            episodes, expires = current, #rows > 0 and now + TTL or 0
            return
        end
        local previous = kind == NPC and trackedNPC or trackedPlayers
        local tracked = {}
        for _, entry in ipairs(rows) do
            local key = kind == NPC and entry.index or playerKey(entry)
            if tracked[key] then return end
            local old = previous[key]
            entry.from, entry.time, entry.interval = entry.pos, now, 0.3
            if old and old.alive == entry.alive and (kind ~= NPC or old.serial == entry.serial)
				and old.pos:DistToSqr(entry.pos) < 1024 * 1024 then
                entry.from = snapshotPosition(old, now)
                entry.interval = math.Clamp(now - old.time, 0.1, 0.6)
            end
            tracked[key] = entry
        end
        if kind == NPC then
            trackedNPC = tracked
            PP.HUD.StaffNPCPositions, PP.HUD.StaffNPCUpdatedAt = rows, now
        else
            trackedPlayers = tracked
            for key in pairs(episodes) do
                if not tracked[key] or not tracked[key].alive then episodes[key] = nil end
            end
            PP.HUD.StaffPlayerPositions, PP.HUD.StaffPlayersUpdatedAt = rows, now
        end
    end

    net.Receive(MESSAGE, function(bits)
        if bits < HEADER_BITS or bits > 4096 * 8 or net.ReadUInt(8) ~= VERSION then return end
        local kind, series = net.ReadUInt(2), net.ReadUInt(32)
        if kind == CYBER and (not PP.HUD.IsStaffNoClipOverlayActive or not PP.HUD.IsStaffNoClipOverlayActive()) then
            PP.HUD.ClearStaffEpisodes()
            return
        end
        local part, parts, total, count = net.ReadUInt(16), net.ReadUInt(16), net.ReadUInt(16), net.ReadUInt(8)
        if not staffChunkShape(kind, part, parts, total, count, bits) then return end
        local rows, expected = {}, HEADER_BITS
        for _ = 1, count do
            local entry = {}
            if kind == NPC then
                entry.index, entry.serial = net.ReadUInt(16), net.ReadUInt(32)
                expected = expected + 176
            else
                entry.user, entry.steam = net.ReadUInt(32), net.ReadString()
                entry.epoch, entry.selection, entry.character = net.ReadUInt(32), net.ReadUInt(32), net.ReadUInt(32)
                if #entry.steam < 1 or #entry.steam > 20 or not entry.steam:match("^%d+$") or entry.epoch == 0 or entry.selection == 0 then return end
                expected = expected + (kind == CYBER and 160 or 418) + (#entry.steam + 1) * 8
            end
            if kind == CYBER then
                entry.cyberUntil = net.ReadFloat()
                if not staffFinite(entry.cyberUntil) or entry.cyberUntil <= 0 or entry.character == 0 then return end
            else
                entry.height = net.ReadFloat()
                entry.pos = Vector(net.ReadFloat(), net.ReadFloat(), net.ReadFloat())
                if not staffMarker(entry.pos, entry.height) then return end
            end
            if kind == PLAYER then
                entry.alive = net.ReadBool()
                entry.health, entry.maxHealth = net.ReadUInt(32), net.ReadUInt(32)
                entry.armor, entry.maxArmor = net.ReadUInt(32), net.ReadUInt(32)
                entry.afk, entry.afkSince = net.ReadBool(), net.ReadFloat()
                if not staffFinite(entry.afkSince) or entry.afkSince < 0 or entry.maxHealth == 0 or entry.maxArmor < 100 then return end
            end
            rows[#rows + 1] = entry
        end
        if bits < expected or bits > expected + 7 then return end
        local now = RealTime()
        local complete = staffAcceptChunk(states[kind], {series = series, part = part, parts = parts, total = total, rows = rows}, now)
        if complete then publish(kind, complete, now) end
    end)
end
return true

