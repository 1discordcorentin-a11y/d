-- oink.industries
-- lua source: lua/ragdollmover/rgm_gizmos.lua
RGMGIZMOS={}

RGMGIZMOS.AxisTypeEnum={
Pitch=1,
Yaw=2,
Roll=3,
Large=4,
X=1,
Y=2,
Z=3,
XY=1,
XZ=2,
YZ=3
}

local VECTOR_FRONT=RGM_Constants.VECTOR_FRONT
local VECTOR_SIDE=RGM_Constants.VECTOR_LEFT
local COLOR_BRIGHT_YELLOW=RGM_Constants.COLOR_BRIGHT_YELLOW
local COLOR_BRIGHT_YELLOW2=ColorAlpha(COLOR_BRIGHT_YELLOW,6)
local COLOR_RGMBLACK=RGM_Constants.COLOR_BLACK
local OUTLINE_WIDTH=RGM_Constants.OUTLINE_WIDTH

local PARENTED_BONE=0
local PHYSICAL_BONE=1
local NONPHYSICAL_BONE=2

local AxisType=RGMGIZMOS.AxisTypeEnum

local Round=math.Round

local oldDiscMethod
local rgmGizmoMaterial
 do
 timer.Simple(0,function()
rgmGizmoMaterial=Material("!rgmGizmoMaterial")
end)

oldDiscMethod=CreateClientConVar("ragdollmover_disc_old","0",true,false,"Use the old disc rendering method from pre v3.4.5",0,1)
cvars.RemoveChangeCallback("ragdollmover_disc_old","ragdollmover_disc_old_callback")
cvars.AddChangeCallback("ragdollmover_disc_old",function()
local pl=LocalPlayer()
local axis=RAGDOLLMOVER[pl]&&RAGDOLLMOVER[pl].Axis
 axis.Axises[8].linepositions=nil
 axis.Axises[9].linepositions=nil
 axis.Axises[10].linepositions=nil
 axis.Axises[11].linepositions=nil
 axis.Axises[12].linepositions=nil
 end,"ragdollmover_disc_old_callback")

end

local function isnan(num)
return num==num
end

local function getBoneAngle(ent,parent,bone,axis,plTable)
local _,boneang=ent:GetBonePosition(bone)
if axis.EntAdvMerged then
 if parent.AttachedEntity then parent=parent.AttachedEntity end
 if plTable.GizmoParentID~=-1 then
 local physobj=parent:GetPhysicsObjectNum(plTable.GizmoParentID)
_,boneang=LocalToWorld(vector_origin,axis.GizmoAng,physobj:GetPos(),physobj:GetAngles())
else
 _,boneang=LocalToWorld(vector_origin,axis.GizmoAng,parent:GetPos(),parent:GetAngles())
end
 elseif ent:GetClass()=="prop_physics"then
 local manang=ent:GetManipulateBoneAngles(bone)*1
 manang:Normalize()

_,boneang=LocalToWorld(vector_origin,Angle(0,0,-manang[3]),vector_origin,boneang)
_,boneang=LocalToWorld(vector_origin,Angle(-manang[1],0,0),vector_origin,boneang)
_,boneang=LocalToWorld(vector_origin,Angle(0,-manang[2],0),vector_origin,boneang)
else
 if ent:GetBoneParent(bone)~=-1 then
 local _,pang=ent:GetBonePosition(ent:GetBoneParent(bone))

local _,diff=WorldToLocal(vector_origin,boneang,vector_origin,pang)
_,boneang=LocalToWorld(vector_origin,diff,vector_origin,axis.GizmoParent)
else
 boneang=axis.LocalAngles
 end
 end

 return boneang
end




local basepart={}
do

 basepart.IsDisc=false
 basepart.IsBall=false
 basepart.Parent=nil
 basepart.AngOffset=Angle(0,0,0)
basepart.LocalAng=Angle(0,0,0)
basepart.Color=nil
 basepart.Color2=nil
 basepart.linepositions=nil
 basepart.collpositions=nil

 function basepart:GetPos()
