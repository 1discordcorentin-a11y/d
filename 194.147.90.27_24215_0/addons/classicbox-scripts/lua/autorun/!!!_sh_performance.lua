-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/!!!_sh_performance.lua
do
 hook.Add("InitPostEntity","FPSNolag",function()
local perfconvar=CreateClientConVar("classicbox_convars","1",true)

if perfconvar:GetBool()then
 RunConsoleCommand("gmod_mcore_test","1")
RunConsoleCommand("cl_threaded_bone_setup","1")
RunConsoleCommand("r_threaded_particles","1")
RunConsoleCommand("r_queued_ropes","1")
RunConsoleCommand("studio_queue_mode","1")
RunConsoleCommand("pac_optimization_render_once_per_frame","1")
RunConsoleCommand("pac_max_render_time","25")
end
 end)
end

 do
 local CLocalPlayer=LocalPlayer
 local local_player=CLocalPlayer()

function LocalPlayer()
return local_player
 end

 hook.Add("OnEntityCreated","LocalPlayer_PreCache",function()
local_player=CLocalPlayer()

if local_player:IsValid()then
 hook.Remove("OnEntityCreated","LocalPlayer_PreCache")
end
 end,PRE_HOOK)
end

do
 local ENTITY=FindMetaTable("Entity")
local game_GetWorld,IsWorld=game.GetWorld,ENTITY.IsWorld
 local world,world_validated=game_GetWorld(),nil

 function game.GetWorld()
return world
 end

 function ENTITY:IsWorld()
return self==world_validated
 end

 hook.Add("OnEntityCreated","World_PreCache",function(ent)
world=game_GetWorld()

if IsWorld(world)then
 world_validated=world
 hook.Remove("OnEntityCreated","World_PreCache")
end
 end,PRE_HOOK)
end

do
 local ENTITY=FindMetaTable("Entity")
local GetTable,SetTable=ENTITY.GetTable,ENTITY.SetTable
 local EntTables,Ignore={},{}

function ENTITY:GetTable()
local tab=EntTables[self]

if!tab then
 tab=GetTable(self)

if tab&&!Ignore[self]then
 EntTables[self]=tab
 end
 end

 return tab
 end

 function ENTITY:SetTable(tab)
SetTable(self,tab)
EntTables[self]=nil
 end

 hook.Add("EntityRemoved","EntityInfo_CleanCache",function(arguments,ent)
Ignore[ent]=true
 EntTables[ent]=nil
 end,POST_HOOK)

hook.Add("Think","EntityInfo_CleanCache",function()
Ignore={}
end)
end

do
 local NPC=FindMetaTable("NPC")
local ENTITY=FindMetaTable("Entity")
local PLAYER=FindMetaTable("Player")
local WEAPON=FindMetaTable("Weapon")
local NEXTBOT=FindMetaTable("NextBot")
local VEHICLE=FindMetaTable("Vehicle")

local GetOwner=ENTITY.GetOwner
 local GetTable=ENTITY.GetTable

 function ENTITY:__index(key)
local val=ENTITY[key]
if val~=nil then return val end

 local tab=GetTable(self)

if tab then
 local tabval=tab[key]
if tabval~=nil then return tabval end
 end

 if key=="Owner"then
 return GetOwner(self)
end

 return nil
 end

 function WEAPON:__index(key)
local val=WEAPON[key]
if val~=nil then return val end

 local entval=ENTITY[key]
if entval~=nil then return entval end

 local tab=GetTable(self)

if tab then
 local tabval=tab[key]
if tabval~=nil then return tabval end
 end

 if key=="Owner"then
 return GetOwner(self)
end

 return nil
 end

 function PLAYER:__index(key)
local val=PLAYER[key]
if val~=nil then return val end

 local entval=ENTITY[key]
if entval~=nil then return entval end

 local tab=GetTable(self)

if tab then
 return tab[key]
end

 return nil
 end

 function VEHICLE:__index(key)
local val=VEHICLE[key]
if val~=nil then return val end

 local entval=ENTITY[key]
if entval~=nil then return entval end

 local tab=GetTable(self)

if tab then
 local tabval=tab[key]
if tabval~=nil then return tabval end
 end

 return nil
 end

 function NPC:__index(key)
local val=NPC[key]
if val~=nil then return val end

 local entval=ENTITY[key]
if entval~=nil then return entval end

 local tab=GetTable(self)

if tab then
 local tabval=tab[key]
if tabval~=nil then return tabval end
 end

 return nil
 end

 function NEXTBOT:__index(key)
local val=NEXTBOT[key]
if val~=nil then return val end

 local entval=ENTITY[key]
if entval~=nil then return entval end

 local tab=GetTable(self)

if tab then
 local tabval=tab[key]
