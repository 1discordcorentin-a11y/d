-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/metal_detector/shared.lua
ENT.Type 		= "anim" 
ENT.Base		= "base_anim" 
ENT.PrintName	= "Metal Detector"
ENT.Author		= "Roast"
ENT.Spawnable	= true
ENT.Category 	= "Roast"
ENT.Freeze 		= true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Int", 1, "Mode")
	self:NetworkVar("Bool", 2, "RivalAlerts")
end
