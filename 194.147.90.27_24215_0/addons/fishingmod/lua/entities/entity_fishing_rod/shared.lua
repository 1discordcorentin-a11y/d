-- oink.industries
-- lua source: addons/fishingmod/lua/entities/entity_fishing_rod/shared.lua
ENT.Type="anim"
ENT.Base="fishing_mod_base"






function ENT:SetupDataTables()
self:DTVar("Entity",0,"ply")
self:DTVar("Entity",1,"attach")
self:DTVar("Entity",2,"avatar")
self:DTVar("Int",0,"length")
self:DTVar("Float",0,"rod_length")
end

function ENT:GetBobber()
return self.dt&&IsValid(self.dt.attach)&&self.dt.attach||false
end

function ENT:GetHook()
return self.dt&&self.dt.attach.dt&&IsValid(self.dt.attach.dt.hook)&&self.dt.attach.dt.hook||false
end

function ENT:GetBait()
return self.dt&&self.dt.attach.dt&&self.dt.attach.dt.hook.dt&&IsValid(self.dt.attach.dt.hook.dt.bait)&&self.dt.attach.dt.hook.dt.bait||false
end

function ENT:GetPlayer()
return self.dt&&IsValid(self.dt.ply)&&self.dt.ply||false
end

function ENT:GetLength()
return self.dt&&self.dt.length||0
end

function ENT:GetDepth()
if self:GetPlayer():WaterLevel()>=1 then return 0 end
 local fish_hook=self.dt.attach.dt.hook
 if IsValid(fish_hook)&&fish_hook||false then
 local data={}
local position=fish_hook:GetPos()
data.start=position
 data.endpos=position+Vector(0,0,-self.dt.length)
data.mask=CONTENTS_SOLID

 local trace=util.TraceLine(data)
return((trace.StartPos - trace.HitPos)+(trace.HitPos - self:GetBobber():GetPos())):Length()
end
 return 0
end
