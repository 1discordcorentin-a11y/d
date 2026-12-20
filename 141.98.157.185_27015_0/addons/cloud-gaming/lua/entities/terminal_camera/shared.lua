-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/terminal_camera/shared.lua
ENT.Type 		= "anim" 
ENT.Base		= "base_anim" 
ENT.PrintName	= "Terminal Camera"
ENT.Author		= "Roast"
ENT.Spawnable	= true
ENT.Category 	= "Roast"
ENT.Freeze 		= true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
end
