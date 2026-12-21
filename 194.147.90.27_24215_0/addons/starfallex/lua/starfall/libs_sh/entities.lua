-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/entities.lua

local checkluatype=SF.CheckLuaType
local checkvector=SF.CheckVector
local registerprivilege=SF.Permissions.registerPrivilege
local dgetmeta=debug.getmetatable
local ENT_META,NB_META,NPC_META,PHYS_META,PLY_META,VEH_META,WEP_META=FindMetaTable("Entity"),FindMetaTable("NextBot"),FindMetaTable("NPC"),FindMetaTable("PhysObj"),FindMetaTable("Player"),FindMetaTable("Vehicle"),FindMetaTable("Weapon")
local Ent_ManipulateBoneAngles,Ent_ManipulateBoneJiggle,Ent_ManipulateBonePosition,Ent_ManipulateBoneScale=ENT_META.ManipulateBoneAngles,ENT_META.ManipulateBoneJiggle,ENT_META.ManipulateBonePosition,ENT_META.ManipulateBoneScale

registerprivilege("entities.setParent","Parent","Allows the user to parent an entity to another entity",{entities={}})
registerprivilege("entities.setRenderProperty","RenderProperty","Allows the user to change the rendering of an entity",{client=(CLIENT&&{}||nil),entities={}})
registerprivilege("entities.setPlayerRenderProperty","PlayerRenderProperty","Allows the user to change the rendering of themselves",{})
registerprivilege("entities.setPersistent","SetPersistent","Allows the user to change entity's persistent state",{entities={}})
registerprivilege("entities.emitSound","Emitsound","Allows the user to play sounds on entities",{client=(CLIENT&&{}||nil),entities={}})
registerprivilege("entities.setHealth","SetHealth","Allows the user to change an entity's health",{entities={}})
registerprivilege("entities.setMaxHealth","SetMaxHealth","Allows the user to change an entity's max health",{entities={}})
registerprivilege("entities.doNotDuplicate","DoNotDuplicate","Allows the user to set whether an entity will be saved on dupes or map saves",{entities={}})


local emitSoundBurst=SF.BurstObject("emitSound","emitsound",180,200," sounds can be emitted per second","Number of sounds that can be emitted in a short time")

local manipulateBoneBurst
local manipulations=SF.EntityTable("boneManipulations")





getmetatable(manipulations).__index=function(t,k)local r={Position={},Scale={},Angle={},Jiggle={}}t[k]=r return r end

hook.Add("PAC3ResetBones","SF_BoneManipulations",function(ent)
local manips=manipulations[ent]
if manips then
 for bone,v in pairs(manips.Position)do
 Ent_ManipulateBonePosition(ent,bone,v)
end
 for bone,v in pairs(manips.Scale)do
 Ent_ManipulateBoneScale(ent,bone,v)
end
 for bone,v in pairs(manips.Angle)do
 Ent_ManipulateBoneAngles(ent,bone,v)
end
 for bone,v in pairs(manips.Jiggle)do
 Ent_ManipulateBoneJiggle(ent,bone,v)
end
 end
end)







SF.RegisterType("Entity","entity",nil,ENT_META)


