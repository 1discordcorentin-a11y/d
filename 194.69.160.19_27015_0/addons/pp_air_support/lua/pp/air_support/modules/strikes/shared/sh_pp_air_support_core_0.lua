-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/shared/sh_pp_air_support_core.lua
local function load()
if SERVER then AddCSLuaFile("pp/air_support/modules/strikes/shared/sh_pp_air_support_core.lua") end

PPAirSupport = PPAirSupport or {}
PPAirSupport.Version = "4.1.0-pp"
PPAirSupport.Prefix = "[Projet Patate]"
PPAirSupport.LegacyPrefix = "[AAS]"

AAS_CONFIG = AAS_CONFIG or {}
AAS_CONFIG.DisplayName = AAS_CONFIG.DisplayName or "Soutien aérien"
AAS_CONFIG.PlayerGlobalCooldown = tonumber(AAS_CONFIG.PlayerGlobalCooldown or 90) or 90
AAS_CONFIG.StockRegenInterval = tonumber(AAS_CONFIG.StockRegenInterval or 900) or 900
AAS_CONFIG.DefaultStocks = AAS_CONFIG.DefaultStocks or {
    VEHICLE = 2,
    MATERIAL = 4,
    OFFENSIVE = 2
}

AAS_CONFIG.Access = AAS_CONFIG.Access or {
    PermissionCategory = "Projet Patate",
    SAMRestrictPermission = "pp_air_support_restrict",
    BypassUserGroups = { superadmin = true },
    Tablet = { Forces = { FIM = true, FIS = true, EM = true }, MinGrade = "sergent" },
    Satellite = { Forces = { FIM = true, FIS = true, EM = true }, MinGrade = "sergent" },
    GPS = { Forces = { FIM = true, FIS = true, EM = true }, MinGrade = "sergent" },
    Types = {
        VEHICLE = { Forces = { FIM = true, FIS = true, EM = true }, MinGrade = "sergent" },
        MATERIAL = { Forces = { FIM = true, FIS = true, EM = true }, MinGrade = "sergent" },
        OFFENSIVE = { Forces = { FIM = true, FIS = true, EM = true }, MinGrade = "sergent" }
    }
}
if not PPChar or not PPChar.Hierarchy then include("darkrp/gamemode/core/characters/shared/sh_hierarchy.lua") end
AAS_CONFIG.GradePower = AAS_CONFIG.GradePower or table.Copy(PPChar.Hierarchy.Power)

local function matchesSet(values, id, acceptEmpty)
    if isstring(values) then
        local key = string.lower(string.Trim(values))
        if key == "" then return acceptEmpty end
        return key == id
    end
    if not istable(values) then return acceptEmpty end
    local hasEntries = false
    for k, v in pairs(values) do
        local entry
        if isnumber(k) then entry = v
        elseif v == true then entry = k end
        if entry ~= nil then
            if string.lower(tostring(entry)) == id then return true end
            hasEntries = true
        end
    end
    return acceptEmpty and not hasEntries
end

function PPAirSupport.Color(name, fallback)
    if CLIENT then
        if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
        return PP.UI.SupportColor(name,fallback)
    end
    local hudTheme = PP and PP.HUD and PP.HUD.Theme
    if hudTheme and hudTheme.Color then
        return hudTheme.Color(name, fallback)
    end

    local chars = PPChar and PPChar.Config and PPChar.Config.Theme
    local map = {
        Black = Color(4, 7, 10, 255),
        BlackGlass = Color(8, 13, 18, 160),
        BlackGlassSoft = Color(8, 13, 18, 118),
        White = Color(221, 238, 242, 255),
        WhiteMuted = Color(146, 171, 178, 255),
        Cyan = Color(0, 210, 230, 255),
        CyanDim = Color(0, 118, 132, 255),
        Amber = Color(255, 178, 66, 255),
        Red = Color(235, 75, 75, 255),
        Green = Color(62, 214, 123, 255)
    }
    if chars then
        map.Black = chars.Dark or map.Black
        map.BlackGlass = chars.PanelReadable or chars.Panel or map.BlackGlass
        map.Cyan = chars.Cyan or map.Cyan
        map.CyanDim = chars.CyanDim or map.CyanDim
        map.Amber = chars.Amber or map.Amber
        map.White = chars.Text or map.White
        map.WhiteMuted = chars.Muted or map.WhiteMuted
        map.Red = chars.Danger or map.Red
        map.Green = chars.Success or map.Green
    end
    return map[name] or fallback or color_white
