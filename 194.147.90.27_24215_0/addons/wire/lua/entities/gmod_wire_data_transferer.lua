-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_data_transferer.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Data Transferer"
ENT.WantsTranslucency=true
ENT.WireDebugName="Data Transferer"

function ENT:SetupDataTables()
self:NetworkVar("Float",0,"BeamLength")
end

 do return end