return self.Parent:GetPos()
end

 function basepart:GetAngles()
local _,ang=LocalToWorld(vector_origin,self.LocalAng,vector_origin,self.Parent:GetAngles())
return ang
 end

 function basepart:WorldToLocal(vec)
local v=WorldToLocal(vec,angle_zero,self:GetPos(),self:GetAngles())
return v
 end

 function basepart:LocalToWorld(vec)
local v=LocalToWorld(vec,angle_zero,self:GetPos(),self:GetAngles())
return v
 end

 function basepart:WorldToLocalAngles(ang)
local _,a=WorldToLocal(vector_origin,ang,vector_origin,self:GetAngles())
return a
 end

 function basepart:LocalToWorldAngles(ang)
local _,a=LocalToWorld(vector_origin,ang,vector_origin,self:GetAngles())
return a
 end

 function basepart:SetColor(color,num)
if num==2 then
 self.Color2=color
 else
 self.Color=color
 end
 end

 function basepart:GetColor(num)
local color

 if num==2 then
 color=self.Color2
 else
 color=self.Color
 end

 return color
 end

 function basepart:GetGrabPos(eyepos,eyeang,ppos,pnorm)
local pos=eyepos
 local norm=eyeang:Forward()
local planepos=self:GetPos()
local planenorm=self:GetAngles():Forward()
if ppos then planepos=ppos*1 end
 if pnorm then planenorm=pnorm*1 end
 local intersect=rgm.IntersectRayWithPlane(planepos,planenorm,pos,norm)
return intersect
 end


 function basepart:TestCollision(pl)
end

 function basepart:CalculateGizmo(scale)
end









 do


 function basepart:GetLinePositions()
end

 function basepart:PointsToWorld(vectors,scale)
local translated={}
for k,vec in ipairs(vectors)do
 table.insert(translated,self:LocalToWorld(vec*scale))
end
 return translated
 end

 function basepart:DrawLines(yellow,scale,width)
local toscreen={}
local linetable=self:GetLinePositions(width)
local color=self:GetColor()

for i,v in ipairs(linetable)do
 local points=self:PointsToWorld(v,scale)
local col=color
 if yellow then
 col=COLOR_BRIGHT_YELLOW
 end
 table.insert(toscreen,{points,col})
end

 for i,v in ipairs(toscreen)do
 render.DrawQuad(v[1][1],v[1][2],v[1][3],v[1][4],v[2])
end
 end

 end

end





local posarrow=table.Copy(basepart)

do

 function posarrow:GetGrabPos(eyepos,eyeang,ppos)
local pos=eyepos
 local norm=eyeang:Forward()
local planepos=self:GetPos()
if ppos then planepos=ppos*1 end
 local planenorm=self:WorldToLocalAngles(self:GetAngles():Up():Angle())
planenorm=Angle(planenorm.p,self:WorldToLocalAngles((self:GetPos()- eyepos):Angle()).y,planenorm.r)
planenorm=self:LocalToWorldAngles(planenorm):Forward()

local intersect=rgm.IntersectRayWithPlane(planepos,planenorm,pos,norm)
return intersect
 end

 function posarrow:TestCollision(pl)
local plTable=RAGDOLLMOVER[pl]
local plviewent=plTable.always_use_pl_view==1&&pl||(plTable.PlViewEnt~=0&&Entity(plTable.PlViewEnt)||nil)
local eyepos,eyeang=rgm.EyePosAng(pl,plviewent)
local intersect=self:GetGrabPos(eyepos,eyeang)
local localized=self:WorldToLocal(intersect)
local distmin,distmax

 distmin=self.collpositions[1]
distmax=self.collpositions[2]

if localized.x>=distmin.x&&localized.x<=distmax.x
&&localized.y>=distmin.y&&localized.y<=distmax.y
&&localized.z>=distmin.z&&localized.z<=distmax.z then
 return{axis=self,hitpos=intersect}
