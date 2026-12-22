-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/view/sh_audio.lua
local V=PP_SquadView
local function readPatch(patch)
    return patch:IsPlaying(),patch:GetSoundLevel(),patch:GetVolume(),patch:GetPitch()
end
local function patchState(patch)
    if not patch then return end
    local ok,playing,level,volume,pitch=pcall(readPatch,patch)
    if not ok then return end
    return {playing=playing,level=level,volume=volume,pitch=pitch}
end
local function stopPatch(patch)
    if patch then pcall(function() patch:Stop() end) end
end
if SERVER then
    AddCSLuaFile("pp/communications/modules/view/sh_audio.lua")
    util.AddNetworkString("PP_SquadView.Loops")
    V.AudioLoops=V.AudioLoops or setmetatable({},{__mode="k"})
    local levelCache,cacheCount={},0
    local function soundLevel(name,level)
        local properties=levelCache[name]
        if properties==nil then
            if cacheCount>=512 then levelCache={} cacheCount=0 end
            properties=sound.GetProperties(name) or false levelCache[name]=properties cacheCount=cacheCount+1
        end
        return tonumber(properties and properties.level) or tonumber(level) or 75
    end
    function V.DefaultSoundRecipients(pos,level)
        local filter=RecipientFilter() filter:AddPAS(pos)

        local attenuation=level>50 and 20/(level-50) or 4
        if level<=0 then return filter end
        local limit=(2000/attenuation)^2
        for _,p in ipairs(filter:GetPlayers()) do
            if p:EyePos():DistToSqr(pos)>limit then filter:RemovePlayer(p) end
        end
        return filter
    end
    local defaultSoundRecipients = V.DefaultSoundRecipients
    local nativeFilter = RecipientFilter
    local nativeFilterInfo = debug.getinfo(nativeFilter,"S")
    local function members(filter)
        local result={}
        for _,p in ipairs(filter:GetPlayers()) do result[p]=true end
        return result
    end
    function V.SoundRecipients(pos,level,filter)
        if not V.FullViews or not next(V.FullViews) then return filter end
        local default=V.DefaultSoundRecipients
        local original=filter or default(pos,level)
        local included=members(original)
        local copy=original
        if filter or default~=defaultSoundRecipients or RecipientFilter~=nativeFilter or nativeFilterInfo.what~="C" then
            copy=RecipientFilter()
            for p in pairs(included) do copy:AddPlayer(p) end
        end
        for observer in pairs(V.FullViews) do
            local target=V.AudioPlayer(observer)
            if IsValid(target) then
                if included[target] and not included[observer] then copy:AddPlayer(observer)
                elseif not included[target] and included[observer] then copy:RemovePlayer(observer) end
            end
        end

        return copy
    end
    local meta=FindMetaTable("Entity")
    if not V.AudioPatches and (V.NativeEntityEmitSound or V.NativeEmitSound or V.NativeCreateSound) then V.LegacyAudioWrappers=true end
    V.AudioPatches=V.AudioPatches or {}
    local function install(slot,owner,key,nativeKey,build)
        if V.AudioPatches[slot] then return end
        local original=owner[key]
        local wrapper=build(original)
        V[nativeKey]=original
        V.AudioPatches[slot]={owner=owner,key=key,original=original,wrapper=wrapper}
        owner[key]=wrapper
    end
    function V.InstallAudioWrappers()
        if V.LegacyAudioWrappers then return false end
        install("entity",meta,"EmitSound","NativeEntityEmitSound",function(original)
            return function(self,name,level,pitch,volume,channel,flags,dsp,filter)
                if not next(V.FullViews or {}) then return original(self,name,level,pitch,volume,channel,flags,dsp,filter) end
                return original(self,name,level,pitch,volume,channel,flags,dsp,V.SoundRecipients(self:GetPos(),soundLevel(name,level),filter))
            end
        end)
        install("global",_G,"EmitSound","NativeEmitSound",function(original)
            return function(name,pos,index,channel,volume,level,flags,pitch,dsp,filter)
                if not next(V.FullViews or {}) then return original(name,pos,index,channel,volume,level,flags,pitch,dsp,filter) end
                return original(name,pos,index,channel,volume,level,flags,pitch,dsp,V.SoundRecipients(pos,soundLevel(name,level),filter))
            end
        end)
        install("patch",_G,"CreateSound","NativeCreateSound",function(original)
            return function(ent,name,filter)
                local patch=original(ent,name,filter)
                local current=patchState(patch)
                if current and IsValid(ent) then
                    V.AudioNextID=(V.AudioNextID or 0)%65535+1
                    V.AudioLoops[patch]={id=V.AudioNextID,entity=ent,name=name,audience=members(filter or V.DefaultSoundRecipients(ent:GetPos(),current.level)),private=filter~=nil}
                end
                return patch
            end
        end)
        return true
    end
    function V.RestoreAudioWrappers()
        local complete=not V.LegacyAudioWrappers
        for slot,row in pairs(V.AudioPatches) do
            if row.owner[row.key]==row.wrapper then row.owner[row.key]=row.original V.AudioPatches[slot]=nil
            else complete=false end
        end
        return complete
    end
    V.InstallAudioWrappers()
    hook.Add("ShutDown","PP.SquadView.AudioWrappers",function()V.RestoreAudioWrappers()end)
    function V.ClearSoundLoops(ply)
        net.Start("PP_SquadView.Loops") net.WriteUInt(0,7) net.Send(ply)
    end
    local function playingSoundLoops()
        local loops={}
        for patch,row in pairs(V.AudioLoops) do
            local current=IsValid(row.entity) and patchState(patch)
            if not current then
                V.AudioLoops[patch]=nil
            elseif current.playing and current.level>0 then
                local level=math.Clamp(current.level,0,511)
                local radius=2000/(level>50 and 20/(level-50) or 4)
                current.row,current.patch,current.level,current.radiusSquared=row,patch,level,radius^2
                loops[#loops+1]=current
            end
        end
        return loops
    end
    local function closestSound(a,b)
        return a.distance<b.distance
    end
    local vectorMeta = FindMetaTable("Vector")
    local distanceSquared = vectorMeta and vectorMeta.DistToSqr
    local getPosition = FindMetaTable("Entity").GetPos
    local nativeDistance = isfunction(distanceSquared) and debug.getinfo(distanceSquared,"S").what=="C"
        and debug.getinfo(getPosition,"S").what=="C"
    local function sharedSoundTargets(views)
        if not nativeDistance then return end
        local first=next(views)
        if not first or not next(views,first) then return end
        local seen,shared={}
        for _,state in pairs(views) do
            local target=state.target
            if target then
                if seen[target] then
                    shared=shared or {}
                    shared[target]=shared[target] or {}
                else seen[target]=true end
            end
        end
        return shared
    end
    function V.SyncSoundLoops()
        local views=V.FullViews or {}
        local sounds,geometries
        for observer,state in pairs(views) do
            local target=V.AudioPlayer(observer)
            if not IsValid(target) then continue end
            if not sounds then
                sounds=playingSoundLoops()
                if #sounds>0 then geometries=sharedSoundTargets(views) end
            end
            local candidates={}
            local eyes
            local geometry=geometries and geometries[target]
            for _,current in ipairs(sounds) do
                local row=current.row
                if not row.audience[observer] and (not row.private or row.audience[target]) then
                    if not eyes then
                        eyes=target:EyePos()
                        if geometry then
                            if not isvector(eyes) or eyes.DistToSqr~=distanceSquared then geometry=nil
                            elseif geometry.x~=eyes.x or geometry.y~=eyes.y or geometry.z~=eyes.z then
                                geometry={x=eyes.x,y=eyes.y,z=eyes.z}
                                geometries[target]=geometry
                            end
                        end
                    end
                    local nearby=geometry and geometry[current]
                    if nearby==nil then
                        if not current.position then
                            local readPosition=row.entity.GetPos
                            current.position=readPosition(row.entity)
                            if geometries then current.nativePosition=readPosition==getPosition end
                        end
                        local distance=eyes:DistToSqr(current.position)
                        nearby=distance<=current.radiusSquared and {sound=current,distance=distance} or false
                        if geometry and current.nativePosition then geometry[current]=nearby end
                    end
                    if nearby then candidates[#candidates+1]=nearby end
                end
            end
            table.sort(candidates,closestSound)
            local active,changes={},{}
            local previous=state.audioLoops or {}
            local snapshot = (state.nextAudioSnapshot or 0) <= CurTime()
            if snapshot then state.nextAudioSnapshot = CurTime() + 4 end

            for i=1,math.min(32,#candidates) do
                local c=candidates[i].sound
                local row=c.row
                if not c.signature then
                    c.index=row.entity:EntIndex()
                    c.volume=math.Round(math.Clamp(c.volume,0,1)*255)
                    c.pitch=math.Clamp(math.Round(c.pitch),0,255)
                    c.signature=c.index..":"..c.volume..":"..c.pitch..":"..c.level
                end
                active[row.id]=c.signature
                if snapshot or previous[row.id]~=c.signature then changes[#changes+1]={id=row.id,c=c} end
            end
            for id in pairs(previous) do if not active[id] then changes[#changes+1]={id=id} end end
            state.audioLoops=active
            if #changes==0 then continue end
            net.Start("PP_SquadView.Loops") net.WriteUInt(#changes,7)
            for _,change in ipairs(changes) do
                net.WriteUInt(change.id,16) net.WriteBool(change.c~=nil)
                if change.c then
                    local c=change.c
                    net.WriteUInt(c.index,13) net.WriteString(c.row.name)
                    net.WriteUInt(c.level,9) net.WriteUInt(c.pitch,8) net.WriteUInt(c.volume,8)
                end
            end
            net.Send(observer)
        end
    end
    timer.Create("PP.SquadView.SoundLoops",.25,0,V.SyncSoundLoops)
    hook.Add("PreCleanupMap","PP.SquadView.AudioCleanup",function()
        V.AudioLoops=setmetatable({},{__mode="k"})
        for observer,state in pairs(V.FullViews or {}) do
            state.audioLoops={}
            if IsValid(observer) then V.ClearSoundLoops(observer) end
        end
    end)
else
    V.LocalAudioLoops=V.LocalAudioLoops or {}
    local function sameActor(a,b)
        local C=PP_Core and PP_Core.Critical
        return C and isfunction(C.SameActor) and C.SameActor(a,b) or false
    end
    local function audioActors(ply,target)
        local observerActor,targetActor=V.Actor(ply),V.Actor(target)
        if observerActor and targetActor then return {observerActor=observerActor,targetActor=targetActor} end
    end
    function V.StopSoundLoops()
        for _,row in pairs(V.LocalAudioLoops) do stopPatch(row.patch) end
        V.LocalAudioLoops={}
        V.LocalAudioActors=nil V.LocalAudioSuspended=nil V.LocalAudioTarget=nil V.PendingAudioUntil=nil
    end
    function V.SuspendSoundLoops(observerActor,targetActor)
        local lease=V.LocalAudioSuspended or V.LocalAudioActors or {observerActor=observerActor,targetActor=targetActor}
        for _,row in pairs(V.LocalAudioLoops) do stopPatch(row.patch) row.patch=nil end
        if not next(V.LocalAudioLoops) or not lease.observerActor or not lease.targetActor then V.StopSoundLoops() return end
        V.LocalAudioSuspended=lease V.LocalAudioActors=nil V.LocalAudioTarget=nil
    end
    net.Receive("PP_SquadView.Loops",function()
        local count=net.ReadUInt(7)
        if count==0 then V.PendingAudioUntil=nil V.StopSoundLoops() return end
        V.PendingAudioUntil=RealTime()+1
        if not V.LocalAudioSuspended then
            local ply=LocalPlayer()
            local target=V.AudioPlayer(ply)
            if target then V.LocalAudioActors=audioActors(ply,target) V.LocalAudioTarget=target end
        end
        for _=1,count do
            local id=net.ReadUInt(16) local active=net.ReadBool()
            local row=V.LocalAudioLoops[id]
            if not active then
                if row then stopPatch(row.patch) end
                V.LocalAudioLoops[id]=nil
            else
                local index=net.ReadUInt(13) local name=net.ReadString()
                local level,pitch,volume=net.ReadUInt(9),net.ReadUInt(8),net.ReadUInt(8)/255
                if row and (row.index~=index or row.name~=name) then stopPatch(row.patch) row=nil end
                row=row or {index=index,name=name}
                row.level,row.pitch,row.volume=level,pitch,volume V.LocalAudioLoops[id]=row
            end
        end
    end)
    hook.Add("Think","PP.SquadView.LocalLoops",function()
        local ply=LocalPlayer()
        if not next(V.LocalAudioLoops) and not V.LocalAudioSuspended then return end
        local target=V.AudioPlayer(ply)
        local suspended=V.LocalAudioSuspended
        if suspended then
            if not IsValid(ply) or not ply:GetNW2Bool("PP_SquadView.Fullscreen",false) or not sameActor(suspended.observerActor,V.Actor(ply)) then V.StopSoundLoops() return end
            local selected=ply:GetNW2Entity("PP_SquadView.Target")
            if IsValid(selected) then
                if selected:UserID()~=suspended.targetActor.user_id or selected:SteamID64()~=suspended.targetActor.steam_id then V.StopSoundLoops() return end
                local current=V.Actor(selected)
                if current and not sameActor(suspended.targetActor,current) then V.StopSoundLoops() return end
            end
            if not target then return end
            if not sameActor(suspended.targetActor,V.Actor(target)) then V.StopSoundLoops() return end
            V.LocalAudioActors=suspended V.LocalAudioSuspended=nil
        end
        if not target then
            if (V.PendingAudioUntil or 0)<=RealTime() and next(V.LocalAudioLoops) then V.StopSoundLoops() end
            return
        end
        if (V.NextLoopUpdate or 0)>RealTime() then return end
        V.NextLoopUpdate=RealTime()+.25
        V.LocalAudioActors=audioActors(ply,target) V.LocalAudioTarget=target
        for _,row in pairs(V.LocalAudioLoops) do
            local ent=Entity(row.index)
            if not IsValid(ent) then stopPatch(row.patch) row.patch=nil continue end
            local ok=pcall(function()
                if row.patch and not row.patch:IsPlaying() then row.patch = nil end
                if not row.patch then row.patch=CreateSound(ent,row.name) if row.patch then row.patch:PlayEx(row.volume,row.pitch) end end
                if row.patch then row.patch:SetSoundLevel(row.level) row.patch:ChangeVolume(row.volume,.2) row.patch:ChangePitch(row.pitch,.2) end
            end)
            if not ok then stopPatch(row.patch) row.patch=nil end
        end
    end)
    hook.Add("PreCleanupMap","PP.SquadView.AudioCleanup",V.StopSoundLoops)
    hook.Add("ShutDown","PP.SquadView.AudioShutdown",V.StopSoundLoops)
end

