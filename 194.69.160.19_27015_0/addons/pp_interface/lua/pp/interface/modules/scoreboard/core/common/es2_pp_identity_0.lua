-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/scoreboard/core/common/es2_pp_identity.lua
escore2.PPIdentity=escore2.PPIdentity or {}
local A=escore2.PPIdentity
A.Revision = A.Revision or 0

function A.Read(ply)
    local C=PP_Core and PP_Core.Critical
    if not IsValid(ply) or not PPChar or not isfunction(PPChar.GetClientIdentity) or not C or not isfunction(C.IsReady) then return end
    local info, actor
    if PPChar.ReadPeerIdentity then
        info, actor = PPChar.ReadPeerIdentity(ply)
    else
        info, actor = PPChar.GetClientIdentity(ply), C.Actor(ply)
    end
    if not actor or not C.IsReady(1,actor) then return end
    if ply==LocalPlayer() then
        local remote=C.RemoteStates and C.RemoteStates[1]
        if remote and (remote.status~="ready" or remote.revision~=C.GetState(1,actor).revision) then return end
    end
    if not istable(info) or info.id~=actor.character_id or info.epoch~=actor.epoch or info.selection~=actor.selection or info.id<=0 then return end
    if PPChar.GetPresentationIdentity then
        local cover = PPChar.GetPresentationIdentity(ply, LocalPlayer(), true)
        if cover then return cover end
    end
    return info
end

function A.Color(ply,fallback)
    fallback=fallback or Color(245,248,250)
    local info = A.Read(ply)
    if info and info.is_disguised then
        local col = info.branch_color or fallback
        return Color(col.r or fallback.r, col.g or fallback.g, col.b or fallback.b, col.a or fallback.a or 255)
    end
    if info and PPChar and isfunction(PPChar.GetPlayerBranchColor) then
        local ok,col=pcall(PPChar.GetPlayerBranchColor,ply,info)
        if ok and (IsColor(col) or istable(col)) then return Color(col.r or fallback.r,col.g or fallback.g,col.b or fallback.b,col.a or fallback.a or 255) end
    end
    return Color(fallback.r,fallback.g,fallback.b,fallback.a or 255)
end

return true

