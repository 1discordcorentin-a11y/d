-- oink.industries
-- lua source: lua/entities/prop_animatable.lua

AddCSLuaFile()

ENT.Base="base_entity"
ENT.Type="anim"

ENT.WantsTranslucency=true
ENT.AutomaticFrameAdvance=true

function ENT:SetupDataTables()

self:NetworkVar("Bool",0,"IsRagdoll")
self:NetworkVar("Bool",1,"AnimateBodyXY")
self:NetworkVar("Bool",2,"BecomeRagdoll")
self:NetworkVar("Bool",3,"HideBBox")

do return end





end



































































































function ENT:BecomeRagdollLua(force,forcePos)
local ent=self

 local ragdoll=ents.Create("prop_ragdoll")
ragdoll:SetModel(ent:GetModel())
ragdoll:SetPos(ent:GetPos())
ragdoll:SetAngles(ent:GetAngles())

ragdoll:SetSkin(ent:GetSkin())
ragdoll:SetFlexScale(ent:GetFlexScale())
for i=0,ent:GetNumBodyGroups()- 1 do ragdoll:SetBodygroup(i,ent:GetBodygroup(i))end
 for i=0,ent:GetFlexNum()- 1 do ragdoll:SetFlexWeight(i,ent:GetFlexWeight(i))end
 for i=0,ent:GetBoneCount()do
 ragdoll:ManipulateBoneScale(i,ent:GetManipulateBoneScale(i))
ragdoll:ManipulateBoneAngles(i,ent:GetManipulateBoneAngles(i))
ragdoll:ManipulateBonePosition(i,ent:GetManipulateBonePosition(i))
ragdoll:ManipulateBoneJiggle(i,ent:GetManipulateBoneJiggle(i))
end

 ragdoll:Spawn()
ragdoll:Activate()

if IsValid(self.Founder)then

 gamemode.Call("PlayerSpawnedRagdoll",self.Founder,ragdoll:GetModel(),ragdoll)
self.Founder:AddCleanup("ragdolls",ragdoll)
end

 ragdoll.EntityMods=ent.EntityMods
 ragdoll.BoneMods=ent.BoneMods
 duplicator.ApplyEntityModifiers(nil,ragdoll)
duplicator.ApplyBoneModifiers(nil,ragdoll)

for i=0,ragdoll:GetPhysicsObjectCount()- 1 do
 local bone=ragdoll:GetPhysicsObjectNum(i)
if IsValid(bone)then
 local pos,ang=ent:GetBonePosition(ragdoll:TranslatePhysBoneToBone(i))
if pos then bone:SetPos(pos)end
 if ang then bone:SetAngles(ang)end

 if!force then
 bone:EnableMotion(false)
else
 bone:ApplyForceOffset(force/ ragdoll:GetPhysicsObjectCount(),forcePos)
end
 end
 end

 undo.ReplaceEntity(ent,ragdoll)
cleanup.ReplaceEntity(ent,ragdoll)

constraint.RemoveAll(ent)
ent:Remove()
end

function ENT:Think()


if self:GetAnimateBodyXY()&&CLIENT then

 local velocity=self:GetVelocity()
velocity.z=0

 local vecCurrentMoveYaw=Vector(velocity:GetNormalized():Dot(self:GetForward()),velocity:GetNormalized():Dot(self:GetRight()))
local flInvScale=math.max(math.abs(vecCurrentMoveYaw.x),math.abs(vecCurrentMoveYaw.y))
 if flInvScale!=0.0 then
 vecCurrentMoveYaw.x=vecCurrentMoveYaw.x/ flInvScale
 vecCurrentMoveYaw.y=vecCurrentMoveYaw.y/ flInvScale
 end

 self:SetPoseParameter("move_x",vecCurrentMoveYaw.x)
self:SetPoseParameter("move_y",vecCurrentMoveYaw.y)

local maxSpeed=self:GetSequenceGroundSpeed(self:GetSequence())

if maxSpeed>velocity:Length()then
 vecCurrentMoveYaw.x=vecCurrentMoveYaw.x*(velocity:Length()/ maxSpeed)
vecCurrentMoveYaw.y=vecCurrentMoveYaw.y*(velocity:Length()/ maxSpeed)
end
 self:SetPoseParameter("move_x",vecCurrentMoveYaw.x)
self:SetPoseParameter("move_y",vecCurrentMoveYaw.y)







end







 self:NextThink(CurTime())
return true

end



function ENT:DrawBBox()

if GetConVarNumber("rb655_easy_animation_noglow")!=0||self:GetHideBBox()then return end

 local wep=LocalPlayer():GetActiveWeapon()
if!IsValid(wep)||wep:GetClass()!="gmod_tool"&&wep:GetClass()!="weapon_physgun"then
 return
 end

 local mins=self:OBBMins()
local maxs=self:OBBMaxs()

if self:GetSolid()==SOLID_BBOX then
 render.DrawWireframeBox(self:GetPos(),angle_zero,mins,maxs)
else
 render.DrawWireframeBox(self:GetPos(),self:GetAngles(),mins,maxs)
end

end

function ENT:Draw(flags)


self:SetRenderBounds(self:GetModelBounds())

self:DrawModel(flags)

end

function ENT:DrawTranslucent(flags)

self:DrawBBox()

self:Draw(flags)

end
