-- oink.industries
-- lua source: lua/entities/q3_pickup_base/shared.lua
ENT.Type = "anim"
ENT.PrintName = "Pickup Base"
ENT.Category = "Quake 3"
ENT.Author = "Upset"
ENT.Information = "Quake III Arena respawnable pickup item"
ENT.Spawnable = false

function ENT:SetupDataTables()
	self:NetworkVar( "Bool", 0, "EnableBounce" )
end
