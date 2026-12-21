-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/vr.lua

local checkluatype=SF.CheckLuaType
local haspermission=SF.Permissions.hasAccess







SF.RegisterLibrary("vr")





SF.hookAdd("VRMod_Start","vrstart")





SF.hookAdd("VRMod_Exit","vrexit")

do






 SF.hookAdd("VRMod_Input","vrinput")

local function hudPrepareSafeArgs(instance,...)
if haspermission(instance,nil,"render.hud")||instance.player==SF.Superuser then
 instance:prepareRender()
return true,{...}
end
 return false
 end
 local function cleanupRender(instance)
instance:cleanupRender()
end





 SF.hookAdd("VRMod_PreRender","vrprerenderleft",hudPrepareSafeArgs,cleanupRender)





SF.hookAdd("VRMod_PreRenderRight","vrprerenderright",hudPrepareSafeArgs,cleanupRender)
end

return function(instance)

if!vrmod then return end

local vr_library=instance.Libraries.vr

local owrap,ounwrap=instance.WrapObject,instance.UnwrapObject
local ents_methods,ent_meta,ewrap,eunwrap=instance.Types.Entity.Methods,instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap
local ang_meta,awrap,aunwrap=instance.Types.Angle,instance.Types.Angle.Wrap,instance.Types.Angle.Unwrap
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap
local plywrap,plyunwrap=instance.Types.Player.Wrap,instance.Types.Player.Unwrap





function vr_library.isPlayerInVR(ply)
return vrmod.IsPlayerInVR(plyunwrap(ply))
end




function vr_library.usingEmptyHands(ply)
return vrmod.UsingEmptyHands(plyunwrap(ply))
end






function vr_library.getHMDPos(ply)
return vwrap(vrmod.GetHMDPos(plyunwrap(ply)))
end




function vr_library.getHMDAng(ply)
return awrap(vrmod.GetHMDAng(plyunwrap(ply)))
end





function vr_library.getHMDPose(ply)
local pos,ang=vrmod.GetHMDPose(plyunwrap(ply))
return vwrap(pos),awrap(ang)
end






function vr_library.getLeftHandPos(ply)
return vwrap(vrmod.GetLeftHandPos(plyunwrap(ply)))
end




function vr_library.getLeftHandAng(ply)
return awrap(vrmod.GetLeftHandAng(plyunwrap(ply)))
end





function vr_library.getLeftHandPose(ply)
local pos,ang=vrmod.GetLeftHandPose(plyunwrap(ply))
return vwrap(pos),awrap(ang)
end






function vr_library.getRightHandPos(ply)
return vwrap(vrmod.GetRightHandPos(plyunwrap(ply)))
end




function vr_library.getRightHandAng(ply)
return awrap(vrmod.GetRightHandAng(plyunwrap(ply)))
end





function vr_library.getRightHandPose(ply)
local pos,ang=vrmod.GetRightHandPose(plyunwrap(ply))
return vwrap(pos),awrap(ang)
end

 do





 function vr_library.getInput(actionname)
checkluatype(actionname,TYPE_STRING)
local var=vrmod.GetInput(actionname)
local typeid=TypeID(var)
if typeid==TYPE_BOOL||typeid==TYPE_NUMBER then
 return var
 elseif typeid==TYPE_TABLE then
 return vwrap(Vector(var.x,var.y||0,0))
end
 return var
 end







 function vr_library.getHMDVelocity()
return vwrap(vrmod.GetHMDVelocity())
end




 function vr_library.getHMDAngularVelocity()
return vwrap(vrmod.GetHMDVelocity())
end





 function vr_library.getHMDVelocities()
local v1,v2=vrmod.GetHMDVelocities()
return vwrap(v1),vwrap(v2)
end






 function vr_library.getLeftHandVelocity()
return vwrap(vrmod.GetLeftHandVelocity())
end




 function vr_library.getLeftHandAngularVelocity()
return vwrap(vrmod.GetLeftHandAngularVelocity())
end





 function vr_library.getLeftHandVelocities()
local v1,v2=vrmod.GetLeftHandVelocities()
return vwrap(v1),vwrap(v2)
end






 function vr_library.getRightHandVelocity()
return vwrap(vrmod.GetRightHandVelocity())
end




 function vr_library.getRightHandAngularVelocity()
return vwrap(vrmod.GetRightHandAngularVelocity())
end





 function vr_library.getRightHandVelocities()
local v1,v2=vrmod.GetRightHandVelocities()
return vwrap(v1),vwrap(v2)
end













 function vr_library.getOriginPos()
return vwrap(vrmod.GetOriginPos())
end




 function vr_library.getOriginAng()
return awrap(vrmod.GetOriginAng())
end





 function vr_library.getOrigin()
local pos,ang=vrmod.GetOrigin()
return vwrap(pos),awrap(ang)
end






 function vr_library.getEyePos()
return vwrap(vrmod.GetEyePos())
end




 function vr_library.getLeftEyePos()
return vwrap(vrmod.GetLeftEyePos())
end




 function vr_library.getRightEyePos()
return vwrap(vrmod.GetRightEyePos())
end
end

end
