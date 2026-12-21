-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/find.lua

local checkluatype=SF.CheckLuaType


SF.Permissions.registerPrivilege("find","Find","Allows the user to access the find library")





SF.RegisterLibrary("find")

return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end

local find_library=instance.Libraries.find
local owrap,ounwrap=instance.WrapObject,instance.UnwrapObject
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap
local plywrap=instance.Types.Player.Wrap

local vunwrap1,vunwrap2,vunwrap3,vunwrap4
instance:AddHook("initialize",function()
vunwrap1,vunwrap2,vunwrap3,vunwrap4=vec_meta.QuickUnwrap1,vec_meta.QuickUnwrap2,vec_meta.QuickUnwrap3,vec_meta.QuickUnwrap4
end)

local function convert(results,func)
local t={}
if func~=nil then
 checkluatype(func,TYPE_FUNCTION,1)
for i=1,#results do
 local e=owrap(results[i])
if e&&func(e)then
 t[#t+1]=e
 end
 end
 else
 for i=1,#results do
 local e=owrap(results[i])
if e then
 t[#t+1]=e
 end
 end
 end
 return t
end

local function convertIter(iter,func)
local t={}
if func~=nil then
 checkluatype(func,TYPE_FUNCTION,1)
for _,v in iter()do
 local e=owrap(v)
if e&&func(e)then
 t[#t+1]=e
 end
 end
 else
 for _,v in iter()do
 local e=owrap(v)
if e then
 t[#t+1]=e
 end
 end
 end
 return t
end






function find_library.inBox(min,max,filter)
checkpermission(instance,nil,"find")

return convert(ents.FindInBox(vunwrap1(min),vunwrap2(max)),filter)
end






function find_library.inSphere(center,radius,filter)
checkpermission(instance,nil,"find")
checkluatype(radius,TYPE_NUMBER)

return convert(ents.FindInSphere(vunwrap1(center),radius),filter)
end








function find_library.inCone(pos,dir,distance,radius,filter)
checkpermission(instance,nil,"find")
checkluatype(distance,TYPE_NUMBER)
checkluatype(radius,TYPE_NUMBER)

return convert(ents.FindInCone(vunwrap1(pos),vunwrap2(dir),distance,radius),filter)
end








function find_library.inRay(startpos,endpos,mins,maxs,filter)
checkpermission(instance,nil,"find")

startpos=vunwrap1(startpos)
endpos=vunwrap2(endpos)

if mins~=nil||maxs~=nil then
 mins=vunwrap3(mins)
maxs=vunwrap4(maxs)
end

 return convert(ents.FindAlongRay(startpos,endpos,mins,maxs),filter)
end





function find_library.byClass(class,filter)
checkpermission(instance,nil,"find")
checkluatype(class,TYPE_STRING)

return convert(ents.FindByClass(class),filter)
end





function find_library.byName(name,filter)
checkpermission(instance,nil,"find")
checkluatype(name,TYPE_STRING)

return convert(ents.FindByName(name),filter)
end





function find_library.byModel(model,filter)
checkpermission(instance,nil,"find")
checkluatype(model,TYPE_STRING)

return convert(ents.FindByModel(model),filter)
end
















function find_library.allPlayers(filter)
checkpermission(instance,nil,"find")

return convertIter(player.Iterator,filter)
end




function find_library.all(filter)
checkpermission(instance,nil,"find")

return convertIter(ents.Iterator,filter)
end





function find_library.closest(ents,pos)
local closest=math.huge
 local closestent

 for k,v in pairs(ents)do
 local d=v:getPos():getDistanceSqr(pos)
if d<closest then
 closest=d
 closestent=v
 end
 end

 return closestent
end






function find_library.sortByClosest(ents,pos,furthest)
local distances={}
for i=1,#ents do
 distances[i]={ents[i]:getPos():getDistanceSqr(pos),ents[i]}
end
 local sortfunc
 if furthest then
 sortfunc=function(a,b)return a[1]>b[1]end
 else
 sortfunc=function(a,b)return a[1]<b[1]end
 end
 table.sort(distances,sortfunc)
local ret={}
for i=1,#distances do
 ret[i]=distances[i][2]
end
 return ret
end






function find_library.playersByName(name,casesensitive,exact)
checkpermission(instance,nil,"find")
checkluatype(name,TYPE_STRING)
if casesensitive~=nil then checkluatype(casesensitive,TYPE_BOOL)end
 if exact~=nil then checkluatype(exact,TYPE_BOOL)end

 local ret={}
local getName
 if casesensitive then
 getName=function(ply)return ply:GetName()end
 else
 name=string.lower(name)
getName=function(ply)return string.lower(ply:GetName())end
 end

 if exact then
 for k,ply in ipairs(player.GetAll())do
 if getName(ply)==name then
 ret[#ret+1]=plywrap(ply)
end
 end
 else
 for k,ply in ipairs(player.GetAll())do
 if string.find(getName(ply),name,1,true)then
 ret[#ret+1]=plywrap(ply)
end
 end
 end

 return ret
end




function find_library.playerBySteamID(steamid)
local found=player.GetBySteamID(steamid)
if found then return plywrap(found)end
end




function find_library.playerBySteamID64(steamid)
local found=player.GetBySteamID64(steamid)
if found then return plywrap(found)end
end




function find_library.getMapCreatedEntity(num)
checkluatype(num,TYPE_NUMBER)
return owrap(ents.GetMapCreatedEntity(num))
end

end