if tabval~=nil then return tabval end
 end

 return nil
 end

 local __newindex=ENTITY.__newindex















 do
 function ENTITY:__newindex(key,value)
if key=="CalcAbsolutePosition"||key=="RenderOverride"||key=="m_RenderOrigin"||key=="m_RenderAngles"then
 __newindex(self,key,value)
else
 local tab=GetTable(self)

if tab then
 tab[key]=value
 end
 end
 end

 function PLAYER:__newindex(key,value)
if key=="CalcAbsolutePosition"||key=="RenderOverride"then
 __newindex(self,key,value)
else
 local tab=GetTable(self)

if tab then
 tab[key]=value
 end
 end
 end
 end

 NPC.__newindex=ENTITY.__newindex
 NEXTBOT.__newindex=ENTITY.__newindex
 VEHICLE.__newindex=ENTITY.__newindex
 WEAPON.__newindex=ENTITY.__newindex
end

do
 local ENTITY,PLAYER=FindMetaTable("Entity"),FindMetaTable("Player")
local GetTable,GetClass,AccountID,SteamID,SteamID64,UniqueID,Nick,IsBot=ENTITY.GetTable,ENTITY.GetClass,PLAYER.AccountID,PLAYER.SteamID,PLAYER.SteamID64,PLAYER.UniqueID,PLAYER.Nick,PLAYER.IsBot

 function ENTITY:GetClass()
local tab=GetTable(self)
local class=tab.GetClassCache

 if!class then
 class=GetClass(self)
tab.GetClassCache=class
 end

 return class
 end

 function PLAYER:AccountID()
local tab=GetTable(self)
local accountid=tab.GetAccountIDCache

 if!accountid then
 accountid=AccountID(self)
tab.GetAccountIDCache=accountid
 end

 return accountid
 end

 function PLAYER:SteamID()
local tab=GetTable(self)
local steamid=tab.GetSteamIDCache

 if!steamid then
 steamid=SteamID(self)
tab.GetSteamIDCache=steamid
 end

 return steamid
 end

 function PLAYER:SteamID64()
local tab=GetTable(self)
local steamid64=tab.GetSteamID64Cache

 if!steamid64 then
 steamid64=SteamID64(self)
tab.GetSteamID64Cache=steamid64
 end

 return steamid64
 end

 function PLAYER:UniqueID()
local tab=GetTable(self)
local uniqueid=tab.GetUniqueIDCache

 if!uniqueid then
 uniqueid=UniqueID(self)
tab.GetUniqueIDCache=uniqueid
 end

 return uniqueid
 end

 function PLAYER:IsBot()
local tab=GetTable(self)
local isbot=tab.GetIsBotCache

 if isbot==nil then
 isbot=IsBot(self)
tab.GetIsBotCache=isbot
 end

 return isbot
 end

 function PLAYER:Nick()
local tab=GetTable(self)
local nick=tab.GetNickCache

 if!nick then
 nick=Nick(self)

if nick~=""&&nick~="unconnected"then
 tab.GetNickCache=nick
 end
 end

 return nick
 end

 gameevent.Listen("player_changename")

hook.Add("player_changename","EntityInfo_CleanCache",function(arguments,data)
local ply=Player(data.userid)

if ply:IsValid()then
 ply.GetNickCache=nil
 end
 end,POST_HOOK)

PLAYER.Name=PLAYER.Nick
 PLAYER.GetName=PLAYER.Nick
end

do
 local ENTITY=FindMetaTable("Entity")
local PLAYER=FindMetaTable("Player")
local VECTOR=FindMetaTable("Vector")

local Vector=Vector
 local GetAimVector=PLAYER.GetAimVector
 local EyePos=ENTITY.EyePos
 local Mul=VECTOR.Mul
 local Add=VECTOR.Add

 function util.GetPlayerTrace(ply,dir)
local eyepos=EyePos(ply)

dir=dir&&Vector(dir)||GetAimVector(ply)
Mul(dir,32768)
Add(dir,eyepos)

return{
start=eyepos,
endpos=dir,
filter=ply
}
end

 local GetTable=ENTITY.GetTable
 local EyeAngles=ENTITY.EyeAngles
 local Forward=FindMetaTable("Angle").Forward

 local util_TraceLine=util.TraceLine
 local FrameNumber=FrameNumber
 local tracedata={}

function util.QuickTrace(origin,dir,filter)
tracedata.start=origin
 tracedata.endpos=origin+dir
 tracedata.filter=filter
 tracedata.output=nil

 return util_TraceLine(tracedata)
end

 function PLAYER:GetEyeTrace()
local tab=GetTable(self)

do
 local framenum=FrameNumber()

if tab.LastPlayerTrace==framenum then
 return tab.PlayerTrace
 end

 tab.LastPlayerTrace=framenum
 tracedata.output=tab.PlayerTrace
 end

 local eyepos=EyePos(self)
