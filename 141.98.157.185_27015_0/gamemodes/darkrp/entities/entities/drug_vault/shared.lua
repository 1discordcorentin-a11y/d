-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/drug_vault/shared.lua
ENT.Type = "anim"

ENT.PrintName = "Drug Vault"
ENT.Author = ""
ENT.Category = "Roast"
ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Model = "models/cg/drug_vault/drug_vault.mdl"
ENT.CanHack = true
ENT.LongRemove = true

DrugVault = DrugVault or {}
DrugVault.StorageLimit = 100
DrugVault.HackSeconds = 40
DrugVault.AccessSeconds = 300
DrugVault.RestoreSeconds = 10
DrugVault.HackShare = 0.5
DrugVault.UseRange = 150
DrugVault.IntakeRange = 24
DrugVault.Health = 1000
DrugVault.StorageStep = 50
DrugVault.SecurityStep = 10
DrugVault.InsuranceStep = 10
DrugVault.Groups = {
	{key = "weed", var = "Weed", entity = "weed", name = "Weed", unit = " oz", price = "weed", priceUnits = 1},
	{key = "weed_pack", var = "WeedPack", entity = "weed_pack_ent", name = "Packed weed", unit = "", price = "weed", priceUnits = 1},
	{key = "weed_brick", var = "WeedBrick", entity = "weed_brick_ent", name = "Weed bricks", unit = "", price = "weed", priceUnits = 10},
	{key = "cocaine", var = "Cocaine", entity = "cocaine_pack", name = "Cocaine", unit = "", price = "cocaine", priceUnits = 1},
	{key = "meth", var = "Meth", entity = "eml_meth", name = "Meth", unit = "", price = "meth", priceUnits = 1},
	{key = "moonshine", var = "Moonshine", entity = "moonshine_jar", name = "Moonshine", unit = "", price = "moonshine", priceUnits = 1},
}
DrugVault.GroupByEntity = {}
DrugVault.GroupByKey = {}
for index, group in ipairs(DrugVault.Groups) do
	group.index = index
	DrugVault.GroupByEntity[group.entity] = group
	DrugVault.GroupByKey[group.key] = group
end

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Entity", 1, "Hacker")
	self:NetworkVar("Bool", 0, "Locked")
	self:NetworkVar("Bool", 1, "Hacked")
	self:NetworkVar("Float", 0, "HackFrom")
	self:NetworkVar("Float", 1, "HackUntil")
	self:NetworkVar("Float", 2, "AccessUntil")
	for index, group in ipairs(DrugVault.Groups) do
		self:NetworkVar("Int", index - 1, group.var)
	end
	RackUpgrades.SetupDataTables(self, "drug_vault", #DrugVault.Groups)
end

function ENT:StorageLimit()
	return DrugVault.StorageLimit + DrugVault.StorageStep * RackUpgrades.Level(self, "Storage")
end

function ENT:HackSeconds()
	return DrugVault.HackSeconds + DrugVault.SecurityStep * RackUpgrades.Level(self, "Security")
end

function ENT:HackPercent()
	return DrugVault.HackShare * 100 - DrugVault.InsuranceStep * RackUpgrades.Level(self, "Insurance")
end

function ENT:GetGroupCount(group)
	return self["Get" .. group.var](self)
end

function ENT:IsOwner(ply)
	return IsValid(ply) and self:Getowning_ent() == ply
end

function ENT:IsOwnerGangMember(ply)
	local owner = self:Getowning_ent()
	if not IsValid(owner) or not IsValid(ply) or owner == ply then return false end
	local gang = owner:GetGang()
	return gang ~= nil and gang ~= "" and ply:GetGang() == gang
end

function ENT:IsHackerWithAccess(ply)
	return IsValid(ply) and self:GetHacked() and self:GetHacker() == ply and self:GetAccessUntil() > CurTime()
end

function ENT:CanAccess(ply)
	if self:IsOwner(ply) or self:IsHackerWithAccess(ply) then return true end
	return IsValid(ply) and (not self:GetLocked() or RackAccess.Allowed(self, ply))
end

local vaultDescription = "Bulletproof glass vault. Drop drugs into the funnel and watch them stack up. Lock it so only you can open it."

Inventory.RegisterItem({
	Name = "Drug Vault",
	Description = vaultDescription,
	Class = "drug_vault",
	Model = ENT.Model,
	Rarity = Loot.RARE,
	Stackable = false,
	Entity = "drug_vault",
	Tag = "drug_vault",
	CountClass = "drug_vault",
	BlockRemove = true,
	BlockCP = true,
	Base = "base_commodity",
	CanDrop = function(self, ply)
		if ply:isCP() then return false end
		if SERVER then
			return ply:GetCount("drug_vault") <= 0
		end
		for _, vault in ipairs(ents.FindByClass("drug_vault")) do
			if vault:Getowning_ent() == ply then
				return false
			end
		end
		return true
	end,
	ShouldSave = true
})

Crafting.RegisterRecipe("drug_vault", {
	["microchip"] = 2,
	["silver_ore"] = 15,
	["mythril_ore"] = 2,
	["plastic"] = 10,
	["junk"] = 10,
}, "Drug Vault", vaultDescription, "drug_vault", "drug_vault", ENT.Model, "Entities")

