-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/money_printer/shared.lua
ENT.Type = "anim"

-- Rear IEC inlet, including the model's 90-degree idle root rotation.
ENT.PowerConnectorPos = Vector(-13.8001, -7.58375, 1.5136)

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Active")
	self:NetworkVar("Bool", 1, "Auto")
	self:NetworkVar("Bool", 2, "Police")
	self:NetworkVar("Bool", 3, "Braindead")
	self:NetworkVar("Bool", 4, "Activated")

	self:NetworkVar("Int", 0, "PrintedAmount")

	self:NetworkVar("Float", 0, "Start")
	self:NetworkVar("Float", 1, "Duration")

	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Entity", 1, "PowerSocket")
end

