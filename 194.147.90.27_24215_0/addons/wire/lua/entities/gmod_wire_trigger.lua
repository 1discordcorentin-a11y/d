-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_trigger.lua
AddCSLuaFile()

DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Trigger"
ENT.WireDebugName="Trigger"

function ENT:SetupDataTables()
self:NetworkVar("Entity",0,"TriggerEntity")
end

 do return end
