-- oink.industries
-- lua source: lua/entities/glide_flare.lua
AddCSLuaFile()

ENT.Type="anim"
ENT.Base="base_anim"
ENT.PrintName="Flare Countermeasure"

ENT.Spawnable=false
ENT.AdminOnly=false

ENT.PhysgunDisabled=true
ENT.DoNotDuplicate=true
ENT.DisableDuplicator=true


ENT.IsCountermeasure=true

local CurTime=CurTime

 do
 function ENT:Initialize()
if!self.flareLoop then
 self.flareLoop=CreateSound(self,")weapons/flaregun/burn.wav")
self.flareLoop:SetSoundLevel(75)
self.flareLoop:PlayEx(0.5,110)
end
 end

 function ENT:OnRemove()
if self.flareLoop then
 self.flareLoop:Stop()
self.flareLoop=nil
 end
 end

 local Effect=util.Effect
 local EffectData=EffectData

 function ENT:Think()
self:SetNextClientThink(CurTime()+0.03)

local eff=EffectData()
eff:SetOrigin(self:GetPos())
eff:SetScale(1)
Effect("glide_flare",eff)

return true
 end
end

 do return end
