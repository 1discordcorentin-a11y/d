-- oink.industries
-- lua source: addons/fishingmod/lua/entities/fishing_mod_seagull/shared.lua
ENT.Type="anim"
ENT.Base="fishing_mod_base"
ENT.AutomaticFrameAdvance=true

 do
 function ENT:Think()

self.cycle=self.cycle||0
 self.cycle=self.cycle+FrameTime()*4

 self:SetCycle(self.cycle%2)
self:ResetSequence(self:LookupSequence("fly"))

self:NextThink(CurTime())
return true
 end

end
