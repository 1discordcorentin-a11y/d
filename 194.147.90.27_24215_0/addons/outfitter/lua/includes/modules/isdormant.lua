-- oink.industries
-- lua source: addons/outfitter/lua/includes/modules/isdormant.lua





local Tag="isdormant"





























local fn=0
local function Think()
fn=fn+1
end

hook.Add("Think",Tag,Think)
local t={}



local t2={}
function player.InPVS()
local i=0
 for pl,pvsfn in next,t do
 if pvsfn&&pvsfn<fn then
 i=i+1
 t2[i]=pl
 end
end

 for i=i+1,#t2 do
 t2[i]=nil
 end

 return t2
end

local Player=FindMetaTable"Player"
function Player:InPVS()
local t=t[self]
return t&&t<fn
end

local NaN=0/0
hook.Add("NotifyShouldTransmit",Tag,function(pl,here)
if pl:IsPlayer()&&pl~=LocalPlayer()then
 t[pl]=here&&fn+1||NaN
 end
end)

hook.Add("EntityRemoved",Tag,function(pl)
if pl:IsPlayer()then
 t[pl]=nil
 end
end)






local Entity=FindMetaTable "Entity"
local Tag='EntityShouldTransmit'
local function OnShouldTransmit(ent,should,special,entlist)

Msg("[ShouldTransmit] ")
print(ent,should&&"IN"||"OUT",should&&special&&"FIRST"||(!should&&special&&"LAST")||"")
local f=ent.OnShouldTransmit
 if!f then
 return
 end

 return f(ent,should,firstlast,entlist)
end

local hooked={}
function ents.GetTransmitList()
return hooked
end

function ents.HookShouldTransmit(class)
assert(class&&#class>0&&class~="player","invalid class")
local tbl=scripted_ents.GetStored(class)
assert(tbl,"class not found (is it an engine class?)")
local t=hooked[class]
if!t then
 t={}
for k,v in next,ents.FindByClass(class)do
 if!v:IsDormant()then
 t[v]=true
 print("HOOKING",v)
end

 end

 hooked[class]=t
 end

 return t
end

function Entity:HookShouldTransmit()
ents.HookShouldTransmit(self:GetClass())
end

local function assert(ok,...)
if!ok then
 ErrorNoHalt(addn(...))
end

 return ok
end

local prevclass
hook.Add("NotifyShouldTransmit",Tag,function(ent,inside)
local class=ent:GetClass()
local entlist=hooked[class]
if!entlist then
 return
 end

 if inside then
 local is_first=!next(entlist)
entlist[ent]=true
 OnShouldTransmit(ent,true,is_first,entlist)
else
 assert(entlist[ent],ent,"missing")
entlist[ent]=nil
 local is_last=!next(entlist)
OnShouldTransmit(ent,false,is_last,entlist)
end

end)
hook.Add("EntityRemoved",Tag,function(ent)
local class=ent:GetClass()
local entlist=hooked[class]
if!entlist then
 return
 end

 entlist[ent]=nil
 local is_last=!next(entlist)
OnShouldTransmit(ent,false,is_last,entlist)
end)
