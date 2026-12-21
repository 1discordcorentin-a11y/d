-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_user.lua
AddCSLuaFile()
ENT.Base="base_wire_entity"
ENT.PrintName="Wire User"
ENT.WantsTranslucency=true
ENT.WireDebugName="User"

function ENT:SetupDataTables()
self:NetworkVar("Float",0,"BeamLength")
end

 do return end
