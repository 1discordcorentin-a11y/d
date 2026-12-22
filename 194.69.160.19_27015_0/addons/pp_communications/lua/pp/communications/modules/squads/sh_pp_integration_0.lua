-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/squads/sh_pp_integration.lua
local project = include("darkrp/gamemode/core/bootstrap.lua")
if SERVER then include("darkrp/gamemode/core/permissions/sh_legacy_provider.lua")(project) end
project.RequirePhase("permissions")
project.RequirePhase("radio_policy")
local PP = PPGM.RadioPolicy

-- Only optimize the supplied policy. Addons replacing these methods keep the
-- original predicate path instead of silently inheriting different rules.
local canonical = {}
for _, name in ipairs({
    "IsSameSubSquad", "IsSquadPlayer", "GetDefaultAssignment", "IsSharedSubSquad",
    "IsInterestPlayer", "IsInterestSubSquad", "GetPlayerForce", "GetRadioBranch", "IsRadioPlayer"
}) do canonical[name] = PP[name] end
local state, readState = PPChar, PPChar.ReadPlayerState
local absentAssignment = {}
local entityMeta = SERVER and FindMetaTable("Entity")
local nativeGetString = entityMeta and entityMeta.GetNWString
local nativeGetBool = entityMeta and entityMeta.GetNWBool
local readerDefinition = nativeGetString and debug.getinfo(readState, "S")
local lazyAssignment = readerDefinition and readerDefinition.source
    and readerDefinition.source:match("/characters/shared/sh_player_state%.lua$") ~= nil
-- A predicate replaced before this addon loaded is also an override. A wrapper
-- (including a profiler wrapper) falls back safely to the authoritative method.
local definition = debug.getinfo(PP.IsSameSubSquad, "S")
local nativePredicate = definition and definition.source
    and definition.source:match("/core/communications/sh_radio_policy%.lua$") ~= nil
local function isIdentityMethod(method)
    local info = debug.getinfo(method, "S")
    return info and info.source and info.source:match("/core/communications/sh_radio_identity%.lua$") ~= nil
end
local filterAssignmentFirst = lazyAssignment and nativeGetBool
    and isIdentityMethod(PP.IsSquadPlayer) and isIdentityMethod(PP.GetPlayerForce)
local function canonicalPolicy(self)
    if not nativePredicate or self ~= PP or PPChar ~= state or PPChar.ReadPlayerState ~= readState then return false end
    for name, original in pairs(canonical) do
        if self[name] ~= original then return false end
    end
    return true
end

local function readAssignment(self, ply)
    if lazyAssignment and ply.GetNWString == nativeGetString
        and PPChar == state and PPChar.ReadPlayerState == readState then
        local value = readState(ply, "PP_SubSquad", absentAssignment)
        if value ~= absentAssignment then return value end
        return self:GetDefaultAssignment(ply)
    end
    return PPChar.ReadPlayerState(ply, "PP_SubSquad", self:GetDefaultAssignment(ply))
end

-- The observer's policy is invariant during one synchronous query: calculate
-- it once, not once for every other player on the server.
local function allowsBranchQuery(self, ply, assignment, interest)
    if interest == nil then interest = self:IsInterestPlayer(ply) end
    return interest and self:IsInterestSubSquad(assignment) or not interest and assignment == self.GlobalMode
end

local function queryFor(self, ply)
    if not self:IsSquadPlayer(ply) then return end
    local assignment = readAssignment(self, ply)
    if self:IsSharedSubSquad(assignment) then
        local force = self:GetPlayerForce(ply)
        if force == "FIM" or force == "FIS" then return {assignment = assignment, shared = true} end
        return
    end
    if not allowsBranchQuery(self, ply, assignment) then return end
    local branch = self:GetRadioBranch(ply)
    if branch ~= "" then return {assignment = assignment, branch = branch} end
end

local nativeSquadPlayer = isIdentityMethod(PP.IsSquadPlayer) and PP.IsSquadPlayer
local readCandidate = isfunction(PP.ReadSquadCandidate) and isIdentityMethod(PP.ReadSquadCandidate) and PP.ReadSquadCandidate

local function squadEligibility(self, member)
    return (self:IsSquadPlayer(member))
end

local function squadEligibilityWithForce(self, member)
    local test = self.IsSquadPlayer
    if test == nativeSquadPlayer then return test(self, member, true) end
    return (test(self, member))
