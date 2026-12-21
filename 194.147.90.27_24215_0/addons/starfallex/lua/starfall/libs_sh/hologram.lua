-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/hologram.lua

local checkluatype=SF.CheckLuaType
local registerprivilege=SF.Permissions.registerPrivilege
local ENT_META=FindMetaTable("Entity")
local Ent_GetTable=ENT_META.GetTable

registerprivilege("hologram.modify","Modify holograms","Allows the user to modify holograms",{entities={}})
registerprivilege("hologram.create","Create hologram","Allows the user to create holograms",CLIENT&&{client={}}||nil)
registerprivilege("hologram.setRenderProperty","RenderProperty","Allows the user to change the rendering of an entity",{entities={}})

local entList=SF.EntManager("holograms","holograms",200,"The number of holograms allowed to spawn via Starfall scripts for a single player")
local maxclips=CreateConVar("sf_holograms_maxclips","8",{FCVAR_ARCHIVE,FCVAR_REPLICATED},"The max number of clips per hologram entity")

SF.ResourceCounters.Holograms={icon="icon16/bricks.png",count=function(ply)return entList:get(ply)end}

local cl_hologram_meta_overrides={
CPPIGetOwner=function(ent)return Ent_GetTable(ent).SFHoloOwner end,
CPPICanTool=function(ent,pl)return Ent_GetTable(ent).SFHoloOwner==pl end,
CPPICanPhysgun=function(ent,pl)return Ent_GetTable(ent).SFHoloOwner==pl end
}
local cl_hologram_meta={
__index=function(ent,k)return cl_hologram_meta_overrides[k]||ENT_META.__index(ent,k)end,
__newindex=ENT_META.__newindex,
__concat=ENT_META.__concat,
__tostring=ENT_META.__tostring,
__eq=ENT_META.__eq,
}
SF.Cl_Hologram_Meta=cl_hologram_meta

local plyHoloRenderBurst



do
 plyHoloRenderBurst=SF.BurstObject("holograms_draw","rendered holograms",200,200,"Number of holograms that can be rendered per frame","Number of holograms that can be rendered per frame")
function plyHoloRenderBurst:calc(obj)
local t=RealTime()
local new=math.min(obj.val+(t - obj.lasttick)/RealFrameTime()*self.rate,self.max)
obj.val=new
 obj.lasttick=t
 return new
 end
end






SF.RegisterLibrary("hologram")





SF.RegisterType("Hologram","entity",nil,nil,"Entity")



return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end
local Ent_AddEffects,Ent_DisableMatrix,Ent_DrawModel,Ent_EnableMatrix,Ent_GetColor4Part,Ent_GetTable,Ent_IsValid,Ent_LookupSequence,Ent_OBBMaxs,Ent_OBBMins,Ent_RemoveEffects,Ent_ResetSequence,Ent_SetAngles,Ent_SetCycle,Ent_SetLocalAngles,Ent_SetLocalAngularVelocity,Ent_SetLocalPos,Ent_SetLocalVelocity,Ent_SetModel,Ent_SetMoveType,Ent_SetPlaybackRate,Ent_SetPos,Ent_SetupBones,Ent_Spawn=ENT_META.AddEffects,ENT_META.DisableMatrix,ENT_META.DrawModel,ENT_META.EnableMatrix,ENT_META.GetColor4Part,ENT_META.GetTable,ENT_META.IsValid,ENT_META.LookupSequence,ENT_META.OBBMaxs,ENT_META.OBBMins,ENT_META.RemoveEffects,ENT_META.ResetSequence,ENT_META.SetAngles,ENT_META.SetCycle,ENT_META.SetLocalAngles,ENT_META.SetLocalAngularVelocity,ENT_META.SetLocalPos,ENT_META.SetLocalVelocity,ENT_META.SetModel,ENT_META.SetMoveType,ENT_META.SetPlaybackRate,ENT_META.SetPos,ENT_META.SetupBones,ENT_META.Spawn

