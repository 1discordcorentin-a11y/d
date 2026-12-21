-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_ranger.lua
AddCSLuaFile()

DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Ranger"
ENT.WireDebugName="Ranger"
ENT.WantsTranslucency=true

function ENT:SetupDataTables()
self:NetworkVar("Float",0,"BeamLength")
self:NetworkVar("Bool",0,"ShowBeam")
self:NetworkVar("Vector",0,"Target")
self:NetworkVar("Bool",1,"TraceWater")
self:NetworkVar("Float",1,"SkewX")
self:NetworkVar("Float",2,"SkewY")
end

 do return end