end
 return false
 end

 function posarrow:CalculateGizmo(scale)
local distmin,distmax

 distmin=Vector(0.1*scale,-0.075*scale,-0.075*scale)
distmax=Vector(1*scale,0.075*scale,0.075*scale)

self.collpositions={distmin,distmax}
end
































































































 do

 function posarrow:GetLinePositions(width)
local RTable

 if self.Parent.pwidth~=width||!self.linepositions then
 RTable={
{Vector(0.1,-0.075*width,0),Vector(0.75,-0.075*width,0),Vector(0.75,0.075*width,0),Vector(0.1,0.075*width,0)},
{Vector(0.75,-0.0625 - 0.0625*width,0),VECTOR_FRONT,VECTOR_FRONT,Vector(0.75,0.0625+0.0625*width,0)}
}

self.linepositions=RTable
 else
 RTable=self.linepositions
 end

 return RTable
 end

 end

end





local posside=table.Copy(basepart)

do

 function posside:TestCollision(pl)
local plTable=RAGDOLLMOVER[pl]
local plviewent=plTable.always_use_pl_view==1&&pl||(plTable.PlViewEnt~=0&&Entity(plTable.PlViewEnt)||nil)
local eyepos,eyeang=rgm.EyePosAng(pl,plviewent)
local intersect=self:GetGrabPos(eyepos,eyeang)
local localized=self:WorldToLocal(intersect)
local distmin1,distmax1,distmin2,distmax2

 distmin1=self.collpositions[1]
distmax1=self.collpositions[2]
distmin2=self.collpositions[3]
distmax2=self.collpositions[4]

if(localized.x>=distmin1.x&&localized.x<=distmax1.x
&&localized.y>=distmin1.y&&localized.y<=distmax1.y
&&localized.z>=distmin1.z&&localized.z<=distmax1.z)
||(localized.x>=distmin2.x&&localized.x<=distmax2.x
&&localized.y>=distmin2.y&&localized.y<=distmax2.y
&&localized.z>=distmin2.z&&localized.z<=distmax2.z)then
 return{axis=self,hitpos=intersect}
end
 return false
 end

 function posside:CalculateGizmo(scale)
local distmin1,distmax1,distmin2,distmax2

 distmin1=Vector(-0.15*scale,scale*0.2,0)
distmax1=Vector(0.15*scale,scale*0.3,scale*0.3)
distmin2=Vector(-0.15*scale,0,scale*0.2)
distmax2=Vector(0.15*scale,scale*0.3,scale*0.3)

self.collpositions={distmin1,distmax1,distmin2,distmax2}
end

























































































 do

 function posside:GetLinePositions(width)
local RTable

 if self.Parent.pwidth~=width||!self.linepositions then
 RTable={
{Vector(0,0.25 - 0.05*width,0),Vector(0,0.25 - 0.05*width,0.25 - 0.05*width),Vector(0,0.25+0.05*width,0.25+0.05*width),Vector(0,0.25+0.05*width,0)},
{Vector(0,0,0.25 - 0.05*width),Vector(0,0.25 - 0.05*width,0.25 - 0.05*width),Vector(0,0.25+0.05*width,0.25+0.05*width),Vector(0,0,0.25+0.05*width)}
}

self.linepositions=RTable
 else
 RTable=self.linepositions
 end

 return RTable
 end

 function posside:DrawLines(yellow,scale,width)
local toscreen={}
local linetable=self:GetLinePositions(width)
local color=self:GetColor()

local color2=self:GetColor(2)

for i,v in ipairs(linetable)do
 local points=self:PointsToWorld(v,scale)
local col=color
 if yellow then
 col=COLOR_BRIGHT_YELLOW
 elseif i==2 then
 col=color2
 end
 table.insert(toscreen,{points,col})
end
 for i,v in ipairs(toscreen)do
 render.DrawQuad(v[1][1],v[1][2],v[1][3],v[1][4],v[2])
end
 end

 end