local hologram_library=instance.Libraries.hologram
local hologram_methods,hologram_meta,wrap,unwrap=instance.Types.Hologram.Methods,instance.Types.Hologram,instance.Types.Hologram.Wrap,instance.Types.Hologram.Unwrap
local ents_methods,ent_meta,ewrap,eunwrap=instance.Types.Entity.Methods,instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap
local ang_meta,awrap,aunwrap=instance.Types.Angle,instance.Types.Angle.Wrap,instance.Types.Angle.Unwrap
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap
local mtx_meta,mwrap,munwrap=instance.Types.VMatrix,instance.Types.VMatrix.Wrap,instance.Types.VMatrix.Unwrap

local VECTOR_PLAYER_COLOR_DISABLED=Vector(-1,-1,-1)

local vunwrap1,vunwrap2
local aunwrap1
instance:AddHook("initialize",function()
hologram_meta.__tostring=ent_meta.__tostring
 vunwrap1,vunwrap2=vec_meta.QuickUnwrap1,vec_meta.QuickUnwrap2
 aunwrap1=ang_meta.QuickUnwrap1
end)

instance:AddHook("deinitialize",function()


do

 timer.Simple(0,function()
entList:deinitialize(instance,true)
end)
end
end)




function ents_methods:toHologram()
local ent=eunwrap(self)
if!Ent_GetTable(ent).IsSFHologram then SF.Throw("The entity isn't a hologram",2)end
 return wrap(ent)
end

local scale_identity=Vector(1,1,1)






function hologram_library.create(pos,ang,model,scale)
checkpermission(instance,nil,"hologram.create")
checkluatype(model,TYPE_STRING)
if CLIENT&&instance.data.render.isRendering then SF.Throw("Can't create hologram while rendering!",2)end

 local ply=instance.player
 pos=SF.clampPos(vunwrap1(pos))
ang=aunwrap1(ang)
model=SF.CheckModel(model,ply)
if scale~=nil then scale=vunwrap(scale)else scale=scale_identity end

 entList:checkuse(ply,1)

local holoent
 local ok,err=instance:runExternal(function()


do
 holoent=ents.CreateClientside("starfall_hologram")
debug.setmetatable(holoent,cl_hologram_meta)
end

 local ent_tbl=Ent_GetTable(holoent)
Ent_SetPos(holoent,pos)
Ent_SetAngles(holoent,ang)
Ent_SetModel(holoent,model)
Ent_Spawn(holoent)
ent_tbl.SetScale(holoent,scale)



do
 ent_tbl.SFHoloOwner=ply
 end
 end)
if!ok then
 if Ent_IsValid(holoent)then holoent:Remove()end
 SF.Throw("Failed to create entity (".. tostring(err).. ")",2)
end
 entList:register(instance,holoent)
instance:checkCpu()

return wrap(holoent)
end



function hologram_library.canSpawn()
if!SF.Permissions.hasAccess(instance,nil,"hologram.create")then return false end
 return entList:check(instance.player)>0
end



function hologram_library.hologramsLeft()
if!SF.Permissions.hasAccess(instance,nil,"hologram.create")then return 0 end
 return entList:check(instance.player)
end












































do



 function hologram_methods:setPos(vec)
local holo=unwrap(self)
checkpermission(instance,holo,"hologram.setRenderProperty")

Ent_SetPos(holo,SF.clampPos(vunwrap1(vec)))

local sfParent=SF.Parent.Get(holo)
if sfParent&&Ent_IsValid(sfParent.parent)then sfParent:updateTransform()end
 end




 function hologram_methods:setAngles(ang)
local holo=unwrap(self)
checkpermission(instance,holo,"hologram.setRenderProperty")

Ent_SetAngles(holo,aunwrap1(ang))

local sfParent=SF.Parent.Get(holo)
if sfParent&&Ent_IsValid(sfParent.parent)then sfParent:updateTransform()end
 end




 function hologram_methods:setLocalPos(vec)
local holo=unwrap(self)
checkpermission(instance,holo,"hologram.setRenderProperty")

Ent_SetLocalPos(holo,SF.clampPos(vunwrap1(vec)))

local sfParent=SF.Parent.Get(holo)
if sfParent&&Ent_IsValid(sfParent.parent)then sfParent:updateTransform()end
 end




 function hologram_methods:setLocalAngles(ang)
local holo=unwrap(self)
checkpermission(instance,holo,"hologram.setRenderProperty")

