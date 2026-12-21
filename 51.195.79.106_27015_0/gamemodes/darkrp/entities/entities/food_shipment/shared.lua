-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/food_shipment/shared.lua
ENT.Type = "anim"
ENT.PrintName = "Shipment"
ENT.CanPocket = true

function ENT:SetupDataTables()
	self:NetworkVar("Int",0,"contents")
	self:NetworkVar("Int",1,"count")
	self:NetworkVar("Float", 0, "gunspawn")
end
