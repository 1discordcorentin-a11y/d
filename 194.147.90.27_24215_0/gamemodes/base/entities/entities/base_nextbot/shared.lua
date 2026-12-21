-- oink.industries
-- lua source: gamemodes/base/entities/entities/base_nextbot/shared.lua

AddCSLuaFile()

ENT.Base="base_entity"
ENT.PrintName=""
ENT.Author=""
ENT.Contact=""
ENT.Purpose=""
ENT.Instructions=""

ENT.Type="nextbot"

function ENT:Initialize()
end









do





 function ENT:Draw(flags)
self:DrawModel(flags)
end





 function ENT:DrawTranslucent(flags)




self:Draw(flags)

end





 function ENT:FireAnimationEvent(pos,ang,event,options)
end

end
