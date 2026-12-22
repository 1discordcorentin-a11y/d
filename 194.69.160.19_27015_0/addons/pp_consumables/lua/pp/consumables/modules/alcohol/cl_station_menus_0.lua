-- oink.industries
-- lua source: addons/pp_consumables/lua/pp/consumables/modules/alcohol/cl_station_menus.lua
local A=PPAlcohol
local C=PP_Core.Critical
local pending,opened
local timerName="PPAlcohol.StationMenuWait"

local function clearPending()
    pending=nil
    timer.Remove(timerName)
end
local function closeOpened()
    local current=opened
    opened=nil
    if current and IsValid(current.frame) then current.frame:Close() end
end
local function tryOpen()
    local request=pending
    if not request then return end
    local ply=LocalPlayer()
    if not IsValid(ply) or not IsValid(request.ent) or RealTime()>=request.expires then clearPending() return end
    local actor=C.Actor(ply)
    if actor and (actor.user_id~=request.actor.user_id or actor.steam_id~=request.actor.steam_id
        or actor.epoch==request.actor.epoch and (actor.selection>request.actor.selection
            or actor.selection==request.actor.selection and actor.character_id~=request.actor.character_id)) then
        clearPending()
        return
    end
    if not C.SameActor(actor,request.actor) or not C.IsReady(1,request.actor) then return end
    local state=C.GetState(1,request.actor)
    if not C.UInt(state.revision) or state.revision<request.revision or not request.allowed(ply,request.ent) then return end
    clearPending()
    closeOpened()
    local frame=request.show(request.ent)
    if not IsValid(frame) then return end
    opened={frame=frame,ent=request.ent,actor=request.actor}
    local previous=frame.OnRemove
    frame.OnRemove=function(panel)
        if opened and opened.frame==panel then opened=nil end
        if previous then previous(panel) end
    end
end

function A.QueueStationMenu(ent,actor,revision,allowed,show)
    clearPending()
    local ply=LocalPlayer()
    if not IsValid(ply) or not IsValid(ent) or not C.ValidActor(actor) or not C.UInt(revision)
        or actor.user_id~=ply:UserID() or actor.steam_id~=ply:SteamID64()
        or not isfunction(allowed) or not isfunction(show) then return false end
    local request={ent=ent,actor=table.Copy(actor),revision=revision,allowed=allowed,show=show,expires=RealTime()+5}
    pending=request
    timer.Create(timerName,5,1,function() if pending==request then clearPending() end end)
    tryOpen()
    return true
end

hook.Add("PP_Critical_ActorChanged","PPAlcohol.StationMenuActor",function(ply,actor)
    if ply~=LocalPlayer() then return end
    if opened and not C.SameActor(opened.actor,actor) then closeOpened() end
    tryOpen()
end)
hook.Add("PP_Critical_Applied","PPAlcohol.StationMenuIdentity",function(component,actor)
    if pending and (component==1 or component==2) and C.SameActor(actor,pending.actor) then tryOpen() end
end)
hook.Add("EntityRemoved","PPAlcohol.StationMenuRemoved",function(ent)
    if pending and pending.ent==ent then clearPending() end
    if opened and opened.ent==ent then closeOpened() end
end)

