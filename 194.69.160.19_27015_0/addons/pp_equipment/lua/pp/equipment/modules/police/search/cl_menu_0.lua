-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/police/search/cl_menu.lua
local S,R=PPFouille,PPFouille.Context
S.ClientState=S.ClientState or {lastLease=0}
local state=S.ClientState
if IsValid(state.frame) then state.frame.PPReplacing=true state.frame:Remove() end
state.frame,state.pending=nil,nil
local function identity(ctx)
    return ctx and R.IsActor(LocalPlayer(),ctx.actor) and R.Resolve(ctx.target)
end
local function nonce()
    local value=R.ClientNonce or 0
    if value>=4294967295 then return end
    R.ClientNonce=value+1 return R.ClientNonce
end
local function request(action,ctx,class)
    if not identity(ctx) then return end
    local value=nonce() if not value then return end
    local outgoing={actor=ctx.actor,target=ctx.target,lease=ctx.lease,nonce=value}
    if R.WriteRequest(action,outgoing,class) then net.SendToServer() return value end
end
local function discard(echo)
    local frame,ctx=state.frame,state.context
    state.frame,state.pending=nil,nil
    if IsValid(frame) then frame.PPReplacing=true frame:Remove() end
    if echo and ctx then request('Close',ctx) end
end
local function current(frame,ctx,weapon,life)
    if state.frame~=frame or not IsValid(frame) or not R.Same(state.context,ctx) then return false end
    local target=identity(ctx) local p=LocalPlayer()
    if not IsValid(target) or not p:Alive() or PPChar.ReadPlayerState(p, "PPChar_NoActiveCharacter", false)
        or PPChar.ReadPlayerState(target, "PPChar_NoActiveCharacter", false) or not IsValid(weapon) or weapon:GetCreationID()~=life
        or weapon:GetClass()~='weapon_pp_fouiller' or p:GetActiveWeapon()~=weapon or weapon:GetOwner()~=p then return false end
    if state.data and state.data.body then
        local body=Entity(state.data.body)
        if not IsValid(body) or body:GetClass()~='prop_ragdoll'
            or p:EyePos():DistToSqr(body:NearestPoint(p:EyePos()))>(S.Config.Range+8)^2 then return false end
    elseif not target:Alive() or p:EyePos():DistToSqr(target:WorldSpaceCenter())>S.Config.Range^2 then return false end
    return not PPLimbo or not isfunction(PPLimbo.CanInteract) or PPLimbo.CanInteract(p,target)
end
local build
build=function(ctx,data)
    local p=LocalPlayer() local weapon=IsValid(p) and p:GetActiveWeapon()
    if not identity(ctx) or not IsValid(weapon) or weapon:GetClass()~='weapon_pp_fouiller' or weapon:GetOwner()~=p then return end
    local life=weapon:GetCreationID() local entries=table.Copy(data.entries) local allowed={}
    for _,entry in ipairs(entries) do
        allowed[entry.class]=not entry.protected
        if entry.name:sub(1,1)=='#' then entry.name=language.GetPhrase(entry.name:sub(2)) end
    end
    if IsValid(state.frame) and R.Same(state.context,ctx) and state.frame.UpdateInspection then
        state.pending,state.allowed,state.data=nil,allowed,table.Copy(data)
        state.frame:UpdateInspection(data.name,entries)
        return
    end
    discard(false)
    state.allowed=allowed
    local frame
    frame=PP.UI.InspectionWindow(data.name,entries,function(class)
        if not current(frame,ctx,weapon,life) or state.pending or not state.allowed[class] then return false end
        local value=request('Remove',ctx,class)
        if not value then return false end
        state.pending={nonce=value,expires=CurTime()+5,frame=frame,context=ctx}
        return true
    end)
    state.frame,state.context,state.data=frame,ctx,table.Copy(data)
    frame.PPSessionID=ctx.lease
    local oldRemove,oldThink=frame.OnRemove,frame.Think
    frame.OnRemove=function(self)
        if state.frame==self then
            state.frame,state.pending=nil,nil
            if not self.PPReplacing then request('Close',ctx) end
        end
        if oldRemove then oldRemove(self) end
    end
    frame.Think=function(self)
        if oldThink then oldThink(self) end
        if state.frame~=self then return end
        if not current(self,ctx,weapon,life) then discard(false)
        elseif state.pending and CurTime()>=state.pending.expires then discard(true) end
    end
end
net.Receive('PPFouille.Open',function(bits)
    local ctx=R.ReadHeader(bits,true)
    if not ctx or not identity(ctx) then return end
    local pending=state.pending
    local initial=ctx.lease>state.lastLease and ctx.nonce==0
    local reply=pending and pending.frame==state.frame and IsValid(state.frame)
        and R.Same(pending.context,ctx) and ctx.nonce==pending.nonce
    if not initial and not reply then return end
    local kind,data=R.ReadOpen(bits,ctx)
    if not kind then return end
    state.lastLease=math.max(state.lastLease,ctx.lease)
    if kind=='snapshot' then build(ctx,data)
    else
        local previous=reply and state.data
        if previous then build(ctx,previous) else discard(false) end
        local p=LocalPlayer() if IsValid(p) then p:ChatPrint(data) end
    end
end)
net.Receive('PPFouille.Close',function(bits)
    local ctx=R.ReadHeader(bits,true)
    if ctx and R.ReadClose(bits,ctx) and R.Same(state.context,ctx) then discard(false) end
end)