end





local omnipos=table.Copy(posside)

do

 function omnipos:TestCollision(pl)
local plTable=RAGDOLLMOVER[pl]
local plviewent=plTable.always_use_pl_view==1&&pl||(plTable.PlViewEnt~=0&&Entity(plTable.PlViewEnt)||nil)
local eyepos,eyeang=rgm.EyePosAng(pl,plviewent)
local intersect=self:GetGrabPos(eyepos,eyeang)
local localized=self:WorldToLocal(intersect)
local distmin1,distmax1

 distmin1=self.collpositions[1]
distmax1=self.collpositions[2]

if localized.x>=distmin1.x&&localized.x<=distmax1.x
&&localized.y>=distmin1.y&&localized.y<=distmax1.y
&&localized.z>=distmin1.z&&localized.z<=distmax1.z then
 return{axis=self,hitpos=intersect}
end
 return false
 end

 function omnipos:CalculateGizmo(scale)
local distmin1,distmax1

 distmin1=Vector(-0.075*scale,scale*(-0.08),scale*(-0.08))
distmax1=Vector(0.075*scale,scale*0.08,scale*0.08)

self.collpositions={distmin1,distmax1}
end





























































































 do

 function omnipos:GetLinePositions(width)
local RTable

 if self.Parent.pwidth~=width||!self.linepositions then
 RTable={{Vector(0,-0.08*width,-0.08*width),Vector(0,-0.08*width,0.08*width),Vector(0,0.08*width,0.08*width),Vector(0,0.08*width,-0.08*width)}}

self.linepositions=RTable
 else
 RTable=self.linepositions
 end

 return RTable
 end

 end

end





local disc=table.Copy(basepart)
local discMaterial
local discMaterialPartial
local ballMaterial
 do
 local dxlevel=render.GetDXLevel()
local dx11=dxlevel>=110&&dxlevel<=114
 local dx12=dxlevel>=120
 local discPath="ragdollmover/disc"
local discPartialPath=discPath .. "_partial"
local dxPath=""


if dx11 then
 dxPath="_dx11"
elseif dx12 then
 dxPath="_dx12"
end
 discMaterial=Material(discPath .. dxPath)
discMaterialPartial=Material(discPartialPath .. dxPath)
end

do

 disc.IsDisc=true

 function disc:TestCollision(pl)
local plTable=RAGDOLLMOVER[pl]
local plviewent=plTable.always_use_pl_view==1&&pl||(plTable.PlViewEnt~=0&&Entity(plTable.PlViewEnt)||nil)
local eyepos,eyeang=rgm.EyePosAng(pl,plviewent)
local intersect=self:GetGrabPos(eyepos,eyeang)
local distmin=self.collpositions[1]
local distmax=self.collpositions[2]
local dist=intersect:Distance(self:GetPos())
if dist>=distmin&&dist<=distmax then
 return{axis=self,hitpos=intersect}
end
 return false
 end

 function disc:CalculateGizmo(scale)
self.collpositions={0.9*scale,1.1*scale}
end






















































































































































































































 do
 local ANG=Angle(0,0,11.25)

function disc:GetLinePositions()
if!self.linepositions then
 local unit=1.5
 self.linepositions={
{
Vector(0,unit,unit),
Vector(0,-unit,unit),
Vector(0,-unit,-unit),
Vector(0,unit,-unit),
}
}
end
 return self.linepositions
 end

 function disc:OldGetLinePositions(width)
local RTable={}
local ang=ANG
 local startposmin
 local startposmax

 if self.Parent.rwidth~=width||!self.linepositions then
 startposmin=Vector(0,0,1 - 0.1*width)
startposmax=Vector(0,0,1+0.1*width)

self.linepositions={startposmin,startposmax}
else
 startposmin=self.linepositions[1]
startposmax=self.linepositions[2]
end

 for i=1,32 do
 local pos1=startposmin*1
 local pos2=startposmin*1
 local pos3=startposmax*1
 local pos4=startposmax*1
 pos1:Rotate(ang*(i - 1))
