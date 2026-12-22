-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/teams/sh_relations.lua
PPLVSTeams = PPLVSTeams or {}
local T = PPLVSTeams

-- Les valeurs natives 0 et 3 sont des règles spéciales de LVS, jamais des camps ennemis ordinaires.
local numbers = {foundation = 1, gi = 2, liberateurs = 4, cmo = 5, event = 0}
local camps = {[1] = "foundation", [2] = "gi", [4] = "liberateurs", [5] = "cmo"}
function T.Number(camp)
    return numbers[camp] or 0
end

local function playerIdentity(policy, ply)
    if ply:GetNWBool("PPChar_NoActiveCharacter", false) or ply:GetNWBool("PP_CoreStaffNoClipActive", false)
        or PPLVSStaffLock and PPLVSStaffLock.Hidden(ply) then return nil, nil, true end
    local camp = policy.RelationCamp(ply)
    if not camp and CLIENT and ply.lvsGetAITeam then camp = camps[ply:lvsGetAITeam()] end
    return camp, camp == "event" and ply:GetNWBool(policy.Config.HostileTempNW, false), true
end

local function identity(policy, ent)
    if ent:IsPlayer() then return playerIdentity(policy, ent) end
    if ent.LVS and ent.GetAITEAM then
        local driver = ent.GetDriver and ent:GetDriver()
        if IsValid(driver) and driver:IsPlayer() then return playerIdentity(policy, driver) end
        local guard = ent.GetGuardOwner and ent:GetGuardOwner() or ent:GetNWEntity("obl_guard")
        if IsValid(guard) and guard:IsPlayer() then return playerIdentity(policy, guard) end
        local id = ent:GetAITEAM()
        if id == 0 and ent:GetNWBool("PPLVS_Event", false) then return "event" end
        return camps[id]
    end
    if ent:IsNPC() or ent:IsNextBot() then return policy.NPCCamp(ent) end
end

-- nil laisse aux autres addons leurs PNJ, machines et règles de Sandbox.
function T.Relation(viewer, target)
    local policy = PPGM and PPGM.TargetClassification
    if not policy or not policy.RelationCamp or not IsValid(viewer) or not IsValid(target) then return end
    if PPLimbo and PPLimbo.IsSeparated(viewer, target) then return policy.STATUS_NEUTRAL end
    local own, hostileA, characterA = identity(policy, viewer)
    if not own then
        if characterA then return policy.STATUS_NEUTRAL end
        return
    end
    local other, hostileB, characterB = identity(policy, target)
    if not other then
        if characterB then return policy.STATUS_NEUTRAL end
        return
    end
    return policy.CampStatus(own, other, hostileA or hostileB)
end

function T.Hostile(viewer, target)
    local status = T.Relation(viewer, target)
    if status then return status == PPGM.TargetClassification.STATUS_HOSTILE end
end

return true

