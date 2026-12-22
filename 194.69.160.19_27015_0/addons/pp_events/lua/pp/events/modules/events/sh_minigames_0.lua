-- oink.industries
-- lua source: addons/pp_events/lua/pp/events/modules/events/sh_minigames.lua
local ME=PPMiniEvents
local G={} ME.RepairGames=G
G.Fuses={2,3,5,7,11,13}
G.MemoryStep=1
G.MemoryLead=.35
G.EditInput=1024
function G.MemoryPulse(order,started,now)
    local elapsed=now-started
    if elapsed<0 or elapsed>=#order*G.MemoryStep then return nil end
    local index=math.floor(elapsed/G.MemoryStep)+1
    return index,elapsed%G.MemoryStep<.85 and order[index] or nil
end
local function shuffle(t)
    for i=#t,2,-1 do local j=math.random(i) t[i],t[j]=t[j],t[i] end
    return t
end
function G.Create(kind)
    local g={kind=kind,done=0,solved={}}
    if kind==1 then g.order=shuffle({1,2,3,4})
    elseif kind==2 then g.order={} for i=1,5 do g.order[i]=math.random(1,4) end
    elseif kind==3 then
        g.mask=0
        local indices=shuffle({1,2,3,4,5,6}) g.target=0
        for i=1,3 do g.target=g.target+G.Fuses[indices[i]] end
    elseif kind==4 then g.order={math.random(0,7),math.random(0,7),math.random(0,7)} g.dials={0,0,0}
    elseif kind==5 then g.order=shuffle({1,2,3,4}) end
    return g
end
function G.Edit(g,index)
    if g.kind==3 and index>=1 and index<=#G.Fuses then
        g.mask=bit.bxor(g.mask or 0,2^(index-1)) return true
    elseif g.kind==4 and index>=1 and index<=3 then
        g.dials[index]=(g.dials[index]+1)%8 return true
    end
    return false
end

function G.Submit(g,a,b)
    if g.kind==1 then
        if a<1 or a>4 or b<1 or b>4 or g.solved[a] or g.order[b]~=a then return false,false end
        g.solved[a]=b g.done=g.done+1 return true,g.done==4
    elseif g.kind==2 or g.kind==5 then
        if a~=g.order[g.done+1] then return false,false end
        g.done=g.done+1 return true,g.done==#g.order
    elseif g.kind==3 then
        if a<1 or a>63 then return false,false end
        local sum=0 for i,v in ipairs(G.Fuses) do if bit.band(a,2^(i-1))~=0 then sum=sum+v end end
        return sum==g.target,sum==g.target
    elseif g.kind==4 then
        local correct=a==1+g.order[1]+g.order[2]*8+g.order[3]*64
        return correct,correct
    end
    return false,false
end

