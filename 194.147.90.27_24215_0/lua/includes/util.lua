-- oink.industries
-- lua source: lua/includes/util.lua




local meta={}
function meta.__index(self,key)
return FindMetaTable(key)
end
function meta.__newindex(self,key,value)
rawset(self,key,value)

if isstring(key)&&istable(value)then
 RegisterMetaTable(key,value)
end
end

local tbl={}
setmetatable(tbl,meta)
function debug.getregistry()return tbl end




math.randomseed(os.time())




Format=string.format




local C_Material=Material
function Material(name,words)

if!words then return C_Material(name)end

 local str=(words:find("vertexlitgeneric")&&"1"||"0")
str=str ..(words:find("nocull")&&"1"||"0")
str=str ..(words:find("alphatest")&&"1"||"0")
str=str ..(words:find("mips")&&"1"||"0")
str=str ..(words:find("noclamp")&&"1"||"0")
str=str ..(words:find("smooth")&&"1"||"0")
str=str ..(words:find("ignorez")&&"1"||"0")

return C_Material(name,str)

end




local C_type=type
local getmetatable=getmetatable
function type(v)

local v_type=C_type(v)
if v_type~="userdata"then return v_type end

 local metatable=getmetatable(v)
local metaName=metatable&&metatable.MetaName
 return C_type(metaName)=="string"&&metaName||"UserData"

end






local STORED_TYPE_IDS={
["nil"]=TYPE_NIL,
["boolean"]=TYPE_BOOL,
["number"]=TYPE_NUMBER,
["string"]=TYPE_STRING,
["table"]=TYPE_TABLE,
["function"]=TYPE_FUNCTION,
["thread"]=TYPE_THREAD,
}

function TypeID(v)

local id=STORED_TYPE_IDS[ C_type(v)]
if id then return id end


 local vMeta=getmetatable(v)
return vMeta&&vMeta.MetaID||TYPE_USERDATA

end




function isstring(v)return C_type(v)=="string"end
function isnumber(v)return C_type(v)=="number"end
function istable(v)return C_type(v)=="table"end
function isfunction(v)return C_type(v)=="function"end
function isbool(v)return v==true||v==false end
function isangle(v)return type(v)=="Angle"end
function isvector(v)return type(v)=="Vector"end
function ismatrix(v)return type(v)=="VMatrix"end
function ispanel(v)return type(v)=="Panel"end
function isentity(v)
if C_type(v)=="userdata"then
 local vMeta=getmetatable(v)
if vMeta then
 if vMeta.MetaName=="Entity"then
 return true
 end
 vMeta=vMeta.MetaBaseClass
 if vMeta then
 return vMeta.MetaName=="Entity"
end
 end
 end
 return false
end
IsEntity=isentity




function IsTableOfEntitiesValid(tab)

if!tab then return false end

 for k,v in pairs(tab)do
 if!IsValid(v)then return false end
 end

 return true

end







include("util/color.lua")




function PrintTable(t,indent,done)
local Msg=Msg

 done=done||{}
indent=indent||0
 local keys=table.GetKeys(t)

table.sort(keys,function(a,b)
if isnumber(a)&&isnumber(b)then return a<b end
 return tostring(a)<tostring(b)
end)

done[ t]=true

 for i=1,#keys do
 local key=keys[ i]
local value=t[ key]
key=(type(key)=="string")&&"[\"".. key .. "\"]"||"[".. tostring(key).. "]"
Msg(string.rep("\t",indent))

if istable(value)&&!done[ value]then

 done[ value]=true
 Msg(key,":\n")
PrintTable(value,indent+2,done)
done[ value]=nil

 else

 Msg(key,"\t=\t",value,"\n")

end

 end

end




function VectorRand(min,max)
min=min||-1
 max=max||1
 return Vector(math.Rand(min,max),math.Rand(min,max),math.Rand(min,max))
end




function AngleRand(min,max)
return Angle(math.Rand(min||-90,max||90),math.Rand(min||-180,max||180),math.Rand(min||-180,max||180))
end