Ent_SetLocalAngles(holo,aunwrap1(ang))

local sfParent=SF.Parent.Get(holo)
if sfParent&&Ent_IsValid(sfParent.parent)then sfParent:updateTransform()end
 end




 function hologram_methods:setFilterMag(val)
local holo=unwrap(self)
local ent_tbl=Ent_GetTable(holo)
checkpermission(instance,holo,"hologram.setRenderProperty")

if val~=nil then
 checkluatype(val,TYPE_NUMBER)
ent_tbl.filter_mag=val
 else
 ent_tbl.filter_mag=nil
 end
 ent_tbl.renderstack:makeDirty()
end




 function hologram_methods:setFilterMin(val)
local holo=unwrap(self)
local ent_tbl=Ent_GetTable(holo)
checkpermission(instance,holo,"hologram.setRenderProperty")

if val~=nil then
 checkluatype(val,TYPE_NUMBER)
ent_tbl.filter_min=val
 else
 ent_tbl.filter_min=nil
 end
 ent_tbl.renderstack:makeDirty()
end




 function hologram_methods:setRenderMatrix(mat)
local holo=unwrap(self)
local ent_tbl=Ent_GetTable(holo)
checkpermission(instance,holo,"hologram.setRenderProperty")

if mat~=nil then
 local matrix=munwrap(mat)
if matrix:IsIdentity()then
 ent_tbl.HoloMatrix=nil
 Ent_DisableMatrix(holo,"RenderMultiply")
else
 ent_tbl.HoloMatrix=matrix
 Ent_EnableMatrix(holo,"RenderMultiply",matrix)
end
 else
 ent_tbl.HoloMatrix=nil
 Ent_DisableMatrix(holo,"RenderMultiply")
end
 end

 local render_GetColorModulation,render_GetBlend=render.GetColorModulation,render.GetBlend
 local render_SetColorModulation,render_SetBlend=render.SetColorModulation,render.SetBlend




 function hologram_methods:draw(noTint)
if!instance.data.render.isRendering then SF.Throw("Not in rendering hook.",2)end
 plyHoloRenderBurst:use(instance.player,1)

local holo=unwrap(self)
Ent_SetupBones(holo)

if noTint then
 Ent_DrawModel(holo)
else
 local cr,cg,cb,ca=Ent_GetColor4Part(holo)
local ocr,ocg,ocb=render_GetColorModulation()
local oca=render_GetBlend()

render_SetColorModulation(cr/ 255,cg/ 255,cb/ 255)
render_SetBlend(ca/ 255)

Ent_DrawModel(holo)

render_SetColorModulation(ocr,ocg,ocb)
render_SetBlend(oca)
end
 end
end






function hologram_methods:setPlayerColor(color)
local holo=unwrap(self)
checkpermission(instance,holo,"hologram.setRenderProperty")
color=color~=nil&&vunwrap(color)||VECTOR_PLAYER_COLOR_DISABLED
 Ent_GetTable(holo).SetPlayerColorInternal(holo,color)
end






function hologram_methods:getPlayerColor()
local holo=unwrap(self)
local color=Ent_GetTable(holo).GetPlayerColorInternal(holo)
if color==VECTOR_PLAYER_COLOR_DISABLED then return nil end
 return vwrap(color)
end








function hologram_methods:setClip(index,enabled,origin,normal,entity)
local holo=unwrap(self)
local ent_tbl=Ent_GetTable(holo)

checkluatype(index,TYPE_NUMBER)
checkluatype(enabled,TYPE_BOOL)

checkpermission(instance,holo,"hologram.setRenderProperty")

if enabled then
 if entity~=nil then
 entity=eunwrap(entity)
end

 origin,normal=vunwrap(origin),vunwrap(normal)

local clips=holo.clips
 if!clips[index]then
 local max=maxclips:GetInt()
if table.Count(clips)==max then
 SF.Throw("The maximum hologram clips is ".. max,2)
end
 end

 ent_tbl.SetClip(holo,index,enabled,normal,origin,entity)
else
 ent_tbl.SetClip(holo,index,false)
end
end




