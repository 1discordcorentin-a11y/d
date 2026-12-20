-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/terminal/shared.lua
ENT.Type 		= "anim" 
ENT.Base		= "base_sleepable" 
ENT.PrintName	= "Terminal"
ENT.Author		= "Roast"
ENT.Spawnable	= true
ENT.Category 	= "Roast"
ENT.Freeze 		= true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Entity", 1, "Camera")
end