return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end
local Ent_Alive,Ent_SetIK,Ent_BoundingRadius,Ent_DrawModel,Ent_EmitSound,Ent_EntIndex,Ent_GetCreationID,Ent_EyeAngles,Ent_EyePos,Ent_FindBodygroupByName,Ent_GetAngles,Ent_GetAttachment,Ent_GetAttachments,Ent_GetBodygroup,Ent_GetBodygroupCount,Ent_GetBodygroupName,Ent_GetBodyGroups,Ent_GetBoneCount,Ent_GetBoneMatrix,Ent_GetBoneName,Ent_GetBoneParent,Ent_GetBonePosition,Ent_GetBrushPlane,Ent_GetBrushPlaneCount,Ent_GetBrushSurfaces,Ent_GetChildren,Ent_GetClass,Ent_GetCollisionBounds,Ent_GetCollisionGroup,Ent_GetColor,Ent_GetColor4Part,Ent_GetCreationTime,Ent_GetDTAngle,Ent_GetDTBool,Ent_GetDTEntity,Ent_GetDTFloat,Ent_GetDTInt,Ent_GetDTString,Ent_GetDTVector,Ent_GetElasticity,Ent_GetFlexIDByName,Ent_GetFlexName,Ent_GetFlexNum,Ent_GetFlexScale,Ent_GetFlexWeight,Ent_GetFlexBounds,Ent_GetForward,Ent_GetGroundEntity,Ent_GetHitBoxBone,Ent_GetHitBoxBounds,Ent_GetHitBoxCount,Ent_GetHitBoxHitGroup,Ent_GetHitboxSet,Ent_GetHitboxSetCount,Ent_GetInternalVariable,Ent_GetLocalAngles,Ent_GetLocalPos,Ent_GetManipulateBoneAngles,Ent_GetManipulateBoneJiggle,Ent_GetManipulateBonePosition,Ent_GetManipulateBoneScale,Ent_GetMaterial,Ent_GetMaterials,Ent_GetMaxHealth,Ent_GetModel,Ent_GetModelBounds,Ent_GetModelContents,Ent_GetModelRadius,Ent_GetModelRenderBounds,Ent_GetModelScale,Ent_GetMoveType,Ent_GetNoDraw,Ent_GetNumPoseParameters,Ent_GetNWEntity,Ent_GetNWVarTable,Ent_GetOwner,Ent_GetParent,Ent_GetParentAttachment,Ent_GetPersistent,Ent_GetPhysicsObject,Ent_GetPhysicsObjectCount,Ent_GetPhysicsObjectNum,Ent_GetPos,Ent_GetPoseParameter,Ent_GetPoseParameterName,Ent_GetPoseParameterRange,Ent_GetRenderFX,Ent_GetRenderGroup,Ent_GetRenderMode,Ent_GetRight,Ent_GetRotatedAABB,Ent_GetSaveTable,Ent_GetSequence,Ent_GetSequenceCount,Ent_GetSequenceInfo,Ent_GetSequenceList,Ent_GetSequenceName,Ent_GetSkin,Ent_GetSolid,Ent_GetSolidFlags,Ent_GetSubMaterial,Ent_GetTable,Ent_GetUp,Ent_GetVelocity,Ent_GetWorldTransformMatrix,Ent_HasFlexManipulatior,Ent_Health,Ent_IsDormant,Ent_IsEffectActive,Ent_IsOnFire,Ent_IsOnGround,Ent_IsSequenceFinished,Ent_IsSolid,Ent_IsValid,Ent_IsWorld,Ent_LocalToWorld,Ent_LocalToWorldAngles,Ent_LookupAttachment,Ent_LookupBone,Ent_LookupPoseParameter,Ent_LookupSequence,Ent_MapCreationID,Ent_NearestPoint,Ent_OBBCenter,Ent_OBBMaxs,Ent_OBBMins,Ent_SequenceDuration,Ent_SetBodygroup,Ent_SetBoneMatrix,Ent_SetColor,Ent_SetColor4Part,Ent_SetEyeTarget,Ent_SetFlexScale,Ent_SetFlexWeight,Ent_SetHealth,Ent_SetLOD,Ent_SetMaterial,Ent_SetMaxHealth,Ent_SetNoDraw,Ent_SetPersistent,Ent_SetPoseParameter,Ent_SetRenderBounds,Ent_SetRenderFX,Ent_SetRenderMode,Ent_SetSkin,Ent_SetSubMaterial,Ent_SetupBones,Ent_SkinCount,Ent_StopSound,Ent_TranslateBoneToPhysBone,Ent_TranslatePhysBoneToBone,Ent_WaterLevel,Ent_WorldSpaceAABB,Ent_WorldToLocal,Ent_WorldToLocalAngles=ENT_META.Alive,ENT_META.SetIK,ENT_META.BoundingRadius,ENT_META.DrawModel,ENT_META.EmitSound,ENT_META.EntIndex,ENT_META.GetCreationID,ENT_META.EyeAngles,ENT_META.EyePos,ENT_META.FindBodygroupByName,ENT_META.GetAngles,ENT_META.GetAttachment,ENT_META.GetAttachments,ENT_META.GetBodygroup,ENT_META.GetBodygroupCount,ENT_META.GetBodygroupName,ENT_META.GetBodyGroups,ENT_META.GetBoneCount,ENT_META.GetBoneMatrix,ENT_META.GetBoneName,ENT_META.GetBoneParent,ENT_META.GetBonePosition,ENT_META.GetBrushPlane,ENT_META.GetBrushPlaneCount,ENT_META.GetBrushSurfaces,ENT_META.GetChildren,ENT_META.GetClass,ENT_META.GetCollisionBounds,ENT_META.GetCollisionGroup,ENT_META.GetColor,ENT_META.GetColor4Part,ENT_META.GetCreationTime,ENT_META.GetDTAngle,ENT_META.GetDTBool,ENT_META.GetDTEntity,ENT_META.GetDTFloat,ENT_META.GetDTInt,ENT_META.GetDTString,ENT_META.GetDTVector,ENT_META.GetElasticity,ENT_META.GetFlexIDByName,ENT_META.GetFlexName,ENT_META.GetFlexNum,ENT_META.GetFlexScale,ENT_META.GetFlexWeight,ENT_META.GetFlexBounds,ENT_META.GetForward,ENT_META.GetGroundEntity,ENT_META.GetHitBoxBone,ENT_META.GetHitBoxBounds,ENT_META.GetHitBoxCount,ENT_META.GetHitBoxHitGroup,ENT_META.GetHitboxSet,ENT_META.GetHitboxSetCount,ENT_META.GetInternalVariable,ENT_META.GetLocalAngles,ENT_META.GetLocalPos,ENT_META.GetManipulateBoneAngles,ENT_META.GetManipulateBoneJiggle,ENT_META.GetManipulateBonePosition,ENT_META.GetManipulateBoneScale,ENT_META.GetMaterial,ENT_META.GetMaterials,ENT_META.GetMaxHealth,ENT_META.GetModel,ENT_META.GetModelBounds,ENT_META.GetModelContents,ENT_META.GetModelRadius,ENT_META.GetModelRenderBounds,ENT_META.GetModelScale,ENT_META.GetMoveType,ENT_META.GetNoDraw,ENT_META.GetNumPoseParameters,ENT_META.GetNWEntity,ENT_META.GetNWVarTable,ENT_META.GetOwner,ENT_META.GetParent,ENT_META.GetParentAttachment,ENT_META.GetPersistent,ENT_META.GetPhysicsObject,ENT_META.GetPhysicsObjectCount,ENT_META.GetPhysicsObjectNum,ENT_META.GetPos,ENT_META.GetPoseParameter,ENT_META.GetPoseParameterName,ENT_META.GetPoseParameterRange,ENT_META.GetRenderFX,ENT_META.GetRenderGroup,ENT_META.GetRenderMode,ENT_META.GetRight,ENT_META.GetRotatedAABB,ENT_META.GetSaveTable,ENT_META.GetSequence,ENT_META.GetSequenceCount,ENT_META.GetSequenceInfo,ENT_META.GetSequenceList,ENT_META.GetSequenceName,ENT_META.GetSkin,ENT_META.GetSolid,ENT_META.GetSolidFlags,ENT_META.GetSubMaterial,ENT_META.GetTable,ENT_META.GetUp,ENT_META.GetVelocity,ENT_META.GetWorldTransformMatrix,ENT_META.HasFlexManipulatior,ENT_META.Health,ENT_META.IsDormant,ENT_META.IsEffectActive,ENT_META.IsOnFire,ENT_META.IsOnGround,ENT_META.IsSequenceFinished,ENT_META.IsSolid,ENT_META.IsValid,ENT_META.IsWorld,ENT_META.LocalToWorld,ENT_META.LocalToWorldAngles,ENT_META.LookupAttachment,ENT_META.LookupBone,ENT_META.LookupPoseParameter,ENT_META.LookupSequence,ENT_META.MapCreationID,ENT_META.NearestPoint,ENT_META.OBBCenter,ENT_META.OBBMaxs,ENT_META.OBBMins,ENT_META.SequenceDuration,ENT_META.SetBodygroup,ENT_META.SetBoneMatrix,ENT_META.SetColor,ENT_META.SetColor4Part,ENT_META.SetEyeTarget,ENT_META.SetFlexScale,ENT_META.SetFlexWeight,ENT_META.SetHealth,ENT_META.SetLOD,ENT_META.SetMaterial,ENT_META.SetMaxHealth,ENT_META.SetNoDraw,ENT_META.SetPersistent,ENT_META.SetPoseParameter,ENT_META.SetRenderBounds,ENT_META.SetRenderFX,ENT_META.SetRenderMode,ENT_META.SetSkin,ENT_META.SetSubMaterial,ENT_META.SetupBones,ENT_META.SkinCount,ENT_META.StopSound,ENT_META.TranslateBoneToPhysBone,ENT_META.TranslatePhysBoneToBone,ENT_META.WaterLevel,ENT_META.WorldSpaceAABB,ENT_META.WorldToLocal,ENT_META.WorldToLocalAngles
local function Ent_IsNextBot(ent)return dgetmeta(ent)==NB_META end
local function Ent_IsNPC(ent)return dgetmeta(ent)==NPC_META end
local function Ent_IsPlayer(ent)return dgetmeta(ent)==PLY_META end
local function Ent_IsVehicle(ent)return dgetmeta(ent)==VEH_META end
local function Ent_IsWeapon(ent)return dgetmeta(ent)==WEP_META end

local Phys_GetAngleVelocity,Phys_GetInertia,Phys_GetMass,Phys_GetMassCenter,Phys_IsValid,Phys_LocalToWorldVector,Phys_WorldToLocalVector=PHYS_META.GetAngleVelocity,PHYS_META.GetInertia,PHYS_META.GetMass,PHYS_META.GetMassCenter,PHYS_META.IsValid,PHYS_META.LocalToWorldVector,PHYS_META.WorldToLocalVector

local owrap=instance.WrapObject
local ents_methods,ent_meta,ewrap,eunwrap=instance.Types.Entity.Methods,instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap
local ang_meta,awrap,aunwrap=instance.Types.Angle,instance.Types.Angle.Wrap,instance.Types.Angle.Unwrap
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap
local col_meta,cwrap,cunwrap=instance.Types.Color,instance.Types.Color.Wrap,instance.Types.Color.Unwrap
local phys_meta,pwrap,punwrap=instance.Types.PhysObj,instance.Types.PhysObj.Wrap,instance.Types.PhysObj.Unwrap
local mtx_meta,mwrap,munwrap=instance.Types.VMatrix,instance.Types.VMatrix.Wrap,instance.Types.VMatrix.Unwrap
local plywrap=instance.Types.Player.Wrap
local swrap=instance.Types.SurfaceInfo.Wrap

local vunwrap1,vunwrap2
local aunwrap1
instance:AddHook("initialize",function()
vunwrap1,vunwrap2=vec_meta.QuickUnwrap1,vec_meta.QuickUnwrap2
 aunwrap1=ang_meta.QuickUnwrap1
end)

