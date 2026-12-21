-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_cd_ray.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire CD Ray"
ENT.WantsTranslucency=true
ENT.WireDebugName="CD Ray"

function ENT:SetupDataTables()
self:NetworkVar("Float",0,"BeamLength")
end

 do return end