pos2:Rotate(ang*i)
pos3:Rotate(ang*i)
pos4:Rotate(ang*(i - 1))
RTable[i]={pos1,pos2,pos3,pos4}
end
 return RTable
 end

 function disc:OldDrawLines(yellow,scale,width)
local pl=LocalPlayer()
local parent=self.Parent
 local toscreen={}
local linetable=self:OldGetLinePositions(width)
local eyepos=pl:EyePos()

local viewent=pl:GetViewEntity()
if IsValid(viewent)&&viewent~=pl then
 eyepos=viewent:GetPos()
end

 local largedisc=parent.DiscLarge
 if!largedisc then return end

 local borderpos=largedisc:GetPos()
local color=self:GetColor()

local moving=RAGDOLLMOVER[pl].Moving||false

 for i,v in ipairs(linetable)do
 local points=self:PointsToWorld(v,scale)
local col=color
 if yellow then
 col=COLOR_BRIGHT_YELLOW
 end
 if parent.fulldisc||(moving||
(points[1]:DistToSqr(eyepos)<=borderpos:DistToSqr(eyepos)&&points[2]:DistToSqr(eyepos)<=borderpos:DistToSqr(eyepos)&&
points[3]:DistToSqr(eyepos)<=borderpos:DistToSqr(eyepos)&&points[4]:DistToSqr(eyepos)<=borderpos:DistToSqr(eyepos)))then
 table.insert(toscreen,{points,col})
end
 end
 render.SetMaterial(rgmGizmoMaterial)
for i,v in ipairs(toscreen)do
 render.DrawQuad(v[1][1],v[1][2],v[1][3],v[1][4],v[2])
end
 end

 local dummyCreationDelay=5
 local dummyLastTime=CurTime()

local dummy_model
 local function createDummy()
dummy_model=ClientsideModel("models/shadertest/vertexlit.mdl")
dummy_model:SetModelScale(0)
dummy_model:SetPos(MainEyePos())
end
 createDummy()

local function sendVertexMetadata(x,y,z)
local now=CurTime()
render.SuppressEngineLighting(true)

render.SetModelLighting(0,x,y,z)




if!IsValid(dummy_model)&&now - dummyLastTime>dummyCreationDelay then
 createDummy()
dummyLastTime=now
 end
 if IsValid(dummy_model)then
 dummy_model:DrawModel()
end

 render.SuppressEngineLighting(false)
end

 function disc:DrawLines(yellow,scale,width)

if oldDiscMethod:GetBool()then
 return self:OldDrawLines(yellow,scale,width)
end

 local pl=LocalPlayer()
local parent=self.Parent
 local toscreen={}
local linetable=self:GetLinePositions()
local eyepos=rgm.EyePosAng(pl,pl:GetViewEntity())

local largedisc=parent.DiscLarge
 if!largedisc then return end

 local borderpos=largedisc:GetPos()
local color=self:GetColor()
if yellow then
 color=COLOR_BRIGHT_YELLOW
 end

 local moving=RAGDOLLMOVER[pl].Moving||false

 local minDist,maxDist=math.huge,-math.huge
 for i,v in ipairs(linetable)do
 toscreen=self:PointsToWorld(v,scale)
end

 for _,point in ipairs(toscreen)do
 minDist=math.min(minDist,eyepos:DistToSqr(point))
maxDist=math.max(maxDist,eyepos:DistToSqr(point))
end
 minDist=math.sqrt(minDist)
maxDist=math.sqrt(maxDist)

local mat=parent.fulldisc&&discMaterial||discMaterialPartial
 sendVertexMetadata(minDist,maxDist,0)
mat:SetFloat("$c0_x",width)
mat:SetFloat("$c0_y",color.r/ 255)
mat:SetFloat("$c0_z",color.g/ 255)
mat:SetFloat("$c0_w",color.b/ 255)
render.SetMaterial(mat)
render.DrawQuad(toscreen[1],toscreen[2],toscreen[3],toscreen[4])
end

 function disc:DrawText(plTable,eyepos,eyeang)
