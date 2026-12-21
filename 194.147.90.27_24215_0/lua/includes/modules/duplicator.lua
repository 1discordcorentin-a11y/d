-- oink.industries
-- lua source: lua/includes/modules/duplicator.lua











module("duplicator",package.seeall)




local LocalPos=Vector(0,0,0)
local LocalAng=Angle(0,0,0)




local ActionPlayer=nil




local PhysicsObject=
{
Save=function(data,phys)

data.Pos=phys:GetPos()
data.Angle=phys:GetAngles()
data.Frozen=!phys:IsMoveable()
if!phys:IsGravityEnabled()then data.NoGrav=true end
 if phys:IsAsleep()then data.Sleep=true end

 data.Pos,data.Angle=WorldToLocal(data.Pos,data.Angle,LocalPos,LocalAng)

end,

Load=function(data,phys)

if isvector(data.Pos)&&isangle(data.Angle)then

 local pos,ang=LocalToWorld(data.Pos,data.Angle,LocalPos,LocalAng)
phys:SetPos(pos)
phys:SetAngles(ang)

end










 if data.Frozen then

 phys:EnableMotion(false)


if IsValid(ActionPlayer)then
 ActionPlayer:AddFrozenPhysicsObject(phys:GetEntity(),phys)
end

 end

 if data.NoGrav then phys:EnableGravity(false)end

 end,
}




local EntityPhysics=
{



Save=function(data,Entity)

local num=Entity:GetPhysicsObjectCount()

for objectid=0,num-1 do

 local obj=Entity:GetPhysicsObjectNum(objectid)
if!IsValid(obj)then continue end

 data[ objectid]={}
PhysicsObject.Save(data[ objectid],obj)

end

 end,




Load=function(data,Entity)

if!istable(data)then return end

 for objectid,objectdata in pairs(data)do

 local Phys=Entity:GetPhysicsObjectNum(objectid)
if!IsValid(Phys)then continue end

 PhysicsObject.Load(objectdata,Phys)

end

 end,
}




