-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/trace.lua

local checkluatype=SF.CheckLuaType


SF.Permissions.registerPrivilege("trace.decal","Decal Trace","Allows the user to apply decals with traces")

local plyDecalBurst=SF.BurstObject("decals","decals",50,50,"Rate decals can be created per second.","Number of decals that can be created in a short time.")

local math_huge=math.huge





SF.RegisterLibrary("trace")

local structWrapper,util_TraceLine,util_TraceHull,util_IntersectRayWithOBB,util_IntersectRayWithPlane,util_Decal,util_DecalEx,util_RemoveDecalsAt,util_PointContents,util_AimVector=SF.StructWrapper,util.TraceLine,util.TraceHull,util.IntersectRayWithOBB,util.IntersectRayWithPlane,util.Decal,util.DecalEx,util.RemoveDecalsAt,util.PointContents,util.AimVector

local vec_SetUnpacked=getmetatable(Vector(0,0,0)).SetUnpacked
local ang_SetUnpacked=getmetatable(Angle(0,0,0)).SetUnpacked

return function(instance)

local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end

local trace_library=instance.Libraries.trace
local owrap,ounwrap=instance.WrapObject,instance.UnwrapObject
local ent_meta,ewrap,eunwrap=instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap
local ang_meta,awrap,aunwrap=instance.Types.Angle,instance.Types.Angle.Wrap,instance.Types.Angle.Unwrap
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap

local function convertFilter(filter)
if filter==nil then
 return nil
 elseif istable(filter)then
 local meta=debug.getmetatable(filter)
if meta==ent_meta||(meta&&meta.supertype==ent_meta)then
 return eunwrap(filter)
else
 local l={}
for i,v in ipairs(filter)do
 l[i]=eunwrap(v)
end
 return l
 end
 elseif isfunction(filter)then
 return function(ent)
local ret=instance:runFunction(filter,owrap(ent))
if ret[1]then return ret[2]end
 end
 else
 SF.ThrowTypeError("table or function",SF.GetType(filter),3)
end
end

local start_vec,endpos_vec,minbox_vec,maxbox_vec,origin_vec,angles_ang,normal_vec
=Vector(0,0,0),Vector(0,0,0),Vector(0,0,0),Vector(0,0,0),Vector(0,0,0),Angle(0,0,0),Vector(0,0,0)










function trace_library.line(start,endpos,filter,mask,colgroup,ignworld,whitelist)
vec_SetUnpacked(start_vec,start[1],start[2],start[3])
vec_SetUnpacked(endpos_vec,endpos[1],endpos[2],endpos[3])

return structWrapper(instance,util_TraceLine({
start=start_vec,
endpos=endpos_vec,
filter=convertFilter(filter),
mask=mask,
collisiongroup=colgroup,
ignoreworld=ignworld,
whitelist=whitelist,
}),"TraceResult")
end












function trace_library.hull(start,endpos,minbox,maxbox,filter,mask,colgroup,ignworld,whitelist)
vec_SetUnpacked(start_vec,start[1],start[2],start[3])
vec_SetUnpacked(endpos_vec,endpos[1],endpos[2],endpos[3])
vec_SetUnpacked(minbox_vec,minbox[1],minbox[2],minbox[3])
vec_SetUnpacked(maxbox_vec,maxbox[1],maxbox[2],maxbox[3])

OrderVectors(minbox_vec,maxbox_vec)

return structWrapper(instance,util_TraceHull({
start=start_vec,
endpos=endpos_vec,
filter=convertFilter(filter),
mask=mask,
collisiongroup=colgroup,
ignoreworld=ignworld,
mins=minbox_vec,
maxs=maxbox_vec,
whitelist=whitelist,
}),"TraceResult")
end











function trace_library.intersectRayWithOBB(rayStart,rayDelta,boxOrigin,boxAngles,boxMins,boxMaxs)
vec_SetUnpacked(start_vec,rayStart[1],rayStart[2],rayStart[3])
vec_SetUnpacked(endpos_vec,rayDelta[1],rayDelta[2],rayDelta[3])
vec_SetUnpacked(origin_vec,boxOrigin[1],boxOrigin[2],boxOrigin[3])
ang_SetUnpacked(angles_ang,boxAngles[1],boxAngles[2],boxAngles[3])
vec_SetUnpacked(minbox_vec,boxMins[1],boxMins[2],boxMins[3])
vec_SetUnpacked(maxbox_vec,boxMaxs[1],boxMaxs[2],boxMaxs[3])