local parent=self.Parent
 local intersect=self:GetGrabPos(eyepos,eyeang)
local fwd=(intersect - parent:GetPos())
fwd:Normalize()
parent:DrawDirectionLine(fwd,false)
local dirnorm=plTable.DirNorm||VECTOR_FRONT
 parent:DrawDirectionLine(dirnorm,true)
parent:DrawAngleText(self,intersect,plTable.StartAngle)
end

 end

end





local disclarge=table.Copy(disc)

do

 function disclarge:TestCollision(pl)
local plTable=RAGDOLLMOVER[pl]
local plviewent=plTable.always_use_pl_view==1&&pl||(plTable.PlViewEnt~=0&&Entity(plTable.PlViewEnt)||nil)
local eyepos,eyeang=rgm.EyePosAng(pl,plviewent)
local intersect=self:GetGrabPos(eyepos,eyeang)
local distmin=self.collpositions[1]
local distmax=self.collpositions[2]
local dist=intersect:Distance(self:GetPos())
if dist>=distmin&&dist<=distmax then
 return{axis=self,hitpos=intersect}
end
 return false
 end

 function disclarge:CalculateGizmo(scale)
self.collpositions={1.15*scale,1.35*scale}
end

 do

 local dxlevel=render.GetDXLevel()
local dx11=dxlevel>=110&&dxlevel<=114

 function disclarge:OldDrawLines(yellow,scale,width)
local toscreen={}
local linetable=self:OldGetLinePositions(width)
local color=self:GetColor()

for i,v in ipairs(linetable)do
 local col=color
 if yellow then
 col=COLOR_BRIGHT_YELLOW
 end
 local points=self:PointsToWorld(v,scale*1.25)
table.insert(toscreen,{points,col})
end
 render.SetMaterial(rgmGizmoMaterial)
for i,v in ipairs(toscreen)do
 render.DrawQuad(v[1][1],v[1][2],v[1][3],v[1][4],v[2])
end
 end

 function disclarge:DrawLines(yellow,scale,width)
if oldDiscMethod:GetBool()then
 return self:OldDrawLines(yellow,scale,width)
end

 local toscreen={}
local linetable=self:GetLinePositions(width)
local color=self:GetColor()
if yellow then
 color=COLOR_BRIGHT_YELLOW
 end
 for i,v in ipairs(linetable)do
 local points=self:PointsToWorld(v,scale*1.25)
table.insert(toscreen,{points})
end




 discMaterial:SetFloat("$c0_x",width)
discMaterial:SetFloat("$c0_y",color.r/ 255)
discMaterial:SetFloat("$c0_z",color.g/ 255)
discMaterial:SetFloat("$c0_w",color.b/ 255)
render.SetMaterial(discMaterial)

for i,v in ipairs(toscreen)do
 render.DrawQuad(v[1][1],v[1][2],v[1][3],v[1][4])
end
 end

 end

end




local ball=table.Copy(basepart)

do
 local SphereEnable
 ball.IsBall=true

 function ball:GetGrabPos(eyepos,eyeang)
local pos=eyepos
 local planepos=self:GetPos()
local norm=(eyepos - planepos):GetNormalized()
local intersect=rgm.IntersectRayWithPlane(planepos,-norm,pos,eyeang:Forward())
return intersect
 end

 function ball:TestCollision(pl)
do
 if!SphereEnable then
 SphereEnable=GetConVar("ragdollmover_drawsphere")
end
 if SphereEnable:GetInt()<=0 then return end




 end

 local plTable=RAGDOLLMOVER[pl]
local plviewent=plTable.always_use_pl_view==1&&pl||(plTable.PlViewEnt~=0&&Entity(plTable.PlViewEnt)||nil)
local eyepos,eyeang=rgm.EyePosAng(pl,plviewent)
local intersect=self:GetGrabPos(eyepos,eyeang)
local distmin,distmax=self.collpositions[1],self.collpositions[2]
local dist=intersect:Distance(self:GetPos())
if dist>=distmin&&dist<=distmax then
 return{axis=self,hitpos=intersect}
