-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/pharmacy_plastic_machine/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Plastic Producer"
ENT.Author = "cloud"
ENT.Category = "Pharmacy"
ENT.Spawnable = true
ENT.AdminOnly = true

ENT.Model = "models/props_c17/TrapPropeller_Engine.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Charges")
	self:NetworkVar("Int", 1, "StoredPlastic")
	self:NetworkVar("Int", 2, "MaxStoredPlastic")
	self:NetworkVar("Float", 0, "NextProduceAt")
end


