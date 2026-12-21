-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_gps.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire GPS"
ENT.WireDebugName="GPS"

do
 function ENT:Think()
BaseClass.Think(self)

local pos=self:GetPos()
local txt=string.format("Position = %0.3f, %0.3f, %0.3f",math.Round(pos.x,3),math.Round(pos.y,3),math.Round(pos.z,3))

self:SetOverlayText(txt)

self:NextThink(CurTime()+0.04)
return true
 end

 return
end