end
 return false
 end

 function ball:CalculateGizmo(scale)
self.collpositions={0,scale}
self.Factor=90/ scale
 end
























































































































































 do
 function ball:DrawLines(yellow,scale)
if!SphereEnable then
 SphereEnable=GetConVar("ragdollmover_drawsphere")
end
 if SphereEnable:GetInt()<=0 then return end

 local color=self:GetColor()
if yellow then
 color=COLOR_BRIGHT_YELLOW2
 end

 if!ballMaterial then
 ballMaterial=Material("!rgmGizmoMaterial")
end
 render.SetMaterial(ballMaterial)
render.DrawSphere(self:GetPos(),scale,50,50,color)
end
 end
end





local scalearrow=table.Copy(basepart)

do

 function scalearrow:GetGrabPos(eyepos,eyeang,ppos)
local pos=eyepos
 local norm=eyeang:Forward()
local planepos=self:GetPos()
if ppos then planepos=ppos*1 end
 local planenorm=self:WorldToLocalAngles(self:GetAngles():Up():Angle())
planenorm=Angle(planenorm.p,self:WorldToLocalAngles((self:GetPos()- eyepos):Angle()).y,planenorm.r)
planenorm=self:LocalToWorldAngles(planenorm):Forward()
local intersect=rgm.IntersectRayWithPlane(planepos,planenorm,pos,norm)
return intersect
 end

 function scalearrow:TestCollision(pl)
local plTable=RAGDOLLMOVER[pl]
local plviewent=plTable.always_use_pl_view==1&&pl||(plTable.PlViewEnt~=0&&Entity(plTable.PlViewEnt)||nil)
local eyepos,eyeang=rgm.EyePosAng(pl,plviewent)
local intersect=self:GetGrabPos(eyepos,eyeang)
local localized=self:WorldToLocal(intersect)
local distmin,distmax

 distmin=self.collpositions[1]
distmax=self.collpositions[2]

if localized.x>=distmin.x&&localized.x<=distmax.x
&&localized.y>=distmin.y&&localized.y<=distmax.y
&&localized.z>=distmin.z&&localized.z<=distmax.z then
 return{axis=self,hitpos=intersect}
end
 return false
 end

 function scalearrow:CalculateGizmo(scale)
local distmin,distmax

 distmin=Vector(0,-0.075*scale,-0.075*scale)
distmax=Vector(1*scale,0.075*scale,0.075*scale)

self.collpositions={distmin,distmax}
end



















 do

 function scalearrow:GetLinePositions(width)
local RTable

 if self.Parent.swidth~=width||!self.linepositions then
 RTable={
{Vector(0.075*width,-0.075*width,0),Vector(0.97,-0.075*width,0),Vector(0.97,0.075*width,0),Vector(0.075*width,0.075*width,0)},
{Vector(0.97,-0.0625 - 0.0625*width,0),Vector(1,-0.0625 - 0.0625*width,0),Vector(1,0.0625+0.0625*width,0),Vector(0.97,0.0625+0.0625*width,0)}
}

self.linepositions=RTable
 else
 RTable=self.linepositions
 end

 return RTable
 end

 function scalearrow:DrawText(plTable,eyepos,eyeang)
local hitpos=self:GetGrabPos(eyepos,eyeang)

local text=Round(plTable.Entity:GetManipulateBoneScale(plTable.Bone)[self.axistype],2)
local textpos=hitpos:ToScreen()
draw.SimpleTextOutlined(text,"RagdollMoverAngleFont",textpos.x+5,textpos.y,self:GetColor(),TEXT_ALIGN_LEFT,TEXT_ALIGN_BOTTOM,OUTLINE_WIDTH,COLOR_RGMBLACK)
end

 end

