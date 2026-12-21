-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_painter.lua
AddCSLuaFile()

ENT.Base="base_wire_entity"
ENT.PrintName="Wire Painter"
ENT.WantsTranslucency=true
ENT.WireDebugName="Painter"

function ENT:SetupDataTables()
self:NetworkVar("Float",0,"BeamLength")
end

 do return end
