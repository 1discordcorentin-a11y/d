-- oink.industries
-- lua source: lua/includes/modules/weapons.lua

module("weapons",package.seeall)

local WeaponList={}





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

if hook.Run("PreRegisterSWEP",t,name)==false then return end

 if isstring(t.ClassNameOverride)then name=t.ClassNameOverride end

 local old=WeaponList[ name]
t.ClassName=name
 WeaponList[ name]=t



 list.Set("Weapon",name,{
ClassName=name,
PrintName=t.PrintName||name,
Category=t.Category||"#spawnmenu.category.other",
Spawnable=t.Spawnable,
AdminOnly=t.AdminOnly,
ScriptedEntityType=t.ScriptedEntityType,
IconOverride=t.IconOverride,
SubCategory=t.SubCategory
})


if!t.DisableDuplicator then
 duplicator.Allow(name)
end





 if old!=nil then


 for _,e in ents.Iterator()do
 local class=e:GetClass()

if class==name then



 table.Merge(e,t)




if e.OnReloaded then
 e:OnReloaded()
end
 end

 if IsBasedOn(class,name)then
 table.Merge(e,Get(class))

if e.OnReloaded then
 e:OnReloaded()
end
 end
 end

 end

end




function OnLoaded()






for k,v in pairs(WeaponList)do

 baseclass.Set(k,Get(k))

end

end





function Get(name,retval)

local Stored=GetStored(name)
if!Stored then return nil end


 local retval=retval||{}
for k,v in pairs(Stored)do
 if istable(v)then
 retval[ k]=table.Copy(v)
else
 retval[ k]=v
 end
 end
 retval.Base=retval.Base||"weapon_base"



if retval.Base!=name then

 local base=Get(retval.Base)

if!base then
 Msg("ERROR: Trying to derive weapon ".. tostring(name).. " from non existant SWEP ".. tostring(retval.Base).. "!\n")
else
 retval=TableInherit(retval,base)
end

 end

 return retval
end





function GetStored(name)
return WeaponList[ name]
end





function GetList()
local result={}

for k,v in pairs(WeaponList)do
 table.insert(result,v)
end

 return result
end