ent_meta.GetEntity=ent_meta.Unwrap



function ent_meta:__tostring()
local ent=ent_meta.sf2sensitive[self]
return(Ent_IsValid(ent)||Ent_IsWorld(ent))&&tostring(ent)||"(null entity)"
end





function ents_methods:getOwner()
local ent=eunwrap(self)

if SF.Permissions.getOwner then
 return plywrap(SF.Permissions.getOwner(ent))
end
end

 do
 instance.object_wrappers[FindMetaTable("NextBot")]=ewrap




 function ents_methods:setMesh(mesh)
local ent=eunwrap(self)
local ent_tbl=Ent_GetTable(ent)
if!ent_tbl.IsSFHologram&&!ent_tbl.IsSFProp then SF.Throw("The entity isn't a hologram or custom-prop",2)end

 checkpermission(instance,nil,"mesh")
checkpermission(instance,ent,"entities.setRenderProperty")
if mesh then
 ent_tbl.custom_mesh=instance.Types.Mesh.Unwrap(mesh)
else
 ent_tbl.custom_mesh=nil
 end
 ent_tbl.UpdateRenderBounds(ent)
end




 function ents_methods:setMeshMaterial(material)
local ent=eunwrap(self)
local ent_tbl=Ent_GetTable(ent)
if!ent_tbl.IsSFHologram&&!ent_tbl.IsSFProp then SF.Throw("The entity isn't a hologram or custom-prop",2)end

 checkpermission(instance,ent,"entities.setRenderProperty")

if material then
 ent_tbl.Material=instance.Types.LockedMaterial.Unwrap(material)
else
 ent_tbl.Material=ent_tbl.DefaultMaterial
 end
 end

 local playerColorWhitelist={
["prop_ragdoll"]=true,
["starfall_cnextbot"]=true,
["starfall_hologram"]=true,
["gmod_wire_hologram"]=true,
}




function ents_methods:setSheetColor(clr)
local ent=eunwrap(self)
checkpermission(instance,ent,"entities.setRenderProperty")

local metaType=dgetmeta(clr)
local vec
 if metaType==col_meta then
 clr=cunwrap(clr)
vec=Vector(clr.r/ 255,clr.g/ 255,clr.b/ 255)
elseif metaType==vec_meta then
 vec=vunwrap(clr)
else
 SF.ThrowTypeError("Color or Vector",SF.GetType(clr),2)
end


 if Ent_IsPlayer(ent)then
 Ent_GetTable(ent).SetPlayerColor(ent,vec)
elseif playerColorWhitelist[Ent_GetClass(ent)]then
 Ent_GetTable(ent).GetPlayerColor=function()return vec end
 else
 SF.Throw("The entity isn't whitelisted",2)
end
 end





 function ents_methods:setRenderBounds(mins,maxs)
local ent=eunwrap(self)
local ent_tbl=Ent_GetTable(ent)
if!ent_tbl.IsSFHologram&&!ent_tbl.IsSFProp then SF.Throw("The entity isn't a hologram or custom-prop",2)end

 checkpermission(instance,ent,"entities.setRenderProperty")

mins,maxs=vunwrap(mins),vunwrap(maxs)
Ent_SetRenderBounds(ent,mins,maxs)
ent_tbl.sf_userrenderbounds={mins,maxs}
end






 function ents_methods:getRenderBounds()
local mins,maxs=eunwrap(self):GetRenderBounds()
return vwrap(mins),vwrap(maxs)
end






 function ents_methods:setLOD(num)
local ent=eunwrap(self)
checkluatype(num,TYPE_NUMBER)
checkpermission(instance,ent,"entities.setRenderProperty")
Ent_SetLOD(ent,math.Clamp(num,0,8))
end

 local canDrawEntity=SF.CanDrawEntity





 function ents_methods:canDraw()
return canDrawEntity(eunwrap(self))
end





 function ents_methods:draw()
if!instance.data.render.isRendering then SF.Throw("Not in rendering hook.",2)end

 local ent=eunwrap(self)
if!canDrawEntity(ent)then SF.Throw("Can't draw this entity.",2)end
 Ent_SetupBones(ent)
Ent_DrawModel(ent)
end




 function ents_methods:getRenderGroup()
return Ent_GetRenderGroup(eunwrap(self))
end
end

local soundsByEntity=SF.EntityTable("emitSoundsByEntity",function(e,t)
for snd,_ in pairs(t)do
 Ent_StopSound(e,snd)
end
end,true)

local sound_library=instance.Libraries.sound

if sound_library then


 function sound_library.canEmitSound()
return emitSoundBurst:check(instance.player)>=1
 end



 function sound_library:emitSoundsLeft()
return emitSoundBurst:check(instance.player)
end










 function sound_library.emitSound(snd,position,lvl,pitch,volume,channel,dsp,nofilter)
checkluatype(snd,TYPE_STRING)
if nofilter~=nil then checkluatype(nofilter,TYPE_BOOL)end
 SF.CheckSound(instance.player,snd)

checkpermission(instance,nil,"sound.emitSound")
emitSoundBurst:use(instance.player,1)

local filter





 EmitSound(snd,vunwrap1(position),0,channel,volume,lvl,nil,pitch,dsp,filter)
end
end









function ents_methods:emitSound(snd,lvl,pitch,volume,channel,dsp,nofilter)
checkluatype(snd,TYPE_STRING)
if nofilter~=nil then checkluatype(nofilter,TYPE_BOOL)end
 SF.CheckSound(instance.player,snd)

local ent=eunwrap(self)
checkpermission(instance,ent,"entities.emitSound")
emitSoundBurst:use(instance.player,1)

local snds=soundsByEntity[ent]
if!snds then snds={}soundsByEntity[ent]=snds end
 snds[snd]=true

 local filter





 Ent_EmitSound(ent,snd,lvl,pitch,volume,channel,nil,dsp,filter)
end



function ents_methods:stopSound(snd)
checkluatype(snd,TYPE_STRING)

local ent=eunwrap(self)
checkpermission(instance,ent,"entities.emitSound")

if soundsByEntity[ent]then
 soundsByEntity[ent][snd]=nil
 end

 Ent_StopSound(ent,snd)
end