end





local scaleside=table.Copy(posside)

do























































 do

 function scaleside:GetLinePositions(width)
local RTable

 if self.Parent.swidth~=width||!self.linepositions then
 RTable={
{Vector(0,0.25 - 0.05*width,0),Vector(0,0.25 - 0.05*width,0.25 - 0.05*width),Vector(0,0.25+0.05*width,0.25+0.05*width),Vector(0,0.25+0.05*width,0)},
{Vector(0,0,0.25 - 0.05*width),Vector(0,0.25 - 0.05*width,0.25 - 0.05*width),Vector(0,0.25+0.05*width,0.25+0.05*width),Vector(0,0,0.25+0.05*width)}
}

self.linepositions=RTable
 else
 RTable=self.linepositions
 end

 return RTable
 end

 function scaleside:DrawText(plTable,eyepos,eyeang)
local hitpos=self:GetGrabPos(eyepos,eyeang)
local scalevec=plTable.Entity:GetManipulateBoneScale(plTable.Bone)
local vec1,vec2

 if self.axistype==1 then
 vec1,vec2=1,2
 elseif self.axistype==2 then
 vec1,vec2=1,3
 else
 vec1,vec2=2,3
 end

 local text1=Round(scalevec[vec1],2)
local text2=Round(scalevec[vec2],2)
local textpos=hitpos:ToScreen()
draw.SimpleTextOutlined(text1,"RagdollMoverAngleFont",textpos.x+5,textpos.y,self:GetColor(),TEXT_ALIGN_LEFT,TEXT_ALIGN_BOTTOM,OUTLINE_WIDTH,COLOR_RGMBLACK)
draw.SimpleTextOutlined(text2,"RagdollMoverAngleFont",textpos.x - 5,textpos.y,self:GetColor(2),TEXT_ALIGN_RIGHT,TEXT_ALIGN_BOTTOM,OUTLINE_WIDTH,COLOR_RGMBLACK)
end

 end

end

local GIZMO_TYPES={
omnipos,
posarrow,
posside,
disc,
disclarge,
ball,
scalearrow,
scaleside,
}


RGMGIZMOS.GizmoTypeEnum={
OmniPos=0,
PosArrow=1,
PosSide=2,
Disc=3,
DiscLarge=4,
Ball=5,
ScaleArrow=6,
ScaleSide=7
}


local GimbalLockProne={
[RGMGIZMOS.GizmoTypeEnum.DiscLarge]=true,
[RGMGIZMOS.GizmoTypeEnum.Ball]=true,
}




RGMGIZMOS.CreateGizmo=function(gizmotype,parent,color,offset,color2)
local gizmo
 if!offset then offset=Angle(0,0,0)end

 gizmo=table.Copy(GIZMO_TYPES[gizmotype+1])
gizmo.gizmotype=gizmotype
 gizmo.Parent=parent
 gizmo.AngOffset=offset
 gizmo.LocalAng=offset
 gizmo:SetColor(color)
if color2 then
 gizmo:SetColor(color2,2)
end

 return gizmo
end


RGMGIZMOS.CanGimbalLock=function(gizmotype,condition)
condition=Either(condition~=nil,condition,true)
return GimbalLockProne[gizmotype]&&condition
end




RGMGIZMOS.GizmoFactory=function()
local id=0
 local CreateGizmo=RGMGIZMOS.CreateGizmo
 return function(gizmotype,parent,color,offset,color2)
id=id+1
 local gizmo=CreateGizmo(gizmotype,parent,color,offset,color2)
gizmo.id=id

 return gizmo
 end
end

RGMGIZMOS.GizmoTable={
"ArrowOmni",
"ArrowX","ArrowY","ArrowZ",
"ArrowXY","ArrowXZ","ArrowYZ",
"Ball",
"DiscP","DiscY","DiscR","DiscLarge",
"ScaleX","ScaleY","ScaleZ",
"ScaleXY","ScaleXZ","ScaleYZ",
}
