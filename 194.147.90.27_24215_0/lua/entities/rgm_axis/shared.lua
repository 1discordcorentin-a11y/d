-- oink.industries
-- lua source: lua/entities/rgm_axis/shared.lua

ENT.Type="anim"
ENT.Base="base_entity"

local GizmoType=RGMGIZMOS.GizmoTypeEnum
local AxisType=RGMGIZMOS.AxisTypeEnum
local GizmoCanGimbalLock=RGMGIZMOS.CanGimbalLock

function ENT:Initialize()

self.DefaultMinMax=Vector(0.1,0.1,0.1)
self.LastSize=self.DefaultMinMax
 self.LastPos=self:GetPos()

self:DrawShadow(false)
self:SetCollisionBounds(-self.DefaultMinMax,self.DefaultMinMax)
self:SetMoveType(MOVETYPE_VPHYSICS)
self:SetSolid(SOLID_VPHYSICS)
self:SetNotSolid(true)
self:SetRenderMode(RENDERMODE_TRANSCOLOR)
self:AddEFlags(EFL_FORCE_CHECK_TRANSMIT)

local CreateGizmo=RGMGIZMOS.GizmoFactory()


self.ArrowOmni=CreateGizmo(GizmoType.OmniPos,self,Color(255,165,0,255),Vector(1,0,0):Angle())

self.ArrowX=CreateGizmo(GizmoType.PosArrow,self,Color(255,0,0,255),Vector(1,0,0):Angle())
self.ArrowY=CreateGizmo(GizmoType.PosArrow,self,Color(0,255,0,255),Vector(0,1,0):Angle())
self.ArrowZ=CreateGizmo(GizmoType.PosArrow,self,Color(0,0,255,255),Vector(0,0,1):Angle())

self.ArrowXY=CreateGizmo(GizmoType.PosSide,self,Color(0,255,0,255),Vector(0,0,-1):Angle(),Color(255,0,0,255))
self.ArrowXZ=CreateGizmo(GizmoType.PosSide,self,Color(255,0,0,255),Vector(0,-1,0):Angle(),Color(0,0,255,255))
self.ArrowYZ=CreateGizmo(GizmoType.PosSide,self,Color(0,255,0,255),Vector(1,0,0):Angle(),Color(0,0,255,255))

self.Ball=CreateGizmo(GizmoType.Ball,self,Color(255,255,255,5),Vector(0,0,0):Angle())

self.DiscP=CreateGizmo(GizmoType.Disc,self,Color(255,0,0,255),Vector(0,1,0):Angle())
self.DiscP.axistype=AxisType.Pitch
 self.DiscY=CreateGizmo(GizmoType.Disc,self,Color(0,255,0,255),Vector(0,0,1):Angle())
self.DiscY.axistype=AxisType.Yaw
 self.DiscR=CreateGizmo(GizmoType.Disc,self,Color(0,0,255,255),Vector(1,0,0):Angle())
self.DiscR.axistype=AxisType.Roll

 self.DiscLarge=CreateGizmo(GizmoType.DiscLarge,self,Color(175,175,175,255),Vector(1,0,0):Angle())
self.DiscLarge.axistype=AxisType.Large

 self.ScaleX=CreateGizmo(GizmoType.ScaleArrow,self,Color(255,0,0,255),Vector(1,0,0):Angle())
self.ScaleX.axistype=AxisType.X
 self.ScaleY=CreateGizmo(GizmoType.ScaleArrow,self,Color(0,255,0,255),Vector(0,1,0):Angle())
self.ScaleY.axistype=AxisType.Y
 self.ScaleZ=CreateGizmo(GizmoType.ScaleArrow,self,Color(0,0,255,255),Vector(0,0,1):Angle())
self.ScaleZ.axistype=AxisType.Z

 self.ScaleXY=CreateGizmo(GizmoType.ScaleSide,self,Color(0,255,0,255),Vector(0,0,-1):Angle(),Color(255,0,0,255))
self.ScaleXY.axistype=AxisType.XY
 self.ScaleXZ=CreateGizmo(GizmoType.ScaleSide,self,Color(255,0,0,255),Vector(0,-1,0):Angle(),Color(0,0,255,255))
self.ScaleXZ.axistype=AxisType.XZ
 self.ScaleYZ=CreateGizmo(GizmoType.ScaleSide,self,Color(0,255,0,255),Vector(1,0,0):Angle(),Color(0,0,255,255))
self.ScaleYZ.axistype=AxisType.YZ

 self.Axises={}

for i,gizmoName in ipairs(RGMGIZMOS.GizmoTable)do
 self.Axises[i]=self[gizmoName]
end

 do
 local width=GetConVar("ragdollmover_width"):GetFloat()||0.5
 self.pwidth=width
 self.rwidth=width
 self.swidth=width
 end

 do
 self.scale=GetConVar("ragdollmover_scale"):GetFloat()||10





 end
 self:CalculateGizmo()

do
 self:SetNoDraw(true)
self.fulldisc=GetConVar("ragdollmover_fulldisc"):GetInt()~=0
 end
end

function ENT:TestCollision(pl)

local plTable=RAGDOLLMOVER[pl]
local ent=plTable.Entity
 local bone=plTable.Bone
 local isparentbone=IsValid(ent)&&IsValid(ent:GetParent())&&bone==0&&!ent:IsEffectActive(EF_BONEMERGE)&&!ent:IsEffectActive(EF_FOLLOWBONE)&&!(ent:GetClass()=="prop_ragdoll")
local isnonphysbone=!(isparentbone||plTable.IsPhysBone)
local rotate=plTable.Rotate||false
 local modescale=plTable.Scale||false

 local start,last,inc=1,7,1

 if rotate then start,last,inc=12,8,-1 end
 if modescale then start,last=13,18 end

 if!self.Axises then return false end
 for i=start,last,inc do
 local e=self.Axises[i]
if GizmoCanGimbalLock(e.gizmotype,isnonphysbone)then continue end

 local intersect=e:TestCollision(pl)
if intersect then return intersect end
 end

 return false
end

function ENT:CalculateGizmo()
local scale=self.scale

 for i,axis in ipairs(self.Axises)do
 axis:CalculateGizmo(scale)
end
end
