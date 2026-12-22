-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/armory/sh_access.lua
return function(CONFIG)
local function ppArmoryIsTable(value)
    return istable and istable(value) or type(value) == "table"
end

local function ppArmoryTrim(value)
    value = tostring(value or "")
    if string.Trim then return string.Trim(value) end
    return string.gsub(value, "^%s*(.-)%s*$", "%1")
end

local function ppArmoryListContains(list, expected)
    expected = tostring(expected or "")
    if expected == "" then return false end
    if not ppArmoryIsTable(list) then
        return tostring(list or "") == expected
    end

    for _, value in pairs(list) do
        if tostring(value or "") == expected then return true end
    end
    return false
end

local function ppArmoryHasRequiredValue(requirement, actual)
    if requirement == nil or requirement == false or requirement == "" then return true end
    actual = tostring(actual or "")
    if actual == "" then return false end
    return ppArmoryListContains(requirement, actual)
end

local function ppArmoryGetCharacterInfo(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return {} end

    if PPChar and PPChar.GetPlayerCharacterInfo then
        local ok, data = pcall(PPChar.GetPlayerCharacterInfo, ply)
        if ok and ppArmoryIsTable(data) then return data end
    end

    -- Les anciennes NWVars peuvent encore désigner la spécialisation précédente.
    if SERVER then return {} end

    local branchID = tostring(ply:GetNWString("PPChar_Branch", "") or "")
    local tempJobID = tostring(ply:GetNWString("PPChar_TempJob", "") or "")
    local jobID = tostring(ply:GetNWString("PPChar_Job", "") or "")
    if jobID == "" then jobID = tempJobID ~= "" and tempJobID or branchID end
    local displayName = tostring(ply:GetNWString("PPChar_DisplayName", "") or "")
    if displayName == "" then displayName = ply:Nick() end

    return {
        id = tonumber(ply:GetNWInt("PPChar_CharacterID", 0) or 0) or 0,
        branch_id = branchID,
        specialization_id = tostring(ply:GetNWString("PPChar_Specialization", "") or ""),
        grade_id = tostring(ply:GetNWString("PPChar_Grade", "") or ""),
        char_type = tostring(ply:GetNWString("PPChar_Type", "") or ""),
        temp_job_id = tempJobID,
		is_temp = ply:GetNWBool("PPChar_IsTemp", false),
        job_id = jobID,
        is_k9 = ply:GetNWBool("PPChar_IsK9", false) == true or branchID == "k9" or tempJobID == "k9" or tostring(ply:GetNWString("PPChar_Specialization", "") or "") == "k9",
        display_name = displayName
    }
end

local function ppArmoryAccessRuleAllowed(rule, charInfo)

    local branch = tostring(charInfo.branch_id or "")
    local function branchMatches(requirement)
        return ppArmoryHasRequiredValue(requirement, branch)
    end
    if rule == nil or rule == false then return true end
    if rule == true then return true end
    if isstring and isstring(rule) then
        rule = ppArmoryTrim(rule)
        if rule == "" or rule == "*" or string.lower(rule) == "free" then return true end
        return branchMatches(rule)
    end
    if not ppArmoryIsTable(rule) then return true end
    if rule.free == true then return true end

    local spec = tostring(PPChar.Hierarchy.ArmorySpecialization(charInfo))
    local grade = tostring(charInfo.grade_id or "")
    local charType = tostring(charInfo.char_type or "")
    local tempJob = tostring(charInfo.temp_job_id or "")
    local jobID = tostring(charInfo.job_id or "")
	if tempJob == "" and charType ~= "session" and (charInfo.is_temp == true or charType == "temp") then
		tempJob = jobID
	end
    if jobID == "" then jobID = tempJob ~= "" and tempJob or branch end
    local isK9 = charInfo.is_k9 == true or branch == "k9" or spec == "k9" or tempJob == "k9" or jobID == "k9"

    local branchReq = rule.branch or rule.branches or rule.branch_id or rule.branchID
    local specReq = rule.specialization or rule.specializations or rule.spec or rule.spec_id or rule.specID
    local gradeReq = rule.grade or rule.grades or rule.grade_id or rule.gradeID
    local typeReq = rule.char_type or rule.char_types or rule.character_type or rule.character_types
    local tempJobReq = rule.temp_job_id or rule.temp_job_ids or rule.temp_job or rule.temp_jobs
    local jobReq = rule.job_id or rule.job_ids or rule.job or rule.jobs

    if not branchMatches(branchReq) then return false end
    if not ppArmoryHasRequiredValue(specReq, spec)
        and not PPChar.Hierarchy.MedicalRule(charInfo,specReq,ppArmoryHasRequiredValue)
        and not (jobID == "spectre_leader" and PPChar.Hierarchy.LeaderRule(charInfo,specReq,ppArmoryHasRequiredValue)) then return false end
    if not ppArmoryHasRequiredValue(gradeReq, grade) then return false end
    if not ppArmoryHasRequiredValue(typeReq, charType) then return false end
    if not ppArmoryHasRequiredValue(tempJobReq, tempJob) then return false end
    local fieldJob = jobID == "spectre_leader" and PPChar.Hierarchy.FieldJobID(charInfo) or jobID
    if not ppArmoryHasRequiredValue(jobReq, jobID)
        and (jobID == fieldJob or not ppArmoryHasRequiredValue(jobReq, fieldJob)) then return false end

    if rule.is_k9 ~= nil and isK9 ~= (rule.is_k9 == true) then return false end
    if ppArmoryListContains(rule.not_branches, branch) then return false end
    if ppArmoryIsTable(rule.not_specializations) and (ppArmoryListContains(rule.not_specializations,spec)
        or (jobID == "spectre_leader" and PPChar.Hierarchy.LeaderRule(charInfo,rule.not_specializations,ppArmoryListContains))
        or PPChar.Hierarchy.MedicalRule(charInfo,rule.not_specializations,ppArmoryListContains)) then return false end
	if ppArmoryListContains(rule.not_grades, grade) then return false end
	if ppArmoryListContains(rule.not_char_types, charType) then return false end
    if ppArmoryIsTable(rule.not_temp_jobs) and ppArmoryListContains(rule.not_temp_jobs, tempJob) then return false end
    if ppArmoryIsTable(rule.not_jobs) and (ppArmoryListContains(rule.not_jobs, jobID)
        or jobID ~= fieldJob and ppArmoryListContains(rule.not_jobs, fieldJob)) then return false end

    return true
end

local function ppArmoryAccessAllowed(access, charInfo)
    if access == nil or access == false then return true end
    if access == true then return true end
    if not ppArmoryIsTable(access) then return ppArmoryAccessRuleAllowed(access, charInfo) end
    if access.free == true then return true end

    if ppArmoryIsTable(access.any) then
        for _, rule in ipairs(access.any) do
            if ppArmoryAccessRuleAllowed(rule, charInfo) then return true end
        end
        return false
    end

    if ppArmoryIsTable(access.all) then
        for _, rule in ipairs(access.all) do
            if not ppArmoryAccessRuleAllowed(rule, charInfo) then return false end
        end
        return true
    end

    return ppArmoryAccessRuleAllowed(access, charInfo)
end

local function ppArmoryIsAccessBlocked(ply, charInfo)
	if PPLimbo and PPLimbo.InDimension(ply) then return true, "Armurerie hors de portée dans cette dimension." end
    charInfo = charInfo or ppArmoryGetCharacterInfo(ply)

    if SERVER and ((tonumber(charInfo.id) or 0) <= 0 or not charInfo.job_id or charInfo.job_id == "") then
        return true, "Personnage en cours de synchronisation."
    end

    if PPChar and PPChar.PlayerIsK9 and IsValid(ply) then
        local ok, isK9 = pcall(PPChar.PlayerIsK9, ply)
        if ok and isK9 == true then
            return true, "Accès armurerie interdit aux K9."
        end
    end

    if PPChar.PlayerIsCadet(ply,charInfo) then return true,"Validez la formation de cadet pour accéder à l’armurerie." end
    for _, rule in ipairs(CONFIG.AccessBlacklist or {}) do
        if ppArmoryAccessRuleAllowed(rule, charInfo) then
            return true, tostring(rule.reason or "Accès armurerie interdit pour ce personnage.")
        end
    end

    return false, nil
end

local function ppArmoryGetCategory(catKey)
    local cat = CONFIG.Categories[tostring(catKey or "")]
    if not cat then return nil end
    return cat
end

local function ppArmoryGetItems(catKey)
    return CONFIG.Items[tostring(catKey or "")] or {}
end

local function ppArmoryFindItem(catKey, class)
    class = tostring(class or "")
    if class == "" then return nil end
    for _, item in ipairs(ppArmoryGetItems(catKey)) do
        if tostring(item.class or "") == class then return item end
    end
    return nil
end

local function ppArmoryGetKind(catKey)
    local cat = ppArmoryGetCategory(catKey)
    return tostring((cat and cat.kind) or (catKey == "equipment" and "equipment" or "weapon"))
end

local function ppArmoryIsEntityEquipment(item)
    return istable(item) and string.lower(tostring(item.equipment_type or "")) == "entity"
end

local function ppArmoryGetEntitySlot(item)
    local slot = string.Trim(tostring(item and item.slot or ""))
    return slot ~= "" and slot or "utility_pack"
end

local function ppArmoryCanAccessItem(ply, catKey, item, charInfo)
    local cat = ppArmoryGetCategory(catKey)
    if not cat or not item or cat.enabled == false or item.enabled == false then return false end
    charInfo = charInfo or ppArmoryGetCharacterInfo(ply)
    if ppArmoryIsAccessBlocked(ply, charInfo) then return false end
    if not ppArmoryAccessAllowed(cat.access, charInfo) then return false end
    if not ppArmoryAccessAllowed(item.access, charInfo) then return false end
    return true
end

local function ppArmoryFormatPrice(price)
    price = math.max(0, math.floor(tonumber(price or 0) or 0))
    if price <= 0 then return "GRATUIT" end
    return string.Comma(price, " ") .. " " .. CONFIG.CurrencyShort
end

return {

    CONFIG = CONFIG,
    ppArmoryIsTable = ppArmoryIsTable,
    ppArmoryTrim = ppArmoryTrim,
    ppArmoryListContains = ppArmoryListContains,
    ppArmoryHasRequiredValue = ppArmoryHasRequiredValue,
    ppArmoryGetCharacterInfo = ppArmoryGetCharacterInfo,
    ppArmoryAccessRuleAllowed = ppArmoryAccessRuleAllowed,
    ppArmoryAccessAllowed = ppArmoryAccessAllowed,
    ppArmoryIsAccessBlocked = ppArmoryIsAccessBlocked,
    ppArmoryGetCategory = ppArmoryGetCategory,
    ppArmoryGetItems = ppArmoryGetItems,
    ppArmoryFindItem = ppArmoryFindItem,
    ppArmoryGetKind = ppArmoryGetKind,
    ppArmoryIsEntityEquipment = ppArmoryIsEntityEquipment,
    ppArmoryGetEntitySlot = ppArmoryGetEntitySlot,
    ppArmoryCanAccessItem = ppArmoryCanAccessItem,
    ppArmoryFormatPrice = ppArmoryFormatPrice
}
end

