-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/arrival/sh_logic.lua
local I = PPCharacterIntro

function I.CleanText(value)

    return string.Trim((tostring(value or ""):gsub("%c", " ")))
end

function I.BuildLines(identity, location, time)
    local branch = I.CleanText(identity.branch_name)
    if branch == "" then branch = I.CleanText(identity.job_name) end
    local operation = I.CleanText(I.Config.Operation)
    if branch ~= "" then operation = operation .. " : " .. branch end
    return {
        I.CleanText(identity.display_name),
        "HEURE : " .. I.CleanText(time),
        "LIEU : " .. I.CleanText(location),
        "OPÉRATION : " .. operation
    }
end

function I.Critical()
    return PP_Core and PP_Core.Critical
end

function I.CopyActor(actor)
    local C=I.Critical()
    if not C or not C.ValidActor(actor) then return end
    return {epoch=actor.epoch,user_id=actor.user_id,steam_id=actor.steam_id,character_id=actor.character_id,selection=actor.selection}
end

function I.ActorCurrent(ply,actor)
    local C=I.Critical()
    return C and IsValid(ply) and C.ValidActor(actor) and actor.user_id==ply:UserID() and actor.steam_id==ply:SteamID64() and C.SameActor(actor,C.Actor(ply)) or false
end

function I.ActorObsolete(actor,current)
    local C=I.Critical()
    if not C or not C.ValidActor(actor) then return true end
    if not current then return false end
    return actor.epoch~=current.epoch or actor.user_id~=current.user_id or actor.steam_id~=current.steam_id
        or actor.selection<current.selection or actor.selection==current.selection and actor.character_id~=current.character_id
end

