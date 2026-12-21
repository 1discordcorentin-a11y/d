-- oink.industries
-- lua source: addons/primitive/lua/primitive/entities/base.lua
local entMeta=FindMetaTable("Entity")
local entIsDormant=entMeta.IsDormant
local entGetTable=entMeta.GetTable

local CLIENT=CLIENT
local SERVER=SERVER

local class={Type="anim",Base="base_anim",Spawnable=false,AdminOnly=true,IsPrimitive=true}


class.ImprovedClippingExternalMesh=true


hook.Add("ImprovedClipping_ClipsChanged","primitive_clipping",function(ent)
if IsValid(ent)&&ent.IsPrimitive then
 ent:PrimitiveReconstruct()
end
end)


function class:PrimitivePostEntityPaste(ply,ent,createdEntities)
self:SetPrimDEBUG(0)
end

function class:PrimitiveSetupDataTables()
end


function class:PrimitivePostNetworkNotify(name,old,new)
end


function class:PrimitiveGetConstruct()
end


function class:PrimitiveOnSetup(initial,args)
end


function class:EditorCallback(editor,name,val)
end


function class:PrimitiveSetup(initial,args)
self:SetPrimMESHENUMS(bit.bor(1,1))
self:SetPrimMESHUV(48)
self:SetPrimMESHPHYS(true)

self:PrimitiveOnSetup(initial,args)
end


function class:SetupDataTables()
self.primitive={keys={},vdt={index={},order=0},init=SysTime()}

self:PrimitiveVar("PrimDEBUG","Int",{global=true,category="debug",title="overlays",panel="bitfield",lbl={"hitbox","vertex","convex"}},self.NotifyDebugDisplay)

self:PrimitiveVar("PrimMESHSMOOTH","Int",{global=true,category="mesh",title="normals",panel="int",min=0,max=90},true)
self:PrimitiveVar("PrimMESHUV","Int",{global=true,category="mesh",title="uv size",panel="int",min=8,max=512},true)
self:PrimitiveVar("PrimMESHENUMS","Int",{global=true,category="mesh",title="options",panel="bitfield",num=3,lbl={"bumpmap","inside","invert"}},true)

self:PrimitiveVar("PrimMESHPHYS","Bool",{global=true,category="model",title="physics",panel="bool"},true)
self:PrimitiveVar("PrimMESHPOS","Vector",{global=true,category="model",title="offset",panel="vector",min=Vector(-500,-500,-500),max=Vector(500,500,500)},true)
self:PrimitiveVar("PrimMESHROT","Angle",{global=true,category="model",title="rotate",panel="angle"},true)

self:PrimitiveSetupDataTables()
end


function class:PrimitiveGetConstructSimple(name)
local keys=self:PrimitiveGetKeys()
local clips=ImprovedClipping&&ImprovedClipping.GetClips(self)
local valid,result=Primitive.construct.get(name,keys,CLIENT,keys.PrimMESHPHYS,clips)




return valid,result
end













































































































local function rescale(self,scalar)
scalar=math.Clamp(math.abs(scalar),0,1)
if scalar==0||scalar==1 then return end

 local convexes=self:GetPhysicsObject():GetMeshConvexes()

for i=1,#convexes do
 local convex=convexes[i]

for j=1,#convex do
 local vertex=convex[j].pos

 vertex.x=vertex.x*scalar
 vertex.y=vertex.y*scalar
 vertex.z=vertex.z*scalar

 convex[j]=vertex
 end
 end

 return convexes
end

function class:PrimitiveRebuildPhysics(result)

local parent=SERVER&&self:GetParent()||nil
 if IsValid(parent)then self:SetParent(nil)end

 local props





 if!istable(result)then result={}end

 local cphysics
 if istable(result.convexes)&&istable(result.convexes[1])then
 cphysics=self:PhysicsInitMultiConvex(result.convexes)

if!cphysics then
 Primitive.funcs.log(self,"invalid convexes")
else


 local physobj=self:GetPhysicsObject()

if IsValid(physobj)then
 physobj:EnableMotion(false)
physobj:Sleep()
end
 end
 end








 if cphysics then
 self.m_bCustomCollisions=true

 self:EnableCustomCollisions(true)
self:SetMoveType(MOVETYPE_VPHYSICS)
self:SetSolid(SOLID_VPHYSICS)
else
 self.m_bCustomCollisions=nil

 local b=bit.bor(FSOLID_CUSTOMRAYTEST,FSOLID_CUSTOMBOXTEST)
if bit.band(self:GetSolidFlags(),b)==b then


 self:EnableCustomCollisions(false)
self:PhysicsDestroy()






end
 end













 if IsValid(parent)then self:SetParent(parent)end
end


