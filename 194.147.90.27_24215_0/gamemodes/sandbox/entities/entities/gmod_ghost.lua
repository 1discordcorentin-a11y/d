-- oink.industries
-- lua source: gamemodes/sandbox/entities/entities/gmod_ghost.lua

AddCSLuaFile()
DEFINE_BASECLASS("base_gmodentity")

ENT.Type="anim"
ENT.PrintName="Tool Ghost"

function ENT:Initialize()





end

function ENT:SetNetworkedBonePosition(i,Pos,Angle)

self:SetNWVector("Vector".. i,Pos)
self:SetNWAngle("Angle".. i,Angle)

end

function ENT:Draw(flags)



if self:GetModelPhysBoneCount()>1&&!self:GetNWVector("Vector0",false)then
 return
 end

 BaseClass.Draw(self,flags)

end
