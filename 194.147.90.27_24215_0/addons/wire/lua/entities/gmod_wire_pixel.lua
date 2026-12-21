-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_pixel.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Pixel"
ENT.WireDebugName="Pixel"

do
 function ENT:Draw(flags)
self:DrawModel(flags)
end

 return
end
