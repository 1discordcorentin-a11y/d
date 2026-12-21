-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/vehicles.lua

local checkluatype=SF.CheckLuaType
local registerprivilege=SF.Permissions.registerPrivilege
local ENT_META,PLY_META,VEH_META=FindMetaTable("Entity"),FindMetaTable("Player"),FindMetaTable("Vehicle")


local UseEnableVehicles

registerprivilege("vehicle.thirdPerson","Vehicle thirdPerson","Forces the vehicle camera",{entities={}})























































SF.RegisterType("Vehicle","entity",nil,VEH_META,"Entity")

return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end
local Ent_Fire,Ent_IsValid=ENT_META.Fire,ENT_META.IsValid
local Ply_ExitVehicle,Ply_Kill,Ply_StripWeapon,Ply_StripWeapons=PLY_META.ExitVehicle,PLY_META.Kill,PLY_META.StripWeapon,PLY_META.StripWeapons
local Veh_CheckExitPoint,Veh_GetCameraDistance,Veh_GetDriver,Veh_GetHLSpeed,Veh_GetPassenger,Veh_GetSpeed,Veh_GetThirdPersonMode,Veh_GetVehicleViewPosition,Veh_SetCameraDistance,Veh_SetThirdPersonMode,Veh_SetVehicleEntryAnim=VEH_META.CheckExitPoint,VEH_META.GetCameraDistance,VEH_META.GetDriver,VEH_META.GetHLSpeed,VEH_META.GetPassenger,VEH_META.GetSpeed,VEH_META.GetThirdPersonMode,VEH_META.GetVehicleViewPosition,VEH_META.SetCameraDistance,VEH_META.SetThirdPersonMode,VEH_META.SetVehicleEntryAnim

local vehicle_methods,vehicle_meta,wrap,unwrap=instance.Types.Vehicle.Methods,instance.Types.Vehicle,instance.Types.Vehicle.Wrap,instance.Types.Vehicle.Unwrap
local ent_meta,ewrap,eunwrap=instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap
local vec_meta,vwrap=instance.Types.Vector,instance.Types.Vector.Wrap
local ang_meta,awrap=instance.Types.Angle,instance.Types.Angle.Wrap
local pwrap=instance.Types.Player.Wrap


instance:AddHook("initialize",function()
vehicle_meta.__tostring=ent_meta.__tostring
end)



function vehicle_methods:getDriver()
return pwrap(Veh_GetDriver(unwrap(self)))
end




function vehicle_methods:getPassenger(n)
checkluatype(n,TYPE_NUMBER)
return pwrap(Veh_GetPassenger(unwrap(self),n))
end




function vehicle_methods:setThirdPersonMode(enabled)
local veh=unwrap(self)

checkluatype(enabled,TYPE_BOOL)
checkpermission(instance,veh,"vehicle.thirdPerson")

Veh_SetThirdPersonMode(veh,enabled)
end



function vehicle_methods:getThirdPersonMode()
return Veh_GetThirdPersonMode(unwrap(self))
end



function vehicle_methods:setCameraDistance(dist)
local veh=unwrap(self)

checkluatype(dist,TYPE_NUMBER)
checkpermission(instance,veh,"vehicle.thirdPerson")

Veh_SetCameraDistance(veh,dist)
end



function vehicle_methods:getCameraDistance()
return Veh_GetCameraDistance(unwrap(self))
end






function vehicle_methods:getVehicleViewPosition(role)
if role then
 checkluatype(role,TYPE_NUMBER)
end

 local pos,ang,fov=Veh_GetVehicleViewPosition(unwrap(self),role)

return vwrap(pos),awrap(ang),fov
end







































































































end
