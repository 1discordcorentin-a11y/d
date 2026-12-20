-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/toll/shared.lua
ENT.Type 		= "anim" 
ENT.Base		= "base_anim" 
ENT.PrintName	= "Toll"
ENT.Author		= "Roast"
ENT.Spawnable	= true
ENT.Category 	= "Roast"
ENT.Freeze 		= true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Int", 0, "Cost")
	self:NetworkVar("Bool", 0, "InUse")
end