local dir=GetAimVector(self)
Mul(dir,32768)
Add(dir,eyepos)

tracedata.start=eyepos
 tracedata.endpos=dir
 tracedata.filter=self

 local trace=util_TraceLine(tracedata)
tab.PlayerTrace=trace

 return trace
 end

 function PLAYER:GetEyeTraceNoCursor()
local tab=GetTable(self)

do
 local framenum=FrameNumber()

if tab.LastPlayerAimTrace==framenum then
 return tab.PlayerAimTrace
 end

 tab.LastPlayerAimTrace=framenum
 tracedata.output=tab.PlayerAimTrace
 end

 local eyepos=EyePos(self)
local dir=Forward(EyeAngles(self))
Mul(dir,32768)
Add(dir,eyepos)

tracedata.start=eyepos
 tracedata.endpos=dir
 tracedata.filter=self

 local trace=util_TraceLine(tracedata)
tab.PlayerAimTrace=trace

 return trace
 end
end

 do
 local cleanupragdolls=CreateClientConVar("classicbox_cleanupragdolls","0",true)

if cleanupragdolls:GetBool()then
 hook.Add("CreateClientsideRagdoll","CleanUpRagdolls",function(entity,ragdoll)
timer.Simple(10,function()
if ragdoll:IsValid()then
 ragdoll:SetSaveValue("m_bFadingOut",true)
end
 end)
end)
end

 cvars.AddChangeCallback("classicbox_cleanupragdolls",function(convar,old,new)
if tobool(new)then
 for _,v in ipairs(ents.FindByClass("class C_ClientRagdoll"))do
 v:SetSaveValue("m_bFadingOut",true)
end

 hook.Add("CreateClientsideRagdoll","CleanUpRagdolls",function(entity,ragdoll)
timer.Simple(10,function()
if ragdoll:IsValid()then
 ragdoll:SetSaveValue("m_bFadingOut",true)
end
 end)
end)
else
 hook.Remove("CreateClientsideRagdoll","CleanUpRagdolls")
end
 end)
end

do
 local gmod_GetGamemode=gmod.GetGamemode
 local gm_cache=gmod_GetGamemode()

function gmod.GetGamemode()
if!gm_cache then
 gm_cache=gmod_GetGamemode()
end

 return gm_cache
 end

 local gamemode_name=engine.ActiveGamemode()

function engine.ActiveGamemode()
return gamemode_name
 end

 local tickinterval=engine.TickInterval()

function engine.TickInterval()
return tickinterval
 end

 local singleplayer=game.SinglePlayer()

function game.SinglePlayer()
return singleplayer
 end

 local maxplayers=game.MaxPlayers()

function game.MaxPlayers()
return maxplayers
 end

 local isdedicated=game.IsDedicated()

function game.IsDedicated()
return isdedicated
 end

 local map=game.GetMap()

function game.GetMap()
return map
 end




































 do
 local playing_demo=engine.IsPlayingDemo()

function engine.IsPlayingDemo()
return playing_demo
 end

 hook.Add("Initialize","GetMapCaching",function()
map=game.GetMap()
end,PRE_HOOK)
end
end

do
 local CONVAR=FindMetaTable("ConVar")
local GetConVar=GetConVar
 local GetFloat=CONVAR.GetFloat
 local GetString=CONVAR.GetString
 local maxplayers=game.MaxPlayers()
local maxplayers_string=tostring(maxplayers)

function GetConVarNumber(name)
if name=="maxplayers"then return maxplayers end

 local convar=GetConVar(name)
return convar&&GetFloat(convar)||0
 end

 function GetConVarString(name)
if name=="maxplayers"then return maxplayers_string end

 local convar=GetConVar(name)
return convar&&GetString(convar)||""
end
end

do
 local islinux=system.IsLinux()

function system.IsLinux()
return islinux
 end

 local isosx=system.IsOSX()

function system.IsOSX()
return isosx
 end

 local iswindows=system.IsWindows()

function system.IsWindows()
return iswindows
 end

 local country=system.GetCountry()

function system.GetCountry()
return country
 end

 if system.BatteryPower()==255 then
 function system.BatteryPower()
return 255
 end
 end
end

 do
 local dxlevel=render.GetDXLevel()

function render.GetDXLevel()
return dxlevel
 end

 local supportshdr=dxlevel>=80

 function render.SupportsHDR()
return supportshdr
 end

 local supportspixel1_4=render.SupportsPixelShaders_1_4()

function render.SupportsPixelShaders_1_4()
return supportspixel1_4
 end

 local supportspixel2_0=render.SupportsPixelShaders_2_0()

function render.SupportsPixelShaders_2_0()
return supportspixel2_0
 end

 local supportsvertex2_0=render.SupportsVertexShaders_2_0()

