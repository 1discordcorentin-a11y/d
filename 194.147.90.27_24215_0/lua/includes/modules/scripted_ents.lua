-- oink.industries
-- lua source: lua/includes/modules/scripted_ents.lua






module("scripted_ents",package.seeall)

local Aliases={}
local SEntList={}

local BaseClasses={}
BaseClasses[ "anim"]="base_anim"
BaseClasses[ "point"]="base_point"
BaseClasses[ "brush"]="base_brush"
BaseClasses[ "filter"]="base_filter"





local function TableInherit(t,base)

for k,v in pairs(base)do

 if t[ k]==nil then
 t[ k]=v
 elseif k!="BaseClass"&&istable(t[ k])&&istable(v)then
 TableInherit(t[ k],v)
end

 end

 t[ "BaseClass"]=base

 return t

end





function IsBasedOn(name,base)
local t=GetStored(name)
if!t then return false end
 if t.Base==name then return false end

 if t.Base==base then return true end
 return IsBasedOn(t.Base,base)
end

function Register(t,name)

if hook.Run("PreRegisterSENT",t,name)==false then return end

 if isstring(t.ClassNameOverride)then name=t.ClassNameOverride end

 local Base=t.Base
 if!Base then Base=BaseClasses[ t.Type]end

 local old=SEntList[ name]
local tab={}

tab.type=t.Type
 tab.t=t
 tab.isBaseType=true
 tab.Base=Base
 tab.t.ClassName=name

 if!Base then
 Msg("WARNING: Scripted entity ".. name .. " has an invalid base entity!\n")
end

 SEntList[ name]=tab


 if!t.DisableDuplicator then
 duplicator.Allow(name)
end





 if old!=nil then




 for _,entity in ipairs(ents.FindByClass(name))do




 table.Merge(entity,tab.t)




if entity.OnReloaded then
 entity:OnReloaded()
end

 end


 for _,e in ents.Iterator()do
 if IsBasedOn(e:GetClass(),name)then

 table.Merge(e,Get(e:GetClass()))

if e.OnReloaded then
 e:OnReloaded()
end
 end
 end

 end

 if!t.Spawnable then return end

 list.Set("SpawnableEntities",name,{

PrintName=t.PrintName,
ClassName=name,
Category=t.Category,


NormalOffset=t.NormalOffset,
DropToFloor=t.DropToFloor,
Author=t.Author,
AdminOnly=t.AdminOnly,
Information=t.Information,
ScriptedEntityType=t.ScriptedEntityType,
IconOverride=t.IconOverride,
SubCategory=t.SubCategory
})

end




function OnLoaded()






for k,v in pairs(SEntList)do

 baseclass.Set(k,Get(k))

end

end

function Get(name,retval)


if Aliases[ name]then
 name=Aliases[ name]
end

 if SEntList[ name]==nil then return nil end


 local retval=retval||{}
for k,v in pairs(SEntList[ name].t)do
 if istable(v)then
 retval[ k]=table.Copy(v)
else
 retval[ k]=v
 end
 end


 if SEntList[ name].Base!=name then

 local base=Get(SEntList[ name].Base)

if!base then
 Msg("ERROR: Trying to derive entity ".. tostring(name).. " from non existant entity ".. tostring(SEntList[ name].Base).. "!\n")
else
 retval=TableInherit(retval,base)
end

 end

 return retval

end

function GetType(name)

for k,v in pairs(BaseClasses)do
 if name==v then return k end
 end

 local ent=SEntList[ name]
if ent==nil then return nil end

 if ent.type then
 return ent.type
 end

 if ent.Base then
 return GetType(ent.Base)
end

 return nil

end





function GetStored(name)
return SEntList[ name]
end





function GetList()
local result={}

for k,v in pairs(SEntList)do
 result[ k]=v
 end

 return result
end

function GetSpawnable()

local result={}

for k,v in pairs(SEntList)do

 local tab=v.t

 if tab.Spawnable then
 table.insert(result,tab)
end

 end

 return result

end

function Alias(From,To)

Aliases[ From]=To

end

function GetMember(entity_name,membername)

if!entity_name then return end

 local ent=SEntList[ entity_name]

if!ent then return end

 local member=ent.t[ membername]
if member!=nil then return member end


 if entity_name==ent.Base then return end

 return GetMember(ent.Base,membername)

end
