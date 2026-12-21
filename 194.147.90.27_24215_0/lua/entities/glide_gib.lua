-- oink.industries
-- lua source: lua/entities/glide_gib.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_anim"
ENT.PrintName="Gib"

ENT.Spawnable=false
ENT.AdminOnly=false
ENT.VJ_ID_Attackable=true

ENT.PhysgunDisabled=true
ENT.DoNotDuplicate=true
ENT.DisableDuplicator=true

function ENT:SetupDataTables()
self:NetworkVar("Bool","IsOnFire")
end

 do
 function ENT:OnRemove()
if self.fireSound then
 self.fireSound:Stop()
end
 end

 function ENT:Think()
if self:GetIsOnFire()then
 if!self.fireSound then
 self.fireSound=CreateSound(self,"glide/fire/fire_loop_2.wav")
self.fireSound:SetSoundLevel(60)
self.fireSound:PlayEx(1.0,100)
end

 elseif self.fireSound then
 self.fireSound:Stop()
self.fireSound=nil
 end

 self:SetNextClientThink(CurTime()+0.1)

return true
 end
end

 do return end
