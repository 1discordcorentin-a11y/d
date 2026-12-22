-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/defcon/sh_functions.lua
function RDV.DEFCON.GetDefcon()
    return tonumber(RDV.DEFCON.CURRENT) or RDV.DEFCON.GetMaxDefcon()
end

function RDV.DEFCON.GetMaxDefcon()
    -- Les scénarios rétablissent le statut de repos via ce point d'entrée.
    -- Ajouter le code 8 ne doit pas remplacer le Code Blanc au démarrage.
    local native, highest = -1, 0
    for id in pairs(RDV.DEFCON.LIST or {}) do
        id = tonumber(id)
        if id and id < 8 then native = math.max(id, native) end
        if id and id > highest then highest = id end
    end
    return native >= 0 and native or highest
end

function RDV.DEFCON.GetLanguage(key, replacements)
    local selected = tostring(RDV.DEFCON.LANG.SELECTED or "fr")
    local language = RDV.DEFCON.LANG.LIST[selected] or {}
    local text = tostring(language[key] or key or "")

    for _, replacement in ipairs(replacements or {}) do
        if replacement.Name and replacement.Replacement ~= nil then
            text = string.Replace(text, tostring(replacement.Name), tostring(replacement.Replacement))
        end
    end

    return text
end

local function characterBranch(ply)
    local job = Aden_DC and Aden_DC.GetJob and (Aden_DC:GetJob(PPChar.ReadPlayerState(ply,"PPChar_Job", "")) or Aden_DC:GetJob(ply:Team()))
    if not job then return end
    local branch = tostring(job.branch_id or "")
    local definition = Aden_DC.Branches and Aden_DC.Branches[branch]
    return job, definition, branch
end

function RDV.DEFCON.CanReceiveAlerts(ply)
    if not IsValid(ply) or not ply:IsPlayer() or PPChar.ReadPlayerState(ply,"PPChar_NoActiveCharacter", false) then return false end
    local job, definition, branch = characterBranch(ply)
    if not job or job.event_temp or job.is_event or job.event or job.isEvent or job.temporary then return false end
    return definition ~= nil and definition.force ~= "GI" and definition.force ~= "CMO" and definition.force ~= "LIB" and branch ~= "event"
end

function RDV.DEFCON.CanChange(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local classification = PPGM and PPGM.TargetClassification
    local camp = classification and classification.PlayerCamp(ply)
    if camp == "gi" or camp == "cmo" or camp == "liberateurs" then return false end
    local _, branch = characterBranch(ply)
    if branch and (branch.force == "GI" or branch.force == "CMO" or branch.force == "LIB") then return false end
    if PPChar.ReadPlayerState(ply,"PPChar_IsOfficer", false) then return true end

    if SERVER then
        if PP_Core and isfunction(PP_Core.IsStaff) then
            local ok, allowed = pcall(PP_Core.IsStaff, ply)
            if ok and allowed == true then return true end
        elseif ply:IsAdmin() or ply:IsSuperAdmin() then
            return true
        end

        if Aden_DC and isfunction(Aden_DC.isAdmin) then
            local ok, allowed = pcall(Aden_DC.isAdmin, Aden_DC, ply)
            if ok and allowed == true then return true end
        end
    elseif ply:IsAdmin() or ply:IsSuperAdmin() then
        return true
    end

    local group = string.lower(tostring(ply:GetUserGroup() or "user"))
    return RDV.DEFCON.CFG.STAFF and RDV.DEFCON.CFG.STAFF[group] == true or false
end

