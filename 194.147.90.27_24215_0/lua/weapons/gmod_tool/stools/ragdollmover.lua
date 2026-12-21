-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/ragdollmover.lua

TOOL.Name="#tool.ragdollmover.name"
TOOL.Category="Poser"
TOOL.Command=nil
TOOL.ConfigName=""

TOOL.ClientConVar["localpos"]=0
TOOL.ClientConVar["localang"]=1
TOOL.ClientConVar["localoffset"]=1
TOOL.ClientConVar["relativerotate"]=0
TOOL.ClientConVar["scale"]=10
TOOL.ClientConVar["width"]=0.5
TOOL.ClientConVar["fulldisc"]=0
TOOL.ClientConVar["disablefilter"]=0
TOOL.ClientConVar["lockselected"]=0
TOOL.ClientConVar["scalechildren"]=0
TOOL.ClientConVar["smovechildren"]=0
TOOL.ClientConVar["physmove"]=0
TOOL.ClientConVar["scalerelativemove"]=0
TOOL.ClientConVar["drawskeleton"]=0
TOOL.ClientConVar["snapenable"]=0
TOOL.ClientConVar["snapamount"]=30
TOOL.ClientConVar["drawsphere"]=0
TOOL.ClientConVar["resetphys"]=1

TOOL.ClientConVar["ik_leg_L"]=0
TOOL.ClientConVar["ik_leg_R"]=0
TOOL.ClientConVar["ik_hand_L"]=0
TOOL.ClientConVar["ik_hand_R"]=0
TOOL.ClientConVar["ik_chain_1"]=0
TOOL.ClientConVar["ik_chain_2"]=0
TOOL.ClientConVar["ik_chain_3"]=0
TOOL.ClientConVar["ik_chain_4"]=0
TOOL.ClientConVar["ik_chain_5"]=0
TOOL.ClientConVar["ik_chain_6"]=0

TOOL.ClientConVar["unfreeze"]=0
TOOL.ClientConVar["always_use_pl_view"]=0
TOOL.ClientConVar["updaterate"]=0.01
TOOL.ClientConVar["xray"]=0
TOOL.ClientConVar["xray_selection"]=0
TOOL.ClientConVar["disablebrushfilter"]=0
TOOL.ClientConVar["disablemovinggizmo"]=0

TOOL.ClientConVar["rotatebutton"]=MOUSE_MIDDLE
TOOL.ClientConVar["scalebutton"]=MOUSE_RIGHT

local ConstrainedAllowed
local NetStarter={}

local BONELOCK_FAILED=0
local BONELOCK_SUCCESS=1
local BONELOCK_FAILED_NOTPHYS=2
local BONELOCK_FAILED_SAME=3
local ENTLOCK_FAILED_NONPHYS=4
local ENTLOCK_FAILED_NOTALLOWED=5
local ENTLOCK_SUCCESS=6
local ENTSELECT_LOCKRESPONSE=20
local BONE_FROZEN=7
local BONE_UNFROZEN=8

local VECTOR_FRONT=RGM_Constants.VECTOR_FRONT
local VECTOR_LEFT=RGM_Constants.VECTOR_LEFT
local VECTOR_SCALEDEF=RGM_Constants.VECTOR_ONE

local RGM_LOCKS_DUPE_KEY="Ragdoll Mover Lock Data"

local funcClasses={
["func_door"]=true
}

local function CheckBrush(ent)
return ent:GetBrushPlaneCount()>0||funcClasses[ent:GetClass()]
end

local function rgmGetBone(pl,ent,bone)
local plTable=RAGDOLLMOVER[pl]

local phys,physobj
 plTable.IsPhysBone=false
 local isBrush=CheckBrush(ent)

local count=ent:GetPhysicsObjectCount()
local isragdoll=ent:GetClass()=="prop_ragdoll"
local physbones={}

if isBrush then
 bone=0
 else
 for i=0,count - 1 do
 local b=ent:TranslatePhysBoneToBone(i)
if bone==b then
 phys=i
 plTable.IsPhysBone=true
 end
 physbones[b]=i
 end
 end
 plTable.IsBrush=isBrush

 if count==1 then
 if!isragdoll&&bone==0 then
 phys=0
 plTable.IsPhysBone=true
 end
 end

 local bonen=phys||bone

 plTable.PhysBone=bonen
 if isragdoll then
 if plTable.IsPhysBone then
 plTable.Bone=ent:TranslatePhysBoneToBone(bonen)
plTable.NextPhysBone=nil
 plTable.rgmPhysMove={}
else
 plTable.Bone=bonen
 plTable.rgmPhysMove={}

local function FindPhysBone(boneid,ent)
local parent=ent:GetBoneParent(boneid)
if parent==-1 then
 return nil
 else
 if physbones[parent]then
 return physbones[parent]
else
 return FindPhysBone(parent,ent)
end
 end
 end

 local function GetUsedBones(bone,ent,depth)
for _,cbone in ipairs(ent:GetChildBones(bone))do
 local add=0
 if physbones[cbone]then
 local phys=physbones[cbone]
add=1
 plTable.rgmPhysMove[phys]={}
plTable.rgmPhysMove[phys].bone=cbone
 plTable.rgmPhysMove[phys].depth=depth
 end
 GetUsedBones(cbone,ent,depth+add)
end
 end
 plTable.NextPhysBone=FindPhysBone(bonen,ent)
GetUsedBones(bonen,ent,1)
end
 else
 plTable.Bone=bonen
 plTable.NextPhysBone=nil
 plTable.rgmPhysMove={}
end
end

local function rgmCanTool(ent,pl)
local cantool

 if CPPI&&ent.CPPICanTool then
 cantool=ent:CPPICanTool(pl,"ragdollmover")
else
 cantool=true
 end

 return cantool
end

local WORLD_MINS,WORLD_MAXS=VECTOR_SCALEDEF*-16384,VECTOR_SCALEDEF*16384

local function setPosFromOffset(obj,offsetTable)
local p=obj:GetIndex()
local walk=offsetTable[p]
local pos,ang=walk.pos,walk.ang
 repeat
 walk=offsetTable[walk.parent]
if walk then
 pos,ang=LocalToWorld(pos,ang,walk.pos,walk.ang)
end
 until!walk
 obj:SetPos(pos)
obj:SetAngles(ang)
end



local function rgmValidatePosition(obj,offsetTable)
local objPos=obj:GetPos()
local set=false
 for i=1,3 do
 local minTest=WORLD_MINS[i]
local maxTest=WORLD_MAXS[i]
if objPos[i]<minTest then
 set=true
 objPos[i]=minTest
 elseif objPos[i]>maxTest then
 set=true
 objPos[i]=maxTest
 end
 end
 if set then
 if offsetTable then
 setPosFromOffset(obj,offsetTable)
else
 obj:SetPos(objPos)
end
 end
end



local function rgmSetPos(objOrEntity,pos,plTable)
if plTable&&plTable.IsBrush&&objOrEntity.GetEntity then


 objOrEntity=objOrEntity:GetEntity()
end
 if objOrEntity.SetPos then
 objOrEntity:SetPos(pos)
rgmValidatePosition(objOrEntity,plTable&&plTable.rgmOffsetTable)
end
end

local function rgmSetAngles(objOrEntity,ang,plTable)
if plTable&&plTable.IsBrush&&objOrEntity.GetEntity then


 objOrEntity=objOrEntity:GetEntity()
end
 if objOrEntity.SetAngles then
 objOrEntity:SetAngles(ang)
end
end

local function rgmFindEntityChildren(parent)
local children={}

local function RecursiveFindChildren(entity)
for k,ent in pairs(entity:GetChildren())do
 if!IsValid(ent)||ent:IsWorld()||ent:IsConstraint()||!isstring(ent:GetModel())||!util.IsValidModel(ent:GetModel())then continue end

 table.insert(children,ent)
RecursiveFindChildren(ent)
end
 end

 RecursiveFindChildren(parent)

return children
end

local function rgmGetConstrainedEntities(parent)
local conents=constraint.GetAllConstrainedEntities(parent)
local children={}

conents[parent]=nil
 if parent.rgmPRidtoent then
 for k,ent in pairs(parent.rgmPRidtoent)do
 conents[ent]=nil
 end
 end

 if parent:GetParent()then
 conents[parent:GetParent()]=nil
 end

 local count=1

 for _,ent in pairs(conents)do

 if!IsValid(ent)||ent:IsWorld()||ent:IsConstraint()||!util.IsValidModel(ent:GetModel())||IsValid(ent:GetParent())then continue end
 if ent:GetPhysicsObjectCount()>0 then
 children[count]=ent
 count=count+1
 end
 end

 return children
end

local function rgmCalcGizmoPos(pl)
if!RAGDOLLMOVER[pl]||!RAGDOLLMOVER[pl].GizmoAng then return end
 local plTable=RAGDOLLMOVER[pl]
local axis,entog=plTable.Axis,plTable.Entity
 local ent=entog

 local bone=plTable.Bone

 if axis.EntAdvMerged then
 ent=ent:GetParent()
if ent.AttachedEntity then ent=ent.AttachedEntity end
 end

 axis.GizmoAng=plTable.GizmoAng

 local ppos,pang=plTable.GizmoPParent,plTable.GizmoParent

 if!axis.EntAdvMerged then
 local manang=entog:GetManipulateBoneAngles(bone)
manang:Normalize()

_,axis.GizmoAng=LocalToWorld(vector_origin,Angle(0,manang[2],0),vector_origin,axis.GizmoAng)
_,axis.GizmoAng=LocalToWorld(vector_origin,Angle(manang[1],0,0),vector_origin,axis.GizmoAng)
_,axis.GizmoAng=LocalToWorld(vector_origin,Angle(0,0,manang[3]),vector_origin,axis.GizmoAng)
end

 local nonpos
 if plTable.GizmoParentID~=-1 then
 local physobj=ent:GetPhysicsObjectNum(plTable.GizmoParentID)
if!physobj then return end
 ppos,pang=LocalToWorld(ppos,pang,physobj:GetPos(),physobj:GetAngles())
nonpos=LocalToWorld(entog:GetManipulateBonePosition(bone),angle_zero,ppos,pang)
nonpos=WorldToLocal(nonpos,pang,physobj:GetPos(),physobj:GetAngles())
else
 ppos,pang=LocalToWorld(ppos,pang,ent:GetPos(),ent:GetAngles())
nonpos=LocalToWorld(entog:GetManipulateBonePosition(bone),angle_zero,ppos,pang)
nonpos=WorldToLocal(nonpos,pang,ent:GetPos(),ent:GetAngles())
end

 axis.GizmoPos=plTable.GizmoPos+nonpos
end

local function rgmAdjustScaleTable(parent,childbones,ppos,pang)
if!childbones[parent]then return end
 for bone,tab in pairs(childbones[parent])do
 local wpos,wang=LocalToWorld(tab.pos,tab.ang,ppos,pang)
tab.wpos=wpos
 rgmAdjustScaleTable(bone,childbones,wpos,wang)
end
end

local function rgmDoScale(pl,ent,axis,childbones,bone,sc,prevscale,physmove)
local plTable=RAGDOLLMOVER[pl]

if axis.scalechildren&&!(ent:GetClass()=="ent_advbonemerge")then
 local scalediff=sc - prevscale
 local scalediffsqr=scalediff:LengthSqr()
local diff
 local noscale=plTable.rgmScaleLocks
 local RecursiveBoneScale




 local shouldmove=scalediffsqr<=1000

 if axis.smovechildren&&childbones&&shouldmove then
 diff=Vector(sc.x/ prevscale.x,sc.y/ prevscale.y,sc.z/ prevscale.z)

if axis.scalerelativemove then

 RecursiveBoneScale=function(ent,bone,scale,diff,ppos,pang,opos,oang,nppos,poschange)
if plTable.Bone==bone then
 local oldscale=ent:GetManipulateBoneScale(bone)
ent:ManipulateBoneScale(bone,oldscale+scale)


if plTable.IsPhysBone then
 local nwpos
 local lpos=WorldToLocal(ppos,angle_zero,opos,oang)
local newpos=lpos*1

 local pscale=ent:GetManipulateBoneScale(bone)- scale
 newpos.x,newpos.y,newpos.z=newpos.x/ pscale.x,newpos.y/ pscale.y,newpos.z/ pscale.z

 pscale=pscale+scale
 newpos.x,newpos.y,newpos.z=newpos.x*pscale.x,newpos.y*pscale.y,newpos.z*pscale.z

 nwpos=LocalToWorld(newpos,angle_zero,opos,oang)
local newpos=nwpos - ppos

 local obj=ent:GetPhysicsObjectNum(plTable.GizmoParentID)
obj:EnableMotion(true)
obj:Wake()
rgmSetPos(obj,obj:GetPos()+newpos)
obj:EnableMotion(false)
obj:Wake()

local offset=ppos - nwpos
 if axis.localoffset then
 offset=LocalToWorld(offset,angle_zero,ppos,angle_zero)
offset=WorldToLocal(offset,angle_zero,ppos,pang)
end
 plTable.GizmoOffset=plTable.GizmoOffset+offset

 nppos=nwpos
 elseif bone~=0 then
 local ang

 if ent:GetBoneParent(bone)~=-1 then
 if!plTable.GizmoParent then
 local matrix=ent:GetBoneMatrix(ent:GetBoneParent(bone))
ang=matrix:GetAngles()
else
 ang=axis.GizmoParent
 end
 else
 if IsValid(ent)then
 if plTable.GizmoParentID~=-1 then
 local physobj=ent:GetPhysicsObjectNum(plTable.GizmoParentID)
_,ang=LocalToWorld(vector_origin,axis.GizmoAng,physobj:GetPos(),physobj:GetAngles())
else
 _,ang=LocalToWorld(vector_origin,axis.GizmoAng,ent:GetPos(),ent:GetAngles())
end
 end
 end

 local nwpos

 local lpos=WorldToLocal(ppos,angle_zero,opos,oang)
local newpos=lpos*1

 local pscale=ent:GetManipulateBoneScale(bone)- scale
 newpos.x,newpos.y,newpos.z=newpos.x/ pscale.x,newpos.y/ pscale.y,newpos.z/ pscale.z

 pscale=pscale+scale
 newpos.x,newpos.y,newpos.z=newpos.x*pscale.x,newpos.y*pscale.y,newpos.z*pscale.z

 nwpos=LocalToWorld(newpos,angle_zero,opos,oang)
newpos=WorldToLocal(nwpos,pang,ppos,ang)
local bonepos=ent:GetManipulateBonePosition(bone)

ent:ManipulateBonePosition(bone,bonepos+newpos)
axis.GizmoPos=axis.GizmoPos+newpos
 local offset=ppos - nwpos
 if axis.localoffset then
 offset=LocalToWorld(offset,angle_zero,ppos,angle_zero)
offset=WorldToLocal(offset,angle_zero,ppos,pang)
end
 plTable.GizmoOffset=plTable.GizmoOffset+offset

 nppos=nwpos
 end
 end

 if childbones[bone]then
 for cbone,tab in pairs(childbones[bone])do
 local poschange=poschange
 local pos=tab.pos
 local wpos,wang=LocalToWorld(tab.pos,tab.ang,ppos,pang)
local scale=scale

 local nwpos

 if!poschange then
 local lpos=WorldToLocal(wpos,angle_zero,opos,oang)
local newpos=lpos*1

 local pscale=ent:GetManipulateBoneScale(plTable.Bone)- scale
 newpos.x,newpos.y,newpos.z=newpos.x/ pscale.x,newpos.y/ pscale.y,newpos.z/ pscale.z

 pscale=pscale+scale
 newpos.x,newpos.y,newpos.z=newpos.x*pscale.x,newpos.y*pscale.y,newpos.z*pscale.z

 nwpos=LocalToWorld(newpos,angle_zero,opos,oang)
else
 nwpos=wpos+poschange
 end
 tab.wpos=nwpos

 if noscale[ent][cbone]then
 scale=vector_origin
 poschange=nwpos - wpos
 end

 local refscale={VECTOR_FRONT,VECTOR_LEFT,vector_up}
local nbscale,normscale={},{}

for i=1,3 do
 nbscale[i]=LocalToWorld(refscale[i],angle_zero,vector_origin,oang)
nbscale[i]=WorldToLocal(nbscale[i],angle_zero,vector_origin,wang)
nbscale[i].x=math.abs(nbscale[i].x)
nbscale[i].y=math.abs(nbscale[i].y)
nbscale[i].z=math.abs(nbscale[i].z)
normscale[i]=nbscale[i]
nbscale[i]=nbscale[i]*scale[i]
end
 local normsum=normscale[1]+normscale[2]+normscale[3]