function ColorRand(alpha)
if alpha then
 return Color(math.random(0,255),math.random(0,255),math.random(0,255),math.random(0,255))
end

 return Color(math.random(0,255),math.random(0,255),math.random(0,255))
end





function Sound(name)
util.PrecacheSound(name)
return name
end




function Model(name)
util.PrecacheModel(name)
return name
end




function Particle(name)
do
 game.AddParticles(name)
end
 return name
end


vector_origin=Vector(0,0,0)
vector_up=Vector(0,0,1)
angle_zero=Angle(0,0,0)

color_white=Color(255,255,255,255)
color_black=Color(0,0,0,255)
color_transparent=Color(255,255,255,0)




function IncludeCS(filename)




return include(filename)
end


FORCE_STRING=1
FORCE_NUMBER=2
FORCE_BOOL=3
FORCE_ANGLE=4
FORCE_COLOR=5
FORCE_VECTOR=6





function AccessorFunc(tab,varname,name,iForce)

if!tab then debug.Trace()end

 tab[ "Get".. name]=function(self)return self[ varname]end

 if iForce==FORCE_STRING then
 tab[ "Set".. name]=function(self,v)self[ varname]=tostring(v)end
 return end

 if iForce==FORCE_NUMBER then
 tab[ "Set".. name]=function(self,v)self[ varname]=tonumber(v)end
 return end

 if iForce==FORCE_BOOL then
 tab[ "Set".. name]=function(self,v)self[ varname]=tobool(v)end
 return end

 if iForce==FORCE_ANGLE then
 tab[ "Set".. name]=function(self,v)self[ varname]=Angle(v)end
 return end

 if iForce==FORCE_COLOR then
 tab[ "Set".. name]=function(self,v)
if type(v)=="Vector"then self[ varname]=v:ToColor()
else self[ varname]=string.ToColor(tostring(v))end
 end
 return end

 if iForce==FORCE_VECTOR then
 tab[ "Set".. name]=function(self,v)
if IsColor(v)then self[ varname]=v:ToVector()
else self[ varname]=Vector(v)end
 end
 return end

 tab[ "Set".. name]=function(self,v)self[ varname]=v end

end




function IsValid(object)

if!object then return false end

 local isvalid=object.IsValid
 if!isvalid then return false end

 return isvalid(object)

end




function SafeRemoveEntity(ent)

if!IsValid(ent)||ent:IsPlayer()then return end

 ent:Remove()

end




function SafeRemoveEntityDelayed(ent,timedelay)

if!IsValid(ent)||ent:IsPlayer()then return end

 timer.Simple(timedelay,function()SafeRemoveEntity(ent)end)

end




function Lerp(delta,from,to)

if delta>1 then return to end
 if delta<0 then return from end

 return from+(to - from)*delta

end




function tobool(val)
if val==nil||val==false||val==0||val=="0"||val=="false"then return false end
 return true
end




local UselessModels={
"_gesture","_anim","_gst","_pst","_shd","_ss","_posture","_anm",
"ghostanim","_paths","_shared","anim_","gestures_","shared_ragdoll_"
}

function IsUselessModel(modelname)

modelname=modelname:lower()

if!modelname:find(".mdl",1,true)then return true end

 for k,v in ipairs(UselessModels)do
 if modelname:find(v,1,true)then
 return true
 end
 end

 return false

end

UTIL_IsUselessModel=IsUselessModel




local STNDRD_TBL={"st","nd","rd"}
function STNDRD(num)
num=num%100
 if num>10&&num<20 then
 return "th"
end

 return STNDRD_TBL[ num%10]||"th"
end




function TimedSin(freq,min,max,offset)
return math.sin(freq*math.tau*CurTime()+offset)*(max - min)*0.5+min
end




function TimedCos(freq,min,max,offset)
return math.cos(freq*math.tau*CurTime()+offset)*(max - min)*0.5+min
end




