-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_materializer.lua
AddCSLuaFile()

ENT.Base="base_wire_entity"
ENT.PrintName="Wire Materializer"
ENT.WantsTranslucency=true
ENT.WireDebugName="Materializer"

function ENT:SetupDataTables()
self:NetworkVar("Float",0,"BeamLength")
end

 do return end
