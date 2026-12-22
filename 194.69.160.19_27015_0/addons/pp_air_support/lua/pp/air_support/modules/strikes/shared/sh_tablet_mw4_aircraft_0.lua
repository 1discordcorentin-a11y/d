-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/shared/sh_tablet_mw4_aircraft.lua
-- Les deux appuis dépendent du module MW4 monté séparément.
local A = PPAirSupport
if not A then return false end

local old = A.MW4Aircraft
if SERVER and old and old.Shutdown then old.Shutdown() end
local M = {}
A.MW4Aircraft = M
local ids = {gunship = 43, deathstalker = 44}
local privatePath = "pp/private_aircraft_v1/boot.lua"
local private
if file.Exists(privatePath, "LUA") then
	local ok, provider = pcall(include, privatePath)
	if ok and istable(provider) then
		private = provider
	elseif not ok then
		ErrorNoHalt("[PP Tablette] Chargement MW4 impossible. " .. tostring(provider) .. "\n")
	end
end

function M.Available(key)
    if not ids[key] then return false, "Appui inconnu." end
    if not private or not private.Available then return false, "Module MW4 non monté." end
	local available, reason = private.Available(key)
	if not available then return false, reason end
	if SERVER and (not isfunction(private.Begin) or not isfunction(private.Stop)) then
		return false, "Module MW4 incomplet."
	end

	return true
end

if CLIENT then
    function M.Active(ply) return IsValid(ply) and ply:GetNWBool("PPAC130_Active", false) or false end
    return true
end

local sessions, gunship, liveCount = {}, nil, 0
local timerId = "PPAirSupport.MW4Aircraft.SessionGuard"
local path = "pp_ac130/cooldown.json"
local function readLedger()
    local raw = file.Read(path, "DATA")
    if raw == nil then return {untilTime = 0, giUntilTime = 0, cmoUntilTime = 0, libUntilTime = 0} end
    local row = util.JSONToTable(raw)
    if not istable(row) or not isnumber(row.untilTime) or row.untilTime < 0
        or (row.libUntilTime ~= nil and (not isnumber(row.libUntilTime) or row.libUntilTime < 0))
        or (row.cmoUntilTime ~= nil and (not isnumber(row.cmoUntilTime) or row.cmoUntilTime < 0))
        or (row.giUntilTime ~= nil and (not isnumber(row.giUntilTime) or row.giUntilTime < 0)) then return end
    row.giUntilTime = row.giUntilTime or 0
    row.cmoUntilTime = row.cmoUntilTime or 0
    row.libUntilTime = row.libUntilTime or 0
    return row
end

local function writeLedger(row)
    local text = util.TableToJSON(row)
    if not isstring(text) then return false end
    file.CreateDir("pp_ac130")
    if file.Exists(path, "DATA") then
        local previous = file.Read(path, "DATA")
        if not isstring(previous) then return false end
        file.Write(path .. ".bak", previous)
        if file.Read(path .. ".bak", "DATA") ~= previous then return false end
    end
    file.Write(path, text)
    return file.Read(path, "DATA") == text
end

local function setting(key, default)
    local settings = A.TabletSettings
    return settings and settings.Get and tonumber(settings.Get(key, default)) or default
end

function M.GunshipAllowed(ply, previewInfo)
    local settings = A.TabletSettings
    if settings and settings.Enabled and not settings.Enabled("acEnabled") then
        return false, "Appui Gunship désactivé."
    end
    if A.IsStaffTablet(ply) then return true end
    local info = previewInfo or (A.GetCharacterInfo and A.GetCharacterInfo(ply))
    if not info or (tonumber(info.id) or 0) <= 0 or info.is_k9 then return false, "Personnage non admissible." end
	if settings and settings.Decide then
		local permit, reason = settings.Decide("item:43", info)
		if permit ~= nil then return permit, reason end
	end
	if A.HasCampExemption(ply, A.GetSupportCamp(ply), info) then return true end
	local branch = info.branch_id
	local spirits = branch == "spectre" and info.specialization_id == "spectre_spirits"
	if branch ~= "delta45" and not spirits then return false, "Appui réservé à Delta-45 et à SPECTRE Spirits." end
	if setting("acBranch_" .. branch, 1) <= 0 then return false, "Appui désactivé pour ce régiment." end
	-- SPECTRE ne possède aucun grade MRS.
	if spirits then return true end
    if not A.GetGradePower then return false, "Service des grades indisponible." end
    local grade = tonumber(A.GetGradePower(info.grade_id)) or 0
    if grade <= 0 then grade = tonumber(info.grade_power or info.grade_order or info.rank_index) or 0 end
    local minimum = settings and settings.Grade and settings.Grade("acGrade", "sergent") or "sergent"
    local minPower = tonumber(A.GetGradePower(minimum)) or 0
    if grade < (minPower > 0 and minPower or 5) then return false, "Grade insuffisant pour le Gunship." end
    return true
