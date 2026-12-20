-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/fishing_net/shared.lua
ENT.Type = "anim"
ENT.PrintName = "Auto Fishing Net"
ENT.Author = "roast"
ENT.Category = "Roast"
ENT.Base = "base_inventory_ent"
ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.Model = "models/props_junk/plasticbucket001a.mdl"
ENT.CountClass = "fishing_net"
ENT.PowerReceiver = true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Int", 0, "Amount")
	self:NetworkVar("Bool", 0, "HasPower")
end

