-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_nailer.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Nailer"
ENT.WantsTranslucency=true
ENT.WireDebugName="Nailer"

function ENT:SetupDataTables()
self:NetworkVar("Float",0,"BeamLength")
self:NetworkVar("Bool",0,"ShowBeam")
end

 do return end