end

local function actor(ply)
    local critical = PP_Core and PP_Core.Critical
    if not critical or not critical.Actor or not critical.ValidActor or not critical.SameActor then return end
    local value = critical.Actor(ply)
    if not critical.ValidActor(value) or value.steam_id ~= ply:SteamID64() or value.user_id ~= ply:UserID() then return end
    local actual = Aden_DC and Aden_DC.GetCharacterUniqueID and Aden_DC:GetCharacterUniqueID(ply)
    if value.character_id ~= (tonumber(actual) or ply:GetNWInt("PPChar_CharacterID", 0)) then return end
    return value
end

local function allowed(ply, s, continuing)
    if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() or ply:InVehicle() then return false, "Opérateur indisponible." end
    if not A.AirTablet or not A.AirTablet.CanUseAircraft or not A.GetSupportCamp or not A.IsStaffTablet then
        return false, "Service d’autorisation indisponible."
    end
    local w = ply:GetActiveWeapon()
    if not IsValid(w) or w ~= s.tablet or w:GetOwner() ~= ply then return false, "Tablette rangée ou perdue." end
    local current = actor(ply)
    if not current or not PP_Core.Critical.SameActor(s.actor, current) or A.GetSupportCamp(ply) ~= s.camp then
        return false, "Personnage ou camp modifié."
    end
    if w:GetClass() == "weapon_aas_tablet_staff" and not A.IsStaffTablet(ply) then return false, "Accès staff perdu." end
    local ok, reason = A.AirTablet.CanUseAircraft(ply, s.id, s.key, continuing)
    if ok ~= true then return false, reason or "Accès refusé." end
    if s.key == "gunship" then return M.GunshipAllowed(ply) end
    return true
end

function M.Active(ply)
    local s = sessions[ply]
    return s ~= nil and s.committed == true
end

local function finish(ply, s, technical)
    if sessions[ply] ~= s then return end
    sessions[ply] = nil
    if gunship == s then gunship = nil end
    liveCount = liveCount - 1
    if liveCount <= 0 then liveCount = 0 timer.Remove(timerId) end
    if IsValid(ply) then ply:SetNWBool("PPAC130_Active", false) end
    if technical and s.committed then
        if s.charged then
            local row = readLedger()
            if row and row[s.ledgerKey] == s.charged then
                row[s.ledgerKey] = s.previousCooldown
                if not writeLedger(row) then ErrorNoHalt("[PP Tablette] Remboursement de recharge MW4 impossible.\n") end
            end
        end
        hook.Run("PPAirSupport.MW4AircraftTechnicalFailure", ply, s.key, s.id, s)
    elseif s.committed then
        hook.Run("PPAirSupport.MW4AircraftFinished", ply, s.key, s.id, s)
    end
end

local technicalReasons = {launch_failed = true, spawn_failed = true, entry_obstructed = true, turret_assets_missing = true}
function M.ProviderEnded(ply, reason, relay)
    local s = sessions[ply]
    if not s or s.relay ~= relay then return end
    finish(ply, s, technicalReasons[reason] == true and not s.stopping)
end

function M.Stop(ply, reason)
    local s = sessions[ply]
    if not s or s.stopping then return false end
    s.stopping = true
    if private and private.Stop then
        local ok = pcall(private.Stop, ply, s.key, s.relay, reason or "cancelled")
        if not ok then ErrorNoHalt("[PP Tablette] Arrêt MW4 incomplet.\n") end
    end
    finish(ply, s, false)
    return true
