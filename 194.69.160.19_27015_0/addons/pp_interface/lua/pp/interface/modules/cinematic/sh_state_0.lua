-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/cinematic/sh_state.lua
local I = PPIntroduction

function I.ValidAccount(value)
    return isstring(value) and #value == 17 and value:match("^%d+$") ~= nil
end

function I.Record(value)
    value = istable(value) and value or {}
    return {
        viewed_or_skipped = tonumber(value.viewed_or_skipped) == 1 and 1 or 0,
        incompatible_profile = string.sub(tostring(value.incompatible_profile or ""), 1, 64):gsub("[%c]", "")
    }
end

function I.CanPlay(profiles, capabilities)
    if not profiles or not capabilities then return end
    if profiles.vp9 and capabilities.vp9 and capabilities.efficient then return "vp9" end
    if profiles.vp8 and capabilities.vp8 then return "vp8" end
    if profiles.vp9 and capabilities.vp9 then return "vp9" end
end

function I.HoldProgress(state, down, focused, now)
    if not down or not focused then state.holdStart = nil return 0 end
    state.holdStart = state.holdStart or now
    return math.Clamp((now - state.holdStart) / I.Config.HoldSeconds, 0, 1)
end

-- Un personnage principal passé en FIS a lui aussi commencé comme cadet.
-- Les affectations temporaires de scénario ne sont pas des personnages permanents.
function I.HasCadetHistory(character)
    if not istable(character) or not PPChar or not Aden_DC or not Aden_DC.Branches then return false end
    if PPChar.IsEventCharacter(character) then return false end
    local branch = Aden_DC.Branches[PPChar.GetBranchFromCharacter(character)]
    return branch ~= nil and (branch.force == "FIM" or (branch.kind == "main" and branch.force == "FIS"))
end

function I.HasFIM(characters)
    for _, character in ipairs(characters or {}) do
        if I.HasCadetHistory(character) then return true end
    end
    return false
end

