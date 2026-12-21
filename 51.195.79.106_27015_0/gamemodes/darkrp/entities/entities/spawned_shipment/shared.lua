-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/spawned_shipment/shared.lua
ENT.Type = "anim"
ENT.PrintName = "Shipment"
ENT.CanPocket = true

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "contents")
	self:NetworkVar("Int", 1, "count")
end

DarkRP.declareChatCommand{
	command = "splitshipment",
	description = "Split the shipment you're looking at.",
	delay = 1.5
}

DarkRP.declareChatCommand{
	command = "makeshipment",
	description = "Create a shipment from a dropped weapon.",
	delay = 1.5
}
