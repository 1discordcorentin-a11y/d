-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/nx_medcenter_charger/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = DarkRP.getPhrase("nx_medcenter_charger")
ENT.Category = "DarkRP"
ENT.Spawnable = true
ENT.AdminOnly = true

ENT.Model = "models/props_lab/reciever_cart.mdl"

ENT.ChargeBy = 50
ENT.ChargeDelay = .2
ENT.UseDistance = 96
ENT.ReturnDistance = 192
ENT.ReturnDelay = 10

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "ChargingPlayer")
	self:NetworkVar("Int", 0, "Charge")
	self:NetworkVar("Int", 1, "Capacity")
end

