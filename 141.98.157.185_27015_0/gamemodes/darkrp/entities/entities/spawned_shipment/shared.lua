-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/spawned_shipment/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Shipment"
ENT.Author = "philxyz"
ENT.Spawnable = false
ENT.IsSpawnedShipment = true
ENT.SeizeReward = 100

function ENT:SetupDataTables()
    self:NetworkVar("Int",0,"count")
    self:NetworkVar("Float", 0, "gunspawn")
    self:NetworkVar("Entity", 0, "owning_ent")
    self:NetworkVar("Entity", 1, "gunModel")
end