end

local function verifySessions()
    for ply, s in pairs(sessions) do
        if s.committed then
            local ok, permitted = pcall(allowed, ply, s, true)
            if not ok or not permitted or (s.expires and CurTime() >= s.expires) then M.Stop(ply, "control_lost") end
        end
    end
end

function M.Start(ply, key, id)
    if ids[key] ~= id or not ids[key] or not IsValid(ply) or not ply:IsPlayer() then return false, "Appui invalide." end
    if sessions[ply] or (key == "gunship" and gunship) then return false, "Appareil déjà en liaison." end
    local can, why = M.Available(key)
    if not can then return false, why end
    if not A.GetSupportCamp then return false, "Camp indisponible." end
    local present = actor(ply)
    if not present then return false, "Identité de l’opérateur indisponible." end
    local s = {key = key, id = id, tablet = ply:GetActiveWeapon(), camp = A.GetSupportCamp(ply), actor = table.Copy(present)}
    local ok, reason = allowed(ply, s, false)
    if not ok then return false, reason end
    if not ply:OnGround() then return false, "Rejoignez le sol avant d’ouvrir la liaison." end
    if key == "gunship" then
        s.duration = math.Clamp(setting("acDuration", 240), 1, 1800)
        if not A.IsStaffTablet(ply) then
            s.ledgerKey = s.camp == "liberateurs" and "libUntilTime"
                or s.camp == "cmo" and "cmoUntilTime" or s.camp == "gi" and "giUntilTime" or "untilTime"
            local row = readLedger()
            if not row then return false, "Registre de recharge illisible. Prévenez le staff." end
            s.previousCooldown = row[s.ledgerKey]
            if s.previousCooldown > os.time() then return false, "Gunship disponible dans " .. math.ceil(s.previousCooldown - os.time()) .. " s." end
        end
    end
    sessions[ply] = s
    if key == "gunship" then gunship = s end
    liveCount = liveCount + 1
    -- Provider creates a separate disposable server relay; the PP tablet is never consumed.
    local callOK, accepted, message = pcall(private.Begin, ply, key, s)
    if not callOK or accepted ~= true or sessions[ply] ~= s then
        M.Stop(ply, "cancelled")
        if not callOK then ErrorNoHalt("[PP Tablette] Admission MW4 impossible : " .. tostring(accepted) .. "\n") end
        return false, isstring(message) and message or "Appareil indisponible ; demande annulée."
    end
    ok, reason = allowed(ply, s, true)
    if not ok then M.Stop(ply, "control_lost") return false, reason end
    if s.ledgerKey then
        local row = readLedger()
        if not row or row[s.ledgerKey] ~= s.previousCooldown then M.Stop(ply, "cancelled") return false, "Recharge modifiée." end
        local item = A.CatalogByID and A.CatalogByID[s.id]
        local delay = item and tonumber(item.Cooldown) or setting("acCooldown", 900)
        row[s.ledgerKey] = os.time() + math.max(0, delay)
        if not writeLedger(row) then M.Stop(ply, "cancelled") return false, "Impossible d’enregistrer la recharge." end
        s.charged = row[s.ledgerKey]
    end
    s.committed = true
    if s.duration then s.expires = CurTime() + s.duration + 30 end
    ply:SetNWBool("PPAC130_Active", true)
    if not timer.Exists(timerId) then timer.Create(timerId, 0.5, 0, verifySessions) end
    return true, s
end

function M.Shutdown()
    for ply in pairs(sessions) do M.Stop(ply, "reload") end
    timer.Remove(timerId)
end
local function abort(ply) M.Stop(ply, "control_lost") end
for _, event in ipairs({"PlayerDeath", "PlayerDisconnected", "PlayerLeaveVehicle", "Aden_DC_BeforeCharacterSelected", "PP_Critical_ActorChanged"}) do
    hook.Add(event, timerId, abort)
end
hook.Add("PreCleanupMap", timerId, M.Shutdown)
hook.Add("ShutDown", timerId, M.Shutdown)
return true