function render.SupportsVertexShaders_2_0()
return supportsvertex2_0
 end
end

do
 function widgets.PlayerTick()

end

 function widgets.RenderMe()

end

 hook.Remove("OnEntityCreated","CreateWidgets")
hook.Remove("EntityRemoved","RemoveWidgets")
end

do
 local inext=ipairs({})
local EntityCache=nil

 function ents.Iterator()
if EntityCache==nil then EntityCache=ents.GetAll()end
 return inext,EntityCache,0
 end

 local player_GetAll=player.GetAll
 local PlayerCache=nil

 function InvalidateInternalEntityCache(is_ply)
EntityCache=nil

 if is_ply then
 PlayerCache=nil
 end
 end

 function player.Iterator()
if PlayerCache==nil then PlayerCache=player_GetAll()end
 return inext,PlayerCache,0
 end

 function player.GetCount()
if PlayerCache==nil then PlayerCache=player_GetAll()end
 return#PlayerCache
 end

 local player_Iterator=player.Iterator

 function player.GetAll()
local tab={}

for k,v in player_Iterator()do
 tab[k]=v
 end

 return tab
 end
end





 do

 local ENTITY=FindMetaTable("Entity")

hook.Add("PreRegisterSENT","Base_DrawOptimization",function(ent,class)
if class=="base_ai"||class=="base_anim"||class=="base_nextbot"then
 ent.Draw=ENTITY.DrawModel
 end
 end)

hook.Add("PreRegisterSWEP","Base_DrawOptimization",function(swep,class)
if class=="weapon_base"then
 swep.DrawWorldModel=ENTITY.DrawModel
 swep.DrawWorldModelTranslucent=ENTITY.DrawModel
 end
 end)
end

do

 hook.Add("PreRegisterSWEP","Base_ToolgunOptimization",function(swep,class)
if class=="gmod_tool"then
 function swep:SetupDataTables()
self:NetworkVar("Int",0,"Stage")
self:NetworkVar("Int",1,"Operation")
self:NetworkVar("Entity",0,"TargetEntity1")
self:NetworkVar("Entity",1,"TargetEntity2")
self:NetworkVar("Entity",2,"TargetEntity3")
self:NetworkVar("Entity",3,"TargetEntity4")
end
 end
 end)

hook.Add("PreRegisterTOOL","Base_ToolgunOptimization",function(tool,class)
if!ToolObj.PatchedNetworking then
 function ToolObj:SetStage(i)



end

 function ToolObj:GetStage()
return self:GetWeapon():GetStage()
end

 function ToolObj:SetOperation(i)



end

 function ToolObj:GetOperation()
return self:GetWeapon():GetOperation()
end

 ToolObj.PatchedNetworking=true
 end
 end)
end

do

 local ENTITY=FindMetaTable("Entity")
local PLAYER=FindMetaTable("Player")
local network_strings={}
local bit_count=0

































































































































































































































































































 do
 local cbvars={}
local ent_index=ENTITY.EntIndex

 local read_types={
[0]=function()end,
[1]=function()return net.ReadAngle()end,
[2]=function()return net.ReadBool()end,
[3]=function()return net.ReadString()end,
[4]=function()return net.ReadVector()end,
[5]=function()return net.ReadInt(16)end,
[6]=function()return net.ReadInt(32)end,
[7]=function()return net.ReadFloat()end
}

function PLAYER:GetCBAngle(key,default)
local plyvars=cbvars[ent_index(self)]

if plyvars then
 local value=plyvars[network_strings[key]]

if value~=nil then
 return value
 end
 end

 if default~=nil then
 return default
 end

 return Angle(0,0,0)
end

 function PLAYER:GetCBVector(key,default)
local plyvars=cbvars[ent_index(self)]

if plyvars then
 local value=plyvars[network_strings[key]]

if value~=nil then
 return value
 end
 end

 if default~=nil then
 return default
 end

 return Vector(0,0,0)
end

 function PLAYER:GetCBBool(key,default)
local plyvars=cbvars[ent_index(self)]

if plyvars then
 local value=plyvars[network_strings[key]]

if value~=nil then
 return value
 end
 end

 if default~=nil then
 return default
 end

 return false
 end

 function PLAYER:GetCBFloat(key,default)
local plyvars=cbvars[ent_index(self)]

if plyvars then
 local value=plyvars[network_strings[key]]

if value~=nil then
 return value
 end
 end

 if default~=nil then
 return default
 end

 return 0
 end

 PLAYER.GetCBInt=PLAYER.GetCBFloat

 function PLAYER:GetCBString(key,default)
local plyvars=cbvars[ent_index(self)]

if plyvars then
 local value=plyvars[network_strings[key]]

if value~=nil then
 return value
 end
 end

 if default~=nil then
 return default
 end

 return ""