normsum.x=1/ normsum.x
 normsum.y=1/ normsum.y
 normsum.z=1/ normsum.z

 local bscale=nbscale[1]+nbscale[2]+nbscale[3]
bscale.x=bscale.x*normsum.x
 bscale.y=bscale.y*normsum.y
 bscale.z=bscale.z*normsum.z

 ent:ManipulateBoneScale(cbone,ent:GetManipulateBoneScale(cbone)+bscale)

local newpos=WorldToLocal(nwpos,wang,nppos,pang)
local bonepos=ent:GetManipulateBonePosition(cbone)
ent:ManipulateBonePosition(cbone,bonepos+(newpos - pos))
tab.pos=newpos

 RecursiveBoneScale(ent,cbone,scale,diff,wpos,wang,opos,oang,nwpos,poschange)
end
 end
 end

 else

 RecursiveBoneScale=function(ent,bone,scale,diff,ppos,pang)
if noscale[ent][bone]&&!(plTable.Bone==bone)then
 scale=vector_origin
 diff=VECTOR_SCALEDEF
 end

 local oldscale=ent:GetManipulateBoneScale(bone)
ent:ManipulateBoneScale(bone,oldscale+scale)

if childbones[bone]then
 for cbone,tab in pairs(childbones[bone])do
 local pos=tab.pos
 local bonepos=ent:GetManipulateBonePosition(cbone)
local newpos=Vector(pos.x*diff.x,pos.y*diff.y,pos.z*diff.z)
ent:ManipulateBonePosition(cbone,bonepos+(newpos - pos))

local wpos,wang=LocalToWorld(newpos,tab.ang,ppos,pang)
tab.wpos=wpos

 tab.pos=newpos

 RecursiveBoneScale(ent,cbone,scale,diff,wpos,wang)
end
 end
 end

 end
 else
 RecursiveBoneScale=function(ent,bone,scale)
if noscale[ent][bone]then return end

 local oldscale=ent:GetManipulateBoneScale(bone)
ent:ManipulateBoneScale(bone,oldscale+scale)

for _,cbone in ipairs(ent:GetChildBones(bone))do
 RecursiveBoneScale(ent,cbone,scale)
end
 end
 end

 if plTable.GizmoParentID&&plTable.GizmoParentID~=-1 then
 local obj=ent:GetPhysicsObjectNum(plTable.GizmoParentID)
if IsValid(obj)then
 local ppos,pang=obj:GetPos(),obj:GetAngles()
ppos,pang=LocalToWorld(axis.GizmoPos,axis.GizmoAng,ppos,pang)
RecursiveBoneScale(ent,bone,scalediff,diff,ppos,pang,axis:GetPos(),pang,ppos)
end
 else
 local ppos,pang=ent:GetPos(),ent:GetAngles()
ppos,pang=LocalToWorld(axis.GizmoPos,axis.GizmoAng,ppos,pang)
RecursiveBoneScale(ent,bone,scalediff,diff,ppos,pang,axis:GetPos(),pang,ppos)
end

 else
 if axis.smovechildren&&childbones&&childbones[bone]&&!(ent:GetClass()=="ent_advbonemerge")then
 local diff=Vector(sc.x/ prevscale.x,sc.y/ prevscale.y,sc.z/ prevscale.z)
local obj
 local ppos,pang

 if ent:GetClass()=="prop_ragdoll"then
 obj=ent:GetPhysicsObjectNum(plTable.GizmoParentID)
if IsValid(obj)then
 ppos,pang=LocalToWorld(axis.GizmoPos,axis.GizmoAng,obj:GetPos(),obj:GetAngles())
end
 end

 for cbone,tab in pairs(childbones[bone])do
 local pos=tab.pos
 local bonepos=ent:GetManipulateBonePosition(cbone)
local newpos=Vector(pos.x*diff.x,pos.y*diff.y,pos.z*diff.z)
local wpos,wang
 ent:ManipulateBonePosition(cbone,bonepos+(newpos - pos))
if ent:GetClass()=="prop_ragdoll"then
 wpos,wang=LocalToWorld(newpos,tab.ang,ppos,pang)
tab.wpos=wpos
 rgmAdjustScaleTable(cbone,childbones,wpos,wang)
end
 tab.pos=newpos
 end
 end

 ent:ManipulateBoneScale(bone,sc)
end

 if ent:GetClass()=="prop_ragdoll"&&physmove&&(IsValid(ent:GetPhysicsObjectNum(plTable.PhysBone))||IsValid(ent:GetPhysicsObjectNum(plTable.NextPhysBone)))&&axis.smovechildren then
 local pbone=plTable.PhysBone
 local prevscale=plTable.NPhysBoneScale
 if plTable.NextPhysBone then
 pbone=plTable.NextPhysBone
 end
 local obj=ent:GetPhysicsObjectNum(pbone)

local p,a=obj:GetPos(),obj:GetAngles()
local npos,nang=LocalToWorld(axis.GizmoPos,axis.GizmoAng,p,a)
local diff=Vector(sc.x/ prevscale.x,sc.y/ prevscale.y,sc.z/ prevscale.z)
local sbone=plTable.IsPhysBone&&{b=pbone,p=p,a=a}||{}
local postable=rgm.SetScaleOffsets(ent,plTable.rgmOffsetTable,sbone,diff,plTable.rgmPosLocks,plTable.rgmScaleLocks,axis.scalechildren,{b=plTable.Bone,pos=npos,ang=nang},childbones)

for i=0,ent:GetPhysicsObjectCount()- 1 do
 if postable[i]&&!postable[i].dontset then
 local ent=!plTable.PropRagdoll&&ent||ent.rgmPRidtoent[i]
local boneid=!plTable.PropRagdoll&&i||0
 local obj=ent:GetPhysicsObjectNum(boneid)

obj:EnableMotion(true)
obj:Wake()
rgmSetPos(obj,postable[i].pos)
obj:SetAngles(postable[i].ang)
obj:EnableMotion(false)
obj:Wake()
end

 if postable[i]&&postable[i].locked&&ConstrainedAllowed:GetBool()then
 for lockent,bones in pairs(postable[i].locked)do
 for j=0,lockent:GetPhysicsObjectCount()- 1 do
 if bones[j]then
 local obj=lockent:GetPhysicsObjectNum(j)

obj:EnableMotion(true)
obj:Wake()
rgmSetPos(obj,bones[j].pos,plTable)
rgmSetAngles(obj,bones[j].ang,plTable)
obj:EnableMotion(false)
obj:Wake()
end
 end
 end
 end
 end
 end
end

local function rgmUpdateConstrainedEnts(pl,plTable,ent)
if!plTable.rgmEntLocks then return end

 for lent,lockeddata in pairs(plTable.rgmEntLocks)do
 if!lockeddata then continue end
 if ent.rgmPRenttoid then
 if!ent.rgmPRenttoid[lent]then continue end
 else
 if ent~=lent then continue end
 end

 local lockents={}
for lockent,_ in pairs(lockeddata)do
 table.insert(lockents,lockent)
end

 NetStarter.rgmLockConstrainedResponse()
