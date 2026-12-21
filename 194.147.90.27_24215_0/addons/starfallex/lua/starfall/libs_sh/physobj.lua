-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/physobj.lua

local checkluatype=SF.CheckLuaType
local PHYS_META=FindMetaTable("PhysObj")

local checknumber=SF.CheckNumber
local checkvector=SF.CheckVector





SF.RegisterType("PhysObj",true,false,PHYS_META)


return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end
local Phys_AddAngleVelocity,Phys_AddGameFlag,Phys_AddVelocity,Phys_ApplyForceCenter,Phys_ApplyForceOffset,Phys_ApplyTorqueCenter,Phys_CalculateForceOffset,Phys_CalculateVelocityOffset,Phys_ClearGameFlag,Phys_EnableDrag,Phys_EnableGravity,Phys_EnableMotion,Phys_GetAABB,Phys_GetAngleVelocity,Phys_GetAngles,Phys_GetDamping,Phys_GetEntity,Phys_GetFrictionSnapshot,Phys_GetInertia,Phys_GetMass,Phys_GetMassCenter,Phys_GetMaterial,Phys_GetMesh,Phys_GetMeshConvexes,Phys_GetPos,Phys_GetPositionMatrix,Phys_GetStress,Phys_GetSurfaceArea,Phys_GetVelocity,Phys_GetVelocityAtPoint,Phys_GetVolume,Phys_HasGameFlag,Phys_IsAsleep,Phys_IsDragEnabled,Phys_IsGravityEnabled,Phys_IsMoveable,Phys_IsValid,Phys_LocalToWorld,Phys_LocalToWorldVector,Phys_SetAngleDragCoefficient,Phys_SetAngleVelocity,Phys_SetAngleVelocityInstantaneous,Phys_SetAngles,Phys_SetBuoyancyRatio,Phys_SetContents,Phys_SetDamping,Phys_SetDragCoefficient,Phys_SetInertia,Phys_SetMass,Phys_SetMaterial,Phys_SetPos,Phys_SetVelocity,Phys_SetVelocityInstantaneous,Phys_Sleep,Phys_Wake,Phys_WorldToLocal,Phys_WorldToLocalVector=PHYS_META.AddAngleVelocity,PHYS_META.AddGameFlag,PHYS_META.AddVelocity,PHYS_META.ApplyForceCenter,PHYS_META.ApplyForceOffset,PHYS_META.ApplyTorqueCenter,PHYS_META.CalculateForceOffset,PHYS_META.CalculateVelocityOffset,PHYS_META.ClearGameFlag,PHYS_META.EnableDrag,PHYS_META.EnableGravity,PHYS_META.EnableMotion,PHYS_META.GetAABB,PHYS_META.GetAngleVelocity,PHYS_META.GetAngles,PHYS_META.GetDamping,PHYS_META.GetEntity,PHYS_META.GetFrictionSnapshot,PHYS_META.GetInertia,PHYS_META.GetMass,PHYS_META.GetMassCenter,PHYS_META.GetMaterial,PHYS_META.GetMesh,PHYS_META.GetMeshConvexes,PHYS_META.GetPos,PHYS_META.GetPositionMatrix,PHYS_META.GetStress,PHYS_META.GetSurfaceArea,PHYS_META.GetVelocity,PHYS_META.GetVelocityAtPoint,PHYS_META.GetVolume,PHYS_META.HasGameFlag,PHYS_META.IsAsleep,PHYS_META.IsDragEnabled,PHYS_META.IsGravityEnabled,PHYS_META.IsMoveable,PHYS_META.IsValid,PHYS_META.LocalToWorld,PHYS_META.LocalToWorldVector,PHYS_META.SetAngleDragCoefficient,PHYS_META.SetAngleVelocity,PHYS_META.SetAngleVelocityInstantaneous,PHYS_META.SetAngles,PHYS_META.SetBuoyancyRatio,PHYS_META.SetContents,PHYS_META.SetDamping,PHYS_META.SetDragCoefficient,PHYS_META.SetInertia,PHYS_META.SetMass,PHYS_META.SetMaterial,PHYS_META.SetPos,PHYS_META.SetVelocity,PHYS_META.SetVelocityInstantaneous,PHYS_META.Sleep,PHYS_META.Wake,PHYS_META.WorldToLocal,PHYS_META.WorldToLocalVector

