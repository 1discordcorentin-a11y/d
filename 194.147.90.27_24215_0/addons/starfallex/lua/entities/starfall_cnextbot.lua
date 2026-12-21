-- oink.industries
-- lua source: addons/starfallex/lua/entities/starfall_cnextbot.lua
AddCSLuaFile()

ENT.Base="base_nextbot"
ENT.Spawnable=false

local ENT_META=FindMetaTable("Entity")
local Ent_GetPos,Ent_GetTable,Ent_InvalidateBoneCache,Ent_SetPoseParameter,Ent_WorldToLocal=ENT_META.GetPos,ENT_META.GetTable,ENT_META.InvalidateBoneCache,ENT_META.SetPoseParameter,ENT_META.WorldToLocal

function ENT:BodyUpdate()
self:BodyMoveXY()

local localVel=Ent_WorldToLocal(self,self.loco:GetVelocity()+Ent_GetPos(self))
Ent_SetPoseParameter(self,"move_yaw",math.deg(math.atan2(localVel.y,localVel.x)))

do
 Ent_InvalidateBoneCache(self)
end
end

 do return end
