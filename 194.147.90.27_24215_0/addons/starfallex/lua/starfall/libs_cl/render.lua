-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_cl/render.lua
local render=render
local surface=surface
local mesh=mesh
local clamp=math.Clamp
local max=math.max
local cam=cam
local pcall=pcall
local setmetatable=setmetatable
local dgetmeta=debug.getmetatable
local checkluatype=SF.CheckLuaType
local checkvector=SF.CheckVector
local haspermission=SF.Permissions.hasAccess
local registerprivilege=SF.Permissions.registerPrivilege
local COL_META,ENT_META,VEC_META=FindMetaTable("Color"),FindMetaTable("Entity"),FindMetaTable("Vector")
local Col_SetUnpacked=COL_META.SetUnpacked
local Col_Unpack=COL_META.Unpack
local Vec_SetUnpacked=VEC_META.SetUnpacked
local Vec_Unpack=VEC_META.Unpack
local Ent_GetTable=ENT_META.GetTable

registerprivilege("render.screen","Render Screen","Allows the user to render to a starfall screen",{client={}})
registerprivilege("render.offscreen","Render Screen","Allows the user to render without a screen",{client={}})
registerprivilege("render.renderView","Render View","Allows the user to render the world again with custom perspective",{client={}})
registerprivilege("render.renderscene","Render Scene","Allows the user to render a world again without a screen with custom perspective",{client={}})
registerprivilege("render.effects","Render Effects","Allows the user to render special effects such as screen blur, color modification, and bloom",{client={}})
registerprivilege("render.captureImage","Render Capture Image","Allows capturing a rendertarget into an image format",{client={default=1}})
registerprivilege("render.fog","Render Fog","Allows the user to control fog",{client={}})
registerprivilege("render.hud","Render Hud","Allows the user to render to your hud",{client={default=5}})
registerprivilege("render.calcview","Render CalcView","Allows the use of the CalcView hook",{client={default=5}})
registerprivilege("render.calcviewmodelview","Render CalcViewModelView","Allows the use of the CalcViewModelView hook",{client={default=5}})
registerprivilege("render.screenshake","Render Screen Shake","Allows screen shaking",{client={default=5}})
registerprivilege("render.screeneffect","Screenspace effects","Allows the use of screenspace effects",{client={default=5}})

local cv_max_fonts=CreateConVar("sf_render_maxfonts","30",{FCVAR_ARCHIVE})
local cv_max_maxrenderviewsperframe=CreateConVar("sf_render_maxrenderviewsperframe","2",{FCVAR_ARCHIVE})

local RT_Material=CreateMaterial("SF_RT_Material","UnlitGeneric",{
["$nolod"]=1,
["$ignorez"]=1,
["$vertexcolor"]=1,
["$vertexalpha"]=1
})
SF.RT_Material=RT_Material

local playerFonts=SF.EntityTable("playerFonts")

local defined_fonts={
DebugFixed=true,
DebugFixedSmall=true,
Default=true,
Marlett=true,
Trebuchet18=true,
Trebuchet24=true,
HudHintTextLarge=true,
HudHintTextSmall=true,
CenterPrintText=true,
HudSelectionText=true,
CloseCaption_Normal=true,
CloseCaption_Bold=true,
CloseCaption_BoldItalic=true,
ChatFont=true,
TargetID=true,
TargetIDSmall=true,
HL2MPTypeDeath=true,
BudgetLabel=true,
HudNumbers=true,
DermaDefault=true,
DermaDefaultBold=true,
DermaLarge=true,
GModNotify=true,
ScoreboardDefault=true,
ScoreboardDefaultTitle=true,
GModToolName=true,
GModToolSubtitle=true,
GModToolHelp=true,
GModToolScreen=true,
ContentHeader=true,
GModWorldtip=true,
}
SF.DefinedFonts=defined_fonts

local function buildCircleMesh(vertexCount)
local circleMesh=Mesh()

local vtxX,vtxY=1,0
 local vtxU,vtxV=1,0.5
 local rotX=math.cos(2*math.pi/ vertexCount)
local rotY=math.sqrt(1 - rotX*rotX)

local origin=vector_origin
 local pos=Vector(vtxX,vtxY,0)

mesh.Begin(circleMesh,MATERIAL_TRIANGLES,vertexCount)

for _=1,vertexCount do
 mesh.Position(origin)
mesh.TexCoord(0,0.5,0.5)
mesh.Color(255,255,255,255)
mesh.AdvanceVertex()

mesh.Position(pos)
mesh.TexCoord(0,vtxU,vtxV)
mesh.Color(255,255,255,255)
mesh.AdvanceVertex()

vtxX,vtxY=rotX*vtxX - rotY*vtxY,rotY*vtxX+rotX*vtxY
 vtxU,vtxV=(vtxX+1)*0.5,(vtxY+1)*0.5
 Vec_SetUnpacked(pos,vtxX,vtxY,0)

mesh.Position(pos)
mesh.TexCoord(0,vtxU,vtxV)
mesh.Color(255,255,255,255)
mesh.AdvanceVertex()
end

 mesh.End()

return circleMesh
end

local circleMesh=buildCircleMesh(32)
local circleMeshMatrix=Matrix()
local circleMeshVector=Vector()
local circleMeshMaterial=CreateMaterial("SF_Circle_Material","UnlitGeneric",{
["$basetexture"]="color/white",
["$model"]=1,
["$vertexalpha"]=1,
["$vertexcolor"]=1
})

local currentcolor=Color(0,0,0,0)
local defaultFont
local MATRIX_STACK_LIMIT=8
local matrix_stack={}
local view_matrix_stack={}
local renderingView=false
local renderingViewRt
local drawViewerInView=false
local MAX_CLIPPING_PLANES=4
local pushedClippingPlanes=0
local pp={
add=Material("pp/add"),
sub=Material("pp/sub"),
bloom=Material("pp/bloom"),
colour=Material("pp/colour"),
downsample=Material("pp/downsample"),
texturize=Material("pp/texturize")

}
local tex_screenEffect=render.GetScreenEffectTexture(0)

local rt_bank=SF.ResourceHandler("render_rendertargets","Render targets","20","The max number of user created rendertargets",
function(_,i)
return GetRenderTarget("Starfall_CustomRT_".. i,1024,1024)
end,
function(_,Rt)
render.PushRenderTarget(Rt)
render.Clear(0,0,0,255,true)
render.PopRenderTarget()
end
)

local pixhandle_bank=SF.ResourceHandler("render_pixvishandlesperframe","Pixvis handles","50","How many render.isPixelVisible can be called per frame",
function()
return util.GetPixelVisibleHandle()
end
)

hook.Add("PreRender","SF_PreRender_ResetRenderedViews",function()
for instance,_ in pairs(SF.allInstances)do
 local renderdata=instance.data.render
 renderdata.renderedViews=0

 for k,v in ipairs(renderdata.usedPixelVis)do
 pixhandle_bank:free(instance.player,v)
renderdata.usedPixelVis[k]=nil
 end
 end
end)

local dummyrt=GetRenderTarget("starfall_dummyrt",32,32)

local function cleanupRender(instance)
instance:cleanupRender()
end

local function cleanupRenderAllowTrueReturn(instance,args)
instance:cleanupRender()
if args[1]&&args[2]==true then return true end
end

local function canRenderHud(instance)
return instance.player==SF.Superuser||haspermission(instance,nil,"render.hud")
end

local function hudPrepareSafeArgs(instance,...)
if canRenderHud(instance)then
 instance:prepareRender()
return true,{...}
end
 return false
end





SF.hookAdd("PreRender","renderoffscreen",function(instance)
if instance.player==SF.Superuser||haspermission(instance,nil,"render.offscreen")then
 instance:prepareRenderOffscreen()
return true,{}
end
 return false
end,cleanupRender)








SF.hookAdd("RenderScene","renderscene",function(instance,origin,angles,fov)
if instance.player==SF.Superuser||haspermission(instance,nil,"render.renderscene")then
 instance:prepareRender()
instance.data.render.isScenic=true
 return true,{instance.Types.Vector.Wrap(origin),instance.Types.Angle.Wrap(angles),fov}
end
 return false
end,
function(instance)
instance:cleanupRender()
instance.data.render.isScenic=false
end)





SF.hookAdd("PreDrawOpaqueRenderables","hologrammatrix",function(instance,drawdepth,drawskybox)
return drawskybox,{}
end)





SF.hookAdd("HUDPaint","drawhud",hudPrepareSafeArgs,cleanupRender)







SF.hookAdd("HUDShouldDraw",nil,function(instance,...)
if canRenderHud(instance)then
 return true,{...}
end
 return false
end,function(instance,args)
if args[1]&&args[2]==false then return false end
end)









SF.hookAdd("PreDrawOpaqueRenderables",nil,hudPrepareSafeArgs,cleanupRenderAllowTrueReturn)








SF.hookAdd("PostDrawOpaqueRenderables",nil,hudPrepareSafeArgs,cleanupRender)









SF.hookAdd("PreDrawTranslucentRenderables",nil,hudPrepareSafeArgs,cleanupRenderAllowTrueReturn)








SF.hookAdd("PostDrawTranslucentRenderables",nil,hudPrepareSafeArgs,cleanupRender)





SF.hookAdd("PreDrawHUD",nil,hudPrepareSafeArgs,cleanupRender)