local function constructFromTable(self,result)
self.ImprovedClippingAllowSeal=!(istable(result)&&result.multiConvex)

self:PrimitiveRebuildPhysics(result)

do
 self:SetRenderMesh(result)
end
end


function class:PrimitiveReconstruct()
local valid,result=self:PrimitiveGetConstruct()

if!valid||!result then
 Primitive.funcs.log(self,"invalid primitive")
Primitive.funcs.log(self,"aborting reconstruction")

return
 end

 if istable(result)then
 constructFromTable(self,result)

return
 end

 if!result||type(result)~="thread"then
 Primitive.funcs.log(self,"invalid thread")

return
 end

 self:PrimitiveSetThread(result)
end


local updateTime=GetConVar("primitive_update_delay")
local threadTime=GetConVar("primitive_thread_runtime")

local function resume(self,deadline)
while SysTime()<deadline do
 local success,err,result=coroutine.resume(self.primitive.thread)

if!success||(err&&!result)then
 Primitive.funcs.log(self,"invalid thread")
print(success,err,result)

self.primitive.thread=nil
 return true
 end

 if err&&result then
 constructFromTable(self,result)

self.primitive.thread=nil
 return true
 end
 end

 return false
end

local queue,overlay

 do

 local SHOW_GENERATING_OVERLAY=false

 hook.Add("HUDPaint","Primitive_Async_Overlay",function()
if overlay then
 if!IsValid(overlay)then overlay=nil return end

 if SHOW_GENERATING_OVERLAY then
 local pos=overlay:GetPos():ToScreen()
draw.SimpleText("Generating primitive...","DermaDefault",pos.x,pos.y,color_white)
end
 end
 end)

end

hook.Add("Think","Primitive_Async_Generation",function()
if!queue then
 return
 end

 if next(queue)==nil then
 queue=nil
 return
 end

 local deadline=SysTime()+threadTime:GetFloat()

while SysTime()<deadline do
 local ent=next(queue)
if ent==nil then
 queue=nil
 break
 end

 overlay=ent

 if!IsValid(ent)||!istable(ent.primitive)||type(ent.primitive.thread)~="thread"then
 queue[ent]=nil
 overlay=nil
 elseif resume(ent,deadline)then
 queue[ent]=nil
 overlay=nil
 else

 break
 end
 end
end)

function class:PrimitiveSetThread(result)
self.primitive.thread=result

 if!queue then queue={}end
 queue[self]=true
end

function class:Think()
if CLIENT&&entIsDormant(self)then return end

 local entTable=entGetTable(self)
if entTable.primitive.init then
 if entTable.PRIMITIVE_FROM_DUPE then
 return
 end

 if SysTime()- entTable.primitive.init>updateTime:GetFloat()then
 self:PrimitiveReconstruct()
self.primitive.init=nil
 end
 end

 if CLIENT&&entTable.m_bCustomCollisions then





 local physobj=self:GetPhysicsObject()

if IsValid(physobj)then
 physobj:EnableMotion(false)
physobj:Sleep()
end
 end
end


function class:Initialize()






end








do

 local typefilter={}

local inf=math.huge
 local nan=tostring(0/ 0)

local function isinf(n)
if n==inf then return true end
 if n==-inf then return true end
 return false
 end

 local function isnan(n)
if isinf(n)then return true end
 return tostring(n)==nan
 end

 typefilter.Float=function(self,data,new)
if isnan(new)then return true,0 end
 if data.min&&new<data.min then return true,data.min end
 if data.max&&new>data.max then return true,data.max end

 return false,new
 end

 typefilter.Int=function(self,data,new)
local _,val=typefilter.Float(self,data,new)
val=math.floor(val)

return new~=val,val
 end

 typefilter.Vector=function(self,data,new)
if isnan(new.x)then new.x=0 end
 if isnan(new.y)then new.y=0 end
 if isnan(new.z)then new.z=0 end

 if data.min then
 if new.x<data.min.x then new.x=data.min.x end
 if new.y<data.min.y then new.y=data.min.y end
 if new.z<data.min.z then new.z=data.min.z end
 end
 if data.max then
 if new.x>data.max.x then new.x=data.max.x end
 if new.y>data.max.y then new.y=data.max.y end
 if new.z>data.max.z then new.z=data.max.z end
 end

 return false,new
 end

 typefilter.Angle=function(self,data,new)
if isnan(new.p)then new.p=0 end
 if isnan(new.y)then new.y=0 end
 if isnan(new.r)then new.r=0 end

 if data.min then
 if new.p<data.min.p then new.p=data.min.p end
 if new.y<data.min.y then new.y=data.min.y end
 if new.r<data.min.r then new.r=data.min.r end
 end
 if data.max then
 if new.p>data.max.p then new.p=data.max.p end
 if new.y>data.max.y then new.y=data.max.y end
 if new.r>data.max.r then new.r=data.max.r end
 end

 return false,new
 end

 local function screenPrimitiveVar(self,name,new)
