-- oink.industries
-- lua source: lua/entities/ent_bonemerged.lua

AddCSLuaFile()

ENT.Base="base_anim"
ENT.Type="anim"

function ENT:PhysicsUpdatePatch(physobj)

do return end
















end




function ENT:Draw(flags)
self:DrawModel(flags)
end

function ENT:DrawTranslucent(flags)
self:Draw(flags)
end
