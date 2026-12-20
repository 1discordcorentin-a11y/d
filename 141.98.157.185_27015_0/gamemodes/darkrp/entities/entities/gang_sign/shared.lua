-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/gang_sign/shared.lua
ENT.Type = 'anim'
 
ENT.PrintName = "Gang Sign"
ENT.Purpose = "Display gang info"
ENT.Category = "Roast"
ENT.Instructions = "N/A"

ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.Freeze = true

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Members")
	self:NetworkVar("Int", 1, "Level")
	self:NetworkVar("Int", 2, "MaxMembers")
	self:NetworkVar("Int", 3, "Power")
	self:NetworkVar("Int", 4, "Prestige")
	self:NetworkVar("Float", 0, "Worth")
    self:NetworkVar("Entity", 0, "owning_ent")
end
