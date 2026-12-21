-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/rp_power_strip/shared.lua
ENT.Type = "anim"
ENT.Base = "rp_power_socket"
ENT.PrintName = CLIENT and DarkRP.getPhrase("rp_power_strip") or "Four-outlet power strip"
ENT.Spawnable = false
ENT.IsPowerStrip = true
ENT.Model = "models/nxserv/power_strip_4.mdl"
ENT.PowerConnectorPos = Vector(0, -7.3, .75)
ENT.Ports = {
	Vector(0, -4.5, 4.125), Vector(0, -1.5, 4.125),
	Vector(0, 1.5, 4.125), Vector(0, 4.5, 4.125),
}

function ENT:SetupDataTables()
	self.BaseClass.SetupDataTables(self)
	self:NetworkVar("Entity", 0, "PowerSocket")
	self:NetworkVar("Entity", 1, "owning_ent")
end

function ENT:CanPocket()
	return not IsValid(self:GetPowerSocket()) and self:GetConnectedDevices() == 0
end