end

 function PLAYER:GetCBVar(key,default)
local plyvars=cbvars[ent_index(self)]

if plyvars then
 local value=plyvars[network_strings[key]]

if value~=nil then
 return value
 end
 end

 return default
 end

 function PLAYER:GetCBVarTable()
local plyvars=cbvars[ent_index(self)]

if plyvars then
 local copy={}

for key,index in pairs(network_strings)do
 local value=plyvars[index]

if value~=nil then
 copy[key]=value
 end
 end

 return copy
 end

 return{}
end

 net.Receive("classicbox_networkstrings",function()
bit_count=net.ReadUInt(6)

while net.BytesLeft()>0 do
 network_strings[net.ReadString()]=net.ReadUInt(bit_count)
end
 end)

net.Receive("classicbox_netvars",function()
while net.BytesLeft()>0 do
 local index=net.ReadUInt(MAX_PLAYER_BITS)
local plyvars=cbvars[index]

if!plyvars then
 plyvars={}
cbvars[index]=plyvars
 end

 for i=1,net.ReadUInt(bit_count)do
 plyvars[net.ReadUInt(bit_count)]=read_types[net.ReadUInt(3)]()
end
 end
 end)

net.Receive("classicbox_clearnetvars",function()
cbvars[net.ReadUInt(MAX_PLAYER_BITS)]=nil
 end)
end
end

do
 local PLAYER=FindMetaTable("Player")

hook.Add("PostGamemodeLoaded","PlayerLimitsNetworking_Optimization",function()

function PLAYER:GetCount(str,minus)
do
 return PLAYER.GetCBInt(self,"Count.".. str)
end



























 end
 end)


function PLAYER:GetUserGroup()
return PLAYER.GetCBString(self,"UserGroup","user")
end






end

do

 hook.Add("PreRegisterSENT","Base_LookedOptimization",function(ent,class)
if class~="base_gmodentity"then return end

 function ent:SetOverlayText(text)
self:SetNW2String("GModOverlayText",text)
end

 function ent:GetOverlayText()
local txt=self:GetNW2String("GModOverlayText")

if txt==""then
 return ""
end

 if game.SinglePlayer()then
 return txt
 end

 local player_name=self:GetPlayerName()

if!player_name||player_name==""then
 return txt
 end

 return txt .. "\n(".. player_name .. ")"
end

 function ent:SetPlayer(ply)
self.Founder=ply
 self:SetCreator(ply)

if IsValid(ply)then
 self:SetNW2String("FounderName",ply:Nick())
self.FounderSID=ply:SteamID64()
self.FounderIndex=ply:UniqueID()
else
 self:SetNW2String("FounderName","")
self.FounderSID=nil
 self.FounderIndex=nil
 end
 end

 function ent:GetPlayerName()
local ply=self:GetPlayer()

if IsValid(ply)then
 return ply:Nick()
end

 return self:GetNW2String("FounderName")
end
 end)
end

 do
 hook.Add("PreRegisterSENT","BaseEffect_Optimization",function(ent,class)
if class=="prop_effect"then
 local draw_effects=cvars.Bool("cl_draweffectrings",true)

cvars.AddChangeCallback("cl_draweffectrings",function(convar,old,new)
draw_effects=tobool(new)
end)

function ent:DrawTranslucent()
if!draw_effects then
 return
 end

 local weapon=LocalPlayer():GetActiveWeapon()
if!weapon:IsValid()then return end

 local class=weapon:GetClass()
if class~="weapon_physgun"&&class~="gmod_tool"then return end

 local tab=self:GetTable()
render.SetMaterial(tab.BeingLookedAtByLocalPlayer(self)&&tab.GripMaterialHover||tab.GripMaterial)
render.DrawSprite(self:GetPos(),16,16,color_white)
end
 end
 end)

