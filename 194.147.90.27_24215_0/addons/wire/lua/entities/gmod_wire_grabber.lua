-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_grabber.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Grabber"
ENT.WantsTranslucency=true
ENT.WireDebugName="Grabber"

function ENT:SetupDataTables()
self:NetworkVar("Float",0,"BeamLength")
end

 do return end
