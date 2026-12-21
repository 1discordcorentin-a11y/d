-- oink.industries
-- lua source: gamemodes/base/entities/entities/prop_effect.lua

AddCSLuaFile()

do
 CreateConVar("cl_draweffectrings","1",0,"Should the green effect rings be visible?")
end

ENT.Type="anim"

ENT.Spawnable=false

ENT.WantsTranslucency=true

function ENT:Initialize()

local Radius=6
 local mins=Vector(1,1,1)*Radius*-0.5
 local maxs=Vector(1,1,1)*Radius*0.5





































 do


 self.GripMaterial=Material("sprites/grip")
self.GripMaterialHover=Material("sprites/grip_hover")


local tab=ents.FindByClassAndParent("prop_dynamic",self)
if tab&&IsValid(tab[ 1])then self.AttachedEntity=tab[ 1]end


 self.BeingLookedAtByLocalPlayer=scripted_ents.GetMember("base_gmodentity","BeingLookedAtByLocalPlayer")
self.MaxWorldTipDistance=scripted_ents.GetMember("base_gmodentity","MaxWorldTipDistance")
end


 self:SetCollisionBounds(mins,maxs)

end

function ENT:Draw(flags)


if halo.RenderedEntity()==self&&IsValid(self.AttachedEntity)then
 self.AttachedEntity:DrawModel(flags)
end

end

function ENT:DrawTranslucent(flags)

if GetConVarNumber("cl_draweffectrings")==0 then return end


 local wep=LocalPlayer():GetActiveWeapon()
if!IsValid(wep)then return end

 local weapon_name=wep:GetClass()
if weapon_name!="weapon_physgun"&&weapon_name!="gmod_tool"then
 return
 end

 if self.BeingLookedAtByLocalPlayer&&self:BeingLookedAtByLocalPlayer()then
 render.SetMaterial(self.GripMaterialHover)
else
 render.SetMaterial(self.GripMaterial)
end

 render.DrawSprite(self:GetPos(),16,16,color_white)

end

function ENT:PhysicsUpdate(physobj)

do return end









end

function ENT:OnEntityCopyTableFinish(tab)


if!IsValid(self.AttachedEntity)then
 tab.Model=self.OriginalModel
 return
 end



 tab.Model=self.AttachedEntity:GetModel()


tab.Mins,tab.Maxs=self.AttachedEntity:GetModelBounds()


tab.AttachedEntityInfo=table.Copy(duplicator.CopyEntTable(self.AttachedEntity))
tab.AttachedEntityInfo.Pos=nil
 tab.AttachedEntityInfo.Angle=nil



 tab.AttachedEntity=nil

end

function ENT:PostEntityPaste(ply)


if IsValid(self.AttachedEntity)&&self.AttachedEntityInfo then


 duplicator.DoGeneric(self.AttachedEntity,self.AttachedEntityInfo)

if self.AttachedEntityInfo.EntityMods then
 self.AttachedEntity.EntityMods=table.Copy(self.AttachedEntityInfo.EntityMods)
duplicator.ApplyEntityModifiers(ply,self.AttachedEntity)
end

 if self.AttachedEntityInfo.BoneMods then
 self.AttachedEntity.BoneMods=table.Copy(self.AttachedEntityInfo.BoneMods)
duplicator.ApplyBoneModifiers(ply,self.AttachedEntity)
end

 self.AttachedEntityInfo=nil

 end

end
