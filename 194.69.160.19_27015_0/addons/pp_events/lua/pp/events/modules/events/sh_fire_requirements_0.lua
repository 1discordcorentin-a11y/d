-- oink.industries
-- lua source: addons/pp_events/lua/pp/events/modules/events/sh_fire_requirements.lua
local ME = PPMiniEvents

function ME.IncidentParticipantAvailable(ply)
    if not ME.IncidentPlayerReady(ply) or ply:IsBot() or ply:GetNW2Bool("PP_AFK", false) then return false end
    local afk = PP and PP.AFK
    local last = tonumber(ply.PP_AFKLastActivity)
    if SERVER and afk and last and CurTime() - last >= (tonumber(afk.IdleDelay) or 300) then return false end
    return true
end

function ME.GetFireRequirementChoices()
    local choices, seen = {}, {}
    for _, branch in ipairs(Aden_DC and Aden_DC.Branches or {}) do
        local key = "branch:" .. tostring(branch.id)
        if not seen[key] then
            seen[key] = true
            choices[#choices + 1] = {key = key, label = "Branche : " .. tostring(branch.name or branch.id)}
        end
    end
    for _, job in ipairs(Aden_DC and Aden_DC.JobList or {}) do
        if not job.event_temp then
            local key = "job:" .. tostring(job.id)
            if not seen[key] then
                seen[key] = true
                choices[#choices + 1] = {key = key, label = "Spécialisation : " .. tostring(job.name or job.id)}
            end
        end
    end
    table.sort(choices, function(a, b) return a.label < b.label end)
    return choices
end

function ME.NormalizeFireRequirements(value, mode, validate)
    if value == nil or value == "" then value = {} end
    if isstring(value) then
        if #value > 4096 then return nil, "Sélection trop longue." end
        value = string.Explode(",", value, false)
    elseif istable(value) and value.selections ~= nil then
        mode = value.mode
        value = value.selections
    end
    if not istable(value) then return nil, "Conditions d'incendie invalides." end
    mode = mode or "any"
    if mode ~= "any" and mode ~= "all" then return nil, "Mode de présence invalide." end
    local allowed = {}
    if validate then
        for _, choice in ipairs(ME.GetFireRequirementChoices()) do allowed[choice.key] = true end
    end
    local rule, seen, count = {mode = mode, selections = {}}, {}, 0
    for key, item in pairs(value) do
        count = count + 1
        if count > 128 or not isnumber(key) or key % 1 ~= 0 or key < 1 or key > 128
            or not isstring(item) then return nil, "Sélection de présence invalide." end
        item = string.Trim(item)
        local kind, id = item:match("^(%a+):([%w_%-]+)$")
        if (kind ~= "branch" and kind ~= "job") or #item > 96 then return nil, "Branche ou spécialisation invalide." end
        if validate and not allowed[item] then return nil, "Branche ou spécialisation inconnue : " .. id end
        if not seen[item] then
            seen[item] = true
            rule.selections[#rule.selections + 1] = item
        end
    end
    table.sort(rule.selections)
    return rule
end

function ME.FireRequirementsMet(value)
    local rule = ME.NormalizeFireRequirements(value)
    if not rule then return false end
    if #rule.selections == 0 then return true end
    local present = {}
    for _, ply in ipairs(player.GetHumans()) do
        if ME.IncidentParticipantAvailable(ply) then
            local info = PPChar and PPChar.GetPlayerCharacterInfo and PPChar.GetPlayerCharacterInfo(ply)
            local job = Aden_DC and Aden_DC.GetJob and Aden_DC:GetJob(ply:Team())
            local branch = tostring(info and info.branch_id or job and job.branch_id or "")
            local id = tostring(info and info.job_id or job and job.id or "")
            present["branch:" .. branch] = true
            present["job:" .. id] = true
        end
    end
    for _, selection in ipairs(rule.selections) do
        if rule.mode == "any" and present[selection] then return true end
        if rule.mode == "all" and not present[selection] then return false end
    end
    return rule.mode == "all"
end

