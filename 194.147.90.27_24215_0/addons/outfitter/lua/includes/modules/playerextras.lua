-- oink.industries
-- lua source: addons/outfitter/lua/includes/modules/playerextras.lua




do

 local output={}
local pl_filt
 local filter_tbl={}
local function filter_func(e)
if e==pl_filt then return false end
 local cg=e:GetCollisionGroup()

return
 cg~=15
&&cg~=11
&&cg~=1
&&cg~=2
&&cg~=20

 end
 local t={output=output,mask=MASK_PLAYERSOLID}
FindMetaTable"Player".IsStuck=function(pl,fast,pos)
t.start=pos||pl:GetPos()
t.endpos=t.start
 if fast then
 filter_tbl[1]=pl
 t.filter=filter_tbl
 else
 pl_filt=pl
 t.filter=filter_func
 end


 util.TraceEntity(t,pl)
return output.StartSolid,output.Entity,output
 end

end




local Tag="player_cache"

local next=next

local cache=player.GetAllCached&&player.GetAllCached()||{}
local cache_count=player.CountAll&&player.CountAll()||0

function player.GetAllCached()
return cache
end
function player.CountAll()
return cache_count
end

function player.All()
return next,cache
end

function player.iterator()
local i=1
 local function iter_all()
local val=cache[i]
i=val&&i+1||1
 return val
 end
 return iter_all
end


local SERVER=SERVER

local function EntityCreated(pl)

if pl:IsPlayer()then
















 table.insert(cache,pl)
cache_count=cache_count+1
 end

end



do
 hook.Add("NetworkEntityCreated",Tag,EntityCreated)
end

local function add(pl)
for k,pl2 in next,cache do
 if pl2==pl then return end
 end
 table.insert(cache,pl)
cache_count=cache_count+1
end
for k,pl in next,player.GetAll()do
 add(pl)
end

local function EntityRemoved(pl)

if pl:IsPlayer()then

 for k,v in next,cache do
 if pl==v then
 table.remove(cache,k)
cache_count=cache_count - 1

 end

 end

 end

end




hook.Add("EntityRemoved",Tag,EntityRemoved)










































local Tag='PlayerSlowThink'


local RealTime=RealTime
local player=player
local hook=hook
local next=next
local FrameTime=FrameTime
local math=math
local ticint
 local function getintervals()
return ticint
 end

 local function getintervalc()
local ft=FrameTime()
return ft>0.3&&0.3||ft
 end

 local getinterval
 getinterval=function()



do
 getinterval=getintervalc
 end

 return getinterval()
end

local iterating_players={}
local function refreshplayers(t)
local pls=player.GetAllCached()
local plsc=#pls
 for i=1,plsc do
 iterating_players[i]=pls[i]
end

 local ipc=#iterating_players
 if ipc==plsc then
 return plsc
 end

 for i=ipc,plsc+1,-1 do
 iterating_players[i]=nil
 end

 return plsc
end

function GetPlayerThinkCache()
return iterating_players
end

local function Call(pl)
if!pl:IsValid()then
 return
 end

 hook.Call(Tag,nil,pl)
end

local iterid=1
local function iter()
iterid=iterid+1
 local pl=iterating_players[iterid]
if pl==nil then
 iterid=1
 return true
 end

 Call(pl)
end

local iterations_per_tick
local iterations_per_tick_frac
local fracpart=0
local nextthink=0
local printed
local function Think()
local pl=iterating_players[iterid]
if pl==nil then
 local now=RealTime()
if nextthink>now then





 return
 end

 nextthink=now+1

 fracpart=fracpart>=1&&1||fracpart
 local plc=refreshplayers(iterating_players)
if plc==0 then
 return
 end

 iterid=1
 iterations_per_tick=#player.GetAllCached()*getinterval()
iterations_per_tick_frac=iterations_per_tick - math.floor(iterations_per_tick)
iterations_per_tick=math.floor(iterations_per_tick)
pl=iterating_players[iterid]
if pl==nil then
 return
 end
 if fracpart>=0.3 then
 fracpart=0
 Call(pl)
iterid=iterid+1
 pl=iterating_players[iterid]
if pl==nil then
 return
 end
 end
 end

 fracpart=fracpart+iterations_per_tick_frac
 if fracpart>1 then
 fracpart=fracpart - 1
 Call(pl)
iterid=iterid+1
 pl=iterating_players[iterid]
if pl==nil then
 return
 end

 end

 for i=1,iterations_per_tick do
 Call(pl)
iterid=iterid+1
 pl=iterating_players[iterid]
if pl==nil then
 return
 end

 end

end


hook.Add("Think",Tag,Think)




local Tag="f_pp"































local t={}

local added=false

local LocalPlayer=LocalPlayer

local function PreDrawOpaqueRenderables()
local mypos=LocalPlayer():GetPos()
local ok
 for _,ent in next,t do
 ok=true
 if!ent:IsValid()then
 t[_]=nil
 continue
 end
 ent:SetRenderAngles(ent:GetNetworkAngles())
ent:SetRenderOrigin(ent:GetNetworkOrigin()+mypos)
end
 if!ok then
 added=false
 hook.Remove("PreDrawOpaqueRenderables",Tag)
end
end

net.Receive(Tag,function()
if!added then
 hook.Add("PreDrawOpaqueRenderables",Tag,PreDrawOpaqueRenderables)
added=true
 end

 local ent=net.ReadEntity()

if!IsValid(ent)then return end

 table.insert(t,ent)

end)

player.GetByUserID=player.GetByID
