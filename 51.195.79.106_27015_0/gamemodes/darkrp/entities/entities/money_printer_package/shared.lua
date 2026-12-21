-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/money_printer_package/shared.lua
ENT.Type = "anim"
ENT.PrintName = "Money Printer Package"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.CanPocket = true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
end