function hologram_methods:setScale(scale)
local holo=unwrap(self)
checkpermission(instance,holo,"hologram.setRenderProperty")
Ent_GetTable(holo).SetScale(holo,vunwrap(scale))
end




function hologram_methods:setSize(size)
local holo=unwrap(self)
checkpermission(instance,holo,"hologram.setRenderProperty")

size=vunwrap1(size)
local bounds=Ent_OBBMaxs(holo)- Ent_OBBMins(holo)
local scale=Vector(size[1]/ bounds[1],size[2]/ bounds[2],size[3]/ bounds[3])
Ent_GetTable(holo).SetScale(holo,scale)
end




function hologram_methods:getScale()
local holo=unwrap(self)
return vwrap(Ent_GetTable(holo).GetScale(holo))
end




function hologram_methods:suppressEngineLighting(suppress)
local holo=unwrap(self)
checkluatype(suppress,TYPE_BOOL)
checkpermission(instance,holo,"hologram.setRenderProperty")
Ent_GetTable(holo).SetSuppressEngineLighting(holo,suppress)
end




function hologram_methods:getSuppressEngineLighting()
local holo=unwrap(self)
return Ent_GetTable(holo).GetSuppressEngineLighting(holo)
end



function hologram_methods:setModel(model)
local holo=unwrap(self)
checkluatype(model,TYPE_STRING)
model=SF.NormalizePath(model)

if(SERVER&&!util.IsValidModel(model))||(CLIENT&&string.GetExtensionFromFilename(model)~="mdl")then SF.Throw("Invalid model",2)end

 checkpermission(instance,holo,"hologram.setRenderProperty")

Ent_SetModel(holo,model)
end






function hologram_methods:setAnimation(animation,frame,rate)
local holo=unwrap(self)
local ent_tbl=Ent_GetTable(holo)
checkpermission(instance,holo,"hologram.setRenderProperty")

if isstring(animation)then
 animation=Ent_LookupSequence(holo,animation)
elseif!isnumber(animation)then
 SF.ThrowTypeError("number or string",SF.GetType(animation),2)
end

 if animation~=nil then
 Ent_ResetSequence(holo,animation)
ent_tbl.AutomaticFrameAdvance=animation~=-1
 do ent_tbl.renderstack:makeDirty()end
 end
 if frame~=nil then
 checkluatype(frame,TYPE_NUMBER)
Ent_SetCycle(holo,frame)
end
 if rate~=nil then
 checkluatype(rate,TYPE_NUMBER)
Ent_SetPlaybackRate(holo,rate)
end
end




function hologram_methods:setCullMode(mode)
checkluatype(mode,TYPE_NUMBER)
local holo=unwrap(self)
checkpermission(instance,holo,"entities.setRenderProperty")

Ent_GetTable(holo).SetCullMode(holo,mode==1)
end





function hologram_methods:setRenderGroup(group)
local holo=unwrap(self)
checkpermission(instance,holo,"entities.setRenderProperty")

if group then
 checkluatype(group,TYPE_NUMBER)
if!SF.allowedRenderGroups[group]then SF.Throw("Invalid rendergroup!")end
 Ent_GetTable(holo).SetRenderGroupInternal(holo,group)
else
 Ent_GetTable(holo).SetRenderGroupInternal(holo,-1)
end
end




function hologram_methods:addEffects(effect)
checkluatype(effect,TYPE_NUMBER)
local holo=unwrap(self)
checkpermission(instance,holo,"entities.setRenderProperty")

Ent_AddEffects(holo,effect)
end




function hologram_methods:removeEffects(effect)
checkluatype(effect,TYPE_NUMBER)
local holo=unwrap(self)
checkpermission(instance,holo,"entities.setRenderProperty")

Ent_RemoveEffects(holo,effect)
end



function hologram_methods:remove()
if CLIENT&&instance.data.render.isRendering then SF.Throw("Cannot remove while in rendering hook!",2)end
 local holo=unwrap(self)
checkpermission(instance,holo,"hologram.modify")

entList:remove(holo)
end



function hologram_library.removeAll()
if CLIENT&&instance.data.render.isRendering then SF.Throw("Cannot remove while in rendering hook!",2)end
 entList:clear(instance)
end


end
