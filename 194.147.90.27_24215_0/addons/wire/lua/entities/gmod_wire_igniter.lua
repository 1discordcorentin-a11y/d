-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_igniter.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Igniter"
ENT.WantsTranslucency=true
ENT.WireDebugName="Igniter"

function ENT:SetupDataTables()
self:NetworkVar("Float",0,"BeamLength")
end

 do return end