end

local function memberInAssignment(self, member, assignment, eligibility)
    if filterAssignmentFirst and member.GetNWString == nativeGetString and member.GetNWBool == nativeGetBool then
        local value = readState(member, "PP_SubSquad", absentAssignment)
        if value ~= absentAssignment then
            if value ~= assignment then return false end
            return eligibility(self, member)
        end
        local eligible, force = eligibility(self, member)
        return eligible and self:GetDefaultAssignment(member) == assignment, force
    end
    local eligible, force = eligibility(self, member)
    return eligible and readAssignment(self, member) == assignment, force
end

function PP:GetSubSquadMembers(ply, markerUsers)
    if not IsValid(ply) or not ply:IsPlayer() then return {} end
    local recipients = {}
    if not canonicalPolicy(self) then
        for _, member in player.Iterator() do
            if self:IsSameSubSquad(ply, member) then recipients[#recipients + 1] = member end
        end
        return recipients
    end

    local query = queryFor(self, ply)
    if not query then return recipients end
    local eligibility = squadEligibility
    if query.shared then
        eligibility = squadEligibilityWithForce
    elseif self.IsSquadPlayer == nativeSquadPlayer then
        eligibility = nativeSquadPlayer
    end
    for _, member in player.Iterator() do
        if CLIENT and markerUsers and not markerUsers[member:UserID()] then continue end
        local eligible, assignment, force, branch
        if CLIENT and readCandidate and self.ReadSquadCandidate == readCandidate then
            eligible, assignment, force, branch = readCandidate(self, member)
        end
        if eligible == nil then
            eligible, force = memberInAssignment(self, member, query.assignment, eligibility)
        elseif assignment ~= query.assignment then
            eligible = false
        end
        if eligible then
            local matches
            if query.shared then
                force = force or self:GetPlayerForce(member)
                matches = force == "FIM" or force == "FIS"
            else
                matches = (branch or self:GetRadioBranch(member)) == query.branch
            end
            if matches then recipients[#recipients + 1] = member end
        end
    end
    return recipients
end
local getMembers = PP.GetSubSquadMembers

function PP:HasSubSquadMember(ply, member)
    if self.GetSubSquadMembers == getMembers and canonicalPolicy(self) then
        return self:IsSameSubSquad(ply, member)
    end
    for _, candidate in ipairs(self:GetSubSquadMembers(ply)) do
        if candidate == member then return true end
    end
    return false
end

-- A short-lived index for ONE synchronous publication. Its arrays are read-only
-- and retain player.GetAll() order. Never keep this function across ticks: live
-- identity, assignment and visibility checks must run again before network send.
local function supportsSharedCandidates(self)
    return self.GetSubSquadMembers == getMembers and canonicalPolicy(self)
end

function PP:BuildSubSquadCandidateIndex(players)
    if not supportsSharedCandidates(self) then return end
    local byAssignment, groups = {}, {}
    for _, member in ipairs(players) do
        local group
        local eligible, assignment, force, branch, interest
        if readCandidate and self.ReadSquadCandidate == readCandidate then
            eligible, assignment, force, branch, interest = readCandidate(self, member)
        end
        if eligible == nil then eligible = self:IsSquadPlayer(member) end
        if eligible then
            assignment = assignment or readAssignment(self, member)
            local bucket = byAssignment[assignment]
            if not bucket then bucket = {shared = {}, branches = {}} byAssignment[assignment] = bucket end
            if self:IsSharedSubSquad(assignment) then
                force = force or self:GetPlayerForce(member)
                if force == "FIM" or force == "FIS" then
                    group = bucket.shared
                    group[#group + 1] = member
                end
            else
                branch = branch or self:GetRadioBranch(member)
                if branch ~= "" then
                    local members = bucket.branches[branch]
                    if not members then members = {} bucket.branches[branch] = members end
                    members[#members + 1] = member
                    if allowsBranchQuery(self, member, assignment, interest) then group = members end
                end
            end
        end
        groups[member] = group or false
    end
    return function(ply)
        local group = groups[ply]
        if group ~= nil then return group or {} end
        local query = queryFor(self, ply)
        if not query then return {} end
        local bucket = byAssignment[query.assignment]
        if not bucket then return {} end
        return (query.shared and bucket.shared or bucket.branches[query.branch]) or {}
    end, supportsSharedCandidates
end