hook.Add("PreRegisterSENT","BaseLight_Optimization",function(ent,class)
if class~="gmod_light"then return end

 local light=Material("sprites/light_ignorez")
local color_alpha=Color(255,255,255,0)

local disable_render=CreateClientConVar("classicbox_lightsdisable","0",true):GetBool()
DEFINE_BASECLASS("base_gmodentity")

cvars.AddChangeCallback("classicbox_lightsdisable",function(convar,old,new)
disable_render=tobool(new)
end)

function ent:DrawEffects()
local tab=self:GetTable()
if!tab.GetOn(self)||disable_render then return end

 local lightpos=self:GetPos()

local visible=util.PixelVisible(lightpos,4,tab.PixVis)
if visible<0.1 then return end

 local color=self:GetColor()
color.a=64

 color_alpha.a=255*visible
 render.SetMaterial(light)

local up=self:GetUp()
local pos_copy=Vector(lightpos)
local up_copy=Vector(up)
up_copy:Mul(2)
pos_copy:Sub(up_copy)

render.DrawSprite(pos_copy,8,8,color_alpha)

up_copy:Mul(2)
pos_copy:Set(lightpos)
pos_copy:Sub(up_copy)
render.DrawSprite(pos_copy,8,8,color_alpha)

up_copy:Set(up)
up_copy:Mul(6)
pos_copy:Set(lightpos)
pos_copy:Sub(up_copy)
render.DrawSprite(pos_copy,8,8,color_alpha)

up:Mul(5)
lightpos:Sub(up)
render.DrawSprite(lightpos,64,64,color)
end

 function ent:Think()
BaseClass.Think(self)

if self:IsDormant()then
 return
 end

 local tab=self:GetTable()
if!tab.GetOn(self)||disable_render then return end

 local dlight=DynamicLight(self:EntIndex(),tab.GetLightWorld(self))
local size=tab.GetLightSize(self)
local bright=tab.GetBrightness(self)
local color=self:GetColor()

if!game.SinglePlayer()then
 size=math.Clamp(size,0,1024)
bright=math.Clamp(bright,0,6)
end

 dlight.Pos=self:GetPos()
dlight.r=color.r
 dlight.g=color.g
 dlight.b=color.b
 dlight.Brightness=bright
 dlight.Decay=size*5
 dlight.Size=size
 dlight.DieTime=CurTime()+1
 dlight.nomodel=tab.GetLightModels(self)
end
 end)

hook.Add("PreRegisterSENT","BaseHoverball_Optimization",function(ent,class)
if class~="gmod_hoverball"then return end

 local color_hoverball=Color(70,180,255)
local color_glow=Color(70,180,255)

function ent:DrawEffects()
local tab=self:GetTable()
if!tab.GetEnabled(self)then return end

 local offset=self:GetPos()
local diff=EyePos()
diff:Negate()
diff:Add(offset)
diff:Normalize()
diff:Mul(2)

render.SetMaterial(tab.Glow)
render.DrawSprite(offset - diff,22,22,color_hoverball)

local distance=math.Clamp(math.abs((tab.GetTargetZ(self)- offset.z)*math.sin(CurTime()*20))*0.05,0,1)
color_glow.r=70*distance
 color_glow.g=180*distance
 color_glow.b=255*distance

 diff:Mul(2)
diff:Add(offset)
render.DrawSprite(diff,48,48,color_glow)
render.DrawSprite(diff,52,52,color_glow)
end
 end)

hook.Add("PreRegisterSENT","BaseThruster_Optimization",function(ent,class)
if class~="gmod_thruster"then return end

 local effects_cache={}

local function GetCachedTable(thruster,tab)
local effect_name=tab.GetEffect(thruster)

if effect_name==""||effect_name=="none"then return end
 local effects_tab=list.GetForEdit("ThrusterEffects")

local effect=effects_tab[effects_cache[effect_name]]
if effect then return effect end

 for k,v in pairs(effects_tab)do
 if v.thruster_effect==effect_name then
 effects_cache[effect_name]=k
 return v
 end
 end
 end

 local draw_effects=cvars.Bool("cl_drawthrusterseffects",true)
DEFINE_BASECLASS("base_gmodentity")

cvars.AddChangeCallback("cl_drawthrusterseffects",function(convar,old,new)
draw_effects=tobool(new)
end)

function ent:Think()
BaseClass.Think(self)

if self:IsDormant()then
 return
 end

 local tab=self:GetTable()
if!tab.IsOn(self)then tab.OnStart=nil return end
 tab.OnStart=tab.OnStart||CurTime()

tab.ShouldDraw=draw_effects
 if draw_effects==false then return end

 local effect_tab=GetCachedTable(self,tab)
if!effect_tab then return end

 local effect_think=effect_tab.effectThink
 if!effect_think then return end

 effect_think(self)
end

 function ent:DrawEffects()
local tab=self:GetTable()
if!tab.IsOn(self)||tab.ShouldDraw==false then return end

 local effect_tab=GetCachedTable(self,tab)
if!effect_tab then return end

 local effect_draw=effect_tab.effectDraw
 if!effect_draw then return end

 effect_draw(self)
end
 end)

hook.Add("PreRegisterSENT","BaseEmmiter_Optimization",function(ent,class)
if class~="gmod_emitter"then return end

 local disable_render=CreateClientConVar("classicbox_emittersdisable","0",true):GetBool()
DEFINE_BASECLASS("base_gmodentity")

cvars.AddChangeCallback("classicbox_emittersdisable",function(convar,old,new)
disable_render=tobool(new)
end)

function ent:Think()
BaseClass.Think(self)

if self:IsDormant()then
 return
 end

 local tab=self:GetTable()
if!tab.GetOn(self)||disable_render then return end

 local curtime=CurTime()
if(tab.Delay||0)>curtime then return end
 tab.Delay=curtime+tab.GetDelay(self)

local effect_table=list.GetForEdit("EffectType")[tab.GetEffect(self)]
if!effect_table then return end

 local angle=self:GetAngles()
local pos=angle:Forward()
pos:Mul(12)
pos:Add(self:GetPos())

effect_table.func(self,pos,angle,tab.GetScale(self))
end
 end)