function ents_methods:getLinkedComponents()
local ent=eunwrap(self)
local list={}
if Ent_GetClass(ent)=="starfall_processor"then
 for k,v in ipairs(ents.FindByClass("starfall_screen"))do
 if Ent_GetTable(v).link==ent then list[#list+1]=ewrap(v)end
 end
 for k,v in ipairs(ents.FindByClass("starfall_hud"))do
 if Ent_GetTable(v).link==ent then list[#list+1]=ewrap(v)end
 end
 elseif Ent_GetClass(ent)=="starfall_hud"then


 do
 SF.Throw("You may only get starfall_hud links through the server",2)
end
 else
 SF.Throw("The target must be a starfall_processor or starfall_hud",2)
end

 return list
end



function ents_methods:disablePhysgun(disabled)
local ent=eunwrap(self)

checkpermission(instance,ent,SERVER&&"entities.enableMotion"||"entities.setRenderProperty")

if disabled||disabled==nil then
 ent.PhysgunDisabled=true
 else
 ent.PhysgunDisabled=nil
 end
end





function ents_methods:setParent(parent,attachment,bone)
local child=eunwrap(self)
checkpermission(instance,child,"entities.setParent")
if CLIENT&&dgetmeta(child)~=SF.Cl_Hologram_Meta then SF.Throw("Only clientside holograms can be parented in the CLIENT realm!",2)end
 if attachment~=nil&&bone~=nil then SF.Throw("Arguments `attachment` and `bone` are mutually exclusive!",2)end
 if parent~=nil then
 parent=eunwrap(parent)
if Ent_IsPlayer(parent)&&!Ent_GetTable(child).IsSFHologram then SF.Throw("Only holograms can be parented to players!",2)end
 local param,type
 if bone~=nil then
 if isstring(bone)then
 bone=Ent_LookupBone(parent,bone)||-1
 elseif!isnumber(bone)then
 SF.ThrowTypeError("string or number",SF.GetType(bone),2)
end
 if bone<0||bone>255 then SF.Throw("Invalid bone provided!",2)end
 type="bone"
param=bone
 elseif attachment~=nil then
 do SF.Throw("Parenting to an attachment is not supported in clientside!",2)end
 if isstring(attachment)then
 attachment={attachment,Ent_LookupAttachment(parent,attachment)}
if attachment[2]<1 then SF.Throw("Invalid attachment provided!",2)end
 elseif isnumber(attachment)then
 local attachments=Ent_GetAttachments(parent)
local name=attachments&&attachments[attachment]&&attachments[attachment].name||SF.Throw("Invalid attachment ID provided!",2)
attachment={name,attachment}
else
 SF.ThrowTypeError("string or number",SF.GetType(attachment),2)
end
 type="attachment"
param=attachment
 else
 type="entity"
end

 SF.Parent(child,parent,type,param)
else
 SF.Parent(child)
end
end































function ents_methods:manipulateBonePosition(bone,vec)
local ent=eunwrap(self)
checkluatype(bone,TYPE_NUMBER)
bone=math.floor(bone)
if bone<0||bone>=Ent_GetBoneCount(ent)then SF.Throw("Invalid bone "..bone,2)end

 vec=vunwrap1(vec)
checkpermission(instance,ent,"entities.setRenderProperty")





if vec~=vector_origin then
 local manip=manipulations[ent].Position
 if manip[bone]then manip[bone]:Set(vec)else manip[bone]=Vector(vec)end
 else
 manipulations[ent].Position[bone]=nil
 end

 Ent_ManipulateBonePosition(ent,bone,vec)
end





function ents_methods:manipulateBoneScale(bone,vec)
local ent=eunwrap(self)
checkluatype(bone,TYPE_NUMBER)
bone=math.floor(bone)
if bone<0||bone>=Ent_GetBoneCount(ent)then SF.Throw("Invalid bone "..bone,2)end

 vec=vunwrap1(vec)
checkpermission(instance,ent,"entities.setRenderProperty")





if vec~=vector_origin then
 local manip=manipulations[ent].Scale
 if manip[bone]then manip[bone]:Set(vec)else manip[bone]=Vector(vec)end
 else
 manipulations[ent].Scale[bone]=nil
 end

 Ent_ManipulateBoneScale(ent,bone,vec)
end





function ents_methods:manipulateBoneAngles(bone,ang)
local ent=eunwrap(self)
checkluatype(bone,TYPE_NUMBER)
bone=math.floor(bone)
if bone<0||bone>=Ent_GetBoneCount(ent)then SF.Throw("Invalid bone "..bone,2)end

 ang=aunwrap1(ang)
checkpermission(instance,ent,"entities.setRenderProperty")





if ang[1]~=0||ang[2]~=0||ang[3]~=0 then
 local manip=manipulations[ent].Angle
 if manip[bone]then manip[bone]:Set(ang)else manip[bone]=Angle(ang)end
 else
 manipulations[ent].Angle[bone]=nil
 end

 Ent_ManipulateBoneAngles(ent,bone,ang)
end





function ents_methods:manipulateBoneJiggle(bone,state)
local ent=eunwrap(self)
checkluatype(bone,TYPE_NUMBER)
bone=math.floor(bone)
if bone<0||bone>=Ent_GetBoneCount(ent)then SF.Throw("Invalid bone "..bone,2)end

 checkluatype(state,TYPE_BOOL)
checkpermission(instance,ent,"entities.setRenderProperty")





state=state&&1||0
 manipulations[ent].Jiggle[bone]=state

 Ent_ManipulateBoneJiggle(ent,bone,state)
end




function ents_methods:setIK(enabled)
local ent=eunwrap(self)
checkpermission(instance,ent,"entities.setRenderProperty")
checkluatype(enabled,TYPE_BOOL)

Ent_SetIK(ent,enabled)
end




function ents_methods:setColor(clr)
local ent=eunwrap(self)


do
 checkpermission(instance,ent,"entities.setRenderProperty")
end

 local r,g,b,a=tonumber(clr.r)||255,tonumber(clr.g)||255,tonumber(clr.b)||255,tonumber(clr.a)||255
 local rendermode=(a==255&&RENDERMODE_NORMAL||RENDERMODE_TRANSALPHA)
Ent_SetColor4Part(ent,r,g,b,a)
Ent_SetRenderMode(ent,rendermode)

end







function ents_methods:setColor4Part(r,g,b,a)
local ent=eunwrap(self)


do
 checkpermission(instance,ent,"entities.setRenderProperty")
end

 r,g,b,a=tonumber(r)||255,tonumber(g)||255,tonumber(b)||255,tonumber(a)||255
 local rendermode=(a==255&&RENDERMODE_NORMAL||RENDERMODE_TRANSALPHA)
Ent_SetColor4Part(ent,r,g,b,a)
Ent_SetRenderMode(ent,rendermode)

end




function ents_methods:setNoDraw(draw)
local ent=eunwrap(self)
checkpermission(instance,ent,"entities.setRenderProperty")

Ent_SetNoDraw(ent,draw&&true||false)
end




function ents_methods:getNoDraw()
return Ent_GetNoDraw(eunwrap(self))
end




function ents_methods:setMaterial(material)
checkluatype(material,TYPE_STRING)
if SF.CheckMaterial(material)==false then SF.Throw("This material is invalid",2)end

 local ent=eunwrap(self)


do
 checkpermission(instance,ent,"entities.setRenderProperty")
end

 Ent_SetMaterial(ent,material)

end





function ents_methods:setSubMaterial(index,material)
checkluatype(index,TYPE_NUMBER)
index=math.Clamp(index,0,255)

checkluatype(material,TYPE_STRING)
if SF.CheckMaterial(material)==false then SF.Throw("This material is invalid",2)end

 local ent=eunwrap(self)


do
 checkpermission(instance,ent,"entities.setRenderProperty")
end

 Ent_SetSubMaterial(ent,index,material)



end


local checkbodygroup
do
 local maxid=2^31-1
 local minid=0
 function checkbodygroup(id)
if id<minid||id>maxid then
 SF.Throw("invalid bodygroup id",3)
end
 end
 SF.CheckBodygroup=checkbodygroup
end





function ents_methods:setBodygroup(bodygroup,value)
checkluatype(bodygroup,TYPE_NUMBER)
checkbodygroup(bodygroup)
checkluatype(value,TYPE_NUMBER)

local ent=eunwrap(self)


do
 checkpermission(instance,ent,"entities.setRenderProperty")
end

 Ent_SetBodygroup(ent,bodygroup,value)
end





function ents_methods:getBodygroup(id)
checkluatype(id,TYPE_NUMBER)
checkbodygroup(id)
return Ent_GetBodygroup(eunwrap(self),id)
end




function ents_methods:getBodygroups()
return Ent_GetBodyGroups(eunwrap(self))
end





function ents_methods:lookupBodygroup(name)
checkluatype(name,TYPE_STRING)
return Ent_FindBodygroupByName(eunwrap(self),name)
end





function ents_methods:getBodygroupName(id)
checkluatype(id,TYPE_NUMBER)
checkbodygroup(id)
return Ent_GetBodygroupName(eunwrap(self),id)
end





function ents_methods:getBodygroupCount(id)
checkluatype(id,TYPE_NUMBER)
checkbodygroup(id)
return Ent_GetBodygroupCount(eunwrap(self),id)
end




function ents_methods:setSkin(skinIndex)
checkluatype(skinIndex,TYPE_NUMBER)

local ent=eunwrap(self)


do
 checkpermission(instance,ent,"entities.setRenderProperty")
end

 Ent_SetSkin(ent,skinIndex)
end




function ents_methods:getSkin()
return Ent_GetSkin(eunwrap(self))
end




function ents_methods:getSkinCount()
return Ent_SkinCount(eunwrap(self))
end




function ents_methods:setRenderMode(rendermode)
checkluatype(rendermode,TYPE_NUMBER)

local ent=eunwrap(self)


do
 checkpermission(instance,ent,"entities.setRenderProperty")
end

 Ent_SetRenderMode(ent,rendermode)

end




function ents_methods:getRenderMode()
return Ent_GetRenderMode(eunwrap(self))
end




function ents_methods:setRenderFX(renderfx)
checkluatype(renderfx,TYPE_NUMBER)

local ent=eunwrap(self)


do
 checkpermission(instance,ent,"entities.setRenderProperty")
end

 if renderfx==23 then SF.Throw("Cannot use kRenderFxRagdoll!",2)end
 Ent_SetRenderFX(ent,renderfx)

end




function ents_methods:getRenderFX()
return Ent_GetRenderFX(eunwrap(self))
end




function ents_methods:getParent()
return owrap(Ent_GetParent(eunwrap(self)))
end




function ents_methods:getChildren()
return instance.Sanitize(Ent_GetChildren(eunwrap(self)))
end




function ents_methods:getAttachmentParent()
return Ent_GetParentAttachment(eunwrap(self))
end





function ents_methods:lookupAttachment(name)
return Ent_LookupAttachment(eunwrap(self),name)
end






function ents_methods:getAttachment(index)
local t=Ent_GetAttachment(eunwrap(self),index)
if t then return vwrap(t.Pos),awrap(t.Ang)end
end




function ents_methods:getAttachments()
return Ent_GetAttachments(eunwrap(self))
end



function ents_methods:getCollisionGroup()
return Ent_GetCollisionGroup(eunwrap(self))
end



function ents_methods:getSolid()
return Ent_GetSolid(eunwrap(self))
end



function ents_methods:getSolidFlags()
return Ent_GetSolidFlags(eunwrap(self))
end



function ents_methods:isSolid()
return Ent_IsSolid(eunwrap(self))
end



function ents_methods:getMoveType()
return Ent_GetMoveType(eunwrap(self))
end




function ents_methods:translateBoneToPhysBone(boneid)
return Ent_TranslateBoneToPhysBone(eunwrap(self),boneid)
end




function ents_methods:translatePhysBoneToBone(boneid)
return Ent_TranslatePhysBoneToBone(eunwrap(self),boneid)
end



function ents_methods:getPhysicsObjectCount()
return Ent_GetPhysicsObjectCount(eunwrap(self))
end



function ents_methods:getPhysicsObject()
local ent=eunwrap(self)
if Ent_IsWorld(ent)then SF.Throw("Cannot get the world physobj.",2)end
 return pwrap(Ent_GetPhysicsObject(ent))
end




function ents_methods:getPhysicsObjectNum(id)
checkluatype(id,TYPE_NUMBER)
return pwrap(Ent_GetPhysicsObjectNum(eunwrap(self),id))
end



function ents_methods:getElasticity()
return Ent_GetElasticity(eunwrap(self))
end




function ents_methods:getColor()
return setmetatable({Ent_GetColor4Part(eunwrap(self))},col_meta)
end







function ents_methods:getColor4Part()
return Ent_GetColor4Part(eunwrap(self))
end




function ents_methods:getClipping()
local ent=eunwrap(self)
local ent_tbl=Ent_GetTable(ent)

local clips={}


if ent_tbl.ClipData then
 for i,clip in pairs(ent_tbl.ClipData)do
 local normal=(clip[1]||clip.n):Forward()

table.insert(clips,{
local_ent=self,
origin=vwrap((clip[4]||Vector())+normal*(clip[2]||clip.d)),
normal=vwrap(normal)
})
end
 end


 if ent_tbl.clips then
 for i,clip in pairs(ent_tbl.clips)do
 if clip.enabled~=false then
 local local_ent=false

 if clip.localentid then
 local_ent=owrap(Entity(clip.localentid))
elseif clip.entity then
 local_ent=owrap(clip.entity)
end

 table.insert(clips,{
local_ent=local_ent,
origin=vwrap(clip.origin),
normal=vwrap(clip.normal)
})
end
 end
 end


 if ent_tbl.CLIPS then
 for i,clip in pairs(ent_tbl.CLIPS)do
 if clip.ENABLED then
 table.insert(clips,{
local_ent=!clip.Global&&self||false,
origin=vwrap(Vector(clip.ORIGINX,clip.ORIGINY,clip.ORIGINZ)),
normal=vwrap(Vector(clip.NORMALX,clip.NORMALY,clip.NORMALZ))
})
end
 end
 end

 return clips
end




function ents_methods:isValid()
return Ent_IsValid(ent_meta.sf2sensitive[self])
end




function ents_methods:isPlayer()
return Ent_IsPlayer(eunwrap(self))
end




function ents_methods:isWeapon()
return Ent_IsWeapon(eunwrap(self))
end




function ents_methods:isVehicle()
return Ent_IsVehicle(eunwrap(self))
end




function ents_methods:isNPC()
return Ent_IsNPC(eunwrap(self))
end




function ents_methods:isOnGround()
return Ent_IsOnGround(eunwrap(self))
end




function ents_methods:isOnFire()
return Ent_IsOnFire(eunwrap(self))
end




function ents_methods:isAlive()
return Ent_Alive(eunwrap(self))
end



function ents_methods:getChipName()
local ent=eunwrap(self)
local tbl=Ent_GetTable(ent)
local GetGateName=tbl.GetGateName
 local GetOverlayData=tbl.GetOverlayData
 local class=Ent_GetClass(ent)
if GetGateName then
 return tostring(GetGateName(ent))
elseif class=="gmod_wire_fpga"then
 local data=GetOverlayData&&GetOverlayData(ent)
if!(data&&data.name)then return "(none)"end
 return tostring(data.name)
elseif class=="gmod_wire_gate"then
 local data=GetOverlayData&&GetOverlayData(ent)
if!(data&&data.txt)then return "(none)"end
 local lines=string.Split(data.txt,"\n")
return lines[1]
else
 SF.Throw("The entity is not a starfall, wire gate, wire fpga or expression2!",2)
end
end




function ents_methods:getChipAuthor()
local ent_tbl=Ent_GetTable(eunwrap(self))
if!ent_tbl.Starfall then SF.Throw("The entity isn't a starfall chip",2)end

 return tostring(ent_tbl.author)
end






function ents_methods:getQuotaUsed()
local ent_tbl=Ent_GetTable(eunwrap(self))
if!ent_tbl.Starfall then SF.Throw("The entity isn't a starfall chip",2)end

 return ent_tbl.instance&&ent_tbl.instance.perf.cpuTotal||0
end




function ents_methods:getQuotaAverage()
local ent=eunwrap(self)
local ent_tbl=Ent_GetTable(ent)
if ent_tbl.Starfall then
 return ent_tbl.instance&&ent_tbl.instance.perf:getAverageCpu()||0
 elseif Ent_GetClass(ent)=="gmod_wire_expression2"then
 return SERVER&&(ent_tbl.context&&ent_tbl.context.timebench||0)||(ent_tbl.GetOverlayData(ent).timebench||0)
else
 SF.Throw("The entity isn't a starfall or expression2 chip",2)
end
end





function ents_methods:getQuotaMax()
local ent=eunwrap(self)
local ent_tbl=Ent_GetTable(ent)

if ent_tbl.Starfall then
 return ent_tbl.instance&&ent_tbl.instance.perf.cpuLimit||0
 elseif Ent_GetClass(ent)=="gmod_wire_expression2"then
 return GetConVarNumber("wire_expression2_quotatime")
else
 SF.Throw("The entity isn't a starfall or expression2 chip",2)
end
end




function ents_methods:hasInstance()
local ent=eunwrap(self)
local ent_tbl=Ent_GetTable(ent)

if ent_tbl.Starfall then
 return ent_tbl.instance~=nil
 elseif Ent_GetClass(ent)=="gmod_wire_expression2"then
 return SERVER&&!ent_tbl.error
 end

 return false
end



























































function ents_methods:entIndex()
return Ent_EntIndex(eunwrap(self))
end




function ents_methods:getCreationID()
return Ent_GetCreationID(eunwrap(self))
end




function ents_methods:getClass()
return Ent_GetClass(eunwrap(self))
end




function ents_methods:getPos()
return vwrap(Ent_GetPos(eunwrap(self)))
end




function ents_methods:getLocalPos()
return vwrap(Ent_GetLocalPos(eunwrap(self)))
end




function ents_methods:getWaterLevel()
return Ent_WaterLevel(eunwrap(self))
end





function ents_methods:lookupBone(name)
checkluatype(name,TYPE_STRING)
return Ent_LookupBone(eunwrap(self),name)
end





function ents_methods:getBoneMatrix(bone)
if bone==nil then bone=0 else checkluatype(bone,TYPE_NUMBER)end

 return mwrap(Ent_GetBoneMatrix(eunwrap(self),bone))
end

 do




function ents_methods:setBoneMatrix(bone,matrix)
local matrix=munwrap(matrix)
local ent=eunwrap(self)

checkluatype(bone,TYPE_NUMBER)
checkpermission(instance,ent,"entities.setRenderProperty")

bone=math.Clamp(math.floor(bone),0,Ent_GetBoneCount(ent)-1)

local ent_tbl=Ent_GetTable(ent)
local boneTbl=ent_tbl.SF_BoneMatrix
 if matrix then
 if boneTbl then
 boneTbl[bone]=matrix
 else
 boneTbl={[bone]=matrix}
ent_tbl.SF_BoneMatrix=boneTbl
 ent:AddCallback("BuildBonePositions",function(ent,bonecount)
for i=0,bonecount-1 do
 if boneTbl[i]&&Ent_GetBoneName(ent,i)~="__INVALIDBONE__"then Ent_SetBoneMatrix(ent,i,boneTbl[i])end
 end
 end)
end
 elseif boneTbl then
 boneTbl[bone]=nil
 end
end



function ents_methods:setupBones()
Ent_SetupBones(eunwrap(self))
end
end




function ents_methods:getMatrix()
return mwrap(Ent_GetWorldTransformMatrix(eunwrap(self)))
end




function ents_methods:getBoneCount()
return Ent_GetBoneCount(eunwrap(self))
end





function ents_methods:getBoneName(bone)
if bone==nil then bone=0 else checkluatype(bone,TYPE_NUMBER)end
 return Ent_GetBoneName(eunwrap(self),bone)
end





function ents_methods:getBoneParent(bone)
if bone==nil then bone=0 else checkluatype(bone,TYPE_NUMBER)end
 return Ent_GetBoneParent(eunwrap(self),bone)
end





function ents_methods:getChildBones(bone)
checkluatype(bone,TYPE_NUMBER)
local ent=eunwrap(self)
bone=math.floor(bone)
local boneCount=Ent_GetBoneCount(ent)
if boneCount==0||bone<0||bone>=boneCount then SF.Throw("Invalid bone ".. bone,2)end
 local bones={}
for k=0,boneCount - 1 do
 if Ent_GetBoneParent(ent,k)==bone then
 bones[#bones+1]=k
 end
 end
 return bones
end






function ents_methods:getBonePosition(bone)
if bone==nil then bone=0 else checkluatype(bone,TYPE_NUMBER)end
 local pos,ang=Ent_GetBonePosition(eunwrap(self),bone)
if!pos then SF.Throw("Invalid bone ("..bone..")!",2)end
 return vwrap(pos),awrap(ang)
end





function ents_methods:getManipulateBoneAngles(bone)
if bone==nil then bone=0 else checkluatype(bone,TYPE_NUMBER)end
 return awrap(Ent_GetManipulateBoneAngles(eunwrap(self),bone))
end





function ents_methods:getManipulateBoneJiggle(bone)
if bone==nil then bone=0 else checkluatype(bone,TYPE_NUMBER)end
 return Ent_GetManipulateBoneJiggle(eunwrap(self),bone)
end





function ents_methods:getManipulateBonePosition(bone)
if bone==nil then bone=0 else checkluatype(bone,TYPE_NUMBER)end
 return vwrap(Ent_GetManipulateBonePosition(eunwrap(self),bone))
end





function ents_methods:getManipulateBoneScale(bone)
if bone==nil then bone=0 else checkluatype(bone,TYPE_NUMBER)end
 return vwrap(Ent_GetManipulateBoneScale(eunwrap(self),bone))
end




function ents_methods:obbSize()
local ent=eunwrap(self)
return vwrap(Ent_OBBMaxs(ent)- Ent_OBBMins(ent))
end




function ents_methods:obbCenter()
return vwrap(Ent_OBBCenter(eunwrap(self)))
end




function ents_methods:obbCenterW()
local ent=eunwrap(self)
return vwrap(Ent_LocalToWorld(ent,Ent_OBBCenter(ent)))
end




function ents_methods:obbMins()
return vwrap(Ent_OBBMins(eunwrap(self)))
end




function ents_methods:obbMaxs()
return vwrap(Ent_OBBMaxs(eunwrap(self)))
end





function ents_methods:worldSpaceAABB()
local a,b=Ent_WorldSpaceAABB(eunwrap(self))
return vwrap(a),vwrap(b)
end




function ents_methods:getMassCenter()
local phys=Ent_GetPhysicsObject(eunwrap(self))
if!Phys_IsValid(phys)then SF.Throw("Physics object is invalid",2)end
 return vwrap(Phys_GetMassCenter(phys))
end




function ents_methods:getMassCenterW()
local ent=eunwrap(self)
local phys=Ent_GetPhysicsObject(ent)
if!Phys_IsValid(phys)then SF.Throw("Physics object is invalid",2)end
 return vwrap(Ent_LocalToWorld(ent,Phys_GetMassCenter(phys)))
end




function ents_methods:getAngles()
return awrap(Ent_GetAngles(eunwrap(self)))
end




function ents_methods:getLocalAngles()
return awrap(Ent_GetLocalAngles(eunwrap(self)))
end




function ents_methods:getMass()
local phys=Ent_GetPhysicsObject(eunwrap(self))
if!Phys_IsValid(phys)then SF.Throw("Physics object is invalid",2)end
 return Phys_GetMass(phys)
end




function ents_methods:getInertia()
local phys=Ent_GetPhysicsObject(eunwrap(self))
if!Phys_IsValid(phys)then SF.Throw("Physics object is invalid",2)end
 return vwrap(Phys_GetInertia(phys))
end




function ents_methods:getVelocity()
return vwrap(Ent_GetVelocity(eunwrap(self)))
end




function ents_methods:getLocalVelocity()
local ent=eunwrap(self)
return vwrap(Ent_WorldToLocal(ent,Ent_GetVelocity(ent)+Ent_GetPos(ent)))
end




function ents_methods:getAngleVelocity()
local phys=Ent_GetPhysicsObject(eunwrap(self))
if!Phys_IsValid(phys)then SF.Throw("Physics object is invalid",2)end
 return vwrap(Phys_GetAngleVelocity(phys))
end




function ents_methods:getAngleVelocityAngle()
local phys=Ent_GetPhysicsObject(eunwrap(self))
if!Phys_IsValid(phys)then SF.Throw("Physics object is invalid",2)end
 local vec=Phys_GetAngleVelocity(phys)
return awrap(Angle(vec.y,vec.z,vec.x))
end





function ents_methods:localToWorld(data)
return vwrap(Ent_LocalToWorld(eunwrap(self),vunwrap1(data)))
end

















do
 function ents_methods:localToWorldVector(data)
local ent=eunwrap(self)
return vwrap(Ent_LocalToWorld(ent,vunwrap1(data))- Ent_GetPos(ent))
end

 function ents_methods:worldToLocalVector(data)
local ent=eunwrap(self)
return vwrap(Ent_WorldToLocal(ent,vunwrap1(data)+Ent_GetPos(ent)))
end
end





function ents_methods:localToWorldAngles(data)
return awrap(Ent_LocalToWorldAngles(eunwrap(self),aunwrap1(data)))
end





function ents_methods:worldToLocal(data)
return vwrap(Ent_WorldToLocal(eunwrap(self),vunwrap1(data)))
end





function ents_methods:worldToLocalAngles(data)
return awrap(Ent_WorldToLocalAngles(eunwrap(self),aunwrap1(data)))
end




function ents_methods:lookupSequence(animation)
checkluatype(animation,TYPE_STRING)
return Ent_LookupSequence(eunwrap(self),animation)
end



function ents_methods:getSequence()
return Ent_GetSequence(eunwrap(self))
end




function ents_methods:getSequenceName(id)
checkluatype(id,TYPE_NUMBER)
return Ent_GetSequenceName(eunwrap(self),id)
end




function ents_methods:getSequenceInfo(id)
local ent=eunwrap(self)
checkluatype(id,TYPE_NUMBER)
if id<0||id>Ent_GetSequenceCount(ent)- 1 then SF.Throw("Sequence ID out of bounds",2)end
 local info=Ent_GetSequenceInfo(eunwrap(self),id)
info.bbmin=vwrap(info.bbmin)
info.bbmax=vwrap(info.bbmax)
return info
end



function ents_methods:getSequenceList()
return Ent_GetSequenceList(eunwrap(self))
end



function ents_methods:getSequenceCount()
return Ent_GetSequenceCount(eunwrap(self))
end



function ents_methods:isNextBot()
return Ent_IsNextBot(eunwrap(self))
end



function ents_methods:isSequenceFinished()
return Ent_IsSequenceFinished(eunwrap(self))
end




function ents_methods:sequenceDuration(id)
local ent=eunwrap(self)
if id~=nil then checkluatype(id,TYPE_NUMBER)end

 return Ent_SequenceDuration(ent,id)
end




function ents_methods:setPose(pose,value)
local ent=eunwrap(self)
checkpermission(instance,ent,"entities.setRenderProperty")

Ent_SetPoseParameter(ent,pose,value)
end




function ents_methods:getPose(pose)
return Ent_GetPoseParameter(eunwrap(self),pose)
end



function ents_methods:getPoseCount()
return Ent_GetNumPoseParameters(eunwrap(self))
end




function ents_methods:getPoseIndex(pose)
return Ent_LookupPoseParameter(eunwrap(self),pose)
end




function ents_methods:getPoseName(id)
return Ent_GetPoseParameterName(eunwrap(self),id)
end





function ents_methods:getPoseRange(id)
return Ent_GetPoseParameterRange(eunwrap(self),id)
end



function ents_methods:getFlexes()
local ent=eunwrap(self)
local flexes={}
for i=0,Ent_GetFlexNum(ent)-1 do
 flexes[Ent_GetFlexName(ent,i)]=i
 end
 return flexes
end




function ents_methods:getFlexByName(name)
checkluatype(name,TYPE_STRING)
return Ent_GetFlexIDByName(eunwrap(self),name)
end




function ents_methods:getFlexName(id)
checkluatype(id,TYPE_NUMBER)
return Ent_GetFlexName(eunwrap(self),id)
end



function ents_methods:hasFlexManipulations()
return Ent_HasFlexManipulatior(eunwrap(self))
end




function ents_methods:getFlexWeight(flexid)
local ent=eunwrap(self)

checkluatype(flexid,TYPE_NUMBER)
flexid=math.floor(flexid)

if flexid<0||flexid>=Ent_GetFlexNum(ent)then
 SF.Throw("Invalid flex: "..flexid,2)
end

 return Ent_GetFlexWeight(ent,flexid)
end




function ents_methods:setFlexWeight(flexid,weight)
local ent=eunwrap(self)

checkluatype(flexid,TYPE_NUMBER)
checkluatype(weight,TYPE_NUMBER)
flexid=math.floor(flexid)



do
 checkpermission(instance,ent,"entities.setRenderProperty")
end

 if flexid<0||flexid>=Ent_GetFlexNum(ent)then
 SF.Throw("Invalid flex: "..flexid,2)
end

 Ent_SetFlexWeight(ent,flexid,weight)
end



function ents_methods:getFlexScale()
return Ent_GetFlexScale(eunwrap(self))
end



function ents_methods:setFlexScale(scale)
local ent=eunwrap(self)
checkluatype(scale,TYPE_NUMBER)



do
 checkpermission(instance,ent,"entities.setRenderProperty")
end

 Ent_SetFlexScale(ent,scale)
end






function ents_methods:getFlexBounds(flexid)
local ent=eunwrap(self)

checkluatype(flexid,TYPE_NUMBER)
flexid=math.floor(flexid)

if flexid<0||flexid>=Ent_GetFlexNum(ent)then
 SF.Throw("Invalid flex: "..flexid,2)
end

 return Ent_GetFlexBounds(ent,flexid)
end




function ents_methods:setEyeTarget(pos)
local ent=eunwrap(self)
local vec=vunwrap(pos)
checkvector(vec)
checkpermission(instance,ent,SERVER&&"entities.canTool"||"entities.setRenderProperty")

Ent_SetEyeTarget(ent,vec)
end




function ents_methods:getModel()
return Ent_GetModel(eunwrap(self))
end




function ents_methods:getEffectModel()
local ent=eunwrap(self)

if Ent_GetClass(ent)~="prop_effect"then
 SF.Throw("This only works on prop_effect",2)
end

 return Ent_GetModel(Ent_GetTable(ent).AttachedEntity)
end






function ents_methods:getModelBounds()
local minvec,maxvec=Ent_GetModelBounds(eunwrap(self))
return vwrap(minvec),vwrap(maxvec)
end




function ents_methods:getModelContents()
return Ent_GetModelContents(eunwrap(self))
end




function ents_methods:getModelRadius()
return Ent_GetModelRadius(eunwrap(self))
end




function ents_methods:getModelScale()
return Ent_GetModelScale(eunwrap(self))
end






function ents_methods:getModelRenderBounds()
local minvec,maxvec=Ent_GetModelRenderBounds(eunwrap(self))
return vwrap(minvec),vwrap(maxvec)
end






function ents_methods:getCollisionBounds()
local minvec,maxvec=Ent_GetCollisionBounds(eunwrap(self))
return vwrap(minvec),vwrap(maxvec)
end







function ents_methods:getRotatedAABB(min,max)
local minvec,maxvec=Ent_GetRotatedAABB(eunwrap(self),vunwrap1(min),vunwrap2(max))
return vwrap(minvec),vwrap(maxvec)
end




function ents_methods:getMaxHealth()
return Ent_GetMaxHealth(eunwrap(self))
end




function ents_methods:getHealth()
return Ent_Health(eunwrap(self))
end




function ents_methods:getEyeAngles()
return awrap(Ent_EyeAngles(eunwrap(self)))
end





function ents_methods:getEyePos()
local pos1,pos2=Ent_EyePos(eunwrap(self))
if pos2 then
 return vwrap(pos1),vwrap(pos2)
end
 return vwrap(pos1)
end




function ents_methods:getMaterial()
return Ent_GetMaterial(eunwrap(self))||""
end





function ents_methods:getSubMaterial(index)
checkluatype(index,TYPE_NUMBER)
if index<0||index>31 then SF.Throw("Index must be an int in range 0 - 31")end

 return Ent_GetSubMaterial(eunwrap(self),index)||""
end




function ents_methods:getMaterials()
return Ent_GetMaterials(eunwrap(self))||{}
end




function ents_methods:getUp()
return vwrap(Ent_GetUp(eunwrap(self)))
end




function ents_methods:getRight()
return vwrap(Ent_GetRight(eunwrap(self)))
end




function ents_methods:getForward()
return vwrap(Ent_GetForward(eunwrap(self)))
end




function ents_methods:getCreationTime()
return Ent_GetCreationTime(eunwrap(self))
end





function ents_methods:isEffectActive(effect)
checkluatype(effect,TYPE_NUMBER)
return Ent_IsEffectActive(eunwrap(self),effect)
end




function ents_methods:setPersistent(persist)
checkluatype(persist,TYPE_BOOL)
local ent=eunwrap(self)
checkpermission(instance,ent,"entities.setPersistent")
Ent_SetPersistent(ent,persist)
end




function ents_methods:getPersistent()
return Ent_GetPersistent(eunwrap(self))
end





function ents_methods:entOwner()
return owrap(Ent_GetOwner(eunwrap(self)))
end







function ents_methods:getHitBoxBounds(hitbox,group)
checkluatype(hitbox,TYPE_NUMBER)
checkluatype(group,TYPE_NUMBER)
local mins,maxs=Ent_GetHitBoxBounds(eunwrap(self),hitbox,group)
if mins&&maxs then
 return vwrap(mins),vwrap(maxs)
end
end





function ents_methods:getHitBoxCount(group)
checkluatype(group,TYPE_NUMBER)
return Ent_GetHitBoxCount(eunwrap(self),group)
end






function ents_methods:getHitBoxBone(hitbox,group)
checkluatype(hitbox,TYPE_NUMBER)
checkluatype(group,TYPE_NUMBER)
return Ent_GetHitBoxBone(eunwrap(self),hitbox,group)
end





function ents_methods:getHitBoxSet()
return Ent_GetHitboxSet(eunwrap(self))
end




function ents_methods:getHitBoxSetCount()
return Ent_GetHitboxSetCount(eunwrap(self))
end






function ents_methods:getHitBoxHitGroup(hitbox,hitboxset)
checkluatype(hitbox,TYPE_NUMBER)
checkluatype(hitboxset,TYPE_NUMBER)
return Ent_GetHitBoxHitGroup(eunwrap(self),hitbox,hitboxset)
end




function ents_methods:getBrushSurfaces()
local t=Ent_GetBrushSurfaces(eunwrap(self))
if!t then return end
 local out={}
for k,surface in ipairs(t)do
 out[k]=swrap(surface)
end
 return out
end







function ents_methods:getBrushPlane(id)
checkluatype(id,TYPE_NUMBER)
local origin,normal,distance=Ent_GetBrushPlane(eunwrap(self),id)
return vwrap(origin),vwrap(normal),distance
end




function ents_methods:getBrushPlaneCount()
return Ent_GetBrushPlaneCount(eunwrap(self))
end





function ents_methods:getDTAngle(key)
checkluatype(key,TYPE_NUMBER)
if key<0||key>31 then SF.Throw("Key must be an int in range 0 - 31")end
 return awrap(Ent_GetDTAngle(eunwrap(self),key))
end





function ents_methods:getDTBool(key)
checkluatype(key,TYPE_NUMBER)
if key<0||key>31 then SF.Throw("Key must be an int in range 0 - 31")end
 return Ent_GetDTBool(eunwrap(self),key)
end





function ents_methods:getDTEntity(key)
checkluatype(key,TYPE_NUMBER)
if key<0||key>31 then SF.Throw("Key must be an int in range 0 - 31")end
 return owrap(Ent_GetDTEntity(eunwrap(self),key))
end





function ents_methods:getDTFloat(key)
checkluatype(key,TYPE_NUMBER)
if key<0||key>31 then SF.Throw("Key must be an int in range 0 - 31")end
 return Ent_GetDTFloat(eunwrap(self),key)
end





function ents_methods:getDTInt(key)
checkluatype(key,TYPE_NUMBER)
if key<0||key>31 then SF.Throw("Key must be an int in range 0 - 31")end
 return Ent_GetDTInt(eunwrap(self),key)
end





function ents_methods:getDTString(key)
checkluatype(key,TYPE_NUMBER)
if key<0||key>31 then SF.Throw("Key must be an int in range 0 - 31")end
 return Ent_GetDTString(eunwrap(self),key)
end





function ents_methods:getDTVector(key)
checkluatype(key,TYPE_NUMBER)
if key<0||key>31 then SF.Throw("Key must be an int in range 0 - 31")end
 return vwrap(Ent_GetDTVector(eunwrap(self),key))
end





function ents_methods:getNWVar(key)
checkluatype(key,TYPE_STRING)

local result=Ent_GetNWEntity(eunwrap(self),key)
if result==NULL then return end
 return owrap(result)
end




function ents_methods:getNWVarTable()
return instance.Sanitize(Ent_GetNWVarTable(eunwrap(self)))
end




function ents_methods:getBoundingRadius()
return Ent_BoundingRadius(eunwrap(self))
end






function ents_methods:isDormant()
return Ent_IsDormant(eunwrap(self))
end






function ents_methods:getNearestPoint(pos)
return vwrap(Ent_NearestPoint(eunwrap(self),vunwrap1(pos)))
end






function ents_methods:getSaveTable(showAll)
return instance.Sanitize(Ent_GetSaveTable(eunwrap(self),showAll&&true||false))
end





function ents_methods:getInternalVariable(variableName)
checkluatype(variableName,TYPE_STRING)
local result=Ent_GetInternalVariable(eunwrap(self),variableName)
return istable(result)&&instance.Sanitize(result)||owrap(result)
end




function ents_methods:mapCreationID()
return Ent_MapCreationID(eunwrap(self))
end




function ents_methods:getNetworkVars()
local ent=eunwrap(self)
local ent_tbl=Ent_GetTable(ent)
return istable(ent_tbl.dt)&&instance.Sanitize(ent_tbl.GetNetworkVars(ent))||nil
end




function ents_methods:getGravity()
return eunwrap(self):GetGravity()
end




function ents_methods:getGroundEntity()
return owrap(Ent_GetGroundEntity(eunwrap(self)))
end

end
