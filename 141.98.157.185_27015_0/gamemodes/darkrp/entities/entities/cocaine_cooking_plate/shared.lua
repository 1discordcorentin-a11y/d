-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/cocaine_cooking_plate/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Cooking Plate"
ENT.Author = "Crap-Head"
ENT.Category = "The Cocaine Factory"
ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.SmallEnt = true

function ENT:SetupDataTables()
	self:NetworkVar( "Int", 0, "HP" )

	self:NetworkVar( "Entity", 0, "owning_ent" ) -- darkrp owner support
end