end

 do
 hook.Add("Initialize","MatProxy_Optimization",function()
local MATERIAL=FindMetaTable("IMaterial")
local SetVector=MATERIAL.SetVector

 local ENTITY=FindMetaTable("Entity")
local GetTable=ENTITY.GetTable
 local GetRagdollOwner=ENTITY.GetRagdollOwner
 local IsRagdoll=ENTITY.IsRagdoll
 local IsValid=ENTITY.IsValid

 local color_fallback=Vector(62/ 255,88/ 255,106/ 255)

matproxy.Add({
name="PlayerColor",
init=function(self,mat,values)
self.ResultTo=values.resultvar
 end,
bind=function(self,mat,ent)
if!IsValid(ent)then return end

 if IsRagdoll(ent)then
 local owner=GetRagdollOwner(ent)
if IsValid(owner)then ent=owner end
 end

 local GetPlayerColor=ent.GetPlayerColor
 SetVector(mat,self.ResultTo,GetPlayerColor&&GetPlayerColor(ent)||color_fallback)
end
})

local VECTOR=FindMetaTable("Vector")
local PLAYER=FindMetaTable("Player")
local GetOwner=ENTITY.GetOwner
 local GetWeaponColor=PLAYER.GetWeaponColor
 local Add=VECTOR.Add

 local CurTime=CurTime
 local getmetatable=getmetatable
 local math_sin=math.sin

 matproxy.Add({
name="PlayerWeaponColor",
init=function(self,mat,values)
self.ResultTo=values.resultvar
 end,
bind=function(self,mat,ent)
if!IsValid(ent)then return end

 local owner=GetOwner(ent)
if getmetatable(owner)~=PLAYER then return end

 local color=GetWeaponColor(owner)
local mul_color=color*(1+math_sin(CurTime()*5)*0.5)
Add(mul_color,color)

SetVector(mat,self.ResultTo,mul_color)
end
})

local RealTime=RealTime
 local SetFloat=MATERIAL.SetFloat

 matproxy.Add({
name="SkyPaint",
bind=function(self,mat)
local sky_paint=g_SkyPaint
 if!sky_paint||!IsValid(sky_paint)then return end

 mat:SetVector("$TOPCOLOR",sky_paint:GetDTVector(0))
mat:SetVector("$BOTTOMCOLOR",sky_paint:GetDTVector(1))
mat:SetVector("$DUSKCOLOR",sky_paint:GetDTVector(4))
mat:SetFloat("$DUSKSCALE",sky_paint:GetDTFloat(2))
mat:SetFloat("$DUSKINTENSITY",sky_paint:GetDTFloat(3))
mat:SetFloat("$FADEBIAS",sky_paint:GetDTFloat(0))
mat:SetFloat("$HDRSCALE",sky_paint:GetDTFloat(1))
mat:SetVector("$SUNNORMAL",sky_paint:GetDTVector(2))
mat:SetVector("$SUNCOLOR",sky_paint:GetDTVector(3))
mat:SetFloat("$SUNSIZE",sky_paint:GetDTFloat(4))

if sky_paint:GetDTBool(0)then
 mat:SetInt("$STARLAYERS",sky_paint:GetDTInt(0))

local star=sky_paint:GetDTAngle(0)
mat:SetFloat("$STARSCALE",star[1])
mat:SetFloat("$STARFADE",star[2])

local star_pos=star[3]
mat:SetFloat("$STARPOS",star_pos*RealTime())
mat:SetTexture("$STARTEXTURE",sky_paint:GetDTString(0))

self.bind=function(self,mat)
local sky_paint=g_SkyPaint
 if!sky_paint||!IsValid(sky_paint)then return end

 SetFloat(mat,"$STARPOS",star_pos*RealTime())
end
 else
 mat:SetInt("$STARLAYERS",0)
self.bind=nil
 end
 end
})
end)
end

do
 hook.Add("InitPostEntity","RemoveGarbageHooks",function()
local hookstable=hook.GetTable()

local function RemoveHooks(hookname)
local hooks=hookstable[hookname]

if hooks then
 for identifier,_ in pairs(hooks)do
 hook.Remove(hookname,identifier)
end
 end
 end

 RemoveHooks("CreateTeams")
RemoveHooks("PreGamemodeLoaded")
RemoveHooks("OnGamemodeLoaded")
RemoveHooks("PostGamemodeLoaded")
RemoveHooks("Initialize")
RemoveHooks("InitPostEntity")
end,POST_HOOK)
end