end

function PPAirSupport.SafeNotify(ply, msg, kind)
    msg = tostring(msg or "")
    if msg == "" then return end
    kind = tostring(kind or "info")

    if CLIENT then
        local notifyType = NOTIFY_GENERIC
        if kind == "error" then notifyType = NOTIFY_ERROR
        elseif kind == "success" then notifyType = NOTIFY_HINT
        elseif kind == "hint" then notifyType = NOTIFY_HINT end

        if notification and notification.AddLegacy then
            notification.AddLegacy(msg, notifyType, kind == "error" and 6 or 4)
        end

        if PP and PP.HUD and PP.HUD.Theme and PP.HUD.Theme.PlaySound then
            PP.HUD.Theme.PlaySound(kind == "error" and "Alert" or "Tick", 0.35)
        elseif PP_PlayInteractionSound then
            PP_PlayInteractionSound(kind == "error" and "buttons/button10.wav" or "buttons/blip1.wav")
        end
        return
    end

    if not IsValid(ply) then return end
    if util.NetworkStringToID and util.NetworkStringToID("AAS_Notify") ~= 0 then
        net.Start("AAS_Notify")
            net.WriteString(msg)
            net.WriteString(kind)
        net.Send(ply)
    else
        ply:ChatPrint((PPAirSupport.Prefix or "[Projet Patate]") .. " " .. msg)
    end
end

local function bitHas(contents, flag)
    if not flag then return false end
    if bit and bit.band then return bit.band(contents or 0, flag) ~= 0 end
    return false
end

function PPAirSupport.FindPlayableSkyAbove(origin, minClearance, options)
    if not PPAirSupport.IsFiniteVector(origin) then return false, "Position invalide." end
    options = istable(options) and options or {}

    local world = game and game.GetWorld and game.GetWorld() or NULL
    local maxZ = options.MaxZ or (IsValid(world) and world:GetMaxs().z or (origin.z + 32768))
    local skyOffset = tonumber(options.SkyOffset or AAS_CONFIG.SatelliteSkyOffset or 96) or 96
    local step = tonumber(options.SolidStep or 128) or 128
    local maxIterations = tonumber(options.MaxIterations or 96) or 96
    minClearance = tonumber(minClearance or AAS_CONFIG.MinOpenAirHeight or 1500) or 1500

    local start = Vector(origin.x, origin.y, origin.z + 16)
    local lastOpenStart

    for _ = 1, maxIterations do
        if start.z >= maxZ - 16 then break end

        if util.PointContents and bitHas(util.PointContents(start), CONTENTS_SOLID) then
            start.z = start.z + step
        else
            lastOpenStart = Vector(start.x, start.y, start.z)
            local tr = util.TraceLine({
                start = start,
                endpos = Vector(origin.x, origin.y, maxZ + 4096),
                mask = MASK_SOLID_BRUSHONLY
            })

            if tr.HitSky then
                local clearance = tr.HitPos.z - start.z
                if clearance < minClearance then
                    return false, "Hauteur de liaison insuffisante (" .. math.floor(clearance) .. "/" .. math.floor(minClearance) .. ").", tr
                end

                return true, nil, {
                    trace = tr,
                    skyPos = tr.HitPos,
                    openStart = lastOpenStart or start,
                    clearance = clearance,
                    cameraPos = tr.HitPos - Vector(0, 0, skyOffset),
                    minCameraZ = (lastOpenStart and lastOpenStart.z or start.z) + 96,
                    maxCameraZ = tr.HitPos.z - math.max(24, skyOffset * 0.5)
                }
            end

            if tr.Hit then
                start = tr.HitPos + Vector(0, 0, step)
            else
                break
            end
        end
    end

    return false, "Liaison impossible : aucun espace aérien exploitable au-dessus de cette position."
