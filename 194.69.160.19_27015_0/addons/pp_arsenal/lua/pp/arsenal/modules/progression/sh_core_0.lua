-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/progression/sh_core.lua
PP_ARC9 = PP_ARC9 or {}

local function normalize(value)
    return string.lower(string.Trim(tostring(value or "")))
end

local function tableContainsNormalized(values, wanted)
    if not istable(values) then return false end
    wanted = normalize(wanted)
    if wanted == "" then return false end
    if values[wanted] == true then return true end

    for key, value in pairs(values) do
        if value == true and normalize(key) == wanted then return true end
        if isnumber(key) and normalize(value) == wanted then return true end
    end
    return false
end

local function accessIdentity(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return "", "" end
    local get = PPChar and (CLIENT and PPChar.GetClientIdentity or PPChar.GetPlayerCharacterInfo)
    if get then
        local info = get(ply)
        return normalize(info and PPChar.Hierarchy.ArmorySpecialization(info)), normalize(info and info.branch_id), info
    end
    return normalize(ply:GetNWString("PPChar_Specialization", "")), normalize(ply:GetNWString("PPChar_Branch", ""))
end

function PP_ARC9.GetSpecialization(ply)
    local spec = accessIdentity(ply)
    return spec
end

function PP_ARC9.GetAccessKey(ply)
    local spec, branch = accessIdentity(ply)
    if not IsValid(ply) then return spec end
    return branch .. ":" .. spec .. (ply:GetNWBool("PPChar_IsMedic",false) and "#medical" or "")
end

function PP_ARC9.GetCanonicalAttachment(att)
    att = string.Trim(tostring(att or ""))
    if att == "" then return "" end
    if ARC9 and ARC9.GetAttTable then
        local atttbl = ARC9.GetAttTable(att)
        if istable(atttbl) and isstring(atttbl.InvAtt) and atttbl.InvAtt ~= "" then
            return atttbl.InvAtt
        end
    end
    return att
end

function PP_ARC9.IsSightAttachment(att)
    local canonical = PP_ARC9.GetCanonicalAttachment(att)
    local id = normalize(canonical ~= "" and canonical or att)
    local data = ARC9 and ARC9.GetAttTable and ARC9.GetAttTable(canonical ~= "" and canonical or att) or nil

    if istable(data) then
        if data.RTScope == true or data.Holosight == true or data.Optic == true
            or istable(data.Sights) or istable(data.AdditionalSights) then return true end

        local categories = data.Category
        if not istable(categories) then categories = {categories} end
        for _, category in ipairs(categories) do
            local value = normalize(category)
            if string.find(value, "optic", 1, true)
                or string.find(value, "scope", 1, true)
                or string.find(value, "sight", 1, true) then return true end
        end
    end

    return string.find(id, "optic", 1, true) ~= nil
        or string.find(id, "scope", 1, true) ~= nil
        or string.find(id, "sight", 1, true) ~= nil
        or string.find(id, "reflex", 1, true) ~= nil
        or string.find(id, "holo", 1, true) ~= nil
end

local priceTiers = {}
local function priceTier(id, data, sight)
    if id == "cod2019_ammo_gl_energy" or id == "cod2019_ammo_ubgl_energy" or id == "cod2019_ammo_crossbow_energy" then return "emp" end
    if id:find("_ammo_", 1, true) then return "ammunition" end
    if data.UBGL or id == "cod2019_attach_m203" or id == "cod2019_m4a1_ubgl" then return "launcher" end
    if data.RTScopeFLIR or id:find("thermal", 1, true) then return "thermal" end
    if id:find("sticker", 1, true) or id:find("charm", 1, true) or id:find("camo", 1, true) then
        return "decoration"
    end
    return sight and "sight" or "standard"
end

-- Les règles de série sont indexées une fois par chargement ARC9. Une variante
-- utilisant InvAtt conserve toutes les restrictions de sa licence commune.
local indexedOnly, indexedDefinitions, indexedAttachments
local function resetIndex()
    indexedOnly, indexedDefinitions, indexedAttachments = nil, nil, nil
    priceTiers = {}
end
hook.Add("ARC9_LoadAttachment", "PP_ARC9.RefreshPolicy", resetIndex)
hook.Add("PPArmory.ProgressionChanged", "PP_ARC9.RefreshPolicy", resetIndex)
hook.Add("OnReloaded", "PP_ARC9.RefreshPolicy", resetIndex)

local function onlyRules(cfg, canonical)
    local attachments = ARC9 and ARC9.Attachments
    if not indexedOnly or indexedDefinitions ~= cfg.SpecializationOnly or indexedAttachments ~= attachments then
        local lookup = {}
        for id, specs in pairs(cfg.SpecializationOnly or {}) do
            local key = normalize(PP_ARC9.GetCanonicalAttachment(id))
            if not lookup[key] then lookup[key] = {} end
            local list = lookup[key]
            list[#list + 1] = specs
        end
        indexedOnly, indexedDefinitions, indexedAttachments = lookup, cfg.SpecializationOnly, attachments
    end
    return indexedOnly[normalize(canonical)]
end

-- L’accès de fonction n’est jamais inscrit parmi les licences achetées.
-- Un alias InvAtt et sa licence suivent la même règle effective de l’armurerie.
local function sedative(id)
	return id == "cod2019_ammo_gl_soporifique" or id == "cod2019_ammo_crossbow_soporifique"
end

local function issued(id)
	if sedative(id) then return true end
    local overrides = PP_ARC9.ArmoryOverrides
    local rule = overrides and overrides.attachments and overrides.attachments[id]
    if rule and rule.only ~= nil then return rule.only ~= false end
    return onlyRules(PP_ARC9.Config, id) ~= nil
end

function PP_ARC9.GetAttachmentPrice(att)
    local cfg = PP_ARC9.Config
    local id = PP_ARC9.GetCanonicalAttachment(att)
    if issued(id) then return 0 end
    local data = ARC9 and ARC9.GetAttTable and ARC9.GetAttTable(id)
    local tier = priceTiers[id]
    if not tier or tier.data ~= data then
        local sight = PP_ARC9.IsSightAttachment(id)
        tier = {data = data, key = sight and "SightPrice" or "Price", role = priceTier(id, data or {}, sight)}
        if data then priceTiers[id] = tier end
    end
    local overrides = PP_ARC9.ArmoryOverrides
    local price = overrides and overrides[tier.key]
    if price == nil then price = cfg.LicensePrices[tier.role] or cfg[tier.key] end
    return math.max(0, math.floor((tonumber(price) or cfg.Price) * cfg.PriceMultiplier))
end

local function blacklistContains(values, att, canonical)
    return tableContainsNormalized(values, att) or (canonical ~= att and tableContainsNormalized(values, canonical))
end

function PP_ARC9.GetRestriction(ply, att)
    att = string.Trim(tostring(att or ""))
    if ARC9 and ARC9.IsAttachmentRetired and ARC9.IsAttachmentRetired(att) then return "retired" end
    local canonical = PP_ARC9.GetCanonicalAttachment(att)
    local cfg = PP_ARC9.Config or {}

    local overrides = PP_ARC9.ArmoryOverrides
    local rule = overrides and overrides.attachments and overrides.attachments[canonical]
    local global = rule and rule.global
    if global == true or global == nil and blacklistContains(cfg.GlobalBlacklist, att, canonical) then
        return "global_blacklist"
    end

    local lists = onlyRules(cfg, canonical)
    -- La majorité des pièces n’ont aucune condition de métier.
    if not sedative(canonical) and not rule and not lists and not (cfg.SpecializationBlacklist and next(cfg.SpecializationBlacklist)) then return end
    local specialization, branch, info = accessIdentity(ply)
	if sedative(canonical) then
		local qualified = branch == "beta7"
			or branch == "delta4" and specialization == "delta4_infiltration"
			or branch == "spectre" and (specialization == "spectre_ghost" or specialization == "spectre_spirits")
		if not qualified or not info or info.is_k9 or info.is_temp then return "specialization_only" end
	end
	-- Les Libérateurs utilisent les mêmes identifiants de spécialité que SPECTRE.
	if canonical == "cod2019_ammo_gl_he" then
		if branch == "" or info and info.is_k9 then return "specialization_only" end
		if (specialization == "spectre_sector" or specialization == "spectre_spirits")
			and branch ~= "spectre" then return "specialization_only" end
	end
    local function has(list)
        if tableContainsNormalized(list, specialization) then return true end
        return info and PPChar.Hierarchy.MedicalRule(info, list, tableContainsNormalized)
    end
    if rule and rule.denied then
        if has(rule.denied) then return "specialization_blacklist" end
    else
        for configuredSpec, values in pairs(cfg.SpecializationBlacklist or {}) do
            if normalize(configuredSpec) == specialization and blacklistContains(values, att, canonical) then
                return "specialization_blacklist"
            end
        end
    end

    if rule and rule.only ~= nil then
        if rule.only ~= false and not has(rule.only) then return "specialization_only" end
    else
        local branches = cfg.BranchAlternatives and cfg.BranchAlternatives[canonical]
        if branches and tableContainsNormalized(branches, branch) and not (info and info.is_k9) then return end
        if lists then
            for _, allowedSpecs in ipairs(lists) do
                if not has(allowedSpecs) then return "specialization_only" end
            end
        end
    end

    return nil
end

function PP_ARC9.GetUnlocks(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return {} end
    if SERVER then
        if PP_ARC9.UnlocksReady and not PP_ARC9.UnlocksReady(ply) then return {} end
        return ply.PPARC9Unlocks or {}
    end
    if ply ~= LocalPlayer() then return {} end
    if PP_ARC9.ClientUnlocksReady and not PP_ARC9.ClientUnlocksReady() then return {} end
    return PP_ARC9.ClientUnlocks or {}
end

function PP_ARC9.IsUnlocked(ply, att)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    att = string.Trim(tostring(att or ""))
    if att == "" then return false end

    local id = PP_ARC9.GetCanonicalAttachment(att)
    if issued(id) then return PP_ARC9.GetRestriction(ply, att) == nil end
    return PP_ARC9.GetUnlocks(ply)[id] == true
end

function PP_ARC9.GetAccessState(ply, att)
    local restriction = PP_ARC9.GetRestriction(ply, att)
    if restriction then return "restricted", restriction end
    local id = PP_ARC9.GetCanonicalAttachment(att)
    if issued(id) or PP_ARC9.GetUnlocks(ply)[id] then return "unlocked" end
    return "locked"
end

function PP_ARC9.WriteActorToken(actor)
    net.WriteUInt(2,8)
    net.WriteUInt(actor.character_id,32)
    net.WriteUInt(actor.epoch,32)
    net.WriteUInt(actor.selection,32)
end

function PP_ARC9.ReadActorToken()
    if net.ReadUInt(8)~=2 then return end
    return {character_id=net.ReadUInt(32),epoch=net.ReadUInt(32),selection=net.ReadUInt(32)}
end

function PP_ARC9.ActorTokenMatches(token,actor)
    return token and actor and token.epoch==actor.epoch and token.selection==actor.selection
        and token.character_id==actor.character_id or false
end

function PP_ARC9.GetAttachmentAccess(ply,weapon,att,address)
    local restriction=PP_ARC9.GetRestriction(ply,att)
    if restriction then return "restricted",restriction end
    local definition=IsValid(weapon) and weapons.Get(weapon:GetClass())
    local function factory(current,sources,depth)
        if depth>16 then return false end
        for i,slot in ipairs(current or {}) do
            local source=(sources or {})[i]
            if source then
                if (slot.Address==address or (depth==1 and i==address)) then
                    local default=source.Installed
                    if not default and isstring(source.Integral) then default=source.Integral
                    elseif not default and source.Integral then
                        default=weapon:FirstAttForSlot(source)
                    end
                    return att==default
                end
                local installed=slot.Installed and ARC9.GetAttTable(slot.Installed)
                if installed and factory(slot.SubAttachments,installed.Attachments,depth+1) then return true end
            end
        end
        return false
    end
    if definition and address and factory(weapon.Attachments,definition.Attachments,1) then return "factory" end
    local id = PP_ARC9.GetCanonicalAttachment(att)
    if issued(id) then return "unlocked" end
    local ready=SERVER and PP_ARC9.UnlocksReady or PP_ARC9.ClientUnlocksReady
    if ready and not ready(ply) then return "loading" end
    return PP_ARC9.GetUnlocks(ply)[id] and "unlocked" or "locked"
end

hook.Add("ARC9_Hook_BlockAttachment", "PP_ARC9.RestrictAttachment", function(weapon, data)
    if not IsValid(weapon) or not istable(data) then return nil end
    local owner = weapon:GetOwner()
    if not IsValid(owner) or not owner:IsPlayer() then return nil end
    if PP_ARC9.GetRestriction(owner, data.att) then return false end
    return nil
end)

