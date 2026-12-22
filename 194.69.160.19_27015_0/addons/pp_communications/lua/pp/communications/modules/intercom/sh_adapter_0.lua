-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/intercom/sh_adapter.lua
PPIntercom=PPIntercom or {}
local I=PPIntercom

function I.ProviderReady()
	return I.Ready == true
end

function I.GetConfigOption(key)
	return I.Options[key]
end

function I.IsOfficer(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local C=PP_Core and PP_Core.Critical
    local ranks=PPGM and PPGM.Ranks or MRS
    if not C or not ranks or not isfunction(ranks.IsPlayerRankReady) or not ranks.IsPlayerRankReady(ply) then return false end
    local actor=C.Actor(ply)
    if not actor or actor.character_id<=0 or C.Describe(1,ply,ply).status~="ready" then return false end
    if not PPChar or not isfunction(PPChar.ReadPlayerState) or not isfunction(PPChar.GetPlayerCharacterInfo) then return false end
    local info=PPChar.GetPlayerCharacterInfo(ply)
    return istable(info) and tonumber(info.id)==actor.character_id and PPChar.ReadPlayerState(ply,"PPChar_IsOfficer",false)==true
end

function I.Actor(ply)
    local C=PP_Core and PP_Core.Critical
    local a=C and C.Actor(ply)
    if not C or not C.ValidActor(a) then return end
    return {epoch=a.epoch,user_id=a.user_id,steam_id=a.steam_id,character_id=a.character_id,selection=a.selection}
end

function I.ActorCurrent(ply,actor)
    local C=PP_Core and PP_Core.Critical
    return C and actor and C.SameActor(actor,C.Actor(ply)) or false
end

return true