end

function PPAirSupport.ValidateOpenSkyColumn(origin, minClearance)
    if not PPAirSupport.IsFiniteVector(origin) then return false, "Position cible invalide." end
    minClearance = tonumber(minClearance or AAS_CONFIG.MinOpenAirHeight or 1500) or 1500
    local traceStart = origin + Vector(0, 0, 8)
    if util.IsInWorld and not util.IsInWorld(traceStart) then
        return false, "Position cible hors de la zone jouable."
    end
    local world = game and game.GetWorld and game.GetWorld() or NULL
    local maxZ = IsValid(world) and world:GetMaxs().z or (origin.z + 32768)
    local tr = util.TraceLine({
        start = traceStart,
        endpos = Vector(origin.x, origin.y, maxZ + 4096),
        mask = MASK_SOLID_BRUSHONLY
    })

    if not tr.HitSky then
        return false, "Cible obstruée : aucun passage dégagé vers le ciel.", tr
    end

    local clearance = tr.HitPos.z - origin.z
    if clearance < minClearance then
        return false, "Hauteur de largage insuffisante (" .. math.floor(clearance) .. "/" .. math.floor(minClearance) .. ").", tr
    end

    return true, nil, tr, clearance
end

function PPAirSupport.GetCharacterInfo(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return nil end

    if PPChar and PPChar.GetPlayerCharacterInfo then
        local ok, info = pcall(PPChar.GetPlayerCharacterInfo, ply)
        if ok and istable(info) then return info end
    end

    return {
        branch_id = tostring(ply:GetNWString("PPChar_Branch", "")),
        branch_force = tostring(ply:GetNWString("PPChar_Force", "")),
        grade_id = tostring(ply:GetNWString("PPChar_Grade", "")),
        specialization_id = tostring(ply:GetNWString("PPChar_Specialization", "")),
        grade_order = tonumber(ply:GetNWInt("PPChar_GradeOrder", 0) or 0) or 0,
        rank_index = tonumber(ply:GetNWInt("PPChar_RankIndex", 0) or 0) or 0,
        display_name = tostring(ply:GetNWString("PPChar_DisplayName", ply:Nick()))
    }
end

function PPAirSupport.GetGradePower(gradeID)
    gradeID = string.lower(tostring(gradeID or ""))
    if gradeID == "" then return 0 end

    local configured = AAS_CONFIG.GradePower and tonumber(AAS_CONFIG.GradePower[gradeID])
    if configured then return configured end

    if PPChar and PPChar.GetGradePower then
        local ok, value = pcall(PPChar.GetGradePower, gradeID)
        if ok and tonumber(value) then return tonumber(value) end
    end
    if PPChar and PPChar.GetGrade then
        local ok, grade = pcall(PPChar.GetGrade, gradeID)
        if ok and istable(grade) then return tonumber(grade.order or 0) or 0 end
    end

    for groupName, groupData in pairs((MRS and MRS.Ranks) or {}) do
        for index, grade in ipairs((istable(groupData) and groupData.ranks) or {}) do
            if string.lower(tostring(grade.pp_id or grade.id or "")) == gradeID then
                local explicit = tonumber(grade.pp_power or grade.power or grade.order)
                if explicit then return explicit end
                local normalizedGroup = string.lower(tostring(groupName or ""))
                local groupOffset = string.find(normalizedGroup, "tat%-major") and 100 or 0
                return groupOffset + index
            end
        end
    end
    return 0
end

function PPAirSupport.GetSupportCamp(ply)
    local classification = PPGM and PPGM.TargetClassification
    if classification then return classification.PlayerCamp(ply) end
end

-- Rejoindre un camp pour les relations ne confère pas les droits de ses métiers.
function PPAirSupport.HasCampExemption(ply, camp, info)
	if camp ~= "gi" and camp ~= "cmo" and camp ~= "liberateurs" then return false end
	if not info or info.is_temp or info.char_type == "temp" then return false end
	if PPChar and PPChar.EventCamp then return PPChar.EventCamp(ply) == nil end

	return not ply:GetNWBool("PPChar_IsTemp", false)
end

local LIVERIES = {foundation = 0, gi = 1, liberateurs = 1, cmo = 2}

function PPAirSupport.CampSkin(camp)
	return LIVERIES[camp]
end

function PPAirSupport.GetAccessRule(action, entityData)
    local access = AAS_CONFIG.Access or {}
    if istable(entityData) then
        local entityType = tostring(entityData.DropType or action or "")
        local baseRule = (access.Types and access.Types[entityType]) or access.Tablet or {}
        if istable(entityData.Access) then
            local merged = table.Copy(baseRule)
            table.Merge(merged, entityData.Access)
            return merged
        end
        return baseRule
    end

    if action == "Tablet" then return access.Tablet or {} end
    if action == "AirTablet" or action == "Satellite" then
        return access.AirTablet or access.Satellite or access.Tablet or {}
    end
    if action == "GPS" or action == "Waypoint" or action == "Marker" then return access.GPS or access.Satellite or access.Tablet or {} end
    local dropType = tostring(action or "")
    return (access.Types and access.Types[dropType]) or access.Tablet or {}
end

local bypassProvider=SERVER and PPGM and PPGM.Permissions
local bypassSuperAdmin=bypassProvider and bypassProvider.IsSuperAdmin
local bypassGetRole=bypassProvider and bypassProvider.GetRole
local bypassReady=bypassProvider and bypassProvider.IsReady
local function bypassCurrent(ply)
    if not PPGM or PPGM.Permissions~=bypassProvider or not bypassProvider
        or not isfunction(bypassSuperAdmin) or not isfunction(bypassGetRole) or not isfunction(bypassReady)
        or bypassProvider.IsSuperAdmin~=bypassSuperAdmin or bypassProvider.GetRole~=bypassGetRole
        or bypassProvider.IsReady~=bypassReady then return false end
    local ok,ready=pcall(bypassReady,ply)
    return ok and ready==true
end
function PPAirSupport.IsBypass(ply)
    if not IsValid(ply) then return false end
    if SERVER then
        if not bypassCurrent(ply) then return false end
        local ok,allowed,reason=pcall(bypassSuperAdmin,ply)
        if not ok or not bypassCurrent(ply) then return false end
        if allowed==true then return true end
        if allowed~=false or reason~="acl_role_denied" then return false end
        local read,role=pcall(bypassGetRole,ply)
        if not read or not isstring(role) or not bypassCurrent(ply) then return false end
        local groups=(AAS_CONFIG.Access and AAS_CONFIG.Access.BypassUserGroups) or {}
        return groups[string.lower(role)]==true
    end
    if ply:IsSuperAdmin() then return true end
    local groups = (AAS_CONFIG.Access and AAS_CONFIG.Access.BypassUserGroups) or {}
    return groups[string.lower(tostring(ply:GetUserGroup() or ""))] == true
end

-- État répliqué par SAM pour la durée réelle du jail, y compris après reconnexion.
-- Ne pas l’enregistrer comme une interdiction manuelle !airstop.
function PPAirSupport.IsTabletJailed(ply)
	return IsValid(ply) and ply.sam_get_nwvar and ply:sam_get_nwvar("jailed", false) == true or false
end

function PPAirSupport.IsTabletK9(ply, info)
	if info and info.is_k9 ~= nil then return info.is_k9 == true end
	if PPChar and PPChar.PlayerIsK9 then return PPChar.PlayerIsK9(ply) end

	return ply:GetNWBool("PPChar_IsK9", false)
end

function PPAirSupport.IsStaffTablet(ply)
    if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return false end
    local weapon = ply:GetActiveWeapon()
    if not IsValid(weapon) or weapon:GetClass() ~= "weapon_aas_tablet_staff" or PPAirSupport.IsTabletJailed(ply) then return false end
    return weapon:GetOwner() == ply and (CLIENT or ply:GetWeapon("weapon_aas_tablet_staff") == weapon)
end

local function airSupportDisabled(action)
    local settings = PPAirSupport.TabletSettings
    if not SERVER or not settings or (action ~= "AirTablet" and action ~= "Satellite") then return false end

    return not settings.Enabled("satEnabled")
end

-- Les restrictions par métier concernent les opérateurs sans exemption de camp.
local function matchesOperator(operators, info)
	if operators.medic then return info.is_medic == true end
	local role = operators[info.branch_id]
	if role == true then return true end
	if role == "medic" then return info.is_medic == true end
	local spec = info.specialization_id or info.spec_id or ""
	if istable(role) then return role[spec] == true end

	return role == spec
end

local function identityKeys(info)
	return string.lower(tostring(info.branch_id or "")), string.lower(tostring(info.branch_force or "")),
		string.lower(tostring(info.specialization_id or info.spec_id or "")), string.lower(tostring(info.grade_id or ""))
end

local defaultGradePower = PPAirSupport.GetGradePower
local function gradePower(view, id)
	local get = PPAirSupport.GetGradePower
	if not view or get ~= defaultGradePower or not isstring(id) then return get(id) end
	local value = view.powers[id]
	if value == nil then
		value = get(id)
		view.powers[id] = value
	end

	return value
end

local function characterAccess(ply, action, entityData, ignoreStaffTablet, camp, view)
    if airSupportDisabled(action) then return false, "Appuis aériens désactivés." end
    if not IsValid(ply) then return false, "Joueur invalide." end
	if view then
		if view.staff then return true end
		if view.k9 then return false, "Les K9 ne peuvent pas utiliser la tablette classique." end
		if view.bypass then return true end
	else
		if not ignoreStaffTablet and PPAirSupport.IsStaffTablet(ply) then return true end
		if PPAirSupport.IsTabletK9(ply) then return false, "Les K9 ne peuvent pas utiliser la tablette classique." end
		if PPAirSupport.IsBypass(ply) then return true end
	end

    local rule = PPAirSupport.GetAccessRule(action, entityData)
    if rule.Disabled == true then return false, "Accès désactivé dans la configuration." end

	local info
	if view then info = view.info else info = PPAirSupport.GetCharacterInfo(ply) end
	if not info then return false, "Aucun personnage actif détecté." end
    local settings = PPAirSupport.TabletSettings
    if SERVER and settings and settings.Decide then
        local key = istable(entityData) and entityData.CatalogID and ("item:" .. entityData.CatalogID)
            or action == "Tablet" and "tablet" or (action == "AirTablet" or action == "Satellite") and "air"
        if key then
            local custom, reason = settings.Decide(key, info)
            if custom ~= nil then return custom, reason end
        end
    end
    camp = camp or PPAirSupport.GetSupportCamp(ply)
	local exempt = view and view.campExemption
	if exempt == nil then
		exempt = PPAirSupport.HasCampExemption(ply, camp, info)
		if view then view.campExemption = exempt end
	end
	if exempt then
        if (tonumber(info.id) or 0) <= 0 or info.is_k9 then return false, "Aucun personnage actif détecté." end
        return true
    end

	local operators = istable(entityData) and entityData.Operators
	if operators and not matchesOperator(operators, info) then
		return false, "Votre affectation ne permet pas de demander cet appui."
	end

    local access = AAS_CONFIG.Access
	local branchID, forceID, specID, gradeID
	if view then
		branchID, forceID, specID, gradeID = view.branch, view.force, view.spec, view.grade
	else
		branchID, forceID, specID, gradeID = identityKeys(info)
	end
    local specializationBypass = rule.SpecializationBypassBranches or (access and access.SpecializationBypassBranches)

    if not matchesSet(rule.Branches or rule.branches or rule.BranchWhitelist, branchID, true) then
        return false, "Branche non autorisée."
    end
    if not matchesSet(rule.Forces or rule.forces or rule.ForceWhitelist, forceID, true) then
        return false, "Force non autorisée."
    end
    local requestedSpecs = rule.Specializations or rule.specializations or rule.SpecWhitelist
    if not matchesSet(requestedSpecs,specID,true) and not PPChar.Hierarchy.MedicalRule(info,requestedSpecs,matchesSet)
        and not (info.job_id == "spectre_leader" and PPChar.Hierarchy.LeaderRule(info,requestedSpecs,matchesSet))
        and not matchesSet(specializationBypass, branchID)
        and not matchesSet(rule.SpecializationBypassForces or (access and access.SpecializationBypassForces), forceID) then
        return false, "Spécialisation non autorisée."
    end
    if not matchesSet(rule.Grades or rule.grades or rule.GradeWhitelist, gradeID, true) then
        return false, "Grade non autorisé pour cet appui."
    end

    local missionRule = istable(entityData) and entityData.Access
    local missionGrade = istable(missionRule) and (missionRule.MinGrade or missionRule.min_grade)
    local minGrade = tostring(missionGrade or rule.MinGrade or rule.min_grade or "")
    local gradeExempt = minGrade == "sergent" and not missionGrade
        and (AAS_CONFIG.TabletGradeExemptions or {})[specID] == true
        and PPAirSupport.GetAccessRule(istable(entityData) and entityData.DropType or action) == access.Tablet
    if branchID == "spectre" and (not missionGrade or specID == "spectre_leader" or info.job_id == "spectre_leader") then gradeExempt = true end
    if minGrade ~= "" and not gradeExempt
        and not matchesSet(rule.ForceHierarchyBypass or (access and access.ForceHierarchyBypass), forceID) then
        local requiredPower = gradePower(view, minGrade)
        if requiredPower <= 0 then
            return false, "Accès à cet appui indisponible. Prévenez le staff."
        end

        local currentPower = gradePower(view, info.grade_id)
        if currentPower <= 0 then
            currentPower = tonumber(info.grade_power or 0) or 0
        end
        if currentPower <= 0 then
            currentPower = tonumber(info.grade_order or 0) or 0
        end
        if currentPower <= 0 then
            currentPower = tonumber(info.rank_index or 0) or 0
            if currentPower > 0 and matchesSet(specializationBypass, branchID) then
                currentPower = currentPower + 100
            end
        end
        if currentPower <= 0 then return false, "Grade actif introuvable." end
        if currentPower < requiredPower then
            return false, "Grade insuffisant. Grade minimum requis : " .. string.gsub(minGrade, "_", " ") .. "."
        end
    end

    return true
end

local function hasCharacterAccess(ply, action, entityData, ignoreStaffTablet, camp)
	return characterAccess(ply, action, entityData, ignoreStaffTablet, camp)
end
PPAirSupport.HasCharacterAccess = hasCharacterAccess

-- L’instantané ne vit que pendant cette construction de liste. Les actions et la
-- validation de session repassent toujours par HasCharacterAccess sans instantané.
function PPAirSupport.ReadTabletPermissions(ply, camp)
	local api = PPAirSupport
	local view
	if IsValid(ply) and api.HasCharacterAccess == hasCharacterAccess then
		local staff = api.IsStaffTablet(ply)
		view = {staff = staff, k9 = not staff and api.IsTabletK9(ply), powers = {}}
		view.bypass = staff or not view.k9 and api.IsBypass(ply)
		if not view.bypass and not view.k9 then
			view.info = api.GetCharacterInfo(ply)
			if view.info then view.branch, view.force, view.spec, view.grade = identityKeys(view.info) end
		end
	end

	local function allowed(action, data)
		if view then return characterAccess(ply, action, data, false, camp, view) == true end

		return api.HasCharacterAccess(ply, action, data, false, camp) == true
	end

	local result = {tablet = allowed("Tablet"), air = allowed("AirTablet"), items = {}}
	for _, index in ipairs(api.CatalogIDs or {}) do
		local data = api.CatalogByID[index]
		result.items[index] = allowed(data.DropType or "Action", data)
	end

	-- L’identité est réservée au reste de cette construction, hors du message réseau.
	return result, view and view.info
end

function PPAirSupport.IsFiniteVector(value)
    if not isvector(value) then return false end
    local limit = 1048576
    for _, component in ipairs({ value.x, value.y, value.z }) do
        component = tonumber(component)
        if not component or component ~= component or math.abs(component) > limit then return false end
    end
    return true
end

function PPAirSupport.IsDelivery(entityData)
    return entityData.DropType == "VEHICLE" or entityData.DropType == "MATERIAL"
end

function PPAirSupport.GetDeliveryPrice(immediate, outsideStock)
    return (immediate and AAS_CONFIG.ImmediateDeliveryPrice or 0)
        + (outsideStock and AAS_CONFIG.OutOfStockDeliveryPrice or 0)
end

function PPAirSupport.GetArtillerySpread(entityData, oriented)
    local radius = math.Clamp(tonumber(entityData.StrikeDispersion) or 0, 0, 16000)
    return radius, oriented and radius * 0.5 or radius
end

local function isRegisteredDropClass(className)
    className = tostring(className or "")
    if className == "" then return false end

    if className == "prop_physics" then return true end
    if weapons and weapons.GetStored and istable(weapons.GetStored(className)) then return true end
    if scripted_ents and scripted_ents.GetStored and scripted_ents.GetStored(className) ~= nil then return true end

    if list and list.Get then
        for _, listName in ipairs({ "SpawnableEntities", "Vehicles", "NPC" }) do
            local entries = list.Get(listName)
            if istable(entries) and entries[className] ~= nil then return true end

            for key, entry in pairs(istable(entries) and entries or {}) do
                local registeredClass = istable(entry) and tostring(entry.Class or entry.class or entry.ClassName or "") or ""
                if tostring(key) == className or registeredClass == className then return true end
            end
        end
    end

    return false
end

function PPAirSupport.IsConfiguredClassAvailable(entityData)
    if not istable(entityData) then return false end
    if entityData.RemoteAircraft then
        local tablet = PPAirSupport.AirTablet
        return tablet and tablet.IsAircraftAvailable(entityData) == true or false
    end

    local offensiveType = tostring(entityData.OffensiveType or "")
    if offensiveType == "BOMB" then
        if not entityData.BombClass then return true end
        return isRegisteredDropClass(entityData.BombClass) and isRegisteredDropClass("sw_base_bomb_v3")
    end

    if isRegisteredDropClass(entityData.Class) then return true end
    for _, className in ipairs(istable(entityData.FallbackClasses) and entityData.FallbackClasses or {}) do
        if isRegisteredDropClass(className) then return true end
    end

    return false
end

function PPAirSupport.GetPlayerKey(ply)
    if not IsValid(ply) then return "" end
    local sid64 = tostring(ply:SteamID64() or "")
    if sid64 ~= "" and sid64 ~= "0" then return sid64 end
    local sid = tostring(ply:SteamID() or "")
    if sid ~= "" and sid ~= "NULL" then return sid end
    return "ent:" .. tostring(ply:EntIndex())
end

function PPAirSupport.IsPlayerRestricted(ply)
    if not SERVER then return false end
    if not IsValid(ply) then return false end
    if PPAirSupport.IsTabletJailed(ply) then return true, 0 end
    PPAirSupport.RestrictedPlayers = PPAirSupport.RestrictedPlayers or {}
    local sid = PPAirSupport.GetPlayerKey(ply)
    local data = PPAirSupport.RestrictedPlayers[sid]
    if not data then return false end
    local untilTime = tonumber(data.untilTime or 0) or 0
    if untilTime > 0 and CurTime() >= untilTime then
        PPAirSupport.RestrictedPlayers[sid] = nil
        return false
    end
    return true, untilTime
end

function PPAirSupport.IsGlobalRestricted()
    if not SERVER then return false end
    PPAirSupport.GlobalRestriction = PPAirSupport.GlobalRestriction or { enabled = false, untilTime = 0 }
    local data = PPAirSupport.GlobalRestriction
    if data.enabled ~= true then return false end
    local untilTime = tonumber(data.untilTime or 0) or 0
    if untilTime > 0 and CurTime() >= untilTime then
        data.enabled = false
        data.untilTime = 0
        return false
    end
    return true, untilTime
end

function PPAirSupport.IsTabletJammed(ply)
    return PPGM.EMP.Active(ply) and not PPAirSupport.IsStaffTablet(ply)
end

function PPAirSupport.HasOperationalAccess(ply, action, entityData, ignoreStaffTablet, continuing)
	if PPLimbo and PPLimbo.InDimension(ply) then return false, "Liaison indisponible dans la dimension liminale." end
	if PPAirSupport.IsTabletJailed(ply) then return false, "Tablette indisponible pendant votre détention." end
    if airSupportDisabled(action) then return false, "Appuis aériens désactivés." end
    if not IsValid(ply) then return false, "Joueur invalide." end
    if not continuing and PPAirSupport.IsTabletJammed(ply) then return false, "Liaison tablette brouillée par une IEM." end
    local weapon = ply:GetActiveWeapon()
    if not ignoreStaffTablet and IsValid(weapon) and weapon:GetClass() == "weapon_aas_tablet_staff" then
        if PPAirSupport.IsStaffTablet(ply) then return true end
        return false, "Cette tablette ne vous appartient pas."
    end
    if SERVER then
        local globalRestricted, globalUntil = false, 0
        if PPAirSupport.IsGlobalRestricted then
            globalRestricted, globalUntil = PPAirSupport.IsGlobalRestricted()
        end
        if globalRestricted then
            if globalUntil == 0 then return false, "Tablette désactivée globalement jusqu'au prochain redémarrage/changement de map." end
            return false, "Tablette désactivée globalement encore " .. math.ceil(globalUntil - CurTime()) .. "s."
        end

        local restricted, untilTime = PPAirSupport.IsPlayerRestricted(ply)
        if restricted then
            if untilTime == 0 then return false, "Tablette désactivée jusqu'au prochain redémarrage/changement de map." end
            return false, "Tablette désactivée encore " .. math.ceil(untilTime - CurTime()) .. "s."
        end
    end
    return PPAirSupport.HasCharacterAccess(ply, action, entityData, ignoreStaffTablet)
end

function PPAirSupport.GetEntityDisplayName(entityData)
    if not istable(entityData) then return "Action" end
    return tostring(entityData.Name or entityData.DisplayName or "Appui")
end

function PPAirSupport.GetStockInterval(entityData)
	local delay = entityData and tonumber(entityData.StockDelay)
	if delay and delay > 0 then return delay end

	return math.max(1, tonumber(AAS_CONFIG.StockRegenInterval) or 900)
end

function PPAirSupport.GetEntityStockMax(entityData, camp)
    if not istable(entityData) then return 0 end
    local fields = PPAirSupport.TabletSettings and PPAirSupport.TabletSettings.CampStocks
    local override = fields and tonumber(entityData[fields[camp or "foundation"]])
    if override and override >= 0 then return math.floor(override) end
    local max = tonumber(entityData.StockMax or entityData.Stock or entityData.MaxStock)
    if max then return math.max(0, math.floor(max)) end
    local defaults = AAS_CONFIG.DefaultStocks or {}
    return math.max(0, math.floor(tonumber(defaults[tostring(entityData.DropType or "")] or 1) or 1))
end

function PPAirSupport.GetConfiguredLoadoutLabel(entityData)
    if not istable(entityData) then return "" end
    local loadout = entityData.LVSLoadout
    if loadout == nil then loadout = entityData.VehicleLoadout end
    if loadout == nil then return "" end
    if istable(loadout) then
        return tostring(loadout.Label or loadout.Name or "")
    end
    return ""
end

if SERVER then AddCSLuaFile("pp/air_support/modules/strikes/sh_mission_contract.lua") end
include("pp/air_support/modules/strikes/sh_mission_contract.lua")

end
load()
return true