do
 local ENTITY=FindMetaTable("Entity")
ENTITY.GetNetworked2Angle=ENTITY.GetNW2Angle
 ENTITY.GetNetworked2Bool=ENTITY.GetNW2Bool
 ENTITY.GetNetworked2Entity=ENTITY.GetNW2Entity
 ENTITY.GetNetworked2Float=ENTITY.GetNW2Float
 ENTITY.GetNetworked2Int=ENTITY.GetNW2Int
 ENTITY.GetNetworked2String=ENTITY.GetNW2String
 ENTITY.GetNetworked2Var=ENTITY.GetNW2Var
 ENTITY.GetNetworked2VarProxy=ENTITY.GetNW2VarProxy
 ENTITY.GetNetworked2VarTable=ENTITY.GetNW2VarTable
 ENTITY.GetNetworked2Vector=ENTITY.GetNW2Vector
 ENTITY.GetNetworkedAngle=ENTITY.GetNWAngle
 ENTITY.GetNetworkedBool=ENTITY.GetNWBool
 ENTITY.GetNetworkedEntity=ENTITY.GetNWEntity
 ENTITY.GetNetworkedFloat=ENTITY.GetNWFloat
 ENTITY.GetNetworkedInt=ENTITY.GetNWInt
 ENTITY.GetNetworkedString=ENTITY.GetNWString
 ENTITY.GetNetworkedVarTable=ENTITY.GetNWVarTable
 ENTITY.GetNetworkedVector=ENTITY.GetNWVector
 ENTITY.SetNetworked2Angle=ENTITY.SetNW2Angle
 ENTITY.SetNetworked2Bool=ENTITY.SetNW2Bool
 ENTITY.SetNetworked2Entity=ENTITY.SetNW2Entity
 ENTITY.SetNetworked2Float=ENTITY.SetNW2Float
 ENTITY.SetNetworked2Int=ENTITY.SetNW2Int
 ENTITY.SetNetworked2String=ENTITY.SetNW2String
 ENTITY.SetNetworked2Var=ENTITY.SetNW2Var
 ENTITY.SetNetworked2Vector=ENTITY.SetNW2Vector
 ENTITY.SetNetworkedAngle=ENTITY.SetNWAngle
 ENTITY.SetNetworkedBool=ENTITY.SetNWBool
 ENTITY.SetNetworkedEntity=ENTITY.SetNWEntity
 ENTITY.SetNetworkedFloat=ENTITY.SetNWFloat
 ENTITY.SetNetworkedInt=ENTITY.SetNWInt
 ENTITY.SetNetworkedNumber=ENTITY.SetNWFloat
 ENTITY.SetNetworkedString=ENTITY.SetNWString
 ENTITY.SetNetworkedVarProxy=ENTITY.SetNWVarProxy
 ENTITY.SetNetworkedVector=ENTITY.SetNWVector
 ENTITY.IsOnGround=ENTITY.OnGround
end

do
 local return_true=function()return true end
 local return_false=function()return false end

 local ENTITY=FindMetaTable("Entity")
ENTITY.IsNextBot=return_false
 ENTITY.IsNPC=return_false
 ENTITY.IsPlayer=return_false
 ENTITY.IsVehicle=return_false
 ENTITY.IsWeapon=return_false

 local NEXTBOT=FindMetaTable("NextBot")
NEXTBOT.IsNextBot=return_true
 NEXTBOT.IsNPC=return_false
 NEXTBOT.IsPlayer=return_false
 NEXTBOT.IsVehicle=return_false
 NEXTBOT.IsWeapon=return_false

 local NPC=FindMetaTable("NPC")
NPC.IsNextBot=return_false
 NPC.IsNPC=return_true
 NPC.IsPlayer=return_false
 NPC.IsVehicle=return_false
 NPC.IsWeapon=return_false

 local PLAYER=FindMetaTable("Player")
PLAYER.IsNextBot=return_false
 PLAYER.IsNPC=return_false
 PLAYER.IsPlayer=return_true
 PLAYER.IsVehicle=return_false
 PLAYER.IsWeapon=return_false

 local VEHICLE=FindMetaTable("Vehicle")
VEHICLE.IsNextBot=return_false
 VEHICLE.IsNPC=return_false
 VEHICLE.IsPlayer=return_false
 VEHICLE.IsVehicle=return_true
 VEHICLE.IsWeapon=return_false

 local WEAPON=FindMetaTable("Weapon")
WEAPON.IsNextBot=return_false
 WEAPON.IsNPC=return_false
 WEAPON.IsPlayer=return_false
 WEAPON.IsVehicle=return_false
 WEAPON.IsWeapon=return_true

 if game.IsDedicated()then
 PLAYER.IsListenServerHost=return_false
 end
end