local EntitySaver=
{



Save=function(data,ent)





if ent.PreEntityCopy then ent:PreEntityCopy()end
 table.Merge(data,ent:GetTable())
if ent.PostEntityCopy then ent:PostEntityCopy()end





 data.Pos=ent:GetPos()
data.Angle=ent:GetAngles()
data.Class=ent:GetClass()
data.Model=ent:GetModel()
data.Skin=ent:GetSkin()
data.Mins,data.Maxs=ent:GetCollisionBounds()
data.ColGroup=ent:GetCollisionGroup()
data.Name=ent:GetName()
data.WorkshopID=ent:GetWorkshopID()
data.CurHealth=ent:Health()
data.MaxHealth=ent:GetMaxHealth()
data.Persistent=ent:GetPersistent()

data.Pos,data.Angle=WorldToLocal(data.Pos,data.Angle,LocalPos,LocalAng)

data.ModelScale=ent:GetModelScale()
if data.ModelScale==1 then data.ModelScale=nil end


 if ent:CreatedByMap()then
 data.MapCreationID=ent:MapCreationID()
end



 if ent.ClassOverride then data.Class=ent.ClassOverride end


 data.PhysicsObjects=data.PhysicsObjects||{}
EntityPhysics.Save(data.PhysicsObjects,ent)



data.FlexScale=ent:GetFlexScale()
for i=0,ent:GetFlexNum()do

 local w=ent:GetFlexWeight(i)
if w!=0 then
 data.Flex=data.Flex||{}
data.Flex[ i]=w
 end

 end


 local bg=ent:GetBodyGroups()
if bg then

 for k,v in pairs(bg)do




 if ent:GetBodygroup(v.id)>0 then

 data.BodyG=data.BodyG||{}
data.BodyG[ v.id]=ent:GetBodygroup(v.id)

end

 end

 end


 if ent:GetColor()!=color_white then data._DuplicatedColor=ent:GetColor()end
 if ent:GetMaterial()!=""then data._DuplicatedMaterial=ent:GetMaterial()end


 local subMaterials={}

for i=0,31 do

 local mat=ent:GetSubMaterial(i)

if mat:len()>0 then
 subMaterials[ i]=mat
 end

 end

 if!table.IsEmpty(subMaterials)then data._DuplicatedSubMaterials=subMaterials end


 if ent:HasBoneManipulations()then

 data.BoneManip={}

for i=0,ent:GetBoneCount()do

 local t={}

local s=ent:GetManipulateBoneScale(i)
local a=ent:GetManipulateBoneAngles(i)
local p=ent:GetManipulateBonePosition(i)

if s!=Vector(1,1,1)then t[ "s"]=s end
 if a!=angle_zero then t[ "a"]=a end
 if p!=vector_origin then t[ "p"]=p end

 if!table.IsEmpty(t)then
 data.BoneManip[ i]=t
 end

 end

 end




 if ent.GetNetworkVars then
 data.DT=ent:GetNetworkVars()
end



 if ent.OnEntityCopyTableFinish then
 ent:OnEntityCopyTableFinish(data)
end




 for k,v in pairs(data)do

 if isfunction(v)then
 data[k]=nil
 end

 end

 data.OnDieFunctions=nil
 data.AutomaticFrameAdvance=nil
 data.BaseClass=nil

 end,




Load=function(data,ent)

if!data then return end



 if data.Model&&data.Model!=ent:GetModel()then ent:SetModel(data.Model)end
 if data.Angle then ent:SetAngles(data.Angle)end
 if data.Pos then ent:SetPos(data.Pos)end
 if data.Skin then ent:SetSkin(data.Skin)end
 if data.Flex then DoFlex(ent,data.Flex,data.FlexScale)end
 if data.BoneManip then DoBoneManipulator(ent,data.BoneManip)end
 if data.ModelScale then ent:SetModelScale(data.ModelScale,0)end
 if data.ColGroup then ent:SetCollisionGroup(data.ColGroup)end
 if data.Name then ent:SetName(data.Name)end
 if data.Persistent then ent:SetPersistent(data.Persistent)end
 if data._DuplicatedColor then ent:SetColor(data._DuplicatedColor)end
 if data._DuplicatedMaterial then ent:SetMaterial(data._DuplicatedMaterial)end


 if data._DuplicatedSubMaterials then

 for id,mat in pairs(data._DuplicatedSubMaterials)do

 ent:SetSubMaterial(id,mat)

end

 end


 if data.BodyG then
 for k,v in pairs(data.BodyG)do
 ent:SetBodygroup(k,v)
end
 end




 if ent.RestoreNetworkVars then
 ent:RestoreNetworkVars(data.DT)
end

 end,
}

local DuplicateAllowed={}




function Allow(classname)

DuplicateAllowed[ classname]=true

end




function Disallow(classname)

DuplicateAllowed[ classname]=false

end




function IsAllowed(classname)

return DuplicateAllowed[ classname]

end

ConstraintType=ConstraintType||{}





function SetLocalPos(v)LocalPos=v*1 end
function SetLocalAng(v)LocalAng=v*1 end




function RegisterConstraint(_name_,_function_,...)

ConstraintType[ _name_]={}

ConstraintType[ _name_].Func=_function_
 ConstraintType[ _name_].Args={...}

end

EntityClasses=EntityClasses||{}




function RegisterEntityClass(_name_,_function_,...)

EntityClasses[ _name_]={}

EntityClasses[ _name_].Func=_function_
 EntityClasses[ _name_].Args={...}

Allow(_name_)

end




function FindEntityClass(_name_)

if!_name_ then return end
 return EntityClasses[ _name_]

end

BoneModifiers=BoneModifiers||{}
EntityModifiers=EntityModifiers||{}

function RegisterBoneModifier(_name_,_function_)BoneModifiers[ _name_]=_function_ end
function RegisterEntityModifier(_name_,_function_)EntityModifiers[ _name_]=_function_ end




function FigureOutRequiredAddons(Dupe)

local addons={}
for _,ent in pairs(Dupe.Entities)do
 for id,addon in pairs(engine.GetAddons())do

 if ent.Model&&file.Exists(ent.Model,addon.title)then
 addons[ addon.wsid]=true
 end


 if ent._DuplicatedMaterial&&file.Exists("materials/".. ent._DuplicatedMaterial .. ".vmt",addon.title)then
 addons[ addon.wsid]=true
 end
 end
 end
 Dupe.RequiredAddons=table.GetKeys(addons)

end

 do return end
