-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/power_generator/shared.lua
ENT.Type = "anim"
ENT.PrintName = "Power Generator"
ENT.Author = "roast"
ENT.Category = "Roast"
ENT.Base = "base_inventory_ent"
ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.Model = "models/craphead_scripts/bitminers/power/generator.mdl"
ENT.CountClass = "power_generator"
ENT.PowerProvider = true

PowerGenerator = PowerGenerator or {}
PowerGenerator.MaxFuel = PowerGenerator.MaxFuel or 20
PowerGenerator.BurnSeconds = PowerGenerator.BurnSeconds or 90
PowerGenerator.FuelItemClass = PowerGenerator.FuelItemClass or "wood_chip"

function PowerGenerator.HasEffectivePower(ent)
	if not IsValid(ent) or not ent.GetPowered or not ent:GetPowered() then
		return false
	end
	if ent.GetFuel and ent:GetFuel() <= 0 then
		return false
	end
	return true
end

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Int", 0, "Amount")
	self:NetworkVar("Bool", 0, "Powered")
	self:NetworkVar("Int", 1, "Fuel")
end