SF.hookAdd("PostDrawHUD",nil,function(instance)
if canRenderHud(instance)&&!IsValid(SF.permPanel)then
 instance:prepareRender()
return true,{}
end
end,cleanupRender)









SF.hookAdd("PrePlayerDraw","predrawplayer",function(instance,ply,flags)
if canRenderHud(instance)then
 instance:prepareRender()
return true,{instance.Types.Player.Wrap(ply),flags}
end
 return false
end,cleanupRenderAllowTrueReturn)








SF.hookAdd("PrePlayerDraw","shoulddrawplayer",function(instance,ply,flags)
if canRenderHud(instance)then
 return true,{instance.Types.Player.Wrap(ply),flags}
end
 return false
end,function(instance,args)
if args[1]&&args[2]==false then return true end
end)







SF.hookAdd("PostPlayerDraw","postdrawplayer",function(instance,ply,flags)
if canRenderHud(instance)then
 instance:prepareRender()
return true,{instance.Types.Player.Wrap(ply),flags}
end
 return false
end,cleanupRender)





SF.hookAdd("PreDrawViewModels",nil,hudPrepareSafeArgs,cleanupRender)





SF.hookAdd("SetupWorldFog",nil,function(instance)
if canRenderHud(instance)then
 render.FogMode(MATERIAL_FOG_LINEAR)
instance:prepareRender()
return true,{}
end
 return false
end,function(instance)
instance:cleanupRender()
return true
end)






SF.hookAdd("SetupSkyboxFog",nil,function(instance,scale)
if canRenderHud(instance)then
 render.FogMode(MATERIAL_FOG_LINEAR)
instance:prepareRender()
return true,{scale}
end
 return false
end,function(instance)
instance:cleanupRender()
return true
end)






SF.hookAdd("PreDrawSkyBox",nil,hudPrepareSafeArgs,cleanupRenderAllowTrueReturn)





SF.hookAdd("PostDraw2DSkyBox",nil,hudPrepareSafeArgs,cleanupRender)





SF.hookAdd("PostDrawSkyBox",nil,hudPrepareSafeArgs,cleanupRender)

local function calcviewSanitize(instance,tbl)
local ret={
fov=rawget(tbl,"fov"),
znear=rawget(tbl,"znear"),
zfar=rawget(tbl,"zfar"),
drawviewer=rawget(tbl,"drawviewer"),
ortho=rawget(tbl,"ortho"),
}
local origin,angles=rawget(tbl,"origin"),rawget(tbl,"angles")
if origin~=nil then ret.origin=instance.Types.Vector.Unwrap(origin)checkvector(ret.origin)end
 if angles~=nil then ret.angles=instance.Types.Angle.Unwrap(angles)checkvector(ret.angles)end
 return ret
end











SF.hookAdd("CalcView",nil,function(instance,ply,pos,ang,fov,znear,zfar)
return instance.player==SF.Superuser||haspermission(instance,nil,"render.calcview"),
{instance.Types.Vector.Wrap(pos),instance.Types.Angle.Wrap(ang),fov,znear,zfar}
end,function(instance,tbl)
if tbl[1]&&istable(tbl[2])then
 local ok,err=pcall(calcviewSanitize,instance,tbl[2])
if ok then
 return err
 else
 instance:Error(SF.MakeError("CalcView hook invalid origin or angles! "..tostring(err)))
return nil
 end
 end
end)













SF.hookAdd("CalcViewModelView",nil,function(instance,wep,vm,oldPos,oldAng,pos,ang)
return instance.player==SF.Superuser||haspermission(instance,nil,"render.calcviewmodelview"),
{instance.Types.Weapon.Wrap(wep),instance.Types.Entity.Wrap(vm),instance.Types.Vector.Wrap(oldPos),instance.Types.Angle.Wrap(oldAng),instance.Types.Vector.Wrap(pos),instance.Types.Angle.Wrap(ang)}
end,function(instance,tbl)
local pos,ang=tbl[2],tbl[3]
if tbl[1]&&pos~=nil&&ang~=nil then
 local ok,err=pcall(function()
pos=instance.Types.Vector.Unwrap(pos)
checkvector(pos)
ang=instance.Types.Angle.Unwrap(ang)
checkvector(ang)
end)
if ok then
 return pos,ang
 else
 instance:Error(SF.MakeError("CalcViewModelView hook returned invalid type! "..tostring(err)))
end
 end
end)

hook.Add("ShouldDrawLocalPlayer","SF_DrawLocalPlayerInRenderView",function()
if renderingView&&drawViewerInView then
 cam.Start3D()
cam.End3D()
return true
 end
end)


hook.Add("PreDrawHalos","SF_DisableRenderViewClipping",function()
if renderingView then
 render.EnableClipping(false)
end
end)







SF.RegisterLibrary("render")






SF.RegisterType("Markup",true,false)


return function(instance)
local checkpermission=instance.player~=SF.Superuser&&SF.Permissions.check||function()end

local renderdata={}
renderdata.renderedViews=0
renderdata.rendertargets={}
renderdata.validrendertargets={}
renderdata.usedPixelVis={}
renderdata.scrW=ScrW()
renderdata.scrH=ScrH()
instance.data.render=renderdata

local render_library=instance.Libraries.render
local ent_meta,ewrap,eunwrap=instance.Types.Entity,instance.Types.Entity.Wrap,instance.Types.Entity.Unwrap
local ang_meta,awrap,aunwrap=instance.Types.Angle,instance.Types.Angle.Wrap,instance.Types.Angle.Unwrap
local vec_meta,vwrap,vunwrap=instance.Types.Vector,instance.Types.Vector.Wrap,instance.Types.Vector.Unwrap
local col_meta,cwrap,cunwrap=instance.Types.Color,instance.Types.Color.Wrap,instance.Types.Color.Unwrap
local matrix_meta,mwrap,munwrap=instance.Types.VMatrix,instance.Types.VMatrix.Wrap,instance.Types.VMatrix.Unwrap
local markup_methods,markwrap,markunwrap=instance.Types.Markup.Methods,instance.Types.Markup.Wrap,instance.Types.Markup.Unwrap
local mtlunwrap=instance.Types.LockedMaterial.Unwrap


local vunwrap1,vunwrap2,vunwrap3,vunwrap4
local aunwrap1
local cunwrap1
instance:AddHook("initialize",function()
vunwrap1,vunwrap2,vunwrap3,vunwrap4=vec_meta.QuickUnwrap1,vec_meta.QuickUnwrap2,vec_meta.QuickUnwrap3,vec_meta.QuickUnwrap4
 aunwrap1=ang_meta.QuickUnwrap1
 cunwrap1=col_meta.QuickUnwrap1
end)

instance:AddHook("deinitialize",function()
for k,v in pairs(renderdata.rendertargets)do
 rt_bank:free(instance.player,v)
renderdata.rendertargets[k]=nil
 renderdata.validrendertargets[v:GetName()]=nil
 end
 for k,v in ipairs(renderdata.usedPixelVis)do
 pixhandle_bank:free(instance.player,v)
renderdata.usedPixelVis[k]=nil
 end
end)


function instance:prepareRender()
Col_SetUnpacked(currentcolor,255,255,255,255)
render.SetColorMaterial()
draw.NoTexture()
surface.SetDrawColor(255,255,255,255)
surface.DisableClipping(true)
renderdata.isRendering=true
 if!renderingView then
 renderdata.needRT=false
 renderdata.scrW=ScrW()
renderdata.scrH=ScrH()
end
end

function instance:prepareRenderOffscreen()
self:prepareRender()
renderdata.needRT=true
 render.PushRenderTarget(dummyrt,0,0,1024,1024)
