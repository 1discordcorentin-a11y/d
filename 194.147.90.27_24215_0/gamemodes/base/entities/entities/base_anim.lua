-- oink.industries
-- lua source: gamemodes/base/entities/entities/base_anim.lua

AddCSLuaFile()

ENT.Base="base_entity"
ENT.Type="anim"

ENT.PrintName=""
ENT.Author=""
ENT.Contact=""
ENT.Purpose=""
ENT.Instructions=""






ENT.AutomaticFrameAdvance=false

function ENT:SetAutomaticFrameAdvance(bUsingAnim)
self.AutomaticFrameAdvance=bUsingAnim
end


function ENT:OnRemove()
end


function ENT:PhysicsCollide(data,physobj)
end


function ENT:PhysicsUpdate(physobj)
end

 do

 function ENT:Draw(flags)

self:DrawModel(flags)

end

 function ENT:DrawTranslucent(flags)




self:Draw(flags)

end

end
