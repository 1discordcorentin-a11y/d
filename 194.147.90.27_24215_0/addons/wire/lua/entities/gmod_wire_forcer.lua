-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_forcer.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Forcer"
ENT.WantsTranslucency=true
ENT.WireDebugName="Forcer"

function ENT:SetupDataTables()
self:NetworkVar("Float",0,"BeamLength")
self:NetworkVar("Bool",0,"ShowBeam")
self:NetworkVar("Bool",1,"BeamHighlight")
end

 do return end