local pos,normal,fraction=util_IntersectRayWithOBB(start_vec,endpos_vec,origin_vec,angles_ang,minbox_vec,maxbox_vec)
if pos then return vwrap(pos),vwrap(normal),fraction end
end







function trace_library.isBoxIntersectingSphere(boxMins,boxMaxs,spherePos,sphereRadius)
vec_SetUnpacked(minbox_vec,boxMins[1],boxMins[2],boxMins[3])
vec_SetUnpacked(maxbox_vec,boxMaxs[1],boxMaxs[2],boxMaxs[3])
vec_SetUnpacked(origin_vec,spherePos[1],spherePos[2],spherePos[3])
return util.IsBoxIntersectingSphere(minbox_vec,maxbox_vec,origin_vec,sphereRadius)
end







function trace_library.intersectRayWithPlane(rayStart,rayDelta,planeOrigin,planeNormal)
vec_SetUnpacked(start_vec,rayStart[1],rayStart[2],rayStart[3])
vec_SetUnpacked(endpos_vec,rayDelta[1],rayDelta[2],rayDelta[3])
vec_SetUnpacked(origin_vec,planeOrigin[1],planeOrigin[2],planeOrigin[3])
vec_SetUnpacked(normal_vec,planeNormal[1],planeNormal[2],planeNormal[3])

local pos=util_IntersectRayWithPlane(start_vec,endpos_vec,origin_vec,normal_vec)
if pos then return vwrap(pos)end
end






function trace_library.decal(name,start,endpos,filter)
checkpermission(instance,nil,"trace.decal")
checkluatype(name,TYPE_STRING)

if filter~=nil then checkluatype(filter,TYPE_TABLE)filter=convertFilter(filter)end

 vec_SetUnpacked(start_vec,start[1],start[2],start[3])
vec_SetUnpacked(endpos_vec,endpos[1],endpos[2],endpos[3])

plyDecalBurst:use(instance.player,1)
util_Decal(name,start_vec,endpos_vec,filter)
end

 do
 local cunwrap=instance.Types.Color.Unwrap
 local mtlunwrap=instance.Types.LockedMaterial.Unwrap










 function trace_library.decalEx(material,ent,position,normal,color,w,h)
checkpermission(instance,nil,"trace.decal")
checkluatype(w,TYPE_NUMBER)
checkluatype(h,TYPE_NUMBER)

vec_SetUnpacked(start_vec,position[1],position[2],position[3])
vec_SetUnpacked(normal_vec,normal[1],normal[2],normal[3])

plyDecalBurst:use(instance.player,1)
util_DecalEx(mtlunwrap(material),eunwrap(ent),start_vec,normal_vec,cunwrap(color),w,h)
end






 function trace_library.removeDecalsAt(pos,distance,limit)
checkpermission(instance,nil,"trace.decal")
checkluatype(distance,TYPE_NUMBER)

vec_SetUnpacked(start_vec,pos[1],pos[2],pos[3])

util_RemoveDecalsAt(start_vec,distance,limit,false)
end
end



function trace_library.canCreateDecal()
return plyDecalBurst:check(instance.player)>0
end



function trace_library.decalsLeft()
return plyDecalBurst:check(instance.player)
end




function trace_library.pointContents(position)
vec_SetUnpacked(endpos_vec,position[1],position[2],position[3])
return util_PointContents(endpos_vec)
end









function trace_library.aimVector(viewAngles,viewFOV,x,y,screenWidth,screenHeight)
checkluatype(viewFOV,TYPE_NUMBER)
checkluatype(x,TYPE_NUMBER)
checkluatype(y,TYPE_NUMBER)
checkluatype(screenWidth,TYPE_NUMBER)
checkluatype(screenHeight,TYPE_NUMBER)
ang_SetUnpacked(angles_ang,viewAngles[1],viewAngles[2],viewAngles[3])
return vwrap(util_AimVector(angles_ang,viewFOV,x,y,screenWidth,screenHeight))
end

end