local edit=self:GetEditingData()
local data=edit&&edit[name]




if!data then
 return false,new
 end



 local filter=self.primitive.vfilters&&self.primitive.vfilters[name]



if!filter then
 filter=typefilter[data.typename]
end

 if!filter then
 return false,new
 end

 return filter(self,data,new)
end


 local function notifyPrimitiveVar(self,name,old,new)


if old==nil||old==new then return end




 local bad,val=screenPrimitiveVar(self,name,new)




self.primitive.keys[name]=val




 self:PrimitivePostNetworkNotify(name,val)



self.primitive.init=SysTime()
end


 function class:PrimitiveGetKeys()
return self.primitive.keys
 end


 function class:PrimitiveVar(name,typename,edit,onNotify)



self.primitive.vdt.index[typename]=(self.primitive.vdt.index[typename]||-1)+1
 self.primitive.vdt.order=self.primitive.vdt.order+1

 edit.typename=typename
 edit.order=edit.order||self.primitive.vdt.order

 if edit.title then
 edit.title=string.lower(edit.title)
end

 if edit.category then
 edit.category=string.lower(edit.category)
end



 self:NetworkVar(typename,self.primitive.vdt.index[typename],name,{KeyName=name,Edit=edit})

if onNotify==true then


 self:NetworkVarNotify(name,notifyPrimitiveVar)



notifyPrimitiveVar(self,name,self,self["Get".. name](self))

elseif isfunction(onNotify)then
 self:NetworkVarNotify(name,onNotify)

onNotify(self,name,self,self["Get".. name](self))

end
 end

 function class:PostEntityPaste(ply,ent,createdEntities)
self:PrimitivePostEntityPaste(ply,ent,createdEntities)

if self.PRIMITIVE_FROM_DUPE then




 self.PRIMITIVE_FROM_DUPE=nil
 self.primitive.init=SysTime()+1
 end
 end

 function class:OnDuplicated(tbl)
if istable(tbl)&&istable(tbl.BuildDupeInfo)&&isnumber(tbl.BuildDupeInfo.DupeParentID)then




 self.PRIMITIVE_FROM_DUPE=true
 end
 end

 hook.Add("AdvDupe_FinishPasting","Primitive_FinishPasting",function(data)
if!istable(data)||!istable(data[1])||!istable(data[1].CreatedEntities)then return end

 local t=SysTime()+1

 for _,ent in pairs(data[1].CreatedEntities)do
 if ent.IsPrimitive&&istable(ent.primitive)then


 ent.PRIMITIVE_FROM_DUPE=nil
 ent.primitive.init=t
 end
 end
 end)




hook.Add("Primitive_PostRebuildPhysics","Primitive_ProperClipping",function(ent)
if!ent.Clipped||!istable(ent.ClipData)then return end
 if!ProperClipping||!isfunction(ProperClipping.ClipPhysics)then return end


 local norms,dists={},{}
local count=0
 for _,clip in ipairs(ent.ClipData)do
 if clip.physics then
 count=count+1
 norms[count]=clip.norm
 dists[count]=clip.dist
 end
 end

 if count==0 then return end

 ProperClipping.ClipPhysics(ent,norms,dists,true)
end)
end


 do

 function class:OnDrawDebug()
end

 function class:GetRenderMesh()
return self.primitive.renderMesh
 end


 function class:Draw()
self:DrawModel()
end


 function class:OnRemove()
local mesh=isfunction(self.GetRenderMesh)&&self:GetRenderMesh()
if!istable(mesh)then return end

 timer.Simple(0,function()
if self&&self:IsValid()then
 return
 end

 if mesh.Mesh&&mesh.Mesh:IsValid()then
 mesh.Mesh:Destroy()
mesh.Mesh=nil
 end
 end)
end


 local baseMaterial=Material("hunter/myplastic")
local ___error=Material("___error")
local ___physics=CreateMaterial("primitivephyswireframe","Wireframe_DX9",{})
___physics:SetVector("$color",Vector(1,1,1))

local dbg_g=Color(0,255,0)
local dbg_r=Color(255,0,0)
local dbg_b=Color(0,0,255)
local dbg_y=Color(255,255,0,50)
local dbg_text=Color(255,255,255,255)
local dbg_vertex=Color(255,255,0,255)

local cam,surface,render=cam,surface,render
 local WorldToLocal,LocalToWorld=WorldToLocal,LocalToWorld

 local function getphysmesh(self)