local physobj_methods,physobj_meta,wrap,unwrap=instance.Types.PhysObj.Methods,instance.Types.PhysObj,instance.Types.PhysObj.Wrap,instance.Types.PhysObj.Unwrap
local ent_meta,ewrap,eunwrap=instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap
local ang_meta,awrap,aunwrap=instance.Types.Angle,instance.Types.Angle.Wrap,instance.Types.Angle.Unwrap
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap
local mtx_meta,mwrap,munwrap=instance.Types.VMatrix,instance.Types.VMatrix.Wrap,instance.Types.VMatrix.Unwrap

local vunwrap1,vunwrap2
local aunwrap1
instance:AddHook("initialize",function()
vunwrap1,vunwrap2=vec_meta.QuickUnwrap1,vec_meta.QuickUnwrap2
 aunwrap1=ang_meta.QuickUnwrap1
end)




function physobj_methods:isValid()
return Phys_IsValid(unwrap(self))
end




function physobj_methods:getEntity()
return ewrap(Phys_GetEntity(unwrap(self)))
end




function physobj_methods:getPos()
return vwrap(Phys_GetPos(unwrap(self)))
end




function physobj_methods:getMatrix()
return mwrap(Phys_GetPositionMatrix(unwrap(self)))
end




function physobj_methods:getAngles()
return awrap(Phys_GetAngles(unwrap(self)))
end




function physobj_methods:getVelocity()
return vwrap(Phys_GetVelocity(unwrap(self)))
end




function physobj_methods:getLocalVelocity()
local phys=unwrap(self)
return vwrap(Phys_WorldToLocalVector(phys,Phys_GetVelocity(phys)))
end





function physobj_methods:getAABB()
local a,b=Phys_GetAABB(unwrap(self))
return vwrap(a),vwrap(b)
end






function physobj_methods:getVelocityAtPoint(vec)
return vwrap(Phys_GetVelocityAtPoint(unwrap(self),vunwrap1(vec)))
end




function physobj_methods:getAngleVelocity()
return vwrap(Phys_GetAngleVelocity(unwrap(self)))
end




function physobj_methods:getMass()
return Phys_GetMass(unwrap(self))
end




function physobj_methods:getMassCenter()
return vwrap(Phys_GetMassCenter(unwrap(self)))
end




function physobj_methods:getInertia()
return vwrap(Phys_GetInertia(unwrap(self)))
end




function physobj_methods:getMaterial()
return Phys_GetMaterial(unwrap(self))
end




function physobj_methods:worldToLocal(vec)
return vwrap(Phys_WorldToLocal(unwrap(self),vunwrap1(vec)))
end




function physobj_methods:localToWorld(vec)
return vwrap(Phys_LocalToWorld(unwrap(self),vunwrap1(vec)))
end




function physobj_methods:worldToLocalVector(vec)
return vwrap(Phys_WorldToLocalVector(unwrap(self),vunwrap1(vec)))
end




function physobj_methods:localToWorldVector(vec)
return vwrap(Phys_LocalToWorldVector(unwrap(self),vunwrap1(vec)))
end



function physobj_methods:getMesh()
return instance.Sanitize(Phys_GetMesh(unwrap(self)))
end



function physobj_methods:getMeshConvexes()
return instance.Sanitize(Phys_GetMeshConvexes(unwrap(self)))
end



function physobj_methods:setMaterial(material)
checkluatype(material,TYPE_STRING)
if#material>32 then SF.Throw("Material name length is over 32!",2)end
 local phys=unwrap(self)
local ent=Phys_GetEntity(phys)
checkpermission(instance,ent,"entities.setRenderProperty")

Phys_SetMaterial(phys,material)

local entSetPhysMaterial=ent.SetPhysMaterial
 if entSetPhysMaterial then
 entSetPhysMaterial(ent,material)
end

 if!Phys_IsMoveable(phys)then
 Phys_EnableMotion(phys,true)
Phys_EnableMotion(phys,false)
end
end



function physobj_methods:getSurfaceArea()
return Phys_GetSurfaceArea(unwrap(self))
end




function physobj_methods:isMoveable()
return Phys_IsMoveable(unwrap(self))
end




function physobj_methods:isGravityEnabled()
return Phys_IsGravityEnabled(unwrap(self))
end



























































































































































































































































































































































































































end
