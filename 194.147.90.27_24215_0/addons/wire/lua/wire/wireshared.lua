-- oink.industries
-- lua source: addons/wire/lua/wire/wireshared.lua
WireLib=WireLib||{}

local pairs=pairs
local setmetatable=setmetatable
local rawget=rawget
local next=next
local IsValid=IsValid
local LocalPlayer=LocalPlayer
local Entity=Entity

local string=string
local string_gsub=string.gsub
local string_char=string.char
local string_byte=string.byte
local string_match=string.match
local string_sub=string.sub
local utf8_char=utf8.char
local hook=hook





function table.MakeNonIterable(tbl)
return setmetatable({},{__index=tbl,__setindex=tbl})
end


function table.Compact(tbl,cb,n)
n=n||#tbl
 local cpos=1
 for i=1,n do
 if cb(tbl[i])then
 tbl[cpos]=tbl[i]
cpos=cpos+1
 end
 end

 while cpos<=n do
 tbl[cpos]=nil
 cpos=cpos+1
 end
end



function table.RemoveFastByValue(tbl,value)
for i,v in ipairs(tbl)do
 if v==value then
 tbl[i]=tbl[#tbl]
tbl[#tbl]=nil

 return i
 end
 end
end

function string.GetNormalizedFilepath(path)
local null=string.find(path,"\x00",1,true)
if null then path=string.sub(path,1,null-1)end

 local tbl=string.Explode("[/\\]+",path,true)
local i=1
 while i<=#tbl do
 if tbl[i]=="."||tbl[i]==""then
 table.remove(tbl,i)
elseif tbl[i]==".."then
 table.remove(tbl,i)
if i>1 then
 i=i - 1
 table.remove(tbl,i)
end
 else
 i=i+1
 end
 end
 return table.concat(tbl,"/")
end


function WireLib.Trim(line,char)
if char then
 return string.Trim(line,char)
end

 local length=#line
 local first

 for i=1,length do
 local b=string_byte(line,i)

if b~=32&&(b<9||b>13)then
 first=i
 break
 end
 end

 if!first then
 return ""
end

 local last

 for i=length,1,-1 do
 local b=string_byte(line,i)

if b~=32&&(b<9||b>13)then
 last=i
 break
 end
 end

 return string_sub(line,first,last)
end

function WireLib.TrimLeft(line,char)
if char then
 return string.TrimLeft(line,char)
end

 for i=1,#line do
 local b=string_byte(line,i)

if b~=32&&(b<9||b>13)then
 return string_sub(line,i)
end
 end

 return ""
end

function WireLib.TrimRight(line,char)
if char then
 return string.TrimRight(line,char)
end

 for i=#line,1,-1 do
 local b=string_byte(line,i)

if b~=32&&(b<9||b>13)then
 return string_sub(line,1,i)
end
 end

 return ""
end



function pairs_sortkeys(tbl,criterion)
local tmp={}
for k,_ in pairs(tbl)do table.insert(tmp,k)end
 table.sort(tmp,criterion)

local iter,state,index,k=ipairs(tmp)
return function()
index,k=iter(state,index)
if index==nil then return nil end
 return k,tbl[k]
end
end


function pairs_sortvalues(tbl,criterion)
local crit=criterion&&
function(a,b)
return criterion(tbl[a],tbl[b])
end
||
function(a,b)
return tbl[a]<tbl[b]
end

 local tmp={}
tbl=tbl||{}
for k,_ in pairs(tbl)do table.insert(tmp,k)end
 table.sort(tmp,crit)

local iter,state,index,k=ipairs(tmp)
return function()
index,k=iter(state,index)
if index==nil then return nil end
 return k,tbl[k]
end
end




function pairs_consume(table)
return function()
local k,v=next(table)
if k then table[k]=nil return k,v end
 end
end


function ipairs_map(tbl,mapfunction)
local iter,state,k=ipairs(tbl)
return function(state,k)
local v
 k,v=iter(state,k)
if k==nil then return nil end
 return k,mapfunction(v)
end,state,k
end


function pairs_map(tbl,mapfunction)
local iter,state,k=pairs(tbl)
return function(state,k)
local v
 k,v=iter(state,k)
if k==nil then return nil end
 return k,mapfunction(v)
end,state,k
end



local table=table
local pairs_sortvalues=pairs_sortvalues



do
 local function new(metatable,...)
local tbl={}
setmetatable(tbl,metatable)
local init=metatable.Initialize
 if init then init(tbl,...)end
 return tbl
 end

 local function newclass(container_name)
local meta={new=new}
meta.__index=meta
 WireLib.containers[container_name]=meta
 return meta
 end

 WireLib.containers={new=new,newclass=newclass}

do
 local autocleanup=newclass("autocleanup")

function autocleanup:Initialize(depth,parent,parentindex)
rawset(self,"depth",depth||0)
rawset(self,"parent",parent)
rawset(self,"parentindex",parentindex)
rawset(self,"data",{})
end

 function autocleanup:__index(index)
local data=rawget(self,"data")

local element=data[index]
if element then return element end

 local depth=rawget(self,"depth")
if depth==0 then return nil end
 element=new(autocleanup,depth-1,self,index)

return element
 end

 function autocleanup:__newindex(index,value)
local data=rawget(self,"data")
local parent=rawget(self,"parent")
local parentindex=rawget(self,"parentindex")

if value~=nil&&!next(data)&&parent then parent[parentindex]=self end
 data[index]=value
 if value==nil&&!next(data)&&parent then parent[parentindex]=nil end
 end

 function autocleanup:__pairs()
local data=rawget(self,"data")

return pairs(data)
end

 pairs_ac=autocleanup.__pairs
 end
end








do

 NOTIFYSOUND_NONE=0
 NOTIFYSOUND_DRIP1=1
 NOTIFYSOUND_DRIP2=2
 NOTIFYSOUND_DRIP3=3
 NOTIFYSOUND_DRIP4=4
 NOTIFYSOUND_DRIP5=5
 NOTIFYSOUND_ERROR1=6
 NOTIFYSOUND_CONFIRM1=7
 NOTIFYSOUND_CONFIRM2=8
 NOTIFYSOUND_CONFIRM3=9
 NOTIFYSOUND_CONFIRM4=10

 do
 local sounds={
[NOTIFYSOUND_DRIP1]="ambient/water/drip1.wav",
[NOTIFYSOUND_DRIP2]="ambient/water/drip2.wav",
[NOTIFYSOUND_DRIP3]="ambient/water/drip3.wav",
[NOTIFYSOUND_DRIP4]="ambient/water/drip4.wav",
[NOTIFYSOUND_DRIP5]="ambient/water/drip4.wav",
[NOTIFYSOUND_ERROR1]="buttons/button10.wav",
[NOTIFYSOUND_CONFIRM1]="buttons/button3.wav",
[NOTIFYSOUND_CONFIRM2]="buttons/button14.wav",
[NOTIFYSOUND_CONFIRM3]="buttons/button15.wav",
[NOTIFYSOUND_CONFIRM4]="buttons/button17.wav",
}

function WireLib.AddNotify(ply,Message,Type,Duration,Sound)
if isstring(ply)then
 Message,Type,Duration,Sound=ply,Message,Type,Duration
 elseif ply~=LocalPlayer()then
 return
 end

 GAMEMODE:AddNotify(Message,Type,Duration)
if Sound&&sounds[Sound]then surface.PlaySound(sounds[Sound])end
 end

 net.Receive("wire_addnotify",function(netlen)
local Message=net.ReadString()
local Type=net.ReadUInt(3)
local Duration=net.ReadFloat()
local Sound=net.ReadUInt(4)

WireLib.AddNotify(LocalPlayer(),Message,Type,Duration,Sound)
end)














end
end




 do
 net.Receive("wire_clienterror",function(netlen)
local message=net.ReadString()
print("sv: "..message)
local lines=string.Explode("\n",message)
for i,line in ipairs(lines)do
 if i==1 then
 WireLib.AddNotify(line,NOTIFY_ERROR,7,NOTIFYSOUND_ERROR1)
else
 WireLib.AddNotify(line,NOTIFY_ERROR,7)
end
 end
 end)







end

do
local max_items_per_flush=1024
local queue_limit=65536
local ack_timeout=30

local function PlyQueue()
return{
__flushing=false,
__ack_timeout=0,
add=function(self,item)
local n=#self+1
 if n>queue_limit then return end
 self[n]=item
 end
}
end

local net_Send=SERVER&&net.Send||net.SendToServer
WireLib.NetQueue={
__index={
add=SERVER&&function(self,item,ply)
if ply==nil then
 for _,ply in player.Iterator()do self.plyqueues[ply]:add(item)end
 else
 self.plyqueues[ply]:add(item)
end
 self:notifyFlush()
end||function(self,item)
self.plyqueues[NULL]:add(item)
self:notifyFlush()
end,
cleanup=function(self,ply)
self.plyqueues[ply]=nil
 end,
notifyFlush=function(self)
if self.flushing then return end
 self.flushing=true
 timer.Simple(0,function()self:flush()end)
end,
flush=function(self)
for ply,queue in pairs(self.plyqueues)do self:flushQueue(ply,queue)end
 self.flushing=false
 end,
flushQueue=function(self,ply,queue)
if queue[1]==nil then return end
 local t=CurTime()
if queue.__flushing&&t<queue.__ack_timeout then return end
 queue.__flushing=true
 queue.__ack_timeout=t+ack_timeout

 net.Start(self.name)
local written=0
 while written<#queue&&written<max_items_per_flush&&net.BytesWritten()<32768 do
 net.WriteUInt(1,1)
written=written+1
 queue[written]()
end
 net.WriteUInt(0,1)
net_Send(ply)
for i=1,#queue do queue[i]=queue[i+written]end
 end,
receive=function(self,ply)
if net.ReadUInt(1)==0 then
 local plyqueue=self.plyqueues[ply]
plyqueue.__flushing=false
 self:flushQueue(ply,plyqueue)
else
 if self.receivecb then
 for i=1,max_items_per_flush do
 if net.BytesLeft()<=0 then break end
 self.receivecb()
if net.ReadUInt(1)==0 then break end
 end
 end
 net.Start(self.name)net.WriteUInt(0,1)net_Send(ply)
end
 end,
},
__call=function(t,name,receivecb)


local queue=setmetatable({
name=name,
receivecb=receivecb,
flushing=false,
plyqueues=setmetatable({},{__index=function(t,k)local v=PlyQueue()t[k]=v return v end})
},t)

net.Receive(name,function(len,ply)queue:receive(ply||NULL)end)

return queue
 end
}
setmetatable(WireLib.NetQueue,WireLib.NetQueue)
end


function WireLib.GenerateUUID()



local bytes={}
for i=1,16 do bytes[i]=math.random(0,0xFF)end
 bytes[7]=bit.bor(0x40,bit.band(bytes[7],0x0F))
bytes[9]=bit.bor(0x80,bit.band(bytes[7],0x3F))
return string.format("%02x%02x%02x%02x-%02x%02x-%02x%02x-%02x%02x-%02x%02x%02x%02x%02x%02x",unpack(bytes))
end

local PERSISTENT_UUID_KEY="WireLib.GetServerUUID"



















do
 local SERVER_UUID
 net.Receive(PERSISTENT_UUID_KEY,function()SERVER_UUID=net.ReadString()end)
function WireLib.GetServerUUID()return SERVER_UUID end
end









































 do
 function WireLib.netRegister(self)
net.Start("wire_netmsg_register")net.WriteEntity(self)net.SendToServer()
end

 net.Receive("wire_netmsg_registered",function(netlen)
local self=net.ReadEntity()
if IsValid(self)&&self.Receive then self:Receive()end
 end)
end










do
 net.Receive("wire_set_convar",function()
RunConsoleCommand(net.ReadString(),net.ReadString())
end)
end


















local EntityMeta=FindMetaTable("Entity")
local entGetTable=EntityMeta.GetTable














do
 function WireLib.HasPorts(ent)
local entTbl=entGetTable(ent)
if entTbl.IsWire then return true end
 if entTbl.Base=="base_wire_entity"then return true end


 local In,Out=WireLib.GetPorts(ent)
if In then return true end
 if Out then return true end

 return false
 end
end

local WirePortQueue=WireLib.NetQueue("wire_ports")
local CMD_DELETE,CMD_PORT,CMD_LINK=0,1,2
local PORT_TYPE_INPUT,PORT_TYPE_OUTPUT=0,1
local entEntIndex=EntityMeta.EntIndex





































































































































 do
 local ents_with_inputs={}
local ents_with_outputs={}

function WirePortQueue.receivecb()
local cmd,eid=net.ReadUInt(2),net.ReadUInt(MAX_EDICT_BITS)
if cmd==CMD_DELETE then
 if net.ReadUInt(1)==PORT_TYPE_INPUT then

 ents_with_inputs[eid]=nil
 else

 ents_with_outputs[eid]=nil
 end
 elseif cmd==CMD_PORT then
 if net.ReadUInt(1)==PORT_TYPE_INPUT then
 local entry={}
for i=1,net.ReadUInt(8)do
 entry[i]={net.ReadString(),net.ReadString(),net.ReadString(),net.ReadBool()}

end
 ents_with_inputs[eid]=entry
 else
 local entry={}
for i=1,net.ReadUInt(8)do
 entry[i]={net.ReadString(),net.ReadString(),net.ReadString()}

end
 ents_with_outputs[eid]=entry
 end
 elseif cmd==CMD_LINK then
 for i=1,net.ReadUInt(8)do
 local num,state=net.ReadUInt(8),net.ReadBool()

local entry=ents_with_inputs[eid]
if entry&&entry[num]then
 entry[num][4]=state
 end
 end
 end
 end

 function WireLib.GetPorts(ent)
local eid=entEntIndex(ent)
return ents_with_inputs[eid],ents_with_outputs[eid]
end

 function WireLib._RemoveWire(eid)
ents_with_inputs[eid]=nil
 ents_with_outputs[eid]=nil
 end
end











function WireLib.levenshtein(s,t)
local d,sn,tn={},#s,#t
 local byte,min=string.byte,math.min
 for i=0,sn do d[i*tn]=i end
 for j=0,tn do d[j]=j end
 for i=1,sn do
 local si=byte(s,i)
for j=1,tn do
 d[i*tn+j]=min(d[(i-1)*tn+j]+1,d[i*tn+j-1]+1,d[(i-1)*tn+j-1]+(si==byte(t,j)&&0||1))
end
 end
 return d[#d]
end











WireLib.nicenumber={}
local nicenumber=WireLib.nicenumber

local numbers={
{
name="septillion",
short="sep",
symbol="Y",
prefix="yotta",
zeroes=10^24,
},
{
name="sextillion",
short="sex",
symbol="Z",
prefix="zetta",
zeroes=10^21,
},
{
name="quintillion",
short="quint",
symbol="E",
prefix="exa",
zeroes=10^18,
},
{
name="quadrillion",
short="quad",
symbol="P",
prefix="peta",
zeroes=10^15,
},
{
name="trillion",
short="T",
symbol="T",
prefix="tera",
zeroes=10^12,
},
{
name="billion",
short="B",
symbol="B",
prefix="giga",
zeroes=10^9,
},
{
name="million",
short="M",
symbol="M",
prefix="mega",
zeroes=10^6,
},
{
name="thousand",
short="K",
symbol="K",
prefix="kilo",
zeroes=10^3
}
}

local one={
name="ones",
short="",
symbol="",
prefix="",
zeroes=1
}


local floor=math.floor
function nicenumber.info(n,steps)
if!n||n<0 then return{}end
 if n>10^300 then n=10^300 end

 local t={}

steps=steps||#numbers

 local displayones=true
 local cursteps=0

 for i=1,#numbers do
 local zeroes=numbers[i].zeroes

 local nn=floor(n/ zeroes)
if nn>0 then
 cursteps=cursteps+1
 if cursteps>steps then break end

 t[#t+1]=setmetatable({value=nn},{__index=numbers[i]})

n=n%numbers[i].zeroes

 displayones=false
 end
 end

 if n>=0&&displayones then
 t[#t+1]=setmetatable({value=n},{__index=one})
end

 return t
end

local sub=string.sub



function nicenumber.format(n,steps)
local t=nicenumber.info(n,steps)

steps=steps||#numbers

 local str=""
for i=1,#t do
 if i>steps then break end
 str=str .. t[i].value .. t[i].symbol .. " "
end

 return sub(str,1,-2)
end



local round=math.Round
function nicenumber.formatDecimal(n,decimals)
local t=nicenumber.info(n,1)

decimals=decimals||2

 local largest=t[1]
if largest then
 n=n/ largest.zeroes
 return round(n,decimals).. largest.symbol
 else
 return "0"
end
end




local times={
{"y",31556926},
{"mon",2629743.83},
{"w",604800},
{"d",86400},
{"h",3600},
{"m",60},
{"s",1},
}
function nicenumber.nicetime(n)
n=math.abs(n)

if n==0 then return "0s"end

 local prev_name=""
local prev_val=0
 for i=1,#times do
 local name=times[i][1]
local num=times[i][2]

local temp=floor(n/ num)
if temp>0||prev_name~=""then
 if prev_name~=""then
 return prev_val .. prev_name .. " ".. temp .. name
 else
 prev_name=name
 prev_val=temp
 n=n%num
 end
 end
 end

 if prev_name~=""then
 return prev_val .. prev_name
 else
 return "0s"
end
end

function WireLib.isnan(n)
return n~=n
end
local isnan=WireLib.isnan


local minx,miny,minz=-16384,-16384,-16384
local maxx,maxy,maxz=16384,16384,16384
local clamp=math.Clamp
function WireLib.clampPos(pos)
local x,y,z=pos:Unpack()

return Vector(clamp(x,minx,maxx),clamp(y,miny,maxy),clamp(z,minz,maxz))
end

function WireLib.setPos(ent,pos)
if isnan(pos.x)||isnan(pos.y)||isnan(pos.z)then return end
 return ent:SetPos(WireLib.clampPos(pos))
end

function WireLib.setLocalPos(ent,pos)
if isnan(pos.x)||isnan(pos.y)||isnan(pos.z)then return end
 return ent:SetLocalPos(WireLib.clampPos(pos))
end

function WireLib.setAng(ent,ang)
if isnan(ang.pitch)||isnan(ang.yaw)||isnan(ang.roll)then return end
 return ent:SetAngles(ang)
end

function WireLib.setLocalAng(ent,ang)
if isnan(ang.pitch)||isnan(ang.yaw)||isnan(ang.roll)then return end
 return ent:SetLocalAngles(ang)
end

local escapeChars={n="\n",r="\r",t="\t",["\\"]="\\",["'"]="'",["\""]="\"",a="\a",
b="\b",f="\f",v="\v"}



function WireLib.ParseEscapes(str)
str=string_gsub(str,"\\(.?)([^\\]?[^\\]?[^\\]?[^\\]?[^\\]?[^\\]?[^\\]?}?)",function(i,arg)
if escapeChars[i]then
 return escapeChars[i].. arg
 elseif i=="x"then
 local num=string_match(arg,"^(%x%x)")
if!num then return false end
 return string_char(tonumber(num,16)).. string_sub(arg,#num+1)
elseif i>="0"&&i<="9"then
 local num=string_match(arg,"^(%d?%d?)")
if!num then return false end
 local tonum=tonumber(i .. num)
return tonum<256&&(string_char(tonum).. string_sub(arg,#num+1))
elseif i=="u"then
 local num=string_match(arg,"^{(%x%x?%x?%x?%x?%x?)}")
if!num then return false end
 local tonum=tonumber(num,16)
return tonum<=0x10ffff&&utf8_char(tonum).. string_sub(arg,#num+3)
else
 return false
 end
 end)
return str
end






local max_force,min_force
hook.Add("InitPostEntity","WireForceLimit",function()
timer.Simple(0,function()
max_force=100000*physenv.GetPerformanceSettings().MaxVelocity
 min_force=-max_force
 end)
end)


function WireLib.clampForce(v)
local x,y,z=v:Unpack()

return Vector(
clamp(x,min_force,max_force),
clamp(y,min_force,max_force),
clamp(z,min_force,max_force)
)
end













local valid_vehicles={
prop_vehicle=true,
prop_vehicle_airboat=true,
prop_vehicle_apc=true,
prop_vehicle_cannon=true,
prop_vehicle_choreo_generic=true,
prop_vehicle_crane=true,
prop_vehicle_driveable=true,
prop_vehicle_jeep=true,
prop_vehicle_prisoner_pod=true
}
local function IsRealVehicle(pod)
return valid_vehicles[pod:GetClass()]
end



local function getContraption(ent,already_checked,callback)
for _,con in pairs(ent.Constraints||{})do
 if IsValid(con)then
 for i=1,6 do
 local e=con["Ent".. i]
if e&&!already_checked[e]then
 already_checked[e]=true
 callback(e)
getContraption(e,already_checked,callback)
end
 end
 end
 end
end






function WireLib.GetClosestRealVehicle(vehicle,position,notify_this_player)
if!IsValid(vehicle)then return vehicle end
 if!position then position=vehicle:GetPos()end


 if IsValid(vehicle)&&!IsRealVehicle(vehicle)then
 local distance=math.huge

 getContraption(vehicle,{[vehicle]=true},
function(ent)
if IsRealVehicle(ent)then
 local dist=position:DistToSqr(ent:GetPos())
if dist<distance then
 distance=dist
 vehicle=ent
 end
 end
 end
)


if IsRealVehicle(vehicle)&&IsValid(notify_this_player)&&notify_this_player:IsPlayer()then
 WireLib.AddNotify(notify_this_player,
"That wasn't a vehicle!\n"..
 "The contraption has been scanned and this entity has instead been linked to the closest vehicle in this contraption.\n"..
 "Hover your cursor over the controller to view the yellow line, which indicates the selected vehicle.",
NOTIFY_GENERIC,14,NOTIFYSOUND_DRIP1)
end
 end


 if!IsRealVehicle(vehicle)&&IsValid(notify_this_player)&&notify_this_player:IsPlayer()then
 WireLib.AddNotify(notify_this_player,
"The entity you linked to is not a 'real' vehicle, "..
 "and we were unable to find any 'real' vehicles attached to it. This controller might not work.",
NOTIFY_GENERIC,14,NOTIFYSOUND_DRIP1)
end

 return vehicle
end








do
 local MESSAGE_NAME="WireLib.SyncBinds"

local interestingBinds={
"invprev",
"invnext",
"impulse 100",
"attack",
"jump",
"noclip",
"duck",
"forward",
"back",
"use",
"left",
"right",
"moveleft",
"moveright",
"attack2",
"reload",
"alt1",
"alt2",
"showscores",
"speed",
"walk",
"zoom",
"grenade1",
"grenade2",
}
local interestingBindsLookup={}
for k,v in pairs(interestingBinds)do interestingBindsLookup[v]=k end

 do
 hook.Add("InitPostEntity",MESSAGE_NAME,function()
local data={}
for button=BUTTON_CODE_NONE,BUTTON_CODE_LAST do
 local binding=input.LookupKeyBinding(button)
if binding~=nil then
 if string.sub(binding,1,1)=="+"then binding=string.sub(binding,2)end
 local bindingIndex=interestingBindsLookup[binding]
if bindingIndex~=nil then
 table.insert(data,{Button=button,BindingIndex=bindingIndex})
end
 end
 end


 if BUTTON_CODE_COUNT>=65536 then ErrorNoHalt("ERROR! BUTTON_CODE_COUNT exceeds 65536!")end
 if#interestingBinds>=32 then ErrorNoHalt("ERROR! Interesting binds exceeds 32!")end

 net.Start(MESSAGE_NAME)
net.WriteUInt(#data,8)
for _,datum in pairs(data)do
 net.WriteUInt(datum.Button,16)
net.WriteUInt(datum.BindingIndex,5)
end
 net.SendToServer()
end)






























end
end


WireLib.PlayerTables=setmetatable({},{__mode="kv"})

function WireLib.RegisterPlayerTable(tbl)
tbl=tbl||{}
WireLib.PlayerTables[tbl]=tbl
 return tbl
end

hook.Add("PlayerDisconnected","WireLib_PlayerDisconnect",function(ply)
for _,tbl in pairs(WireLib.PlayerTables)do
 tbl[ply]=nil
 end
end)

local GetPos=EntityMeta.GetPos
local GetAngles=EntityMeta.GetAngles

function WireLib.GetComputeIfEntityTransformDirty(compute)
return setmetatable({},{
__index=function(t,ent)local r={Vector(math.huge),Angle()}t[ent]=r return r end,
__call=function(t,ent)
local data=t[ent]
local pos,ang=GetPos(ent),GetAngles(ent)
if pos~=data[1]||ang~=data[2]then
 data[1]=pos
 data[2]=ang
 data[3]=compute(ent)
end
 return data[3]
end
})
end









local severity2color={
[0]=color_white,
[1]=color_white,
[2]=Color(255,88,1),
[3]=Color(255,32,0)
}

local WIREMOD_COLOR=Color(1,168,255)

local severity2title={
[0]={""},
[1]={WIREMOD_COLOR,"[Wiremod]: "},
[2]={WIREMOD_COLOR,"[Wiremod ",severity2color[2],"WARNING",WIREMOD_COLOR,"]: "},
[3]={WIREMOD_COLOR,"[Wiremod ",severity2color[3],"ERROR",WIREMOD_COLOR,"]: "},
}


function WireLib.NotifyBuilder(msg,severity,color)
local ret={}
for k,v in ipairs(severity2title[severity])do
 ret[k]=v
 end
 local n=#ret
 ret[n+1]=color||severity2color[severity]
ret[n+2]=msg
 return ret
end


local regex_limits={[0]=50000000,15000,500,150,70,40}

function WireLib.CheckRegex(data,pattern,custom_limits)
local limits=custom_limits||regex_limits
 local stripped,nrepl,nrepl2

 stripped,nrepl=string.gsub(pattern,"%%.","")

stripped,nrepl2=string.gsub(stripped,"%[.-%]","")

stripped=string.gsub(stripped,"[()]","")

local n=0 for i in string.gmatch(stripped,"[%+%-%*]")do n=n+1 end
 local msg
 if n<=#limits then
 if#data*(#stripped+nrepl - n+nrepl2)>limits[n]then msg=n.." ext search length too long ("..limits[n].." max)"else return end
 else
 msg="too many extenders"
end
 error("Regex is too complex! ".. msg)
end

local typeIDToStringTable={
[TYPE_NONE]="none",
[TYPE_NIL]="nil",
[TYPE_BOOL]="boolean",
[TYPE_LIGHTUSERDATA]="lightuserdata",
[TYPE_NUMBER]="number",
[TYPE_STRING]="string",
[TYPE_TABLE]="table",
[TYPE_FUNCTION]="function",
[TYPE_USERDATA]="userdata",
[TYPE_THREAD]="thread",
[TYPE_ENTITY]="entity",
[TYPE_VECTOR]="vector",
[TYPE_ANGLE]="angle",
[TYPE_PHYSOBJ]="physobj",
[TYPE_SAVE]="save",
[TYPE_RESTORE]="restore",
[TYPE_DAMAGEINFO]="damageinfo",
[TYPE_EFFECTDATA]="effectdata",
[TYPE_MOVEDATA]="movedata",
[TYPE_RECIPIENTFILTER]="recipientfilter",
[TYPE_USERCMD]="usercmd",
[TYPE_SCRIPTEDVEHICLE]="scriptedvehicle",
[TYPE_MATERIAL]="material",
[TYPE_PANEL]="panel",
[TYPE_PARTICLE]="particle",
[TYPE_PARTICLEEMITTER]="particleemitter",
[TYPE_TEXTURE]="texture",
[TYPE_USERMSG]="usermsg",
[TYPE_CONVAR]="convar",
[TYPE_IMESH]="imesh",
[TYPE_MATERIAL]="matrix",
[TYPE_SOUND]="sound",
[TYPE_PIXELVISHANDLE]="pixelvishandle",
[TYPE_DLIGHT]="dlight",
[TYPE_VIDEO]="video",
[TYPE_FILE]="file",
[TYPE_LOCOMOTION]="locomotion",
[TYPE_PATH]="path",
[TYPE_NAVAREA]="navarea",
[TYPE_SOUNDHANDLE]="soundhandle",
[TYPE_NAVLADDER]="navladder",
[TYPE_PARTICLESYSTEM]="particlesystem",
[TYPE_PROJECTEDTEXTURE]="projectedtexture",
[TYPE_PHYSCOLLIDE]="physcollide",
[TYPE_SURFACEINFO]="surfaceinfo",
[TYPE_COUNT]="count",
[TYPE_COLOR]="color",
}


function WireLib.typeIDToString(typeID)
return typeIDToStringTable[typeID]||"unregistered type"
end

do











 local E2Table={}
E2Table.__index=E2Table

 local e2t_tp_lut={
[TYPE_NUMBER]="n",
[TYPE_STRING]="s",
[TYPE_ENTITY]="e",
[TYPE_VECTOR]="v",
[TYPE_ANGLE]="a",
[TYPE_PHYSOBJ]="b"
}

local function e2t_infer_tp(v)
local tp=TypeID(v)
local easy_tp=e2t_tp_lut[tp]
if easy_tp then return easy_tp end
 if istable(v)then
 local mt=getmetatable(v)
if mt then
 if mt==E2Table then
 return "t"
elseif E2Lib&&mt==E2Lib.Function then
 return "f"
end
 end
 end
 end





 function E2Table:Set(key,value,typeid)
if!typeid then
 typeid=e2t_infer_tp(value)||error(string.format("Unknown type for value [%s] at key [%s]",tostring(value),tostring(key)))
end

 if key then
 local dest,dest_type
 if isnumber(key)then
 dest,dest_type=self.n,self.ntypes
 else
 dest,dest_type=self.s,self.stypes
 end
 if!dest_type[key]then self.size=self.size+1 end
 dest[key]=value
 dest_type[key]=typeid
 end
 end





 function E2Table:Get(key)
local dest,dest_type
 if isnumber(key)then
 dest,dest_type=self.n,self.ntypes
 else
 dest,dest_type=self.s,self.stypes
 end
 return dest_type[key],dest[key]
end


 local function e2t_get_ext(self,key)
local dest,dest_type
 if isnumber(key)then
 dest,dest_type=self.n,self.ntypes
 else
 dest,dest_type=self.s,self.stypes
 end
 return dest_type[key],dest[key],dest_type,dest
 end






 function E2Table:Unset(key)
local typeid,value,dest_type,dest=e2t_get_ext(self,key)

if typeid then
 dest[key]=nil
 dest_type[key]=nil
 self.size=self.size - 1
 end
 return typeid,value
 end






 function E2Table:Remove(key)
local typeid,value,dest_type,dest=e2t_get_ext(self,key)

if typeid then
 if isnumber(key)&&table.remove(dest_type,key)then


 table.remove(dest,key)
else
 dest[key]=nil
 dest_type[key]=nil
 end
 self.size=self.size - 1
 end
 return typeid,value
 end






 local newE2Table=function(data,typeids)

if data then
 local n,ntypes,s,stypes,size={},{},{},{},0
 for key,value in pairs(data)do
 local dest,dest_types
 if isnumber(key)then
 dest=n
 dest_types=ntypes
 elseif isstring(key)then
 dest=s
 dest_types=stypes
 else
 error(string.format("Tried to create E2 table with invalid key type: %s, type: %s",tostring(key),type(key)))
end
 local tp=typeids&&typeids[key]||e2t_infer_tp(value)
if!tp then error(string.format("Unknown type for value [%s] at key [%s]",tostring(value),tostring(key)))end
 dest[key]=value
 dest_types[key]=tp
 size=size+1
 end
 return setmetatable({n=n,ntypes=ntypes,s=s,stypes=stypes,size=size},E2Table)
else
 return setmetatable({n={},ntypes={},s={},stypes={},size=0},E2Table)
end
 end
 E2Table.New=newE2Table

 function E2Table:__call(data,typeids)
return newE2Table(data,typeids)
end

 WireLib.E2Table=E2Table
end