local physmesh=self:GetPhysicsObject():IsValid()&&self:GetPhysicsObject():GetMesh()
if!istable(physmesh)||#physmesh<3 then return end

 self.primitive.physmesh=Mesh(___physics)
self.primitive.physmesh:BuildFromTriangles(physmesh)
end


 function class:DrawNormal()
self:DrawModel()
end


 function class:DrawDebug()
if self.debugConvex&&self.primitive.physmesh&&self.primitive.physmesh:IsValid()then
 cam.PushModelMatrix(self:GetWorldTransformMatrix())

render.SetBlend(0.25)
render.SetColorModulation(1,0,1)
render.SetMaterial(___physics)
self.primitive.physmesh:Draw()
render.SetColorModulation(1,1,1)
render.SetBlend(1)

cam.PopModelMatrix()
end

 if self.primitive.renderMesh then
 self:DrawModel()
end

 local pos=self:GetPos()
local ang=self:GetAngles()

if self.debugHitbox then
 render.DrawLine(pos,pos+ang:Forward()*6,dbg_g)
render.DrawLine(pos,pos+ang:Right()*6,dbg_r)
render.DrawLine(pos,pos+ang:Up()*6,dbg_b)

local min,max=self:GetRenderBounds()
render.DrawWireframeBox(pos,ang,min,max,dbg_y)
end

 if self.debugVertex&&self.primitive.result&&self.primitive.result.verts then
 cam.Start2D()

surface.SetFont("DermaDefaultBold")
surface.SetTextColor(dbg_vertex)
surface.SetDrawColor(dbg_vertex)

local vertices=self.primitive.result.verts
 local vertcount=#vertices

 for i=1,vertcount do
 local pos=LocalToWorld(vertices[i],ang,pos,ang):ToScreen()

surface.SetTextPos(pos.x,pos.y)
surface.DrawText(i)
surface.DrawRect(pos.x,pos.y,2,2)
end

 cam.End2D()
end

 self:OnDrawDebug()
end


 function class:DrawError()
render.ModelMaterialOverride(___error)
self:DrawModel()
render.ModelMaterialOverride(nil)
end


 local function renderBounds(self,result)
local mins=result.mins
 local maxs=result.maxs

 if!mins||!maxs then
 mins,maxs=self:GetCollisionBounds()
end

 if!mins||!maxs then return end

 if mins.x>0 then mins.x=0 end
 if mins.y>0 then mins.y=0 end
 if mins.z>0 then mins.z=0 end
 if maxs.x<0 then maxs.x=0 end
 if maxs.y<0 then maxs.y=0 end
 if maxs.z<0 then maxs.z=0 end

 self:SetRenderBounds(mins,maxs)
end


 function class:SetRenderMesh(result)
if self.primitive.renderMesh&&IsValid(self.primitive.renderMesh.Mesh)then
 self.primitive.renderMesh.Mesh:Destroy()
self.primitive.renderMesh=nil
 end

 self.Draw=self.DrawNormal
 self.primitive.result=result

 if istable(result)&&istable(result.tris)&&#result.tris>=3 then
 self.primitive.renderMesh={Mesh=Mesh(),Material=self.baseMaterial||baseMaterial}
self.primitive.renderMesh.Mesh:BuildFromTriangles(result.tris)

if result.error then
 self.Draw=self.DrawError
 else
 self:SetDrawFunction()
end

 renderBounds(self,result)
else
 Primitive.funcs.log(self,"invalid mesh")

self:SetDrawFunction()
end
 end


 function class:NotifyDebugDisplay(_,old,new)
self:SetDrawFunction(new)
end


 local ENUM_HITBOX=1
 local ENUM_VERTEX=2
 local ENUM_CONVEX=4

 function class:SetDrawFunction(bits)
if self.Draw==self.DrawError then return end

 self.Draw=self.DrawNormal

 if CPPI&&LocalPlayer()~=self:CPPIGetOwner()then return end

 if!bits then bits=self:GetPrimDEBUG()||0 end

 self.debugHitbox=bit.band(bits,ENUM_HITBOX)==ENUM_HITBOX
 self.debugVertex=bit.band(bits,ENUM_VERTEX)==ENUM_VERTEX
 self.debugConvex=bit.band(bits,ENUM_CONVEX)==ENUM_CONVEX

 if self.debugHitbox||self.debugVertex||self.debugConvex then
 if self.debugConvex then
 getphysmesh(self)
end

 self.Draw=self.DrawDebug
 else
 if self.primitive.physmesh&&self.primitive.physmesh:IsValid()then
 self.primitive.physmesh:Destroy()
end
 self.primitive.physmesh=nil
 end
 end

end


scripted_ents.Register(class,"primitive_base")