cam.Start2D()
view_matrix_stack[#view_matrix_stack+1]="End2D"
render.SetStencilEnable(false)
renderdata.usingRT=true
end

function instance:cleanupRender()
render.SetStencilEnable(false)
render.OverrideBlend(true,0,0,0)
render.OverrideBlend(false)
render.OverrideDepthEnable(false,false)
render.SetScissorRect(0,0,0,0,false)
render.CullMode(MATERIAL_CULLMODE_CCW)
render.SetLightingMode(0)
render.ResetModelLighting(1,1,1)
render.DepthRange(0,1)
render.SetColorModulation(1,1,1)
render.SetBlend(1)
render.SuppressEngineLighting(false)
render.SetWriteDepthToDestAlpha(true)
render.SetViewPort(0,0,renderdata.scrW,renderdata.scrH)
pp.colour:SetTexture("$fbtexture",tex_screenEffect)
pp.downsample:SetTexture("$fbtexture",tex_screenEffect)
for i=#matrix_stack,1,-1 do
 cam.PopModelMatrix()
matrix_stack[i]=nil
 end
 if renderdata.usingRT then
 if renderingView then
 render.SetRenderTarget(renderingViewRt)
else
 render.PopRenderTarget()
end
 renderdata.usingRT=false
 end
 for i=#view_matrix_stack,1,-1 do
 cam[view_matrix_stack[i]]()
view_matrix_stack[i]=nil
 end
 if renderdata.changedFilterMag then
 renderdata.changedFilterMag=false
 render.PopFilterMag()
end
 if renderdata.changedFilterMin then
 renderdata.changedFilterMin=false
 render.PopFilterMin()
end
 renderdata.isRendering=false
 renderdata.needRT=false

 for i=1,pushedClippingPlanes do
 render.PopCustomClipPlane()
end
 pushedClippingPlanes=0

 if renderdata.prevClippingState~=nil then
 render.EnableClipping(renderdata.prevClippingState)
renderdata.prevClippingState=nil
 end
end




function render_library.getEyePos()
return vwrap(EyePos())
end

render_library.getOrigin=render_library.getEyePos



function render_library.getAngles()
return awrap(EyeAngles())
end



function render_library.getEyeVector()
return vwrap(EyeVector())
end

render_library.getEye=render_library.getEyeVector



function render_library.setStencilEnable(enable)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 if renderdata.noStencil&&!renderdata.usingRT then SF.Throw("Stencil operations must be used inside RenderTarget or HUD")end
 render.SetStencilEnable(enable)
end


function render_library.clearStencil()
if renderdata.noStencil&&!renderdata.usingRT then SF.Throw("Stencil operations must be used inside RenderTarget or HUD")end
 render.ClearStencil()
end



function render_library.suppressEngineLighting(enable)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render.SuppressEngineLighting(enable)
end




function render_library.setWriteDepthToDestAlpha(enable)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render.SetWriteDepthToDestAlpha(enable)
end






function render_library.setModelLighting(lightDirection,r,g,b)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render.SetModelLighting(lightDirection,r,g,b)
end





function render_library.resetModelLighting(r,g,b)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render.ResetModelLighting(r,g,b)
end







function render_library.clearBuffersObeyStencil(r,g,b,a,depth)
if renderdata.noStencil&&!renderdata.usingRT then SF.Throw("Stencil operations must be used inside RenderTarget or HUD")end

 render.ClearBuffersObeyStencil(r,g,b,a,depth)
end







function render_library.clearStencilBufferRectangle(originX,originY,endX,endY,stencilValue)
if renderdata.noStencil&&!renderdata.usingRT then SF.Throw("Stencil operations must be used inside RenderTarget or HUD")end

 render.ClearStencilBufferRectangle(originX,originY,endX,endY,stencilValue)
end



function render_library.setStencilCompareFunction(compareFunction)
if renderdata.noStencil&&!renderdata.usingRT then SF.Throw("Stencil operations must be used inside RenderTarget or HUD")end

 render.SetStencilCompareFunction(compareFunction)
end



function render_library.setStencilFailOperation(operation)
if renderdata.noStencil&&!renderdata.usingRT then SF.Throw("Stencil operations must be used inside RenderTarget or HUD")end

 render.SetStencilFailOperation(operation)
end



function render_library.setStencilPassOperation(operation)
if renderdata.noStencil&&!renderdata.usingRT then SF.Throw("Stencil operations must be used inside RenderTarget or HUD")end

 render.SetStencilPassOperation(operation)
end



function render_library.setStencilZFailOperation(operation)
if renderdata.noStencil&&!renderdata.usingRT then SF.Throw("Stencil operations must be used inside RenderTarget or HUD")end

 render.SetStencilZFailOperation(operation)
end



function render_library.setStencilReferenceValue(referenceValue)
if renderdata.noStencil&&!renderdata.usingRT then SF.Throw("Stencil operations must be used inside RenderTarget or HUD")end

 render.SetStencilReferenceValue(referenceValue)
end



function render_library.setStencilTestMask(mask)
if renderdata.noStencil&&!renderdata.usingRT then SF.Throw("Stencil operations must be used inside RenderTarget or HUD")end

 render.SetStencilTestMask(mask)
end



function render_library.setStencilWriteMask(mask)
if renderdata.noStencil&&!renderdata.usingRT then SF.Throw("Stencil operations must be used inside RenderTarget or HUD")end

 render.SetStencilWriteMask(mask)
end


function render_library.resetStencil()
if renderdata.noStencil&&!renderdata.usingRT then SF.Throw("Stencil operations must be used inside RenderTarget or HUD")end

 render.SetStencilWriteMask(0xFF)
render.SetStencilTestMask(0xFF)
render.SetStencilReferenceValue(0)
render.SetStencilCompareFunction(STENCIL_ALWAYS)
render.SetStencilPassOperation(STENCIL_KEEP)
render.SetStencilFailOperation(STENCIL_KEEP)
render.SetStencilZFailOperation(STENCIL_KEEP)
render.ClearStencil()
end






function render_library.pushMatrix(transform,absolute)
if absolute==nil then
 absolute=renderdata.usingRT
 end

 if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 local id=#matrix_stack
 if id+1>MATRIX_STACK_LIMIT then SF.Throw("Pushed too many matrices",2)end
 transform=munwrap(transform)

matrix_stack[id+1]=transform
 cam.PushModelMatrix(transform,!absolute)
end






function render_library.enableScissorRect(startX,startY,endX,endY)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render.SetScissorRect(startX,startY,endX,endY,true)
end


function render_library.disableScissorRect()
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render.SetScissorRect(0,0,0,0,false)
end


function render_library.popMatrix()
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 if#matrix_stack<=0 then SF.Throw("Popped too many matrices",2)end
 matrix_stack[#matrix_stack]=nil
 cam.PopModelMatrix()
end



function render_library.getMatrix()
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 return mwrap(cam.GetModelMatrix())
end

local viewmatrix_checktypes=
{
x=TYPE_NUMBER,y=TYPE_NUMBER,w=TYPE_NUMBER,h=TYPE_NUMBER,type=TYPE_STRING,
fov=TYPE_NUMBER,aspect=TYPE_NUMBER,zfar=TYPE_NUMBER,znear=TYPE_NUMBER,subrect=TYPE_BOOL,
bloomtone=TYPE_BOOL,offcenter=TYPE_TABLE,ortho=TYPE_TABLE
}
local viewmatrix_checktypes_ignore={origin=true,angles=true}



function render_library.pushViewMatrix(tbl)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 if#view_matrix_stack==MATRIX_STACK_LIMIT then SF.Throw("Pushed too many matrices",2)end
 checkluatype(tbl,TYPE_TABLE)

local newtbl={}
if tbl.origin~=nil then newtbl.origin=vunwrap1(tbl.origin)end
 if tbl.angles~=nil then newtbl.angles=aunwrap1(tbl.angles)end

 for k,v in pairs(tbl)do
 local check=viewmatrix_checktypes[k]
if check then
 checkluatype(v,check)
newtbl[k]=v
 elseif!viewmatrix_checktypes_ignore[k]then
 SF.Throw("Invalid key found in view matrix: ".. k,2)
end
 end
 if newtbl.offcenter then
 checkluatype(tbl.offcenter.left,TYPE_NUMBER)
checkluatype(tbl.offcenter.right,TYPE_NUMBER)
checkluatype(tbl.offcenter.bottom,TYPE_NUMBER)
checkluatype(tbl.offcenter.top,TYPE_NUMBER)
end
 if newtbl.ortho then
 checkluatype(tbl.ortho.left,TYPE_NUMBER)
checkluatype(tbl.ortho.right,TYPE_NUMBER)
checkluatype(tbl.ortho.bottom,TYPE_NUMBER)
checkluatype(tbl.ortho.top,TYPE_NUMBER)
end

 local endfunc
 if newtbl.type=="2D"then
 endfunc="End2D"
elseif newtbl.type=="3D"then
 endfunc="End3D"
else
 SF.Throw("Camera type must be \"3D\" or \"2D\"",2)
end

 cam.Start(newtbl)
view_matrix_stack[#view_matrix_stack+1]=endfunc
end


function render_library.popViewMatrix()
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 local i=#view_matrix_stack
 if i==0 then SF.Throw("Popped too many matrices",2)end

 cam[view_matrix_stack[i]]()
view_matrix_stack[i]=nil

 cam.Start3D()
cam.End3D()
end




function render_library.setBackgroundColor(col,screen)
if screen then
 screen=eunwrap(screen)
if screen.link~=instance.entity then
 SF.Throw("Entity has to be linked!",2)
end
 else
 if renderdata.isRendering then
 screen=renderdata.renderEnt
 end
 end

 if!screen then
 SF.Throw("Invalid rendering entity.",2)
end

 local SetBackgroundColor=Ent_GetTable(screen).SetBackgroundColor
 if SetBackgroundColor then
 SetBackgroundColor(screen,col.r,col.g,col.b,col.a)
end
end



function render_library.setLightingMode(mode)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 if mode~=0&&mode~=1&&mode~=2 then SF.Throw("Invalid mode.",2)end
 render.SetLightingMode(mode)
end



function render_library.setColor(clr)
render_library.setRGBA(clr[1],clr[2],clr[3],clr[4])
end



function render_library.getColor()
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 local drawClr=surface.GetDrawColor()
return setmetatable({drawClr.r,drawClr.g,drawClr.b,drawClr.a},col_meta)
end





function render_library.getColorModulation()
if!renderdata.isRendering then SF.Throw("Not in a rendering hook.",2)end
 return render.GetColorModulation()
end





function render_library.setColorModulation(r,g,b)
if!renderdata.isRendering then SF.Throw("Not in a rendering hook.",2)end
 render.SetColorModulation(r,g,b)
end

local surface_SetDrawColor=surface.SetDrawColor
local surface_SetTextColor=surface.SetTextColor






function render_library.setRGBA(r,g,b,a)
if r==nil then r=255 end
 if g==nil then g=255 end
 if b==nil then b=255 end
 if a==nil then a=255 end
 Col_SetUnpacked(currentcolor,r,g,b,a)
surface_SetDrawColor(r,g,b,a)
surface_SetTextColor(r,g,b,a)
end



function render_library.getTint()
local r,g,b=render.GetColorModulation()
local a=render.GetBlend()

return setmetatable({r*255,g*255,b*255,a*255},col_meta)
end






function render_library.getTintRGBA()
local r,g,b=render.GetColorModulation()
local a=render.GetBlend()

return r*255,g*255,b*255,a*255
end



function render_library.setTint(c)
render.SetColorModulation(c[1]/ 255,c[2]/ 255,c[3]/ 255)
render.SetBlend(c[4]/ 255)
end









function render_library.createMaterial(tx,cb,done)
checkluatype(tx,TYPE_STRING)

local m=instance.env.material.create("UnlitGeneric")
local prefix=string.match(tx,"^(%w-):")
if prefix=="http"||prefix=="https"||prefix=="data"then
 m:setTextureURL("$basetexture",tx,cb,done)
else
 m:setTexture("$basetexture",tx)
end
 return m
end



function render_library.destroyTexture(mat)
mat:destroy()
end

local surface_SetMaterial=surface.SetMaterial
local render_SetMaterial=render.SetMaterial
local render_SetColorMaterial=render.SetColorMaterial
local draw_NoTexture=draw.NoTexture



function render_library.setMaterial(mat)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 if mat then
 local m=mtlunwrap(mat)
surface_SetMaterial(m)
render_SetMaterial(m)
else
 render_SetColorMaterial()
draw_NoTexture()
end
end


local function gettexture(mat)
if isstring(mat)then
 local rt=renderdata.rendertargets[mat]
if!rt then SF.Throw("Invalid Rendertarget",3)end
 return rt
 else
 return mtlunwrap(mat):GetTexture("$basetexture")
end
end



function render_library.setMaterialEffectAdd(mat)

checkpermission(instance,nil,"render.effects")
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 local tex=gettexture(mat)

pp.add:SetTexture("$basetexture",tex)
surface_SetMaterial(pp.add)
render_SetMaterial(pp.add)

end



function render_library.setMaterialEffectSub(mat)

checkpermission(instance,nil,"render.effects")
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 local tex=gettexture(mat)

pp.sub:SetTexture("$basetexture",tex)
surface_SetMaterial(pp.sub)
render_SetMaterial(pp.sub)

end







function render_library.setMaterialEffectBloom(mat,levelr,levelg,levelb,colormul)

checkpermission(instance,nil,"render.effects")
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 local tex=gettexture(mat)
levelr=clamp(levelr,-1024,1024)
levelg=clamp(levelg,-1024,1024)
levelb=clamp(levelb,-1024,1024)
colormul=clamp(colormul,-1024,1024)

pp.bloom:SetTexture("$basetexture",tex)
pp.bloom:SetFloat("$levelr",levelr)
pp.bloom:SetFloat("$levelg",levelg)
pp.bloom:SetFloat("$levelb",levelb)
pp.bloom:SetFloat("$colormul",colormul)
surface_SetMaterial(pp.bloom)
render_SetMaterial(pp.bloom)

end





function render_library.setMaterialEffectDownsample(mat,darken,multiply)

checkpermission(instance,nil,"render.effects")
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 local tex=gettexture(mat)
darken=clamp(darken,-1,1)
multiply=clamp(multiply,0,1024)

pp.downsample:SetTexture("$fbtexture",tex)
pp.downsample:SetFloat("$darken",darken)
pp.downsample:SetFloat("$multiply",multiply)
surface_SetMaterial(pp.downsample)
render_SetMaterial(pp.downsample)

end






function render_library.setMaterialEffectTexturize(mat,patern,scalex,scaley)

checkpermission(instance,nil,"render.effects")
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 local fbtex=gettexture(mat)
local paterntex=gettexture(patern)
scalex=max(1,scalex)
scaley=max(1,scaley)

pp.texturize:SetTexture("$fbtexture",fbtex)
pp.texturize:SetTexture("$basetexture",paterntex)
pp.texturize:SetInt("$scalex",scalex)
pp.texturize:SetInt("$scaley",scaley)
surface_SetMaterial(pp.texturize)
render_SetMaterial(pp.texturize)

end

local defaultCM={
addr=0,
addg=0,
addb=0,
brightness=0,
colour=1,
inv=0,
contrast=1,
mulr=0,
mulg=0,
mulb=0
}




function render_library.setMaterialEffectColorModify(mat,cmStructure)

checkpermission(instance,nil,"render.effects")
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 local tex=gettexture(mat)
checkluatype(cmStructure,TYPE_TABLE)

for key,default in pairs(defaultCM)do
 local value=cmStructure[key]
if TypeID(value)==TYPE_NIL then
 if key=="colour"then
 value=cmStructure["color"]||default
 elseif key=="inv"then
 value=cmStructure["invert"]||default
 else
 value=default
 end
 elseif TypeID(value)~=TYPE_NUMBER then SF.Throw("Invalid type for key \"".. key .. "\" (expected number, got ".. SF.GetType(value).. ")",2)end

 value=clamp(value,-1024,1024)
pp.colour:SetFloat("$pp_colour_".. key,value)
end

 pp.colour:SetTexture("$fbtexture",tex)
surface_SetMaterial(pp.colour)
render_SetMaterial(pp.colour)

end

render_library.setMaterialEffectColourModify=render_library.setMaterialEffectColorModify






function render_library.drawBlurEffect(blurx,blury,passes)

checkpermission(instance,nil,"render.effects")
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 if!renderdata.usingRT then SF.Throw("Cannot use this function outside of a rendertarget.",2)end

 blurx=clamp(blurx,0,1024)
blury=clamp(blury,0,1024)
passes=clamp(blurx,0,100)

local rt=render.GetRenderTarget()
local w,h=renderdata.scrW,renderdata.scrH
 local aspectRatio=w/ h

 render.BlurRenderTarget(rt,blurx*aspectRatio,blury,passes)

end




function render_library.renderTargetExists(name)
checkluatype(name,TYPE_STRING)
return renderdata.rendertargets[name]~=nil
end




function render_library.createRenderTarget(name)
checkluatype(name,TYPE_STRING)

if renderdata.rendertargets[name]then SF.Throw("A rendertarget with this name already exists!",2)end

 local rt=rt_bank:use(instance.player)

render.ClearRenderTarget(rt,Color(0,0,0))
renderdata.rendertargets[name]=rt
 renderdata.validrendertargets[rt:GetName()]=true
end



function render_library.destroyRenderTarget(name)
local rt=renderdata.rendertargets[name]
if rt then
 rt_bank:free(instance.player,rt)
renderdata.rendertargets[name]=nil
 renderdata.validrendertargets[rt:GetName()]=nil
 else
 SF.Throw("Cannot destroy an invalid rendertarget.",2)
end
end



function render_library.isInRenderTarget()
return renderdata.usingRT
end




function render_library.selectRenderTarget(name)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 if name then
 checkluatype(name,TYPE_STRING)

local rt=renderdata.rendertargets[name]
if!rt then SF.Throw("Invalid Rendertarget",2)end

 if renderdata.usingRT then
 render.SetRenderTarget(rt)
else
 render.PushRenderTarget(rt,0,0,1024,1024)
cam.Start2D()
view_matrix_stack[#view_matrix_stack+1]="End2D"
render.SetStencilEnable(false)
renderdata.usingRT=true
 end
 else
 if renderdata.usingRT&&!renderdata.needRT then
 if renderingView then
 render.SetRenderTarget(renderingViewRt)
else
 render.PopRenderTarget()
end

 local i=#view_matrix_stack
 if i>0 then
 cam[view_matrix_stack[i]]()
view_matrix_stack[i]=nil
 end
 renderdata.usingRT=false
 if renderdata.noStencil then
 render.SetStencilEnable(true)
render.SetStencilFailOperation(STENCILOPERATION_KEEP)
render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
render.SetStencilWriteMask(1)
render.SetStencilReferenceValue(1)
render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
render.SetStencilTestMask(1)
end
 end
 end
end




function render_library.setRenderTargetTexture(name)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 if name==nil then
 render_SetColorMaterial()
draw_NoTexture()
else
 checkluatype(name,TYPE_STRING)

local rt=renderdata.rendertargets[name]
if rt then
 RT_Material:SetTexture("$basetexture",rt)
surface_SetMaterial(RT_Material)
render_SetMaterial(RT_Material)
else
 render_SetColorMaterial()
draw_NoTexture()
end
 end
end



function render_library.setTextureFromScreen(ent)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end

 ent=eunwrap(ent)
if ent.GPU&&ent.GPU.RT then
 RT_Material:SetTexture("$basetexture",ent.GPU.RT)
surface_SetMaterial(RT_Material)
render_SetMaterial(RT_Material)
else
 render_SetColorMaterial()
draw_NoTexture()
end

end



function render_library.setFilterMag(val)
checkluatype(val,TYPE_NUMBER)
if renderdata.changedFilterMag then
 render.PopFilterMag()
end
 renderdata.changedFilterMag=true
 render.PushFilterMag(val)
end



function render_library.setFilterMin(val)
checkluatype(val,TYPE_NUMBER)
if renderdata.changedFilterMin then
 render.PopFilterMin()
end
 renderdata.changedFilterMin=true
 render.PushFilterMin(val)
end



function render_library.setCullMode(mode)
if!renderdata.isRendering then SF.Throw("Not in a rendering hook.",2)end

 render.CullMode(mode==1&&1||0)
end





function render_library.clear(clr,clearDepth,clearStencil)
if!renderdata.isRendering then SF.Throw("Not in a rendering hook.",2)end
 if renderdata.usingRT then
 if clr==nil then
 render.Clear(0,0,0,255,clearDepth,clearStencil)
else
 render.Clear(clr.r,clr.g,clr.b,clr.a,clearDepth,clearStencil)
end
 end
end








function render_library.clearRGBA(r,g,b,a,clearDepth,clearStencil)
if!renderdata.isRendering then SF.Throw("Not in a rendering hook.",2)end
 if renderdata.usingRT then
 render.Clear(r,g,b,a,clearDepth,clearStencil)
end
end








function render_library.drawRoundedBox(r,x,y,w,h)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 draw.RoundedBox(r,x,y,w,h,currentcolor)
end











function render_library.drawRoundedBoxEx(r,x,y,w,h,tl,tr,bl,br)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 draw.RoundedBoxEx(r,x,y,w,h,currentcolor,tl,tr,bl,br)
end

local quad_pos,quad_normal=Vector(0,0,0),Vector(0,0,-1)
local quad_v1,quad_v2,quad_v3,quad_v4=Vector(0,0,0),Vector(0,0,0),Vector(0,0,0),Vector(0,0,0)

local render_DrawQuad=render.DrawQuad
local render_DrawQuadEasy=render.DrawQuadEasy

local function makeQuad(x,y,w,h)
local right,bot=x+w,y+h
 Vec_SetUnpacked(quad_v1,x,y,0)
Vec_SetUnpacked(quad_v2,right,y,0)
Vec_SetUnpacked(quad_v3,right,bot,0)
Vec_SetUnpacked(quad_v4,x,bot,0)
end







function render_library.drawRectFast(x,y,w,h)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 surface.DrawRect(x,y,w,h)
end






function render_library.drawRect(x,y,w,h)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render_SetColorMaterial()
makeQuad(x,y,w,h)
render_DrawQuad(quad_v1,quad_v2,quad_v3,quad_v4,currentcolor)
end








function render_library.drawRectRotatedFast(x,y,w,h,rot)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 draw_NoTexture()
surface.DrawTexturedRectRotated(x,y,w,h,rot)
end







function render_library.drawRectRotated(x,y,w,h,rot)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render_SetColorMaterial()
Vec_SetUnpacked(quad_pos,x,y,0)
render_DrawQuadEasy(quad_pos,quad_normal,w,h,currentcolor,-90 - rot)
end








function render_library.drawRectOutline(x,y,w,h,thickness)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 surface.DrawOutlinedRect(x,y,w,h,thickness)
end





function render_library.drawCircle(x,y,radius)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 local r,g,b,a=Col_Unpack(currentcolor)
surface.DrawCircle(x,y,radius,r,g,b,a)
end





function render_library.drawFilledCircle(x,y,radius)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end

 local r,g,b,a=Col_Unpack(currentcolor)
Vec_SetUnpacked(circleMeshVector,r/ 255,g/ 255,b/ 255)

circleMeshMaterial:SetVector("$color",circleMeshVector)
circleMeshMaterial:SetFloat("$alpha",a/ 255)

surface_SetMaterial(circleMeshMaterial)
render_SetMaterial(circleMeshMaterial)

if x~=0||y~=0||radius~=1 then
 circleMeshMatrix:Identity()

Vec_SetUnpacked(circleMeshVector,x,y,0)
circleMeshMatrix:SetTranslation(circleMeshVector)

Vec_SetUnpacked(circleMeshVector,radius,radius,radius)
circleMeshMatrix:SetScale(circleMeshVector)

cam.PushModelMatrix(circleMeshMatrix,true)
circleMesh:Draw()
cam.PopModelMatrix()
else
 circleMesh:Draw()
end
end

local drawTriangle
do
 local mesh_Position,mesh_Color,mesh_AdvanceVertex=
mesh.Position,mesh.Color,mesh.AdvanceVertex

 local v1_vec,v2_vec,v3_vec=Vector(0,0,0),Vector(0,0,0),Vector(0,0,0)

drawTriangle=function(x1,y1,x2,y2,x3,y3)
Vec_SetUnpacked(v1_vec,x1,y1,0)
Vec_SetUnpacked(v2_vec,x2,y2,0)
Vec_SetUnpacked(v3_vec,x3,y3,0)
local r,g,b,a=Col_Unpack(currentcolor)
mesh_Position(v1_vec) mesh_Color(r,g,b,a) mesh_AdvanceVertex()
 mesh_Position(v2_vec) mesh_Color(r,g,b,a) mesh_AdvanceVertex()
 mesh_Position(v3_vec) mesh_Color(r,g,b,a) mesh_AdvanceVertex()
 end
end

local mesh_Begin,mesh_End=mesh.Begin,mesh.End








render_library.drawTriangle=function(x1,y1,x2,y2,x3,y3)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render_SetColorMaterial()
mesh_Begin(MATERIAL_TRIANGLES,1)
local success,err=pcall(drawTriangle,x1,y1,x2,y2,x3,y3)
mesh_End()
if!success then
 error(err,2)
end
end







function render_library.drawTexturedRectFast(x,y,w,h)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 surface.DrawTexturedRect(x,y,w,h)
end






function render_library.drawTexturedRect(x,y,w,h)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 makeQuad(x,y,w,h)
render_DrawQuad(quad_v1,quad_v2,quad_v3,quad_v4,currentcolor)
end












function render_library.drawTexturedRectUVFast(x,y,w,h,startU,startV,endU,endV,UVHack)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end

 if UVHack then
 startU=(startU*32 - 0.5)/ 31
 startV=(startV*32 - 0.5)/ 31
 endU=(endU*32 - 0.5)/ 31
 endV=(endV*32 - 0.5)/ 31
 end

 surface.DrawTexturedRectUV(x,y,w,h,startU,startV,endU,endV)
end

local drawTexturedRectUV
do
 local mesh_Position,mesh_Color,mesh_TexCoord,mesh_AdvanceVertex=
mesh.Position,mesh.Color,mesh.TexCoord,mesh.AdvanceVertex

 drawTexturedRectUV=function(startU,startV,endU,endV)
local r,g,b,a=Col_Unpack(currentcolor)
mesh_Position(quad_v1) mesh_Color(r,g,b,a) mesh_TexCoord(0,startU,startV) mesh_AdvanceVertex()
 mesh_Position(quad_v2) mesh_Color(r,g,b,a) mesh_TexCoord(0,endU,startV) mesh_AdvanceVertex()
 mesh_Position(quad_v3) mesh_Color(r,g,b,a) mesh_TexCoord(0,endU,endV) mesh_AdvanceVertex()
 mesh_Position(quad_v4) mesh_Color(r,g,b,a) mesh_TexCoord(0,startU,endV) mesh_AdvanceVertex()
 end
end










function render_library.drawTexturedRectUV(x,y,w,h,startU,startV,endU,endV)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 checkluatype(x,TYPE_NUMBER)
checkluatype(y,TYPE_NUMBER)
checkluatype(w,TYPE_NUMBER)
checkluatype(h,TYPE_NUMBER)
checkluatype(startU,TYPE_NUMBER)
checkluatype(startV,TYPE_NUMBER)
checkluatype(endU,TYPE_NUMBER)
checkluatype(endV,TYPE_NUMBER)

makeQuad(x,y,w,h)
mesh_Begin(MATERIAL_QUADS,1)
local success,err=pcall(drawTexturedRectUV,startU,startV,endU,endV)
mesh_End()
if!success then
 error(err,2)
end
end








function render_library.drawTexturedRectRotatedFast(x,y,w,h,rot)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end

 surface.DrawTexturedRectRotated(x,y,w,h,rot)
end







function render_library.drawTexturedRectRotated(x,y,w,h,rot)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 Vec_SetUnpacked(quad_pos,x,y,0)
render_DrawQuadEasy(quad_pos,quad_normal,w,h,currentcolor,-90 - rot)
end

local drawTexturedTriangleUV
do
 local mesh_Position,mesh_Color,mesh_TexCoord,mesh_AdvanceVertex=
mesh.Position,mesh.Color,mesh.TexCoord,mesh.AdvanceVertex

 local v1_vec,v2_vec,v3_vec=Vector(0,0,0),Vector(0,0,0),Vector(0,0,0)

drawTexturedTriangleUV=function(vert1,vert2,vert3)
Vec_SetUnpacked(v1_vec,vert1.x,vert1.y,0)
Vec_SetUnpacked(v2_vec,vert2.x,vert2.y,0)
Vec_SetUnpacked(v3_vec,vert3.x,vert3.y,0)
local r,g,b,a=Col_Unpack(currentcolor)
mesh_Position(v1_vec) mesh_Color(r,g,b,a) mesh_TexCoord(0,vert1.u||0,vert1.v||0) mesh_AdvanceVertex()
 mesh_Position(v2_vec) mesh_Color(r,g,b,a) mesh_TexCoord(0,vert2.u||0,vert2.v||0) mesh_AdvanceVertex()
 mesh_Position(v3_vec) mesh_Color(r,g,b,a) mesh_TexCoord(0,vert3.u||0,vert3.v||0) mesh_AdvanceVertex()
 end
end





render_library.drawTexturedTriangleUV=function(vert1,vert2,vert3)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 mesh_Begin(MATERIAL_TRIANGLES,1)
local success,err=pcall(drawTexturedTriangleUV,vert1,vert2,vert3)
mesh_End()
if!success then
 error(err,2)
end
end







function render_library.drawPixelsRGB(w,h,dataR,dataG,dataB)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 if!renderdata.usingRT then SF.Throw("Cannot use this function outside of a rendertarget.",2)end
 for i=1,w*h do
 render.SetViewPort((i-1)%w,math.floor((i-1)/w),1,1)
render.Clear(dataR[i],dataG[i],dataB[i],255)
end
 render.SetViewPort(0,0,1024,1024)
end








function render_library.drawPixelsRGBA(w,h,dataR,dataG,dataB,dataA)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 if!renderdata.usingRT then SF.Throw("Cannot use this function outside of a rendertarget.",2)end
 for i=1,w*h do
 render.SetViewPort((i-1)%w,math.floor((i-1)/w),1,1)
render.Clear(dataR[i],dataG[i],dataB[i],dataA[i])
end
 render.SetViewPort(0,0,1024,1024)
end












function render_library.drawPixelsSubrectRGB(dstX,dstY,srcX,srcY,srcW,srcH,subrectW,subrectH,dataR,dataG,dataB)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 if!renderdata.usingRT then SF.Throw("Cannot use this function outside of a rendertarget.",2)end
 for i=0,subrectW*subrectH-1 do
 local subX,subY=i%subrectW,math.floor(i/subrectW)
local srcIndex=(srcY+subY)*srcW+srcX+subX+1
 render.SetViewPort(dstX+subX,dstY+subY,1,1)
render.Clear(dataR[srcIndex],dataG[srcIndex],dataB[srcIndex],255)
end
 render.SetViewPort(0,0,1024,1024)
end













function render_library.drawPixelsSubrectRGBA(dstX,dstY,srcX,srcY,srcW,srcH,subrectW,subrectH,dataR,dataG,dataB,dataA)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 if!renderdata.usingRT then SF.Throw("Cannot use this function outside of a rendertarget.",2)end
 for i=0,subrectW*subrectH-1 do
 local subX,subY=i%subrectW,math.floor(i/subrectW)
local srcIndex=(srcY+subY)*srcW+srcX+subX+1
 render.SetViewPort(dstX+subX,dstY+subY,1,1)
render.Clear(dataR[srcIndex],dataG[srcIndex],dataB[srcIndex],dataA[srcIndex])
end
 render.SetViewPort(0,0,1024,1024)
end






function render_library.drawLine(x1,y1,x2,y2)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 surface.DrawLine(x1,y1,x2,y2)
end































function render_library.createFont(font,size,weight,antialias,additive,shadow,outline,blursize,extended,scanlines)
size=tonumber(size)||16
 weight=tonumber(weight)||400
 blursize=tonumber(blursize)||0
 scanlines=tonumber(scanlines)||0
 antialias=tobool(antialias)
additive=tobool(additive)
shadow=tobool(shadow)
outline=tobool(outline)
extended=tobool(extended)

local name=string.format("sf_screen_font_%s_%d_%d_%d_%d%d%d%d%d",
font,size,weight,blursize,
antialias&&1||0,
additive&&1||0,
shadow&&1||0,
outline&&1||0,
extended&&1||0)

if!defined_fonts[name]then
 local fontCount=playerFonts[instance.player]||0
 if fontCount==cv_max_fonts:GetInt()then SF.Throw("You have reached the max created fonts!",2)end
 playerFonts[instance.player]=fontCount+1

 surface.CreateFont(name,{size=size,weight=weight,
antialias=antialias,additive=additive,font=font,
shadow=shadow,outline=outline,blursize=blursize,
scanlines=scanlines,extended=extended})

defined_fonts[name]=true
 end
 return name
end
defaultFont=render_library.createFont("Default",16,400,false,false,false,false,0,0)





function render_library.getTextSize(text)
surface.SetFont(renderdata.font||defaultFont)
return surface.GetTextSize(text)
end


























function render_library.setFont(font)
if!defined_fonts[font]then SF.Throw("Font does not exist.",2)end
 renderdata.font=font

end



function render_library.getDefaultFont()
return defaultFont
end






function render_library.drawText(x,y,text,alignment)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end

 local font=renderdata.font||defaultFont

 draw.DrawText(text,font,x,y,currentcolor,alignment)
end









function render_library.drawSimpleText(x,y,text,xalign,yalign)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end

 local font=renderdata.font||defaultFont

 return draw.SimpleText(text,font,x,y,currentcolor,xalign,yalign)
end











function render_library.drawSimpleTextOutlined(x,y,text,outlinewidth,outlinecolor,xalign,yalign)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end

 local font=renderdata.font||defaultFont

 return draw.SimpleTextOutlined(text,font,x,y,currentcolor,xalign,yalign,outlinewidth,outlinecolor)
end





function render_library.parseMarkup(str,maxsize)
return markwrap(markup.Parse(str,maxsize))
end








function markup_methods:draw(x,y,xAlign,yAlign,alpha,contentAlign)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 markunwrap(self):Draw(x,y,xAlign,yAlign,alpha,contentAlign)
end



function markup_methods:getWidth()
return markunwrap(self):GetWidth()
end



function markup_methods:getHeight()
return markunwrap(self):GetHeight()
end




function markup_methods:getSize()
return markunwrap(self):Size()
end




render_library.drawPoly=surface.DrawPoly



function render_library.enableDepth(enable)
if!renderdata.isRendering then SF.Throw("Not in a rendering hook.",2)end
 render.OverrideDepthEnable(enable,enable)
end









function render_library.overrideBlend(on,srcBlend,destBlend,blendFunc,srcBlendAlpha,destBlendAlpha,blendFuncAlpha)
if!renderdata.isRendering then SF.Throw("Not in a rendering hook.",2)end

 if!srcBlendAlpha then

 render.OverrideBlend(on,srcBlend,destBlend,blendFunc)
else
 render.OverrideBlend(on,srcBlend,destBlend,blendFunc,srcBlendAlpha,destBlendAlpha,blendFuncAlpha)
end
end



function render_library.getBlend()
if!renderdata.isRendering then SF.Throw("Not in a rendering hook.",2)end
 return render.GetBlend()
end



function render_library.setBlend(alpha)
if!renderdata.isRendering then SF.Throw("Not in a rendering hook.",2)end
 render.SetBlend(alpha)
end



function render_library.clearDepth(clearStencil)
if!renderdata.isRendering then SF.Throw("Not in a rendering hook.",2)end

 if renderdata.usingRT||SF.IsHUDActive(instance.entity)then
 render.ClearDepth(clearStencil)
end
end






function render_library.draw3DSprite(pos,width,height,color)
render.DrawSprite(vunwrap1(pos),width,height,color)
end






function render_library.draw3DSphere(pos,radius,longitudeSteps,latitudeSteps)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 longitudeSteps=clamp(longitudeSteps,3,50)
latitudeSteps=clamp(latitudeSteps,3,50)
render.DrawSphere(vunwrap1(pos),radius,longitudeSteps,latitudeSteps,currentcolor,true)
end







function render_library.draw3DWireframeSphere(pos,radius,longitudeSteps,latitudeSteps,writeZ)
if writeZ==nil then writeZ=true end
 if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 longitudeSteps=clamp(longitudeSteps,3,50)
latitudeSteps=clamp(latitudeSteps,3,50)
render.DrawWireframeSphere(vunwrap1(pos),radius,longitudeSteps,latitudeSteps,currentcolor,writeZ)
end





function render_library.draw3DLine(startPos,endPos,writeZ)
if writeZ==nil then writeZ=true end
 if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render.DrawLine(vunwrap1(startPos),vunwrap2(endPos),currentcolor,writeZ)
end






function render_library.draw3DBox(origin,angle,mins,maxs)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render.DrawBox(vunwrap1(origin),aunwrap1(angle),vunwrap2(mins),vunwrap3(maxs),currentcolor,true)
end







function render_library.draw3DWireframeBox(origin,angle,mins,maxs,writeZ)
if writeZ==nil then writeZ=true end
 if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render.DrawWireframeBox(vunwrap1(origin),aunwrap1(angle),vunwrap2(mins),vunwrap3(maxs),currentcolor,writeZ)
end







function render_library.draw3DBeam(startPos,endPos,width,textureStart,textureEnd)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render.DrawBeam(vunwrap1(startPos),vunwrap2(endPos),width,textureStart,textureEnd,currentcolor)
end



function render_library.start3DBeam(segmentCount)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render.StartBeam(segmentCount)
end






function render_library.add3DBeam(startPos,width,textureEnd,color)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render.AddBeam(vunwrap1(startPos),width,textureEnd,cunwrap1(color))
end


function render_library.end3DBeam()
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render.EndBeam()
end






function render_library.draw3DQuad(vert1,vert2,vert3,vert4)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render_DrawQuad(vunwrap1(vert1),vunwrap2(vert2),vunwrap3(vert3),vunwrap4(vert4),currentcolor)
end

local pos_vec,norm_vec=Vector(0,0,0),Vector(0,0,0)






function render_library.draw3DQuadEasy(pos,norm,width,height,rot)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end

 Vec_SetUnpacked(pos_vec,pos[1],pos[2],pos[3])
Vec_SetUnpacked(norm_vec,norm[1],norm[2],norm[3])

render_DrawQuadEasy(pos_vec,norm_vec,width,height,currentcolor,rot)
end

local draw3DQuadUV
do
 local mesh_Position,mesh_Color,mesh_TexCoord,mesh_AdvanceVertex=
mesh.Position,mesh.Color,mesh.TexCoord,mesh.AdvanceVertex

 draw3DQuadUV=function(vert1,vert2,vert3,vert4)
local r,g,b,a=Col_Unpack(currentcolor)
Vec_SetUnpacked(quad_v1,vert1[1],vert1[2],vert1[3])
Vec_SetUnpacked(quad_v2,vert2[1],vert2[2],vert2[3])
Vec_SetUnpacked(quad_v3,vert3[1],vert3[2],vert3[3])
Vec_SetUnpacked(quad_v4,vert4[1],vert4[2],vert4[3])
mesh_Position(quad_v1) mesh_Color(r,g,b,a) mesh_TexCoord(0,vert1[4],vert1[5]) mesh_AdvanceVertex()
 mesh_Position(quad_v2) mesh_Color(r,g,b,a) mesh_TexCoord(0,vert2[4],vert2[5]) mesh_AdvanceVertex()
 mesh_Position(quad_v3) mesh_Color(r,g,b,a) mesh_TexCoord(0,vert3[4],vert3[5]) mesh_AdvanceVertex()
 mesh_Position(quad_v4) mesh_Color(r,g,b,a) mesh_TexCoord(0,vert4[4],vert4[5]) mesh_AdvanceVertex()
 end
end






function render_library.draw3DQuadUV(vert1,vert2,vert3,vert4)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 mesh_Begin(MATERIAL_QUADS,1)
local ok,err=pcall(draw3DQuadUV,vert1,vert2,vert3,vert4)
mesh_End()
if!ok then SF.Throw(err,2)end
end

local draw3DTriangle
do
 local mesh_Position,mesh_Color,mesh_AdvanceVertex=
mesh.Position,mesh.Color,mesh.AdvanceVertex

 local v1_vec,v2_vec,v3_vec=Vector(0,0,0),Vector(0,0,0),Vector(0,0,0)

draw3DTriangle=function(vert1,vert2,vert3)
Vec_SetUnpacked(v1_vec,vert1[1],vert1[2],vert1[3])
Vec_SetUnpacked(v2_vec,vert2[1],vert2[2],vert2[3])
Vec_SetUnpacked(v3_vec,vert3[1],vert3[2],vert3[3])
local r,g,b,a=Col_Unpack(currentcolor)
mesh_Position(v1_vec) mesh_Color(r,g,b,a) mesh_AdvanceVertex()
 mesh_Position(v2_vec) mesh_Color(r,g,b,a) mesh_AdvanceVertex()
 mesh_Position(v3_vec) mesh_Color(r,g,b,a) mesh_AdvanceVertex()
 end
end





render_library.draw3DTriangle=function(vert1,vert2,vert3)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render_SetColorMaterial()
mesh_Begin(MATERIAL_TRIANGLES,1)
local success,err=pcall(draw3DTriangle,vert1,vert2,vert3)
mesh_End()
if!success then
 error(err,2)
end
end

local draw3DTriangleUV
do
 local mesh_Position,mesh_Color,mesh_TexCoord,mesh_AdvanceVertex=
mesh.Position,mesh.Color,mesh.TexCoord,mesh.AdvanceVertex

 local v1_vec,v2_vec,v3_vec=Vector(0,0,0),Vector(0,0,0),Vector(0,0,0)

draw3DTriangleUV=function(vert1,vert2,vert3)
Vec_SetUnpacked(v1_vec,vert1.x,vert1.y,vert1.z)
Vec_SetUnpacked(v2_vec,vert2.x,vert2.y,vert2.z)
Vec_SetUnpacked(v3_vec,vert3.x,vert3.y,vert3.z)
local r,g,b,a=Col_Unpack(currentcolor)
mesh_Position(v1_vec) mesh_Color(r,g,b,a) mesh_TexCoord(0,vert1.u||0,vert1.v||0) mesh_AdvanceVertex()
 mesh_Position(v2_vec) mesh_Color(r,g,b,a) mesh_TexCoord(0,vert2.u||0,vert2.v||0) mesh_AdvanceVertex()
 mesh_Position(v3_vec) mesh_Color(r,g,b,a) mesh_TexCoord(0,vert3.u||0,vert3.v||0) mesh_AdvanceVertex()
 end
end





render_library.draw3DTriangleUV=function(vert1,vert2,vert3)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 mesh_Begin(MATERIAL_TRIANGLES,1)
local success,err=pcall(draw3DTriangleUV,vert1,vert2,vert3)
mesh_End()
if!success then
 error(err,2)
end
end







function render_library.cursorPos(ply,screen)
if ply~=nil then
 ply=eunwrap(ply)
if!ply:IsPlayer()then SF.Throw("Entity isn't a player",2)end
 else
 ply=LocalPlayer()
end

 if screen~=nil then screen=eunwrap(screen)else screen=renderdata.renderEnt end
 if!screen then SF.Throw("Invalid screen",2)end
 local screenTransform=Ent_GetTable(screen).Transform
 if!screenTransform then SF.Throw("Invalid screen",2)end

 local transform,transforminv=screenTransform:get()

local Normal,Pos


 Pos=screen:LocalToWorld(screen.Origin)

Normal=-transform:GetUp():GetNormalized()

local Start=ply:GetShootPos()
local Dir=ply:GetAimVector()

local A=Normal:Dot(Dir)


if A==0||A>0 then return nil end

 local B=Normal:Dot(Pos-Start)/ A
 if B>=0 then
 local w=512/ screen.Aspect
 local HitPos=transforminv*(Start+Dir*B)
local x=HitPos.x/ screen.Scale^2
 local y=HitPos.y/ screen.Scale^2
 if x<0||x>w||y<0||y>512 then return nil end
 return x,y
 end

 return nil
end





function render_library.getScreenInfo(e)
local screen=eunwrap(e)
if!screen.ScreenInfo then SF.Throw("Invalid screen",2)end
 return instance.Sanitize(screen.ScreenInfo)
end




function render_library.getViewSetup(curview)
return SF.StructWrapper(instance,render.GetViewSetup(curview),"ViewSetup")
end



function render_library.getScreenEntity()
return ewrap(renderdata.renderEnt)
end


function render_library.capturePixels()
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 if!renderdata.usingRT then SF.Throw("Not in rendertarget context.",2)end
 render.CapturePixels()
end




function render_library.captureImage(captureData)

checkpermission(instance,nil,"render.captureImage")

if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 if!renderdata.usingRT then SF.Throw("Not in rendertarget context.",2)end

 return render.Capture(captureData)
end






function render_library.setViewPort(x,y,w,h)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end

 render.SetViewPort(x,y,w,h)
end





function render_library.readPixel(x,y)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 return setmetatable({render.ReadPixel(x,y)},col_meta)
end








function render_library.readPixelRGBA(x,y)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 return render.ReadPixel(x,y)
end





function render_library.getResolution()
local screen=renderdata.renderEnt
 if screen then
 local GetResolution=Ent_GetTable(screen).GetResolution
 if GetResolution then return GetResolution(screen)end
 end
 return ScrW(),ScrH()
end





function render_library.getGameResolution()
return renderdata.scrW,renderdata.scrH
end

local startpos_vec,endpos_vec=Vector(0,0,0),Vector(0,0,0)





function render_library.traceSurfaceColor(startpos,endpos)
Vec_SetUnpacked(startpos_vec,startpos[1],startpos[2],startpos[3])
Vec_SetUnpacked(endpos_vec,endpos[1],endpos[2],endpos[3])
local r,g,b=Vec_Unpack(render.GetSurfaceColor(startpos_vec,endpos_vec))
return setmetatable({r*255,g*255,b*255,255},col_meta)
end



function render_library.isHUDActive()
return SF.IsHUDActive(instance.entity)
end

local RenderViewMembers={
origin=function(v)return vunwrap1(v)end,
angles=function(v)return aunwrap1(v)end,
aspect=function(v)checkluatype(v,TYPE_NUMBER)return v end,
aspectratio=function(v)checkluatype(v,TYPE_NUMBER)return v end,
x=function(v)checkluatype(v,TYPE_NUMBER)return v end,
y=function(v)checkluatype(v,TYPE_NUMBER)return v end,
w=function(v)checkluatype(v,TYPE_NUMBER)return clamp(v,1,1024)end,
h=function(v)checkluatype(v,TYPE_NUMBER)return clamp(v,1,1024)end,
fov=function(v)checkluatype(v,TYPE_NUMBER)return v end,
zfar=function(v)checkluatype(v,TYPE_NUMBER)return v end,
znear=function(v)checkluatype(v,TYPE_NUMBER)return v end,
zfarviewmodel=function(v)checkluatype(v,TYPE_NUMBER)return v end,
znearviewmodel=function(v)checkluatype(v,TYPE_NUMBER)return v end,
drawmonitors=function(v)checkluatype(v,TYPE_BOOL)return v end,
drawviewmodel=function(v)checkluatype(v,TYPE_BOOL)return v end,
drawviewer=function(v)checkluatype(v,TYPE_BOOL)return v end,
dopostprocess=function(v)checkluatype(v,TYPE_BOOL)return v end,
bloomtone=function(v)checkluatype(v,TYPE_BOOL)return v end,
ortho=function(v)
checkluatype(v,TYPE_TABLE)
local left,right,top,bottom=v.left,v.right,v.top,v.bottom
 checkluatype(left,TYPE_NUMBER)
checkluatype(right,TYPE_NUMBER)
checkluatype(top,TYPE_NUMBER)
checkluatype(bottom,TYPE_NUMBER)
return{left=left,right=right,top=top,bottom=bottom}
end,
}
RenderViewMembers.offcenter=RenderViewMembers.ortho

local function RenderViewSanitize(tbl)
local newtbl={}
for k,func in pairs(RenderViewMembers)do
 if tbl[k]~=nil then newtbl[k]=func(tbl[k])end
 end
 if newtbl.aspectratio~=nil&&newtbl.aspect==nil then newtbl.aspect=newtbl.aspectratio end
 newtbl.drawhud=false
 return newtbl
end



function render_library.renderView(tbl)
checkluatype(tbl,TYPE_TABLE)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 if!renderdata.isScenic then SF.Throw("Can't use render.renderView outside of renderscene hook.",2)end

 if renderdata.renderingView then
 SF.Throw("Already rendering a view.",2)
end
 if renderingView then
 return
 end

 checkpermission(instance,nil,"render.renderView")

if renderdata.renderedViews>=cv_max_maxrenderviewsperframe:GetInt()then
 SF.Throw("Max rendered views per frame exceeded!.",2)
end
 renderdata.renderedViews=renderdata.renderedViews+1

 local newtbl=RenderViewSanitize(tbl)

instance:pushCpuCheck()

local prevData={
matrix_stack=matrix_stack,
view_matrix_stack=view_matrix_stack,
changedFilterMag=renderdata.changedFilterMag,
changedFilterMin=renderdata.changedFilterMin,
prevClippingState=renderdata.prevClippingState,
noStencil=renderdata.noStencil,
usingRT=renderdata.usingRT,
pushedClippingPlanes=pushedClippingPlanes
}

hook.Add("ShouldDrawHalos","SF",function()return false end)

matrix_stack={}
view_matrix_stack={}
renderdata.changedFilterMag=false
 renderdata.changedFilterMin=false
 renderdata.prevClippingState=nil
 pushedClippingPlanes=0

 renderingView=true
 renderdata.renderingView=true

 drawViewerInView=newtbl.drawviewer==true

 local oldRt=render.GetRenderTarget()
renderingViewRt=oldRt

 render.PushRenderTarget(oldRt)
cam.Start3D()

local ok,err=pcall(render.RenderView,newtbl)

cam.End3D()
render.PopRenderTarget()

matrix_stack=prevData.matrix_stack
 view_matrix_stack=prevData.view_matrix_stack
 renderdata.changedFilterMag=prevData.changedFilterMag
 renderdata.changedFilterMin=prevData.changedFilterMin
 renderdata.prevClippingState=prevData.prevClippingState
 renderdata.noStencil=prevData.noStencil
 renderdata.usingRT=prevData.usingRT
 pushedClippingPlanes=prevData.pushedClippingPlanes

 hook.Remove("ShouldDrawHalos","SF")

renderingView=false
 renderdata.renderingView=false
 renderdata.isRendering=true

 instance:popCpuCheck()
instance:checkCpu()
if!ok then SF.Throw(tostring(err),2)end
end



function render_library.isInRenderView()
return renderingView
end



function render_library.renderViewsLeft()
return cv_max_maxrenderviewsperframe:GetInt()- renderdata.renderedViews
end




function render_library.enableClipping(state)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end

 local prevState=render.EnableClipping(state)

if renderdata.prevClippingState==nil then
 renderdata.prevClippingState=prevState
 end

 return prevState
end




function render_library.pushCustomClipPlane(normal,distance)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end

 if pushedClippingPlanes>=MAX_CLIPPING_PLANES then
 SF.Throw("Pushed too many clipping planes.",2)
end

 Vec_SetUnpacked(norm_vec,normal[1],normal[2],normal[3])
render.PushCustomClipPlane(norm_vec,distance)

pushedClippingPlanes=pushedClippingPlanes+1
end


function render_library.popCustomClipPlane()
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 if pushedClippingPlanes==0 then SF.Throw("Popped too many clipping planes.",2)end

 render.PopCustomClipPlane()

pushedClippingPlanes=pushedClippingPlanes - 1
end





function render_library.computeLighting(pos,normal)
Vec_SetUnpacked(pos_vec,pos[1],pos[2],pos[3])
Vec_SetUnpacked(norm_vec,normal[1],normal[2],normal[3])
return vwrap(render.ComputeLighting(pos_vec,norm_vec))
end





function render_library.computeDynamicLighting(pos,normal)
Vec_SetUnpacked(pos_vec,pos[1],pos[2],pos[3])
Vec_SetUnpacked(norm_vec,normal[1],normal[2],normal[3])
return vwrap(render.ComputeDynamicLighting(pos_vec,norm_vec))
end




function render_library.getLightColor(pos)
Vec_SetUnpacked(pos_vec,pos[1],pos[2],pos[3])
return vwrap(render.GetLightColor(pos_vec))
end



function render_library.getAmbientLightColor()
return vwrap(render.GetAmbientLightColor())
end



function render_library.setFogMode(mode)
checkpermission(instance,nil,"render.fog")
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end

 render.FogMode(mode)
end



function render_library.setFogColor(color)
checkpermission(instance,nil,"render.fog")
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end

 render.FogColor(color.r,color.g,color.b)
end



function render_library.setFogDensity(density)
checkpermission(instance,nil,"render.fog")
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end

 render.FogMaxDensity(density)
end



function render_library.setFogStart(distance)
checkpermission(instance,nil,"render.fog")
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end

 render.FogStart(distance)
end



function render_library.setFogEnd(distance)
checkpermission(instance,nil,"render.fog")
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end

 render.FogEnd(distance)
end



function render_library.setFogHeight(height)
checkpermission(instance,nil,"render.fog")
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end

 render.SetFogZ(height)
end




render_library.getFogMode=render.GetFogMode






render_library.getFogColor=render.GetFogColor






render_library.getFogDistances=render.GetFogDistances




render_library.getFogDensity=render.GetFogMaxDensity




render_library.supportsHDR=render.SupportsHDR




render_library.getHDREnabled=render.GetHDREnabled



function render_library.setChipOverlay(name)
local rt
 if name~=nil then
 checkluatype(name,TYPE_STRING)
rt=renderdata.rendertargets[name]
if!rt then SF.Throw("Invalid Rendertarget",2)end
 end
 instance.entity:SetCustomOverlay(rt)
end







function render_library.setScreenDimensions(screen,x,y,w,h)
checkluatype(x,TYPE_NUMBER)
checkluatype(y,TYPE_NUMBER)
checkluatype(w,TYPE_NUMBER)
checkluatype(h,TYPE_NUMBER)
local halfw,halfh=w/2,h/2
 if x-halfw<-1024||y-halfh<-1024||w<1||h<1||x+halfw>1024||y+halfh>1024 then SF.Throw("The specified dimensions exceeds the bounds!",2)end
 screen=eunwrap(screen)
local custominfo=SF.CustomScreenInfo
 if screen.ScreenInfo.Name~=custominfo.Name then SF.Throw("Expected a custom screen. Make sure the selected screen is the 'custom screen' model!",2)end

 screen:SetScreenMatrix{
RS=w/1024,
RatioX=h/w,
offset=custominfo.offset+Vector(y,x,0),
rot=custominfo.rot,
}
screen:SetRenderBounds(Vector(-1024,-1024,-10),Vector(1024,1024,10))
end

local vector_zero=Vector(0,0,0)





function render_library.screenShake(amplitude,frequency,duration)
checkpermission(instance,nil,"render.screenshake")
util.ScreenShake(vector_zero,amplitude,frequency,clamp(duration,0,10),0)
end




function render_library.depthRange(min,max)
if!renderdata.isRendering then SF.Throw("Not in rendering hook.",2)end
 render.DepthRange(min,max)
end






function render_library.pixelVisible(position,radius)
position=vunwrap1(position)
checkluatype(radius,TYPE_NUMBER)

local PixVis=pixhandle_bank:use(instance.player)
renderdata.usedPixelVis[#renderdata.usedPixelVis+1]=PixVis
 return util.PixelVisible(position,radius,PixVis)
end




function render_library.updateScreenEffectTexture(textureIndex)
checkpermission(instance,nil,"render.screeneffect")
if textureIndex~=nil then
 checkluatype(textureIndex,TYPE_NUMBER)
if textureIndex<0||textureIndex>3 then
 SF.Throw("Invalid screen effect texture index: "..textureIndex,2)
end
 else
 textureIndex=0
 end
 render.UpdateScreenEffectTexture(textureIndex)
end





function render_library.getScreenEffectTexture(textureIndex)
if textureIndex~=nil then
 checkluatype(textureIndex,TYPE_NUMBER)
if textureIndex<0||textureIndex>3 then
 SF.Throw("Invalid screen effect texture index: "..textureIndex,2)
end
 else
 textureIndex=0
 end
 return render.GetScreenEffectTexture(textureIndex):GetName()
end

end
