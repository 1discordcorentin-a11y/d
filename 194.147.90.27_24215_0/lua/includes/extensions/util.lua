-- oink.industries
-- lua source: lua/includes/extensions/util.lua


if!util then return end

 do
 include("util/worldpicker.lua")
end






function util.IsValidPhysicsObject(ent,num)


if!ent||(!ent:IsValid()&&!ent:IsWorld())then return false end






 local MoveType=ent:GetMoveType()
if!ent:IsWorld()&&MoveType!=MOVETYPE_VPHYSICS&&!(ent:GetModel()&&ent:GetModel():StartsWith("*"))then return false end

 local Phys=ent:GetPhysicsObjectNum(num)
return IsValid(Phys)

end






function util.GetPlayerTrace(ply,dir)

dir=dir||ply:GetAimVector()

local trace={}

trace.start=ply:EyePos()
trace.endpos=trace.start+(dir*(4096*8))
trace.filter=ply

 return trace

end






function util.QuickTrace(origin,dir,filter)

local trace={}

trace.start=origin
 trace.endpos=origin+dir
 trace.filter=filter

 return util.TraceLine(trace)

end






util.tobool=tobool






function util.LocalToWorld(ent,lpos,bone)

bone=bone||0
 if ent:EntIndex()==0 then
 return lpos
 else
 if IsValid(ent:GetPhysicsObjectNum(bone))then
 return ent:GetPhysicsObjectNum(bone):LocalToWorld(lpos)
else
 return ent:LocalToWorld(lpos)
end
 end

 return nil

end





function util.DateStamp()

local t=os.date("*t")
return t.year .. "-".. t.month .. "-".. t.day .. " ".. Format("%02i-%02i-%02i",t.hour,t.min,t.sec)

end




function util.StringToType(str,typename)

typename=typename:lower()

if typename=="vector"then return Vector(str)end
 if typename=="angle"then return Angle(str)end
 if typename=="float"||typename=="number"then return tonumber(str)end
 if typename=="int"then local v=tonumber(str)return v&&math.Round(v)||nil end
 if typename=="bool"||typename=="boolean"then return tobool(str)end
 if typename=="string"then return tostring(str)end
 if typename=="entity"then return Entity(str)end

 MsgN("util.StringToType: unknown type \"",typename,"\"!")

end




function util.TypeToString(v)

local iD=TypeID(v)

if iD==TYPE_VECTOR||iD==TYPE_ANGLE then
 return string.format("%.2f %.2f %.2f",v:Unpack())
end

 if iD==TYPE_NUMBER then
 return util.NiceFloat(v)
end

 return tostring(v)

end











function util.NiceFloat(f)

local str=string.format("%f",f)

str=str:TrimRight("0")
str=str:TrimRight(".")

return str

end







local T=
{



Reset=function(self)

self.starttime=CurTime()- self.starttime
 self.endtime=nil

 end,




Start=function(self,time)

self.starttime=CurTime()
self.endtime=CurTime()+(time||0)

end,




Started=function(self)

return self.endtime!=nil

 end,




Elapsed=function(self)

return self.endtime==nil||self.endtime<=CurTime()

end,




GetElaspedTime=function(self)

return self:Started()&&CurTime()- self.starttime||self.starttime

 end
}

T.__index=T




function util.Timer(startdelay)

local t={}
setmetatable(t,T)
t:Start(startdelay||0)
return t

end

local function PopStack(self,num)

if num==nil then
 num=1
 elseif num<0 then
 error(string.format("attempted to pop %d elements in stack, expected >= 0",num),3)
else
 num=math.floor(num)
end

 local len=self[ 0]

if num>len then
 error(string.format("attempted to pop %u element%s in stack of length %u",num,num==1&&""||"s",len),3)
end

 return num,len

end

local STACK=
{
Push=function(self,obj)
local len=self[ 0]+1
 self[ len]=obj
 self[ 0]=len
 end,

Pop=function(self,num)
local len
 num,len=PopStack(self,num)

if num==0 then
 return nil
 end

 local newlen=len - num
 self[ 0]=newlen

 newlen=newlen+1
 local ret=self[ newlen]


for i=len,newlen,-1 do
 self[ i]=nil
 end

 return ret
 end,

PopMulti=function(self,num)
local len
 num,len=PopStack(self,num)

if num==0 then
 return{}
end

 local newlen=len - num
 self[ 0]=newlen

 local ret={}
local retpos=0





 for i=len,newlen+1,-1 do
 retpos=retpos+1
 ret[ retpos]=self[ i]

self[ i]=nil
 end

 return ret
 end,

Top=function(self)
local len=self[ 0]

if len==0 then
 return nil
 end

 return self[ len]
end,

Size=function(self)
return self[ 0]
end
}

STACK.__index=STACK

function util.Stack()
return setmetatable({[ 0]=0},STACK)
end


local function GetUniqueID(sid)
return util.CRC("gm_".. sid .. "_gm")
end





function util.GetPData(steamid,name,default)


local key=Format("%s[%s]",util.SteamIDTo64(steamid),name)
local val=sql.QueryValue("SELECT value FROM playerpdata WHERE infoid = ".. SQLStr(key).. " LIMIT 1")
if val==nil then


 local oldkey=Format("%s[%s]",GetUniqueID(steamid),name)
val=sql.QueryValue("SELECT value FROM playerpdata WHERE infoid = ".. SQLStr(oldkey).. " LIMIT 1")
if val==nil then return default end

 end

 return val

end





function util.SetPData(steamid,name,value)

local key=Format("%s[%s]",util.SteamIDTo64(steamid),name)
sql.Query("REPLACE INTO playerpdata ( infoid, value ) VALUES ( ".. SQLStr(key).. ", ".. SQLStr(value).. " )")

end





function util.RemovePData(steamid,name)


local oldkey=Format("%s[%s]",GetUniqueID(steamid),name)
sql.Query("DELETE FROM playerpdata WHERE infoid = ".. SQLStr(oldkey))


local key=Format("%s[%s]",util.SteamIDTo64(steamid),name)
sql.Query("DELETE FROM playerpdata WHERE infoid = ".. SQLStr(key))

end





local suffix=({"osx64","osx","linux64","linux","win64","win32"})[
(system.IsWindows()&&4||0)
+(system.IsLinux()&&2||0)
+(jit.arch=="x86"&&1||0)
+1
]
local fmt="lua/bin/gm"..((CLIENT&&!MENU_DLL)&&"cl"||"sv").. "_%s_%s.dll"
function util.IsBinaryModuleInstalled(name)
if!isstring(name)then
 error("bad argument #1 to 'IsBinaryModuleInstalled' (string expected, got ".. type(name).. ")",2)
elseif#name==0 then
 error("bad argument #1 to 'IsBinaryModuleInstalled' (string cannot be empty)",2)
end

 if file.Exists(string.format(fmt,name,suffix),"MOD")then
 return true
 end


 if jit.versionnum!=20004&&jit.arch=="x86"&&system.IsLinux()then
 return file.Exists(string.format(fmt,name,"linux32"),"MOD")
end

 return false
end
