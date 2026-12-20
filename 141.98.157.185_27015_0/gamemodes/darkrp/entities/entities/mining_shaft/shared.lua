-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/mining_shaft/shared.lua
ENT.Type = "anim"
ENT.PrintName = "Mine Shaft"
ENT.Category = "Roast"
ENT.Base = "base_inventory_ent"
ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.Model = "models/cg/mine_shaft/mine_shaft.mdl"
ENT.CountClass = "mining_shaft"

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Entity", 1, "Bin")
	self:NetworkVar("Int", 0, "Amount")
	self:NetworkVar("Int", 1, "State")
	self:NetworkVar("Int", 2, "CartSkin")
	self:NetworkVar("Int", 3, "Fuel")
	self:NetworkVar("Float", 0, "StateStart")
	self:NetworkVar("Float", 1, "StateEnd")
	self:NetworkVar("Bool", 0, "Running")
end