net.WriteBool(true)
net.WriteUInt(#lockents,14)
for _,lockent in ipairs(lockents)do
 net.WriteEntity(lockent)
end
 net.Send(pl)
end
end

local function rgmUpdateLists(pl,ent,children,physchildren)
local plTable=RAGDOLLMOVER[pl]
NetStarter.rgmUpdateLists()
net.WriteBool(plTable.PropRagdoll)
if plTable.PropRagdoll then
 local rgment=plTable.Entity
 local count=#rgment.rgmPRidtoent+1

 net.WriteUInt(count,13)

for id,entp in pairs(rgment.rgmPRidtoent)do
 net.WriteEntity(entp)
net.WriteUInt(id,13)

net.WriteBool(entp.rgmPRparent&&true||false)
if entp.rgmPRparent then
 net.WriteUInt(entp.rgmPRparent,13)
end

 if entp==ent then
 net.WriteUInt(0,13)
continue
 end

 local entchildren=rgmFindEntityChildren(entp)
net.WriteUInt(#entchildren,13)

for k,v in ipairs(entchildren)do
 net.WriteEntity(v)
end
 end
 end

 net.WriteEntity(ent)

net.WriteUInt(#children,13)
for k,v in ipairs(children)do
 net.WriteEntity(v)
end

 net.WriteUInt(#physchildren,13)
for _,ent in ipairs(physchildren)do
 net.WriteEntity(ent)
end
 net.Send(pl)

rgmUpdateConstrainedEnts(pl,plTable,ent)
end

local function rgmUpdateEntInfo(pl,ent,physchildren)
NetStarter.rgmUpdateEntInfo()
net.WriteEntity(ent)

net.WriteUInt(#physchildren,13)
for _,ent in ipairs(physchildren)do
 net.WriteEntity(ent)
end
 net.Send(pl)

rgmUpdateConstrainedEnts(pl,RAGDOLLMOVER[pl],ent)
end

local function rgmSetLocks(plTable,entity,data)
data=data||{}
plTable.rgmPosLocks=plTable.rgmPosLocks||{}
plTable.rgmAngLocks=plTable.rgmAngLocks||{}
plTable.rgmScaleLocks=plTable.rgmScaleLocks||{}
plTable.rgmBoneLocks=plTable.rgmBoneLocks||{}
plTable.rgmEntLocks=plTable.rgmEntLocks||{}


plTable.rgmPosLocks[entity]=plTable.rgmPosLocks[entity]||data.rgmPosLocks||{}
plTable.rgmAngLocks[entity]=plTable.rgmAngLocks[entity]||data.rgmAngLocks||{}
plTable.rgmScaleLocks[entity]=plTable.rgmScaleLocks[entity]||data.rgmScaleLocks||{}
plTable.rgmBoneLocks[entity]=plTable.rgmBoneLocks[entity]||data.rgmBoneLocks||{}
plTable.rgmEntLocks[entity]=plTable.rgmEntLocks[entity]||data.rgmEntLocks||{}

entity:CallOnRemove("rgmRemoveLocks",function(ent)
plTable.rgmPosLocks[ent]=nil
 plTable.rgmAngLocks[ent]=nil
 plTable.rgmScaleLocks[ent]=nil
 plTable.rgmBoneLocks[ent]=nil
 plTable.rgmEntLocks[ent]=nil
 end)
end

local function rgmResetLocks(plTable,entity)
if entity.rgmPRidtoent then
 for id,ent in pairs(entity.rgmPRidtoent)do
 plTable.rgmPosLocks[ent]={}
plTable.rgmAngLocks[ent]={}
plTable.rgmScaleLocks[ent]={}
plTable.rgmBoneLocks[ent]={}
plTable.rgmEntLocks[ent]={}
end
 else
 plTable.rgmPosLocks[entity]={}
plTable.rgmAngLocks[entity]={}
plTable.rgmScaleLocks[entity]={}
plTable.rgmBoneLocks[entity]={}
plTable.rgmEntLocks[entity]={}
end
end

local function rgmResetAllLocks(plTable,entity)
plTable.rgmPosLocks={}
plTable.rgmAngLocks={}
plTable.rgmScaleLocks={}
plTable.rgmBoneLocks={}
plTable.rgmEntLocks={}

rgmResetLocks(plTable,entity)

end


local function deserializePhysBones(poseData,ent)
if ent.rgmPRenttoid then
 for physbone,_ in pairs(poseData)do
 if ent.rgmPRenttoid[ent]~=physbone then continue end
 poseData[physbone]=ent:GetPhysicsObjectNum(0)
end
 else
 for physbone,_ in pairs(poseData)do
 poseData[physbone]=ent:GetPhysicsObjectNum(physbone)
end
 end
end


local function deserializeConstraints(entLockData,entity,newEnts)
local newLockData={}

if!newEnts then
 for lockent,lockinfo in pairs(entLockData)do
 local infoent=lockinfo.ent&&lockinfo.ent||entity
 newLockData[Entity(lockent)]={id=lockinfo.id,ent=infoent}
end
 else
 for lockent,lockinfo in pairs(entLockData)do
 local infoent=lockinfo.ent&&newEnts[lockinfo.ent]||entity
 local key=lockent
 if isentity(lockent)&&IsValid(lockent)then
 key=lockent:EntIndex()
end
 if newEnts[key]then
 newLockData[newEnts[key]]={id=lockinfo.id,ent=infoent}
end
 end
 end

 return newLockData
end

local function deserializeLockTo(boneLockData,entity)
for boneId,lockinfo in pairs(boneLockData)do
 boneLockData[boneId]={id=lockinfo.id,ent=entity}
end
end

local function serializeConstraints(entLockData)
local newLockData={}
for lockent,lockinfo in pairs(entLockData)do
 local index=lockent:EntIndex()
newLockData[index]=table.Copy(lockinfo)
newLockData[index].ent=newLockData[index].ent:EntIndex()
end
 return newLockData
end

local function serializePhysBones(poseData)
for physIndex,_ in pairs(poseData)do
 poseData[physIndex]=physIndex
 end
end

local function getDupeData(plTable,ent)
local data={
rgmPosLocks=plTable.rgmPosLocks&&table.Copy(plTable.rgmPosLocks[ent])||{},
rgmAngLocks=plTable.rgmAngLocks&&table.Copy(plTable.rgmAngLocks[ent])||{},
rgmScaleLocks=plTable.rgmScaleLocks&&table.Copy(plTable.rgmScaleLocks[ent])||{},
rgmBoneLocks=plTable.rgmBoneLocks&&table.Copy(plTable.rgmBoneLocks[ent])||{},
rgmEntLocks=plTable.rgmEntLocks&&table.Copy(plTable.rgmEntLocks[ent])||{},
}
serializePhysBones(data.rgmPosLocks)
serializePhysBones(data.rgmAngLocks)
data.rgmEntLocks=serializeConstraints(data.rgmEntLocks)
return data
end

local function rgmDupeLocks(pl,ent,data,fromtool)


if!fromtool then
 local rgmOldPostEntityPaste=ent.PostEntityPaste

 ent.PostEntityPaste=function(self,pl,ent,crtEnts)
if rgmOldPostEntityPaste then
 rgmOldPostEntityPaste(ent,pl,ent,crtEnts)
end

 deserializePhysBones(data.rgmPosLocks,ent)
deserializePhysBones(data.rgmAngLocks,ent)
deserializeLockTo(data.rgmBoneLocks,ent)
data.rgmEntLocks=deserializeConstraints(data.rgmEntLocks,ent,crtEnts)




timer.Simple(0.1,function()
if RAGDOLLMOVER[pl]then
 rgmSetLocks(RAGDOLLMOVER[pl],ent,data)
end
 end)

duplicator.ClearEntityModifier(ent,RGM_LOCKS_DUPE_KEY)
duplicator.StoreEntityModifier(ent,RGM_LOCKS_DUPE_KEY,data)
end
 else
 duplicator.ClearEntityModifier(ent,RGM_LOCKS_DUPE_KEY)
duplicator.StoreEntityModifier(ent,RGM_LOCKS_DUPE_KEY,data)
end
end

local function rgmDeserializeLocks(pl,ent,data)
data=table.Copy(data)
deserializePhysBones(data.rgmPosLocks,ent)
deserializePhysBones(data.rgmAngLocks,ent)
deserializeLockTo(data.rgmBoneLocks,ent)
data.rgmEntLocks=deserializeConstraints(data.rgmEntLocks,ent)
rgmSetLocks(RAGDOLLMOVER[pl],ent,data)
end


local resetLocksCommand




















































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































concommand.Add("ragdollmover_resetroot",function(pl)
do
 NetStarter.rgmDedicatedResetRoot()
net.SendToServer()















end
end,nil,"Toggles selection between the root physics bone and the last selected bone")

local function spawnAxis(pl,tool,plTable)
local axis=ents.Create("rgm_axis")
axis:SetPos(pl:EyePos())
axis.Owner=pl
 axis:Spawn()
axis.localpos=tool:GetClientNumber("localpos",0)~=0
 axis.localang=tool:GetClientNumber("localang",1)~=0
 axis.localoffset=tool:GetClientNumber("localoffset",1)~=0
 axis.relativerotate=tool:GetClientNumber("relativerotate",0)~=0
 axis.scalechildren=tool:GetClientNumber("scalechildren",0)~=0
 axis.smovechildren=tool:GetClientNumber("smovechildren",0)~=0
 axis.scalerelativemove=tool:GetClientNumber("scalerelativemove",0)~=0
 axis.GizmoAng=angle_zero
 plTable.Axis=axis

 plTable.updaterate=tool:GetClientNumber("updaterate",0.01)
plTable.unfreeze=tool:GetClientNumber("unfreeze",0)
plTable.snapenable=tool:GetClientNumber("snapenable",0)
plTable.snapamount=tool:GetClientNumber("snapamount",30)
plTable.physmove=tool:GetClientNumber("physmove",0)
plTable.always_use_pl_view=tool:GetClientNumber("always_use_pl_view",0)

RAGDOLLMOVER.Sync(pl,"Axis","always_use_pl_view")
end

concommand.Add("ragdollmover_resetgizmo",function(pl)
do return end










end,nil,"Respawn the gizmo. Mostly used for development")

concommand.Add("ragdollmover_resetlocks",function(pl)
do
 NetStarter.rgmDedicatedResetLocks()
net.WriteBool(false)
net.Send(pl)


end
end,nil,"Reset locks for the selected entity")

concommand.Add("ragdollmover_resetalllocks",function(pl)
do
 NetStarter.rgmDedicatedResetLocks()
net.WriteBool(true)
net.Send(pl)


end
end,nil,"Reset all locks for every entity")

function TOOL:Deploy()


















end


function TOOL:Holster()












do

 gui.EnableScreenClicker(false)
end
end

local ValidEntities={
prop_ragdoll=true,
prop_physics=true,
prop_effect=true
}

local function EntityFilter(ent,tool)
local isBrush=CheckBrush(ent)
local isEntityFilterDisabled=tool:GetClientNumber("disablefilter")~=0
 local isBrushFilterDisabled=tool:GetClientNumber("disablebrushfilter")~=0
 local canSelectEntity=!isBrush&&((ValidEntities[ent:GetClass()])||(isEntityFilterDisabled&&!ent:IsWorld()))
local canSelectBrush=isBrushFilterDisabled&&isBrush
 return canSelectEntity||canSelectBrush
end

local function CanXRaySelect(tool,pl)
if!tool:GetClientBool("xray")then
 return false
 end
 local hasAccess=true

 if!game.SinglePlayer()then
 hasAccess=rgm.CheckPrivilege(pl,"ragdollmover_xray")
end

 return hasAccess
end

function TOOL:LeftClick()
local pl=self:GetOwner()
local plTable=RAGDOLLMOVER[pl]
local plviewent=plTable.always_use_pl_view==1&&pl||nil
 local eyepos,eyeang=rgm.EyePosAng(pl,plviewent)
local op=self:GetOperation()
local tr=util.TraceLine({
start=eyepos,
endpos=eyepos+eyeang:Forward()*16384,
filter={pl,pl:GetViewEntity()},
ignoreworld=CanXRaySelect(self,pl)&&op~=1
})

plTable.FirstView=pl:GetViewEntity()

if op==1 then








































 self:SetOperation(0)
return true

 end

 do return false end




































































































































































end

function TOOL:RightClick()
local pl=self:GetOwner()
local eyepos,eyeang=rgm.EyePosAng(pl)

local plTable=RAGDOLLMOVER[pl]

if self:GetOperation()==1 then
























































 self:SetOperation(0)
return true

 end

 return false
end

function TOOL:Reload()
do return false end







end


function TOOL:Think()














































































































































































































































































end


 do

TOOL.Information={
{name="left_advselect",op=2},
{name="right_advselect",op=2},
{name="info_advselect",op=2},
{name="left_gizmomode",op=1},
{name="right_gizmomode",op=1},
{name="reload_gizmomode",op=1},
{name="left_default",op=0},
{name="info_default",op=0},
{name="info_defadvselect",op=0},
{name="reload_default",op=0},
}

local RGM_NOTIFY={
[BONELOCK_FAILED]=true,
[BONELOCK_SUCCESS]=false,
[BONELOCK_FAILED_NOTPHYS]=true,
[BONELOCK_FAILED_SAME]=true,
[ENTLOCK_FAILED_NONPHYS]=true,
[ENTLOCK_FAILED_NOTALLOWED]=true,
[ENTLOCK_SUCCESS]=false,
[ENTSELECT_LOCKRESPONSE]=true,
[BONE_FROZEN]=false,
[BONE_UNFROZEN]=false,
}


local pl=LocalPlayer()
if IsValid(pl)then
 if!RAGDOLLMOVER[pl]then RAGDOLLMOVER[pl]={}end
 RAGDOLLMOVER[pl].PlViewEnt=0
end

local GizmoWidth=GetConVar("ragdollmover_width")&&GetConVar("ragdollmover_width"):GetFloat()
local SkeletonDraw=GetConVar("ragdollmover_drawskeleton")&&GetConVar("ragdollmover_drawskeleton"):GetBool()
local XRaySelect=GetConVar("ragdollmover_xray_selection")&&GetConVar("ragdollmover_xray_selection"):GetBool()
local DisableMoveGizmoDraw=GetConVar("ragdollmover_disablemovinggizmo")&&GetConVar("ragdollmover_disablemovinggizmo"):GetBool()

hook.Add("rgmInit","rgmSetPlayer",function()
pl=LocalPlayer()
if!RAGDOLLMOVER[pl]then RAGDOLLMOVER[pl]={}end
 RAGDOLLMOVER[pl].PlViewEnt=0

 GizmoWidth=GetConVar("ragdollmover_width"):GetFloat()
SkeletonDraw=GetConVar("ragdollmover_drawskeleton"):GetBool()
XRaySelect=GetConVar("ragdollmover_xray_selection"):GetBool()
DisableMoveGizmoDraw=GetConVar("ragdollmover_disablemovinggizmo"):GetBool()
end)

local NodeFunctions



local ClientBoneState={
entity=NULL,
Scales={},
UpdateBoneScales=function(self)
if!IsValid(self.entity)then return end

 for i=0,self.entity:GetBoneCount()- 1 do
 self.Scales[i]=self.entity:GetManipulateBoneScale(i)
end
 end,
ResetBoneScales=function(self)
if!IsValid(self.entity)then return end

 for i=0,self.entity:GetBoneCount()- 1 do
 self.Scales[i]=VECTOR_SCALEDEF
 end
 end,
SetBoneScales=function(self,scale)
if!IsValid(self.entity)then return end

 for i=0,self.entity:GetBoneCount()- 1 do
 self.Scales[i]=scale
 end
 end,
SetBoneScale=function(self,bone,scale,recursive)
if!IsValid(self.entity)then return end

 self.Scales[bone]=scale||self.entity:GetManipulateBoneScale(bone)

local childBones=self.entity:GetChildBones(bone)
if recursive&&#childBones>0 then
 for _,cbone in ipairs(childBones)do
 self:SetBoneScale(cbone,scale,true)
end
 end
 end,
SetEntity=function(self,newEntity)
self.entity=newEntity
 self:UpdateBoneScales()
end
}

do

 local ConVars={
"ragdollmover_localpos",
"ragdollmover_localang",
"ragdollmover_localoffset",
"ragdollmover_relativerotate",
"ragdollmover_scalechildren",
"ragdollmover_smovechildren",
"ragdollmover_scalerelativemove",
"ragdollmover_scale",
"ragdollmover_updaterate",
"ragdollmover_unfreeze",
"ragdollmover_snapenable",
"ragdollmover_snapamount",
"ragdollmover_physmove",
"ragdollmover_always_use_pl_view"
}

for k,v in ipairs(ConVars)do

 cvars.AddChangeCallback(v,function(convar,old,new)
NetStarter.rgmUpdateCCVar()
net.WriteUInt(k,4)
net.SendToServer()
if k==8 then
 if!pl||!RAGDOLLMOVER[pl]||!IsValid(RAGDOLLMOVER[pl].Axis)then return end
 RAGDOLLMOVER[pl].Axis.scale=tonumber(new)
RAGDOLLMOVER[pl].Axis:CalculateGizmo()
elseif k==14 then
 if!IsValid(pl)||!RAGDOLLMOVER[pl]then return end
 RAGDOLLMOVER[pl].always_use_pl_view=tonumber(new)
end
 end)

end

end

cvars.AddChangeCallback("ragdollmover_width",function(convar,old,new)
GizmoWidth=tonumber(new)
end)

cvars.AddChangeCallback("ragdollmover_drawskeleton",function(convar,old,new)
SkeletonDraw=tonumber(new)~=0
end)

cvars.AddChangeCallback("ragdollmover_xray_selection",function(convar,old,new)
XRaySelect=tobool(new)
end)

cvars.AddChangeCallback("ragdollmover_disablemovinggizmo",function(convar,old,new)
DisableMoveGizmoDraw=tobool(new)
end)


cvars.AddChangeCallback("ragdollmover_fulldisc",function(convar,old,new)
if!pl||!RAGDOLLMOVER[pl]||!IsValid(RAGDOLLMOVER[pl].Axis)then return end
 RAGDOLLMOVER[pl].Axis.fulldisc=tonumber(new)~=0
end)

local BONE_PHYSICAL=1
local BONE_NONPHYSICAL=2
local BONE_PROCEDURAL=3
local BONE_PARENTED=4

local function GetRecursiveBones(ent,boneid,tab,depth)
for k,v in ipairs(ent:GetChildBones(boneid))do
 local bone={id=v,Type=BONE_NONPHYSICAL,parent=boneid,depth=depth+1}

if ent:BoneHasFlag(v,4)then
 bone.Type=BONE_PROCEDURAL
 end

 tab[#tab+1]=bone
 GetRecursiveBones(ent,v,tab,bone.depth)
end
end

local function GetRecursiveBonesExclusive(ent,boneid,lastvalidbone,tab,physcheck,isphys,depth)
for k,v in ipairs(ent:GetChildBones(boneid))do
 local bone={id=v,Type=BONE_NONPHYSICAL,parent=lastvalidbone,depth=depth+1}
local newlastvalid=lastvalidbone

 if ent:BoneHasFlag(v,4)then
 bone.Type=BONE_PROCEDURAL
 end
 if physcheck[v]then
 bone.Type=BONE_PHYSICAL
 end

 if(isphys&&bone.Type==BONE_PHYSICAL)||(!isphys&&bone.Type~=BONE_PHYSICAL)then
 newlastvalid=v
 tab[#tab+1]=bone
 end

 GetRecursiveBonesExclusive(ent,v,newlastvalid,tab,physcheck,isphys,bone.depth)
end
end

local function GetRecursiveEntities(ents,parentid,parentent,tab,depth)
for ent,data in pairs(ents)do
 if data.parent==parentid then
 local entdata={ent=ent,id=data.id,parent=parentent,depth=depth+1}

tab[#tab+1]=entdata
 GetRecursiveEntities(ents,entdata.id,ent,tab,entdata.depth)
end
 end
end

local function GetModelName(ent)
local name=ent:GetModel()
local splitname=string.Split(name,"/")
return splitname[#splitname]
end

local function rgmSendBonePos(pl,ent,boneid)
if!pl then pl=LocalPlayer()end
 if!RAGDOLLMOVER[pl]then return end
 local plTable=RAGDOLLMOVER[pl]

local gizmopos,gizmoang,gizmoppos,gizmopang
 local axis=plTable.Axis
 if IsValid(ent)&&IsValid(axis)&&boneid&&ent:GetBoneMatrix(boneid)then
 local pos,ang

 local matrix=ent:GetBoneMatrix(boneid)
local scale=ent:GetManipulateBoneScale(boneid)
scale=Vector(1/ scale.x,1/ scale.y,1/ scale.z)
matrix:Scale(scale)
pos=matrix:GetTranslation()
ang=matrix:GetAngles()

gizmopos=pos
 gizmoang=ang

 if ent:GetClass()=="ent_advbonemerge"&&ent.AdvBone_BoneInfo then
 local advbones=ent.AdvBone_BoneInfo
 local parent=ent:GetParent()
if parent.AttachedEntity then parent=parent.AttachedEntity end
 if IsValid(parent)&&advbones[boneid].parent&&advbones[boneid].parent~=""then
 gizmoppos=pos
 gizmopang=ang
 local manang=ent:GetManipulateBoneAngles(boneid)*1
 _,gizmopang=LocalToWorld(vector_origin,Angle(0,0,-manang[3]),vector_origin,gizmopang)
_,gizmopang=LocalToWorld(vector_origin,Angle(-manang[1],0,0),vector_origin,gizmopang)
_,gizmopang=LocalToWorld(vector_origin,Angle(0,-manang[2],0),vector_origin,gizmopang)

_,gizmoang=LocalToWorld(vector_origin,Angle(0,0,-manang[3]),vector_origin,gizmoang)
_,gizmoang=LocalToWorld(vector_origin,Angle(-manang[1],0,0),vector_origin,gizmoang)
_,gizmoang=LocalToWorld(vector_origin,Angle(0,-manang[2],0),vector_origin,gizmoang)
else
 if ent:GetBoneParent(boneid)~=-1 then
 local matrix=ent:GetBoneMatrix(ent:GetBoneParent(boneid))
local scale=ent:GetManipulateBoneScale(boneid)
scale=Vector(1/ scale.x,1/ scale.y,1/ scale.z)
matrix:Scale(scale)
gizmoppos=matrix:GetTranslation()
gizmopang=matrix:GetAngles()
else
 gizmoppos=parent:GetPos()
gizmopang=parent:GetAngles()
end
 end
 elseif ent:GetBoneParent(boneid)~=-1 then
 local matrix=ent:GetBoneMatrix(ent:GetBoneParent(boneid))
local scale=ent:GetManipulateBoneScale(boneid)
scale=Vector(1/ scale.x,1/ scale.y,1/ scale.z)
matrix:Scale(scale)
gizmoppos=matrix:GetTranslation()
gizmopang=matrix:GetAngles()
else
 gizmoppos=ent:GetPos()
gizmopang=ent:GetAngles()
end

 else
 gizmopos=vector_origin
 gizmoang=angle_zero
 gizmoppos=vector_origin
 gizmopang=angle_zero
 end

 local childbones={}
local count=1
 local function RecursiveGrabChildBones(b,tab,ent)
for k,bone in ipairs(ent:GetChildBones(b))do
 tab[count]={}
tab[count].id=bone
 tab[count].parent=b
 local matrix=ent:GetBoneMatrix(bone)
local bonepos=matrix:GetTranslation()
local boneang=matrix:GetAngles()
tab[count].pos,tab[count].ang=bonepos,boneang
 count=count+1
 RecursiveGrabChildBones(bone,tab,ent)
end
 end

 if ent:GetChildBones(boneid)then
 RecursiveGrabChildBones(boneid,childbones,ent)
end

 NetStarter.rgmSendBonePos()
net.WriteVector(gizmopos)
net.WriteAngle(gizmoang)
net.WriteVector(gizmoppos)
net.WriteAngle(gizmopang)

net.WriteUInt(#childbones,10)
for _,data in ipairs(childbones)do
 net.WriteUInt(data.id,10)
net.WriteUInt(data.parent,10)
net.WriteVector(data.pos)
net.WriteAngle(data.ang)
end
 net.SendToServer()
end

local function RGMPrepareOffsets()
if!pl||!RAGDOLLMOVER[pl]||!IsValid(RAGDOLLMOVER[pl].Entity)||RAGDOLLMOVER[pl].Entity:GetClass()~="prop_ragdoll"then return end
 NetStarter.rgmPrepareOffsets()
net.SendToServer()
end

local function RGMClearOffsets()
if!pl||!RAGDOLLMOVER[pl]||!IsValid(RAGDOLLMOVER[pl].Entity)||RAGDOLLMOVER[pl].Entity:GetClass()~="prop_ragdoll"then return end
 NetStarter.rgmClearOffsets()
net.SendToServer()
end

local function CCheckBox(cpanel,text,cvar)
local CB=vgui.Create("DCheckBoxLabel",cpanel)
CB:SetText(text)
CB:SetConVar(cvar)
CB:SetDark(true)
cpanel:AddItem(CB)
return CB
end
local function CNumSlider(cpanel,text,cvar,min,max,dec)
local SL=vgui.Create("DNumSlider",cpanel)
SL:SetText(text)
SL:SetDecimals(dec)
SL:SetMinMax(min,max)
SL:SetConVar(cvar)
SL:SetDark(true)

cpanel:AddItem(SL)
return SL
end

local ManipSliderUpdating=false

local function CManipSlider(cpanel,text,mode,axis,min,max,dec,textentry)
local slider=vgui.Create("DNumSlider",cpanel)
local round=math.Round
 slider:SetText(text)
slider:SetDecimals(dec)
slider:SetMinMax(min,max)
slider:SetDark(true)
slider:SetValue(0)
if mode==3 then
 slider:SetDefaultValue(1)
else
 slider:SetDefaultValue(0)
end

 local scratchpressold,textareafocusold,sliderpressold,knobpressold=slider.Scratch.OnMousePressed,slider.TextArea.OnGetFocus,slider.Slider.OnMousePressed,slider.Slider.Knob.OnMousePressed

 slider.Scratch.OnMousePressed=function(self,mc)
RGMPrepareOffsets()
scratchpressold(self,mc)
end

 slider.TextArea.OnGetFocus=function(self)
RGMPrepareOffsets()
textareafocusold(self)
end

 slider.Slider.OnMousePressed=function(self,mc)
RGMPrepareOffsets()
sliderpressold(self,mc)
end

 slider.Slider.Knob.OnMousePressed=function(self,mc)
RGMPrepareOffsets()
knobpressold(self,mc)
end

 local scratchreleaseold,textarealosefocusold,sliderreleaseold,knobreleaseold=slider.Scratch.OnMouseReleased,slider.TextArea.OnLoseFocus,slider.Slider.OnMouseReleased,slider.Slider.Knob.OnMouseReleased

 slider.Scratch.OnMouseReleased=function(self,mc)
scratchreleaseold(self,mc)
RGMClearOffsets()
end

 slider.TextArea.OnLoseFocus=function(self)
textarealosefocusold(self)
RGMClearOffsets()
end

 slider.Slider.OnMouseReleased=function(self,mc)
sliderreleaseold(self,mc)
RGMClearOffsets()
end

 slider.Slider.Knob.OnMouseReleased=function(self,mc)
knobreleaseold(self,mc)
RGMClearOffsets()
end

 function slider:OnValueChanged(value)
if ManipSliderUpdating then return end
 ManipSliderUpdating=true

 if mode==3&&value==0 then value=0.01 end

 ClientBoneState:UpdateBoneScales()
NetStarter.rgmAdjustBone()
net.WriteInt(mode,3)
net.WriteInt(axis,3)
net.WriteFloat(value)
net.SendToServer()

textentry:SetValue(round(textentry.Sliders[1]:GetValue(),2).. " ".. round(textentry.Sliders[2]:GetValue(),2).. " ".. round(textentry.Sliders[3]:GetValue(),2))
ManipSliderUpdating=false
 end

 cpanel:AddItem(slider)

return slider
end
local function RGMResetCurBone(mode)
mode=mode||0
 if!RAGDOLLMOVER[pl]||!RAGDOLLMOVER[pl].Entity then return end
 local ent,id=RAGDOLLMOVER[pl].Entity,RAGDOLLMOVER[pl].Bone

 if!IsValid(ent)then return end
 if mode==3 then ClientBoneState:SetBoneScale(id,VECTOR_SCALEDEF)end
 NodeFunctions[1+mode](ent,id)
end
local modeToString={
"tool.ragdollmover.resetpos",
"tool.ragdollmover.resetrot",
"tool.ragdollmover.resetscale",
}
local function CManipEntry(cpanel,mode)
local parent=vgui.Create("Panel",cpanel)
parent:SetTall(20)
local entry=vgui.Create("DTextEntry",parent)
entry:SetValue("0 0 0")
entry:SetUpdateOnType(true)
entry.OnValueChange=function(self,value)
if ManipSliderUpdating then return end
 ManipSliderUpdating=true

 local values=string.Explode(" ",value)
for i=1,3 do
 if values[i]&&tonumber(values[i])&&IsValid(entry.Sliders[i])then
 entry.Sliders[i]:SetValue(tonumber(values[i]))

if mode==3&&tonumber(values[i])==0 then values[i]=0.01 end

 NetStarter.rgmAdjustBone()
net.WriteInt(mode,3)
net.WriteInt(i,3)
net.WriteFloat(tonumber(values[i]))
net.SendToServer()
end
 end
 ManipSliderUpdating=false
 end

 local textfocusold=entry.OnGetFocus

 entry.OnGetFocus=function(self)
textfocusold(self)
RGMPrepareOffsets()
end

 local textlosefocusold=entry.OnLoseFocus

 entry.OnLoseFocus=function(self)
textlosefocusold(self)
RGMClearOffsets()
end

 entry.Phys=false
 entry.SetVisible=function(self,state,isPhys)

entry.Phys=isPhys
 end

 local butt=vgui.Create("DButton",parent)
butt:SetText(Format("%s %s",language.GetPhrase("#tool.ragdollmover.resetmenu"),language.GetPhrase(modeToString[mode])))

butt.DoClick=function()
RGMResetCurBone(mode)
end

 parent.PerformLayout=function(self)

local buttonWidth=entry.Phys&&0||0.6

 entry:SetPos(0,0)
entry:SetSize(parent:GetWide()*buttonWidth,20)

butt:SetPos(parent:GetWide()*buttonWidth,0)
butt:SetSize(parent:GetWide()*(1 - buttonWidth),20)
end

 entry.Sliders={}
cpanel:AddItem(parent)
return entry,butt
end
local function CGizmoSlider(cpanel,text,axis,min,max,dec)
local slider=vgui.Create("DNumSlider",cpanel)
slider:SetText(text)
slider:SetDecimals(dec)
slider:SetMinMax(min,max)
slider:SetDark(true)
slider:SetValue(0)
slider:SetDefaultValue(0)

function slider:SetValue(val)
if self:GetValue()==val then return end

 self.Scratch:SetValue(val)

self:ValueChanged(self:GetValue())
end

 function slider:ValueChanged(val)
if self.TextArea!=vgui.GetKeyboardFocus()then
 self.TextArea:SetValue(self.Scratch:GetTextValue())
end

 self.Slider:SetSlideX(self.Scratch:GetFraction())

self:OnValueChanged(val)
self:SetCookie("slider_val",val)
end

 function slider:OnValueChanged(value)
NetStarter.rgmGizmoOffset()
net.WriteUInt(axis,2)
net.WriteFloat(value)
net.SendToServer()
end

 cpanel:AddItem(slider)
return slider
end
local function CButton(cpanel,text,func,arg)
local butt=vgui.Create("DButton",cpanel)
butt:SetText(text)
function butt:DoClick()
func(arg)
end
 cpanel:AddItem(butt)
return butt
end
local function CCol(cpanel,text,notexpanded)
local cat=vgui.Create("DCollapsibleCategory",cpanel)
cat:SetExpanded(1)
cat:SetLabel(text)
cpanel:AddItem(cat)
local col=vgui.Create("DPanelList")
col:SetAutoSize(true)
col:SetSpacing(5)
col:EnableHorizontal(false)
col:EnableVerticalScrollbar(true)
col.Paint=function()
surface.DrawRect(0,0,500,500)
end
 cat:SetContents(col)
cat:SetExpanded(!notexpanded)
col:DockMargin(0,4,0,0)
return col,cat
end
local function CBinder(cpanel)
local parent=vgui.Create("Panel",cpanel)
cpanel:AddItem(parent)

local bindrot=vgui.Create("DBinder",parent)
bindrot.Label=vgui.Create("DLabel",parent)
bindrot:SetConVar("ragdollmover_rotatebutton")
bindrot:SetSize(100,50)

bindrot.Label:SetText("#tool.ragdollmover.bindrot")
bindrot.Label:SetDark(true)
bindrot.Label:SizeToContents()

function bindrot:OnChange(keycode)
net.Start("RAGDOLLMOVER_META")
net.WriteUInt(0,1)
net.WriteInt(keycode,8)
net.SendToServer()
end

 local bindsc=vgui.Create("DBinder",parent)
bindsc.Label=vgui.Create("DLabel",parent)
bindsc:SetConVar("ragdollmover_scalebutton")
bindsc:SetSize(100,50)

bindsc.Label:SetText("#tool.ragdollmover.bindscale")
bindsc.Label:SetDark(true)
bindsc.Label:SizeToContents()

function bindsc:OnChange(keycode)
net.Start("RAGDOLLMOVER_META")
net.WriteUInt(1,1)
net.WriteInt(keycode,8)
net.SendToServer()
end

 local rotw,scw=bindrot.Label:GetWide(),bindsc.Label:GetWide()

parent.PerformLayout=function()
parent:SetHeight(80)

bindrot:SetPos(parent:GetWide()/ 2 - 100 - 5 - 30*(parent:GetWide()/ 217 - 1),25)
bindrot.Label:SetPos(bindrot:GetX()+50 - rotw/ 2,0)
bindrot.Label:SetWidth(parent:GetWide()/ 2 - bindrot.Label:GetX())

bindsc:SetPos(parent:GetWide()/ 2+5+30*(parent:GetWide()/ 217 - 1),25)
bindsc.Label:SetPos(bindsc:GetX()+50 - scw/ 2,0)
bindsc.Label:SetWidth(parent:GetWide()- bindsc.Label:GetX())
end
end

local AdditionalIKs={
"ragdollmover_ik_chain_1",
"ragdollmover_ik_chain_2",
"ragdollmover_ik_chain_3",
"ragdollmover_ik_chain_4",
"ragdollmover_ik_chain_5",
"ragdollmover_ik_chain_6"
}

local function RGMSelectAllIK()
local ik1,ik2,ik3,ik4=GetConVar("ragdollmover_ik_leg_L"):GetBool(),GetConVar("ragdollmover_ik_leg_R"):GetBool(),GetConVar("ragdollmover_ik_hand_L"):GetBool(),GetConVar("ragdollmover_ik_hand_R"):GetBool()

if ik1&&ik2&&ik3&&ik4 then
 RunConsoleCommand("ragdollmover_ik_hand_L",0)
RunConsoleCommand("ragdollmover_ik_hand_R",0)
RunConsoleCommand("ragdollmover_ik_leg_L",0)
RunConsoleCommand("ragdollmover_ik_leg_R",0)
else
 RunConsoleCommand("ragdollmover_ik_hand_L",1)
RunConsoleCommand("ragdollmover_ik_hand_R",1)
RunConsoleCommand("ragdollmover_ik_leg_L",1)
RunConsoleCommand("ragdollmover_ik_leg_R",1)
end
end

local function CBAdditionalIKs(cpanel,text)
local butt=vgui.Create("DButton",cpanel)
butt:SetText(text)
function butt:DoClick()
local menu=DermaMenu(false,cpanel)
local panel=vgui.Create("Panel")
panel:SetSize(100,125)
panel.iks={}

for i=1,6 do
 panel.iks[i]=vgui.Create("DCheckBoxLabel",panel)
panel.iks[i]:SetText(language.GetPhrase("tool.ragdollmover.ikchain").. " "..i)
panel.iks[i]:SetDark(true)
panel.iks[i]:SetConVar(AdditionalIKs[i])
panel.iks[i]:SetSize(90,15)
panel.iks[i]:SetPos(5,5+20*(i - 1))
end

 menu:AddPanel(panel)
menu:Open()
end
 cpanel:AddItem(butt)

return butt
end

local function RGMResetGizmo()
if!RAGDOLLMOVER[pl]then return end
 NetStarter.rgmResetGizmo()
net.SendToServer()
end

concommand.Add("ragdollmover_resetoffset",RGMResetGizmo,nil,"Reset the gizmo offset")

local function RGMGizmoMode()
if!RAGDOLLMOVER[pl]then return end
 NetStarter.rgmOperationSwitch()
net.WriteUInt(1,2)
net.SendToServer()
end

local function RGMResetAllBones()
if!RAGDOLLMOVER[pl]||!RAGDOLLMOVER[pl].Entity then return end

 ClientBoneState:ResetBoneScales()
NetStarter.rgmResetAllBones()
net.WriteEntity(RAGDOLLMOVER[pl].Entity)
net.SendToServer()
end

local function AddHBar(self)
self.HBar=vgui.Create("DVScrollBar")

self.HBar.btnUp.Paint=function(panel,w,h)derma.SkinHook("Paint","ButtonLeft",panel,w,h)end
 self.HBar.btnDown.Paint=function(panel,w,h)derma.SkinHook("Paint","ButtonRight",panel,w,h)end

 self.PanelWidth=100
 self.LastWidth=1

 self.HBar.SetScroll=function(self,scrll)
if!self.Enabled then self.Scroll=0 return end

 self.Scroll=math.Clamp(scrll,0,self.CanvasSize)
self:InvalidateLayout()

local func=self:GetParent().OnHScroll
 if func then
 func(self:GetParent(),self:GetOffset())
end
 end

 self.HBar.OnMousePressed=function(self)
local x,y=self:CursorPos()
local PageSize=self.BarSize

 if x>self.btnGrip.x then
 self:SetScroll(self:GetScroll()+PageSize)
else
 self:SetScroll(self:GetScroll()- PageSize)
end
 end

 self.HBar.OnCursorMoved=function(self,x,y)
if!self.Enabled then return end
 if!self.Dragging then return end

 local x,y=self:ScreenToLocal(gui.MouseX(),0)

x=x - self.btnUp:GetWide()
x=x - self.HoldPos

 local BtnHeight=self:GetTall()
if self:GetHideButtons()then BtnHeight=0 end

 local TrackSize=self:GetWide()- BtnHeight*2 - self.btnGrip:GetWide()

x=x/ TrackSize

 self:SetScroll(x*self.CanvasSize)
end

 self.HBar.Grip=function(self)
if!self.Enabled then return end
 if self.BarSize==0 then return end

 self:MouseCapture(true)
self.Dragging=true

 local x,y=self.btnGrip:ScreenToLocal(gui.MouseX(),0)
self.HoldPos=x

 self.btnGrip.Depressed=true
 end

 self.HBar.PerformLayout=function(self)
local Tall=self:GetTall()
local BtnHeight=Tall
 if self:GetHideButtons()then BtnHeight=0 end
 local Scroll=self:GetScroll()/ self.CanvasSize
 local BarSize=math.max(self:BarScale()*(self:GetWide()-(BtnHeight*2)),10)
local Track=self:GetWide()-(BtnHeight*2)- BarSize
 Track=Track+1

 Scroll=Scroll*Track

 self.btnGrip:SetPos(BtnHeight+Scroll,0)
self.btnGrip:SetSize(BarSize,Tall)

if BtnHeight>0 then
 self.btnUp:SetPos(0,0)
self.btnUp:SetSize(BtnHeight,Tall)

self.btnDown:SetPos(self:GetWide()- BtnHeight,0)
self.btnDown:SetSize(BtnHeight,Tall)

self.btnUp:SetVisible(true)
self.btnDown:SetVisible(true)
else
 self.btnUp:SetVisible(false)
self.btnDown:SetVisible(false)
self.btnDown:SetSize(BtnHeight,Tall)
self.btnUp:SetSize(BtnHeight,Tall)
end
 end

 self.OnVScroll=function(self,iOffset)
local x=self.pnlCanvas:GetPos()
self.pnlCanvas:SetPos(x,iOffset)
end

 self.OnHScroll=function(self,iOffset)
local _,y=self.pnlCanvas:GetPos()
self.pnlCanvas:SetPos(iOffset,y)
end

 self.PerformLayoutInternal=function(self)
local HTall,VTall=self:GetTall(),self.pnlCanvas:GetTall()
local HWide,VWide=self:GetWide(),self.PanelWidth
 local XPos,YPos=0,0

 self:Rebuild()

self.VBar:SetUp(self:GetTall(),self.pnlCanvas:GetTall())
self.HBar:SetUp(self:GetWide(),self.pnlCanvas:GetWide())
YPos=self.VBar:GetOffset()
XPos=self.HBar:GetOffset()

if self.VBar.Enabled then VWide=VWide - self.VBar:GetWide()end
 if self.HBar.Enabled then HTall=HTall - self.HBar:GetTall()end

 self.pnlCanvas:SetPos(XPos,YPos)
self.pnlCanvas:SetSize(VWide,HTall)

self:Rebuild()

if HWide~=self.LastWidth then
 self.HBar:SetScroll(self.HBar:GetScroll())
end

 if VTall~=self.pnlCanvas:GetTall()then
 self.VBar:SetScroll(self.VBar:GetScroll())
end

 self.LastWidth=HWide
 end

 self.PerformLayout=function(self)
self:PerformLayoutInternal()
end

 self.UpdateWidth=function(self,newwidth)
self.PanelWidth=newwidth
 self:InvalidateLayout()
end
end

local BoneTypeSort={
{Icon="icon16/brick.png",ToolTip="#tool.ragdollmover.physbone"},
{Icon="icon16/connect.png",ToolTip="#tool.ragdollmover.nonphysbone"},
{Icon="icon16/error.png",ToolTip="#tool.ragdollmover.proceduralbone"},
}


local BonePanel,EntPanel,ConEntPanel
local EnableIKButt
local Pos1,Pos2,Pos3,Rot1,Rot2,Rot3,Scale1,Scale2,Scale3,Entry1,Entry2,Entry3
local Gizmo1,Gizmo2,Gizmo3
local nodes,entnodes,conentnodes
local HoveredBone,HoveredEntBone,HoveredEnt
local Col4
local LockMode,LockTo=false,{id=nil,ent=nil}
local IsPropRagdoll,TreeEntities=false,{}
local ScaleLocks={}
local ResetMode,RecalculateColors=false,false

cvars.AddChangeCallback("ragdollmover_ik_hand_L",function(convar,old,new)
if!IsValid(EnableIKButt)then return end

 if tobool(new)&&GetConVar("ragdollmover_ik_hand_R"):GetBool()&&GetConVar("ragdollmover_ik_leg_L"):GetBool()&&GetConVar("ragdollmover_ik_leg_R"):GetBool()then
 EnableIKButt:SetText("#tool.ragdollmover.ikalloff")
else
 EnableIKButt:SetText("#tool.ragdollmover.ikallon")
end
end)

cvars.AddChangeCallback("ragdollmover_ik_hand_R",function(convar,old,new)
if!IsValid(EnableIKButt)then return end

 if tobool(new)&&GetConVar("ragdollmover_ik_hand_L"):GetBool()&&GetConVar("ragdollmover_ik_leg_L"):GetBool()&&GetConVar("ragdollmover_ik_leg_R"):GetBool()then
 EnableIKButt:SetText("#tool.ragdollmover.ikalloff")
else
 EnableIKButt:SetText("#tool.ragdollmover.ikallon")
end
end)

cvars.AddChangeCallback("ragdollmover_ik_leg_L",function(convar,old,new)
if!IsValid(EnableIKButt)then return end

 if tobool(new)&&GetConVar("ragdollmover_ik_hand_R"):GetBool()&&GetConVar("ragdollmover_ik_hand_L"):GetBool()&&GetConVar("ragdollmover_ik_leg_R"):GetBool()then
 EnableIKButt:SetText("#tool.ragdollmover.ikalloff")
else
 EnableIKButt:SetText("#tool.ragdollmover.ikallon")
end
end)

cvars.AddChangeCallback("ragdollmover_ik_leg_R",function(convar,old,new)
if!IsValid(EnableIKButt)then return end

 if tobool(new)&&GetConVar("ragdollmover_ik_hand_R"):GetBool()&&GetConVar("ragdollmover_ik_leg_L"):GetBool()&&GetConVar("ragdollmover_ik_hand_L"):GetBool()then
 EnableIKButt:SetText("#tool.ragdollmover.ikalloff")
else
 EnableIKButt:SetText("#tool.ragdollmover.ikallon")
end
end)

NetStarter={

rgmAskForPhysbones=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(1,5)
end,

rgmAskForNodeUpdatePhysics=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(2,5)
end,

rgmAskForParented=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(3,5)
end,

rgmSelectBone=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(4,5)
end,

rgmLockBone=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(5,5)
end,

rgmBoneFreezer=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(6,5)
end,

rgmLockToBone=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(7,5)
end,

rgmUnlockToBone=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(8,5)
end,

rgmLockConstrained=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(9,5)
end,

rgmUnlockConstrained=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(10,5)
end,

rgmSelectEntity=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(11,5)
end,

rgmSendBonePos=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(12,5)
end,

rgmResetGizmo=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(13,5)
end,

rgmOperationSwitch=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(14,5)
end,

rgmSetGizmoToBone=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(15,5)
end,

rgmResetAllBones=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(16,5)
end,

rgmResetAll=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(17,5)
end,

rgmResetPos=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(18,5)
end,

rgmResetAng=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(19,5)
end,

rgmResetScale=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(20,5)
end,

rgmScaleZero=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(21,5)
end,

rgmPrepareOffsets=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(22,5)
end,

rgmClearOffsets=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(23,5)
end,

rgmAdjustBone=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(24,5)
end,

rgmGizmoOffset=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(25,5)
end,

rgmUpdateCCVar=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(26,5)
end,

rgmDedicatedResetRoot=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(27,5)
end,

rgmDedicatedResetLocks=function()
net.Start("RAGDOLLMOVER")
net.WriteUInt(28,5)
end,

}

NodeFunctions={

function(ent,id)
ClientBoneState:SetBoneScale(id,VECTOR_SCALEDEF)
NetStarter.rgmResetAll()
net.WriteEntity(ent)
net.WriteUInt(id,10)
net.WriteBool(false)
net.SendToServer()
end,

function(ent,id)
NetStarter.rgmResetPos()
net.WriteEntity(ent)
net.WriteBool(false)
net.WriteUInt(id,10)
net.SendToServer()
end,

function(ent,id)
NetStarter.rgmResetAng()
net.WriteEntity(ent)
net.WriteBool(false)
net.WriteUInt(id,10)
net.SendToServer()
end,

function(ent,id)
ClientBoneState:SetBoneScale(id,VECTOR_SCALEDEF)
NetStarter.rgmResetScale()
net.WriteEntity(ent)
net.WriteBool(false)
net.WriteUInt(id,10)
net.SendToServer()
end,

function(ent,id)
ClientBoneState:SetBoneScale(id,VECTOR_SCALEDEF,true)
NetStarter.rgmResetAll()
net.WriteEntity(ent)
net.WriteUInt(id,10)
net.WriteBool(true)
net.SendToServer()
end,

function(ent,id)
NetStarter.rgmResetPos()
net.WriteEntity(ent)
net.WriteBool(true)
net.WriteUInt(id,10)
net.SendToServer()
end,

function(ent,id)
NetStarter.rgmResetAng()
net.WriteEntity(ent)
net.WriteBool(true)
net.WriteUInt(id,10)
net.SendToServer()
end,

function(ent,id)
ClientBoneState:SetBoneScale(id,VECTOR_SCALEDEF,true)
NetStarter.rgmResetScale()
net.WriteEntity(ent)
net.WriteBool(true)
net.WriteUInt(id,10)
net.SendToServer()
end,

function(ent,id)
ClientBoneState:SetBoneScale(id,vector_origin)
NetStarter.rgmScaleZero()
net.WriteEntity(ent)
net.WriteBool(false)
net.WriteUInt(id,10)
net.SendToServer()
end,

function(ent,id)
ClientBoneState:SetBoneScale(id,vector_origin,true)
NetStarter.rgmScaleZero()
net.WriteEntity(ent)
net.WriteBool(true)
net.WriteUInt(id,10)
net.SendToServer()
end,

function(ent,id)
NetStarter.rgmUnlockToBone()
net.WriteEntity(ent)
net.WriteUInt(id,10)
net.SendToServer()
end,

function(ent,id)
NetStarter.rgmLockBone()
net.WriteEntity(ent)
net.WriteUInt(0,2)
net.WriteUInt(id,10)
net.SendToServer()
end,

function(ent,id)
NetStarter.rgmLockBone()
net.WriteEntity(ent)
net.WriteUInt(1,2)
net.WriteUInt(id,10)
net.SendToServer()
end,

function(ent,id)
if LockMode==1 then
 if nodes[LockTo.ent][LockTo.id].poslock||nodes[LockTo.ent][LockTo.id].anglock then
 nodes[LockTo.ent][LockTo.id]:SetIcon("icon16/lock.png")
nodes[LockTo.ent][LockTo.id].Label:SetToolTip("#tool.ragdollmover.lockedbone")
elseif nodes[LockTo.ent][LockTo.id].scllock then
 nodes[LockTo.ent][LockTo.id]:SetIcon("icon16/lightbulb.png")
nodes[LockTo.ent][LockTo.id].Label:SetToolTip("#tool.ragdollmover.lockedscale")
else
 nodes[LockTo.ent][LockTo.id]:SetIcon(BoneTypeSort[nodes[LockTo.ent][LockTo.id].Type].Icon)
nodes[LockTo.ent][LockTo.id].Label:SetToolTip(BoneTypeSort[nodes[LockTo.ent][LockTo.id].Type].ToolTip)
end
 elseif LockMode==2 then
 conentnodes[LockTo.id]:SetIcon("icon16/brick_link.png")
conentnodes[LockTo.id].Label:SetToolTip(false)
end

 LockMode=1
 LockTo={id=id,ent=ent}

surface.PlaySound("buttons/button9.wav")
nodes[ent][id]:SetIcon("icon16/brick_add.png")
nodes[ent][id].Label:SetToolTip("#tool.ragdollmover.bonetolock")

ResetMode=false

 NetStarter.rgmOperationSwitch()
net.WriteUInt(2,2)
net.SendToServer()

gui.EnableScreenClicker(false)
end,

function(ent,id)
NetStarter.rgmLockBone()
net.WriteEntity(ent)
net.WriteUInt(2,2)
net.WriteUInt(id,10)
net.SendToServer()
end,

function(ent,id)
NetStarter.rgmBoneFreezer()
net.WriteEntity(ent)
net.WriteUInt(id,10)
net.SendToServer()
end,

function(ent,id)
local pos=ent:GetBonePosition(id)
if pos==ent:GetPos()then
 local matrix=ent:GetBoneMatrix(id)
pos=matrix:GetTranslation()
end

 NetStarter.rgmSetGizmoToBone()
net.WriteVector(pos)
net.SendToServer()
end,

function()
RGMResetGizmo()
end,

function(ent,id)
NetStarter.rgmLockBone()
net.WriteEntity(ent)
net.WriteUInt(3,2)
net.WriteUInt(id,10)
net.SendToServer()
end

}

local function SetBoneNodes(bonepanel,sortedbones)
RecalculateColors=true
 nodes={}

local width=0

 for i,entdata in ipairs(sortedbones)do
 local ent=entdata.ent
 nodes[ent]={id=entdata.id,parent=entdata.parent}

for k,v in ipairs(entdata)do
 local text1=ent:GetBoneName(v.id)

if nodes[ent].parent&&!v.parent then
 nodes[ent][v.id]=nodes[nodes[ent].parent][0]:AddNode(text1)
elseif v.parent then
 nodes[ent][v.id]=nodes[ent][v.parent]:AddNode(text1)
else
 nodes[ent][v.id]=bonepanel:AddNode(text1)
end

 nodes[ent][v.id].Type=v.Type
 nodes[ent][v.id]:SetExpanded(true)

if ScaleLocks[ent]&&ScaleLocks[ent][v.id]then
 nodes[ent][v.id]:SetIcon("icon16/lightbulb.png")
nodes[ent][v.id].Label:SetToolTip("#tool.ragdollmover.lockedscale")
nodes[ent][v.id].scllock=true
 else
 nodes[ent][v.id]:SetIcon(BoneTypeSort[v.Type].Icon)
nodes[ent][v.id].Label:SetToolTip(BoneTypeSort[v.Type].ToolTip)
end

 nodes[ent][v.id].DoClick=function()
if!LockMode then
 NetStarter.rgmSelectBone()
net.WriteEntity(ent)
net.WriteUInt(v.id,10)
net.SendToServer()
else
 if LockMode==1 then
 NetStarter.rgmLockToBone()
net.WriteEntity(ent)
net.WriteUInt(v.id,10)
net.WriteEntity(LockTo.ent)
net.WriteUInt(LockTo.id,10)
net.SendToServer()

if nodes[LockTo.ent][LockTo.id].poslock||nodes[LockTo.ent][LockTo.id].anglock then
 nodes[LockTo.ent][LockTo.id]:SetIcon("icon16/lock.png")
nodes[LockTo.ent][LockTo.id].Label:SetToolTip("#tool.ragdollmover.lockedbone")
elseif nodes[LockTo.ent][LockTo.id].scllock then
 nodes[LockTo.ent][LockTo.id]:SetIcon("icon16/lightbulb.png")
nodes[LockTo.ent][LockTo.id].Label:SetToolTip("#tool.ragdollmover.lockedscale")
else
 nodes[LockTo.ent][LockTo.id]:SetIcon(BoneTypeSort[nodes[LockTo.ent][LockTo.id].Type].Icon)
nodes[LockTo.ent][LockTo.id].Label:SetToolTip(BoneTypeSort[nodes[LockTo.ent][LockTo.id].Type].ToolTip)
end
 elseif LockMode==2 then
 NetStarter.rgmLockConstrained()
net.WriteEntity(ent)
net.WriteEntity(LockTo.id)
net.WriteBool(true)
net.WriteUInt(v.id,8)
net.SendToServer()

conentnodes[LockTo.id]:SetIcon("icon16/brick_link.png")
conentnodes[LockTo.id].Label:SetToolTip(false)
end

 LockMode=false
 LockTo={id=nil,ent=nil}

ResetMode=false

 NetStarter.rgmOperationSwitch()
net.WriteUInt(0,2)
net.SendToServer()

gui.EnableScreenClicker(false)
end

 end

 nodes[ent][v.id].DoRightClick=function()
local bonemenu=DermaMenu(false,bonepanel)
local resetmenu=bonemenu:AddSubMenu("#tool.ragdollmover.resetmenu",function()
if!IsValid(ent)then return end
 NodeFunctions[1](ent,v.id)
end)

local option=resetmenu:AddOption("#tool.ragdollmover.reset",function()
if!IsValid(ent)then return end
 NodeFunctions[1](ent,v.id)
end)
option:SetIcon("icon16/connect.png")

option=resetmenu:AddOption("#tool.ragdollmover.resetpos",function()
if!IsValid(ent)then return end
 NodeFunctions[2](ent,v.id)
end)
option:SetIcon("icon16/connect.png")

option=resetmenu:AddOption("#tool.ragdollmover.resetrot",function()
if!IsValid(ent)then return end
 NodeFunctions[3](ent,v.id)
end)
option:SetIcon("icon16/connect.png")

option=resetmenu:AddOption("#tool.ragdollmover.resetscale",function()
if!IsValid(ent)then return end
 NodeFunctions[4](ent,v.id)
end)
option:SetIcon("icon16/connect.png")

option=resetmenu:AddOption("#tool.ragdollmover.resetchildren",function()
if!IsValid(ent)then return end
 NodeFunctions[5](ent,v.id)
end)
option:SetIcon("icon16/bricks.png")

option=resetmenu:AddOption("#tool.ragdollmover.resetposchildren",function()
if!IsValid(ent)then return end
 NodeFunctions[6](ent,v.id)
end)
option:SetIcon("icon16/bricks.png")

option=resetmenu:AddOption("#tool.ragdollmover.resetrotchildren",function()
if!IsValid(ent)then return end
 NodeFunctions[7](ent,v.id)
end)
option:SetIcon("icon16/bricks.png")

option=resetmenu:AddOption("#tool.ragdollmover.resetscalechildren",function()
if!IsValid(ent)then return end
 NodeFunctions[8](ent,v.id)
end)
option:SetIcon("icon16/bricks.png")

local scalezeromenu=bonemenu:AddSubMenu("#tool.ragdollmover.scalezero",function()
if!IsValid(ent)then return end
 NodeFunctions[9](ent,v.id)
end)

option=scalezeromenu:AddOption("#tool.ragdollmover.bone",function()
if!IsValid(ent)then return end
 NodeFunctions[9](ent,v.id)
end)
option:SetIcon("icon16/connect.png")

option=scalezeromenu:AddOption("#tool.ragdollmover.bonechildren",function()
if!IsValid(ent)then return end
 NodeFunctions[10](ent,v.id)
end)
option:SetIcon("icon16/bricks.png")

bonemenu:AddSpacer()

if nodes[ent][v.id].bonelock then

 option=bonemenu:AddOption("#tool.ragdollmover.unlockbone",function()
if!IsValid(ent)then return end
 NodeFunctions[11](ent,v.id)
end)

bonemenu:AddSpacer()
elseif nodes[ent][v.id].Type==BONE_PHYSICAL&&IsValid(ent)&&(ent:GetClass()=="prop_ragdoll"||IsPropRagdoll)then

 option=bonemenu:AddOption((nodes[ent][v.id].poslock&&nodes[ent][v.id].anglock)&&"#tool.ragdollmover.unlockall"||"#tool.ragdollmover.lockall",function()
if!IsValid(ent)then return end
 NodeFunctions[19](ent,v.id)
end)
option:SetIcon((nodes[ent][v.id].poslock&&nodes[ent][v.id].anglock)&&"icon16/lock.png"||"icon16/brick.png")

option=bonemenu:AddOption(nodes[ent][v.id].poslock&&"#tool.ragdollmover.unlockpos"||"#tool.ragdollmover.lockpos",function()
if!IsValid(ent)then return end
 NodeFunctions[12](ent,v.id)
end)
option:SetIcon(nodes[ent][v.id].poslock&&"icon16/lock.png"||"icon16/brick.png")

option=bonemenu:AddOption(nodes[ent][v.id].anglock&&"#tool.ragdollmover.unlockang"||"#tool.ragdollmover.lockang",function()
if!IsValid(ent)then return end
 NodeFunctions[13](ent,v.id)
end)
option:SetIcon(nodes[ent][v.id].anglock&&"icon16/lock.png"||"icon16/brick.png")

option=bonemenu:AddOption("#tool.ragdollmover.lockbone",function()
if!IsValid(ent)then return end

 NodeFunctions[14](ent,v.id)
end)
option:SetIcon("icon16/lock.png")

bonemenu:AddSpacer()
end

 option=bonemenu:AddOption(nodes[ent][v.id].scllock&&"#tool.ragdollmover.unlockscale"||"#tool.ragdollmover.lockscale",function()
if!IsValid(ent)then return end
 NodeFunctions[15](ent,v.id)
end)
option:SetIcon(nodes[ent][v.id].scllock&&"icon16/lightbulb.png"||"icon16/connect.png")

if nodes[ent][v.id].Type==BONE_PHYSICAL&&IsValid(ent)&&(ent:GetClass()=="prop_ragdoll"||IsPropRagdoll)then
 option=bonemenu:AddOption("#tool.ragdollmover.freezebone",function()
if!IsValid(ent)then return end
 NodeFunctions[16](ent,v.id)
end)
option:SetIcon("icon16/transmit_blue.png")
end

 bonemenu:AddOption("#tool.ragdollmover.putgizmopos",function()
if!IsValid(ent)then return end
 NodeFunctions[17](ent,v.id)
end)

local x=bonepanel:LocalToScreen(5,0)

bonemenu:Open(x)
end

 nodes[ent][v.id].Label.OnCursorEntered=function()
HoveredBone=v.id
 HoveredEntBone=ent
 end

 nodes[ent][v.id].Label.OnCursorExited=function()
HoveredBone=nil
 HoveredEntBone=nil
 end

 local xsize=nodes[ent][v.id].Label:GetTextSize()
local currentwidth=xsize+((v.depth+entdata.depth - 1)*17)
if currentwidth>width then
 width=currentwidth
 end
 end
 end

 bonepanel:UpdateWidth(width+8+32+16)
end

local function RGMBuildBoneMenu(ents,selectedent,bonepanel)
bonepanel:Clear()
if!IsValid(selectedent)then return end
 local sortedbones={}
local count=0

 for ent,data in pairs(ents)do
 if!IsValid(ent)then continue end

 if!data.parent then
 local entdata={ent=ent,id=data.id,depth=1}
table.insert(sortedbones,entdata)

GetRecursiveEntities(ents,entdata.id,ent,sortedbones,entdata.depth)
end
 end

 for id,entdata in ipairs(sortedbones)do
 local ent=entdata.ent
 local num=ent:GetBoneCount()- 1
 local isBrush=CheckBrush(ent)
if isBrush then
 table.insert(entdata,{id=0,Type=BONE_PHYSICAL,depth=1})
else
 for v=0,num do
 if ent:GetBoneName(v)=="__INVALIDBONE__"then continue end
 if ent:GetBoneParent(v)==-1 then
 local bone={id=v,Type=BONE_NONPHYSICAL,depth=1}
if ent:BoneHasFlag(v,4)then
 bone.Type=BONE_PROCEDURAL
 end

 table.insert(entdata,bone)
GetRecursiveBones(ent,v,entdata,bone.depth)
end
 end
 end
 count=count+1
 end

 SetBoneNodes(bonepanel,sortedbones)

NetStarter.rgmAskForPhysbones()
net.WriteUInt(count,13)
for ent,_ in pairs(ents)do
 net.WriteEntity(ent)
end
 net.SendToServer()

for ent,_ in pairs(ents)do
 if ent:IsEffectActive(EF_BONEMERGE)||ent:GetClass()=="ent_advbonemerge"then
 NetStarter.rgmAskForParented()
net.WriteUInt(count,13)
for ent,_ in pairs(ents)do
 net.WriteEntity(ent)
end
 net.SendToServer()
break
 end
 end
end

local function ShowOnlyPhysNodes(ent,bonepanel)
bonepanel:Clear()
if!IsValid(ent)then return end
 local count=0

 for ent,data in pairs(TreeEntities)do
 count=count+1
 end

 NetStarter.rgmAskForNodeUpdatePhysics()
net.WriteBool(true)
net.WriteUInt(count,13)

for ent,_ in pairs(TreeEntities)do
 net.WriteEntity(ent)
end
 net.SendToServer()
end

local function ShowOnlyNonPhysNodes(ent,bonepanel)
bonepanel:Clear()
if!IsValid(ent)then return end
 local count=0

 for ent,data in pairs(TreeEntities)do
 count=count+1
 end

 NetStarter.rgmAskForNodeUpdatePhysics()
net.WriteBool(false)
net.WriteUInt(count,13)

for ent,_ in pairs(TreeEntities)do
 net.WriteEntity(ent)
end
 net.SendToServer()
end

local function UpdateBoneNodes(bonepanel,physids,isphys)
local sortedbones={}
local count=0

 for ent,data in pairs(TreeEntities)do
 if!IsValid(ent)then continue end

 if!data.parent then
 local entdata={ent=ent,id=data.id,depth=1}
table.insert(sortedbones,entdata)

GetRecursiveEntities(TreeEntities,entdata.id,ent,sortedbones,entdata.depth)
end
 end

 for id,entdata in ipairs(sortedbones)do
 local ent=entdata.ent

 local isBrush=CheckBrush(ent)
if isBrush then
 table.insert(entdata,{id=0,Type=BONE_PHYSICAL,depth=1})
else
 local num=ent:GetBoneCount()- 1
 for v=0,num do
 if ent:GetBoneName(v)=="__INVALIDBONE__"then continue end

 if ent:GetBoneParent(v)==-1 then
 local bone={id=v,Type=BONE_NONPHYSICAL,depth=1}
if ent:BoneHasFlag(v,4)then
 bone.Type=BONE_PROCEDURAL
 end
 if physids[ent][v]then
 bone.Type=BONE_PHYSICAL
 end

 table.insert(entdata,bone)
GetRecursiveBonesExclusive(ent,v,v,entdata,physids[ent],isphys,bone.depth)
end
 end
 end
 count=count+1
 end

 SetBoneNodes(bonepanel,sortedbones)

if isphys then
 NetStarter.rgmAskForPhysbones()
net.WriteUInt(count,13)
for ent,_ in pairs(TreeEntities)do
 net.WriteEntity(ent)
end
 net.SendToServer()
end

 for ent,_ in pairs(TreeEntities)do
 if ent:IsEffectActive(EF_BONEMERGE)then
 NetStarter.rgmAskForParented()
net.WriteUInt(count,13)
for ent,_ in pairs(TreeEntities)do
 net.WriteEntity(ent)
end
 net.SendToServer()
break
 end
 end
end

local function RGMBuildEntMenu(ents,children,entpanel)
entpanel:Clear()
local width=0

 entnodes={}

for parent,entdata in pairs(ents)do
 if!IsValid(parent)then continue end

 entnodes[parent]=entpanel:AddNode(GetModelName(parent))
entnodes[parent]:SetExpanded(true)

entnodes[parent].DoClick=function()
NetStarter.rgmSelectEntity()
net.WriteEntity(parent)
net.WriteBool(false)
net.SendToServer()
end

 entnodes[parent].Label.OnCursorEntered=function()
HoveredEnt=parent
 end

 entnodes[parent].Label.OnCursorExited=function()
HoveredEnt=nil
 end

 local xsize=entnodes[parent].Label:GetTextSize()+17
 if xsize>width then
 width=xsize
 end

 local sortchildren={depth=1}

local function RecursiveChildrenSort(ent,sorttable,depth)
for k,v in ipairs(children[parent])do
 if v:GetParent()~=ent then continue end
 table.insert(sorttable,v)
sorttable[v]={}
sorttable[v].depth=depth+1
 RecursiveChildrenSort(v,sorttable[v],depth+1)
end
 end

 RecursiveChildrenSort(parent,sortchildren,sortchildren.depth)

local function MakeChildrenList(parent,sorttable)
local depth=sorttable.depth
 for k,v in ipairs(sorttable)do
 if!IsValid(v)||!isstring(v:GetModel())then continue end
 entnodes[v]=entnodes[parent]:AddNode(GetModelName(v))
entnodes[v]:SetExpanded(true)

entnodes[v].DoClick=function()
NetStarter.rgmSelectEntity()
net.WriteEntity(v)
net.WriteBool(false)
net.SendToServer()
end

 entnodes[v].Label.OnCursorEntered=function()
HoveredEnt=v
 end

 entnodes[v].Label.OnCursorExited=function()
HoveredEnt=nil
 end

 XSize=entnodes[v].Label:GetTextSize()
local currentwidth=XSize+(depth*17)

if currentwidth>width then
 width=currentwidth
 end

 MakeChildrenList(v,sorttable[v])
end
 end

 MakeChildrenList(parent,sortchildren)
end

 entpanel:UpdateWidth(width+8+32+16)
end

local function RGMBuildConstrainedEnts(parent,children,entpanel)
entpanel:Clear()
if!IsValid(parent)then return end

 conentnodes={}

conentnodes[parent]=entpanel:AddNode(GetModelName(parent))
conentnodes[parent]:SetIcon("icon16/brick.png")
conentnodes[parent]:SetExpanded(true)

conentnodes[parent].Label.OnCursorEntered=function()
HoveredEnt=parent
 end

 conentnodes[parent].Label.OnCursorExited=function()
HoveredEnt=nil
 end

 for _,ent in ipairs(children)do
 conentnodes[ent]=conentnodes[parent]:AddNode(GetModelName(ent))
conentnodes[ent]:SetIcon("icon16/brick_link.png")
conentnodes[ent].Locked=false

 conentnodes[ent].DoClick=function()
if conentnodes[ent].Locked then
 NetStarter.rgmUnlockConstrained()
net.WriteEntity(parent)
net.WriteEntity(ent)
net.SendToServer()
else
 if parent:GetClass()~="prop_ragdoll"&&!IsPropRagdoll then
 NetStarter.rgmLockConstrained()
net.WriteEntity(parent)
net.WriteEntity(ent)
net.WriteBool(false)
net.SendToServer()
else

 if LockMode==1 then
 if nodes[LockTo.ent][LockTo.id].poslock||nodes[LockTo.ent][LockTo.id].anglock then
 nodes[LockTo.ent][LockTo.id]:SetIcon("icon16/lock.png")
nodes[LockTo.ent][LockTo.id].Label:SetToolTip("#tool.ragdollmover.lockedbone")
elseif nodes[LockTo.ent][LockTo.id].scllock then
 nodes[LockTo.ent][LockTo.id]:SetIcon("icon16/lightbulb.png")
nodes[LockTo.ent][LockTo.id].Label:SetToolTip("#tool.ragdollmover.lockedscale")
else
 nodes[LockTo.ent][LockTo.id]:SetIcon(BoneTypeSort[nodes[LockTo.ent][LockTo.id].Type].Icon)
nodes[LockTo.ent][LockTo.id].Label:SetToolTip(BoneTypeSort[nodes[LockTo.ent][LockTo.id].Type].ToolTip)
end
 elseif LockMode==2 then
 conentnodes[LockTo.id]:SetIcon("icon16/brick_link.png")
conentnodes[LockTo.id].Label:SetToolTip(false)
end

 LockMode=2
 LockTo={id=ent,ent=ent}

surface.PlaySound("buttons/button9.wav")
conentnodes[ent]:SetIcon("icon16/brick_edit.png")
conentnodes[ent].Label:SetToolTip("#tool.ragdollmover.entlock")

ResetMode=false

 NetStarter.rgmOperationSwitch()
net.WriteUInt(2,2)
net.SendToServer()

gui.EnableScreenClicker(false)
end
 end
 end

 conentnodes[ent].DoRightClick=function()
local entmenu=DermaMenu(false,entpanel)

local option=entmenu:AddOption("#tool.ragdollmover.entselect",function()
if!IsValid(ent)then return end
 NetStarter.rgmSelectEntity()
net.WriteEntity(ent)
net.WriteBool(true)
net.SendToServer()
end)

local x=entpanel:LocalToScreen(5,0)
entmenu:Open()
end

 conentnodes[ent].Label.OnCursorEntered=function()
HoveredEnt=ent
 end

 conentnodes[ent].Label.OnCursorExited=function()
HoveredEnt=nil
 end
 end
end

local function RGMMakeBoneButtonPanel(col)
local plTable=RAGDOLLMOVER[pl]
local parentpanel=vgui.Create("Panel",col)
parentpanel:SetSize(100,30)
col:AddItem(parentpanel)

parentpanel.ShowAll=vgui.Create("DButton",parentpanel)
parentpanel.ShowAll:Dock(FILL)
parentpanel.ShowAll:SetZPos(0)
parentpanel.ShowAll:SetText("#tool.ragdollmover.listshowall")
parentpanel.ShowAll.DoClick=function()
local ent=plTable.Entity
 if!IsValid(ent)||!IsValid(BonePanel)then return end
 RGMBuildBoneMenu(TreeEntities,ent,BonePanel)
end

 parentpanel.ShowPhys=vgui.Create("DButton",parentpanel)
parentpanel.ShowPhys:Dock(LEFT)
parentpanel.ShowPhys:SetZPos(1)
parentpanel.ShowPhys:SetText("#tool.ragdollmover.listshowphys")
parentpanel.ShowPhys.DoClick=function()
local ent=plTable.Entity
 if!IsValid(ent)||!IsValid(BonePanel)then return end
 ShowOnlyPhysNodes(ent,BonePanel)
end

 parentpanel.ShowNonphys=vgui.Create("DButton",parentpanel)
parentpanel.ShowNonphys:Dock(RIGHT)
parentpanel.ShowNonphys:SetZPos(1)
parentpanel.ShowNonphys:SetText("#tool.ragdollmover.listshownonphys")
parentpanel.ShowNonphys.DoClick=function()
local ent=plTable.Entity
 if!IsValid(ent)||!IsValid(BonePanel)then return end
 ShowOnlyNonPhysNodes(ent,BonePanel)
end

 return parentpanel
end

local function RGMMakeResetLocksPanel(col)
local parentpanel=vgui.Create("Panel",col)
col:AddItem(parentpanel)

parentpanel.resetlocks=vgui.Create("DButton",parentpanel)
parentpanel.resetlocks:SetText("#tool.ragdollmover.resetlocks")
parentpanel.resetlocks:SetTooltip("#tool.ragdollmover.resetlocks.tooltip")
function parentpanel.resetlocks:DoClick()
NetStarter.rgmDedicatedResetLocks()
net.WriteBool(false)
net.SendToServer()
end

 parentpanel.resetalllocks=vgui.Create("DButton",parentpanel)
parentpanel.resetalllocks:SetText("#tool.ragdollmover.resetalllocks")
parentpanel.resetalllocks:SetTooltip("#tool.ragdollmover.resetalllocks.tooltip")

function parentpanel.resetalllocks:DoClick()
NetStarter.rgmDedicatedResetLocks()
net.WriteBool(true)
net.SendToServer()
end

 function parentpanel:PerformLayout(w,h)



parentpanel.resetlocks:SetSize(w/ 2 - 5,h)
parentpanel.resetalllocks:SetSize(w/ 2 - 5,h)
parentpanel.resetalllocks:SetPos(w/ 2+5,0)

end

 return parentpanel
end

local function RGMMakeAngleSnap(col)
local parentpanel=vgui.Create("DPanelList",col)
parentpanel:EnableHorizontal(false)

local snapcheck=CCheckBox(parentpanel,"#tool.ragdollmover.snapenable","ragdollmover_snapenable")
local snapslider=CNumSlider(parentpanel,"#tool.ragdollmover.snapamount","ragdollmover_snapamount",1,180,0)

function snapcheck:OnChange(val)
val=tobool(val)
if self.expanded==val then return end

 self.expanded=val
 snapslider:SetVisible(val)

parentpanel:InvalidateLayout()
parentpanel:GetParent():InvalidateLayout()
end

 parentpanel.OldPerform=parentpanel.PerformLayout
 function parentpanel:PerformLayout()
self:OldPerform()
self:SizeToChildren(false,true)
end

 col:AddItem(parentpanel)
end

local function RGMMakeXRaySelect(col)
CAMI.PlayerHasAccess(LocalPlayer(),"ragdollmover_xray",function(hasAccess)
if hasAccess then
 local XRay=CCheckBox(col,"#tool.ragdollmover.xray","ragdollmover_xray")
XRay:SetTooltip("#tool.ragdollmover.xray.tooltip")
local XRaySelect=CCheckBox(col,"#tool.ragdollmover.xray_selection","ragdollmover_xray_selection")
XRaySelect:SetTooltip("#tool.ragdollmover.xray_selection.tooltip")
end
 end)
end

local function rgmDoNotification(message)
if RGM_NOTIFY[message]==true then
 notification.AddLegacy("#tool.ragdollmover.message".. message,NOTIFY_ERROR,5)
surface.PlaySound("buttons/button10.wav")
elseif RGM_NOTIFY[message]==false then
 notification.AddLegacy("#tool.ragdollmover.message".. message,NOTIFY_GENERIC,5)
surface.PlaySound("buttons/button14.wav")
end
end

local function rgmAddPreciseNonphys(col)

Entry1=CManipEntry(col,1)
Pos1=CManipSlider(col,"#tool.ragdollmover.pos1",1,1,-300,300,2,Entry1)
Pos2=CManipSlider(col,"#tool.ragdollmover.pos2",1,2,-300,300,2,Entry1)
Pos3=CManipSlider(col,"#tool.ragdollmover.pos3",1,3,-300,300,2,Entry1)
Entry1:SetVisible(false)
Pos1:SetVisible(false)
Pos2:SetVisible(false)
Pos3:SetVisible(false)
Entry1.Sliders={Pos1,Pos2,Pos3}

Entry2=CManipEntry(col,2)
Rot1=CManipSlider(col,"#tool.ragdollmover.rot1",2,1,-180,180,2,Entry2)
Rot2=CManipSlider(col,"#tool.ragdollmover.rot2",2,2,-180,180,2,Entry2)
Rot3=CManipSlider(col,"#tool.ragdollmover.rot3",2,3,-180,180,2,Entry2)
Entry2:SetVisible(false)
Rot1:SetVisible(false)
Rot2:SetVisible(false)
Rot3:SetVisible(false)
Entry2.Sliders={Rot1,Rot2,Rot3}

Entry3=CManipEntry(col,3)
Scale1=CManipSlider(col,"#tool.ragdollmover.scale1",3,1,-100,100,2,Entry3)
Scale2=CManipSlider(col,"#tool.ragdollmover.scale2",3,2,-100,100,2,Entry3)
Scale3=CManipSlider(col,"#tool.ragdollmover.scale3",3,3,-100,100,2,Entry3)
Entry3.Sliders={Scale1,Scale2,Scale3}

local resetbutt=CButton(col,"#tool.ragdollmover.resetthisbone",RGMResetCurBone)
resetbutt.DoRightClick=function()
local dmenu=DermaMenu()
dmenu:AddOption("#tool.ragdollmover.resetallbones",RGMResetAllBones)
dmenu:Open()
end
end

function TOOL.BuildCPanel(CPanel)

local Col1=CCol(CPanel,"#tool.ragdollmover.gizmopanel")
CCheckBox(Col1,"#tool.ragdollmover.localpos","ragdollmover_localpos")
CCheckBox(Col1,"#tool.ragdollmover.localang","ragdollmover_localang")
CNumSlider(Col1,"#tool.ragdollmover.scale","ragdollmover_scale",1.0,50.0,2)
CNumSlider(Col1,"#tool.ragdollmover.width","ragdollmover_width",0.1,1.0,2)
CCheckBox(Col1,"#tool.ragdollmover.fulldisc","ragdollmover_fulldisc")

local GizmoOffset=CCol(Col1,"#tool.ragdollmover.gizmooffsetpanel",true)
CCheckBox(GizmoOffset,"#tool.ragdollmover.gizmolocaloffset","ragdollmover_localoffset")
CCheckBox(GizmoOffset,"#tool.ragdollmover.gizmorelativerotate","ragdollmover_relativerotate")
Gizmo1=CGizmoSlider(GizmoOffset,"#tool.ragdollmover.xoffset",1,-300,300,2)
Gizmo2=CGizmoSlider(GizmoOffset,"#tool.ragdollmover.yoffset",2,-300,300,2)
Gizmo3=CGizmoSlider(GizmoOffset,"#tool.ragdollmover.zoffset",3,-300,300,2)
CButton(GizmoOffset,"#tool.ragdollmover.resetoffset",RGMResetGizmo)
CButton(GizmoOffset,"#tool.ragdollmover.setoffset",RGMGizmoMode)

local Col2=CCol(CPanel,"#tool.ragdollmover.ikpanel")
CCheckBox(Col2,"#tool.ragdollmover.ik3","ragdollmover_ik_hand_L")
CCheckBox(Col2,"#tool.ragdollmover.ik4","ragdollmover_ik_hand_R")
CCheckBox(Col2,"#tool.ragdollmover.ik1","ragdollmover_ik_leg_L")
CCheckBox(Col2,"#tool.ragdollmover.ik2","ragdollmover_ik_leg_R")
EnableIKButt=CButton(Col2,"#tool.ragdollmover.ikallon",RGMSelectAllIK)
if GetConVar("ragdollmover_ik_leg_L"):GetBool()&&GetConVar("ragdollmover_ik_leg_R"):GetBool()&&GetConVar("ragdollmover_ik_hand_L"):GetBool()&&GetConVar("ragdollmover_ik_hand_R"):GetBool()then
 EnableIKButt:SetText("#tool.ragdollmover.ikalloff")
end
 CBAdditionalIKs(Col2,"#tool.ragdollmover.additional")

local Col3=CCol(CPanel,"#tool.ragdollmover.miscpanel")
CCheckBox(Col3,"#tool.ragdollmover.lockselected","ragdollmover_lockselected")
local CB=CCheckBox(Col3,"#tool.ragdollmover.unfreeze","ragdollmover_unfreeze")
CB:SetToolTip("#tool.ragdollmover.unfreezetip")
local DisFil=CCheckBox(Col3,"#tool.ragdollmover.disablefilter","ragdollmover_disablefilter")
local DisBruFil=CCheckBox(Col3,"#tool.ragdollmover.disablebrushfilter","ragdollmover_disablebrushfilter")
DisFil:SetToolTip("#tool.ragdollmover.disablefiltertip")
DisBruFil:SetToolTip("#tool.ragdollmover.disablebrushfiltertip")
CCheckBox(Col3,"#tool.ragdollmover.drawskeleton","ragdollmover_drawskeleton")
local DisMoveGizmo=CCheckBox(Col3,"#tool.ragdollmover.disablemovinggizmo","ragdollmover_disablemovinggizmo")
DisMoveGizmo:SetTooltip("#tool.ragdollmover.disablemovinggizmotip")
RGMMakeXRaySelect(Col3)
CNumSlider(Col3,"#tool.ragdollmover.updaterate","ragdollmover_updaterate",0.01,1.0,2)

CBinder(CPanel)

Col4=CCol(CPanel,"#tool.ragdollmover.bonemanpanel")

local ColManip=CCol(Col4,"#tool.ragdollmover.bonemanip",true)
rgmAddPreciseNonphys(ColManip)

local physmovecheck=CCheckBox(Col4,"#tool.ragdollmover.physmove","ragdollmover_physmove")
physmovecheck:SetToolTip("#tool.ragdollmover.physmovetip")
local resetphyscheck=CCheckBox(Col4,"#tool.ragdollmover.resetphys","ragdollmover_resetphys")
resetphyscheck:SetToolTip("#tool.ragdollmover.resetphystip")
RGMMakeAngleSnap(Col4)
RGMMakeResetLocksPanel(Col4)


local Col5=CCol(Col4,"#tool.ragdollmover.scaleoptions",true)
CCheckBox(Col5,"#tool.ragdollmover.scalechildren","ragdollmover_scalechildren")
CCheckBox(Col5,"#tool.ragdollmover.smovechildren","ragdollmover_smovechildren")
CCheckBox(Col5,"#tool.ragdollmover.scalerelativemove","ragdollmover_scalerelativemove")

local ColBones=CCol(Col4,"#tool.ragdollmover.bonelist")
RGMMakeBoneButtonPanel(ColBones)
BonePanel=vgui.Create("DTree",ColBones)
BonePanel:SetTall(600)
AddHBar(BonePanel)
ColBones:AddItem(BonePanel)
ColBones:AddItem(BonePanel.HBar)

local ColEnts=CCol(CPanel,"#tool.ragdollmover.entchildren")

EntPanel=vgui.Create("DTree",ColEnts)
EntPanel:SetTall(150)
AddHBar(EntPanel)
EntPanel:SetShowIcons(false)
ColEnts:AddItem(EntPanel)
ColEnts:AddItem(EntPanel.HBar)

local ColConsEnts=CCol(CPanel,"#tool.ragdollmover.conents")

ConEntPanel=vgui.Create("DTree",ColConsEnts)
ConEntPanel:SetTall(150)
ColConsEnts:AddItem(ConEntPanel)
local ConstrainedHelp=vgui.Create("DLabel",ColConsEnts)
ConstrainedHelp:SetWrap(true)
ConstrainedHelp:SetAutoStretchVertical(true)
ConstrainedHelp:SetText("#tool.ragdollmover.conentshelp")
ConstrainedHelp:SetDark(true)
ColConsEnts:AddItem(ConstrainedHelp)

end

local function UpdateManipulationSliders(boneid,ent)
if!IsValid(Pos1)then return end
 local pos,rot,scale=ent:GetManipulateBonePosition(boneid),ent:GetManipulateBoneAngles(boneid),ClientBoneState.Scales[boneid]||ent:GetManipulateBoneScale(boneid)
rot:Normalize()

ManipSliderUpdating=true

 Pos1:SetValue(pos[1])
Pos2:SetValue(pos[2])
Pos3:SetValue(pos[3])
Entry1:SetValue(math.Round(pos[1],2).. " ".. math.Round(pos[2],2).. " ".. math.Round(pos[3],2))

Rot1:SetValue(rot[1])
Rot2:SetValue(rot[2])
Rot3:SetValue(rot[3])
Entry2:SetValue(math.Round(rot[1],2).. " ".. math.Round(rot[2],2).. " ".. math.Round(rot[3],2))

Scale1:SetValue(scale[1])
Scale2:SetValue(scale[2])
Scale3:SetValue(scale[3])
Entry3:SetValue(math.Round(scale[1],2).. " ".. math.Round(scale[2],2).. " ".. math.Round(scale[3],2))

ManipSliderUpdating=false

end

local NETFUNC={
function(len)
if IsValid(BonePanel)then BonePanel:Clear()end
 if IsValid(EntPanel)then EntPanel:Clear()end
 if IsValid(ConEntPanel)then ConEntPanel:Clear()end
 if RAGDOLLMOVER[pl]&&RAGDOLLMOVER[pl].Entity then
 RAGDOLLMOVER[pl].Entity=nil
 RAGDOLLMOVER[pl].Axis.EntAdvMerged=false
 end
 IsPropRagdoll=false
 TreeEntities={}
ScaleLocks={}

local tool=pl:GetTool()
if RAGDOLLMOVER[pl]&&IsValid(pl:GetActiveWeapon())&&pl:GetActiveWeapon():GetClass()=="gmod_tool"&&tool&&tool.Mode=="ragdollmover"then

 NetStarter.rgmOperationSwitch()
net.WriteUInt(0,2)
net.SendToServer()

if tool:GetStage()==1 then gui.EnableScreenClicker(false)end
 end
 end,

function(len)
UpdateManipulationSliders(RAGDOLLMOVER[pl].Bone,RAGDOLLMOVER[pl].Entity)
end,

function(len)
IsPropRagdoll=net.ReadBool()
ScaleLocks={}

local ents,children={},{}

if IsPropRagdoll then
 for i=1,net.ReadUInt(13)do
 local ent=net.ReadEntity()
local data={}
data.id=net.ReadUInt(13)

if net.ReadBool()then
 data.parent=net.ReadUInt(13)
end

 ents[ent]=data

 children[ent]={}
ScaleLocks[ent]={}

for i=1,net.ReadUInt(13)do
 children[ent][i]=net.ReadEntity()
end
 end
 end

 local selectedent=net.ReadEntity()
if!ents[selectedent]then
 ents[selectedent]={id=-1}
end

 TreeEntities=ents

 local physchildren={}
children[selectedent]={}
ScaleLocks[selectedent]={}

for i=1,net.ReadUInt(13)do
 children[selectedent][i]=net.ReadEntity()
end

 for i=1,net.ReadUInt(13)do
 physchildren[i]=net.ReadEntity()
end

 ClientBoneState:SetEntity(selectedent)
if IsValid(BonePanel)then
 RGMBuildBoneMenu(ents,selectedent,BonePanel)
end
 if IsValid(EntPanel)then
 RGMBuildEntMenu(ents,children,EntPanel)
end
 if IsValid(ConEntPanel)then
 RGMBuildConstrainedEnts(selectedent,physchildren,ConEntPanel)
end

 local tool=pl:GetTool()
if RAGDOLLMOVER[pl]&&IsValid(pl:GetActiveWeapon())&&pl:GetActiveWeapon():GetClass()=="gmod_tool"&&tool&&tool.Mode=="ragdollmover"then

 NetStarter.rgmOperationSwitch()
net.WriteUInt(0,2)
net.SendToServer()

if tool:GetStage()==1 then gui.EnableScreenClicker(false)end
 end
 end,

function(len)
local vector=net.ReadVector()
if!IsValid(Gizmo1)then return end
 Gizmo1:SetValue(vector.x)
Gizmo2:SetValue(vector.y)
Gizmo3:SetValue(vector.z)
end,

function(len)
local ent=net.ReadEntity()
local physchildren={}
ScaleLocks={}
ScaleLocks[ent]={}

local ents={}

IsPropRagdoll=false
 if TreeEntities[ent]then
 IsPropRagdoll=true
 ents=TreeEntities
 else
 ents[ent]={id=-1}
end

 for i=1,net.ReadUInt(13)do
 physchildren[i]=net.ReadEntity()
end

 ClientBoneState:SetEntity(ent)
if IsValid(BonePanel)then
 RGMBuildBoneMenu(ents,ent,BonePanel)
end
 if IsValid(ConEntPanel)then
 RGMBuildConstrainedEnts(ent,physchildren,ConEntPanel)
end

 local tool=pl:GetTool()
if RAGDOLLMOVER[pl]&&IsValid(pl:GetActiveWeapon())&&pl:GetActiveWeapon():GetClass()=="gmod_tool"&&tool&&tool.Mode=="ragdollmover"then

 NetStarter.rgmOperationSwitch()
net.WriteUInt(0,2)
net.SendToServer()

if tool:GetStage()==1 then gui.EnableScreenClicker(false)end
 end
 end,

function(len)
local entcount=net.ReadUInt(13)
for j=1,entcount do
 local ent=net.ReadEntity()

local count=net.ReadUInt(8)
for i=0,count do
 local bone=net.ReadUInt(8)
local poslock=net.ReadBool()
local anglock=net.ReadBool()
local bonelock=net.ReadBool()

if bone then
 nodes[ent][bone].Type=BONE_PHYSICAL
 nodes[ent][bone].poslock=poslock
 nodes[ent][bone].anglock=anglock
 nodes[ent][bone].bonelock=bonelock

 if LockMode==1&&bone==LockTo.id&&ent==LockTo.ent then
 nodes[ent][bone]:SetIcon("icon16/brick_add.png")
nodes[ent][bone].Label:SetToolTip("#tool.ragdollmover.bonetolock")
elseif bonelock then
 nodes[ent][bone]:SetIcon("icon16/lock_go.png")
nodes[ent][bone].Label:SetToolTip("#tool.ragdollmover.lockedbonetobone")
elseif anglock||poslock then
 nodes[ent][bone]:SetIcon("icon16/lock.png")
nodes[ent][bone].Label:SetToolTip("#tool.ragdollmover.lockedbone")
elseif ScaleLocks[ent]&&ScaleLocks[ent][bone]then
 nodes[ent][bone]:SetIcon("icon16/lightbulb.png")
nodes[ent][bone].Label:SetToolTip("#tool.ragdollmover.lockedscale")
else
 nodes[ent][bone]:SetIcon("icon16/brick.png")
nodes[ent][bone].Label:SetToolTip("#tool.ragdollmover.physbone")
end
 end
 end
 end
 end,

function(len)
local entcount=net.ReadUInt(13)

for i=1,entcount do
 local ent=net.ReadEntity()
local count=net.ReadUInt(10)

for i=1,count do
 local bone=net.ReadUInt(10)

if nodes[ent][bone]then
 nodes[ent][bone].Type=BONE_PARENTED
 nodes[ent][bone]:SetIcon("icon16/stop.png")
nodes[ent][bone].Label:SetToolTip("#tool.ragdollmover.parentedbone")
end
 end
 end
 end,

function(len)
local ent=net.ReadEntity()
local boneid=net.ReadUInt(10)
local poslock=net.ReadBool()
local anglock=net.ReadBool()
local scllock=net.ReadBool()

nodes[ent][boneid].poslock=poslock
 nodes[ent][boneid].anglock=anglock
 nodes[ent][boneid].scllock=scllock
 ScaleLocks[ent][boneid]=scllock

 if poslock||anglock then
 nodes[ent][boneid]:SetIcon("icon16/lock.png")
nodes[ent][boneid].Label:SetToolTip("#tool.ragdollmover.lockedbone")
elseif scllock then
 nodes[ent][boneid]:SetIcon("icon16/lightbulb.png")
nodes[ent][boneid].Label:SetToolTip("#tool.ragdollmover.lockedscale")
else
 nodes[ent][boneid]:SetIcon(BoneTypeSort[nodes[ent][boneid].Type].Icon)
nodes[ent][boneid].Label:SetToolTip(BoneTypeSort[nodes[ent][boneid].Type].ToolTip)
end
 end,

function(len)
local ent=net.ReadEntity()
local lockbone=net.ReadUInt(10)

if nodes[ent][lockbone]then
 nodes[ent][lockbone].bonelock=true
 nodes[ent][lockbone].poslock=false
 nodes[ent][lockbone].anglock=false
 nodes[ent][lockbone]:SetIcon("icon16/lock_go.png")
nodes[ent][lockbone].Label:SetToolTip("#tool.ragdollmover.lockedbonetobone")

rgmDoNotification(BONELOCK_SUCCESS)
end
 end,

function(len)
local ent=net.ReadEntity()
local unlockbone=net.ReadUInt(10)

if nodes[ent][unlockbone]then
 nodes[ent][unlockbone].bonelock=false
 nodes[ent][unlockbone]:SetIcon("icon16/brick.png")
nodes[ent][unlockbone].Label:SetToolTip("#tool.ragdollmover.physbone")
end
 end,

function(len)
local lock=net.ReadBool()
local count=net.ReadUInt(14)

for i=1,count do
 lockent=net.ReadEntity()

if conentnodes[lockent]then
 conentnodes[lockent].Locked=lock
 if lock then
 conentnodes[lockent]:SetIcon("icon16/lock.png")
else
 conentnodes[lockent]:SetIcon("icon16/brick_link.png")
end
 end
 end
 end,

function(len)
local function SetVisiblePhysControls(bool)
local inverted=!bool

 Pos1:SetVisible(inverted)
Pos2:SetVisible(inverted)
Pos3:SetVisible(inverted)
Entry1:SetVisible(inverted,bool)
Rot1:SetVisible(inverted)
Rot2:SetVisible(inverted)
Rot3:SetVisible(inverted)
Entry2:SetVisible(inverted,bool)
end

 local isphys=net.ReadBool()
local ent=net.ReadEntity()
local boneid=net.ReadUInt(10)

if IsValid(ent)&&boneid then
 UpdateManipulationSliders(boneid,ent)
end

 if nodes then
 if isphys&&nodes[ent]&&nodes[ent][boneid]then
 SetVisiblePhysControls(true)
else
 SetVisiblePhysControls(false)
end
 end

 if IsValid(BonePanel)&&nodes&&nodes[ent]then
 BonePanel:SetSelectedItem(nodes[ent][boneid])

Col4:InvalidateLayout()
end

 rgmSendBonePos(pl,ent,boneid)
end,

function(len)
local isphys=net.ReadBool()
local entcount=net.ReadUInt(13)
local physids,ents={}

for i=1,entcount do
 local ent=net.ReadEntity()
physids[ent]={}

local count=net.ReadUInt(8)
if count~=0 then
 for i=0,count - 1 do
 local id=net.ReadUInt(8)
physids[ent][id]=true
 end
 end
 end


 if!IsValid(BonePanel)then return end
 UpdateBoneNodes(BonePanel,physids,isphys)
end,

function(len)
if!RAGDOLLMOVER[pl]then return end
 rgmSendBonePos(pl,RAGDOLLMOVER[pl].Entity,RAGDOLLMOVER[pl].Bone)
end,

function(len)
local message=net.ReadUInt(5)

rgmDoNotification(message)
end
}

net.Receive("RAGDOLLMOVER",function(len)
NETFUNC[net.ReadUInt(4)+1](len)
end)

local material=CreateMaterial("rgmGizmoMaterial","UnlitGeneric",{
["$basetexture"]="color/white",
["$model"]=1,
["$translucent"]=1,
["$vertexalpha"]=1,
["$vertexcolor"]=1,
["$ignorez"]=1,
["$nocull"]=1,
})

local LastPressed=false

function TOOL:Think()
local plTable=RAGDOLLMOVER[pl]

if plTable then
 local op=self:GetOperation()
local nowpressed=input.IsMouseDown(MOUSE_LEFT)||input.IsMouseDown(MOUSE_RIGHT)
local isright=input.IsMouseDown(MOUSE_RIGHT)


if plTable.Moving then
 ClientBoneState:UpdateBoneScales()
end

 if nowpressed&&!LastPressed&&op==2 then
 local ent=plTable.Entity

 if IsValid(ent)then
 if self:GetStage()~=1 then

 local selbones=rgm.AdvBoneSelectPick(ent,nodes)
if next(selbones)then
 if#selbones==1 then
 if LockMode==false&&isright then
 ResetMode=true

 NetStarter.rgmOperationSwitch()
net.WriteUInt(3,2)
net.SendToServer()

plTable.SelectedBones=selbones

 gui.EnableScreenClicker(true)
elseif LockMode==false then
 NetStarter.rgmSelectBone()
net.WriteEntity(ent)
net.WriteUInt(selbones[1],10)
net.SendToServer()
else
 if LockMode==1 then
 NetStarter.rgmLockToBone()
net.WriteEntity(ent)
net.WriteUInt(selbones[1],10)
net.WriteEntity(LockTo.ent)
net.WriteUInt(LockTo.id,10)
net.SendToServer()

if nodes[LockTo.ent][LockTo.id].poslock||nodes[LockTo.ent][LockTo.id].anglock then
 nodes[LockTo.ent][LockTo.id]:SetIcon("icon16/lock.png")
nodes[LockTo.ent][LockTo.id].Label:SetToolTip("#tool.ragdollmover.lockedbone")
elseif nodes[LockTo.ent][LockTo.id].scllock then
 nodes[LockTo.ent][LockTo.id]:SetIcon("icon16/lightbulb.png")
nodes[LockTo.ent][LockTo.id].Label:SetToolTip("#tool.ragdollmover.lockedscale")
else
 nodes[LockTo.ent][LockTo.id]:SetIcon(BoneTypeSort[nodes[LockTo.ent][LockTo.id].Type].Icon)
nodes[LockTo.ent][LockTo.id].Label:SetToolTip(BoneTypeSort[nodes[LockTo.ent][LockTo.id].Type].ToolTip)
end
 elseif LockMode==2 then
 NetStarter.rgmLockConstrained()
net.WriteEntity(ent)
net.WriteEntity(LockTo.id)
net.WriteBool(true)
net.WriteUInt(selbones[1],8)
net.SendToServer()

conentnodes[LockTo.id]:SetIcon("icon16/brick_link.png")
conentnodes[LockTo.id].Label:SetToolTip(false)
end

 LockMode=false
 LockTo={id=nil,ent=nil}
end

 if!ResetMode then
 timer.Simple(0.1,function()
NetStarter.rgmOperationSwitch()
net.WriteUInt(0,2)
net.SendToServer()
end)
end
 else
 plTable.SelectedBones=selbones

 NetStarter.rgmOperationSwitch()
net.WriteUInt(3,2)
net.SendToServer()

gui.EnableScreenClicker(true)
end
 end

 else
 local doreset=true

 if ResetMode then
 ResetMode=false
 local funid=rgm.AdvBoneSelectRadialPick()
NodeFunctions[funid](ent,plTable.SelectedBones[1])
if funid==14 then doreset=false end
 elseif LockMode==false&&isright then
 ResetMode=true
 plTable.SelectedBones={rgm.AdvBoneSelectRadialPick()}
elseif LockMode==false then
 NetStarter.rgmSelectBone()
net.WriteEntity(ent)
net.WriteUInt(rgm.AdvBoneSelectRadialPick(),10)
net.SendToServer()
else
 if LockMode==1 then
 NetStarter.rgmLockToBone()
net.WriteEntity(ent)
net.WriteUInt(rgm.AdvBoneSelectRadialPick(),10)
net.WriteEntity(LockTo.ent)
net.WriteUInt(LockTo.id,10)
net.SendToServer()

if nodes[LockTo.ent][LockTo.id].poslock||nodes[LockTo.ent][LockTo.id].anglock then
 nodes[LockTo.ent][LockTo.id]:SetIcon("icon16/lock.png")
nodes[LockTo.ent][LockTo.id].Label:SetToolTip("#tool.ragdollmover.lockedbone")
elseif nodes[LockTo.ent][LockTo.id].scllock then
 nodes[LockTo.ent][LockTo.id]:SetIcon("icon16/lightbulb.png")
nodes[LockTo.ent][LockTo.id].Label:SetToolTip("#tool.ragdollmover.lockedscale")
else
 nodes[LockTo.ent][LockTo.id]:SetIcon(BoneTypeSort[nodes[LockTo.ent][LockTo.id].Type].Icon)
nodes[LockTo.ent][LockTo.id].Label:SetToolTip(BoneTypeSort[nodes[LockTo.ent][LockTo.id].Type].ToolTip)
end
 elseif LockMode==2 then
 NetStarter.rgmLockConstrained()
net.WriteEntity(ent)
net.WriteEntity(LockTo.id)
net.WriteBool(true)
net.WriteUInt(rgm.AdvBoneSelectRadialPick(),8)
net.SendToServer()

conentnodes[LockTo.id]:SetIcon("icon16/brick_link.png")
conentnodes[LockTo.id].Label:SetToolTip(false)
end

 LockMode=false
 LockTo={id=nil,ent=nil}
end

 if!ResetMode&&doreset then
 timer.Simple(0.1,function()
NetStarter.rgmOperationSwitch()
net.WriteUInt(0,2)
net.SendToServer()
end)

gui.EnableScreenClicker(false)
end
 end
 end
 end
 LastPressed=nowpressed
 end

end

hook.Add("KeyPress","rgmSwitchSelectionMode",function(pl,key)
local tool=pl:GetTool()
if RAGDOLLMOVER[pl]&&IsValid(pl:GetActiveWeapon())&&pl:GetActiveWeapon():GetClass()=="gmod_tool"&&tool&&tool.Mode=="ragdollmover"then
 local op=tool:GetOperation()
local opset=0

 if key==IN_WALK then
 if op~=2&&IsValid(RAGDOLLMOVER[pl].Entity)then opset=2 end
 ResetMode=false

 NetStarter.rgmOperationSwitch()
net.WriteUInt(opset,2)
net.SendToServer()

if LockMode~=false then
 if LockMode==1 then
 if nodes[LockTo.ent][LockTo.id].poslock||nodes[LockTo.ent][LockTo.id].anglock then
 nodes[LockTo.ent][LockTo.id]:SetIcon("icon16/lock.png")
nodes[LockTo.ent][LockTo.id].Label:SetToolTip("#tool.ragdollmover.lockedbone")
elseif nodes[LockTo.ent][LockTo.id].scllock then
 nodes[LockTo.ent][LockTo.id]:SetIcon("icon16/lightbulb.png")
nodes[LockTo.ent][LockTo.id].Label:SetToolTip("#tool.ragdollmover.lockedscale")
else
 nodes[LockTo.ent][LockTo.id]:SetIcon(BoneTypeSort[nodes[LockTo.ent][LockTo.id].Type].Icon)
nodes[LockTo.ent][LockTo.id].Label:SetToolTip(BoneTypeSort[nodes[LockTo.ent][LockTo.id].Type].ToolTip)
end
 elseif LockMode==2 then
 conentnodes[LockTo.id]:SetIcon("icon16/brick_link.png")
conentnodes[LockTo.id].Label:SetToolTip(false)
end

 LockMode=false
 LockTo={id=nil,ent=nil}
end

 if tool:GetStage()==1 then gui.EnableScreenClicker(false)end
 end
 end
end)

local BoneColors={}
local BoneScaleGroup,LastId,LastOp={},0,0
local LastSelectThink,LastEnt=0,nil

function TOOL:DrawHUD()

if!RAGDOLLMOVER[pl]then RAGDOLLMOVER[pl]={}end

 local plTable=RAGDOLLMOVER[pl]

local ent=plTable.Entity
 local bone=plTable.Bone
 local axis=plTable.Axis
 local moving=plTable.Moving||false
 local thinktime=CurTime()



local plviewent=plTable.always_use_pl_view==1&&pl||(plTable.PlViewEnt~=0&&Entity(plTable.PlViewEnt)||nil)
local eyepos,eyeang=rgm.EyePosAng(pl,plviewent)
local viewvec=IsValid(plviewent)&&plviewent:GetForward()||pl:GetViewEntity():GetForward()
local fov=pl:GetFOV()

if XRaySelect&&IsValid(ent)then
 rgm.DrawXRayEntity(ent)
end


 if!(self:GetOperation()==2)&&IsValid(ent)&&IsValid(axis)&&bone then
 local width=GizmoWidth||0.5
 local moveaxis=axis[RGMGIZMOS.GizmoTable[plTable.MoveAxis]]
if moving&&moveaxis then
 cam.Start({type="3D"})
render.SetMaterial(material)

if!DisableMoveGizmoDraw then
 moveaxis:DrawLines(true,axis.scale,width)
end
 cam.End()

if moveaxis.DrawText then moveaxis:DrawText(plTable,eyepos,eyeang)end
 else
 cam.Start({type="3D"})
render.SetMaterial(material)

axis:DrawLines(width)
cam.End()
end
 end

 local aimedentity=plTable.AimedEntity
 local aimedbone=IsValid(aimedentity)&&(aimedentity:GetClass()=="prop_ragdoll"&&plTable.AimedBone||0)||0
 if XRaySelect&&IsValid(aimedentity)&&EntityFilter(aimedentity,self)&&aimedentity~=ent then
 rgm.DrawXRayEntity(aimedentity)
end

 if nodes&&IsValid(ent)&&EntityFilter(ent,self)&&SkeletonDraw then
 rgm.DrawSkeleton(ent,nodes)
end

 local id=0
 if nodes&&self:GetOperation()==2&&IsValid(ent)then
 local timecheck=(thinktime - LastSelectThink)>0.1
 local calc=(!LastEnt||LastEnt~=ent)||timecheck||RecalculateColors
 local selbones=plTable.SelectedBones
 RecalculateColors=false

 if self:GetStage()==0 then
 BoneColors,BoneScaleGroup,id=rgm.AdvBoneSelectRender(ent,nodes,BoneColors,calc,eyepos,viewvec,fov)
elseif selbones then
 BoneScaleGroup,id=rgm.AdvBoneSelectRadialRender(ent,selbones,nodes,ResetMode)
end

 LastEnt=ent
 if timecheck then
 LastSelectThink=thinktime
 end
 elseif IsValid(aimedentity)&&EntityFilter(aimedentity,self)&&(!bone||aimedbone~=bone||aimedentity~=ent)&&!moving then
 rgm.DrawBoneConnections(aimedentity,aimedbone)
rgm.DrawBoneName(aimedentity,aimedbone)
end

 if IsValid(HoveredEntBone)&&EntityFilter(HoveredEntBone,self)&&HoveredBone then
 rgm.DrawBoneConnections(HoveredEntBone,HoveredBone)
rgm.DrawBoneName(HoveredEntBone,HoveredBone)
elseif IsValid(HoveredEnt)&&EntityFilter(HoveredEnt,self)then
 rgm.DrawEntName(HoveredEnt)
end


 local opsDifferent=LastOp~=self:GetOperation()
if IsValid(ent)then


 if opsDifferent then
 if self:GetOperation()==2 then

 ClientBoneState:UpdateBoneScales()
else

 for i=0,ent:GetBoneCount()- 1 do
 ent:ManipulateBoneScale(i,ClientBoneState.Scales[i])
end
 end
 end

 if self:GetOperation()==2 then

 if LastId~=id then


 for i=0,ent:GetBoneCount()- 1 do
 ent:ManipulateBoneScale(i,ClientBoneState.Scales[i])
end
 end


 rgm.AdvBoneSelectPulse(ent,BoneScaleGroup,ClientBoneState.Scales)
end

 LastId=id
 end
 LastOp=self:GetOperation()
end

end
