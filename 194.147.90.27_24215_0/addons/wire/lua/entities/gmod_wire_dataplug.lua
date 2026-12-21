-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_dataplug.lua
AddCSLuaFile()
DEFINE_BASECLASS("gmod_wire_plug")
ENT.PrintName="Wire Plug"
ENT.WireDebugName="DataPlug"

function ENT:GetSocketClass()
return "gmod_wire_datasocket"
end

 do
 function ENT:DrawEntityOutline()end
 return
end
