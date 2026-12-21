-- oink.industries
-- lua source: addons/primitive/lua/primitive/core/util.lua

local CreateEntity

local function capitalize(s)
return string.upper(string.sub(s,1,1)).. string.sub(s,2)
end

function Primitive.funcs.registerClass(name,class,spawnlist)
class.Type="anim"
class.Base="primitive_base"

class.Name=string.lower(name)
if!string.StartWith(class.Name,"primitive_")then class.Name="primitive_".. class.Name end

 class.PrintName=string.gsub(string.gsub(class.Name,"_"," "),"%a[^%s]*",capitalize)

if class.AdminOnly==nil then class.AdminOnly=false end

 scripted_ents.Register(class,class.Name)

Primitive.classes[class.Name]=spawnlist||true







 do
 killicon.AddAlias(class.Name,"prop_physics")

hook.Run("Primitive_RefreshMenu")
end
end

 do
 hook.Add("Primitive_PreRefreshMenu","Primitive_AddSpawnlists",function(globalSpawnlist)
for _class,spawnlist in pairs(Primitive.classes)do




 table.insert(globalSpawnlist,spawnlist)
end
 end)
end














































































do
 local output

 local function printLog()
MsgC(Color(255,255,0),"Primitive Log -> ".. os.date("%H:%M:%S - %d/%m/%Y",os.time()),"\n")

for ent,msg in pairs(output)do
 if IsValid(ent)then
 if CPPI then
 Msg("\t")
MsgC(color_white,tostring(ent:CPPIGetOwner()),"\n")
end

 Msg("\t")
MsgC(color_white,tostring(ent),"\n")

local red=Color(255,0,0)
local err

 for i=1,#msg do
 if msg[i]==true then
 err=true
 else
 Msg("\t\t")
MsgC(err&&red||color_white,msg[i],"\n")
err=nil
 end
 end
 end
 end

 output=nil

 timer.Remove("primitive_log")
end


 Primitive.funcs.log=function(ent,msg,err)
if!output then output={}end

 if!output[ent]then output[ent]={}end

 output[ent][#output[ent]+1]=err
 output[ent][#output[ent]+1]=string.format("%s",msg)

if!timer.Exists("primitive_log")then
 timer.Create("primitive_log",0.015,1,printLog)
return
 end

 timer.Adjust("primitive_log",0.015)
end
end

cleanup.Register("primitive")
