-- oink.industries
-- lua source: gamemodes/base/entities/entities/gmod_hands.lua

AddCSLuaFile()

ENT.Type="anim"
ENT.RenderGroup=RENDERGROUP_OTHER
ENT.DisableDuplicator=true

function ENT:Initialize()

hook.Add("OnViewModelChanged",self,self.ViewModelChanged)

self:SetNotSolid(true)
self:DrawShadow(false)
self:SetTransmitWithParent(true)

end

function ENT:DoSetup(ply,spec)


ply:SetHands(self)
self:SetOwner(ply)


hook.Call("PlayerSetHandsModel",GAMEMODE,spec||ply,self)


local vm=(spec||ply):GetViewModel(0)
self:AttachToViewmodel(vm)

vm:DeleteOnRemove(self)
ply:DeleteOnRemove(self)

end

function ENT:GetPlayerColor()





local owner=self:GetOwner()
if!IsValid(owner)then return end
 if!owner.GetPlayerColor then return end

 return owner:GetPlayerColor()

end

function ENT:ViewModelChanged(vm,old,new)


if vm:GetOwner()!=self:GetOwner()then return end

 self:AttachToViewmodel(vm)

end

function ENT:OnRemove(fullUpdate)

if fullUpdate then return end


 self:SetPos(vector_origin)

end

function ENT:AttachToViewmodel(vm)

self:SetPos(self:GetOwner():GetPos())
self:SetAngles(angle_zero)

self:AddEffects(EF_BONEMERGE)
self:SetParent(vm)
self:SetMoveType(MOVETYPE_NONE)

end