local EnemyNames={

monster_alien_grunt=true,monster_nihilanth=true,monster_tentacle=true,monster_alien_slave=true,
monster_bigmomma=true,monster_bullchicken=true,monster_gargantua=true,monster_human_assassin=true,
monster_babycrab=true,monster_human_grunt=true,monster_cockroach=true,monster_houndeye=true,
monster_zombie=true,monster_headcrab=true,monster_alien_controller=true,monster_turret=true,
monster_miniturret=true,monster_sentry=true,


npc_antlion=true,npc_antlionguard=true,npc_antlionguardian=true,npc_barnacle=true,
npc_breen=true,npc_clawscanner=true,npc_combine_s=true,npc_cscanner=true,npc_fastzombie=true,
npc_fastzombie_torso=true,npc_headcrab=true,npc_headcrab_fast=true,npc_headcrab_poison=true,
npc_hunter=true,npc_metropolice=true,npc_manhack=true,npc_poisonzombie=true,npc_strider=true,
npc_stalker=true,npc_zombie=true,npc_zombie_torso=true,npc_zombine=true,npc_combine_camera=true,
npc_turret_ceiling=true,npc_combinedropship=true,npc_combinegunship=true,npc_helicopter=true,
npc_turret_floor=true,npc_antlion_worker=true,npc_headcrab_black=true
}

function IsEnemyEntityName(victimtype)
return EnemyNames[ victimtype]||false
end




local FriendlyNames={

monster_scientist=true,monster_barney=true,


npc_alyx=true,npc_barney=true,npc_citizen=true,npc_dog=true,npc_eli=true,
npc_fisherman=true,npc_gman=true,npc_kleiner=true,npc_magnusson=true,
npc_monk=true,npc_mossman=true,npc_odessa=true,npc_vortigaunt=true
}

function IsFriendEntityName(victimtype)
return FriendlyNames[ victimtype]||false
end






function IsMounted(name)

if name=="episodic"||name=="ep2"||name=="lostcoast"then
 name="hl2"
end

 local games=engine.GetGames()

for k,v in pairs(games)do

 if!v.mounted then continue end

 if v.depot==name then return true end
 if v.folder==name then return true end

 end

 return false

end




function Either(iff,aa,bb)
if iff then return aa end
 return bb
end







function Add_NPC_Class(name)
_G[ name]=NUM_AI_CLASSES
 NUM_AI_CLASSES=NUM_AI_CLASSES+1
end

 do










 local StoredCursorPos={}

function RememberCursorPosition()

local x,y=input.GetCursorPos()


if x==0&&y==0 then return end

 StoredCursorPos.x,StoredCursorPos.y=x,y

 end

 function RestoreCursorPosition()

if!StoredCursorPos.x||!StoredCursorPos.y then return end
 input.SetCursorPos(StoredCursorPos.x,StoredCursorPos.y)

end

end

if language then

 function language.FormatPhrase(phrase,...)
return language.GetPhrase(phrase):format(...)
end
end




function CreateClientConVar(name,default,shouldsave,userdata,helptext,min,max)

local iFlags=0

 if shouldsave||shouldsave==nil then
 iFlags=bit.bor(iFlags,FCVAR_ARCHIVE)
end

 if userdata then
 iFlags=bit.bor(iFlags,FCVAR_USERINFO)
end

 return CreateConVar(name,default,iFlags,helptext,min,max)

end





local ConVarCache={}

function GetConVar(name)
local c=ConVarCache[ name]
if!c then
 c=GetConVar_Internal(name)
if!c then
 return
 end

 ConVarCache[ name]=c
 end

 return c
end

function GetConVarNumber(name)
if name=="maxplayers"then return game.MaxPlayers()end
 local c=GetConVar(name)
return(c&&c:GetFloat())||0
end

function GetConVarString(name)
if name=="maxplayers"then return tostring(game.MaxPlayers())end
 local c=GetConVar(name)
return(c&&c:GetString())||""
end
