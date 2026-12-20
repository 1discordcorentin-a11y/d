-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/street_name/shared.lua
ENT.Type = "brush"
ENT.Base = "base_brush"
ENT.Spawnable = false
ENT.AdminSpawnable = false

function ENT:SetupDataTables()
    self:NetworkVar( "Int", 0, "StreetID" )
    self:NetworkVar( "String", 0, "StreetName" )
end
