-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/rappel/cl_settings_access.lua
return function(E)
    local A={}
    local pending
    function A.Cancel()
        if pending and pending.timer then E.disarm(pending.timer) end
        pending=nil
    end
    function A.Request(ply,channel,value)
        A.Cancel()
        local actor=E.actor(ply)
        if not actor then return false end
        local nonce=E.nonce()
        if not nonce then return false end
        local request={ply=ply,actor=actor,nonce=nonce,channel=channel,value=value,expires=E.now()+5}
        pending=request
        local ok,sent=pcall(E.request,{actor=actor,nonce=nonce})
        if not ok or sent~=true then A.Cancel() return false end
        request.timer=E.arm(5,function() if pending==request then A.Cancel() end end)
        return true
    end
    function A.Receive(ctx,allowed)
        local request=pending
        if not request or not ctx or ctx.nonce~=request.nonce then return false end
        A.Cancel()
        if allowed~=true or E.now()>=request.expires or not E.same(request.ply,request.actor)
            or not E.same(request.ply,ctx.actor) then return false end
        return E.apply(request.ply,request.channel,request.value)==true
    end
    return A
end

